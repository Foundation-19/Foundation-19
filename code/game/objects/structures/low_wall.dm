/obj/structure/low_wall
	name = "low wall"
	desc = "A low wall, with space to mount windows or grilles on top of it."
	icon = 'icons/obj/smooth_structures/low_wall.dmi'
	icon_state = "wall-0"

	anchored = TRUE
	density = TRUE
	throwpass = 1
	layer = 2.86
	health_max = 100
	rad_resistance_modifier = 0.5
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_CLIMBABLE | ATOM_FLAG_CAN_BE_PAINTED | ATOM_FLAG_ADJACENT_EXCEPTION

	blend_objects = list(
		/obj/machinery/door,
		/obj/structure/low_wall,
		/obj/structure/wall_frame,
		/turf/simulated/wall
	)
	noblend_objects = list(/obj/machinery/door/window)

	// Mapping preview color. This is cleared during initialization.
	color = "#57575c"

	/// Paint applied to the wall itself.
	var/paint_color
	/// Paint applied to the wall's stripe.
	var/stripe_color

	/// Current connection bitmask.
	var/tmp/low_wall_junction
	/// Directions in which a neighboring airlock or droppod door needs a stripe.
	var/tmp/neighbor_stripe

/obj/structure/low_wall/Initialize(mapload, materialtype)
	. = ..()

	// Remove the mapping preview color once the object is initialized.
	color = null

	if(!materialtype)
		materialtype = DEFAULT_WALL_MATERIAL

	set_material(materialtype, FALSE)

	if(material)
		set_max_health(material.integrity)

	update_connections(TRUE)
	update_icon()

	for(var/turf/simulated/wall/W in RANGE_TURFS(src, 1))
		W.update_connections()
		W.queue_icon_update()

/obj/structure/low_wall/wood/Initialize(mapload)
	. = ..(mapload, MATERIAL_WOOD)

/obj/structure/low_wall/titanium/Initialize(mapload)
	. = ..(mapload, MATERIAL_TITANIUM)

/obj/structure/low_wall/Destroy()
	var/turf/location = loc
	. = ..()

	for(var/obj/structure/low_wall/W in orange(1, location))
		W.update_connections()
		W.queue_icon_update()

	for(var/obj/structure/wall_frame/W in orange(1, location))
		W.update_connections()
		W.queue_icon_update()

	for(var/turf/simulated/wall/W in orange(1, location))
		W.update_connections()
		W.queue_icon_update()

	for(var/obj/structure/window/W in orange(1, location))
		W.update_connections()
		W.queue_icon_update()

	for(var/obj/machinery/door/D in orange(1, location))
		D.update_connections()
		D.update_icon()

/obj/structure/low_wall/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE

	if(istype(mover, /obj/item/projectile))
		return TRUE

	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return TRUE

/obj/structure/low_wall/attackby(obj/item/W, mob/user)
	src.add_fingerprint(user)

	if(user.a_intent == I_HURT)
		. = ..()
		return

	if(istype(W, /obj/item/stack/material/rods))
		for(var/obj/structure/window/WINDOW in loc)
			if(WINDOW.dir == get_dir(src, user))
				to_chat(user, SPAN_NOTICE("There is a window in the way."))
				return

		place_grille(user, loc, W)
		return

	if(istype(W, /obj/item/stack/material))
		var/obj/item/stack/material/ST = W
		if(ST.material.opacity > 0.7)
			return

		place_window(user, loc, SOUTHWEST, ST)
		return

	if(isWrench(W))
		if(is_top_obstructed())
			to_chat(user, SPAN_NOTICE("There is still a window or grille on the low wall!"))
			return

		playsound(loc, 'sounds/items/Ratchet.ogg', 100, TRUE)
		to_chat(user, SPAN_NOTICE("Now disassembling the low wall..."))

		if(do_after(user, 6 SECONDS, src, bonus_percentage = 25, focus_sound = 'sounds/items/Ratchet.ogg'))
			to_chat(user, SPAN_NOTICE("You dismantled the low wall!"))
			dismantle()

		return

	. = ..()

/obj/structure/low_wall/examine(mob/user)
	. = ..()

	if(paint_color)
		. += SPAN_NOTICE("It's coated with a <font color=[paint_color]>layer of paint</font>.")

	if(stripe_color)
		. += SPAN_NOTICE("It has a <font color=[stripe_color]>painted stripe</font> around its base.")

/obj/structure/low_wall/proc/dismantle()
	new /obj/item/stack/material/steel(get_turf(src), 3)
	qdel(src)

/obj/structure/low_wall/handle_death_change(new_death_state)
	if(new_death_state)
		dismantle()

/obj/structure/low_wall/get_color()
	return paint_color

/obj/structure/low_wall/set_color(new_color)
	paint_color = new_color
	update_icon()

/obj/structure/low_wall/proc/paint_wall(new_paint)
	paint_color = new_paint
	update_icon()

/obj/structure/low_wall/proc/paint_stripe(new_paint)
	stripe_color = new_paint
	update_icon()

/obj/structure/low_wall/proc/set_material(new_material_type, update_appearance = TRUE)
	material = SSmaterials.get_material_by_name(new_material_type)

	if(material)
		if(update_appearance)
			update_icon()
		return TRUE

	return FALSE

/// Whether the top of the low wall is obstructed by an installed grille or window.
/obj/structure/low_wall/proc/is_top_obstructed()
	var/obj/structure/window/W = locate() in loc
	if(W && W.anchored)
		return TRUE

	var/obj/structure/grille/G = locate() in loc
	if(G && G.anchored)
		return TRUE

	return FALSE

/obj/structure/low_wall/can_visually_connect_to(obj/structure/S)
	return istype(S, /obj/structure/low_wall) || istype(S, /obj/structure/wall_frame)

/obj/structure/low_wall/update_connections(propagate = FALSE)
	var/list/wall_dirs = list()
	var/new_junction = 0

	// Cardinal connections determine the primary wall shape.
	for(var/direction in GLOB.cardinal)
		var/turf/T = get_step(src, direction)
		var/smooth = FALSE

		if(istype(T, /turf/simulated/wall))
			smooth = TRUE

		if(!smooth)
			for(var/obj/O in T)
				if(istype(O, /obj/machinery/door/window))
					continue

				for(var/b_type in blend_objects)
					if(istype(O, b_type))
						smooth = TRUE
						break

				if(smooth)
					break

				for(var/nb_type in noblend_objects)
					if(istype(O, nb_type))
						smooth = FALSE
						break

		if(smooth)
			wall_dirs += direction
			new_junction |= direction

	for(var/direction in GLOB.alldirs)
		if(direction in GLOB.cardinal)
			continue

		var/turf/T = get_step(src, direction)
		var/smooth = istype(T, /turf/simulated/wall)

		if(!smooth)
			for(var/obj/O in T)
				if(istype(O, /obj/machinery/door/window))
					continue

				for(var/b_type in blend_objects)
					if(istype(O, b_type))
						smooth = TRUE
						break

				if(smooth)
					break

		if(smooth)
			wall_dirs += direction

	if((new_junction & NORTH) && (new_junction & EAST) && (NORTHEAST in wall_dirs))
		new_junction |= (1<<4)

	if((new_junction & SOUTH) && (new_junction & EAST) && (SOUTHEAST in wall_dirs))
		new_junction |= (1<<5)

	if((new_junction & SOUTH) && (new_junction & WEST) && (SOUTHWEST in wall_dirs))
		new_junction |= (1<<6)

	if((new_junction & NORTH) && (new_junction & WEST) && (NORTHWEST in wall_dirs))
		new_junction |= (1<<7)

	connections = dirs_to_corner_states(wall_dirs)
	other_connections = connections.Copy()

	low_wall_junction = new_junction
	icon_state = "wall-[low_wall_junction]"

	if(propagate)
		for(var/direction in GLOB.cardinal)
			for(var/obj/structure/low_wall/W in get_step(src, direction))
				W.update_connections()
				W.queue_icon_update()

			for(var/obj/structure/wall_frame/W in get_step(src, direction))
				W.update_connections()
				W.queue_icon_update()

/obj/structure/low_wall/on_update_icon()
	cut_overlays()

	icon_state = "wall-[low_wall_junction]"

	// Use the painted color first, then the material's default color.
	var/new_color = paint_color ? paint_color : material?.icon_colour

	// Always assign the color, including null. This prevents old paint or
	// material colors from remaining after a material or paint change.
	color = new_color

	var/stripe_tint = stripe_color ? stripe_color : new_color
	var/image/I

	if(material?.low_wall_stripe_icon)
		I = image(material.low_wall_stripe_icon, icon_state, layer = 3.25)
		I.appearance_flags = RESET_COLOR
		I.color = stripe_tint
		add_overlay(I)

	// Neighboring airlock and droppod-door stripes.
	neighbor_stripe = 0

	for(var/direction in GLOB.cardinal)
		// A neighboring low wall already has its own stripe.
		if(locate(/obj/structure/low_wall) in get_step(src, direction))
			continue

		for(var/obj/machinery/door/airlock/D in get_step(src, direction))
			neighbor_stripe |= direction
			break

		for(var/obj/structure/droppod_door/D in get_step(src, direction))
			neighbor_stripe |= direction
			break

	if(neighbor_stripe)
		I = image('icons/turf/walls/neighbor_stripe.dmi', "stripe-[neighbor_stripe]")
		I.appearance_flags = RESET_COLOR
		I.color = stripe_tint
		add_overlay(I)

	// Foundation-19's existing shine overlay.
	I = image(icon, "shine-[low_wall_junction]")
	I.appearance_flags = RESET_COLOR
	add_overlay(I)

/obj/structure/low_wall/prepainted
	// Dummy parent for prepainted low walls.

/obj/structure/low_wall/prepainted/lcz
	color = "#FFFFFF"
	paint_color = "#FFFFFF"
	stripe_color = "#E0C276"

/obj/structure/low_wall/prepainted/ez
	stripe_color = "#ce8245"

/obj/structure/low_wall/prepainted/cdcz
	color = "#838383"
	paint_color = "#838383"
	stripe_color = "#ce620a"

/obj/structure/low_wall/prepainted/central
	stripe_color = "#272B5B"

/obj/structure/low_wall/prepainted/train
	color = "#313133"
	paint_color = "#313133"
	stripe_color = "#48914e"

/obj/structure/low_wall/prepainted/maints
	stripe_color = "#635c20"
