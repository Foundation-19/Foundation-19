// Clean-room mapping helper objects for Foundation maps.

#define MAPPING_HELPER_TRAIT "mapping-helper"

#define MARKER_AIRLOCK_TAG_MASTER				"[master_tag]"
#define MARKER_AIRLOCK_TAG_SENSOR_CHAMBER		"[master_tag]_sensor_chamber"
#define MARKER_AIRLOCK_TAG_SENSOR_INTERIOR		"[master_tag]_sensor_interior"
#define MARKER_AIRLOCK_TAG_SENSOR_EXTERIOR		"[master_tag]_sensor_exterior"
#define MARKER_AIRLOCK_TAG_DOOR_EXTERIOR		"[master_tag]_door_exterior"
#define MARKER_AIRLOCK_TAG_DOOR_INTERIOR		"[master_tag]_door_interior"
#define MARKER_AIRLOCK_TAG_AIRPUMP_CHAMBER		"[master_tag]_airpump_chamber"
#define MARKER_AIRLOCK_TAG_AIRPUMP_OUT_EXTERNAL	"[master_tag]_pump_out_external"
#define MARKER_AIRLOCK_TAG_AIRPUMP_OUT_INTERNAL	"[master_tag]_pump_out_internal"

#define MARKER_LARGE_TANK_TAG_SENSOR	"[master_tag]_sensor"
#define MARKER_LARGE_TANK_TAG_INJECTOR	"[master_tag]_sensor_injector"
#define MARKER_LARGE_TANK_TAG_PUMP		"[master_tag]_sensor_pump"

GLOBAL_LIST_EMPTY(airlock_cycler_enter_ids)
GLOBAL_LIST_EMPTY(airlock_role_flags_by_turf)
GLOBAL_LIST_EMPTY(landing_zone_borders)

/proc/mapping_helper_set_radio(obj/machinery/machine, tag, frequency = null, receiver_filter = null, transmitter_filter = null)
	if(!machine)
		return
	if(!isnull(tag))
		machine.id_tag = tag
	if(!length(machine.component_parts))
		return
	for(var/obj/item/stock_parts/radio/part in machine.component_parts)
		if(!isnull(tag))
			part.id_tag = tag
		var/new_filter = part.filter
		if(!isnull(receiver_filter) && istype(part, /obj/item/stock_parts/radio/receiver))
			new_filter = receiver_filter
		else if(!isnull(transmitter_filter) && istype(part, /obj/item/stock_parts/radio/transmitter))
			new_filter = transmitter_filter
		var/new_frequency = isnull(frequency) ? part.frequency : frequency
		if(!isnull(new_frequency) && (new_frequency != part.frequency || new_filter != part.filter))
			part.set_frequency(new_frequency, new_filter)

/proc/mapping_helper_access_list(all_of, one_of)
	. = list()
	if(islist(all_of))
		for(var/access in all_of)
			add_access_requirement(., access)
	else if(!isnull(all_of))
		add_access_requirement(., all_of)
	if(islist(one_of))
		if(length(one_of))
			add_access_requirement(., one_of)
	else if(!isnull(one_of))
		add_access_requirement(., one_of)

/proc/mapping_helper_configure_airlock_program(datum/computer/file/embedded_program/airlock/prog, master_tag, cycle_to_external_air)
	if(!prog)
		return
	prog.id_tag = MARKER_AIRLOCK_TAG_MASTER
	prog.tag_airpump = MARKER_AIRLOCK_TAG_AIRPUMP_CHAMBER
	prog.tag_chamber_sensor = MARKER_AIRLOCK_TAG_SENSOR_CHAMBER
	prog.tag_exterior_sensor = MARKER_AIRLOCK_TAG_SENSOR_EXTERIOR
	prog.tag_interior_sensor = MARKER_AIRLOCK_TAG_SENSOR_INTERIOR
	prog.tag_exterior_door = MARKER_AIRLOCK_TAG_DOOR_EXTERIOR
	prog.tag_interior_door = MARKER_AIRLOCK_TAG_DOOR_INTERIOR
	prog.cycle_to_external_air = cycle_to_external_air
	prog.tag_pump_out_external = MARKER_AIRLOCK_TAG_AIRPUMP_OUT_EXTERNAL
	prog.tag_pump_out_internal = MARKER_AIRLOCK_TAG_AIRPUMP_OUT_INTERNAL

/proc/mapping_helper_configure_docking_program(datum/computer/file/embedded_program/docking/airlock/prog, master_tag, cycle_to_external_air)
	if(!prog)
		return
	if(prog.id_tag && prog.id_tag != master_tag && SSshuttle.docking_registry[prog.id_tag] == prog)
		SSshuttle.docking_registry -= prog.id_tag
	prog.id_tag = master_tag
	SSshuttle.docking_registry[master_tag] = prog
	mapping_helper_configure_airlock_program(prog.airlock_program, master_tag, cycle_to_external_air)

/proc/mapping_helper_assign_conveyor_id(obj/machinery/conveyor/conveyor, new_id)
	var/old_id = conveyor.id
	if(old_id == new_id)
		return
	conveyor.id = new_id
	for(var/thing in GLOB.conveyor_switches)
		var/obj/machinery/conveyor_switch/switch_obj = thing
		if(switch_obj.id == old_id)
			switch_obj.conveyors -= conveyor
		if(switch_obj.id == new_id)
			switch_obj.conveyors |= conveyor

/proc/mapping_helper_assign_conveyor_switch_id(obj/machinery/conveyor_switch/switch_obj, new_id)
	switch_obj.id = new_id
	var/list/linked = list()
	for(var/thing in GLOB.conveyor_belts)
		var/obj/machinery/conveyor/conveyor = thing
		if(conveyor.id == new_id)
			linked |= conveyor
	switch_obj.conveyors = linked

/proc/mapping_helper_link_mining_machine(obj/machinery/mineral/machine, obj/machinery/computer/mining/console)
	if(!machine || !console)
		return FALSE
	if(console.connected && console.connected != machine)
		return FALSE
	if(machine.console && !ispath(machine.console) && machine.console != console)
		return FALSE
	machine.console = console
	console.connected = machine
	return TRUE

/proc/mapping_helper_link_mining_equipment(turf/T)
	if(!T)
		return
	var/list/obj/machinery/mineral/machines = list()
	var/list/obj/machinery/computer/mining/consoles = list()
	for(var/obj/machinery/mineral/M in T)
		machines += M
	for(var/obj/machinery/computer/mining/C in T)
		consoles += C
	for(var/obj/machinery/mineral/M in machines)
		for(var/obj/machinery/computer/mining/C in consoles)
			if(!C.connected)
				mapping_helper_link_mining_machine(M, C)
	for(var/obj/machinery/computer/mining/C in consoles)
		if(C.connected)
			continue
		for(var/check_dir in GLOB.alldirs)
			var/turf/adjacent = get_step(T, check_dir)
			if(!adjacent)
				continue
			for(var/obj/machinery/mineral/M in adjacent)
				if(mapping_helper_link_mining_machine(M, C))
					break
			if(C.connected)
				break
	for(var/obj/machinery/mineral/M in machines)
		if(M.console && !ispath(M.console))
			continue
		for(var/check_dir in GLOB.alldirs)
			var/turf/adjacent = get_step(T, check_dir)
			if(!adjacent)
				continue
			for(var/obj/machinery/computer/mining/C in adjacent)
				if(!C.connected && mapping_helper_link_mining_machine(M, C))
					break
			if(M.console && !ispath(M.console))
				break

/obj/mapping_helper
	name = "mapping helper"
	icon = 'icons/obj/device.dmi'
	invisibility = INVISIBILITY_ABSTRACT
	var/late_setup = FALSE

/obj/mapping_helper/Initialize()
	. = ..()
	if(late_setup)
		return INITIALIZE_HINT_LATELOAD
	return finish_setup()

/obj/mapping_helper/LateInitialize()
	finish_setup()
	qdel(src)

/obj/mapping_helper/proc/finish_setup()
	var/result = setup()
	if(istext(result))
		log_world("mapping_helper: [result]")
	return INITIALIZE_HINT_QDEL

/obj/mapping_helper/proc/setup()
	return

/obj/mapping_helper/access_spawn
	name = "access spawn"
	desc = "Sets req_access on machinery on this turf, then removes itself."
	icon_state = "multitool"
	var/list/access_list = list()
	var/list/one_of_access = list()
	var/override_access = FALSE
	var/clear_access = FALSE
	var/list/types_whitelist = null
	var/list/types_blacklist = null
	var/list/affected_types = list(/obj/machinery)

/obj/mapping_helper/access_spawn/proc/normalize_list(list/value)
	if(isnull(value) || islist(value))
		return value
	return list(value)

/obj/mapping_helper/access_spawn/setup()
	access_list = normalize_list(access_list)
	one_of_access = normalize_list(one_of_access)
	types_whitelist = normalize_list(types_whitelist)
	types_blacklist = normalize_list(types_blacklist)
	affected_types = normalize_list(affected_types)
	if(!clear_access && !length(access_list) && !length(one_of_access))
		return "access spawn has no access requirements configured"
	var/found = FALSE
	for(var/obj/thing in get_turf(src))
		if(length(types_whitelist))
			if(!is_type_in_list(thing, types_whitelist))
				continue
		else if(!istype(thing, /obj/mapping_helper/airlock) && length(affected_types) && !is_type_in_list(thing, affected_types))
			continue
		if(length(types_blacklist) && is_type_in_list(thing, types_blacklist))
			continue
		if(istype(thing, /obj/mapping_helper/airlock))
			var/obj/mapping_helper/airlock/airlock_marker = thing
			if(clear_access)
				airlock_marker.req_access = null
				airlock_marker.req_one_access = null
			if(length(access_list))
				airlock_marker.req_access = (airlock_marker.req_access || list()) | access_list
			if(length(one_of_access))
				airlock_marker.req_one_access = (airlock_marker.req_one_access || list()) | one_of_access
			found = TRUE
			continue
		if(!("req_access" in thing.vars))
			continue
		var/list/current_access = list()
		if(!override_access && !clear_access)
			var/list/existing = thing.vars["req_access"]
			if(islist(existing))
				current_access = existing.Copy()
		for(var/access in access_list)
			add_access_requirement(current_access, access)
		if(length(one_of_access))
			add_access_requirement(current_access, one_of_access)
		thing.vars["req_access"] = current_access
		found = TRUE
	if(!found)
		return "access spawn could not locate any targets with req_access"
	return

/obj/mapping_helper/access_spawn/security
	access_list = list(ACCESS_SECURITY)

/obj/mapping_helper/access_spawn/security_lvl1
	access_list = list(ACCESS_SECURITY_LVL1)

/obj/mapping_helper/access_spawn/medical
	access_list = list(ACCESS_MEDICAL)

/obj/mapping_helper/access_spawn/medical_lvl1
	access_list = list(ACCESS_MEDICAL_LVL1)

/obj/mapping_helper/access_spawn/science
	access_list = list(ACCESS_SCIENCE_LVL1)

/obj/mapping_helper/access_spawn/engineering
	access_list = list(ACCESS_ENGINEERING_LVL1)

/obj/mapping_helper/airlock_bolter
	name = "airlock bolter"
	icon_state = "door_electronics"

/obj/mapping_helper/airlock_bolter/setup()
	var/found = FALSE
	for(var/obj/machinery/door/airlock/D in get_turf(src))
		D.locked = TRUE
		D.update_icon()
		found = TRUE
	if(!found)
		return "airlock bolter could not locate an airlock"
	return

/obj/mapping_helper/airlock_welder
	name = "airlock welder"
	icon_state = "door_electronics"

/obj/mapping_helper/airlock_welder/setup()
	var/found = FALSE
	for(var/obj/machinery/door/airlock/D in get_turf(src))
		D.welded = TRUE
		D.update_icon()
		found = TRUE
	if(!found)
		return "airlock welder could not locate an airlock"
	return

/obj/mapping_helper/airlock_ai_disabler
	name = "airlock AI disabler"
	icon_state = "aiupload"

/obj/mapping_helper/airlock_ai_disabler/setup()
	var/found = FALSE
	for(var/obj/machinery/door/airlock/D in get_turf(src))
		D.aiControlDisabled = TRUE
		found = TRUE
	if(!found)
		return "airlock AI disabler could not locate an airlock"
	return

/obj/mapping_helper/disable_camera
	name = "disable camera helper"
	icon_state = "camera"

/obj/mapping_helper/disable_camera/setup()
	var/found = FALSE
	for(var/obj/machinery/camera/C in get_turf(src))
		C.set_status(0)
		found = TRUE
	if(!found)
		return "disable camera helper could not locate a camera"
	return

/obj/mapping_helper/firedoor_spawn
	name = "firedoor spawn"
	desc = "Spawns a firedoor beneath a door on this turf."
	icon_state = "door_electronics"

/obj/mapping_helper/firedoor_spawn/setup()
	for(var/obj/machinery/door/D in get_turf(src))
		var/obj/machinery/door/firedoor/F = new /obj/machinery/door/firedoor(get_turf(src))
		F.dir = D.dir
		F.layer = D.layer + 0.01
		return
	return "firedoor spawn could not locate a door"

/obj/mapping_helper/glassware_spawn
	name = "glassware spawn"
	desc = "Spawns a large beaker (or configured glassware) on this turf."
	icon_state = "beaker"
	var/glassware_type = /obj/item/reagent_containers/glass/beaker/large

/obj/mapping_helper/glassware_spawn/setup()
	if(!ispath(glassware_type))
		return "glassware spawn has invalid glassware_type"
	new glassware_type(get_turf(src))
	return

/obj/mapping_helper/mob_spawn
	name = "mob spawn"
	desc = "Spawns a configured mob type on this turf."
	icon_state = "mob_spawner"
	var/mob_type = /mob/living/simple_animal/friendly/cat

/obj/mapping_helper/mob_spawn/setup()
	if(!ispath(mob_type))
		return "mob spawn has invalid mob_type"
	new mob_type(get_turf(src))
	return

/obj/mapping_helper/grille_spawner
	name = "grille spawner"
	desc = "Spawns a grille on this turf."
	icon_state = "grille"

/obj/mapping_helper/grille_spawner/setup()
	new /obj/structure/grille(get_turf(src))
	return

/obj/mapping_helper/atom_injector
	name = "atom injector"
	icon_state = "multitool"
	late_setup = TRUE
	var/first_match_only = TRUE
	var/target_type
	var/target_name

/obj/mapping_helper/atom_injector/setup()
	if(!check_validity())
		return "[name] has invalid configuration at ([x], [y], [z])"
	var/turf/target_turf = get_turf(src)
	if(!target_turf)
		return "[name] has no turf at ([x], [y], [z])"
	var/matches_found = 0
	for(var/atom/target in collect_contents(target_turf))
		if(target == src)
			continue
		if(target_name && target.name != target_name)
			continue
		if(target_type && !istype(target, target_type))
			continue
		inject(target)
		matches_found++
		if(first_match_only)
			return
	if(!matches_found)
		return generate_error_text()
	return

/obj/mapping_helper/atom_injector/proc/check_validity()
	if(target_type && !ispath(target_type))
		return FALSE
	return TRUE

/obj/mapping_helper/atom_injector/proc/inject(atom/target)
	return

/obj/mapping_helper/atom_injector/proc/generate_error_text()
	return "[name] found no targets at ([x], [y], [z]). First Match Only: [first_match_only ? "true" : "false"] | target type: [target_type] | target name: [target_name]"

/obj/mapping_helper/atom_injector/proc/collect_contents(atom/root)
	var/list/result = list()
	var/list/stack = list(root)
	while(length(stack))
		var/atom/current = stack[length(stack)]
		stack.len--
		for(var/atom/entry in current.contents)
			result += entry
			if(length(entry.contents))
				stack += entry
	return result

/obj/mapping_helper/atom_injector/obj_flag
	name = "obj flag injector"
	target_type = /obj
	var/inject_flags = NONE

/obj/mapping_helper/atom_injector/obj_flag/inject(atom/target)
	if(!isobj(target))
		return
	var/obj/obj_target = target
	obj_target.obj_flags |= inject_flags

/obj/mapping_helper/atom_injector/component_injector
	name = "component injector"
	var/component_type
	var/list/component_args = list()

/obj/mapping_helper/atom_injector/component_injector/check_validity()
	if(!ispath(component_type, /datum/component))
		return FALSE
	return TRUE

/obj/mapping_helper/atom_injector/component_injector/inject(atom/target)
	var/list/arguments = list(component_type)
	arguments += component_args
	target._AddComponent(arguments)

/obj/mapping_helper/atom_injector/component_injector/generate_error_text()
	. = ..()
	. += " | component type: [component_type] | component arguments: [list2params(component_args)]"

/obj/mapping_helper/atom_injector/element_injector
	name = "element injector"
	var/element_type
	var/list/element_args = list()

/obj/mapping_helper/atom_injector/element_injector/check_validity()
	if(!ispath(element_type, /datum/element))
		return FALSE
	return TRUE

/obj/mapping_helper/atom_injector/element_injector/inject(atom/target)
	var/list/arguments = list(element_type)
	arguments += element_args
	target._AddElement(arguments)

/obj/mapping_helper/atom_injector/element_injector/generate_error_text()
	. = ..()
	. += " | element type: [element_type] | element arguments: [list2params(element_args)]"

/obj/mapping_helper/atom_injector/trait_injector
	name = "trait injector"
	var/trait_name

/obj/mapping_helper/atom_injector/trait_injector/check_validity()
	if(!istext(trait_name))
		return FALSE
	if(!GLOB.trait_name_map)
		GLOB.trait_name_map = generate_trait_name_map()
	if(!GLOB.trait_name_map.Find(trait_name))
		return FALSE
	return TRUE

/obj/mapping_helper/atom_injector/trait_injector/inject(atom/target)
	ADD_TRAIT(target, trait_name, MAPPING_HELPER_TRAIT)

/obj/mapping_helper/atom_injector/trait_injector/generate_error_text()
	. = ..()
	. += " | trait name: [trait_name]"

/obj/structure/cable/smart_cable
	name = "smart power cable"
	icon_state = "0-1"
	var/connect_to_same_color = TRUE
	var/cable_color = "Yellow"
	var/has_become_cable = FALSE

/obj/structure/cable/smart_cable/Initialize()
	. = ..()
	spawn_cable()
	return .

/obj/structure/cable/smart_cable/proc/spawn_cable()
	var/passed_directions = NONE
	var/dir_count = 0
	var/turf/my_turf = get_turf(src)
	if(!my_turf)
		qdel(src)
		return
	var/obj/machinery/power/terminal/terminal_on_myturf = locate() in my_turf
	var/obj/machinery/power/smes/smes_on_myturf = locate() in my_turf
	for(var/cardinal in GLOB.cardinal)
		var/turf/step_turf = get_step(my_turf, cardinal)
		if(!step_turf)
			continue
		for(var/obj/structure/cable/smart_cable/cable_spawner in step_turf)
			if((connect_to_same_color && cable_spawner.connect_to_same_color) && (cable_color != cable_spawner.cable_color))
				continue
			if(terminal_on_myturf)
				var/obj/machinery/power/smes/smes = locate() in step_turf
				if(smes)
					var/obj/machinery/apc/apc_on_myturf = locate() in my_turf
					if(!apc_on_myturf)
						continue
			if(smes_on_myturf)
				var/obj/machinery/power/terminal/terminal = locate() in step_turf
				if(terminal)
					var/obj/machinery/apc/apc_on_step = locate() in step_turf
					if(!apc_on_step)
						continue
			dir_count++
			passed_directions |= cardinal
			break
	if(dir_count == 0)
		log_world("smart cable mapping helper failed to spawn, connected to 0 directions at [my_turf.x],[my_turf.y],[my_turf.z]")
		qdel(src)
		return
	if(dir_count <= 2)
		spawn_cable_for_direction(passed_directions)
	else
		spawn_cables_for_directions(passed_directions)
	if(dir_count > 1 && knot_desirable())
		spawn_knotty_connecting_to_directions(passed_directions)

/obj/structure/cable/smart_cable/proc/knot_desirable()
	var/turf/my_turf = get_turf(src)
	if(!my_turf)
		return FALSE
	if(locate(/obj/machinery/power/terminal, my_turf))
		return TRUE
	if(locate(/obj/structure/grille, my_turf))
		return TRUE
	if(locate(/obj/machinery/power/smes, my_turf))
		return TRUE
	if(locate(/obj/machinery/apc, my_turf))
		return TRUE
	if(locate(/obj/machinery/power/emitter, my_turf))
		return TRUE
	return FALSE

/obj/structure/cable/smart_cable/proc/resolve_cable_color()
	if(cable_color in GLOB.possible_cable_colours)
		return GLOB.possible_cable_colours[cable_color]
	var/capitalized = capitalize(cable_color)
	if(capitalized in GLOB.possible_cable_colours)
		return GLOB.possible_cable_colours[capitalized]
	return COLOR_AMBER

/obj/structure/cable/smart_cable/proc/spawn_cable_for_direction(directions)
	var/turf/my_turf = get_turf(src)
	if(!my_turf)
		return
	var/obj/structure/cable/cable
	if(has_become_cable)
		cable = new /obj/structure/cable(my_turf)
	else
		cable = src
		has_become_cable = TRUE
	if(!cable)
		return
	setup_cable(cable, directions)

/obj/structure/cable/smart_cable/proc/setup_cable(obj/structure/cable/cable, directions)
	var/nd1 = 0
	var/nd2 = 0
	if(directions & (directions - 1))
		var/list/direction_bits = list()
		for(var/cardinal in GLOB.cardinal)
			if(directions & cardinal)
				direction_bits += cardinal
		if(length(direction_bits) < 2)
			return
		nd1 = direction_bits[1]
		nd2 = direction_bits[2]
		if(nd1 > nd2)
			nd1 = direction_bits[2]
			nd2 = direction_bits[1]
	else
		nd2 = directions
	cable.color = resolve_cable_color()
	cable.d1 = nd1
	cable.d2 = nd2
	cable.update_icon()
	var/datum/powernet/PN = new()
	PN.add_cable(cable)
	cable.mergeConnectedNetworks(cable.d1)
	cable.mergeConnectedNetworks(cable.d2)
	cable.mergeConnectedNetworksOnTurf()
	if(cable.d1 & (cable.d1 - 1))
		cable.mergeDiagonalsNetworks(cable.d1)
	if(cable.d2 & (cable.d2 - 1))
		cable.mergeDiagonalsNetworks(cable.d2)

/obj/structure/cable/smart_cable/proc/spawn_cables_for_directions(directions)
	if((directions & NORTH) && (directions & EAST))
		spawn_cable_for_direction(NORTH|EAST)
	if((directions & EAST) && (directions & SOUTH))
		spawn_cable_for_direction(EAST|SOUTH)
	if((directions & SOUTH) && (directions & WEST))
		spawn_cable_for_direction(SOUTH|WEST)
	if((directions & WEST) && (directions & NORTH))
		spawn_cable_for_direction(WEST|NORTH)

/obj/structure/cable/smart_cable/proc/spawn_knotty_connecting_to_directions(directions)
	if(directions & NORTH)
		spawn_cable_for_direction(NORTH)
		return
	if(directions & SOUTH)
		spawn_cable_for_direction(SOUTH)
		return
	if(directions & EAST)
		spawn_cable_for_direction(EAST)
		return
	if(directions & WEST)
		spawn_cable_for_direction(WEST)
		return

/obj/structure/cable/smart_cable/color
	connect_to_same_color = TRUE

/obj/structure/cable/smart_cable/color/yellow
	cable_color = "Yellow"

/obj/structure/cable/smart_cable/color/red
	cable_color = "Red"

/obj/structure/cable/smart_cable/color/blue
	cable_color = "Blue"

/obj/structure/cable/smart_cable/color/green
	cable_color = "Green"

/obj/structure/cable/smart_cable/color/pink
	cable_color = "Pink"

/obj/structure/cable/smart_cable/color/orange
	cable_color = "Orange"

/obj/structure/cable/smart_cable/color/cyan
	cable_color = "Cyan"

/obj/structure/cable/smart_cable/color/white
	cable_color = "White"

/obj/structure/cable/smart_cable/color_connector
	connect_to_same_color = FALSE

/obj/structure/cable/smart_cable/color_connector/yellow
	cable_color = "Yellow"

/obj/structure/cable/smart_cable/color_connector/red
	cable_color = "Red"

/obj/structure/cable/smart_cable/color_connector/blue
	cable_color = "Blue"

/obj/structure/cable/smart_cable/color_connector/green
	cable_color = "Green"

/obj/structure/cable/smart_cable/color_connector/pink
	cable_color = "Pink"

/obj/structure/cable/smart_cable/color_connector/orange
	cable_color = "Orange"

/obj/structure/cable/smart_cable/color_connector/cyan
	cable_color = "Cyan"

/obj/structure/cable/smart_cable/color_connector/white
	cable_color = "White"

/obj/mapping_helper/airlock
	name = "airlock marker"
	late_setup = TRUE
	var/frequency = 2137
	var/master_tag = null
	var/cycle_to_external_air = FALSE
	req_access = null
	var/list/req_one_access = list(ACCESS_EXTERNAL_AIRLOCKS)
	var/role_interior = FALSE
	var/role_exterior = FALSE
	var/role_out = FALSE

/obj/mapping_helper/airlock/Initialize()
	. = ..()
	early_airlock_setup()
	return .

/obj/mapping_helper/airlock/proc/early_airlock_setup()
	return

/obj/mapping_helper/airlock/proc/get_access_list()
	return mapping_helper_access_list(req_access, req_one_access)

/obj/mapping_helper/airlock/proc/configure_airlock_door(obj/machinery/door/airlock/door, is_interior, is_exterior)
	if(!door)
		return
	door.set_frequency(frequency)
	door.req_access = get_access_list()
	door.lock()
	var/door_tag = door.id_tag
	if(is_interior)
		door_tag = MARKER_AIRLOCK_TAG_DOOR_INTERIOR
	else if(is_exterior)
		door_tag = MARKER_AIRLOCK_TAG_DOOR_EXTERIOR
	if(door_tag)
		door.id_tag = door_tag
	mapping_helper_set_radio(door, door_tag, frequency)

/obj/mapping_helper/airlock/proc/configure_airlock_sensor(obj/machinery/airlock_sensor/sensor, is_interior, is_exterior, apply_access = TRUE)
	if(!sensor)
		return
	if(apply_access)
		sensor.req_access = get_access_list()
	sensor.set_frequency(frequency)
	sensor.master_tag = MARKER_AIRLOCK_TAG_MASTER
	if(is_interior)
		sensor.id_tag = MARKER_AIRLOCK_TAG_SENSOR_INTERIOR
	else if(is_exterior)
		sensor.id_tag = MARKER_AIRLOCK_TAG_SENSOR_EXTERIOR
	else
		sensor.id_tag = MARKER_AIRLOCK_TAG_SENSOR_CHAMBER

/obj/mapping_helper/airlock/proc/configure_airlock_vent(obj/machinery/atmospherics/unary/vent_pump/pump, is_exterior, is_out)
	if(!pump)
		return
	var/pump_tag = MARKER_AIRLOCK_TAG_AIRPUMP_CHAMBER
	if(is_exterior)
		pump_tag = MARKER_AIRLOCK_TAG_AIRPUMP_OUT_EXTERNAL
	else if(is_out)
		pump_tag = MARKER_AIRLOCK_TAG_AIRPUMP_OUT_INTERNAL
	mapping_helper_set_radio(pump, pump_tag, frequency, RADIO_FROM_AIRALARM, RADIO_AIRLOCK)

/obj/mapping_helper/airlock/proc/configure_airlock_button(obj/machinery/access_button/button, is_interior, is_exterior)
	if(!button)
		return
	button.set_frequency(frequency)
	button.master_tag = MARKER_AIRLOCK_TAG_MASTER
	button.req_access = get_access_list()
	if(is_interior)
		button.command = "cycle_interior"
	else if(is_exterior)
		button.command = "cycle_exterior"

/obj/mapping_helper/airlock/proc/configure_external_controller(obj/machinery/embedded_controller/radio/airlock/controller)
	if(!controller)
		return
	controller.set_frequency(frequency)
	controller.id_tag = MARKER_AIRLOCK_TAG_MASTER
	controller.tag_airpump = MARKER_AIRLOCK_TAG_AIRPUMP_CHAMBER
	controller.tag_chamber_sensor = MARKER_AIRLOCK_TAG_SENSOR_CHAMBER
	controller.tag_exterior_sensor = MARKER_AIRLOCK_TAG_SENSOR_EXTERIOR
	controller.tag_interior_sensor = MARKER_AIRLOCK_TAG_SENSOR_INTERIOR
	controller.tag_exterior_door = MARKER_AIRLOCK_TAG_DOOR_EXTERIOR
	controller.tag_interior_door = MARKER_AIRLOCK_TAG_DOOR_INTERIOR
	controller.cycle_to_external_air = cycle_to_external_air
	controller.req_access = get_access_list()
	var/datum/computer/file/embedded_program/airlock/program = controller.program
	if(istype(program))
		mapping_helper_configure_airlock_program(program, master_tag, cycle_to_external_air)

/obj/mapping_helper/airlock/proc/configure_docking_controller(obj/machinery/embedded_controller/radio/airlock/docking_port/controller)
	if(!controller)
		return
	controller.set_frequency(frequency)
	controller.id_tag = MARKER_AIRLOCK_TAG_MASTER
	controller.tag_airpump = MARKER_AIRLOCK_TAG_AIRPUMP_CHAMBER
	controller.tag_chamber_sensor = MARKER_AIRLOCK_TAG_SENSOR_CHAMBER
	controller.tag_exterior_sensor = MARKER_AIRLOCK_TAG_SENSOR_EXTERIOR
	controller.tag_interior_sensor = MARKER_AIRLOCK_TAG_SENSOR_INTERIOR
	controller.tag_exterior_door = MARKER_AIRLOCK_TAG_DOOR_EXTERIOR
	controller.tag_interior_door = MARKER_AIRLOCK_TAG_DOOR_INTERIOR
	controller.cycle_to_external_air = cycle_to_external_air
	controller.req_access = get_access_list()
	var/datum/computer/file/embedded_program/docking/airlock/program = controller.program
	if(istype(program))
		mapping_helper_configure_docking_program(program, master_tag, cycle_to_external_air)

/obj/mapping_helper/airlock/proc/register_controller_docking_program(obj/machinery/embedded_controller/radio/airlock/docking_port/controller)
	if(!controller)
		return
	controller.id_tag = MARKER_AIRLOCK_TAG_MASTER
	var/datum/computer/file/embedded_program/docking/airlock/program = controller.program
	if(!istype(program))
		return
	if(program.id_tag && program.id_tag != master_tag && SSshuttle.docking_registry[program.id_tag] == program)
		SSshuttle.docking_registry -= program.id_tag
	program.id_tag = master_tag
	SSshuttle.docking_registry[master_tag] = program

/obj/mapping_helper/airlock/proc/get_role_flags()
	var/is_interior = role_interior || (locate(/obj/mapping_helper/airlock_role/interior) in loc)
	var/is_exterior = role_exterior || (locate(/obj/mapping_helper/airlock_role/exterior) in loc)
	var/is_out = role_out || (locate(/obj/mapping_helper/airlock_role/out) in loc)
	var/turf/our_turf = get_turf(src)
	var/stored_flags = GLOB.airlock_role_flags_by_turf[our_turf]
	if(stored_flags)
		is_interior = is_interior || (stored_flags & 1)
		is_exterior = is_exterior || (stored_flags & 2)
		is_out = is_out || (stored_flags & 4)
	return list(is_interior, is_exterior, is_out)

/obj/mapping_helper/airlock/cyclelink_helper_multi
	name = "airlock multi-cyclelink helper"
	var/cycle_id = ""

/obj/mapping_helper/airlock/cyclelink_helper_multi/setup()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		return "[name] failed to find an airlock at ([x], [y], [z])"
	if(airlock.closeOtherId)
		return "[name] at ([x], [y], [z]) tried to set closeOtherId on [airlock] but it is already set"
	airlock.closeOtherId = cycle_id
	var/turf/parent_turf = get_turf(src)
	for(var/obj/machinery/door/airlock/other in range(15, parent_turf))
		if(other == airlock || other.closeOtherId != cycle_id)
			continue
		airlock.closeOther = other
		if(!other.closeOther)
			other.closeOther = airlock
		break
	return

/obj/mapping_helper/airlock/locked
	name = "airlock lock helper"

/obj/mapping_helper/airlock/locked/setup()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		return "[name] failed to find an airlock at ([x], [y], [z])"
	if(airlock.locked)
		return "[name] at ([x], [y], [z]) tried to bolt [airlock] but it is already locked"
	airlock.locked = TRUE
	airlock.update_icon()
	return

/obj/mapping_helper/airlock/abandoned
	name = "airlock abandoned helper"

/obj/mapping_helper/airlock/abandoned/setup()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		return "[name] failed to find an airlock at ([x], [y], [z])"
	var/outcome = rand(1, 100)
	switch(outcome)
		if(1 to 9)
			var/turf/here = get_turf(src)
			here.ChangeTurf(/turf/simulated/wall)
			return
		if(9 to 11)
			airlock.lights = FALSE
			airlock.locked = TRUE
		if(12 to 15)
			airlock.locked = TRUE
		if(16 to 23)
			airlock.welded = TRUE
		if(24 to 30)
			airlock.p_open = TRUE
	airlock.update_icon()
	return

/obj/mapping_helper/airlock/cutaiwire
	name = "airlock cut ai wire helper"

/obj/mapping_helper/airlock/cutaiwire/setup()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		return "[name] failed to find an airlock at ([x], [y], [z])"
	if(!airlock.wires)
		return "[name] at ([x], [y], [z]) found an airlock without a wires datum"
	if(airlock.wires.is_cut(WIRE_AI_CONTROL))
		return "[name] at ([x], [y], [z]) tried to cut the AI wire on [airlock] but it is already cut"
	airlock.wires.cut(WIRE_AI_CONTROL)
	return

/obj/mapping_helper/airlock/autoname
	name = "airlock autoname helper"

/obj/mapping_helper/airlock/autoname/setup()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		return "[name] failed to find an airlock at ([x], [y], [z])"
	var/area/our_area = get_area(src)
	if(our_area)
		airlock.name = our_area.name
	return

/obj/mapping_helper/airlock/frequency
	name = "airlock radio frequency helper"
	var/frequency_to_set = 1380

/obj/mapping_helper/airlock/frequency/setup()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		return "[name] failed to find an airlock at ([x], [y], [z])"
	if(!frequency_to_set)
		return "[name] at ([x], [y], [z]) has no frequency_to_set"
	airlock.set_frequency(frequency_to_set)
	return

/obj/mapping_helper/airlock/frequency/airlock_control
	frequency_to_set = AIRLOCK_FREQ

/obj/mapping_helper/windoor
	name = "windoor helper"
	late_setup = TRUE

/obj/mapping_helper/windoor/setup()
	var/obj/machinery/door/window/windoor = locate(/obj/machinery/door/window) in loc
	if(!windoor)
		return "[name] failed to find a windoor at ([x], [y], [z])"
	payload(windoor)
	return

/obj/mapping_helper/windoor/proc/payload(obj/machinery/door/window/windoor)
	return

/obj/mapping_helper/paint_wall
	name = "paint wall helper"
	late_setup = TRUE
	var/wall_paint = null
	var/stripe_paint = null
	var/airlock_only = FALSE

/obj/mapping_helper/paint_wall/setup()
	for(var/obj/mapping_helper/paint_wall/paint in loc)
		if(paint == src)
			continue
		return "duplicate paint helper found at ([x], [y], [z])"
	var/did_anything = FALSE
	if(!airlock_only && istype(loc, /turf/simulated/wall))
		var/turf/simulated/wall/target_wall = loc
		if(!isnull(wall_paint))
			target_wall.paint_color = wall_paint
		if(!isnull(stripe_paint))
			target_wall.stripe_color = stripe_paint
		target_wall.update_icon()
		did_anything = TRUE
	else
		for(var/obj/machinery/door/airlock/airlock in loc)
			if(airlock_only)
				airlock.paintable |= AIRLOCK_PAINTABLE | AIRLOCK_STRIPABLE
			if(!isnull(wall_paint))
				airlock.paint_airlock(wall_paint)
			if(!isnull(stripe_paint))
				airlock.stripe_airlock(stripe_paint)
			did_anything = TRUE
	if(!did_anything)
		return "paint helper found no wall or airlock at ([x], [y], [z])"
	return

/obj/mapping_helper/paint_wall/bridge
	name = "command wall paint"
	wall_paint = COLOR_COMMAND_BLUE
	stripe_paint = COLOR_SILVER

/obj/mapping_helper/paint_wall/medical
	name = "medical wall paint"
	wall_paint = COLOR_PALE_BLUE_GRAY
	stripe_paint = COLOR_WHITE

/obj/mapping_helper/paint_wall/daedalus
	name = "engineering wall paint"
	wall_paint = COLOR_GRAY
	stripe_paint = COLOR_BLUE_GRAY

/obj/mapping_helper/paint_wall/priapus
	name = "science wall paint"
	wall_paint = COLOR_PURPLE_GRAY
	stripe_paint = COLOR_SILVER

/obj/mapping_helper/paint_wall/centcom
	name = "central command wall paint"
	wall_paint = COLOR_GREEN_GRAY
	stripe_paint = COLOR_GOLD

/obj/mapping_helper/paint_wall/fill
	name = "airlock fill paint"
	airlock_only = TRUE

/obj/mapping_helper/paint_wall/fill/black
	wall_paint = COLOR_GRAY20

/obj/mapping_helper/paint_wall/fill/blue
	wall_paint = COLOR_BLUE_GRAY

/obj/mapping_helper/paint_wall/fill/paleblue
	wall_paint = COLOR_PALE_BLUE_GRAY

/obj/mapping_helper/paint_wall/fill/dark_blue
	wall_paint = COLOR_DARK_BLUE_GRAY

/obj/mapping_helper/paint_wall/fill/dark_green
	wall_paint = COLOR_DARK_GREEN_GRAY

/obj/mapping_helper/paint_wall/fill/green
	wall_paint = COLOR_GREEN_GRAY

/obj/mapping_helper/paint_wall/fill/lime
	wall_paint = COLOR_PALE_GREEN_GRAY

/obj/mapping_helper/paint_wall/fill/yellow
	wall_paint = COLOR_BROWN

/obj/mapping_helper/paint_wall/fill/beige
	wall_paint = COLOR_BEIGE

/obj/mapping_helper/paint_wall/fill/red
	wall_paint = COLOR_RED_GRAY

/obj/mapping_helper/paint_wall/fill/pink
	wall_paint = COLOR_PALE_RED_GRAY

/obj/mapping_helper/paint_wall/fill/purple
	wall_paint = COLOR_PURPLE_GRAY

/obj/mapping_helper/paint_wall/fill/mauve
	wall_paint = COLOR_PALE_PURPLE_GRAY

/obj/mapping_helper/paint_wall/fill/orange
	wall_paint = COLOR_DARK_ORANGE

/obj/mapping_helper/paint_wall/fill/brown
	wall_paint = COLOR_DARK_BROWN

/obj/mapping_helper/paint_wall/fill/white
	wall_paint = COLOR_WHITE

/obj/mapping_helper/paint_wall/fill/grey
	wall_paint = COLOR_GRAY

/obj/mapping_helper/paint_wall/stripe
	name = "airlock stripe paint"
	airlock_only = TRUE

/obj/mapping_helper/paint_wall/stripe/gold
	stripe_paint = COLOR_GOLD

/obj/mapping_helper/paint_wall/stripe/black
	stripe_paint = COLOR_GRAY20

/obj/mapping_helper/paint_wall/stripe/blue
	stripe_paint = COLOR_BLUE_GRAY

/obj/mapping_helper/paint_wall/stripe/paleblue
	stripe_paint = COLOR_PALE_BLUE_GRAY

/obj/mapping_helper/paint_wall/stripe/dark_blue
	stripe_paint = COLOR_DARK_BLUE_GRAY

/obj/mapping_helper/paint_wall/stripe/dark_green
	stripe_paint = COLOR_DARK_GREEN_GRAY

/obj/mapping_helper/paint_wall/stripe/green
	stripe_paint = COLOR_GREEN_GRAY

/obj/mapping_helper/paint_wall/stripe/lime
	stripe_paint = COLOR_PALE_GREEN_GRAY

/obj/mapping_helper/paint_wall/stripe/yellow
	stripe_paint = COLOR_BROWN

/obj/mapping_helper/paint_wall/stripe/beige
	stripe_paint = COLOR_BEIGE

/obj/mapping_helper/paint_wall/stripe/red
	stripe_paint = COLOR_RED_GRAY

/obj/mapping_helper/paint_wall/stripe/pink
	stripe_paint = COLOR_PALE_RED_GRAY

/obj/mapping_helper/paint_wall/stripe/purple
	stripe_paint = COLOR_PURPLE_GRAY

/obj/mapping_helper/paint_wall/stripe/mauve
	stripe_paint = COLOR_PALE_PURPLE_GRAY

/obj/mapping_helper/paint_wall/stripe/orange
	stripe_paint = COLOR_DARK_ORANGE

/obj/mapping_helper/paint_wall/stripe/brown
	stripe_paint = COLOR_DARK_BROWN

/obj/mapping_helper/paint_wall/stripe/white
	stripe_paint = COLOR_WHITE

/obj/mapping_helper/paint_wall/stripe/grey
	stripe_paint = COLOR_GRAY

/obj/mapping_helper/broken_floor
	name = "broken floor"
	late_setup = TRUE

/obj/mapping_helper/broken_floor/setup()
	var/turf/T = get_turf(src)
	var/turf/simulated/floor/floor = T
	if(!istype(floor))
		return "broken floor helper placed on non-simulated floor turf ([T ? T.type : "null"])"
	floor.break_tile()
	return

/obj/mapping_helper/burnt_floor
	name = "burnt floor"
	late_setup = TRUE

/obj/mapping_helper/burnt_floor/setup()
	var/turf/T = get_turf(src)
	var/turf/simulated/floor/floor = T
	if(!istype(floor))
		return "burnt floor helper placed on non-simulated floor turf ([T ? T.type : "null"])"
	floor.burn_tile()
	return

/obj/mapping_helper/lightsout
	name = "lights-out helper"
	late_setup = TRUE

/obj/mapping_helper/lightsout/setup()
	var/area/A = get_area(src)
	if(!A)
		return "lights-out helper has no area at ([x], [y], [z])"
	A.set_lightswitch(FALSE)
	return

/obj/mapping_helper/dead_body_placer
	name = "dead body placer"
	late_setup = TRUE
	var/bodycount = 2

/obj/mapping_helper/dead_body_placer/setup()
	var/area/my_area = get_area(src)
	if(!my_area)
		return "dead body placer has no area at ([x], [y], [z])"
	var/list/trays = list()
	for(var/turf/area_turf in get_area_turfs(my_area))
		for(var/obj/structure/morgue/tray in area_turf)
			trays += tray
	if(!length(trays))
		return "[name] at ([x], [y], [z]) could not find any morgues"
	for(var/i = 1 to bodycount)
		var/obj/structure/morgue/tray = pick(trays)
		var/mob/living/carbon/human/body = new /mob/living/carbon/human(tray)
		body.death()
		for(var/obj/item/organ/internal/organ in body.internal_organs.Copy())
			if(prob(40))
				qdel(organ)
		tray.update()
	return

/obj/mapping_helper/atom_injector/custom_icon
	name = "custom icon injector"
	var/target_variable = "icon"
	var/icon_url
	var/icon_file

/obj/mapping_helper/atom_injector/custom_icon/check_validity()
	if(!istext(icon_url) || !length(icon_url))
		return FALSE
	var/static/list/icon_cache = list()
	if(icon_cache[icon_url])
		icon_file = icon_cache[icon_url]
		return TRUE
	log_asset("Custom Icon Helper fetching dmi from: [icon_url]")
	var/datum/http_request/request = new()
	var/file_name = "tmp/custom_map_icon.dmi"
	request.prepare(RUSTG_HTTP_METHOD_GET, icon_url, "", "", file_name)
	request.execute_blocking()
	var/datum/http_response/response = request.into_response()
	if(response.errored || response.status_code != 200)
		return FALSE
	var/icon/new_icon = new(file_name)
	icon_cache[icon_url] = new_icon
	icon_file = new_icon
	return TRUE

/obj/mapping_helper/atom_injector/custom_icon/inject(atom/target)
	target.vars[target_variable] = icon_file

/obj/mapping_helper/atom_injector/custom_icon/generate_error_text()
	. = ..()
	. += " | target variable: [target_variable] | icon url: [icon_url]"

/obj/mapping_helper/atom_injector/custom_sound
	name = "custom sound injector"
	var/target_variable = "hitsound"
	var/sound_url
	var/sound_file

/obj/mapping_helper/atom_injector/custom_sound/check_validity()
	if(!istext(sound_url) || !length(sound_url))
		return FALSE
	var/static/list/sound_cache = list()
	if(sound_cache[sound_url])
		sound_file = sound_cache[sound_url]
		return TRUE
	log_asset("Custom Sound Helper fetching sound from: [sound_url]")
	var/datum/http_request/request = new()
	var/file_name = "tmp/custom_map_sound.ogg"
	request.prepare(RUSTG_HTTP_METHOD_GET, sound_url, "", "", file_name)
	request.execute_blocking()
	var/datum/http_response/response = request.into_response()
	if(response.errored || response.status_code != 200)
		return FALSE
	var/sound/new_sound = new(file_name)
	sound_cache[sound_url] = new_sound
	sound_file = new_sound
	return TRUE

/obj/mapping_helper/atom_injector/custom_sound/inject(atom/target)
	target.vars[target_variable] = sound_file

/obj/mapping_helper/atom_injector/custom_sound/generate_error_text()
	. = ..()
	. += " | target variable: [target_variable] | sound url: [sound_url]"

/obj/mapping_helper/access_spawn/brig
	access_list = list(ACCESS_BRIG)

/obj/mapping_helper/access_spawn/armory
	access_list = list(ACCESS_ARMORY)

/obj/mapping_helper/access_spawn/forensics
	access_list = list(ACCESS_FORENSICS_LOCKERS)

/obj/mapping_helper/access_spawn/medical_equip
	access_list = list(ACCESS_MEDICAL_EQUIP)

/obj/mapping_helper/access_spawn/morgue
	access_list = list(ACCESS_MORGUE)

/obj/mapping_helper/access_spawn/robotics
	access_list = list(ACCESS_ROBOTICS)

/obj/mapping_helper/access_spawn/chemistry
	access_list = list(ACCESS_CHEMISTRY)

/obj/mapping_helper/access_spawn/cargo
	access_list = list(ACCESS_CARGO)

/obj/mapping_helper/access_spawn/engine_equip
	access_list = list(ACCESS_ENGINE_EQUIP)

/obj/mapping_helper/access_spawn/engine_core
	access_list = list(ACCESS_ENGINE)

/obj/mapping_helper/access_spawn/atmospherics
	access_list = list(ACCESS_ATMOSPHERICS)

/obj/mapping_helper/access_spawn/construction
	access_list = list(ACCESS_CONSTRUCTION)

/obj/mapping_helper/access_spawn/mining
	access_list = list(ACCESS_MINING)

/obj/mapping_helper/access_spawn/research
	access_list = list(ACCESS_RESEARCH)

/obj/mapping_helper/access_spawn/gateway
	access_list = list(ACCESS_GATEWAY)

/obj/mapping_helper/access_spawn/maint
	access_list = list(ACCESS_MAINT_TUNNELS)

/obj/mapping_helper/access_spawn/chapel_office
	access_list = list(ACCESS_CHAPEL_OFFICE)

/obj/mapping_helper/access_spawn/tech_storage
	access_list = list(ACCESS_TECH_STORAGE)

/obj/mapping_helper/access_spawn/bar
	access_list = list(ACCESS_BAR)

/obj/mapping_helper/access_spawn/janitor
	access_list = list(ACCESS_JANITOR)

/obj/mapping_helper/access_spawn/crematorium
	access_list = list(ACCESS_CREMATORIUM)

/obj/mapping_helper/access_spawn/kitchen
	access_list = list(ACCESS_KITCHEN)

/obj/mapping_helper/access_spawn/hydroponics
	access_list = list(ACCESS_HYDROPONICS)

/obj/mapping_helper/floor_burner
	name = "floor burner"
	late_setup = TRUE

/obj/mapping_helper/floor_burner/setup()
	var/turf/T = get_turf(src)
	var/turf/simulated/floor/floor = T
	if(!istype(floor))
		return "floor burner placed on non-simulated floor turf ([T ? T.type : "null"])"
	if(!floor.flooring || !(floor.flooring.flags & TURF_CAN_BURN))
		return "floor burner placed on unburnable floor ([T.type])"
	floor.burn_tile()
	return

/obj/mapping_helper/floor_damager
	name = "floor damager"
	late_setup = TRUE

/obj/mapping_helper/floor_damager/setup()
	var/turf/T = get_turf(src)
	var/turf/simulated/floor/floor = T
	if(!istype(floor))
		return "floor damager placed on non-simulated floor turf ([T ? T.type : "null"])"
	if(!floor.flooring || !(floor.flooring.flags & TURF_CAN_BREAK))
		return "floor damager placed on unbreakable floor ([T.type])"
	floor.break_tile()
	return

/obj/mapping_helper/airlock_cycler
	name = "airlock cycler linkage"
	late_setup = TRUE
	var/cycle_id = ""
	var/enter_id = ""

/obj/mapping_helper/airlock_cycler/setup()
	if(!cycle_id)
		return "[name] has no cycle_id set"
	var/turf/T = get_turf(src)
	var/door_found = FALSE
	for(var/obj/machinery/door/airlock/D in T)
		D.closeOtherId = cycle_id
		GLOB.airlock_cycler_enter_ids[D] = enter_id
		door_found = TRUE
	if(!door_found)
		return "[name] at ([x], [y], [z]) could not find an airlock"
	var/list/group = list()
	for(var/obj/machinery/door/airlock/D in range(15, T))
		if(D.closeOtherId == cycle_id)
			group += D
	for(var/i = 1 to length(group))
		var/obj/machinery/door/airlock/D = group[i]
		var/my_enter = GLOB.airlock_cycler_enter_ids[D] || ""
		if(D.closeOther)
			var/existing_enter = GLOB.airlock_cycler_enter_ids[D.closeOther] || ""
			if(my_enter && existing_enter && my_enter == existing_enter)
				D.closeOther = null
		if(D.closeOther)
			continue
		for(var/j = 1 to length(group))
			var/obj/machinery/door/airlock/other = group[j]
			if(other == D)
				continue
			var/other_enter = GLOB.airlock_cycler_enter_ids[other] || ""
			if(my_enter && other_enter && my_enter == other_enter)
				continue
			D.closeOther = other
			if(!other.closeOther)
				other.closeOther = D
			break
	return

/obj/mapping_helper/button
	name = "door button helper"
	late_setup = TRUE
	var/id = "FIXME"
	var/use_area_name = FALSE
	var/do_pair = FALSE
	var/list/valid_types = list(/obj/machinery/button, /obj/machinery/door/airlock, /obj/machinery/door/blast)

/obj/mapping_helper/button/setup()
	var/turf/T = get_turf(src)
	if(!T)
		return "[name] has no turf at ([x], [y], [z])"
	var/object_found = FALSE
	var/target_id = id
	if(use_area_name)
		var/area/A = get_area(T)
		target_id = ckey(A?.name)
	else if(do_pair)
		target_id = "AUTO_[T.x]_[T.y]"
	for(var/obj/O in T)
		if(!is_type_in_list(O, valid_types))
			continue
		set_machine_id(O, target_id)
		object_found = TRUE
	if(do_pair)
		var/turf/facing = get_step(T, dir)
		if(facing)
			for(var/obj/O in facing)
				if(is_type_in_list(O, valid_types) && !istype(O, /obj/machinery/button))
					set_machine_id(O, target_id)
	if(!object_found)
		return "[name] at ([x], [y], [z]) could not locate any target machinery"
	return

/obj/mapping_helper/button/proc/set_machine_id(atom/target, new_id)
	if(!istype(target, /obj/machinery))
		return
	var/obj/machinery/machine = target
	mapping_helper_set_radio(machine, new_id)

/obj/mapping_helper/button/area
	name = "area-name door button helper"
	use_area_name = TRUE

/obj/mapping_helper/button/pair
	name = "pair door button helper"
	do_pair = TRUE

/obj/mapping_helper/airlock_role
	name = "airlock marker helper"
	late_setup = TRUE
	var/role_flag = 0

/obj/mapping_helper/airlock_role/proc/apply_role(obj/mapping_helper/airlock/airlock_marker)
	return

/obj/mapping_helper/airlock_role/setup()
	var/turf/our_turf = get_turf(src)
	if(our_turf && role_flag)
		GLOB.airlock_role_flags_by_turf[our_turf] |= role_flag
	for(var/obj/mapping_helper/airlock/airlock_marker in loc)
		apply_role(airlock_marker)
	return

/obj/mapping_helper/airlock_role/exterior
	name = "airlock marker helper (exterior/outside/vacuum)"
	role_flag = 2

/obj/mapping_helper/airlock_role/exterior/apply_role(obj/mapping_helper/airlock/airlock_marker)
	airlock_marker.role_exterior = TRUE

/obj/mapping_helper/airlock_role/interior
	name = "airlock marker helper (interior/inside/pressurized)"
	role_flag = 1

/obj/mapping_helper/airlock_role/interior/apply_role(obj/mapping_helper/airlock/airlock_marker)
	airlock_marker.role_interior = TRUE

/obj/mapping_helper/airlock_role/out
	name = "airlock marker helper (chamber, out pump)"
	role_flag = 4

/obj/mapping_helper/airlock_role/out/apply_role(obj/mapping_helper/airlock/airlock_marker)
	airlock_marker.role_out = TRUE

/obj/mapping_helper/airlock/external
	name = "external airlock marker"

/obj/mapping_helper/airlock/external/setup()
	if(!master_tag || !frequency)
		return "[name] at ([x], [y], [z]) requires master_tag and frequency"
	var/list/roles = get_role_flags()
	var/is_interior = roles[1]
	var/is_exterior = roles[2]
	var/is_out = roles[3]
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/embedded_controller/radio/airlock/advanced_airlock_controller))
			configure_external_controller(thing)
			continue
		if(istype(thing, /obj/machinery/embedded_controller/radio/airlock/airlock_controller))
			configure_external_controller(thing)
			continue
		if(istype(thing, /obj/machinery/door/airlock))
			configure_airlock_door(thing, is_interior, is_exterior)
			continue
		if(istype(thing, /obj/machinery/airlock_sensor))
			configure_airlock_sensor(thing, is_interior, is_exterior)
			continue
		if(istype(thing, /obj/machinery/atmospherics/unary/vent_pump))
			configure_airlock_vent(thing, is_exterior, is_out)
			continue
		if(istype(thing, /obj/machinery/access_button))
			configure_airlock_button(thing, is_interior, is_exterior)
			continue
	return

/obj/mapping_helper/airlock/docking
	name = "docking airlock marker"
	frequency = 1380
	master_tag = null
	var/landmark_tag = null

/obj/mapping_helper/airlock/docking/early_airlock_setup()
	if(!master_tag || !SSshuttle)
		return
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/embedded_controller/radio/airlock/docking_port))
			register_controller_docking_program(thing)

/obj/mapping_helper/airlock/docking/proc/link_docking_landmark(obj/effect/shuttle_landmark/landmark)
	if(!landmark || !master_tag || !SSshuttle)
		return
	var/datum/computer/file/embedded_program/docking/controller_program = SSshuttle.docking_registry[MARKER_AIRLOCK_TAG_MASTER]
	if(!controller_program)
		return
	if(isnull(landmark.docking_controller))
		landmark.docking_controller = controller_program
	else if(istext(landmark.docking_controller))
		landmark.docking_controller = MARKER_AIRLOCK_TAG_MASTER
	else
		landmark.docking_controller = controller_program

/obj/mapping_helper/airlock/docking/setup()
	if(!master_tag || !frequency || !landmark_tag)
		return "[name] at ([x], [y], [z]) requires master_tag, frequency and landmark_tag"
	var/list/roles = get_role_flags()
	var/is_interior = roles[1]
	var/is_exterior = roles[2]
	var/is_out = roles[3]
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/embedded_controller/radio/airlock/docking_port))
			configure_docking_controller(thing)
			if(SSshuttle.registered_shuttle_landmarks[landmark_tag])
				var/obj/effect/shuttle_landmark/landmark = SSshuttle.registered_shuttle_landmarks[landmark_tag]
				link_docking_landmark(landmark)
			continue
		if(istype(thing, /obj/effect/shuttle_landmark))
			link_docking_landmark(thing)
			continue
		if(istype(thing, /obj/machinery/door/airlock))
			configure_airlock_door(thing, is_interior, is_exterior)
			continue
		if(istype(thing, /obj/machinery/airlock_sensor))
			configure_airlock_sensor(thing, is_interior, is_exterior)
			continue
		if(istype(thing, /obj/machinery/atmospherics/unary/vent_pump))
			configure_airlock_vent(thing, is_exterior, is_out)
			continue
		if(istype(thing, /obj/machinery/access_button))
			configure_airlock_button(thing, is_interior, is_exterior)
			continue
	return

/obj/mapping_helper/airlock/shuttle
	name = "shuttle docking airlock marker"
	frequency = 1380
	master_tag = null
	var/shuttle_tag = null
	var/link_attempts = 0
	var/shuttle_link_pending = FALSE

/obj/mapping_helper/airlock/shuttle/early_airlock_setup()
	if(!master_tag || !SSshuttle)
		return
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/embedded_controller/radio/airlock/docking_port))
			register_controller_docking_program(thing)

/obj/mapping_helper/airlock/shuttle/proc/link_shuttle_datum()
	if(!shuttle_tag || !master_tag || !SSshuttle)
		return FALSE
	var/datum/shuttle/autodock/shuttle = SSshuttle.shuttles[shuttle_tag]
	if(!istype(shuttle))
		return FALSE
	shuttle.dock_target = MARKER_AIRLOCK_TAG_MASTER
	shuttle.current_dock_target = MARKER_AIRLOCK_TAG_MASTER
	var/datum/computer/file/embedded_program/docking/controller_program = SSshuttle.docking_registry[MARKER_AIRLOCK_TAG_MASTER]
	if(istype(controller_program))
		shuttle.shuttle_docking_controller = controller_program
	return TRUE

/obj/mapping_helper/airlock/shuttle/proc/retry_link_shuttle_datum()
	if(QDELETED(src))
		return
	if(link_shuttle_datum())
		qdel(src)
		return
	if(link_attempts >= 30)
		qdel(src)
		return
	link_attempts++
	addtimer(CALLBACK(src, PROC_REF(retry_link_shuttle_datum)), 1 SECONDS)

/obj/mapping_helper/airlock/shuttle/setup()
	if(!master_tag || !frequency || !shuttle_tag)
		return "[name] at ([x], [y], [z]) requires master_tag, frequency and shuttle_tag"
	var/list/roles = get_role_flags()
	var/is_interior = roles[1]
	var/is_exterior = roles[2]
	var/is_out = roles[3]
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/embedded_controller/radio/airlock/docking_port))
			configure_docking_controller(thing)
			link_shuttle_datum()
			continue
		if(istype(thing, /obj/machinery/door/airlock))
			configure_airlock_door(thing, is_interior, is_exterior)
			continue
		if(istype(thing, /obj/machinery/airlock_sensor))
			configure_airlock_sensor(thing, is_interior, is_exterior, FALSE)
			continue
		if(istype(thing, /obj/machinery/atmospherics/unary/vent_pump))
			configure_airlock_vent(thing, is_exterior, is_out)
			continue
		if(istype(thing, /obj/machinery/access_button))
			configure_airlock_button(thing, is_interior, is_exterior)
			continue
	if(!link_shuttle_datum())
		shuttle_link_pending = TRUE
		addtimer(CALLBACK(src, PROC_REF(retry_link_shuttle_datum)), 1 SECONDS)
	return

/obj/mapping_helper/airlock/shuttle/LateInitialize()
	var/result = setup()
	if(istext(result))
		log_world("mapping_helper: [result]")
	if(!shuttle_link_pending)
		qdel(src)

/obj/mapping_helper/button_control
	name = "button control marker"
	late_setup = TRUE
	var/master_tag = null
	var/tag_prefix = "button control marker"

/obj/mapping_helper/button_control/Initialize()
	if(!master_tag)
		master_tag = "[tag_prefix] with area tag: [get_area(src)]"
	return ..()

/obj/mapping_helper/button_control/window_tint
	name = "window tint button control marker"
	tag_prefix = "window tint control marker"

/obj/mapping_helper/button_control/window_tint/setup()
	if(!master_tag)
		return "[name] at ([x], [y], [z]) requires master_tag"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/button/windowtint))
			var/obj/machinery/button/windowtint/button = thing
			button.id = master_tag
			continue
		if(istype(thing, /obj/structure/window))
			var/obj/structure/window/tinted_window = thing
			if(tinted_window.polarized)
				tinted_window.id = master_tag
			continue
	return

/obj/mapping_helper/button_control/shutter
	name = "shutter button control marker"
	tag_prefix = "shutter control marker"

/obj/mapping_helper/button_control/shutter/setup()
	if(!master_tag)
		return "[name] at ([x], [y], [z]) requires master_tag"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/button/blast_door))
			mapping_helper_set_radio(thing, master_tag)
			continue
		if(istype(thing, /obj/machinery/door/blast/shutters))
			mapping_helper_set_radio(thing, master_tag)
			continue
	return

/obj/mapping_helper/button_control/blast_door
	name = "blast door button control marker"
	tag_prefix = "blast door control marker"

/obj/mapping_helper/button_control/blast_door/setup()
	if(!master_tag)
		return "[name] at ([x], [y], [z]) requires master_tag"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/button/blast_door))
			mapping_helper_set_radio(thing, master_tag)
			continue
		if(istype(thing, /obj/machinery/door/blast/regular))
			mapping_helper_set_radio(thing, master_tag)
			continue
	return

/obj/mapping_helper/button_control/airlock
	name = "airlock button control marker"
	tag_prefix = "airlock button control marker"

/obj/mapping_helper/button_control/airlock/open
	name = "airlock open button control marker"
	tag_prefix = "airlock open control marker"

/obj/mapping_helper/button_control/airlock/open/setup()
	if(!master_tag)
		return "[name] at ([x], [y], [z]) requires master_tag"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/button/alternate/door))
			mapping_helper_set_radio(thing, master_tag)
			continue
		if(istype(thing, /obj/machinery/door/airlock))
			mapping_helper_set_radio(thing, master_tag)
			continue
	return

/obj/mapping_helper/button_control/airlock/bolts
	name = "airlock bolts button control marker"
	tag_prefix = "airlock bolts control marker"

/obj/mapping_helper/button_control/airlock/bolts/setup()
	if(!master_tag)
		return "[name] at ([x], [y], [z]) requires master_tag"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/button/alternate/door/bolts))
			mapping_helper_set_radio(thing, master_tag)
			continue
		if(istype(thing, /obj/machinery/door/airlock))
			mapping_helper_set_radio(thing, master_tag)
			continue
	return

/obj/mapping_helper/mining_conveyor
	name = "mining conveyor marker"
	late_setup = TRUE
	var/master_tag = null

/obj/mapping_helper/mining_conveyor/Initialize()
	if(!master_tag)
		master_tag = "mining conveyor marker with area tag: [get_area(src)]"
	return ..()

/obj/mapping_helper/mining_conveyor/setup()
	if(!master_tag)
		return "[name] at ([x], [y], [z]) requires master_tag"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/conveyor))
			mapping_helper_assign_conveyor_id(thing, master_tag)
			continue
		if(istype(thing, /obj/machinery/conveyor_switch))
			mapping_helper_assign_conveyor_switch_id(thing, master_tag)
			continue
	mapping_helper_link_mining_equipment(get_turf(src))
	return

/obj/mapping_helper/large_tank
	name = "large tank marker"
	late_setup = TRUE
	var/frequency = 2199
	var/master_tag = null

/obj/mapping_helper/large_tank/Initialize()
	if(!master_tag)
		master_tag = "large tank marker with area tag: [get_area(src)]"
	return ..()

/obj/mapping_helper/large_tank/setup()
	if(!master_tag || !frequency)
		return "[name] at ([x], [y], [z]) requires master_tag and frequency"
	for(var/thing in loc)
		if(istype(thing, /obj/machinery/computer/air_control))
			var/obj/machinery/computer/air_control/control = thing
			control.set_frequency(frequency)
			control.input_tag = MARKER_LARGE_TANK_TAG_INJECTOR
			control.output_tag = MARKER_LARGE_TANK_TAG_PUMP
			control.sensor_tag = MARKER_LARGE_TANK_TAG_SENSOR
			control.sensor_name = "Tank"
			continue
		if(istype(thing, /obj/machinery/air_sensor))
			mapping_helper_set_radio(thing, MARKER_LARGE_TANK_TAG_SENSOR, frequency, null, RADIO_ATMOSIA)
			continue
		if(istype(thing, /obj/machinery/atmospherics/unary/outlet_injector))
			var/obj/machinery/atmospherics/unary/outlet_injector/injector = thing
			injector.id = MARKER_LARGE_TANK_TAG_INJECTOR
			injector.set_frequency(frequency)
			continue
		if(istype(thing, /obj/machinery/atmospherics/unary/vent_pump))
			mapping_helper_set_radio(thing, MARKER_LARGE_TANK_TAG_PUMP, frequency, RADIO_ATMOSIA, RADIO_ATMOSIA)
			continue
	return

/obj/mapping_helper/landing_zone_border
	name = "landing zone border marker"

/obj/mapping_helper/landing_zone_border/setup()
	var/turf/T = get_turf(src)
	if(!T)
		return "[name] has no turf at ([x], [y], [z])"
	GLOB.landing_zone_borders[T] = TRUE
	return

/obj/mapping_helper/mark_good
	name = "GOOD"

/obj/mapping_helper/mark_acceptable
	name = "ACCEPTABLE"

/obj/mapping_helper/mark_bad
	name = "BAD"

/obj/mapping_helper/ruler_tiles_3
	name = "ruler, three tiles long"
	pixel_x = -32
	pixel_y = -32

#define HALF_X	round((tiles_in_x_direction - 1) * 0.5)
#define HALF_Y	round((tiles_in_y_direction - 1) * 0.5)
#define CHAMBER_LONG	1
#define CHAMBER_SQUARE	2
#define CHAMBER_BIGGER	3
#define DOOR_NORMAL_PLACEMENT 1
#define DOOR_FLIPPED_PLACEMENT 2

#define AIRPUMP_TAG		"[id_to_link]_pump"
#define SENSOR_TAG		"[id_to_link]_sensor"
#define OUTER_DOOR_TAG	"[id_to_link]_outer"
#define INNER_DOOR_TAG	"[id_to_link]_inner"

/obj/mapping_helper/airlock_spawner
	name = "1 by 1 airlock spawner (interior north, exterior south)"
	desc = "If you can see this, there's probably a missing airlock here. Better tell an admin and report this on the github."
	var/interior_direction = NORTH
	var/exterior_direction = SOUTH
	var/opposite_interior_direction
	var/interior_direction_cw
	var/interior_direction_ccw
	var/north_or_south_interior
	var/north_or_south_exterior
	var/tiles_in_x_direction = 1
	var/tiles_in_y_direction = 1
	var/id_to_link
	var/radio_frequency = 1379
	var/list/required_access = list(ACCESS_EXTERNAL_AIRLOCKS)
	var/door_name = "external access"
	var/door_type = /obj/machinery/door/airlock/external
	var/one_door_interior
	var/one_door_exterior

/obj/mapping_helper/airlock_spawner/setup()
	forceMove(locate(x + 1, y + 1, z))
	opposite_interior_direction = turn(interior_direction, 180)
	interior_direction_cw = turn(interior_direction, 90)
	interior_direction_ccw = turn(interior_direction, 270)
	if(interior_direction == NORTH || interior_direction == SOUTH)
		north_or_south_interior = TRUE
	if(exterior_direction == NORTH || exterior_direction == SOUTH)
		north_or_south_exterior = TRUE
	id_to_link = "[loc.x-loc.y-loc.z]"
	var/turf/turf_interior = get_airlock_location(interior_direction)
	var/turf/turf_exterior = get_airlock_location(exterior_direction)
	handle_door_creation(turf_interior, TRUE, one_door_interior)
	handle_door_creation(turf_exterior, FALSE, one_door_exterior)
	handle_pipes_creation(turf_interior)
	handle_control_placement()
	return

/obj/mapping_helper/airlock_spawner/proc/get_airlock_location(desired_direction)
	var/turf/T
	switch(desired_direction)
		if(NORTH)
			T = locate(x + HALF_X, y + tiles_in_y_direction, z)
		if(SOUTH)
			T = locate(x + HALF_X, y - 1, z)
		if(EAST)
			T = locate(x + tiles_in_x_direction, y + HALF_Y, z)
		if(WEST)
			T = locate(x - 1, y + HALF_Y, z)
	return T

/obj/mapping_helper/airlock_spawner/proc/handle_door_creation(turf/T, is_this_an_interior_airlock, one_door_only)
	var/obj/machinery/door/airlock/A
	if(one_door_only != DOOR_FLIPPED_PLACEMENT)
		A = new door_type(T)
		handle_door_stuff(A, is_this_an_interior_airlock)
	var/obj/machinery/access_button/the_button = spawn_button(T, is_this_an_interior_airlock ? interior_direction : exterior_direction, is_this_an_interior_airlock)
	if(one_door_only == DOOR_NORMAL_PLACEMENT)
		return
	if(!(tiles_in_x_direction % 2) && (is_this_an_interior_airlock && north_or_south_interior || !is_this_an_interior_airlock && north_or_south_exterior))
		A = new door_type(get_step(T, EAST))
		handle_door_stuff(A, is_this_an_interior_airlock)
		if(one_door_only == DOOR_FLIPPED_PLACEMENT)
			the_button.forceMove(get_step(the_button, EAST))
	else if(!(tiles_in_y_direction % 2) && (is_this_an_interior_airlock && !north_or_south_interior || !is_this_an_interior_airlock && !north_or_south_exterior))
		A = new door_type(get_step(T, NORTH))
		handle_door_stuff(A, is_this_an_interior_airlock)
		if(one_door_only == DOOR_FLIPPED_PLACEMENT)
			the_button.forceMove(get_step(the_button, NORTH))
	var/target_door_dir
	if((interior_direction & (EAST|WEST)) || (exterior_direction & (EAST|WEST)))
		target_door_dir = EAST
	else
		target_door_dir = NORTH
	if(A)
		A.setDir(target_door_dir)
		A.update_connections(1)
		A.update_icon()

/obj/mapping_helper/airlock_spawner/proc/handle_door_stuff(obj/machinery/door/airlock/A, is_this_an_interior_airlock)
	A.set_frequency(radio_frequency)
	A.id_tag = is_this_an_interior_airlock ? INNER_DOOR_TAG : OUTER_DOOR_TAG
	A.req_access = required_access ? required_access.Copy() : null
	A.name = door_name
	A.lock()

/obj/mapping_helper/airlock_spawner/proc/spawn_button(turf/T, some_direction, is_this_an_interior_airlock)
	var/obj/machinery/access_button/the_button = new(T)
	the_button.master_tag = id_to_link
	the_button.set_frequency(radio_frequency)
	switch(some_direction)
		if(NORTH)
			the_button.pixel_x -= 25
			the_button.pixel_y = 7
		if(EAST)
			the_button.pixel_x = 7
			the_button.pixel_y = -25
		if(SOUTH)
			the_button.pixel_x -= 25
			the_button.pixel_y -= 7
		if(WEST)
			the_button.pixel_x -= 7
			the_button.pixel_y -= 25
	the_button.req_access = required_access ? required_access.Copy() : null
	if(is_this_an_interior_airlock)
		the_button.command = "cycle_interior"
	else
		the_button.command = "cycle_exterior"
	return the_button

/obj/mapping_helper/airlock_spawner/proc/handle_control_placement()
	var/turf/T = get_turf(src)
	var/obj/machinery/airlock_sensor/AS = new(T)
	var/obj/machinery/embedded_controller/radio/airlock/airlock_controller/AC = new(T)
	AC.id_tag = id_to_link
	AC.tag_exterior_door = OUTER_DOOR_TAG
	AC.tag_interior_door = INNER_DOOR_TAG
	AC.tag_airpump = AIRPUMP_TAG
	AC.tag_chamber_sensor = SENSOR_TAG
	AC.req_access = required_access ? required_access.Copy() : null
	AC.set_frequency(radio_frequency)
	var/datum/computer/file/embedded_program/airlock/program = AC.program
	if(istype(program))
		program.id_tag = id_to_link
		program.tag_exterior_door = OUTER_DOOR_TAG
		program.tag_interior_door = INNER_DOOR_TAG
		program.tag_airpump = AIRPUMP_TAG
		program.tag_chamber_sensor = SENSOR_TAG
		program.tag_exterior_sensor = "[id_to_link]_exterior_sensor"
		program.tag_interior_sensor = "[id_to_link]_interior_sensor"
	AS.id_tag = SENSOR_TAG
	AS.master_tag = id_to_link
	AS.set_frequency(radio_frequency)
	AS.req_access = required_access ? required_access.Copy() : null
	if(interior_direction != WEST && exterior_direction != WEST)
		AC.pixel_x -= 25
		AC.pixel_y += 9
		AS.pixel_x -= 25
		AS.pixel_y -= 9
	else if(interior_direction != SOUTH && exterior_direction != SOUTH)
		AC.pixel_x += 9
		AC.pixel_y -= 25
		AS.pixel_x -= 9
		AS.pixel_y -= 25
	else
		T = locate(x + tiles_in_x_direction - 1, y + tiles_in_y_direction - 1, z)
		AC.forceMove(T)
		AS.forceMove(T)
		AC.pixel_x += 25
		AC.pixel_y += 9
		AS.pixel_x += 25
		AS.pixel_y -= 9

/obj/mapping_helper/airlock_spawner/proc/handle_pipes_creation(turf/T)
	var/turf/below_T = get_step(T, opposite_interior_direction)
	var/two_way_pipe = interior_direction | opposite_interior_direction
	var/chamber_shape
	var/vent_path = /obj/machinery/atmospherics/unary/vent_pump/high_volume/airlock
	if(tiles_in_x_direction == 2 && tiles_in_y_direction == 2)
		chamber_shape = CHAMBER_SQUARE
	else if(tiles_in_x_direction > 1 && tiles_in_y_direction > 1)
		chamber_shape = CHAMBER_BIGGER
	else
		chamber_shape = CHAMBER_LONG
	pipe_creation_helper(/obj/machinery/atmospherics/pipe/simple/visible, T, interior_direction, two_way_pipe)
	switch(chamber_shape)
		if(CHAMBER_LONG)
			pipe_creation_helper(vent_path, below_T, interior_direction)
		if(CHAMBER_SQUARE)
			pipe_creation_helper(/obj/machinery/atmospherics/pipe/manifold/visible, below_T, north_or_south_interior ? WEST : SOUTH, NORTH | EAST | (north_or_south_interior ? SOUTH : WEST))
			pipe_creation_helper(vent_path, get_step(below_T, opposite_interior_direction), interior_direction)
			var/vent_turn = (interior_direction == SOUTH || interior_direction == EAST) ? -90 : 90
			pipe_creation_helper(vent_path, north_or_south_interior ? get_step(below_T, EAST) : get_step(below_T, NORTH), turn(interior_direction, vent_turn))
		if(CHAMBER_BIGGER)
			var/depth = north_or_south_interior ? tiles_in_y_direction : tiles_in_x_direction
			var/turf/put_thing_here = below_T
			for(var/i in 1 to depth)
				if(i != depth)
					pipe_creation_helper(/obj/machinery/atmospherics/pipe/manifold4w/visible, put_thing_here, interior_direction, NORTH | EAST | SOUTH | WEST)
				else
					pipe_creation_helper(/obj/machinery/atmospherics/pipe/manifold/visible, put_thing_here, opposite_interior_direction, interior_direction_cw | interior_direction | interior_direction_ccw)
				pipe_creation_helper(vent_path, get_step(put_thing_here, interior_direction_cw), interior_direction_ccw)
				pipe_creation_helper(vent_path, get_step(put_thing_here, interior_direction_ccw), interior_direction_cw)
				put_thing_here = get_step(put_thing_here, opposite_interior_direction)

/obj/mapping_helper/airlock_spawner/proc/pipe_creation_helper(path, location, direction, initialization_directions)
	if(!location)
		return
	var/obj/machinery/atmospherics/A = new path(location)
	A.setDir(direction)
	A.initialize_directions = initialization_directions ? initialization_directions : direction
	if(istype(A, /obj/machinery/atmospherics/unary/vent_pump/high_volume))
		var/obj/machinery/atmospherics/unary/vent_pump/high_volume/created_pump = A
		mapping_helper_set_radio(created_pump, AIRPUMP_TAG, radio_frequency, RADIO_FROM_AIRALARM, RADIO_AIRLOCK)

/obj/mapping_helper/airlock_spawner/s_to_n
	name = "1 by 1 airlock spawner (interior south, exterior north)"
	interior_direction = SOUTH
	exterior_direction = NORTH

/obj/mapping_helper/airlock_spawner/e_to_w
	name = "1 by 1 airlock spawner (interior east, exterior west)"
	interior_direction = EAST
	exterior_direction = WEST

/obj/mapping_helper/airlock_spawner/w_to_e
	name = "1 by 1 airlock spawner (interior west, exterior east)"
	interior_direction = WEST
	exterior_direction = EAST

/obj/mapping_helper/airlock_spawner/long
	name = "long airlock spawner (interior north, exterior south)"
	tiles_in_y_direction = 2

/obj/mapping_helper/airlock_spawner/s_to_n/long
	name = "long airlock spawner (interior south, exterior north)"
	tiles_in_y_direction = 2

/obj/mapping_helper/airlock_spawner/e_to_w/long
	name = "long airlock spawner (interior east, exterior west)"
	tiles_in_x_direction = 2

/obj/mapping_helper/airlock_spawner/w_to_e/long
	name = "long airlock spawner (interior west, exterior east)"
	tiles_in_x_direction = 2

/obj/mapping_helper/airlock_spawner/long/square
	name = "square airlock spawner (interior north, exterior south)"
	tiles_in_x_direction = 2

/obj/mapping_helper/airlock_spawner/s_to_n/long/square
	name = "square airlock spawner (interior south, exterior north)"
	tiles_in_x_direction = 2

/obj/mapping_helper/airlock_spawner/e_to_w/long/square
	name = "square airlock spawner (interior east, exterior west)"
	tiles_in_y_direction = 2

/obj/mapping_helper/airlock_spawner/w_to_e/long/square
	name = "square airlock spawner (interior west, exterior east)"
	tiles_in_y_direction = 2

/obj/mapping_helper/airlock_spawner/long/square/e_to_s
	name = "square airlock spawner (interior east, exterior south)"
	interior_direction = EAST
	exterior_direction = SOUTH

/obj/mapping_helper/airlock_spawner/long/square/wide
	name = "rectangular airlock spawner (interior north, exterior south)"
	tiles_in_x_direction = 3

/obj/mapping_helper/airlock_spawner/s_to_n/long/square/wide
	name = "rectangular airlock spawner (interior south, exterior north)"
	tiles_in_x_direction = 3

/obj/mapping_helper/airlock_spawner/e_to_w/long/square/wide
	name = "rectangular airlock spawner (interior east, exterior west)"
	tiles_in_y_direction = 3

/obj/mapping_helper/airlock_spawner/w_to_e/long/square/wide
	name = "rectangular airlock spawner (interior west, exterior east)"
	tiles_in_y_direction = 3

/obj/mapping_helper/airlock_spawner/long/square/three
	name = "3 by 3 square airlock spawner (interior north, exterior south)"
	interior_direction = NORTH
	exterior_direction = SOUTH
	tiles_in_x_direction = 3
	tiles_in_y_direction = 3

/obj/mapping_helper/airlock_spawner/e_to_w/arrivals
	required_access = null

/obj/mapping_helper/airlock_spawner/engineer
	required_access = list(ACCESS_ENGINE)
	door_name = "engineering external access"

/obj/mapping_helper/airlock_spawner/e_to_w/engineer
	required_access = list(ACCESS_ENGINE)
	door_name = "engineering external access"

/obj/mapping_helper/airlock_spawner/s_to_n/engineer
	required_access = list(ACCESS_ENGINE)
	door_name = "engineering external access"

/obj/mapping_helper/airlock_spawner/long/engineer
	required_access = list(ACCESS_ENGINE)
	door_name = "engineering external access"

/obj/mapping_helper/airlock_spawner/long/square/engine
	required_access = list(ACCESS_ENGINE)
	door_name = "engine external access"
	door_type = /obj/machinery/door/airlock/external
	one_door_interior = DOOR_NORMAL_PLACEMENT
	one_door_exterior = DOOR_NORMAL_PLACEMENT

/obj/mapping_helper/airlock_spawner/long/square/engine/reversed
	one_door_interior = DOOR_FLIPPED_PLACEMENT
	one_door_exterior = DOOR_FLIPPED_PLACEMENT

/obj/mapping_helper/airlock_spawner/w_to_e/long/square/wide/mining
	door_name = "mining external access"
	required_access = list(ACCESS_MINING)

/obj/mapping_helper/airlock_spawner/long/square/wide/mining
	door_name = "mining external access"
	required_access = list(ACCESS_MINING)

/obj/mapping_helper/airlock_spawner/long/square/e_to_s/telecoms
	door_name = "telecoms external access"
	required_access = list(ACCESS_TCOMSAT, ACCESS_EXTERNAL_AIRLOCKS)
	door_type = /obj/machinery/door/airlock/external

/obj/mapping_helper/airlock_spawner/long/square/three/syndicate
	name = "3 by 3 square airlock spawner (interior west, exterior north)"
	interior_direction = WEST
	exterior_direction = NORTH
	door_name = "ship external access"
	required_access = list(ACCESS_SYNDICATE)
	door_type = /obj/machinery/door/airlock/external

#undef HALF_X
#undef HALF_Y
#undef CHAMBER_LONG
#undef CHAMBER_SQUARE
#undef CHAMBER_BIGGER
#undef DOOR_NORMAL_PLACEMENT
#undef DOOR_FLIPPED_PLACEMENT
#undef AIRPUMP_TAG
#undef SENSOR_TAG
#undef OUTER_DOOR_TAG
#undef INNER_DOOR_TAG
