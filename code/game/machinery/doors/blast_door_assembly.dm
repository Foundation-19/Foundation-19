// BLAST DOOR AND SHUTTER CONSTRUCTION
//
// Plasteel sheets make a blast door or shutter kit. Using the kit on a free floor tile, a door or a window
// (or in hand, for the tile you stand on) sets up an unfinished frame there, drawn above doors and windows.
// Construction steps, in order:
//   wrench (secure) -> cable coil (wire) -> airlock electronics -> multitool (set ID) -> screwdriver (finish)
// Each step can be reversed with the matching tool: wrench, wirecutters, crowbar. A crowbar on a loose frame
// packs it back into a kit, and a wrench takes a kit apart into sheets.
// A finished door can only be worked on while it is open: pry its maintenance hatch and unscrew the panel behind it,
// then set its ID with a multitool or take it apart (see /obj/machinery/door/blast/proc/maintenance_attackby()).

#define BLAST_ASSEMBLY_LOOSE		0
#define BLAST_ASSEMBLY_SECURED		1
#define BLAST_ASSEMBLY_WIRED		2
#define BLAST_ASSEMBLY_ELECTRONICS	3

#define BLAST_ASSEMBLY_CABLE_COST	2

// The kit, held in hand before it is set up.
/obj/item/blast_door_kit
	name = "blast door kit"
	desc = "The parts of a blast door, ready to be set up. Use it on a free floor tile, a door or a window, or use it in hand to set it up where you stand."
	icon = 'icons/obj/doors/rapid_pdoor.dmi'
	icon_state = "pdoor1"
	w_class = ITEM_SIZE_HUGE
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	force = 10
	throwforce = 5
	throw_range = 2
	var/assembly_type = /obj/structure/blast_door_assembly
	var/refund_amount = 8

/obj/item/blast_door_kit/Initialize()
	. = ..()
	// The sprite is a full door; shrink it so the item reads as something you can carry.
	transform = matrix(0.6, 0, 0, 0, 0.6, 0)

/obj/item/blast_door_kit/shutters
	name = "shutter kit"
	desc = "The parts of a set of shutters, ready to be set up. Use it on a free floor tile, a door or a window, or use it in hand to set it up where you stand."
	icon_state = "shutter1"
	w_class = ITEM_SIZE_LARGE
	assembly_type = /obj/structure/blast_door_assembly/shutters
	refund_amount = 4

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

// Which way a blast door on T should face to sit in the wall line around it, the same way mapped ones do:
// NORTH in an east-west line, EAST in a north-south line. Null if the surroundings don't say.
/proc/blast_door_auto_dir(turf/T)
	var/east_west = blast_door_blocks_side(get_step(T, EAST)) && blast_door_blocks_side(get_step(T, WEST))
	var/north_south = blast_door_blocks_side(get_step(T, NORTH)) && blast_door_blocks_side(get_step(T, SOUTH))
	if(east_west && !north_south)
		return NORTH
	if(north_south && !east_west)
		return EAST
	return null

/proc/blast_door_blocks_side(turf/T)
	if(!T)
		return FALSE
	if(T.density)
		return TRUE
	for(var/obj/O in T)
		if(istype(O, /obj/structure/wall_frame) || istype(O, /obj/structure/grille) || istype(O, /obj/machinery/door) || istype(O, /obj/structure/blast_door_assembly))
			return TRUE
		if(istype(O, /obj/structure/window))
			var/obj/structure/window/W = O
			if(W.is_fulltile())
				return TRUE
	return FALSE

/obj/item/blast_door_kit/attackby(obj/item/W, mob/user)
	if(isWrench(W))
		playsound(get_turf(src), 'sounds/items/Ratchet.ogg', 50, 1)
		to_chat(user, SPAN_NOTICE("You take \the [src] apart."))
		new /obj/item/stack/material/plasteel(get_turf(src), refund_amount)
		qdel(src)
		return TRUE
	return ..()

/obj/item/blast_door_kit/attack_self(mob/user)
	try_place(get_turf(user), user)

/obj/item/blast_door_kit/resolve_attackby(atom/A, mob/user, click_params)
	// Intercept clicks on turfs, doors, windows and tables before their own attackby (which would bash the window,
	// put the kit on the table, etc.)
	if(isturf(A) || (isobj(A) && blast_door_can_share_tile(A)))
		try_place(get_turf(A), user)
		return TRUE
	return ..()

// A click through a window's glass lands on the grille or floor under it, which the click code does not count as
// reachable from the next tile (the window is in the way), so it arrives here as a ranged click. Set it up anyway.
/obj/item/blast_door_kit/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag && isturf(user.loc) && (isturf(target) || (isobj(target) && blast_door_can_share_tile(target))))
		var/turf/T = get_turf(target)
		if(T && get_dist(user.loc, T) <= 1)
			try_place(T, user)
			return
	return ..()

/obj/item/blast_door_kit/proc/can_place_on(turf/T, mob/user, silent = FALSE)
	var/problem = blast_door_spot_problem(T)
	if(problem && !silent)
		to_chat(user, SPAN_WARNING(problem))
	return !problem

/obj/item/blast_door_kit/proc/try_place(turf/T, mob/user)
	if(!T || !can_place_on(T, user))
		return
	user.visible_message(SPAN_NOTICE("\The [user] starts setting up \the [src]."), SPAN_NOTICE("You start setting up \the [src]."))
	if(!do_after(user, 3 SECONDS, T, bonus_percentage = 25))
		return
	if(QDELETED(src) || user.get_active_hand() != src || get_dist(get_turf(user), T) > 1 || !can_place_on(T, user))
		return
	if(!user.unEquip(src, T))
		return
	var/obj/structure/blast_door_assembly/assembly = new assembly_type(T)
	var/auto_dir = blast_door_auto_dir(T)
	if(auto_dir)
		assembly.setDir(auto_dir)
	user.visible_message(SPAN_NOTICE("\The [user] sets up \the [assembly]."), SPAN_NOTICE("You set up \the [assembly]."))
	qdel(src)

// The placed, unfinished assembly.
/obj/structure/blast_door_assembly
	name = "blast door frame"
	desc = "An unfinished blast door."
	icon = 'icons/obj/doors/rapid_pdoor.dmi'
	icon_state = "pdoor0" // The open door: just the housing, which is what the frame is.
	anchored = FALSE
	density = FALSE
	// Drawn like a closed door of its kind: blast door frames above airlocks but below windows and objects,
	// shutter frames on the object plane like shutters. Under a window, alt-click the tile to reach it.
	plane = DEFAULT_PLANE
	layer = ABOVE_WINDOW_LAYER
	// Reachable through a window on its tile, like finished blast doors, so it can be worked on from either side.
	atom_flags = ATOM_FLAG_ADJACENT_EXCEPTION
	// Faces along the wall line it is set up in; alt-click turns it while it is loose. The finished door keeps the facing.
	obj_flags = OBJ_FLAG_ROTATABLE
	dir = NORTH
	var/state = BLAST_ASSEMBLY_LOOSE
	var/kit_type = /obj/item/blast_door_kit
	var/door_type = /obj/machinery/door/blast/regular/open
	var/obj/item/airlock_electronics/electronics
	var/id_tag

/obj/structure/blast_door_assembly/shutters
	name = "shutter frame"
	desc = "An unfinished set of shutters."
	icon_state = "shutter0"
	kit_type = /obj/item/blast_door_kit/shutters
	door_type = /obj/machinery/door/blast/shutters/open
	plane = OBJ_PLANE

/obj/structure/blast_door_assembly/Destroy()
	QDEL_NULL(electronics)
	return ..()

/obj/structure/blast_door_assembly/examine(mob/user, distance)
	. = ..()
	if(distance > 1)
		return
	switch(state)
		if(BLAST_ASSEMBLY_LOOSE)
			to_chat(user, "It is not secured to the floor. A <b>wrench</b> would secure it, or a <b>crowbar</b> would pack it back into a kit.")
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
				user.visible_message(SPAN_NOTICE("\The [user] starts packing \the [src] back into a kit."), SPAN_NOTICE("You start packing \the [src] back into a kit."))
				if(!do_after(user, 3 SECONDS, src, bonus_percentage = 25) || state != BLAST_ASSEMBLY_LOOSE || QDELETED(src))
					return TRUE
				var/obj/item/kit = new kit_type(get_turf(src))
				to_chat(user, SPAN_NOTICE("You pack \the [src] back into \a [kit]."))
				user.put_in_hands(kit)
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
	door.setDir(dir)
	if(id_tag)
		door.set_id_tag(id_tag)
	to_chat(user, SPAN_NOTICE("You finish \the [door].[id_tag ? "" : " It has no ID yet; while it is open, pry its maintenance hatch, unscrew the panel and use a multitool to set one."]"))
	// The electronics are used up by the door; deconstruction gives a fresh board back.
	qdel(src)

// Called by a finished blast door when it is cut apart.
/obj/structure/blast_door_assembly/proc/set_from_door(obj/machinery/door/blast/door)
	state = BLAST_ASSEMBLY_ELECTRONICS
	anchored = TRUE
	setDir(door.dir)
	id_tag = door.id_tag
	electronics = new /obj/item/airlock_electronics(src)
	update_icon()

#undef BLAST_ASSEMBLY_LOOSE
#undef BLAST_ASSEMBLY_SECURED
#undef BLAST_ASSEMBLY_WIRED
#undef BLAST_ASSEMBLY_ELECTRONICS
#undef BLAST_ASSEMBLY_CABLE_COST
