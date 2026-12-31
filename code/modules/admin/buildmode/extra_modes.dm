// ---------------------------------------------------------------------------
// Additional build mode submodes (map export, map generation, outfits,
// component tweaking, smites) and supporting map export writer.
// ---------------------------------------------------------------------------

GLOBAL_LIST_INIT(save_file_chars, list(
	"a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m",
	"n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
	"A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M",
	"N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"
))

/proc/calculate_map_export_key(index, key_length)
	var/list/output = list()
	var/list/chars = GLOB.save_file_chars
	var/length = chars.len
	for(var/i = key_length to 1 step -1)
		var/calculated = round((index - 1) / (length ** (i - 1)))
		calculated = (calculated % length) + 1
		output += chars[calculated]
	return jointext(output, "")

/proc/map_export_clean_text(text)
	if(!istext(text))
		return ""
	for(var/char in list("{", "}", "\"", ",", ";", "\n", "\t"))
		text = replacetext(text, char, "")
	return text

/proc/map_export_encode(value)
	if(istext(value))
		return "\"[map_export_clean_text(value)]\""
	if(isnum(value) || ispath(value))
		return "[value]"
	if(islist(value))
		return map_export_to_list_string(value)
	if(isnull(value))
		return "null"
	return "\"[map_export_clean_text("[value]")]\""

/proc/map_export_to_list_string(list/build_from)
	var/list/build_into = list("list(")
	var/first_entry = TRUE
	for(var/item in build_from)
		if(!first_entry)
			build_into += ", "
		if(isnum(item) || !build_from[item])
			build_into += "[map_export_encode(item)]"
		else
			build_into += "[map_export_encode(item)] = [map_export_encode(build_from[item])]"
		first_entry = FALSE
	build_into += ")"
	return jointext(build_into, "")

/atom/proc/get_save_vars()
	return list("color", "dir", "icon", "icon_state", "name", "pixel_x", "pixel_y", "density", "opacity")

/atom/movable/get_save_vars()
	. = ..()
	. += "anchored"

/obj/get_save_vars()
	. = ..()
	. += "req_access"

/obj/item/stack/get_save_vars()
	. = ..()
	. += "amount"

/proc/generate_map_metadata(atom/object)
	var/list/vars_to_save = object.get_save_vars()
	var/list/data_to_add = list()
	for(var/variable in vars_to_save)
		if(!(variable in object.vars))
			continue
		var/value = object.vars[variable]
		if(!isnull(value) && !isnum(value) && !istext(value) && !ispath(value) && !islist(value))
			continue
		if(value == initial(object.vars[variable]))
			continue
		var/text_value = map_export_encode(value)
		if(!text_value)
			continue
		data_to_add += "[variable] = [text_value]"
	if(!length(data_to_add))
		return ""
	return "{\n\t[jointext(data_to_add, ";\n\t")]\n\t}"

/proc/write_map(minx, miny, minz, maxx, maxy, maxz, save_flag = ALL)
	var/width = maxx - minx
	var/height = maxy - miny
	var/depth = maxz - minz
	var/static/list/default_blacklist = typecacheof(list(/obj/effect, /obj/item/projectile)) - typecacheof(list(/obj/effect/decal, /obj/effect/landmark))
	if(isnull(save_flag))
		save_flag = ALL
	var/cell_count = max(1, (width + 1) * (height + 1) * (depth + 1))
	var/key_length = 1
	while(52 ** key_length < cell_count)
		key_length++
	var/list/header = list()
	var/list/header_data = list()
	var/list/contents = list()
	var/key_index = 1
	for(var/z in 0 to depth)
		for(var/x in 0 to width)
			var/list/column = list()
			for(var/y in height to 0 step -1)
				var/turf/pull_from = locate(minx + x, miny + y, minz + z)
				var/place = /turf/template_noop
				var/location = /area/template_noop
				if(pull_from)
					if(istype(pull_from, /turf/space) && !(save_flag & SAVE_SPACE))
						pull_from = null
					else
						var/area/place_area = get_area(pull_from)
						location = place_area ? place_area.type : /area/template_noop
						place = pull_from.type
				if(!(save_flag & SAVE_AREAS))
					location = /area/template_noop
				if(!(save_flag & SAVE_TURFS))
					place = /turf/template_noop
				var/list/members = list()
				if(pull_from && (save_flag & SAVE_OBJECTS))
					for(var/obj/thing in pull_from)
						if(default_blacklist[thing.type])
							continue
						if(thing.loc != pull_from)
							continue
						var/metadata = generate_map_metadata(thing)
						members += "[thing.type][metadata]"
				if(pull_from && (save_flag & SAVE_MOBS))
					for(var/mob/living/thing in pull_from)
						if(istype(thing, /mob/living/carbon))
							continue
						var/metadata = generate_map_metadata(thing)
						members += "[thing.type][metadata]"
				var/turf_metadata = ""
				if((save_flag & SAVE_TURFS) && pull_from)
					turf_metadata = generate_map_metadata(pull_from)
				members += "[place][turf_metadata]"
				members += "[location]"
				var/model = "([jointext(members, ",\n")])"
				var/key = header_data[model]
				if(!key)
					key = calculate_map_export_key(key_index, key_length)
					key_index++
					header += "\"[key]\" = [model]"
					header_data[model] = key
				column += key
			contents += "\n([x + 1],1,[z + 1]) = {\"\n[jointext(column, "\n")]\n\"}"
	return "[jointext(header, "\n")][jointext(contents, "")]"

/proc/sanitize_map_export_filename(text)
	if(!istext(text) || !length(text))
		return "exported_map"
	for(var/char in list("\n", "\t", "/", "\\", "?", "%", "*", ":", "|", "\"", "<", ">", " "))
		text = replacetext(text, char, "")
	return length(text) ? text : "exported_map"

/proc/send_exported_map(mob/user, name, map)
	var/clean_name = sanitize_map_export_filename(name)
	var/file_path = "data/[clean_name].dmm"
	rustg_file_write(map, file_path)
	to_chat(user, SPAN_NOTICE("Map exported to [file_path]."))

GLOBAL_VAR_INIT(map_writing_running, FALSE)

/proc/perform_map_export(turf/corner_a, turf/corner_b, save_flag = ALL, mob/user)
	if(!user || !user.client || !check_rights(R_DEBUG, FALSE, user))
		return
	if(GLOB.map_writing_running)
		to_chat(user, SPAN_WARNING("Someone is already running the generator! Try again in a little bit."))
		return
	to_chat(user, SPAN_WARNING("Saving, please wait..."))
	GLOB.map_writing_running = TRUE
	log_admin("Build Mode: [key_name(user)] is exporting the map area from [corner_a.x],[corner_a.y],[corner_a.z] through [corner_b.x],[corner_b.y],[corner_b.z]")
	var/minx = min(corner_a.x, corner_b.x)
	var/miny = min(corner_a.y, corner_b.y)
	var/minz = min(corner_a.z, corner_b.z)
	var/maxx = max(corner_a.x, corner_b.x)
	var/maxy = max(corner_a.y, corner_b.y)
	var/maxz = max(corner_a.z, corner_b.z)
	var/dat = write_map(minx, miny, minz, maxx, maxy, maxz, save_flag)
	var/date = time2text(world.timeofday, "YYYY-MM-DD_hh-mm-ss")
	var/file_name = tgui_input_text(user, "Filename?", "Map Exporter", "exported_map_[date]")
	if(file_name)
		send_exported_map(user, file_name, dat)
		to_chat(user, SPAN_NOTICE("The map was successfully saved!"))
	GLOB.map_writing_running = FALSE

/datum/build_mode/map_export
	name = "Map Export"
	icon_state = "buildmode12"
	var/turf/corner_a
	var/turf/corner_b
	var/save_flag = ALL

/datum/build_mode/map_export/Help()
	to_chat(user, SPAN_NOTICE("***********************************************************"))
	to_chat(user, SPAN_NOTICE("Left Click  = Select corner A"))
	to_chat(user, SPAN_NOTICE("Right Click = Select corner B and export the region"))
	to_chat(user, SPAN_NOTICE("Right Click Mode Button = Toggle export options"))
	to_chat(user, SPAN_NOTICE("***********************************************************"))

/datum/build_mode/map_export/Configurate()
	var/static/list/options = list(
		"Object Saving" = SAVE_OBJECTS,
		"Mob Saving" = SAVE_MOBS,
		"Turf Saving" = SAVE_TURFS,
		"Area Saving" = SAVE_AREAS,
		"Space Turf Saving" = SAVE_SPACE
	)
	var/what_to_change = tgui_input_list(user, "What export setting would you like to toggle?", "Map Exporter", options)
	if(!what_to_change)
		return
	save_flag ^= options[what_to_change]
	to_chat(user, SPAN_NOTICE("[what_to_change] is now [save_flag & options[what_to_change] ? "ENABLED" : "DISABLED"]."))

/datum/build_mode/map_export/OnClick(atom/target, list/parameters)
	var/turf/T = get_turf(target)
	if(!T)
		return
	if(parameters["left"])
		corner_a = T
		to_chat(user, SPAN_NOTICE("Defined corner A at [T.x],[T.y],[T.z]."))
		return
	if(parameters["right"])
		corner_b = T
		if(!corner_a)
			to_chat(user, SPAN_WARNING("Select corner A first."))
			return
		if(!user.client || !check_rights(R_DEBUG, FALSE, user))
			to_chat(user, SPAN_WARNING("You must have +DEBUG rights to use this."))
			return
		if(get_dist(corner_a, corner_b) > 60 || corner_a.z != corner_b.z)
			if(tgui_alert(user, "Are you sure about this? Exporting large maps may take quite a while.", "Map Exporter", list("Yes", "No")) != "Yes")
				corner_b = null
				return
		if(corner_a == corner_b)
			corner_b = null
			return
		Log("Exported map area from [log_info_line(corner_a)] to [log_info_line(corner_b)]")
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(perform_map_export), corner_a, corner_b, save_flag, user)
		corner_a = null
		corner_b = null

/datum/map_generator
	var/list/turf/map = list()
	var/buildmode_name = "Undocumented"

/datum/map_generator/New()
	if(buildmode_name == "Undocumented")
		buildmode_name = copytext("[type]", 20)

/datum/map_generator/proc/defineRegion(turf/start, turf/end, replace = 0)
	if(!checkRegion(start, end))
		return null
	if(replace)
		undefineRegion()
	map |= block(start, end)
	return map

/datum/map_generator/proc/undefineRegion()
	map = list()

/datum/map_generator/proc/checkRegion(turf/start, turf/end)
	if(!start || !end)
		return FALSE
	if(start.x > world.maxx || end.x > world.maxx)
		return FALSE
	if(start.y > world.maxy || end.y > world.maxy)
		return FALSE
	if(start.z > world.maxz || end.z > world.maxz)
		return FALSE
	return TRUE

/datum/map_generator/proc/generate()
	return

/datum/map_generator/cellular
	buildmode_name = "Cellular Caves"
	var/list/b_rule = list(5, 6, 7, 8)
	var/list/s_rule = list(4)
	var/iterations = 5
	var/loop_edges = 0
	var/edge_value = 1
	var/list/old_state
	var/list/current_state
	var/width = 10
	var/height = 10
	var/list/type_map = list(/turf/simulated/floor/plating, /turf/simulated/wall)
	var/turf/start

/datum/map_generator/cellular/defineRegion(turf/Start, turf/End, replace = 0)
	. = ..()
	if(!.)
		return
	var/min_x = min(Start.x, End.x)
	var/max_x = max(Start.x, End.x)
	var/min_y = min(Start.y, End.y)
	var/max_y = max(Start.y, End.y)
	width = max_x - min_x + 1
	height = max_y - min_y + 1
	start = locate(min_x, min_y, Start.z)

/datum/map_generator/cellular/proc/initialize()
	old_state = new/list(width)
	for(var/x in 1 to width)
		old_state[x] = new/list(height)
		for(var/y in 1 to height)
			old_state[x][y] = rand(0, 1)
	current_state = old_state.Copy()

/datum/map_generator/cellular/generate()
	initialize()
	for(var/generation in 1 to iterations)
		for(var/x in 1 to width)
			for(var/y in 1 to height)
				current_state[x][y] = apply_rule(x, y)
		old_state = current_state.Copy()
	for(var/x in 1 to width)
		for(var/y in 1 to height)
			var/turf/T = locate(start.x + x - 1, start.y + y - 1, start.z)
			if(T)
				T.ChangeTurf(type_map[current_state[x][y] + 1])

/datum/map_generator/cellular/proc/apply_rule(x, y)
	var/value = 0
	for(var/dist_x in -1 to 1)
		for(var/dist_y in -1 to 1)
			var/n_x = x + dist_x
			var/n_y = y + dist_y
			if(n_x < 1 || n_x > width || n_y < 1 || n_y > height)
				if(loop_edges)
					if(n_x < 1)
						n_x = width
					else if(n_x > width)
						n_x = 1
					if(n_y < 1)
						n_y = height
					else if(n_y > height)
						n_y = 1
				else
					value += edge_value
					continue
			value += old_state[n_x][n_y]
	value -= old_state[x][y]
	if(value in b_rule)
		return 1
	if(value in s_rule)
		return old_state[x][y]
	return 0

/datum/map_generator/cellular/maze
	buildmode_name = "Cellular Maze"
	b_rule = list(3)
	s_rule = list(1, 2, 3, 4, 5)
	iterations = 20
	edge_value = 0

/datum/build_mode/mapgen
	name = "Map Generator"
	icon_state = "buildmode10"
	var/turf/corner_a
	var/turf/corner_b
	var/generator_path

/datum/build_mode/mapgen/Help()
	to_chat(user, SPAN_NOTICE("***********************************************************"))
	to_chat(user, SPAN_NOTICE("Left Click  = Select corner A"))
	to_chat(user, SPAN_NOTICE("Right Click = Select corner B and run the selected generator"))
	to_chat(user, SPAN_NOTICE("Right Click Mode Button = Select generator"))
	to_chat(user, SPAN_NOTICE("***********************************************************"))

/datum/build_mode/mapgen/Configurate()
	var/list/options = list()
	for(var/path in subtypesof(/datum/map_generator))
		var/datum/map_generator/G = path
		options[initial(G.buildmode_name)] = path
	var/choice = tgui_input_list(user, "Select generator type", "Map Generator", options)
	if(!choice)
		return
	generator_path = options[choice]
	to_chat(user, SPAN_NOTICE("Selected generator [choice]."))

/datum/build_mode/mapgen/OnClick(atom/target, list/parameters)
	if(!generator_path)
		to_chat(user, SPAN_WARNING("Select a generator type first."))
		return
	var/turf/T = get_turf(target)
	if(!T)
		return
	if(parameters["left"])
		corner_a = T
		to_chat(user, SPAN_NOTICE("Defined corner A at [T.x],[T.y],[T.z]."))
		return
	if(parameters["right"])
		corner_b = T
		if(!corner_a)
			to_chat(user, SPAN_WARNING("Select corner A first."))
			return
		if(corner_a.z != corner_b.z)
			to_chat(user, SPAN_WARNING("Both corners must be on the same z-level."))
			corner_b = null
			return
		var/confirm = tgui_alert(user, "Are you sure you want to run the map generator?", "Run generator", list("Yes", "No"))
		if(confirm == "Yes")
			var/datum/map_generator/G = new generator_path
			if(G.defineRegion(corner_a, corner_b, 1))
				G.generate()
				Log("Ran map generator '[G.buildmode_name]' from [log_info_line(corner_a)] to [log_info_line(corner_b)]")
			qdel(G)
		corner_a = null
		corner_b = null

/datum/build_mode/outfit
	name = "Outfits"
	icon_state = "buildmode14"
	var/decl/hierarchy/outfit/selected_outfit

/datum/build_mode/outfit/Help()
	to_chat(user, SPAN_NOTICE("***********************************************************"))
	to_chat(user, SPAN_NOTICE("Right Click Mode Button = Select an outfit"))
	to_chat(user, SPAN_NOTICE("Left Click on Human     = Equip the selected outfit"))
	to_chat(user, SPAN_NOTICE("Right Click on Human    = Strip and delete equipment"))
	to_chat(user, SPAN_NOTICE("***********************************************************"))

/datum/build_mode/outfit/Configurate()
	var/decl/hierarchy/outfit/choice = input(user, "Select outfit", "Outfit", selected_outfit) as null|anything in outfits()
	if(choice)
		selected_outfit = choice
		to_chat(user, SPAN_NOTICE("Selected outfit: [selected_outfit.name]."))

/datum/build_mode/outfit/OnClick(atom/target, list/parameters)
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	if(parameters["left"])
		if(!selected_outfit)
			to_chat(user, SPAN_WARNING("Pick an outfit first."))
			return
		dressup_human(H, selected_outfit, TRUE)
	if(parameters["right"])
		H.delete_inventory(TRUE)
		Log("Stripped [log_info_line(H)]")

/datum/build_mode/tweakcomps
	name = "Component Tweaker"
	icon_state = "buildmode3"
	var/rating = 1

/datum/build_mode/tweakcomps/Help()
	to_chat(user, SPAN_NOTICE("***********************************************************"))
	to_chat(user, SPAN_NOTICE("Right Click Mode Button = Choose component rating"))
	to_chat(user, SPAN_NOTICE("Left Click on Machinery = Set installed component rating"))
	to_chat(user, SPAN_NOTICE("***********************************************************"))

/datum/build_mode/tweakcomps/Configurate()
	var/rating_input = tgui_input_text(user, "Enter component rating:", "Component Tweaker", "[rating]")
	if(!rating_input)
		return
	var/rating_to_choose = text2num(rating_input)
	if(!isnum(rating_to_choose))
		tgui_alert(user, "Input a number.")
		return
	rating = rating_to_choose
	to_chat(user, SPAN_NOTICE("Component rating set to [rating]."))

/datum/build_mode/tweakcomps/OnClick(atom/target, list/parameters)
	if(!parameters["left"])
		return
	if(!istype(target, /obj/machinery))
		to_chat(user, SPAN_WARNING("This isn't machinery!"))
		return
	var/obj/machinery/M = target
	if(!LAZYLEN(M.component_parts))
		to_chat(user, SPAN_WARNING("This machinery doesn't have components!"))
		return
	for(var/obj/item/stock_parts/P in M.component_parts)
		P.rating = rating
	M.RefreshParts()
	Log("Set component rating of [log_info_line(M)] to [rating]")

/datum/build_mode/smite
	name = "Smite"
	icon_state = "buildmode16"
	var/datum/smite/selected_smite

/datum/build_mode/smite/Destroy()
	selected_smite = null
	return ..()

/datum/build_mode/smite/Help()
	to_chat(user, SPAN_NOTICE("***********************************************************"))
	to_chat(user, SPAN_NOTICE("Right Click Mode Button = Select smite"))
	to_chat(user, SPAN_NOTICE("Left Click on Living Mob = Apply the selected smite"))
	to_chat(user, SPAN_NOTICE("***********************************************************"))

/datum/build_mode/smite/Configurate()
	var/list/options = list()
	for(var/path in subtypesof(/datum/smite))
		var/datum/smite/S = path
		var/smite_name = initial(S.name)
		if(smite_name)
			options[smite_name] = path
	var/punishment = tgui_input_list(user, "Choose a punishment", "Divine Smiting", options)
	if(!punishment)
		return
	var/smite_path = options[punishment]
	var/datum/smite/picking_smite = new smite_path
	if(!user.client)
		return
	if(picking_smite.configure(user.client) == FALSE)
		return
	selected_smite = picking_smite
	to_chat(user, SPAN_NOTICE("Selected smite: [selected_smite.name]."))

/datum/build_mode/smite/OnClick(atom/target, list/parameters)
	if(!parameters["left"])
		return
	if(!check_rights(R_ADMIN|R_FUN, FALSE, user))
		return
	if(!isliving(target))
		return
	if(!selected_smite)
		to_chat(user, SPAN_NOTICE("No smite selected."))
		return
	if(!user.client)
		return
	selected_smite.effect(user.client, target)
	Log("Smote [log_info_line(target)] with [selected_smite.name]")