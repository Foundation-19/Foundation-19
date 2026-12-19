// BLAST DOORS
//
// Refactored 27.12.2014 by Atlantis
//
// Blast doors are supposed to be reinforced versions of regular doors. Instead of being manually
// controlled they use buttons or other means of remote control. This is why they cannot be emagged
// as they lack any ID scanning system, they just handle remote control signals. Subtypes have
// different icons, which are defined by set of variables. Subtypes are on bottom of this file.

// How far a blast door has been taken apart (see maintenance_attackby()).
#define BLAST_DECON_INTACT		0
#define BLAST_DECON_WIRES_CUT	1
#define BLAST_DECON_UNWELDED	2
#define BLAST_DECON_UNPLATED	3

#define BLAST_HATCH_CLOSED	0
#define BLAST_HATCH_PRIED	1
#define BLAST_HATCH_OPEN	2

/obj/machinery/door/blast
	name = "blast door"
	desc = "That looks like it doesn't open easily."
	icon = 'icons/obj/doors/rapid_pdoor.dmi'
	icon_state = null
	smoothing_groups = SMOOTH_GROUP_SHUTTERS_BLASTDOORS

	// Icon states for different shutter types. Simply change this instead of rewriting the update_icon proc.
	var/icon_state_open = null
	var/icon_state_opening = null
	var/icon_state_closed = null
	var/icon_state_closing = null

	var/icon_state_open_broken = null
	var/icon_state_closed_broken = null

	var/open_sound = 'sounds/machines/blastdoor_open.ogg'
	var/close_sound = 'sounds/machines/blastdoor_close.ogg'

	// Shut, a blast door is drawn above everything it shares a tile with (airlocks, windows, low walls, grilles,
	// tables); open, it is drawn below them.
	var/open_plane = DEFAULT_PLANE
	var/closed_plane = OBJ_PLANE

	closed_layer = ABOVE_WINDOW_LAYER
	dir = 1
	explosion_resistance = 25
	atom_flags = ATOM_FLAG_ADJACENT_EXCEPTION

	//Most blast doors are infrequently toggled and sometimes used with regular doors anyways,
	//turning this off prevents awkward zone geometry in places like medbay lobby, for example.
	block_air_zones = 0
	explosion_block = 3

	var/begins_closed = TRUE
	var/material/implicit_material
	var/assembly_type = /obj/structure/blast_door_assembly // What is left behind when the door is cut apart. Null to forbid deconstruction.
	// How long the maintenance hatch takes to pry and its panel to unscrew, with and without power.
	var/hatch_pry_time = 7 SECONDS
	var/hatch_screw_time = 3 SECONDS
	var/unpowered_hatch_pry_time = 2 SECONDS
	var/unpowered_hatch_screw_time = 2 SECONDS
	var/hatch_state = BLAST_HATCH_CLOSED
	var/heavy_plating = TRUE // Blast doors have armour plates to cut and pry off before they can be unbolted; shutters do not.
	var/decon_stage = BLAST_DECON_INTACT
	var/map_placed = FALSE // Placed by the map (not built in the round); see is_sealed().
	autoset_access = FALSE // Uses different system with buttons.
	pry_mod = 1.35

	uncreated_component_parts = list(
		/obj/item/stock_parts/radio/receiver,
		/obj/item/stock_parts/power/apc
	)
	// To be fleshed out and moved to parent door, but staying minimal for now.
	public_methods = list(
		/decl/public_access/public_method/open_door,
		/decl/public_access/public_method/close_door_delayed,
		/decl/public_access/public_method/toggle_door
	)
	stock_part_presets = list(/decl/stock_part_preset/radio/receiver/blast_door = 1)

/obj/machinery/door/blast/Initialize(mapload)
	. = ..()
	map_placed = mapload

	if(!begins_closed)
		icon_state = icon_state_open
		set_density(0)
		set_opacity(0)
		layer = open_layer
		plane = open_plane
	else
		// Doors that start shut used to keep the type's default plane until they first moved, so mapped blast doors
		// were drawn under windows until they had been cycled once.
		layer = closed_layer
		plane = closed_plane

	implicit_material = SSmaterials.get_material_by_name(MATERIAL_PLASTEEL)

/obj/machinery/door/blast/examine(mob/user, distance)
	. = ..()
	if((stat & BROKEN))
		to_chat(user, "It's broken.")
	if(hatch_state == BLAST_HATCH_OPEN)
		to_chat(user, "Its maintenance hatch is open.")
		if(distance <= 1)
			to_chat(user, "Its ID is [id_tag ? "\"[id_tag]\"" : "not set"]; a <b>multitool</b> would change it.")
	else if(assembly_type && distance <= 1)
		if(is_sealed())
			to_chat(user, "Its maintenance hatch is sealed; it is part of the facility's secured systems.")
		else if(hatch_state == BLAST_HATCH_PRIED)
			to_chat(user, "Its maintenance hatch has been pried open; a <b>screwdriver</b> would open the panel behind it.")
		else if(!density)
			to_chat(user, "Its maintenance hatch could be pried open with a <b>crowbar</b> while it is open[motors_live() ? ", though its powered locking motors will slow you down" : ""].")
	switch(decon_stage)
		if(BLAST_DECON_WIRES_CUT)
			to_chat(user, "Its wiring has been cut; it will not move until a <b>cable coil</b> splices it.")
		if(BLAST_DECON_UNWELDED)
			to_chat(user, "The welds holding its armour plates have been cut.")
		if(BLAST_DECON_UNPLATED)
			to_chat(user, "Its armour plates have been pried loose, exposing the bolts holding it in its housing.")

// Proc: Bumped()
// Parameters: 1 (AM - Atom that tried to walk through this object)
// Description: If we are open returns zero, otherwise returns result of parent function.
/obj/machinery/door/blast/Bumped(atom/AM)
	if(!density)
		return ..()
	else
		return 0

// Proc: update_icon()
// Parameters: None
// Description: Updates icon of this object. Uses icon state variables.
/obj/machinery/door/blast/on_update_icon()
	if(density)
		if(stat & BROKEN)
			icon_state = icon_state_closed_broken
		else
			icon_state = icon_state_closed
	else
		if(stat & BROKEN)
			icon_state = icon_state_open_broken
		else
			icon_state = icon_state_open
	SSradiation.resistance_cache.Remove(get_turf(src))
	return

// Proc: force_open()
// Parameters: None
// Description: Opens the door. No checks are done inside this proc.
/obj/machinery/door/blast/proc/force_open()
	operating = 1
	playsound(src.loc, open_sound, 100, 1)
	flick(icon_state_opening, src)
	set_density(0)
	update_nearby_tiles()
	update_icon()
	set_opacity(0)
	sleep(15)
	layer = open_layer
	plane = open_plane
	operating = 0

// Proc: force_close()
// Parameters: None
// Description: Closes the door. No checks are done inside this proc.
/obj/machinery/door/blast/proc/force_close()
	operating = 1
	close_hatch()
	playsound(src.loc, close_sound, 100, 1)
	layer = closed_layer
	plane = closed_plane
	flick(icon_state_closing, src)
	set_density(1)
	update_nearby_tiles()
	update_icon()
	set_opacity(1)
	sleep(15)
	operating = 0

// Proc: force_toggle()
// Parameters: None
// Description: Opens or closes the door, depending on current state. No checks are done inside this proc.
/obj/machinery/door/blast/proc/force_toggle()
	if(density)
		force_open()
	else
		force_close()

/obj/machinery/door/blast/get_material()
	return implicit_material

// Proc: attackby()
// Parameters: 2 (C - Item this object was clicked with, user - Mob which clicked this object)
// Description: If we are clicked with crowbar or wielded fire axe, try to manually open the door.
// This only works on broken doors, doors without power, or doors whose wiring has been cut (so a door shut while
// its wiring was cut can always be pried back open to reach its hatch). Also allows repair with Plasteel.
/obj/machinery/door/blast/attackby(obj/item/C as obj, mob/user as mob)
	add_fingerprint(user, 0, C)
	if(assembly_type && maintenance_attackby(C, user))
		return
	if(isCrowbar(C) || (istype(C, /obj/item/material/twohanded/fireaxe) && C:wielded == 1))
		if(operating)
			to_chat(user, SPAN_NOTICE("\The [src] is still moving."))
		else if(!motors_live())
			to_chat(user, SPAN_NOTICE("You begin prying at \the [src]..."))
			if(do_after(user, 2.5 SECONDS, src, bonus_percentage = 25))
				force_toggle()
		else
			to_chat(user, SPAN_NOTICE("[src]'s motors resist your effort."))
		return
	if(istype(C, /obj/item/stack/material) && C.get_material_name() == MATERIAL_PLASTEEL)
		var/amt = Ceiling((maxhealth - health)/150)
		if(!amt)
			to_chat(user, SPAN_NOTICE("\The [src] is already fully functional."))
			return
		var/obj/item/stack/P = C
		if(!P.can_use(amt))
			to_chat(user, SPAN_WARNING("You don't have enough sheets to repair this! You need at least [amt] sheets."))
			return
		to_chat(user, SPAN_NOTICE("You begin repairing \the [src]..."))
		if(do_after(user, 7 SECONDS, src, bonus_percentage = 25))
			if(P.use(amt))
				to_chat(user, SPAN_NOTICE("You have repaired \the [src]."))
				repair()
			else
				to_chat(user, SPAN_WARNING("You don't have enough sheets to repair this! You need at least [amt] sheets."))
		else
			to_chat(user, SPAN_WARNING("You must remain still while working on \the [src]."))
	check_force(C, user)



// Proc: maintenance_attackby()
// Parameters: 2 (C - Item used, user - Mob using it)
// Description: Handles the maintenance hatch, changing the ID and taking the door apart. Returns TRUE if the
// item was handled. All of it needs the door open, so closed (security) doors cannot be cut off from their
// buttons or taken apart from the outside. Shutting the door closes the hatch again. Harm intent skips all of
// this, so tools can still be used to bash the door or pry it (unpowered).
// Opening the hatch (faster without power, and on shutters): crowbar (pry the hatch) -> screwdriver (unscrew the panel)
// With the hatch open:
//   multitool: set the ID
//   shutters:    wirecutters (cut the wiring) -> welder (cut out of the housing)
//   blast doors: wirecutters (cut the wiring) -> welder (cut the plate welds) -> crowbar (pry the plates loose)
//                -> wrench (unbolt from the housing)
// The steps undo in reverse (cable coil splices the wiring), and the panel only screws shut once they are undone.
// While its wiring is cut the door will not move.
/obj/machinery/door/blast/proc/maintenance_attackby(obj/item/C, mob/user)
	if(user.a_intent == I_HURT)
		return FALSE
	var/hatch_tool = isCrowbar(C) || isScrewdriver(C)
	var/maintenance_tool = isMultitool(C) || isWelder(C) || isWirecutter(C) || isCoil(C) || isWrench(C)
	if(!hatch_tool && !maintenance_tool)
		return FALSE
	if(density || operating)
		if(isCrowbar(C) || isWrench(C) || isCoil(C) || isWirecutter(C))
			return FALSE // Crowbars pry unpowered doors; the rest have nothing to do on a closed door.
		to_chat(user, SPAN_WARNING("\The [src] must be open to reach its maintenance hatch."))
		return TRUE
	if(hatch_state != BLAST_HATCH_OPEN)
		if(hatch_tool)
			work_hatch(C, user)
			return TRUE
		if(isMultitool(C) || isWelder(C) || isWirecutter(C))
			to_chat(user, SPAN_WARNING("You need to open the maintenance hatch of \the [src] first: pry it with a <b>crowbar</b>, then unscrew the panel with a <b>screwdriver</b>."))
			return TRUE
		return FALSE
	if(isScrewdriver(C))
		close_panel(user)
		return TRUE
	if(isMultitool(C))
		try_set_id(C, user)
		return TRUE
	if(!heavy_plating)
		switch(decon_stage)
			if(BLAST_DECON_INTACT)
				if(isWirecutter(C))
					if(maintenance_step(C, user, 1 SECOND, "cutting the wiring of \the [src]", 'sounds/items/Wirecutter.ogg', BLAST_DECON_INTACT))
						set_decon_stage(BLAST_DECON_WIRES_CUT, user, "You cut the wiring of \the [src]. It will not move until it is spliced back with a cable coil.")
					return TRUE
			if(BLAST_DECON_WIRES_CUT)
				if(isCoil(C))
					splice_wiring(C, user, 1 SECOND)
					return TRUE
				if(isWelder(C))
					if(maintenance_step(C, user, 6 SECONDS, "cutting \the [src] out of its housing", 'sounds/items/Welder2.ogg', BLAST_DECON_WIRES_CUT))
						dismantle_into_assembly(user)
					return TRUE
		to_chat(user, SPAN_WARNING("That will not help right now. Examine \the [src] to see how far it has been taken apart."))
		return TRUE
	switch(decon_stage)
		if(BLAST_DECON_INTACT)
			if(isWirecutter(C))
				if(maintenance_step(C, user, 3 SECONDS, "cutting the wiring of \the [src]", 'sounds/items/Wirecutter.ogg', BLAST_DECON_INTACT))
					set_decon_stage(BLAST_DECON_WIRES_CUT, user, "You cut the wiring of \the [src]. It will not move until it is spliced back with a cable coil.")
				return TRUE
		if(BLAST_DECON_WIRES_CUT)
			if(isCoil(C))
				splice_wiring(C, user, 2 SECONDS)
				return TRUE
			if(isWelder(C))
				if(maintenance_step(C, user, 8 SECONDS, "cutting the welds holding the armour plates of \the [src]", 'sounds/items/Welder2.ogg', BLAST_DECON_WIRES_CUT))
					set_decon_stage(BLAST_DECON_UNWELDED, user, "You cut through the welds holding the armour plates of \the [src].")
				return TRUE
		if(BLAST_DECON_UNWELDED)
			if(isWelder(C))
				if(maintenance_step(C, user, 8 SECONDS, "welding the armour plates of \the [src] back in place", 'sounds/items/Welder2.ogg', BLAST_DECON_UNWELDED))
					set_decon_stage(BLAST_DECON_WIRES_CUT, user, "You weld the armour plates of \the [src] back in place. The wiring still needs splicing.")
				return TRUE
			if(isCrowbar(C))
				if(maintenance_step(C, user, 6 SECONDS, "prying the armour plates of \the [src] loose", 'sounds/items/Crowbar.ogg', BLAST_DECON_UNWELDED))
					set_decon_stage(BLAST_DECON_UNPLATED, user, "You pry the armour plates of \the [src] loose, exposing the bolts holding it in its housing.")
				return TRUE
		if(BLAST_DECON_UNPLATED)
			if(isCrowbar(C))
				if(maintenance_step(C, user, 4 SECONDS, "levering the armour plates of \the [src] back into place", 'sounds/items/Crowbar.ogg', BLAST_DECON_UNPLATED))
					set_decon_stage(BLAST_DECON_UNWELDED, user, "You lever the armour plates of \the [src] back into place. They still need welding.")
				return TRUE
			if(isWrench(C))
				if(maintenance_step(C, user, 6 SECONDS, "unbolting \the [src] from its housing", 'sounds/items/Ratchet.ogg', BLAST_DECON_UNPLATED))
					dismantle_into_assembly(user)
				return TRUE
	to_chat(user, SPAN_WARNING("That will not help right now. Examine \the [src] to see how far it has been taken apart."))
	return TRUE

// Proc: is_sealed()
// Description: Doors placed by the map that answer to an access-locked button (security, containment, armouries and
// the like) keep their maintenance panel sealed, so they cannot be re-IDed or taken apart. Doors built in the round,
// and mapped doors only public buttons control, can be worked on.
/obj/machinery/door/blast/proc/is_sealed()
	if(!map_placed || !id_tag)
		return FALSE
	for(var/obj/machinery/button/button in SSmachines.machinery)
		if(button.id_tag == id_tag && length(button.req_access))
			return TRUE
	return FALSE

// Proc: motors_live()
// Description: Whether the door's motors are working: it has power, is not broken and its wiring is intact.
// Dead motors let the door be pried by hand and its hatch opened quickly.
/obj/machinery/door/blast/proc/motors_live()
	return !(stat & (NOPOWER|BROKEN)) && decon_stage == BLAST_DECON_INTACT

// Proc: maintenance_step()
// Description: Runs one timed maintenance step. Returns TRUE if it finished with the door still in the expected state.
/obj/machinery/door/blast/proc/maintenance_step(obj/item/C, mob/user, duration, action, sound, expected_stage)
	if(!can_start_step(user))
		return FALSE
	if(isWelder(C))
		var/obj/item/weldingtool/WT = C
		if(!WT.remove_fuel(0, user))
			return FALSE
	playsound(loc, sound, 50, 1)
	user.visible_message(SPAN_WARNING("\The [user] starts [action]."), SPAN_NOTICE("You start [action]."))
	if(!do_after(user, duration, src, bonus_percentage = 25))
		step_interrupted(user, action)
		return FALSE
	if(QDELETED(src) || density || operating || !panel_open || decon_stage != expected_stage || user.get_active_hand() != C)
		step_interrupted(user, action)
		return FALSE
	if(isWelder(C))
		var/obj/item/weldingtool/WT = C
		if(!WT.isOn())
			return FALSE
	return TRUE

/obj/machinery/door/blast/proc/set_decon_stage(new_stage, mob/user, message)
	decon_stage = new_stage
	to_chat(user, SPAN_NOTICE(message))

// Proc: splice_wiring()
// Description: Splices cut wiring back together with one length of cable.
/obj/machinery/door/blast/proc/splice_wiring(obj/item/stack/cable_coil/coil, mob/user, duration)
	if(!coil.can_use(1))
		to_chat(user, SPAN_WARNING("You need a length of cable to splice the wiring."))
		return
	if(maintenance_step(coil, user, duration, "splicing the wiring of \the [src]", 'sounds/items/Deconstruct.ogg', BLAST_DECON_WIRES_CUT) && coil.use(1))
		set_decon_stage(BLAST_DECON_INTACT, user, "You splice the wiring of \the [src] back together.")

// Proc: work_hatch()
// Description: Pries the maintenance hatch open (crowbar), then unscrews the panel behind it (screwdriver). Slower while
// the door has power, as its locking motors fight back. A crowbar on a pried hatch pushes it shut again.
/obj/machinery/door/blast/proc/work_hatch(obj/item/C, mob/user)
	var/area/A = get_area(src)
	if(!A?.can_modify_area())
		to_chat(user, SPAN_NOTICE("\The [src] deflects all attempts to interact with it!"))
		return
	// The seal only stops work starting on an intact door. A door that was already being worked on when it became
	// sealed (an access board fitted to its button) can still be finished, put back together or have its hatch shut.
	if(decon_stage == BLAST_DECON_INTACT && !(hatch_state == BLAST_HATCH_PRIED && isCrowbar(C)) && is_sealed())
		to_chat(user, SPAN_WARNING("The maintenance hatch of \the [src] is sealed shut. It is part of the facility's secured systems."))
		return
	var/powered = motors_live()
	switch(hatch_state)
		if(BLAST_HATCH_CLOSED)
			if(!isCrowbar(C))
				to_chat(user, SPAN_WARNING("The maintenance hatch of \the [src] has to be pried open with a <b>crowbar</b> first."))
				return
			if(hatch_step(C, user, powered ? hatch_pry_time : unpowered_hatch_pry_time, "prying open the maintenance hatch of \the [src][powered ? " against its locking motors" : ""]", 'sounds/items/Crowbar.ogg', BLAST_HATCH_CLOSED))
				hatch_state = BLAST_HATCH_PRIED
				to_chat(user, SPAN_NOTICE("You pry open the maintenance hatch of \the [src], exposing the screws of its panel."))
		if(BLAST_HATCH_PRIED)
			if(isCrowbar(C))
				playsound(loc, 'sounds/items/Crowbar.ogg', 50, 1)
				hatch_state = BLAST_HATCH_CLOSED
				to_chat(user, SPAN_NOTICE("You push the maintenance hatch of \the [src] shut."))
				return
			if(hatch_step(C, user, powered ? hatch_screw_time : unpowered_hatch_screw_time, "unscrewing the maintenance panel of \the [src]", 'sounds/items/Screwdriver.ogg', BLAST_HATCH_PRIED))
				hatch_state = BLAST_HATCH_OPEN
				panel_open = TRUE
				to_chat(user, SPAN_NOTICE("You open the maintenance panel of \the [src]."))

// Proc: close_panel()
// Description: Screws the panel behind the hatch shut again. Only once any teardown has been undone.
/obj/machinery/door/blast/proc/close_panel(mob/user)
	if(decon_stage != BLAST_DECON_INTACT)
		to_chat(user, SPAN_WARNING("\The [src] needs to be put back together before its panel will close."))
		return
	if(hatch_step(null, user, motors_live() ? hatch_screw_time : unpowered_hatch_screw_time, "screwing shut the maintenance panel of \the [src]", 'sounds/items/Screwdriver.ogg', BLAST_HATCH_OPEN) && decon_stage == BLAST_DECON_INTACT)
		hatch_state = BLAST_HATCH_PRIED
		panel_open = FALSE
		to_chat(user, SPAN_NOTICE("You screw the maintenance panel of \the [src] shut. A <b>crowbar</b> would push the hatch closed, or shutting the door will."))

/obj/machinery/door/blast/proc/hatch_step(obj/item/C, mob/user, duration, action, sound, expected_state)
	if(!can_start_step(user))
		return FALSE
	playsound(loc, sound, 50, 1)
	user.visible_message(SPAN_NOTICE("\The [user] starts [action]."), SPAN_NOTICE("You start [action]."))
	if(!do_after(user, duration, src, bonus_percentage = 25) || QDELETED(src) || density || operating || hatch_state != expected_state)
		step_interrupted(user, action)
		return FALSE
	return TRUE

// Timed steps on a door cannot overlap: a second one would be refused by do_after without a word.
/obj/machinery/door/blast/proc/can_start_step(mob/user)
	if(LAZYACCESS(user.do_afters, src))
		to_chat(user, SPAN_WARNING("You are already working on \the [src]."))
		return FALSE
	return TRUE

// do_after() stops silently when the user moves, swaps hands or changes what they hold, so say what happened.
/obj/machinery/door/blast/proc/step_interrupted(mob/user, action)
	if(QDELETED(src) || QDELETED(user))
		return
	if(density || operating)
		to_chat(user, SPAN_WARNING("\The [src] shut before you finished [action]."))
	else
		to_chat(user, SPAN_WARNING("You stop [action]. Stay still and keep the tool in hand until it is done."))

// Shutting the door closes the hatch over everything.
/obj/machinery/door/blast/proc/close_hatch()
	hatch_state = BLAST_HATCH_CLOSED
	panel_open = FALSE

// Proc: dismantle_into_assembly()
// Description: Turns the door back into a finished-but-unsealed assembly.
/obj/machinery/door/blast/proc/dismantle_into_assembly(mob/user)
	var/obj/structure/blast_door_assembly/assembly = new assembly_type(get_turf(src))
	assembly.set_from_door(src)
	user.visible_message(SPAN_NOTICE("\The [user] takes \the [src] out of its housing."), SPAN_NOTICE("You take \the [src] out of its housing."))
	qdel(src)

// Proc: try_set_id()
// Parameters: 2 (M - multitool used, user - Mob setting the ID)
// Description: Lets a player change which ID the door answers to. Needs the door open and its panel unscrewed.
/obj/machinery/door/blast/proc/try_set_id(obj/item/M, mob/user)
	var/new_id = sanitizeSafe(input(user, "Enter the ID this door will answer to. Buttons and blast door chips with the same ID will control it.", name, id_tag) as null|text, MAX_NAME_LEN)
	if(!new_id || QDELETED(src) || density || !panel_open || user.incapacitated() || get_dist(get_turf(user), get_turf(src)) > 1 || user.get_active_hand() != M)
		return
	set_id_tag(new_id)
	to_chat(user, SPAN_NOTICE("You set the ID of \the [src] to \"[id_tag]\"."))

// Proc: set_id_tag()
// Parameters: 1 (new_id - ID this door should answer to)
// Description: Sets the door's ID and the ID of its radio receiver.
/obj/machinery/door/blast/proc/set_id_tag(new_id)
	id_tag = new_id
	for(var/obj/item/stock_parts/radio/radio in component_parts)
		radio.id_tag = new_id

// Proc: open()
// Parameters: None
// Description: Opens the door. Does necessary checks. Automatically closes if autoclose is true
/obj/machinery/door/blast/open()
	if (operating || (stat & BROKEN || stat & NOPOWER) || decon_stage != BLAST_DECON_INTACT)
		return
	force_open()
	if(autoclose)
		spawn(150)
			close()
	return 1

// Proc: close()
// Parameters: None
// Description: Closes the door. Does necessary checks.
/obj/machinery/door/blast/close()
	if (operating || (stat & BROKEN || stat & NOPOWER) || decon_stage != BLAST_DECON_INTACT)
		return
	force_close()

/obj/machinery/door/blast/toggle()
	if (operating || (stat & BROKEN || stat & NOPOWER) || decon_stage != BLAST_DECON_INTACT)
		return
	force_toggle()

// Proc: repair()
// Parameters: None
// Description: Fully repairs the blast door.
/obj/machinery/door/blast/proc/repair()
	health = maxhealth
	set_broken(FALSE)
	queue_icon_update()

/obj/machinery/door/blast/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group) return 1
	return ..()

/obj/machinery/door/blast/do_simple_ranged_interaction(mob/user)
	return TRUE

// Used with mass drivers to time the close.
/obj/machinery/door/blast/proc/delayed_close()
	set waitfor = FALSE
	sleep(5 SECONDS)
	close()

/decl/public_access/public_method/close_door_delayed
	name = "delayed close door"
	desc = "Closes the door if possible, after a short delay."
	call_proc = TYPE_PROC_REF(/obj/machinery/door/blast, delayed_close)

/decl/stock_part_preset/radio/receiver/blast_door
	frequency = BLAST_DOORS_FREQ
	receive_and_call = list(
		"open_door" = /decl/public_access/public_method/open_door,
		"close_door_delayed" = /decl/public_access/public_method/close_door_delayed,
		"toggle_door" = /decl/public_access/public_method/toggle_door
	)

/obj/machinery/button/blast_door
	icon = 'icons/obj/stationobjs.dmi'
	name = "remote blast door-control"
	desc = "It controls blast doors, remotely."
	icon_state = "blastctrl"
	stock_part_presets = list(/decl/stock_part_preset/radio/basic_transmitter/blast_door_button = 1)
	// Mapped buttons carry the same blast door chip players build, so opening one shows (and can yield) the chip.
	uncreated_component_parts = list(
		/obj/item/stock_parts/power/apc,
		/obj/item/stock_parts/radio/transmitter/basic/buildable/blast_door
	)

/decl/stock_part_preset/radio/basic_transmitter/blast_door_button
	transmit_on_change = list(
		"toggle_door" = /decl/public_access/public_variable/button_active,
	)
	frequency = BLAST_DOORS_FREQ

/obj/machinery/button/blast_door/on_update_icon()
	if(panel_open)
		icon_state = "doorctrl-open"
	else if(operating)
		icon_state = "blastctrl1"
	else
		icon_state = "blastctrl"

// SUBTYPE: Regular
// Your classical blast door, found almost everywhere.
/obj/machinery/door/blast/regular

	icon_state = "pdoor1"
	icon_state_open = "pdoor0"
	icon_state_opening = "pdoorc0"
	icon_state_closed = "pdoor1"
	icon_state_closing = "pdoorc1"

	icon_state_open_broken = "blast_open_broken"
	icon_state_closed_broken = "blast_closed_broken"

	min_force = 30
	maxhealth = 1000
	block_air_zones = 1

/obj/machinery/door/blast/regular/escape_pod
	name = "Escape Pod release Door"
	assembly_type = null // Part of the evacuation system; do not allow it to be cut apart.

/obj/machinery/door/blast/regular/escape_pod/Process()
	if(evacuation_controller.emergency_evacuation && evacuation_controller.state >= EVAC_LAUNCHING && src.icon_state == icon_state_closed)
		src.force_open()
	. = ..()

/obj/machinery/door/blast/regular/open
	begins_closed = FALSE

// SUBTYPE: Shutters
// Nicer looking, and also weaker, shutters. Found in kitchen and similar areas.
/obj/machinery/door/blast/shutters
	name = "shutters"
	desc = "A set of mechanized shutters made of a pretty sturdy material."

	icon_state = "shutter1"
	icon_state_open = "shutter0"
	icon_state_opening = "shutterc0"
	icon_state_closed = "shutter1"
	icon_state_closing = "shutterc1"

	icon_state_open_broken = "shutter_open_broken"
	icon_state_closed_broken = "shutter_closed_broken"

	assembly_type = /obj/structure/blast_door_assembly/shutters
	hatch_pry_time = 4 SECONDS
	hatch_screw_time = 3 SECONDS
	unpowered_hatch_pry_time = 1 SECOND
	unpowered_hatch_screw_time = 1 SECOND
	heavy_plating = FALSE
	open_sound = 'sounds/machines/shutters_open.ogg'
	close_sound = 'sounds/machines/shutters_close.ogg'
	open_plane = OBJ_PLANE
	plane = OBJ_PLANE
	min_force = 15
	maxhealth = 500
	explosion_resistance = 10
	pry_mod = 0.55

/obj/machinery/door/blast/shutters/open
	begins_closed = FALSE

/obj/machinery/door/blast/shutters/attack_generic(mob/user, damage)
	if(stat & BROKEN)
		qdel(src)
	..()
