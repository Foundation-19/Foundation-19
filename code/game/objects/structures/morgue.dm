/* Morgue stuff
 * Contains:
 *		Morgue
 *		Morgue trays
 *		Creamatorium
 *		Creamatorium trays
 */

/*
 * Morgue
 */

/obj/structure/morgue
	name = "morgue"
	desc = "Used to keep bodies in until someone fetches them."
	icon = 'icons/obj/structures/morgue.dmi'
	icon_state = "morgue_closed"
	dir = EAST
	density = TRUE
	var/obj/structure/m_tray/connected = null
	anchored = TRUE

/obj/structure/morgue/Destroy()
	if(connected)
		qdel(connected)
		connected = null
	return ..()

/obj/structure/morgue/proc/update()
	if (src.connected)
		src.icon_state = "morgue_open"
	else
		if (src.contents.len)
			src.icon_state = "morgue_filled"
		else
			src.icon_state = "morgue_closed"
	return

/obj/structure/morgue/ex_act(severity)
	switch(severity)
		if(1.0)
			for(var/atom/movable/A as mob|obj in src)
				A.forceMove(src.loc)
				ex_act(severity)
			qdel(src)
			return
		if(2.0)
			if (prob(50))
				for(var/atom/movable/A as mob|obj in src)
					A.forceMove(src.loc)
					ex_act(severity)
				qdel(src)
				return
		if(3.0)
			if (prob(5))
				for(var/atom/movable/A as mob|obj in src)
					A.forceMove(src.loc)
					ex_act(severity)
				qdel(src)
				return
	return

/obj/structure/morgue/attack_hand(mob/user as mob)
	if (src.connected)
		for(var/atom/movable/A as mob|obj in src.connected.loc)
			if (!( A.anchored ))
				A.forceMove(src)
		playsound(src.loc, 'sounds/items/Deconstruct.ogg', 50, 1)
		qdel(src.connected)
		src.connected = null
	else
		playsound(src.loc, 'sounds/items/Deconstruct.ogg', 50, 1)
		src.connected = new /obj/structure/m_tray( src.loc )
		step(src.connected, src.dir)
		var/turf/T = get_step(src, src.dir)
		if (list_find(T.contents, src.connected))
			src.connected.connected = src
			src.icon_state = "morgue_open"
			for(var/atom/movable/A as mob|obj in src)
				A.forceMove(src.connected.loc)
			src.connected.icon_state = "morgue_tray"
			src.connected.setDir(src.dir)
		else
			qdel(src.connected)
			src.connected = null
	src.add_fingerprint(user)
	update()
	return

/obj/structure/morgue/attack_robot(mob/user)
	if(Adjacent(user))
		return attack_hand(user)
	else return ..()

/obj/structure/morgue/attackby(P as obj, mob/user as mob)
	if (istype(P, /obj/item/pen))
		var/t = input(user, "What would you like the label to be?", text("[]", src.name), null)  as text
		if (user.get_active_hand() != P)
			return
		if ((!in_range(src, usr) && src.loc != user))
			return
		t = sanitizeSafe(t, MAX_NAME_LEN)
		if (t)
			src.SetName(text("Morgue- '[]'", t))
		else
			src.SetName("Morgue")
	src.add_fingerprint(user)
	return

/obj/structure/morgue/relaymove(mob/user as mob)
	if (user.stat)
		return
	src.connected = new /obj/structure/m_tray( src.loc )
	step(src.connected, EAST)
	var/turf/T = get_step(src, EAST)
	if (list_find(T.contents, src.connected))
		src.connected.connected = src
		src.icon_state = "morgue_open"
		for(var/atom/movable/A as mob|obj in src)
			A.forceMove(src.connected.loc)
		src.connected.icon_state = "morgue_tray"
	else
		qdel(src.connected)
		src.connected = null
	return


/*
 * Morgue tray
 */
/obj/structure/m_tray
	name = "morgue tray"
	desc = "Apply corpse before closing."
	icon = 'icons/obj/structures/morgue.dmi'
	icon_state = "morgue_tray"
	density = TRUE
	layer = BELOW_OBJ_LAYER
	var/obj/structure/morgue/connected = null
	anchored = TRUE
	throwpass = 1

/obj/structure/m_tray/Destroy()
	if(connected && connected.connected == src)
		connected.connected = null
	connected = null
	return ..()

/obj/structure/m_tray/attack_hand(mob/user as mob)
	if (src.connected)
		for(var/atom/movable/A as mob|obj in src.loc)
			if (!( A.anchored ))
				A.forceMove(src.connected)
		src.connected.connected = null
		src.connected.update()
		add_fingerprint(user)
		//SN src = null
		qdel(src)
		return
	return

/obj/structure/m_tray/attack_robot(mob/user)
	if(Adjacent(user))
		return attack_hand(user)
	else return ..()

/obj/structure/m_tray/MouseDrop_T(atom/movable/O as mob|obj, mob/user as mob)
	if ((!( istype(O, /atom/movable) ) || O.anchored || get_dist(user, src) > 1 || get_dist(user, O) > 1 || list_find(user.contents, src) || list_find(user.contents, O)))
		return
	if (!ismob(O) && !istype(O, /obj/structure/closet/body_bag))
		return
	if (!ismob(user) || user.stat || user.lying || user.stunned)
		return
	O.forceMove(src.loc)
	if (user != O)
		var/mob/stuffed_mob = ismob(O) ? O : null // null for body bags~
		user.visible_message(
			SPAN_WARNING("\The [user] stuffs [O] into [src]!"),
			SPAN_WARNING("You stuff [O] into [src]!"),
			range = 3,
			exclude_mobs = list(stuffed_mob)
		)
		stuffed_mob?.show_message(SPAN_WARNING("\The [user] stuffs you into [src]!"), VISIBLE_MESSAGE)
	return


/*
 * Crematorium
 */

/obj/structure/crematorium
	name = "crematorium"
	desc = "A human incinerator. Works well on barbeque nights."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "crema1"
	density = TRUE
	var/obj/structure/c_tray/connected = null
	anchored = TRUE
	var/cremating = FALSE
	var/id = 1
	var/locked = FALSE

/obj/structure/crematorium/Destroy()
	if(connected)
		qdel(connected)
		connected = null
	return ..()

/obj/structure/crematorium/proc/update()
	if(cremating)
		icon_state = "crema_active"
	else if (src.connected)
		src.icon_state = "crema0"
	else if (src.contents.len)
		src.icon_state = "crema2"
	else
		src.icon_state = "crema1"


/obj/structure/crematorium/ex_act(severity)
	switch(severity)
		if(1)
			for(var/atom/movable/A as mob|obj in src)
				A.forceMove(src.loc)
				ex_act(severity)
			qdel(src)
			return
		if(2)
			if (prob(50))
				for(var/atom/movable/A as mob|obj in src)
					A.forceMove(src.loc)
					ex_act(severity)
				qdel(src)
				return
		if(3)
			if (prob(5))
				for(var/atom/movable/A as mob|obj in src)
					A.forceMove(src.loc)
					ex_act(severity)
				qdel(src)
				return
	return

/obj/structure/crematorium/attack_hand(mob/user)
	if(cremating)
		to_chat(usr, SPAN_WARNING("It's locked."))
		return
	if(src.connected && (src.locked == FALSE))
		for(var/atom/movable/A as mob|obj in src.connected.loc)
			if (!( A.anchored ))
				A.forceMove(src)
		playsound(src.loc, 'sounds/items/Deconstruct.ogg', 50, 1)
		qdel(src.connected)
		src.connected = null
	else if(src.locked == 0)
		playsound(src.loc, 'sounds/items/Deconstruct.ogg', 50, 1)
		src.connected = new /obj/structure/c_tray(src.loc)
		step(src.connected, dir)
		var/turf/T = get_step(src, dir)
		if (list_find(T.contents, src.connected))
			src.connected.connected = src
			src.icon_state = "crema0"
			for(var/atom/movable/A as mob|obj in src)
				A.forceMove(src.connected.loc)
			src.connected.icon_state = "cremat"
		else
			qdel(src.connected)
			src.connected = null
	src.add_fingerprint(user)
	update()

/obj/structure/crematorium/attack_robot(mob/user)
	if(Adjacent(user))
		return attack_hand(user)
	else return ..()

/obj/structure/crematorium/attackby(P as obj, mob/user as mob)
	if(istype(P, /obj/item/pen))
		var/t = input(user, "What would you like the label to be?", text("[]", src.name), null)  as text
		if(user.get_active_hand() != P)
			return
		if((!in_range(src, usr) > 1 && src.loc != user))
			return
		t = sanitizeSafe(t, MAX_NAME_LEN)
		if(t)
			src.SetName(text("Crematorium- '[]'", t))
		else
			src.SetName("Crematorium")
	src.add_fingerprint(user)
	return

/obj/structure/crematorium/relaymove(mob/user as mob)
	if (user.stat)
		return
	if(isscp106(user))
		if(scp106_escape(user))
			return
	if(locked)
		return
	src.connected = new /obj/structure/c_tray( src.loc )
	step(src.connected, SOUTH)
	var/turf/T = get_step(src, SOUTH)
	if (list_find(T.contents, src.connected))
		src.connected.connected = src
		src.icon_state = "crema0"
		for(var/atom/movable/A as mob|obj in src)
			A.forceMove(src.connected.loc)
	else
		qdel(src.connected)
		src.connected = null
	return

/obj/structure/crematorium/proc/scp106_escape(mob/living/carbon/human/scp106/oldman)
	if(!isscp106(oldman) || oldman.loc != src)
		return FALSE
	visible_message(
		SPAN_DANGER("\The [src] shudders and bursts open as \the [oldman] forces the door from the inside!"),
		exclude_mobs = list(oldman)
	)
	oldman.show_message(SPAN_DANGER("\The [src] shudders and bursts open as you force the door from the inside!"), VISIBLE_MESSAGE)
	playsound(loc, 'sounds/weapons/smash.ogg', 50, 1)
	playsound(loc, 'sounds/effects/clang.ogg', 45, 1)
	shake_animation(9)
	cremating = FALSE
	locked = FALSE
	update()
	var/turf/target = get_step(src, dir)
	if(!istype(target) || target.density)
		target = null
		for(var/d in GLOB.alldirs)
			var/turf/candidate = get_step(src, d)
			if(!istype(candidate) || candidate.density)
				continue
			var/blocked = FALSE
			for(var/atom/movable/AM in candidate)
				if(AM.density && AM != oldman)
					blocked = TRUE
					break
			if(!blocked)
				target = candidate
				break
	if(!target)
		target = get_turf(src)
	oldman.forceMove(target)
	oldman.dir = get_dir(target, src)
	return TRUE

/obj/structure/crematorium/proc/cremate(atom/A, mob/user as mob)
	if(cremating)
		return //don't let you cremate something twice or w/e

	if(contents.len <= 0)
		src.audible_message(SPAN_WARNING("You hear a hollow crackle."), 1)
		return

	else
		if(length(search_contents_for(/obj/item/disk/nuclear)))
			to_chat(loc, "The button's status indicator flashes yellow, indicating that something important is inside the crematorium, and must be removed.")
			return
		for(var/mob/living/carbon/human/scp106/oldman in contents)
			scp106_escape(oldman)
			return
		for(var/obj/structure/closet/body_bag/bag in contents)
			for(var/mob/living/carbon/human/scp106/oldman in bag)
				bag.scp106_mob_breakout(oldman)
				scp106_escape(oldman)
				return
		src.audible_message(SPAN_WARNING("You hear a roar as the [src] activates."), 1)

		cremating = TRUE
		locked = TRUE
		update()

		for(var/mob/living/M in contents)
			if(isscp106(M))
				scp106_escape(M)
				if(!cremating)
					update()
				continue
			admin_attack_log(A, M, "Began cremating their victim.", "Has begun being cremated.", "began cremating")
			if(iscarbon(M))
				var/mob/living/carbon/C = M
				for(var/I, I < 60, I++)
					C.bodytemperature += 50
					C.adjustFireLoss(20)
					C.adjustBrainLoss(5)

					if(C.stat == DEAD || !(C in contents)) //In case we die or are removed at any point.
						cremating = FALSE
						update()
						break

					sleep(0.5 SECONDS)
					if(prob(40))
						var/desperation = rand(1,5)
						switch(desperation) //This is messy. A better solution would probably be to make more sounds, but...
							if(1)
								playsound(src.loc, 'sounds/weapons/Genhit.ogg', 45, 1)
								shake_animation(2)
								playsound(src.loc, 'sounds/weapons/Genhit.ogg', 45, 1)
							if(2)
								playsound(src.loc, 'sounds/effects/grillehit.ogg', 45, 1)
								shake_animation(3)
								playsound(src.loc, 'sounds/effects/grillehit.ogg', 45, 1)
							if(3)
								playsound(src, 'sounds/effects/bang.ogg', 45, 1)
								if(prob(50))
									playsound(src, 'sounds/effects/bang.ogg', 45, 1)
									shake_animation()
								else
									shake_animation(5)
							if(4)
								playsound(src, 'sounds/effects/clang.ogg', 45, 1)
								shake_animation(5)
							if(5)
								playsound(src, 'sounds/weapons/smash.ogg', 50, 1)
								show_sound_effect(src.loc, user)
								if(prob(50))
									playsound(src, 'sounds/weapons/smash.ogg', 50, 1)
									shake_animation(9)
								else
									shake_animation()


			if(M.stat == DEAD)
				if(round_is_spooky())
					if(prob(50))
						playsound(src, 'sounds/effects/ghost.ogg', 10, 5)
					else
						playsound(src, 'sounds/effects/ghost2.ogg', 10, 5)

				admin_attack_log(M, A, "Cremated their victim.", "Was cremated.", "cremated alive")
				M.audible_message(
					"[M]'s screams cease, as does any movement within \the [src]. All that remains is a dull, empty silence.",
					"Your screams cease, as does any movement within \the [src]. All that remains is a dull, empty silence."
				)
				M.dust()
				var/mob/observer/ghost/g = find_dead_player(M.last_ckey, TRUE)
				if(istype(g))
					g.timeofdeath -= (config.respawn_delay MINUTES * 0.5)

		for(var/obj/O in contents) //obj instead of obj/item so that bodybags and ashes get destroyed. We dont want tons and tons of ash piling up
			qdel(O)

		new /obj/effect/decal/cleanable/ash(src)
		sleep(30)
		cremating = initial(cremating)
		locked = initial(locked)
		update()
		playsound(src.loc, 'sounds/effects/spray.ogg', 50, 1)
	return

/*
 * Crematorium tray
 */
/obj/structure/c_tray
	name = "crematorium tray"
	desc = "Apply body before burning."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "cremat"
	density = TRUE
	layer = BELOW_OBJ_LAYER
	var/obj/structure/crematorium/connected = null
	anchored = TRUE
	throwpass = 1

/obj/structure/c_tray/Destroy()
	if(connected && connected.connected == src)
		connected.connected = null
	connected = null
	return ..()

/obj/structure/c_tray/attack_hand(mob/user as mob)
	if (src.connected)
		for(var/atom/movable/A as mob|obj in src.loc)
			if (!( A.anchored ))
				A.forceMove(src.connected)
		src.connected.connected = null
		src.connected.update()
		add_fingerprint(user)
		//SN src = null
		qdel(src)
		return
	return

/obj/structure/c_tray/attack_robot(mob/user)
	if(Adjacent(user))
		return attack_hand(user)
	else return ..()

/obj/structure/c_tray/MouseDrop_T(atom/movable/O as mob|obj, mob/user as mob)
	if ((!( istype(O, /atom/movable) ) || O.anchored || get_dist(user, src) > 1 || get_dist(user, O) > 1 || list_find(user.contents, src) || list_find(user.contents, O)))
		return
	if (!ismob(O) && !istype(O, /obj/structure/closet/body_bag))
		return
	if (!ismob(user) || user.stat || user.lying || user.stunned)
		return
	O.forceMove(src.loc)
	if (user != O)
		var/mob/stuffed_mob = ismob(O) ? O : null // null for body bags~
		user.visible_message(
			SPAN_WARNING("\The [user] stuffs [O] into [src]!"),
			SPAN_WARNING("You stuff [O] into [src]!"),
			range = 3,
			exclude_mobs = list(stuffed_mob)
		)
		stuffed_mob?.show_message(SPAN_WARNING("\The [user] stuffs you into [src]!"), VISIBLE_MESSAGE)

/obj/machinery/button/crematorium
	name = "crematorium igniter"
	desc = "Burn baby burn!"
	icon = 'icons/obj/power.dmi'
	icon_state = "crema_switch"
	req_access = list(ACCESS_CREMATORIUM)
	id_tag = 1

/obj/machinery/button/crematorium/on_update_icon()
	return

/obj/machinery/button/crematorium/activate(mob/user)
	if(operating)
		return
	for(var/obj/structure/crematorium/C in range())
		if (C.id == id_tag)
			if (!C.cremating)
				C.cremate(user)
	..() // sets operating for click cooldown.
