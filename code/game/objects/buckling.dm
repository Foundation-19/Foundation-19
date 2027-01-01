/obj
	var/can_buckle = 0
	var/buckle_movable = 0
	var/buckle_dir = 0
	var/buckle_lying = -1 //bed-like behavior, forces mob.lying = buckle_lying if != -1
	var/buckle_pixel_shift = "x=0;y=0;z=0" //where the buckled mob should be pixel shifted to, or null for no pixel shift control
	var/buckle_require_restraints = 0 //require people to be handcuffed before being able to buckle. eg: pipes
	var/mob/living/buckled_mob = null
	var/buckle_delay = 2 SECONDS //time to buckle someone else who isn't on our turf
	var/buckle_prevents_pull = FALSE //whether buckling stops whoever is pulling the mob

/obj/attack_hand(mob/living/user)
	. = ..()
	if(can_buckle && buckled_mob)
		user_unbuckle_mob(user)

/obj/attack_robot(mob/user)
	. = ..()
	if (can_buckle && buckled_mob && Adjacent(user))
		user_unbuckle_mob(user)

/obj/MouseDrop_T(mob/living/M, mob/living/user)
	. = ..()
	if(can_buckle && istype(M))
		user_buckle_mob(M, user)

/obj/Destroy()
	unbuckle_mob()
	return ..()


//Whether M could be buckled to src at all. Position and the user are checked elsewhere.
/obj/proc/is_buckle_possible(mob/living/M)
	if(!istype(M) || buckled_mob) //unless buckled_mob becomes a list this can cause problems
		return FALSE
	if(M.buckled || !M.can_be_buckled || M.pinned.len)
		return FALSE
	if(buckle_require_restraints && !M.restrained())
		return FALSE
	return TRUE

//Whether user can buckle M to src right now. Tells the user why not where useful.
/obj/proc/is_user_buckle_possible(mob/living/M, mob/user)
	if(!istype(M) || !user || M == buckled_mob)
		return FALSE
	if(!user.Adjacent(M) || !user.Adjacent(src))
		return FALSE
	if(istype(user, /mob/living/silicon/pai) || (M != user && user.incapacitated()))
		return FALSE
	if(buckled_mob)
		to_chat(user, SPAN_WARNING("\The [src] is already occupied."))
		return FALSE
	for(var/obj/item/grab/G in M.grabbed_by)
		if(G.assailant != user)
			to_chat(user, SPAN_WARNING("\The [M] is being grabbed and cannot be buckled."))
			return FALSE
	if(!M.can_be_buckled)
		to_chat(user, SPAN_WARNING("\The [M] cannot be buckled."))
		return FALSE
	return is_buckle_possible(M)

/obj/proc/buckle_mob(mob/living/M)
	if(!is_buckle_possible(M) || M.loc != loc)
		return 0

	if(buckle_prevents_pull && M.pulledby)
		M.pulledby.stop_pulling()

	M.buckled = src
	M.facing_dir = null
	M.setDir(buckle_dir ? buckle_dir : dir)
	M.UpdateLyingBuckledAndVerbStatus()
	M.update_floating()
	buckled_mob = M

	M.throw_alert(ALERT_BUCKLED, /atom/movable/screen/alert/buckled)

	post_buckle_mob(M)
	return 1

/obj/proc/unbuckle_mob()
	if(buckled_mob && buckled_mob.buckled == src)
		. = buckled_mob
		buckled_mob.buckled = null
		buckled_mob.anchored = initial(buckled_mob.anchored)
		buckled_mob.UpdateLyingBuckledAndVerbStatus()
		buckled_mob.update_floating()
		buckled_mob.clear_alert(ALERT_BUCKLED)
		buckled_mob = null

		post_buckle_mob(.)

/obj/proc/post_buckle_mob(mob/living/M)
	if(buckle_pixel_shift)
		if(M == buckled_mob)
			var/list/pixel_shift = cached_key_number_decode(buckle_pixel_shift)
			animate(M, pixel_x = M.default_pixel_x + pixel_shift["x"], pixel_y = M.default_pixel_y + pixel_shift["y"], pixel_z = M.default_pixel_z + pixel_shift["z"], 4, 1, LINEAR_EASING)
		else
			animate(M, pixel_x = M.default_pixel_x, pixel_y = M.default_pixel_y, pixel_z = M.default_pixel_z, 4, 1, LINEAR_EASING)

/obj/proc/user_buckle_mob(mob/living/M, mob/user, skip_delay = FALSE)
	if(!is_user_buckle_possible(M, user))
		return FALSE

	if(!skip_delay && M != user && get_turf(M) != get_turf(src))
		M.visible_message(\
			SPAN_WARNING("\The [user.name] starts buckling \the [M.name] to \the [src]!"),\
			SPAN_DANGER("\The [user.name] starts buckling you to \the [src]!"),\
			SPAN_NOTICE("You hear metal clanking."))
		if(!do_after(user, buckle_delay, M))
			return FALSE
		//things may have changed while we waited
		if(QDELETED(src) || !is_user_buckle_possible(M, user))
			return FALSE

	add_fingerprint(user)

	//can't buckle unless you share locs so try to move M to the obj.
	if(M.loc != src.loc)
		step_towards(M, src)

	. = buckle_mob(M)
	if(.)
		//let go of our own grab on them
		for(var/obj/item/grab/G in M.grabbed_by.Copy())
			if(G.assailant == user)
				qdel(G)
		buckle_feedback(M, user)

/obj/proc/buckle_feedback(mob/living/M, mob/user)
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] buckles themselves to \the [src]."),\
			SPAN_NOTICE("You buckle yourself to \the [src]."),\
			SPAN_NOTICE("You hear metal clanking."))
	else
		M.visible_message(\
			SPAN_DANGER("\The [M.name] is buckled to \the [src] by \the [user.name]!"),\
			SPAN_DANGER("You are buckled to \the [src] by \the [user.name]!"),\
			SPAN_NOTICE("You hear metal clanking."))

/obj/proc/user_unbuckle_mob(mob/user)
	var/mob/living/M = unbuckle_mob()
	if(M)
		unbuckle_feedback(M, user)
		add_fingerprint(user)
	return M

/obj/proc/unbuckle_feedback(mob/living/M, mob/user)
	if(M != user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] was unbuckled by \the [user.name]!"),\
			SPAN_NOTICE("You were unbuckled from \the [src] by \the [user.name]."),\
			SPAN_NOTICE("You hear metal clanking."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] unbuckled themselves!"),\
			SPAN_NOTICE("You unbuckle yourself from \the [src]."),\
			SPAN_NOTICE("You hear metal clanking."))
