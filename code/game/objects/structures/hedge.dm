/obj/structure/hedge
	name = "hedge"
	desc = "A large bushy hedge."
	icon = 'icons/obj/smooth_structures/hedge.dmi'
	icon_state = "hedge-0"
	density = TRUE
	anchored = TRUE
	opacity = FALSE
	health_max = 80

	var/tmp/hedge_connections = 0

/obj/structure/hedge/Initialize(mapload)
	. = ..()
	update_connections(TRUE)
	update_icon()

/obj/structure/hedge/Destroy()
	var/turf/location = loc
	. = ..()

	for(var/obj/structure/hedge/H in orange(1, location))
		H.update_connections()
		H.queue_icon_update()

/obj/structure/hedge/proc/update_connections(propagate = FALSE)
	var/list/hedge_dirs = list()

	for(var/direction in GLOB.cardinal)
		var/turf/T = get_step(src, direction)
		if(locate(/obj/structure/hedge) in T)
			hedge_dirs += direction

	for(var/direction in GLOB.alldirs)
		if(direction in GLOB.cardinal)
			continue

		var/turf/T = get_step(src, direction)
		if(locate(/obj/structure/hedge) in T)
			hedge_dirs += direction

	hedge_connections = dirs_to_corner_states(hedge_dirs)

	if(propagate)
		for(var/direction in GLOB.cardinal)
			for(var/obj/structure/hedge/H in get_step(src, direction))
				H.update_connections()
				H.queue_icon_update()

/obj/structure/hedge/on_update_icon()
	icon_state = "hedge-[hedge_connections]"

/**
 * Useful for mazes and similar structures.
 */
/obj/structure/hedge/opaque
	opacity = TRUE
