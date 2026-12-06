// BLAST DOOR AND SHUTTER CONSTRUCTION
//
// Plasteel sheets make a blast door or shutter frame item. Using the frame on a free tile (or on a
// tile holding a regular door or a window) places an unfinished assembly, drawn above doors and windows.
// Construction steps, in order:
//   wrench (secure) -> cable coil (wire) -> airlock electronics -> multitool (set ID) -> screwdriver (finish)
// Each step can be reversed with the matching tool: wrench, wirecutters, crowbar.
// A finished door can only be worked on while it is open: unscrew its maintenance panel (slower on blast doors),
// then set its ID with a multitool or take it apart (see /obj/machinery/door/blast/proc/maintenance_attackby()).

#define BLAST_ASSEMBLY_LOOSE		0
#define BLAST_ASSEMBLY_SECURED		1
#define BLAST_ASSEMBLY_WIRED		2
#define BLAST_ASSEMBLY_ELECTRONICS	3

#define BLAST_ASSEMBLY_CABLE_COST	2

// The frame item, held in hand before placement.
/obj/item/blast_door_frame
	name = "blast door frame"
	desc = "A heavy plasteel frame for a blast door. Use it on a free floor tile, or on a door or window, to put it in place."
	icon = 'icons/obj/doors/rapid_pdoor.dmi'
	icon_state = "pdoor1"
	w_class = ITEM_SIZE_HUGE
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	force = 10
	throwforce = 5
	throw_range = 2
	var/assembly_type = /obj/structure/blast_door_assembly
	var/refund_amount = 8
	var/datum/build_preview/preview

/obj/item/blast_door_frame/Initialize()
	. = ..()
	// The sprite is a full door; shrink it so the item reads as an object you can carry.
	transform = matrix(0.6, 0, 0, 0, 0.6, 0)
	preview = new(src)

/obj/item/blast_door_frame/Destroy()
	QDEL_NULL(preview)
	return ..()

/obj/item/blast_door_frame/equipped(mob/user, slot)
	. = ..()
	if(slot == slot_l_hand || slot == slot_r_hand)
		preview?.attach(user)
	else
		preview?.detach()

/obj/item/blast_door_frame/dropped(mob/user)
	. = ..()
	preview?.detach()

/obj/item/blast_door_frame/on_active_hand(mob/M)
	. = ..()
	preview?.attach(M)

// Shows the closed door, see-through, on the tile under the holder's mouse.
/obj/item/blast_door_frame/get_build_preview(mob/user, turf/target)
	var/obj/structure/blast_door_assembly/assembly = assembly_type
	return make_build_preview(initial(assembly.icon), initial(assembly.preview_icon_state), target, can_place_on(target, user, TRUE))

/obj/item/blast_door_frame/proc/is_allowed_obstacle(obj/O)
	return blast_door_can_share_tile(O)

// Things a blast door can share a tile with: doors (including windoors and emergency shutters),
// windows and what they stand on, and tables.
/proc/blast_door_can_share_tile(obj/O)
	return istype(O, /obj/machinery/door) || istype(O, /obj/structure/window) || istype(O, /obj/structure/grille) || istype(O, /obj/structure/wall_frame) || istype(O, /obj/structure/table)

// Returns why a blast door or shutter cannot stand on T, or null if it can. ignore is an assembly already there.
/proc/blast_door_spot_problem(turf/T, atom/ignore)
	if(!istype(T, /turf/simulated/floor))
		return "It needs to stand on a floor."
	var/area/A = get_area(T)
	if(!A?.can_modify_area())
		return "This area cannot be modified."
	for(var/obj/O in T)
		if(O != ignore && (istype(O, /obj/machinery/door/blast) || istype(O, /obj/structure/blast_door_assembly)))
			return "There is already a blast door or shutter there."
	for(var/obj/O in T)
		if(O == ignore || !O.density || blast_door_can_share_tile(O))
			continue
		return "\The [O] is in the way."
	return null

/obj/item/blast_door_frame/shutters
	name = "shutter frame"
	desc = "A plasteel frame for a set of shutters. Use it on a free floor tile, or on a door or window, to put it in place."
	icon_state = "shutter1"
	w_class = ITEM_SIZE_LARGE
	assembly_type = /obj/structure/blast_door_assembly/shutters
	refund_amount = 4

/obj/item/blast_door_frame/attackby(obj/item/W, mob/user)
	if(isWrench(W))
		playsound(get_turf(src), 'sounds/items/Ratchet.ogg', 50, 1)
		to_chat(user, SPAN_NOTICE("You take \the [src] apart."))
		new /obj/item/stack/material/plasteel(get_turf(src), refund_amount)
		qdel(src)
		return TRUE
	return ..()

/obj/item/blast_door_frame/resolve_attackby(atom/A, mob/user, click_params)
	// Intercept clicks on turfs, doors, windows and tables before their own attackby (which would bash the window,
	// put the frame on the table, etc.)
	if(isturf(A) || (isobj(A) && is_allowed_obstacle(A)))
		try_place(get_turf(A), user)
		return TRUE
	return ..()

// A click through a window's glass lands on the grille or floor under it, which the click code does not count as
// reachable from the next tile (the window is in the way), so it arrives here as a ranged click. Place it anyway.
/obj/item/blast_door_frame/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag && isturf(user.loc) && (isturf(target) || (isobj(target) && is_allowed_obstacle(target))))
		var/turf/T = get_turf(target)
		if(T && get_dist(user.loc, T) <= 1)
			try_place(T, user)
			return
	return ..()

/obj/item/blast_door_frame/proc/can_place_on(turf/T, mob/user, silent = FALSE)
	var/problem = blast_door_spot_problem(T)
	if(problem && !silent)
		to_chat(user, SPAN_WARNING(problem))
	return !problem

/obj/item/blast_door_frame/proc/try_place(turf/T, mob/user)
	if(!T || !can_place_on(T, user))
		return
	user.visible_message(SPAN_NOTICE("\The [user] starts setting \the [src] in place."), SPAN_NOTICE("You start setting \the [src] in place."))
	if(!do_after(user, 3 SECONDS, T, bonus_percentage = 25))
		return
	if(QDELETED(src) || user.get_active_hand() != src || get_dist(get_turf(user), T) > 1 || !can_place_on(T, user))
		return
	if(!user.unEquip(src, T))
		return
	var/obj/structure/blast_door_assembly/assembly = new assembly_type(T)
	user.visible_message(SPAN_NOTICE("\The [user] sets \the [assembly] in place."), SPAN_NOTICE("You set \the [assembly] in place."))
	qdel(src)

// The placed, unfinished assembly.
/obj/structure/blast_door_assembly
	name = "blast door frame"
	desc = "An unfinished blast door."
	icon = 'icons/obj/doors/rapid_pdoor.dmi'
	icon_state = "pdoor0" // The open door: just the housing, which is what the frame is.
	anchored = FALSE
	density = FALSE
	var/preview_icon_state = "pdoor1" // The closed door, shown as the placement preview.
	// Drawn above doors and windows, the same way closed blast doors are.
	plane = OBJ_PLANE
	layer = ABOVE_WINDOW_LAYER
	var/state = BLAST_ASSEMBLY_LOOSE
	var/frame_type = /obj/item/blast_door_frame
	var/door_type = /obj/machinery/door/blast/regular/open
	var/obj/item/airlock_electronics/electronics
	var/id_tag

/obj/structure/blast_door_assembly/shutters
	name = "shutter frame"
	desc = "An unfinished set of shutters."
	icon_state = "shutter0"
	preview_icon_state = "shutter1"
	frame_type = /obj/item/blast_door_frame/shutters
	door_type = /obj/machinery/door/blast/shutters/open

/obj/structure/blast_door_assembly/Destroy()
	QDEL_NULL(electronics)
	return ..()

/obj/structure/blast_door_assembly/examine(mob/user, distance)
	. = ..()
	if(distance > 1)
		return
	switch(state)
		if(BLAST_ASSEMBLY_LOOSE)
			to_chat(user, "It is not secured to the floor. A <b>wrench</b> would secure it, or a <b>crowbar</b> could pry it loose.")
		if(BLAST_ASSEMBLY_SECURED)
			to_chat(user, "It is secured to the floor, but needs <b>wiring</b>.")
		if(BLAST_ASSEMBLY_WIRED)
			to_chat(user, "It is wired, but has no <b>airlock electronics</b> installed.")
		if(BLAST_ASSEMBLY_ELECTRONICS)
			to_chat(user, "Its electronics are installed. Its ID is [id_tag ? "\"[id_tag]\"" : "not set"]; a <b>multitool</b> sets it, now or later through the finished door's maintenance panel. A <b>screwdriver</b> would finish it.")

/obj/structure/blast_door_assembly/attackby(obj/item/W, mob/user)
	switch(state)
		if(BLAST_ASSEMBLY_LOOSE)
			if(isWrench(W))
				// A loose frame can be dragged anywhere, so check the spot again before it is fixed there.
				var/problem = blast_door_spot_problem(get_turf(src), src)
				if(problem)
					to_chat(user, SPAN_WARNING(problem))
					return TRUE
				playsound(loc, 'sounds/items/Ratchet.ogg', 100, 1)
				user.visible_message(SPAN_NOTICE("\The [user] starts securing \the [src] to the floor."), SPAN_NOTICE("You start securing \the [src] to the floor."))
				if(!do_after(user, 4 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_LOOSE || blast_door_spot_problem(get_turf(src), src))
					return TRUE
				state = BLAST_ASSEMBLY_SECURED
				anchored = TRUE
				to_chat(user, SPAN_NOTICE("You secure \the [src] to the floor."))
				update_icon()
				return TRUE
			if(isCrowbar(W))
				playsound(loc, 'sounds/items/Crowbar.ogg', 100, 1)
				user.visible_message(SPAN_NOTICE("\The [user] starts prying \the [src] loose."), SPAN_NOTICE("You start prying \the [src] loose."))
				if(!do_after(user, 3 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_LOOSE || QDELETED(src))
					return TRUE
				var/obj/item/frame = new frame_type(get_turf(src))
				to_chat(user, SPAN_NOTICE("You pry \the [src] loose."))
				user.put_in_hands(frame)
				qdel(src)
				return TRUE

		if(BLAST_ASSEMBLY_SECURED)
			if(isWrench(W))
				playsound(loc, 'sounds/items/Ratchet.ogg', 100, 1)
				user.visible_message(SPAN_NOTICE("\The [user] starts unsecuring \the [src] from the floor."), SPAN_NOTICE("You start unsecuring \the [src] from the floor."))
				if(!do_after(user, 4 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_SECURED)
					return TRUE
				state = BLAST_ASSEMBLY_LOOSE
				anchored = FALSE
				to_chat(user, SPAN_NOTICE("You unsecure \the [src] from the floor."))
				update_icon()
				return TRUE
			if(isCoil(W))
				var/obj/item/stack/cable_coil/C = W
				if(!C.can_use(BLAST_ASSEMBLY_CABLE_COST))
					to_chat(user, SPAN_WARNING("You need [BLAST_ASSEMBLY_CABLE_COST] lengths of cable to wire \the [src]."))
					return TRUE
				user.visible_message(SPAN_NOTICE("\The [user] starts wiring \the [src]."), SPAN_NOTICE("You start wiring \the [src]."))
				if(!do_after(user, 4 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_SECURED)
					return TRUE
				if(!C.use(BLAST_ASSEMBLY_CABLE_COST))
					to_chat(user, SPAN_WARNING("You need [BLAST_ASSEMBLY_CABLE_COST] lengths of cable to wire \the [src]."))
					return TRUE
				state = BLAST_ASSEMBLY_WIRED
				to_chat(user, SPAN_NOTICE("You wire \the [src]."))
				update_icon()
				return TRUE

		if(BLAST_ASSEMBLY_WIRED)
			if(isWirecutter(W))
				playsound(loc, 'sounds/items/Wirecutter.ogg', 100, 1)
				user.visible_message(SPAN_NOTICE("\The [user] starts cutting the wires out of \the [src]."), SPAN_NOTICE("You start cutting the wires out of \the [src]."))
				if(!do_after(user, 4 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_WIRED)
					return TRUE
				state = BLAST_ASSEMBLY_SECURED
				new /obj/item/stack/cable_coil(get_turf(src), BLAST_ASSEMBLY_CABLE_COST)
				to_chat(user, SPAN_NOTICE("You cut the wires out of \the [src]."))
				update_icon()
				return TRUE
			if(istype(W, /obj/item/airlock_electronics))
				user.visible_message(SPAN_NOTICE("\The [user] starts installing \the [W] into \the [src]."), SPAN_NOTICE("You start installing \the [W] into \the [src]."))
				if(!do_after(user, 4 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_WIRED || electronics)
					return TRUE
				if(!user.unEquip(W, src))
					return TRUE
				playsound(loc, 'sounds/items/Screwdriver.ogg', 100, 1)
				electronics = W
				state = BLAST_ASSEMBLY_ELECTRONICS
				to_chat(user, SPAN_NOTICE("You install \the [W] into \the [src]."))
				update_icon()
				return TRUE

		if(BLAST_ASSEMBLY_ELECTRONICS)
			if(isCrowbar(W))
				playsound(loc, 'sounds/items/Crowbar.ogg', 100, 1)
				user.visible_message(SPAN_NOTICE("\The [user] starts removing the electronics from \the [src]."), SPAN_NOTICE("You start removing the electronics from \the [src]."))
				if(!do_after(user, 3 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_ELECTRONICS)
					return TRUE
				state = BLAST_ASSEMBLY_WIRED
				if(electronics)
					electronics.dropInto(loc)
					user.put_in_hands(electronics)
					electronics = null
				to_chat(user, SPAN_NOTICE("You remove the electronics from \the [src]."))
				update_icon()
				return TRUE
			if(isMultitool(W))
				var/new_id = sanitizeSafe(input(user, "Enter the ID this door will answer to. Buttons and blast door chips with the same ID will control it.", name, id_tag) as null|text, MAX_NAME_LEN)
				if(!new_id || QDELETED(src) || state != BLAST_ASSEMBLY_ELECTRONICS || user.incapacitated() || get_dist(get_turf(user), get_turf(src)) > 1 || user.get_active_hand() != W)
					return TRUE
				id_tag = new_id
				to_chat(user, SPAN_NOTICE("You set the ID of \the [src] to \"[id_tag]\"."))
				return TRUE
			if(isScrewdriver(W))
				playsound(loc, 'sounds/items/Screwdriver.ogg', 100, 1)
				user.visible_message(SPAN_NOTICE("\The [user] starts closing up \the [src]."), SPAN_NOTICE("You start closing up \the [src]."))
				if(!do_after(user, 5 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_ELECTRONICS || QDELETED(src))
					return TRUE
				finish(user)
				return TRUE
	return ..()

/obj/structure/blast_door_assembly/proc/finish(mob/user)
	var/obj/machinery/door/blast/door = new door_type(get_turf(src))
	if(id_tag)
		door.set_id_tag(id_tag)
	to_chat(user, SPAN_NOTICE("You finish \the [door].[id_tag ? "" : " It has no ID yet; while it is open, unscrew its maintenance panel and use a multitool to set one."]"))
	// The electronics are used up by the door; deconstruction gives a fresh board back.
	qdel(src)

// Called by a finished blast door when it is cut apart.
/obj/structure/blast_door_assembly/proc/set_from_door(obj/machinery/door/blast/door)
	state = BLAST_ASSEMBLY_ELECTRONICS
	anchored = TRUE
	id_tag = door.id_tag
	electronics = new /obj/item/airlock_electronics(src)
	update_icon()

#undef BLAST_ASSEMBLY_LOOSE
#undef BLAST_ASSEMBLY_SECURED
#undef BLAST_ASSEMBLY_WIRED
#undef BLAST_ASSEMBLY_ELECTRONICS
#undef BLAST_ASSEMBLY_CABLE_COST
