/obj/structure/table
	name = "table"
	desc = "A table for putting things on. Or standing on, if you really want to."
	icon = 'icons/obj/smooth_structures/table.dmi'
	icon_state = "table-0"
	density = TRUE
	anchored = TRUE
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_CLIMBABLE
	layer = TABLE_LAYER
	throwpass = 1
	mob_offset = 12
	health_max = 10
	material = DEFAULT_FURNITURE_MATERIAL
	var/material_alteration = MATERIAL_ALTERATION_NONE
	var/flipped = 0
	var/can_flip = TRUE
	var/frame = /obj/structure/table_frame
	var/framestack = /obj/item/stack/material/rods
	var/framestackamount = 2
	var/buildstack = /obj/item/stack/material/aluminium
	var/buildstackamount = 1
	var/deconstruction_ready = TRUE
	// Carpet type to return; table materials are handled through their material datums.
	var/carpet_stack

	// Controls whether this table can be reinforced.
	var/can_reinforce = 1

	var/manipulating = 0
	var/material/reinforced = null

	// Gambling tables. I'd prefer reinforced with carpet/felt/cloth/whatever, but AFAIK it's either harder or impossible to get /obj/item/stack/material of those.
	// Convert if/when you can easily get stacks of these.
	var/carpeted = 0

	// Bitmask-smoothed table appearance. Set by presets and dynamically
	// resolved for material-plated tables.
	var/smooth_icon = null
	var/smooth_icon_state = null
	var/smooth_tint = FALSE
	var/tmp/smooth_junction = 0

	connections = list("nw0", "ne0", "sw0", "se0")

/obj/structure/table/New()
	if(istext(material))
		material = SSmaterials.get_material_by_name(material)
	if(istext(reinforced))
		reinforced = SSmaterials.get_material_by_name(reinforced)
	..()

/obj/structure/table/proc/update_material()
	var/new_health = 0
	if(!material)
		new_health = 10
	else
		new_health = material.integrity / 2
		if(reinforced)
			new_health += reinforced.integrity / 2
	set_max_health(new_health)

/obj/structure/table/damage_health(damage, damage_type, skip_death_state_change, severity)
	// If the table is made of a brittle material, and is *not* reinforced with a non-brittle material, damage is multiplied by TABLE_BRITTLE_MATERIAL_MULTIPLIER
	if(material?.is_brittle())
		if(reinforced)
			if(reinforced.is_brittle())
				damage *= TABLE_BRITTLE_MATERIAL_MULTIPLIER
		else
			damage *= TABLE_BRITTLE_MATERIAL_MULTIPLIER
	. = ..()

/obj/structure/table/handle_death_change(new_death_state)
	if(new_death_state)
		visible_message(SPAN_WARNING("\The [src] breaks down!"))
		break_to_parts()

/obj/structure/table/Initialize()
	. = ..()

	// One table per turf.
	for(var/obj/structure/table/T in loc)
		if(T != src)
			// There's another table here that's not us, so return this one to parts.
			// break_to_parts calls qdel(src)
			break_to_parts(full_return = 1)
			return

	// reset color/alpha, since they're set for nice map previews
	color = "#ffffff"
	alpha = 255
	update_connections(1)
	update_icon()
	update_desc()
	update_material()

/obj/structure/table/examine(mob/user)
	. = ..()
	. += deconstruction_hints(user)

/obj/structure/table/Destroy()
	material = null
	reinforced = null
	update_connections(1) // Update tables around us to ignore us (material=null forces no connections)
	for(var/obj/structure/table/T in oview(src, 1))
		T.update_icon()
	. = ..()

/obj/structure/table/proc/narsie_act()
	new /obj/structure/table/wood(loc)
	qdel(src)

/obj/structure/table/attackby(obj/item/W, mob/user, click_params)
	if(flipped == TRUE)
		return ..()

	var/list/modifiers = params2list(click_params)
	if(LAZYACCESS(modifiers, RIGHT_CLICK))
		if(isWrench(W))
			if(!deconstruction_ready)
				to_chat(user, SPAN_NOTICE("The top cover is still welded in place."))
				return TRUE
			dismantle(W, user)
			return TRUE
		if(isScrewdriver(W))
			if(!deconstruction_ready)
				to_chat(user, SPAN_NOTICE("The top cover is still welded in place."))
				return TRUE
			to_chat(user, SPAN_NOTICE("You start disassembling [src]..."))
			if(do_after(user, 2 SECONDS, src))
				deconstruct(TRUE)
			return TRUE
		if(reinforced && isWelder(W))
			var/obj/item/weldingtool/F = W
			if(!F.welding)
				to_chat(user, SPAN_WARNING("The welder needs to be on."))
				return TRUE
			to_chat(user, SPAN_NOTICE("You start adjusting the reinforced table's cover..."))
			if(do_after(user, 5 SECONDS, src) && F.remove_fuel(1, user))
				deconstruction_ready = !deconstruction_ready
				to_chat(user, SPAN_NOTICE(deconstruction_ready ? "You loosen the table's cover." : "You weld the table's cover into place."))
			return TRUE

	if(carpeted && isCrowbar(W))
		user.visible_message(SPAN_NOTICE("\The [user] removes the carpet from \the [src]."),
							SPAN_NOTICE("You remove the carpet from \the [src]."))
		if(carpet_stack)
			new carpet_stack(loc)
		else
			new /obj/item/stack/tile/carpet(loc)
		carpet_stack = null
		carpeted = 0
		update_icon()
		return 1

	if(!carpeted && material && istype(W, /obj/item/stack/tile/carpet))
		var/obj/item/stack/tile/carpet/C = W
		var/carpet_type = C.type
		if(C.use(1))
			user.visible_message(SPAN_NOTICE("\The [user] adds \the [C] to \the [src]."),
								SPAN_NOTICE("You add \the [C] to \the [src]."))
			carpet_stack = carpet_type
			carpeted = 1
			update_icon()
			return 1
		else
			to_chat(user, SPAN_WARNING("You don't have enough carpet!"))
		return

	if(health_damaged() && isWelder(W))
		var/obj/item/weldingtool/F = W
		if(F.welding)
			to_chat(user, SPAN_NOTICE("You begin reparing damage to \the [src]."))
			playsound(src.loc, 'sounds/items/Welder.ogg', 50, 1)
			if(!do_after(user, 2.5 SECONDS, src, bonus_percentage = 25) || !F.remove_fuel(1, user))
				return
			user.visible_message(SPAN_NOTICE("\The [user] repairs some damage to \the [src]."),
										  SPAN_NOTICE("You repair some damage to \the [src]."))
			restore_health(get_max_health() / 5) // 20% repair per application
			return 1
		return

	if(istype(W, /obj/item/hand)) //playing cards
		var/obj/item/hand/H = W
		if(H.cards && H.cards.len == 1)
			usr.visible_message("\The [user] plays \the [H.cards[1].name].")
		return

	if(user.a_intent == I_HURT)
		return ..()

	if(isrobot(user))
		return

	if(W.loc != user) // This should stop mounted modules ending up outside the module.
		return

	if(user.unEquip(W, src.loc))
		auto_align(W, click_params)
		AfterPutItemOnTable(W, user)
		return 1

	return ..()

/obj/structure/table/proc/AfterPutItemOnTable(obj/item/I, mob/living/user)
	return

/obj/structure/table/proc/reinforce_table(obj/item/stack/material/S, mob/user)
	if(reinforced)
		to_chat(user, SPAN_WARNING("\The [src] is already reinforced!"))
		return

	if(!can_reinforce)
		to_chat(user, SPAN_WARNING("\The [src] cannot be reinforced!"))
		return

	if(!material)
		to_chat(user, SPAN_WARNING("Plate \the [src] before reinforcing it!"))
		return

	if(flipped == TRUE)
		to_chat(user, SPAN_WARNING("Put \the [src] back in place before reinforcing it!"))
		return

	var/material/reinforcement = S.get_material()
	if(!istype(reinforcement))
		to_chat(user, SPAN_WARNING("You cannot reinforce [src] with [S]."))
		return
	if(manipulating)
		return
	manipulating = TRUE
	to_chat(user, SPAN_NOTICE("You begin reinforcing [src] with [reinforcement.display_name]."))
	if(!do_after(user, 2.5 SECONDS, src, bonus_percentage = 25) || !S.use(1))
		manipulating = FALSE
		return
	user.visible_message(
		SPAN_NOTICE("\The [user] reinforces [src] with [reinforcement.display_name]."),
		SPAN_NOTICE("You finish reinforcing [src]."),
	)
	reinforced = reinforcement
	deconstruction_ready = FALSE
	manipulating = FALSE
	update_desc()
	update_icon()
	update_material()

/obj/structure/table/update_desc()
	desc = initial(desc)
	name = initial(name)
	. = ..()
	if(material)
		if(material_alteration & MATERIAL_ALTERATION_NAME)
			name = "[material.display_name] table"
		if(material_alteration & MATERIAL_ALTERATION_DESC)
			desc += " It's made of [material.use_name]."

	if(reinforced)
		if(material_alteration & MATERIAL_ALTERATION_NAME)
			name = "reinforced [name]"
		if(material_alteration & MATERIAL_ALTERATION_DESC)
			desc += " This one seems to be reinforced with [reinforced.display_name]."

/obj/structure/table/proc/dismantle(obj/item/wrench/W, mob/user)
	reset_mobs_offset()
	if(manipulating || !deconstruction_ready)
		return
	manipulating = 1
	user.visible_message(SPAN_NOTICE("\The [user] begins dismantling \the [src]."),
								  SPAN_NOTICE("You begin dismantling \the [src]."))
	playsound(src.loc, 'sounds/items/Ratchet.ogg', 50, 1)
	if(!do_after(user, 2.5 SECONDS, src, bonus_percentage = 25))
		manipulating = 0
		return
	user.visible_message(SPAN_NOTICE("\The [user] dismantles \the [src]."),
								  SPAN_NOTICE("You dismantle \the [src]."))
	deconstruct(TRUE, TRUE)
	return

/obj/structure/table/proc/return_frame()
	if(!frame)
		return
	var/obj/structure/table_frame/frame_object = new frame(loc)
	frame_object.framestack = framestack
	frame_object.framestackamount = framestackamount

/obj/structure/table/proc/deconstruct(disassembled = TRUE, wrench_disassembly = FALSE)
	var/turf/T = get_turf(src)
	if(buildstack)
		if(ispath(buildstack, /obj/item/stack/material))
			new buildstack(T, buildstackamount, material?.name, reinforced?.name)
		else
			new buildstack(T, buildstackamount)
	else
		if(material)
			material.place_sheet(T)
		if(reinforced)
			reinforced.place_sheet(T)
	if(carpeted)
		var/carpet_type = carpet_stack || /obj/item/stack/tile/carpet
		new carpet_type(T)
	if(wrench_disassembly)
		if(framestack)
			new framestack(T, framestackamount)
	else
		return_frame()
	qdel(src)

/obj/structure/table/proc/deconstruction_hints(mob/user)
	if(!deconstruction_ready)
		return SPAN_NOTICE("The top cover is firmly <b>welded</b> on.")
	return SPAN_NOTICE("The top cover has been <i>welded</i> loose and the main frame's <b>bolts</b> are exposed.")

// Returns a list of /obj/item/material/shard objects that were created as a result of this table's breakage.
// Used for !fun! things such as embedding shards in the faces of tableslammed people.

// The repeated
//	 S = [x].place_shard(loc)
//	 if(S) shards += S
// is to avoid filling the list with nulls, as place_shard won't place shards of certain materials (holo-wood, holo-steel)

/obj/structure/table/proc/break_to_parts(full_return = 0)
	reset_mobs_offset()
	var/list/shards = list()
	var/obj/item/material/shard/S = null
	if(reinforced)
		if(reinforced.stack_type && (full_return || prob(20)))
			reinforced.place_sheet(loc)
		else
			S = reinforced.place_shard(loc)
			if(S) shards += S
	if(material)
		if(material.stack_type && (full_return || prob(20)))
			material.place_sheet(loc)
		else
			S = material.place_shard(loc)
			if(S) shards += S
	if(carpeted && (full_return || prob(50))) // Higher chance to get the carpet back intact, since there's no non-intact option
		if(carpet_stack)
			new carpet_stack(src.loc)
		else
			new /obj/item/stack/tile/carpet(src.loc)
	return_frame()
	qdel(src)
	return shards

/obj/structure/table/proc/get_smooth_icon()
	if(!material)
		return null

	// Explicit icon overrides take priority.
	if(smooth_icon)
		return smooth_icon

	// Carpeted tables use their own appearance when one isn't specified.
	if(carpeted)
		return 'icons/obj/smooth_structures/poker_table.dmi'

	if(reinforced)
		if(material.name == MATERIAL_GLASS)
			if(reinforced.name == MATERIAL_TITANIUM)
				return 'icons/obj/smooth_structures/titaniumglass_table.dmi'
			return 'icons/obj/smooth_structures/rglass_table.dmi'

		if(material.name == MATERIAL_PHORON_GLASS)
			if(reinforced.name == MATERIAL_TITANIUM)
				return 'icons/obj/smooth_structures/plastitaniumglass_table.dmi'
			return 'icons/obj/smooth_structures/rplasmaglass_table.dmi'

		return 'icons/obj/smooth_structures/reinforced_table.dmi'

	if(material.name == MATERIAL_BRONZE)
		return 'icons/obj/smooth_structures/brass_table.dmi'

	if(material.name == MATERIAL_GLASS)
		return 'icons/obj/smooth_structures/glass_table.dmi'

	if(material.name == MATERIAL_PHORON_GLASS)
		return 'icons/obj/smooth_structures/plasmaglass_table.dmi'

	if(findtext(material.name, "wood") || findtext(material.name, "walnut") || findtext(material.name, "maple") || findtext(material.name, "mahogany") || findtext(material.name, "ebony"))
		return 'icons/obj/smooth_structures/wood_table.dmi'

	return 'icons/obj/smooth_structures/table_greyscale.dmi'


/obj/structure/table/proc/get_smooth_icon_state()
	if(!material)
		return null

	if(smooth_icon_state)
		return smooth_icon_state

	if(carpeted)
		return "poker_table"

	if(reinforced)
		if(material.name == MATERIAL_GLASS)
			if(reinforced.name == MATERIAL_TITANIUM)
				return "titaniumglass_table"
			return "rglass_table"

		if(material.name == MATERIAL_PHORON_GLASS)
			if(reinforced.name == MATERIAL_TITANIUM)
				return "plastitaniumglass_table"
			return "rplasmaglass_table"

		return "reinforced_table"

	if(material.name == MATERIAL_BRONZE)
		return "brass_table"

	if(material.name == MATERIAL_GLASS)
		return "glass_table"

	if(material.name == MATERIAL_PHORON_GLASS)
		return "plasmaglass_table"

	if(findtext(material.name, "wood") || findtext(material.name, "walnut") || findtext(material.name, "maple") || findtext(material.name, "mahogany") || findtext(material.name, "ebony"))
		return "wood_table"

	return "table_greyscale"

/obj/structure/table/proc/get_smooth_tint()
	if(!(material_alteration & MATERIAL_ALTERATION_COLOR))
		return FALSE
	if(smooth_icon)
		return smooth_tint
	if(reinforced || carpeted)
		return FALSE
	if(material && (material.name == MATERIAL_BRONZE || material.name == MATERIAL_GLASS || material.name == MATERIAL_PHORON_GLASS))
		return FALSE
	return TRUE

/obj/structure/table/proc/can_smooth_with(obj/structure/table/T)
	if(!T || T.flipped != flipped || !T.material || !material)
		return FALSE
	if(!T.can_connect())
		return FALSE
	return T.material.name == material.name && T.get_smooth_icon() == get_smooth_icon() && T.get_smooth_icon_state() == get_smooth_icon_state()

/obj/structure/table/proc/get_smooth_mask()
	return smooth_junction

/obj/structure/table/on_update_icon()
	if(flipped != TRUE)
		mob_offset = initial(mob_offset)
		cut_overlays()

		var/table_icon = get_smooth_icon()
		var/table_icon_state = get_smooth_icon_state()
		if(table_icon && table_icon_state)
			icon = table_icon
			icon_state = "[table_icon_state]-[get_smooth_mask()]"
			if(get_smooth_tint() && material?.icon_colour)
				color = material.icon_colour
			else
				color = "#ffffff"
			alpha = 255
		else
			icon = initial(icon)
			icon_state = "frame"
			color = "#ffffff"
			alpha = 255
	else
		mob_offset = 0
		icon = initial(icon)
		cut_overlays()
		var/type = 0
		var/tabledirs = 0
		for(var/direction in list(turn(dir, 90), turn(dir, -90)))
			var/obj/structure/table/T = locate(/obj/structure/table, get_step(src, direction))
			if(T?.flipped == TRUE && T.dir == src.dir && material && T.material && T.material.name == material.name)
				type++
				tabledirs |= direction

		type = "[type]"
		if(type == "1")
			if(tabledirs & turn(dir, 90))
				type += "-"
			if(tabledirs & turn(dir, -90))
				type += "+"

		icon_state = "flip[type]"
		if(material)
			var/image/I = image(icon, "[material.table_icon_base]_flip[type]")
			I.color = material.icon_colour
			I.alpha = 255 * material.opacity
			add_overlay(I)

		if(reinforced)
			var/image/I = image(icon, "[reinforced.table_reinf]_flip[type]")
			I.color = reinforced.icon_colour
			I.alpha = 255 * reinforced.opacity
			add_overlay(I)

		if(carpeted)
			add_overlay("carpet_flip[type]")

/obj/structure/table/proc/can_connect()
	return TRUE

// set propagate if you're updating a table that should update tables around it too, for example if it's a new table or something important has changed (like material).
/obj/structure/table/update_connections(propagate=0)
	if(!material)
		connections = list("0", "0", "0", "0")
		smooth_junction = 0

		if(propagate)
			for(var/obj/structure/table/T in oview(src, 1))
				T.update_connections()
		return

	var/list/blocked_dirs = list()
	for(var/obj/structure/window/W in get_turf(src))
		if(W.is_fulltile())
			connections = list("0", "0", "0", "0")
			smooth_junction = 0
			return
		blocked_dirs |= W.dir

	for(var/D in list(NORTH, SOUTH, EAST, WEST) - blocked_dirs)
		var/turf/T = get_step(src, D)
		for(var/obj/structure/window/W in T)
			if(W.is_fulltile() || W.dir == GLOB.reverse_dir[D])
				blocked_dirs |= D
				break
			else
				if(W.dir != D) // it's off to the side
					blocked_dirs |= W.dir|D // blocks the diagonal

	for(var/D in list(NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST) - blocked_dirs)
		var/turf/T = get_step(src, D)

		for(var/obj/structure/window/W in T)
			if(W.is_fulltile() || (W.dir & GLOB.reverse_dir[D]))
				blocked_dirs |= D
				break

	// Blocked cardinals block the adjacent diagonals too. Prevents weirdness with tables.
	for(var/x in list(NORTH, SOUTH))
		for(var/y in list(EAST, WEST))
			if((x in blocked_dirs) || (y in blocked_dirs))
				blocked_dirs |= x|y

	var/list/connection_dirs = list()

	for(var/obj/structure/table/T in orange(src, 1))
		if(!can_smooth_with(T)) continue
		var/T_dir = get_dir(src, T)
		if(T_dir in blocked_dirs) continue
		connection_dirs |= T_dir
		if(propagate)
			spawn(0)
				T.update_connections()
				T.update_icon()

	var/new_junction = 0
	for(var/direction in list(NORTH, SOUTH, EAST, WEST))
		if(direction in connection_dirs)
			new_junction |= direction

	if((new_junction & NORTH) && (new_junction & EAST) && (NORTHEAST in connection_dirs))
		new_junction |= (1<<4)
	if((new_junction & SOUTH) && (new_junction & EAST) && (SOUTHEAST in connection_dirs))
		new_junction |= (1<<5)
	if((new_junction & SOUTH) && (new_junction & WEST) && (SOUTHWEST in connection_dirs))
		new_junction |= (1<<6)
	if((new_junction & NORTH) && (new_junction & WEST) && (NORTHWEST in connection_dirs))
		new_junction |= (1<<7)

	smooth_junction = new_junction
	connections = dirs_to_corner_states(connection_dirs)

/obj/structure/table/CanPathingPass(obj/item/card/id/ID, to_dir, atom/movable/caller, no_id = FALSE)
	. = !density || (flipped && (dir != to_dir))
	if(caller)
		. = . || caller.checkpass(PASS_FLAG_TABLE)

#define CORNER_NONE 			0
#define CORNER_COUNTERCLOCKWISE (1<<0)
#define CORNER_DIAGONAL 		(1<<1)
#define CORNER_CLOCKWISE 		(1<<2)

/*
	turn() is weird:
		turn(icon, angle) turns icon by angle degrees clockwise
		turn(matrix, angle) turns matrix by angle degrees clockwise
		turn(dir, angle) turns dir by angle degrees counter-clockwise
*/

/proc/dirs_to_corner_states(list/dirs)
	if(!istype(dirs)) return

	var/list/ret = list(NORTHWEST, SOUTHEAST, NORTHEAST, SOUTHWEST)

	for(var/i = 1 to ret.len)
		var/dir = ret[i]
		. = CORNER_NONE
		if(dir in dirs)
			. |= CORNER_DIAGONAL
		if(turn(dir,45) in dirs)
			. |= CORNER_COUNTERCLOCKWISE
		if(turn(dir,-45) in dirs)
			. |= CORNER_CLOCKWISE
		ret[i] = "[.]"

	return ret

#undef CORNER_NONE
#undef CORNER_COUNTERCLOCKWISE
#undef CORNER_DIAGONAL
#undef CORNER_CLOCKWISE

/*
 * Specialized table types
 */

/obj/structure/table/glass
	name = "glass table"
	desc = "What did I say about leaning on the glass tables? Now you need surgery."
	icon = 'icons/obj/smooth_structures/glass_table.dmi'
	icon_state = "glass_table-0"
	material = MATERIAL_GLASS
	buildstack = /obj/item/stack/material/glass
	health_max = 70

/obj/structure/table/glass/Initialize()
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	AddElement(/datum/element/connect_loc, list(COMSIG_ENTERED = PROC_REF(on_crossed)))

/obj/structure/table/glass/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	. = ..()
	if(. || !flipped)
		return
	if(mover.checkpass(PASS_FLAG_GLASS))
		return TRUE

/obj/structure/table/glass/CheckExit(atom/movable/mover, turf/target)
	. = ..()
	if(. || !flipped)
		return
	if(mover.checkpass(PASS_FLAG_GLASS))
		return TRUE

/obj/structure/table/glass/proc/on_crossed(datum/source, atom/movable/crossed_by, atom/old_loc)
	SIGNAL_HANDLER
	if(!isliving(crossed_by))
		return
	var/mob/living/M = crossed_by
	if(M.throwing)
		addtimer(CALLBACK(src, PROC_REF(throw_check), M), 5)
	else
		check_break(M)

/obj/structure/table/glass/proc/throw_check(mob/living/M)
	if(M && M.loc == get_turf(src))
		check_break(M)

/obj/structure/table/glass/proc/check_break(mob/living/M)
	if(M.mob_size > MOB_SMALL)
		table_shatter(M)

/obj/structure/table/glass/proc/table_shatter(mob/living/victim)
	visible_message(SPAN_WARNING("[src] breaks!"), SPAN_DANGER("You hear breaking glass."))
	playsound(loc, SFX_SHATTER, 50, 1)
	var/list/shards = break_to_parts()
	var/obj/item/material/shard/shard = pick(shards)
	if(shard)
		shard.throw_impact(victim)
	if(victim)
		victim.Weaken(10)

/obj/structure/table/glass/borosilicateglass
	name = "borosilicate glass table"
	desc = "Someone thought this was a good idea."
	icon = 'icons/obj/smooth_structures/plasmaglass_table.dmi'
	icon_state = "plasmaglass_table-0"
	material = MATERIAL_PHORON_GLASS
	buildstack = /obj/item/stack/material/glass/phoronglass
	health_max = 100

/obj/structure/table/glass/borosilicateglass/table_shatter(mob/living/victim)
	visible_message(SPAN_WARNING("[src] breaks!"), SPAN_DANGER("You hear breaking glass."))
	playsound(loc, SFX_SHATTER, 50, 1)
	var/list/shards = break_to_parts()
	var/obj/item/material/shard/phoron = pick(shards)
	if(phoron)
		phoron.throw_impact(victim)
	if(victim)
		victim.Weaken(10)

/obj/structure/table/rolling
	name = "rolling table"
	desc = "A rolling table that can be moved with its contents still on top."
	icon = 'icons/obj/smooth_structures/rolling_table.dmi'
	icon_state = "rollingtable"
	anchored = FALSE
	var/list/attached_items = list()

/obj/structure/table/rolling/Initialize()
	attached_items = list()
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	RegisterSignal(src, COMSIG_MOVED, PROC_REF(on_table_moved))

/obj/structure/table/rolling/Destroy()
	for(var/atom/movable/attached_item as anything in attached_items)
		if(!QDELETED(attached_item))
			UnregisterSignal(attached_item, COMSIG_MOVED)
	return ..()

/obj/structure/table/rolling/AfterPutItemOnTable(obj/item/I, mob/living/user)
	if(I in attached_items)
		return
	attached_items += I
	RegisterSignal(I, COMSIG_MOVED, PROC_REF(remove_item_from_table))

/obj/structure/table/rolling/proc/remove_item_from_table(atom/movable/source, atom/old_loc, atom/new_loc)
	SIGNAL_HANDLER
	if(new_loc == loc)
		return
	attached_items -= source
	UnregisterSignal(source, COMSIG_MOVED)

/obj/structure/table/rolling/proc/on_table_moved(atom/movable/source, atom/old_loc, atom/new_loc)
	SIGNAL_HANDLER
	if(!old_loc || !new_loc)
		return
	for(var/mob/living/M in old_loc)
		M.forceMove(new_loc)
	for(var/atom/movable/attached_item as anything in attached_items)
		if(QDELETED(attached_item))
			attached_items -= attached_item
			continue
		if(attached_item.loc == old_loc && !attached_item.Move(new_loc))
			attached_items -= attached_item
			UnregisterSignal(attached_item, COMSIG_MOVED)

/obj/structure/table/wood
	name = "oak wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a bland oak wood."
	icon = 'icons/obj/smooth_structures/wood_table.dmi'
	icon_state = "wood_table-0"
	color = WOOD_COLOR_GENERIC
	material = MATERIAL_WOOD
	buildstack = /obj/item/stack/material/wood
	frame = /obj/structure/table_frame/wood
	framestack = /obj/item/stack/material/wood
	health_max = 70
	material_alteration = MATERIAL_ALTERATION_COLOR
	var/wood_material = MATERIAL_WOOD

/obj/structure/table/wood/narsie_act(total_override = TRUE)
	if(!total_override)
		..()

/obj/structure/table/wood/New(newloc)
	..(newloc, wood_material)

/obj/structure/table/wood/mahogany
	name = "mahogany wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a tastefully rich mahogany wood."
	color = WOOD_COLOR_RICH
	material = MATERIAL_MAHOGANY
	wood_material = MATERIAL_MAHOGANY
	buildstack = /obj/item/stack/material/wood/mahogany

/obj/structure/table/wood/maple
	name = "maple wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a tasteless pale maple wood."
	color = WOOD_COLOR_PALE
	material = MATERIAL_MAPLE
	wood_material = MATERIAL_MAPLE
	buildstack = /obj/item/stack/material/wood/maple

/obj/structure/table/wood/ebony
	name = "ebony wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a rich dark ebony wood."
	color = WOOD_COLOR_BLACK
	material = MATERIAL_EBONY
	wood_material = MATERIAL_EBONY
	buildstack = /obj/item/stack/material/wood/ebony

/obj/structure/table/wood/walnut
	name = "walnut wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a dark walnut wood."
	color = WOOD_COLOR_CHOCOLATE
	material = MATERIAL_WALNUT
	wood_material = MATERIAL_WALNUT
	buildstack = /obj/item/stack/material/wood/walnut

/obj/structure/table/wood/bamboo
	name = "bamboo wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a bright bamboo wood."
	color = WOOD_COLOR_PALE2
	wood_material = MATERIAL_BAMBOO
	buildstack = /obj/item/stack/material/wood/bamboo

/obj/structure/table/wood/yew
	name = "yew wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a saturated yew wood."
	color = WOOD_COLOR_YELLOW
	wood_material = MATERIAL_YEW
	buildstack = /obj/item/stack/material/wood/yew

/obj/structure/table/wood/poker //No specialties, Just a mapping object.
	name = "gambling table"
	desc = "A seedy table for seedy dealings in seedy places."
	icon = 'icons/obj/smooth_structures/poker_table.dmi'
	icon_state = "poker_table-0"
	material_alteration = MATERIAL_ALTERATION_NONE
	color = null
	carpet_stack = /obj/item/stack/tile/carpet
	frame = /obj/structure/table_frame/wood
	framestack = /obj/item/stack/material/wood

/obj/structure/table/wood/fancy
	name = "fancy table"
	desc = "A standard metal table frame covered with an amazingly fancy, patterned cloth."
	icon = 'icons/obj/smooth_structures/fancy_table.dmi'
	icon_state = "fancy_table-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table.dmi'
	smooth_icon_state = "fancy_table"
	color = null
	material = DEFAULT_FURNITURE_MATERIAL
	material_alteration = MATERIAL_ALTERATION_NONE
	frame = /obj/structure/table_frame
	framestack = /obj/item/stack/material/rods
	carpeted = TRUE
	carpet_stack = /obj/item/stack/tile/carpet
	buildstack = null

/obj/structure/table/wood/fancy/black
	icon = 'icons/obj/smooth_structures/fancy_table_black.dmi'
	icon_state = "fancy_table_black-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_black.dmi'
	smooth_icon_state = "fancy_table_black"
	carpet_stack = /obj/item/stack/tile/carpet/black

/obj/structure/table/wood/fancy/grey
	icon = 'icons/obj/smooth_structures/fancy_table_grey.dmi'
	icon_state = "fancy_table_grey-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_grey.dmi'
	smooth_icon_state = "fancy_table_grey"
	carpet_stack = /obj/item/stack/tile/carpet/grey

/obj/structure/table/wood/fancy/blue
	icon = 'icons/obj/smooth_structures/fancy_table_blue.dmi'
	icon_state = "fancy_table_blue-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_blue.dmi'
	smooth_icon_state = "fancy_table_blue"
	carpet_stack = /obj/item/stack/tile/carpet/blue

/obj/structure/table/wood/fancy/cyan
	icon = 'icons/obj/smooth_structures/fancy_table_cyan.dmi'
	icon_state = "fancy_table_cyan-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_cyan.dmi'
	smooth_icon_state = "fancy_table_cyan"
	carpet_stack = /obj/item/stack/tile/carpet/cyan

/obj/structure/table/wood/fancy/green
	icon = 'icons/obj/smooth_structures/fancy_table_green.dmi'
	icon_state = "fancy_table_green-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_green.dmi'
	smooth_icon_state = "fancy_table_green"
	carpet_stack = /obj/item/stack/tile/carpet/green

/obj/structure/table/wood/fancy/orange
	icon = 'icons/obj/smooth_structures/fancy_table_orange.dmi'
	icon_state = "fancy_table_orange-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_orange.dmi'
	smooth_icon_state = "fancy_table_orange"
	carpet_stack = /obj/item/stack/tile/carpet/orange

/obj/structure/table/wood/fancy/purple
	icon = 'icons/obj/smooth_structures/fancy_table_purple.dmi'
	icon_state = "fancy_table_purple-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_purple.dmi'
	smooth_icon_state = "fancy_table_purple"
	carpet_stack = /obj/item/stack/tile/carpet/purple

/obj/structure/table/wood/fancy/red
	icon = 'icons/obj/smooth_structures/fancy_table_red.dmi'
	icon_state = "fancy_table_red-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_red.dmi'
	smooth_icon_state = "fancy_table_red"
	carpet_stack = /obj/item/stack/tile/carpet/red

/obj/structure/table/wood/fancy/royalblack
	icon = 'icons/obj/smooth_structures/fancy_table_royalblack.dmi'
	icon_state = "fancy_table_royalblack-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_royalblack.dmi'
	smooth_icon_state = "fancy_table_royalblack"
	carpet_stack = /obj/item/stack/tile/carpet/royalblack

/obj/structure/table/wood/fancy/royalblue
	icon = 'icons/obj/smooth_structures/fancy_table_royalblue.dmi'
	icon_state = "fancy_table_royalblue-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_royalblue.dmi'
	smooth_icon_state = "fancy_table_royalblue"
	carpet_stack = /obj/item/stack/tile/carpet/royalblue

/obj/structure/table/wood/fancy/magenta
	icon = 'icons/obj/smooth_structures/fancy_table_magenta.dmi'
	icon_state = "fancy_table_magenta-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_magenta.dmi'
	smooth_icon_state = "fancy_table_magenta"
	carpet_stack = /obj/item/stack/tile/carpet/magenta

/obj/structure/table/wood/fancy/brown
	icon = 'icons/obj/smooth_structures/fancy_table_brown.dmi'
	icon_state = "fancy_table_brown-0"
	smooth_icon = 'icons/obj/smooth_structures/fancy_table_brown.dmi'
	smooth_icon_state = "fancy_table_brown"
	carpet_stack = /obj/item/stack/tile/carpet/brown

/obj/structure/table/reinforced
	name = "reinforced table"
	desc = "A reinforced version of the four legged table."
	material = DEFAULT_FURNITURE_MATERIAL
	reinforced = MATERIAL_PLASTEEL
	icon = 'icons/obj/smooth_structures/reinforced_table.dmi'
	icon_state = "reinforced_table-0"
	deconstruction_ready = FALSE
	health_max = 200
	flipped = -1
	can_flip = FALSE

/obj/structure/table/reinforced/rglass
	name = "reinforced glass table"
	desc = "A reinforced version of the glass table."
	icon = 'icons/obj/smooth_structures/rglass_table.dmi'
	icon_state = "rglass_table-0"
	material = MATERIAL_GLASS
	reinforced = MATERIAL_PLASTEEL
	buildstack = /obj/item/stack/material/glass

/obj/structure/table/reinforced/borosilicaterglass
	name = "reinforced borosilicate glass table"
	desc = "A reinforced version of the borosilicate glass table."
	icon = 'icons/obj/smooth_structures/rplasmaglass_table.dmi'
	icon_state = "rplasmaglass_table-0"
	material = MATERIAL_PHORON_GLASS
	reinforced = MATERIAL_PLASTEEL
	buildstack = /obj/item/stack/material/glass/phoronglass
	smooth_icon = 'icons/obj/smooth_structures/rplasmaglass_table.dmi'
	smooth_icon_state = "rplasmaglass_table"

/obj/structure/table/reinforced/titaniumglass
	name = "titanium glass table"
	desc = "A titanium reinforced glass table, with a fresh coat of white paint."
	icon = 'icons/obj/smooth_structures/titaniumglass_table.dmi'
	icon_state = "titaniumglass_table-0"
	material = MATERIAL_GLASS
	reinforced = MATERIAL_TITANIUM
	buildstack = /obj/item/stack/material/glass
	smooth_icon = 'icons/obj/smooth_structures/titaniumglass_table.dmi'
	smooth_icon_state = "titaniumglass_table"

/obj/structure/table/reinforced/plastitaniumglass
	name = "titanium borosilicate glass table"
	desc = "A table made of titanium reinforced silica-phoron composite. About as durable as it sounds."
	icon = 'icons/obj/smooth_structures/plastitaniumglass_table.dmi'
	icon_state = "plastitaniumglass_table-0"
	material = MATERIAL_PHORON_GLASS
	reinforced = MATERIAL_TITANIUM
	buildstack = /obj/item/stack/material/glass/phoronglass
	smooth_icon = 'icons/obj/smooth_structures/plastitaniumglass_table.dmi'
	smooth_icon_state = "plastitaniumglass_table"
