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

/obj/structure/hedge/update_connections(propagate = FALSE)
	var/new_junction = 0

	for(var/direction in GLOB.cardinal)
		if(locate(/obj/structure/hedge) in get_step(src, direction))
			new_junction |= direction

	if((new_junction & NORTH) && (new_junction & EAST) && (locate(/obj/structure/hedge) in get_step(src, NORTHEAST)))
		new_junction |= (1<<4)
	if((new_junction & SOUTH) && (new_junction & EAST) && (locate(/obj/structure/hedge) in get_step(src, SOUTHEAST)))
		new_junction |= (1<<5)
	if((new_junction & SOUTH) && (new_junction & WEST) && (locate(/obj/structure/hedge) in get_step(src, SOUTHWEST)))
		new_junction |= (1<<6)
	if((new_junction & NORTH) && (new_junction & WEST) && (locate(/obj/structure/hedge) in get_step(src, NORTHWEST)))
		new_junction |= (1<<7)

	hedge_connections = new_junction

	if(propagate)
		for(var/direction in GLOB.alldirs)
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
