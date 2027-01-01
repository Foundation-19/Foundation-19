/obj/structure/table
	name = "steel table"
	icon = 'icons/obj/smooth_structures/table.dmi'
	icon_state = "table-0"
	smoothing_base_icon_state = "table"
	smoothing_flags = SMOOTH_BITMASK
	smoothing_groups = SMOOTH_GROUP_TABLES
	canSmoothWith = SMOOTH_GROUP_TABLES | SMOOTH_GROUP_WOOD_TABLES | SMOOTH_GROUP_GLASS_TABLES
	desc = "It's a table, for putting things on. Or standing on, if you really want to."
	density = TRUE
	anchored = TRUE
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_CLIMBABLE
	layer = TABLE_LAYER
	throwpass = 1
	mob_offset = 12
	health_max = 10

	// Default table material.
	material = MATERIAL_STEEL

	var/flipped = 0

	// For racks.
	var/can_reinforce = 1
	var/can_plate = 1

	var/manipulating = 0
	var/material/reinforced = null

	// Gambling tables. I'd prefer reinforced with carpet/felt/cloth/whatever, but AFAIK it's either harder or impossible to get /obj/item/stack/material of those.
	// Convert if/when you can easily get stacks of these.
	var/carpeted = 0
	/// Whether this table can be flipped over.
	var/can_flip = TRUE

	/// Whether a flipped table allows glass-passing objects through it.
	var/is_transparent = FALSE

	/// Whether this table should gently place mobs rather than throw them when flipped.
	var/slam_gently = FALSE

	/// Icon used when the table is flipped.
	var/flipped_table_icon = 'icons/obj/flipped_tables.dmi'

	/// Sounds played when flipping and unflipping.
	var/flipped_table_sound = 'sounds/items/trayhit1.ogg'
	var/unflip_table_sound = 'sounds/items/trayhit2.ogg'

	var/original_table_dir = SOUTH

	/// Original smoothing configuration, restored when the table is unflipped.
	var/list/on_init_smoothed_vars

	/// Parts this table was built from.
	var/frame = /obj/structure/table_frame
	var/framestack = /obj/item/stack/material/rods
	var/framestackamount = 2
	var/buildstack = null
	/// The carpet that comes back off this table.
	var/carpet_stack = /obj/item/stack/tile/carpet

/obj/structure/table/New(loc, obj/structure/table_frame/frame_used, obj/item/stack/stack_used)
	if(istext(material))
		material = SSmaterials.get_material_by_name(material)
	if(istext(reinforced))
		reinforced = SSmaterials.get_material_by_name(reinforced)
	if(frame_used)
		apply_frame_properties(frame_used)
	if(stack_used)
		apply_stack_properties(stack_used)
	..()

/obj/structure/table/proc/apply_frame_properties(obj/structure/table_frame/frame_used)
	frame = frame_used.type
	framestack = frame_used.framestack
	framestackamount = frame_used.framestackamount

/obj/structure/table/proc/apply_stack_properties(obj/item/stack/stack_used)
	if(istype(stack_used, /obj/item/stack/material))
		var/obj/item/stack/material/material_stack = stack_used
		material = material_stack.get_material()
		if(material_stack.reinf_material)
			reinforced = material_stack.reinf_material
	else if(istype(stack_used, /obj/item/stack/tile/carpet))
		carpeted = TRUE
		carpet_stack = stack_used.type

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
	original_table_dir = dir
	// One table per turf.
	for(var/obj/structure/table/T in loc)
		if(T != src)
			// There's another table here that's not us, break to metal.
			// break_to_parts calls qdel(src)
			break_to_parts(full_return = 1)
			return

	// reset color/alpha, since they're set for nice map previews
	if(smoothing_flags & SMOOTH_BITMASK)
		color = null
		alpha = 255
	update_desc()
	update_material()
	if(smoothing_flags & SMOOTH_BITMASK)
		refresh_table_smoothing()
	on_init_smoothed_vars = list(smoothing_flags, smoothing_groups, canSmoothWith)

/obj/structure/table/Destroy()
	material = null
	reinforced = null
	. = ..()

/obj/structure/table/attack_hand(mob/living/user, list/modifiers)
	if(flipped)
		return
	return ..()

/obj/structure/table/examine(mob/user)
	. = ..()
	if(flipped)
		. += SPAN_NOTICE("It's been flipped on its side!")
	if(reinforced)
		. += SPAN_NOTICE("The reinforcements are held in by screws.")
	else if(carpeted)
		. += SPAN_NOTICE("The carpet could be pried off.")
	else if(material)
		. += SPAN_NOTICE("The plating is held on by bolts.")
	else
		. += SPAN_NOTICE("The bare frame is bolted together.")

/obj/structure/table/attackby(obj/item/W, mob/user, click_params)
	if(!reinforced && !carpeted && material && isWrench(W) && user.a_intent == I_HURT) //robots dont have disarm so it's harm
		remove_material(W, user)
		if(!material)
			refresh_table_smoothing()
			update_desc()
			update_material()
		return 1

	if(!carpeted && !reinforced && !material && isWrench(W) && user.a_intent == I_HURT)
		dismantle(W, user)
		return 1

	if(user.a_intent == I_HURT)
		..()
		return

	if(reinforced && isScrewdriver(W))
		remove_reinforced(W, user)
		if(!reinforced)
			update_desc()
			refresh_table_smoothing()
			update_material()
		return 1

	if(carpeted && isCrowbar(W))
		user.visible_message(SPAN_NOTICE("\The [user] removes the carpet from \the [src]."),
							SPAN_NOTICE("You remove the carpet from \the [src]."))
		new carpet_stack(loc)
		carpeted = 0
		refresh_table_smoothing()
		return 1

	if(!carpeted && material && istype(W, /obj/item/stack/tile/carpet))
		var/obj/item/stack/tile/carpet/C = W
		var/added_type = C.type
		if(C.use(1))
			carpet_stack = added_type
			user.visible_message(SPAN_NOTICE("\The [user] adds \the [C] to \the [src]."),
								SPAN_NOTICE("You add \the [C] to \the [src]."))
			carpeted = 1
			refresh_table_smoothing()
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

	if(!material && can_plate && istype(W, /obj/item/stack/material))
		material = common_material_add(W, user, "plat")
		if(material)
			refresh_table_smoothing()
			update_desc()
			update_material()
		return 1

	if(istype(W, /obj/item/hand)) //playing cards
		var/obj/item/hand/H = W
		if(H.cards && H.cards.len == 1)
			usr.visible_message("\The [user] plays \the [H.cards[1].name].")
		return

	// Handle dismantling or placing things on the table from here on.
	if(isrobot(user))
		return

	if(W.loc != user) // This should stop mounted modules ending up outside the module.
		return

	if(istype(W, /obj/item/melee/energy/blade) || istype(W,/obj/item/psychic_power/psiblade/master/grand/paramount))
		var/datum/effect/effect/system/spark_spread/spark_system = new /datum/effect/effect/system/spark_spread()
		spark_system.set_up(5, 0, src.loc)
		spark_system.start()
		playsound(src.loc, 'sounds/weapons/blade1.ogg', 50, 1)
		playsound(src.loc, SFX_SPARK, 50, 1)
		show_sound_effect(src.loc, user)
		user.visible_message(SPAN_DANGER("\The [src] was sliced apart by [user]!"))
		break_to_parts()
		return

	if(can_plate && !material)
		to_chat(user, SPAN_WARNING("There's nothing to put \the [W] on! Try adding plating to \the [src] first."))
		return

	// Placing stuff on tables
	if(user.unEquip(W, src.loc))
		auto_align(W, click_params)
		return 1

	return ..()

/obj/structure/table/proc/is_able_to_throw(atom/movable/movable_entity)
	if(movable_entity == src)
		return FALSE

	if(movable_entity.anchored)
		return FALSE

	if(!isliving(movable_entity) && !isobj(movable_entity))
		return FALSE

	if(movable_entity.throwing)
		return FALSE

	return TRUE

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

	if(flipped)
		to_chat(user, SPAN_WARNING("Put \the [src] back in place before reinforcing it!"))
		return

	reinforced = common_material_add(S, user, "reinforc")
	if(reinforced)
		update_desc()
		refresh_table_smoothing()
		update_material()

/obj/structure/table/update_desc()
	desc = initial(desc)
	name = initial(name)
	. = ..()
	if(material)
		name = "[material.display_name] table"

	if(reinforced)
		name = "reinforced [name]"
		desc += " This one seems to be reinforced with [reinforced.display_name]."

// Returns the material to set the table to.
/obj/structure/table/proc/common_material_add(obj/item/stack/material/S, mob/user, verb) // Verb is actually verb without 'e' or 'ing', which is added. Works for 'plate'/'plating' and 'reinforce'/'reinforcing'.
	var/material/M = S.get_material()
	if(!istype(M))
		to_chat(user, SPAN_WARNING("You cannot [verb]e \the [src] with \the [S]."))
		return null

	if(manipulating) return M
	manipulating = 1
	to_chat(user, SPAN_NOTICE("You begin [verb]ing \the [src] with [M.display_name]."))
	if(!do_after(user, 2.5 SECONDS, src, bonus_percentage = 25) || !S.use(1))
		manipulating = 0
		return null
	user.visible_message(SPAN_NOTICE("\The [user] [verb]es \the [src] with [M.display_name]."), SPAN_NOTICE("You finish [verb]ing \the [src]."))
	manipulating = 0
	return M

// Returns the material to set the table to.
/obj/structure/table/proc/common_material_remove(mob/user, material/M, delay, what, type_holding, sound)
	if(!M.stack_type)
		to_chat(user, SPAN_WARNING("You are unable to remove the [what] from this table!"))
		return M

	if(manipulating) return M
	manipulating = 1
	user.visible_message(SPAN_NOTICE("\The [user] begins removing the [type_holding] holding \the [src]'s [M.display_name] [what] in place."),
	                              SPAN_NOTICE("You begin removing the [type_holding] holding \the [src]'s [M.display_name] [what] in place."))
	if(sound)
		playsound(src.loc, sound, 50, 1)
	if(!do_after(user, 5 SECONDS, src, bonus_percentage = 25))
		manipulating = 0
		return M
	user.visible_message(SPAN_NOTICE("\The [user] removes the [M.display_name] [what] from \the [src]."),
	                              SPAN_NOTICE("You remove the [M.display_name] [what] from \the [src]."))
	M.place_sheet(src.loc)
	manipulating = 0
	return null

/obj/structure/table/proc/remove_reinforced(obj/item/screwdriver/S, mob/user)
	reinforced = common_material_remove(user, reinforced, 40, "reinforcements", "screws", 'sounds/items/Screwdriver.ogg')

/obj/structure/table/proc/remove_material(obj/item/wrench/W, mob/user)
	material = common_material_remove(user, material, 20, "plating", "bolts", 'sounds/items/Ratchet.ogg')

/obj/structure/table/proc/dismantle(obj/item/wrench/W, mob/user)
	reset_mobs_offset()
	if(manipulating) return
	manipulating = 1
	user.visible_message(SPAN_NOTICE("\The [user] begins dismantling \the [src]."),
	                              SPAN_NOTICE("You begin dismantling \the [src]."))
	playsound(src.loc, 'sounds/items/Ratchet.ogg', 50, 1)
	if(!do_after(user, 2.5 SECONDS, src, bonus_percentage = 25))
		manipulating = 0
		return
	user.visible_message(SPAN_NOTICE("\The [user] dismantles \the [src]."),
	                              SPAN_NOTICE("You dismantle \the [src]."))
	new framestack(src.loc, framestackamount)
	qdel(src)
	return

// Returns a list of /obj/item/material/shard objects that were created as a result of this table's breakage.
// Used for !fun! things such as embedding shards in the faces of tableslammed people.

// The repeated
//     S = [x].place_shard(loc)
//     if(S) shards += S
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
		new carpet_stack(src.loc)
	if(full_return || prob(20))
		new framestack(src.loc, framestackamount)
	else
		var/material/M = SSmaterials.get_material_by_name(MATERIAL_STEEL)
		S = M.place_shard(loc)
		if(S) shards += S
	qdel(src)
	return shards

/obj/structure/table/proc/get_table_smooth_style()
	if(!material)
		return null
	if(reinforced)
		if(istype(material, /material/wood))
			return list('icons/obj/smooth_structures/wood_table.dmi', "wood_table", SMOOTH_GROUP_WOOD_TABLES, material.icon_colour)
		if(istype(material, /material/glass))
			return list('icons/obj/smooth_structures/rglass_table.dmi', "rglass_table", SMOOTH_GROUP_GLASS_TABLES, null)
		return list('icons/obj/smooth_structures/reinforced_table.dmi', "reinforced_table", SMOOTH_GROUP_TABLES, null)
	if(carpeted)
		return list('icons/obj/smooth_structures/poker_table.dmi', "poker_table", SMOOTH_GROUP_WOOD_TABLES, null)
	if(istype(material, /material/glass))
		if(material.name == MATERIAL_PHORON_GLASS)
			return list('icons/obj/smooth_structures/plasmaglass_table.dmi', "plasmaglass_table", SMOOTH_GROUP_GLASS_TABLES, null)
		return list('icons/obj/smooth_structures/glass_table.dmi', "glass_table", SMOOTH_GROUP_GLASS_TABLES, null)
	if(istype(material, /material/wood))
		return list('icons/obj/smooth_structures/wood_table.dmi', "wood_table", SMOOTH_GROUP_WOOD_TABLES, material.icon_colour)
	if(material.table_icon_base == "stone" || material.icon_base == "stone")
		return list('icons/obj/smooth_structures/table_greyscale.dmi', "table_greyscale", SMOOTH_GROUP_TABLES, material.icon_colour)
	return list('icons/obj/smooth_structures/table.dmi', "table", SMOOTH_GROUP_TABLES, null)

/obj/structure/table/can_smooth_with(atom/other)
	if(!istype(other, /obj/structure/table) || !material)
		return FALSE
	var/obj/structure/table/T = other
	return !T.flipped && !flipped && T.material == material && T.smoothing_base_icon_state == smoothing_base_icon_state

/obj/structure/table/proc/refresh_table_smoothing()
	update_icon()
	QUEUE_SMOOTH(src)
	QUEUE_SMOOTH_NEIGHBORS(src)

/obj/structure/table/on_update_icon()
	cut_overlays()
	var/list/style = get_table_smooth_style()
	if(!style)
		mob_offset = initial(mob_offset)
		smoothing_base_icon_state = null
		icon = 'icons/obj/tables.dmi'
		icon_state = "frame"
		color = null
		return
	icon = style[1]
	smoothing_base_icon_state = style[2]
	smoothing_groups = style[3]
	color = style[4]
	update_desc()
	if(flipped)
		mob_offset = 0
		icon = flipped_table_icon
		icon_state = smoothing_base_icon_state
		return
	mob_offset = initial(mob_offset)
	if(smoothing_junction == null)
		icon_state = "[smoothing_base_icon_state]-0"
	else
		icon_state = "[smoothing_base_icon_state]-[smoothing_junction]"

/obj/structure/table/proc/can_connect()
	return TRUE

/*
/obj/structure/table/CanPathingPass(obj/item/card/id/ID, to_dir, atom/movable/caller, no_id = FALSE)
	. = !density
	if(caller)
		. = . || (caller.pass_flags & PASSTABLE)
*/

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
 * Movement, cover and item placement
 */

/obj/structure/table/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1
	if(istype(mover,/obj/item/projectile))
		return (check_cover(mover,target))
	if (flipped == 1)
		if (get_dir(loc, target) == dir)
			return !density
		else
			return 1
	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return 1
	var/obj/structure/table/T = (locate() in get_turf(mover))
	return (T && !T.flipped) 	//If we are moving from a table, check if it is flipped.
								//If the table we are standing on is not flipped, then we can move freely to another table.


//checks if projectile 'P' can go past the table. Returns 1 if it can, 0 if the table stops it.
//An upright table is low cover: rounds fly over it unless they were fired at it or at someone just behind it.
//A flipped table is a wall from the front, and stops half of the rounds that cross it that way.
/obj/structure/table/proc/check_cover(obj/item/projectile/P, turf/from)
	if(!flipped)
		return projectile_clears_cover(P, 20)
	if(P.original == src)
		return 0
	if(!P.starting || get_dist(P.starting, loc) <= 1) //Tables won't help you if people are THIS close
		return 1
	if(!(get_dir(loc, P.starting) & dir)) //Only from the front
		return 1
	return !prob(50)

/obj/structure/table/bullet_act(obj/item/projectile/P)
	. = ..()
	if(!is_alive())
		return PROJECTILE_CONTINUE

/obj/structure/table/CheckExit(atom/movable/O as mob|obj, target as turf)
	if(istype(O) && O.checkpass(PASS_FLAG_TABLE))
		return 1
	if (flipped==1)
		if (get_dir(loc, target) == dir)
			return !density
		else
			return 1
	return 1


// Dropping a material stack reinforces the table; dropping a mob moves it onto the table.
/obj/structure/table/MouseDrop_T(atom/movable/dropped, mob/user)
	if(istype(dropped, /obj/item/stack/material))
		if(can_reinforce && isliving(user) && !user.stat && user.get_active_hand() == dropped && Adjacent(user))
			reinforce_table(dropped, user)
			return
	else if(ismob(dropped) && !isrobot(user))
		var/mob/target = dropped
		if(target.loc != loc)
			step(target, get_dir(target, loc))
	return ..()

/*
Automatic alignment of items to an invisible grid, defined by CELLS and CELLSIZE, defined in code/__defines/misc.dm.
Since the grid will be shifted to own a cell that is perfectly centered on the turf, we end up with two 'cell halves'
on edges of each row/column.
Each item defines a center_of_mass, which is the pixel of a sprite where its projected center of mass toward a turf
surface can be assumed. For a piece of paper, this will be in its center. For a bottle, it will be (near) the bottom
of the sprite.
auto_align() will then place the sprite so the defined center_of_mass is at the bottom left corner of the grid cell
closest to where the cursor has clicked on.
Note: This proc can be overwritten to allow for different types of auto-alignment.
*/
/obj/item/var/center_of_mass = "x=16;y=16" //can be null for no exact placement behaviour
/obj/structure/table/proc/auto_align(obj/item/W, click_params)
	if (!W.center_of_mass) // Clothing, material stacks, generally items with large sprites where exact placement would be unhandy.
		W.pixel_x = rand(-W.randpixel, W.randpixel)
		W.pixel_y = rand(-W.randpixel, W.randpixel)
		W.pixel_z = 0
		return

	if (!click_params)
		return

	var/list/click_data = params2list(click_params)
	if (!click_data["icon-x"] || !click_data["icon-y"])
		return

	// Calculation to apply new pixelshift.
	var/mouse_x = text2num(click_data["icon-x"])-1 // Ranging from 0 to 31
	var/mouse_y = text2num(click_data["icon-y"])-1

	var/cell_x = Clamp(round(mouse_x/CELLSIZE), 0, CELLS-1) // Ranging from 0 to CELLS-1
	var/cell_y = Clamp(round(mouse_y/CELLSIZE), 0, CELLS-1)

	var/list/center = cached_key_number_decode(W.center_of_mass)

	W.pixel_x = (CELLSIZE * (cell_x + 0.5)) - center["x"]
	W.pixel_y = (CELLSIZE * (cell_y + 0.5)) - center["y"]
	W.pixel_z = 0

/obj/structure/table/rack/auto_align(obj/item/W, click_params)
	if(W && !W.center_of_mass)
		..(W)

	var/i = -1
	for (var/obj/item/I in get_turf(src))
		if (I.anchored || !I.center_of_mass)
			continue
		i++
		I.pixel_x = 1  // There's a sprite layering bug for 0/0 pixelshift, so we avoid it.
		I.pixel_y = max(3-i*3, -3) + 1
		I.pixel_z = 0

/*
 * Flipping
 */

/obj/structure/table/proc/straight_table_check(direction)
	if(get_current_health() > 100)
		return 0
	var/obj/structure/table/T
	for(var/angle in list(-90,90))
		T = locate() in get_step(src.loc,turn(direction,angle))
		if(T?.flipped == 0 && T.material && material && T.material.name == material.name)
			return 0
	T = locate() in get_step(src.loc,direction)
	if (!T || T.flipped == 1 || T.material != material)
		return 1
	return T.straight_table_check(direction)

/obj/structure/table/verb/do_flip()
	set name = "Flip table"
	set desc = "Flips a non-reinforced table"
	set category = "Object"
	set src in oview(1)

	if (!can_touch(usr) || ismouse(usr))
		return

	if(reinforced || !can_flip || !flip(get_cardinal_dir(usr,src)))
		to_chat(usr, SPAN_NOTICE("It won't budge."))
		return

	usr.visible_message(SPAN_WARNING("[usr] flips \the [src]!"))

	if(atom_flags & ATOM_FLAG_CLIMBABLE)
		object_shaken()

/obj/structure/table/proc/unflipping_check(direction)

	for(var/mob/M in oview(src,0))
		return 0

	var/obj/occupied = turf_is_crowded()
	if(occupied)
		to_chat(usr, "There's \a [occupied] in the way.")
		return 0

	var/list/L = list()
	if(direction)
		L.Add(direction)
	else
		L.Add(turn(src.dir,-90))
		L.Add(turn(src.dir,90))
	for(var/new_dir in L)
		var/obj/structure/table/T = locate() in get_step(src.loc,new_dir)
		if(T?.material && material && T.material.name == material.name)
			if(T.flipped == 1 && T.dir == src.dir && !T.unflipping_check(new_dir))
				return 0
	return 1

/obj/structure/table/proc/do_put()
	set name = "Put table back"
	set desc = "Puts a flipped table back"
	set category = "Object"
	set src in oview(1)

	if (!can_touch(usr))
		return

	if (!unflipping_check())
		to_chat(usr, SPAN_NOTICE("It won't budge."))
		return
	unflip()

// flip() and unflip() are the player actions. flip_table() and unflip_table() only change the table's state.
/obj/structure/table/proc/flip(direction)
	if(flipped || !can_flip)
		return FALSE
	if( !straight_table_check(turn(direction,90)) || !straight_table_check(turn(direction,-90)) )
		return FALSE

	if(!do_after(usr, 1 SECOND, src, bonus_percentage = 100))
		return FALSE
	if(!flip_table(direction))
		return FALSE

	for(var/D in list(turn(direction, 90), turn(direction, -90)))
		var/obj/structure/table/T = locate() in get_step(src,D)
		if(T?.can_connect() && T.flipped == 0 && material && T.material && T.material.name == material.name)
			T.flip(direction)
	damage_health(rand(5, 10), BRUTE)

	return TRUE

/obj/structure/table/proc/flip_table(new_dir = SOUTH)
	if(flipped || !can_flip)
		return FALSE

	playsound(src, flipped_table_sound, 50, 1)
	verbs -=/obj/structure/table/verb/do_flip
	verbs +=/obj/structure/table/proc/do_put

	setDir(new_dir)
	if(dir != NORTH)
		layer = ABOVE_HUMAN_LAYER
	atom_flags &= ~ATOM_FLAG_CLIMBABLE //flipping tables allows them to be used as makeshift barriers
	atom_flags |= ATOM_FLAG_CHECKS_BORDER
	flipped = 1

	// Throw loose things off the side the table now faces.
	var/list/targets = list(get_step(src,dir),get_step(src,turn(dir, 45)),get_step(src,turn(dir, -45)))
	for (var/atom/movable/A in get_turf(src))
		if (is_able_to_throw(A))
			spawn(0)
				A.throw_at(pick(targets),1,1)

	smoothing_flags &= ~SMOOTH_BITMASK
	refresh_table_smoothing()
	return TRUE

/obj/structure/table/proc/unflip()
	if(!flipped)
		return FALSE
	if(!do_after(usr, 1 SECOND, src, bonus_percentage = 100))
		return FALSE

	var/flip_dir = dir
	if(!unflip_table())
		return FALSE

	for(var/D in list(turn(flip_dir, 90), turn(flip_dir, -90)))
		var/obj/structure/table/T = locate() in get_step(src.loc,D)
		if(T?.flipped == 1 && T.dir == flip_dir && material && T.material && T.material.name == material.name)
			T.unflip()

	return TRUE

/obj/structure/table/proc/unflip_table()
	if(!flipped)
		return FALSE

	playsound(src, unflip_table_sound, 50, 1)
	verbs -=/obj/structure/table/proc/do_put
	verbs +=/obj/structure/table/verb/do_flip

	reset_plane_and_layer()
	atom_flags |= ATOM_FLAG_CLIMBABLE
	atom_flags &= ~ATOM_FLAG_CHECKS_BORDER
	flipped = 0
	setDir(original_table_dir)

	smoothing_flags = on_init_smoothed_vars ? on_init_smoothed_vars[1] : initial(smoothing_flags)
	refresh_table_smoothing()
	return TRUE

/obj/structure/table/CtrlClick()
	if(usr && usr.Adjacent(src))
		if(!flipped)
			do_flip()
		else
			do_put()
		return TRUE
	return FALSE

/*
 * Specialized table types
 */

/obj/structure/table/glass
	name = "glass table"
	desc = "What did I say about leaning on the glass tables? Now you need surgery."
	icon = 'icons/obj/smooth_structures/glass_table.dmi'
	icon_state = "glass_table-0"
	material = MATERIAL_GLASS
	health_max = 70
	is_transparent = TRUE
	buildstack = /obj/item/stack/material/glass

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
	if(flipped)
		return FALSE

	if(!has_gravity(M))
		return FALSE

	if(M.mob_size <= MOB_SMALL)
		return FALSE

	table_shatter(M)
	return TRUE

/obj/structure/table/glass/proc/table_shatter(mob/living/victim)
	visible_message(SPAN_WARNING("[src] breaks!"), SPAN_DANGER("You hear breaking glass."))
	playsound(loc, SFX_SHATTER, 50, 1)
	var/list/shards = break_to_parts()
	if(length(shards))
		var/obj/item/material/shard/shard = pick(shards)
		shard.throw_impact(victim)
	if(victim)
		victim.Weaken(10)

/obj/structure/table/glass/borosilicateglass
	name = "borosilicate glass table"
	desc = "Someone thought this was a good idea."
	icon = 'icons/obj/smooth_structures/plasmaglass_table.dmi'
	icon_state = "plasmaglass_table-0"
	material = MATERIAL_PHORON_GLASS
	health_max = 100
	buildstack = /obj/item/stack/material/glass/phoronglass

/obj/structure/table/glass/borosilicateglass/table_shatter(mob/living/victim)
	visible_message(SPAN_WARNING("[src] breaks!"), SPAN_DANGER("You hear breaking glass."))
	playsound(loc, SFX_SHATTER, 50, 1)
	var/list/shards = break_to_parts()
	if(length(shards))
		var/obj/item/material/shard/phoron = pick(shards)
		phoron.throw_impact(victim)
	if(victim)
		victim.Weaken(10)

/obj/structure/table/rolling
	name = "rolling table"
	desc = "A rolling table that can be moved with its contents still on top."
	icon = 'icons/obj/smooth_structures/rolling_table.dmi'
	icon_state = "rollingtable"
	anchored = FALSE
	can_flip = FALSE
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

/obj/structure/table/rolling/proc/AfterPutItemOnTable(obj/item/I, mob/living/user)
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
	smoothing_base_icon_state = "wood_table"
	color = WOOD_COLOR_GENERIC
	material = MATERIAL_WOOD
	health_max = 70
	frame = /obj/structure/table_frame/wood
	framestack = /obj/item/stack/material/wood
	buildstack = /obj/item/stack/material/wood

/obj/structure/table/wood/mahogany
	name = "mahogany wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a tastefully rich mahogany wood."
	color = WOOD_COLOR_RICH
	material = MATERIAL_MAHOGANY
	buildstack = /obj/item/stack/material/wood/mahogany

/obj/structure/table/wood/maple
	name = "maple wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a tasteless pale maple wood."
	color = WOOD_COLOR_PALE
	material = MATERIAL_MAPLE
	buildstack = /obj/item/stack/material/wood/maple

/obj/structure/table/wood/ebony
	name = "ebony wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a rich dark ebony wood."
	color = WOOD_COLOR_BLACK
	material = MATERIAL_EBONY
	buildstack = /obj/item/stack/material/wood/ebony

/obj/structure/table/wood/walnut
	name = "walnut wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a dark walnut wood."
	color = WOOD_COLOR_CHOCOLATE
	material = MATERIAL_WALNUT
	buildstack = /obj/item/stack/material/wood/walnut

/obj/structure/table/wood/bamboo
	name = "bamboo wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a bright bamboo wood."
	color = WOOD_COLOR_PALE2
	material = MATERIAL_BAMBOO
	buildstack = /obj/item/stack/material/wood/bamboo

/obj/structure/table/wood/yew
	name = "yew wood table"
	desc = "Do not apply fire to this. Rumour says it burns easily, this one is made of a saturated yew wood."
	color = WOOD_COLOR_YELLOW
	material = MATERIAL_YEW
	buildstack = /obj/item/stack/material/wood/yew

/obj/structure/table/wood/poker
	name = "gambling table"
	desc = "A seedy table for seedy dealings in seedy places."
	icon = 'icons/obj/smooth_structures/poker_table.dmi'
	icon_state = "poker_table-0"
	smoothing_base_icon_state = "poker_table"
	color = null
	carpeted = TRUE

/obj/structure/table/wood/fancy
	name = "fancy table"
	desc = "A standard metal table frame covered with an amazingly fancy, patterned cloth."
	icon = 'icons/obj/smooth_structures/fancy_table.dmi'
	icon_state = "fancy_table-0"
	smoothing_base_icon_state = "fancy_table"
	color = null
	material = DEFAULT_FURNITURE_MATERIAL
	frame = /obj/structure/table_frame
	framestack = /obj/item/stack/material/rods
	carpeted = TRUE
	carpet_stack = /obj/item/stack/tile/carpet
	buildstack = null

// Keep the cloth sprite instead of turning into a poker table.
/obj/structure/table/wood/fancy/get_table_smooth_style()
	if(carpeted && !reinforced)
		return list(initial(icon), initial(smoothing_base_icon_state), SMOOTH_GROUP_WOOD_TABLES, null)
	return ..()

/obj/structure/table/wood/fancy/black
	icon = 'icons/obj/smooth_structures/fancy_table_black.dmi'
	icon_state = "fancy_table_black-0"
	smoothing_base_icon_state = "fancy_table_black"
	carpet_stack = /obj/item/stack/tile/carpet/black

/obj/structure/table/wood/fancy/grey
	icon = 'icons/obj/smooth_structures/fancy_table_grey.dmi'
	icon_state = "fancy_table_grey-0"
	smoothing_base_icon_state = "fancy_table_grey"
	carpet_stack = /obj/item/stack/tile/carpet/grey

/obj/structure/table/wood/fancy/blue
	icon = 'icons/obj/smooth_structures/fancy_table_blue.dmi'
	icon_state = "fancy_table_blue-0"
	smoothing_base_icon_state = "fancy_table_blue"
	carpet_stack = /obj/item/stack/tile/carpet/blue

/obj/structure/table/wood/fancy/cyan
	icon = 'icons/obj/smooth_structures/fancy_table_cyan.dmi'
	icon_state = "fancy_table_cyan-0"
	smoothing_base_icon_state = "fancy_table_cyan"
	carpet_stack = /obj/item/stack/tile/carpet/cyan

/obj/structure/table/wood/fancy/green
	icon = 'icons/obj/smooth_structures/fancy_table_green.dmi'
	icon_state = "fancy_table_green-0"
	smoothing_base_icon_state = "fancy_table_green"
	carpet_stack = /obj/item/stack/tile/carpet/green

/obj/structure/table/wood/fancy/orange
	icon = 'icons/obj/smooth_structures/fancy_table_orange.dmi'
	icon_state = "fancy_table_orange-0"
	smoothing_base_icon_state = "fancy_table_orange"
	carpet_stack = /obj/item/stack/tile/carpet/orange

/obj/structure/table/wood/fancy/purple
	icon = 'icons/obj/smooth_structures/fancy_table_purple.dmi'
	icon_state = "fancy_table_purple-0"
	smoothing_base_icon_state = "fancy_table_purple"
	carpet_stack = /obj/item/stack/tile/carpet/purple

/obj/structure/table/wood/fancy/red
	icon = 'icons/obj/smooth_structures/fancy_table_red.dmi'
	icon_state = "fancy_table_red-0"
	smoothing_base_icon_state = "fancy_table_red"
	carpet_stack = /obj/item/stack/tile/carpet/red

/obj/structure/table/wood/fancy/royalblack
	icon = 'icons/obj/smooth_structures/fancy_table_royalblack.dmi'
	icon_state = "fancy_table_royalblack-0"
	smoothing_base_icon_state = "fancy_table_royalblack"
	carpet_stack = /obj/item/stack/tile/carpet/royalblack

/obj/structure/table/wood/fancy/royalblue
	icon = 'icons/obj/smooth_structures/fancy_table_royalblue.dmi'
	icon_state = "fancy_table_royalblue-0"
	smoothing_base_icon_state = "fancy_table_royalblue"
	carpet_stack = /obj/item/stack/tile/carpet/royalblue

/obj/structure/table/wood/fancy/magenta
	icon = 'icons/obj/smooth_structures/fancy_table_magenta.dmi'
	icon_state = "fancy_table_magenta-0"
	smoothing_base_icon_state = "fancy_table_magenta"
	carpet_stack = /obj/item/stack/tile/carpet/magenta

/obj/structure/table/wood/fancy/brown
	icon = 'icons/obj/smooth_structures/fancy_table_brown.dmi'
	icon_state = "fancy_table_brown-0"
	smoothing_base_icon_state = "fancy_table_brown"
	carpet_stack = /obj/item/stack/tile/carpet/brown

/obj/structure/table/reinforced
	name = "reinforced table"
	desc = "A reinforced version of the four legged table."
	icon = 'icons/obj/smooth_structures/reinforced_table.dmi'
	icon_state = "reinforced_table-0"
	smoothing_base_icon_state = "reinforced_table"
	material = DEFAULT_FURNITURE_MATERIAL
	reinforced = MATERIAL_STEEL
	health_max = 200
	buildstack = /obj/item/stack/material/plasteel

/obj/structure/table/reinforced/rglass
	name = "reinforced glass table"
	desc = "A reinforced version of the glass table."
	icon = 'icons/obj/smooth_structures/rglass_table.dmi'
	icon_state = "rglass_table-0"
	smoothing_base_icon_state = "rglass_table"
	material = MATERIAL_GLASS
	reinforced = MATERIAL_STEEL
	buildstack = /obj/item/stack/material/glass/reinforced

/obj/structure/table/reinforced/borosilicaterglass
	name = "reinforced borosilicate glass table"
	desc = "A reinforced version of the borosilicate glass table."
	icon = 'icons/obj/smooth_structures/rplasmaglass_table.dmi'
	icon_state = "rplasmaglass_table-0"
	smoothing_base_icon_state = "rplasmaglass_table"
	material = MATERIAL_PHORON_GLASS
	reinforced = MATERIAL_PLASTEEL
	buildstack = /obj/item/stack/material/glass/phoronrglass

/obj/structure/table/reinforced/titaniumglass
	name = "titanium glass table"
	desc = "A titanium reinforced glass table, with a fresh coat of white paint."
	icon = 'icons/obj/smooth_structures/titaniumglass_table.dmi'
	icon_state = "titaniumglass_table-0"
	smoothing_base_icon_state = "titaniumglass_table"
	material = MATERIAL_GLASS
	reinforced = MATERIAL_TITANIUM
	buildstack = /obj/item/stack/material/glass/reinforced

/obj/structure/table/reinforced/plastitaniumglass
	name = "titanium borosilicate glass table"
	desc = "A table made of titanium reinforced silica-phoron composite. About as durable as it sounds."
	icon = 'icons/obj/smooth_structures/plastitaniumglass_table.dmi'
	icon_state = "plastitaniumglass_table-0"
	smoothing_base_icon_state = "plastitaniumglass_table"
	material = MATERIAL_PHORON_GLASS
	reinforced = MATERIAL_TITANIUM
	buildstack = /obj/item/stack/material/glass/phoronrglass
