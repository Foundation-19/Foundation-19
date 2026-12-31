/datum/event/supply_drop
	var/location_name = "the facility"
	var/turf/spawn_loc

/datum/event/supply_drop/setup()
	announceWhen = rand(0, 80)

/datum/event/supply_drop/start()
	..()
	var/area/A = pick_area(list(GLOBAL_PROC_REF(is_not_space_area), GLOBAL_PROC_REF(is_station_area)))
	if(!A)
		log_debug("Supply drop failed to find a viable area. Aborting.")
		kill()
		return
	spawn_loc = pick_area_turf(A, list(GLOBAL_PROC_REF(not_turf_contains_dense_objects)))
	if(!spawn_loc)
		log_debug("Supply drop failed to find a viable turf. Aborting.")
		kill()
		return
	location_name = A.name
	var/obj/structure/closet/crate/crate = new(spawn_loc)
	if(prob(90))
		var/list/loot_spawners = list(
			/obj/random/tool,
			/obj/random/tech_supply,
			/obj/random/toolbox,
			/obj/random/medical,
			/obj/random/powercell,
			/obj/random/material
		)
		for(var/i = 1 to rand(4, 7))
			var/spawner_type = pick(loot_spawners)
			new spawner_type(crate)
	else
		crate.name = "suspicious crate"
		for(var/i = 1 to rand(3, 6))
			new /obj/random/contraband(crate)
	log_and_message_staff("Unusual container spawned at \the [get_area(crate)]", location = spawn_loc)

/datum/event/supply_drop/announce()
	if(prob(65))
		command_announcement.Announce("A transport signature of unknown origin detected in [location_name], an object appears to have been beamed aboard [station_name()].", "Unknown Object", zlevels = affecting_z)
	else if(prob(25))
		command_announcement.Announce("External transport signature of unknown origin detected aboard [station_name()], precise destination point cannot be determined; please investigate.", "Unknown Object", zlevels = affecting_z)
