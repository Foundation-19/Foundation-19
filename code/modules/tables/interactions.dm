/obj/structure/table/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1
	if(istype(mover,/obj/item/projectile))
		return (check_cover(mover,target))
	if(mover.throwing)
		return TRUE
	if (flipped == 1)
		if (get_dir(loc, target) == dir)
			return !density
		else
			return 1
	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return 1
	if(locate(/obj/structure/low_wall) in get_turf(mover))
		return TRUE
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


/obj/structure/table/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	. = ..()
	if(.)
		return
	var/mob/living/user = usr
	if(!istype(user) || !over || user.a_intent != I_HURT || !can_touch(user) || !over.Adjacent(src))
		return
	if(flipped)
		if(get_turf(over) == loc)
			unflip()
		return
	flip(get_cardinal_dir(src, over))

/obj/structure/table/MouseDrop_T(atom/movable/target, mob/user, params = null)
	if(can_reinforce && isliving(user) && !user.stat && istype(target, /obj/item/stack/material) && user.get_active_hand() == target && Adjacent(user))
		var/obj/item/stack/material/S = target
		reinforce_table(S, user)
		return TRUE
	if(istype(target, /obj/item))
		var/obj/item/I = target
		if(!isliving(user) || user.a_intent == I_HURT || I.loc != user || !Adjacent(user))
			return
		if(user.unEquip(I, loc))
			auto_align(I, params)
			AfterPutItemOnTable(I, user)
			return TRUE
		return
	if(isrobot(user) || !ismob(target))
		return
	if(target == user)
		if(!ishuman(user))
			return
		var/mob/living/carbon/human/H = user
		if(H.incapacitated() || H.lying || H.a_intent != I_HURT || !H.Adjacent(src))
			return
		if(!H.Enter(get_turf(src), TRUE))
			return
		H.apply_damage(5, BRUTE, BP_HEAD)
		H.Weaken(1)
		H.visible_message(
			SPAN_WARNING("[H] bangs [H.p_their()] head on [src]."),
			SPAN_WARNING("You bang your head on [src]."),
		)
		return TRUE
	if(ishuman(target))
		if(isliving(user))
			try_place_pulled_onto_table(user, target)
		return TRUE
	if(target.loc != loc)
		step(target, get_dir(target, loc))
	return ..()

/obj/structure/table/proc/attack_grab(mob/living/user, atom/movable/victim, obj/item/grab/grab, list/params)
	if(!grab)
		return
	try_place_pulled_onto_table(user, victim, grab)
	return TRUE

/obj/structure/table/proc/try_place_pulled_onto_table(mob/living/user, atom/movable/target, obj/item/grab/grab)
	if(!Adjacent(user))
		return
	if(!isliving(target) || !Adjacent(target))
		return
	var/mob/living/pushed_mob = target
	if(pushed_mob.buckled)
		to_chat(user, SPAN_WARNING("[pushed_mob] is buckled to [pushed_mob.buckled]!"))
		return

	if(user.a_intent == I_HURT && grab)
		if(!grab.current_grab)
			return
		if(grab.current_grab.damage_stage >= 2)
			tablepush(user, pushed_mob)
		else if(grab.target_zone == BP_HEAD)
			tablelimbsmash(user, pushed_mob)
		else
			to_chat(user, SPAN_WARNING("You need a stronger grip to do that!"))
		return

	user.visible_message(
		SPAN_NOTICE("[user] begins to place [pushed_mob] onto [src]..."),
		SPAN_WARNING("[user] begins to place you onto [src]..."),
	)
	if(do_after(user, 3.5 SECONDS, pushed_mob))
		tableplace(user, pushed_mob)

/obj/structure/table/proc/tableplace(mob/living/user, mob/living/target)
	target.forceMove(loc)
	target.Weaken(5)
	target.visible_message(
		SPAN_NOTICE("[user] places [target] onto [src]."),
		SPAN_NOTICE("You are placed onto [src]."),
	)
	admin_attack_log(user, target, "Placed their victim onto [src].", "Was placed onto [src].", "placed onto [src]")

/obj/structure/table/proc/tablepush(mob/living/user, mob/living/target)
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, SPAN_DANGER("Throwing [target] onto the table might hurt them!"))
		return
	var/added_passtable = !(target.pass_flags & PASS_FLAG_TABLE)
	target.pass_flags |= PASS_FLAG_TABLE
	target.Move(loc)
	if(added_passtable)
		target.pass_flags &= ~PASS_FLAG_TABLE
	if(target.loc != loc)
		return
	target.Weaken(3)
	target.apply_damage(10, BRUTE)
	target.visible_message(
		SPAN_DANGER("[user] slams [target] onto [src]!"),
		SPAN_USERDANGER("[user] slams you onto [src]!"),
	)
	admin_attack_log(user, target, "Slammed their victim onto [src].", "Was slammed onto [src].", "slammed onto [src]")

/obj/structure/table/proc/tablelimbsmash(mob/living/user, mob/living/target)
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	if(!H.get_organ(BP_HEAD))
		return
	target.apply_damage(30, BRUTE, BP_HEAD)
	if(prob(30))
		target.Weaken(10)
	damage_health(50, BRUTE)
	target.visible_message(
		SPAN_DANGER("[user] smashes [target]'s head against [src]!"),
		SPAN_USERDANGER("[user] smashes your head against [src]!"),
	)
	admin_attack_log(user, target, "Slammed their victim's head against [src].", "Had their head slammed against [src].", "slammed their head against [src]")

/obj/structure/table/proc/AfterPutItemOnTable(obj/item/I, mob/living/user)
	return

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
