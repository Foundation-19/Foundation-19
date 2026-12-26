/obj/machinery/robotics_fabricator
	name = "Exosuit Fabricator"
	desc = "A machine used for construction of robotics and mechs."
	icon = 'icons/obj/robotics.dmi'
	icon_state = "fab-idle"
	density = TRUE
	anchored = TRUE
	idle_power_usage = 20
	active_power_usage = 5000
	req_access = list(ACCESS_ROBOTICS)
	base_type = /obj/machinery/robotics_fabricator
	construct_state = /decl/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0

	machine_name = "exosuit fabricator"
	machine_desc = "A heavy-duty fabricator that can produce parts for exosuits and robots."

	var/speed = 1
	var/mat_efficiency = 1
	var/list/materials = list(MATERIAL_STEEL = 0, MATERIAL_ALUMINIUM = 0, MATERIAL_PLASTIC = 0, MATERIAL_GLASS = 0, MATERIAL_GOLD = 0, MATERIAL_SILVER = 0, MATERIAL_PLASTEEL = 0, MATERIAL_TITANIUM = 0, MATERIAL_PHORON = 0, MATERIAL_URANIUM = 0, MATERIAL_DIAMOND = 0)
	var/res_max_amount = 200000

	var/datum/research/files
	var/list/datum/design/queue = list()
	var/progress = 0
	var/busy = 0

	var/list/categories = list()
	var/category = null
	var/manufacturer = null
	var/sync_message = ""

/obj/machinery/robotics_fabricator/Initialize()
	files = new /datum/research(src) //Setup the research data holder.
	manufacturer = basic_robolimb.company
	update_categories()
	. = ..()

/obj/machinery/robotics_fabricator/Process()
	if(stat)
		return
	if(busy)
		update_use_power(POWER_USE_ACTIVE)
		progress += speed
		check_build()
	else
		update_use_power(POWER_USE_IDLE)
	update_icon()

/obj/machinery/robotics_fabricator/on_update_icon()
	cut_overlays()
	if(panel_open)
		icon_state = "fab-o"
	else
		icon_state = "fab-idle"
	if(busy)
		add_overlay("fab-active")

/obj/machinery/robotics_fabricator/dismantle()
	for(var/f in materials)
		eject_materials(f, -1)
	..()

/obj/machinery/robotics_fabricator/RefreshParts()
	res_max_amount = 100000 * total_component_rating_of_type(/obj/item/stock_parts/matter_bin)

	var/T = Clamp(total_component_rating_of_type(/obj/item/stock_parts/manipulator), 0, 4)
	mat_efficiency = 1 - (T - 1) / 4 // 1 -> 0.5

	T += total_component_rating_of_type(/obj/item/stock_parts/micro_laser)// Not resetting T is intended; speed is affected by both
	speed = T / 2 // 1 -> 3

/obj/machinery/robotics_fabricator/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/robotics_fabricator/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RoboticsFabricator", "Exosuit Fabricator UI", 800, 600)
		ui.open()

/obj/machinery/robotics_fabricator/tgui_data(mob/user)
	var/list/data = list()

	var/datum/design/current = queue.len ? queue[1] : null
	if(current)
		data["current"] = current.name
	data["queue"] = get_queue_names()
	data["buildable"] = get_build_options()
	data["category"] = category
	data["categories"] = categories
	if(all_robolimbs)
		var/list/T = list()
		for(var/A in all_robolimbs)
			var/datum/robolimb/R = all_robolimbs[A]
			if(R.unavailable_at_fab || R.applies_to_part.len)
				continue
			T += list(list("id" = A, "company" = R.company))
		data["manufacturers"] = T
		data["manufacturer"] = manufacturer
	data["materials"] = get_materials()
	data["maxres"] = res_max_amount
	data["sync"] = sync_message
	if(current)
		data["builtperc"] = round((progress / current.time) * 100)

	return data

/obj/machinery/robotics_fabricator/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	if(action == "build")
		add_to_queue(text2num(params["build"]))

	if(action == "remove")
		remove_from_queue(text2num(params["remove"]))

	if(action == "category")
		if(params["category"] in categories)
			category = params["category"]

	if(action == "manufacturer")
		if(params["manufacturer"] in all_robolimbs)
			manufacturer = params["manufacturer"]

	if(action == "eject")
		eject_materials(params["eject"], text2num(params["amount"]))

	if(action == "sync")
		sync()
	else
		sync_message = ""

	return TRUE

/obj/machinery/robotics_fabricator/components_are_accessible(path)
	return !busy && ..()

/obj/machinery/robotics_fabricator/cannot_transition_to(state_path)
	if(busy)
		return SPAN_NOTICE("\The [src] is busy. Please wait for completion of previous operation.")
	return ..()

/obj/machinery/robotics_fabricator/attackby(obj/item/I, mob/user)
	if(busy)
		to_chat(user, SPAN_NOTICE("\The [src] is busy. Please wait for completion of previous operation."))
		return 1
	if(!istype(I, /obj/item/stack/material))
		return ..()

	var/obj/item/stack/material/stack = I
	var/material = stack.material.name
	var/stack_singular = "[stack.material.use_name] [stack.material.sheet_singular_name]" // eg "steel sheet", "wood plank"
	var/stack_plural = "[stack.material.use_name] [stack.material.sheet_plural_name]" // eg "steel sheets", "wood planks"
	var/amnt = stack.perunit

	if(stack.uses_charge)
		return

	if(!(material in materials))
		to_chat(user, "<span class=warning>\The [src] does not accept [stack_plural]!</span>")
		return

	if(materials[material] + amnt <= res_max_amount)
		if(stack && stack.can_use(1))
			var/count = 0
			add_overlay("fab-load-metal")
			spawn(10)
				cut_overlay("fab-load-metal")
			while(materials[material] + amnt <= res_max_amount && stack.amount >= 1)
				materials[material] += amnt
				stack.use(1)
				count++
			to_chat(user, "You insert [count] [count==1 ? stack_singular : stack_plural] into the fabricator.")// 0 steel sheets, 1 steel sheet, 2 steel sheets, etc

			update_busy()
	else
		to_chat(user, "The fabricator cannot hold more [stack_plural].")// use the plural form even if the given sheet is singular


/obj/machinery/robotics_fabricator/emag_act(remaining_charges, mob/user)
	if (emagged)
		to_chat(user, SPAN_WARNING("No records in user DB."))
		return
	emagged = TRUE
	req_access.Cut()
	to_chat(user, SPAN_NOTICE("User DB truncated; defaulting to open access."))
	return 1

/obj/machinery/robotics_fabricator/proc/update_busy()
	if(queue.len)
		if(can_build(queue[1]))
			busy = 1
		else
			busy = 0
	else
		busy = 0

/obj/machinery/robotics_fabricator/proc/add_to_queue(index)
	var/datum/design/D = files.known_designs[index]
	queue += D
	update_busy()

/obj/machinery/robotics_fabricator/proc/remove_from_queue(index)
	if(index == 1)
		progress = 0
	if (length(queue) >= index)
		queue.Cut(index, index + 1)
	update_busy()

/obj/machinery/robotics_fabricator/proc/can_build(datum/design/D)
	for(var/M in D.materials)
		if(materials[M] <= D.materials[M] * mat_efficiency)
			return 0
	return 1

/obj/machinery/robotics_fabricator/proc/check_build()
	if(!queue.len)
		progress = 0
		return
	var/datum/design/D = queue[1]
	if(!can_build(D))
		progress = 0
		return
	if(D.time > progress)
		return
	for(var/M in D.materials)
		materials[M] = max(0, materials[M] - D.materials[M] * mat_efficiency)
	if(D.build_path)
		var/obj/new_item = D.Fabricate(loc, src)
		visible_message("\The [src] pings, indicating that \the [D] is complete.", "You hear a ping.")
		if(mat_efficiency != 1)
			if(new_item.matter && new_item.matter.len > 0)
				for(var/i in new_item.matter)
					new_item.matter[i] = new_item.matter[i] * mat_efficiency
	remove_from_queue(1)

/obj/machinery/robotics_fabricator/proc/get_queue_names()
	. = list()
	for(var/i = 2 to queue.len)
		var/datum/design/D = queue[i]
		. += D.name

/obj/machinery/robotics_fabricator/proc/get_build_options()
	. = list()
	for(var/i = 1 to files.known_designs.len)
		var/datum/design/D = files.known_designs[i]
		if(!D.build_path || !(D.build_type & MECHFAB))
			continue
		. += list(list("name" = D.name, "id" = i, "category" = D.category, "resourses" = get_design_resourses(D), "time" = get_design_time(D)))

/obj/machinery/robotics_fabricator/proc/get_design_resourses(datum/design/D)
	var/list/F = list()
	for(var/T in D.materials)
		F += "[capitalize(T)]: [D.materials[T] * mat_efficiency]"
	return english_list(F, and_text = ", ")

/obj/machinery/robotics_fabricator/proc/get_design_time(datum/design/D)
	if (speed == 0)
		return "INFINITE"

	return time2text(round(10 * D.time / speed), "mm:ss")

/obj/machinery/robotics_fabricator/proc/update_categories()
	categories = list()
	for(var/datum/design/D in files.known_designs)
		if(!D.build_path || !(D.build_type & MECHFAB))
			continue
		categories |= D.category
	if(!category || !(category in categories))
		category = categories[1]

/obj/machinery/robotics_fabricator/proc/get_materials()
	. = list()
	for(var/T in materials)
		. += list(list("mat" = capitalize(T), "amt" = materials[T]))

/obj/machinery/robotics_fabricator/proc/eject_materials(material, amount) // 0 amount = 0 means ejecting a full stack; -1 means eject everything
	var/recursive = amount == -1 ? 1 : 0
	material = lowertext(material)
	var/mattype
	switch(material)
		if(MATERIAL_STEEL)
			mattype = /obj/item/stack/material/steel
		if(MATERIAL_GLASS)
			mattype = /obj/item/stack/material/glass
		if(MATERIAL_ALUMINIUM)
			mattype = /obj/item/stack/material/aluminium
		if(MATERIAL_TITANIUM)
			mattype = /obj/item/stack/material/titanium
		if(MATERIAL_PLASTEEL)
			mattype = /obj/item/stack/material/plasteel
		if(MATERIAL_PLASTIC)
			mattype = /obj/item/stack/material/plastic
		if(MATERIAL_GOLD)
			mattype = /obj/item/stack/material/gold
		if(MATERIAL_SILVER)
			mattype = /obj/item/stack/material/silver
		if(MATERIAL_DIAMOND)
			mattype = /obj/item/stack/material/diamond
		if(MATERIAL_PHORON)
			mattype = /obj/item/stack/material/phoron
		if(MATERIAL_URANIUM)
			mattype = /obj/item/stack/material/uranium
		else
			return
	var/obj/item/stack/material/S = new mattype(loc)
	if(amount <= 0)
		amount = S.max_amount
	var/ejected = min(round(materials[material] / S.perunit), amount)
	S.amount = min(ejected, amount)
	if(S.amount <= 0)
		qdel(S)
		return
	materials[material] -= ejected * S.perunit
	if(recursive && materials[material] >= S.perunit)
		eject_materials(material, -1)
	update_busy()

/obj/machinery/robotics_fabricator/proc/sync()
	sync_message = "Error: no console found."
	for(var/obj/machinery/computer/rdconsole/RDC in get_area_all_atoms(get_area(src)))
		if(!RDC.sync)
			continue
		for(var/datum/tech/T in RDC.files.known_tech)
			files.AddTech2Known(T)
		for(var/datum/design/D in RDC.files.known_designs)
			files.AddDesign2Known(D)
		files.RefreshResearch()
		sync_message = "Sync complete."
	update_categories()

// Ectoscopic sniffer, ported from Daedalus for Foundation-19.
/obj/machinery/ecto_sniffer
	name = "ectoscopic sniffer"
	desc = "A highly sensitive parascientific instrument calibrated to detect the slightest whiff of ectoplasm."
	icon = 'icons/obj/machines/research.dmi'
	icon_state = "server"
	density = FALSE
	anchored = FALSE
	pass_flags = PASS_FLAG_TABLE
	wires = /datum/wires/ecto_sniffer
	idle_power_usage = 2
	active_power_usage = 20
	base_type = /obj/machinery/ecto_sniffer
	machine_name = "ectoscopic sniffer"
	machine_desc = "A parapsychological sensor that lets ghosts request a positronic brain shell."

	var/on = TRUE
	var/sensor_enabled = TRUE
	var/list/ectoplasmic_residues = list()
	var/list/spook_level_strings = list(
		"moderate",
		"regular",
		"okay",
		"somewhat irregular",
		"weird",
		"offputting",
		"ungodly",
		"off the charts",
		"earth-shattering",
		"station-shaking",
		"low",
		"medium",
		"high",
		"hair-raising",
		"help",
		"IT COMES"
	)

/obj/machinery/ecto_sniffer/Initialize(mapload)
	. = ..()
	update_icon()

/obj/machinery/ecto_sniffer/attack_ghost(mob/user)
	if(!istype(user, /mob/observer/ghost))
		return ..()
	if(inoperable() || !on || !sensor_enabled)
		return TRUE
	if(user.ckey && (user.ckey in ectoplasmic_residues))
		return TRUE
	activate(user)
	return TRUE

/obj/machinery/ecto_sniffer/proc/activate(mob/activator)
	flick("server-on", src)
	playsound(loc, 'sounds/machines/beepalert.ogg', 75)
	use_power_oneoff(active_power_usage)
	var/area/sniffer_area = get_area(src)
	var/spook_level_text = sniffer_area ? sniffer_area.get_spook_level_string() : pick(spook_level_strings)
	audible_message(SPAN_NOTICE("\The [src] reports [spook_level_text] levels of paranormal activity!"))
	if(activator && activator.ckey)
		if(!(activator.ckey in ectoplasmic_residues))
			ectoplasmic_residues += activator.ckey
		addtimer(CALLBACK(src, PROC_REF(clear_residue), activator.ckey), 15 SECONDS)
		if(istype(activator, /mob/observer/ghost))
			request_positronic_role(activator)

/obj/machinery/ecto_sniffer/proc/request_positronic_role(mob/observer/ghost/ghost)
	if(!istype(ghost) || !ghost.ckey)
		return FALSE
	var/turf/T = get_turf(src)
	if(!T)
		return FALSE
	var/obj/item/organ/internal/posibrain/brain = new(T)
	if(!brain.brainmob)
		brain.init(null)
	if(!brain.brainmob)
		qdel(brain)
		return FALSE
	brain.brainmob.add_language(LANGUAGE_EAL)
	brain.PickName()
	brain.UpdateNames()
	var/datum/ghosttrap/ecto_positronic/trap = get_ghost_trap("ecto-sniffer positronic personality")
	if(!istype(trap) || !trap.transfer_personality(ghost, brain.brainmob))
		qdel(brain)
		return FALSE
	return TRUE

/obj/machinery/ecto_sniffer/physical_attack_hand(mob/user)
	if(!user || panel_open)
		return FALSE
	add_fingerprint(user)
	on = !on
	balloon_alert(user, "sniffer turned [on ? "on" : "off"]")
	update_icon()
	return TRUE

/obj/machinery/ecto_sniffer/attackby(obj/item/I, mob/user)
	if(isWrench(I))
		playsound(loc, 'sounds/items/Ratchet.ogg', 50, TRUE)
		anchored = !anchored
		if(user)
			balloon_alert(user, "sniffer [anchored ? "anchored" : "unanchored"]")
		return TRUE
	if(isScrewdriver(I))
		playsound(loc, 'sounds/items/Screwdriver.ogg', 50, TRUE)
		panel_open = !panel_open
		if(user)
			balloon_alert(user, "maintenance panel [panel_open ? "opened" : "closed"]")
		update_icon()
		return TRUE
	if(isCrowbar(I) && panel_open)
		playsound(loc, 'sounds/items/Crowbar.ogg', 50, TRUE)
		if(user)
			to_chat(user, SPAN_NOTICE("You pry \the [src]'s casing apart."))
		new /obj/item/stack/material/steel(loc, 2)
		qdel(src)
		return TRUE
	return ..()

/obj/machinery/ecto_sniffer/on_update_icon()
	if(panel_open)
		icon_state = "integrated_open"
	else if(operable() && on)
		icon_state = "server-on"
	else
		icon_state = "server-off"

/obj/machinery/ecto_sniffer/Destroy()
	ectoplasmic_residues = null
	return ..()

/obj/machinery/ecto_sniffer/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_INFO("Any active ghost can leave a layer of ectoplasm on the ectoscopic sniffer, causing a small, audible blip, indicating they wish to enter the world as a positronic personality."))

/obj/machinery/ecto_sniffer/proc/clear_residue(ghost_ckey)
	if(!ectoplasmic_residues)
		return
	ectoplasmic_residues -= ghost_ckey
	var/mob/observer/ghost/ghost = null
	for(var/mob/observer/ghost/G in GLOB.player_list)
		if(G.ckey == ghost_ckey)
			ghost = G
			break
	if(!ghost && GLOB.ghost_mob_list)
		for(var/mob/observer/ghost/G in GLOB.ghost_mob_list)
			if(G.ckey == ghost_ckey)
				ghost = G
				break
	if(!ghost || isliving(ghost))
		return
	to_chat(ghost, "[ghost_follow_link(src, ghost)] [SPAN_NOTICE("The coating of ectoplasmic residue you left on [src]'s sensors has decayed.")]")
