/obj/item/ammo_casing
	name = "bullet casing"
	desc = "A bullet casing."
	icon = 'icons/obj/ammo.dmi'
	icon_state = "pistol-brass"
	randpixel = 10
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT | SLOT_EARS
	throwforce = 1
	w_class = ITEM_SIZE_TINY

	var/leaves_residue = TRUE
	var/caliber = ""					//Which kind of guns it can be loaded into
	var/projectile_type					//The bullet type to create when New() is called
	var/is_spent = FALSE
	var/spent_icon = "pistol-brass-empty"
	/// Sound file or SFX key played when the casing hits the floor
	var/fall_sounds = SFX_CASING_DROP
	var/projectile_label
	/// Percent chance that the round fails to fire, in guns that allow misfires
	var/misfire_chance = 1

/obj/item/ammo_casing/Initialize()
	if(!ispath(projectile_type))
		is_spent = TRUE

	if(randpixel)
		pixel_x = rand(-randpixel, randpixel)
		pixel_y = rand(-randpixel, randpixel)
	. = ..()

//removes the projectile from the ammo casing
/// can_misfire: the gun rolls misfire_chance (SCP guns do), and a misfire leaves the round live
/obj/item/ammo_casing/proc/expend(mob/user, can_misfire = FALSE)
	if(!ispath(projectile_type))
		return
	if(is_spent)
		return
	if(can_misfire && prob(misfire_chance))
		if(user)
			balloon_alert(user, "misfire!")
		return

	var/obj/item/projectile/proj = new projectile_type(src)
	is_spent = TRUE
	if(projectile_label)
		proj.SetName("[initial(proj.name)] (\"[projectile_label]\")")
	setDir(pick(GLOB.alldirs)) //spin spent casings

	if(leaves_residue)
		leave_residue()

	update_icon()

	return proj

/obj/item/ammo_casing/proc/leave_residue()
	var/mob/living/carbon/human/H = get_holder_of_type(src, /mob/living/carbon/human)
	var/obj/item/gun/G = get_holder_of_type(src, /obj/item/gun)
	put_residue_on(G)
	if(H)
		var/zone
		if(H.l_hand == G)
			zone = BP_L_HAND
		else if(H.r_hand == G)
			zone = BP_R_HAND
		if(zone)
			var/target = H.get_covering_equipped_item_by_zone(zone)
			if(!target)
				target = H.get_organ(zone)
			put_residue_on(target)
	if(prob(30))
		put_residue_on(get_turf(src))

/obj/item/ammo_casing/proc/put_residue_on(atom/A)
	if(A)
		LAZYOR(A.gunshot_residue, caliber)

/obj/item/ammo_casing/attackby(obj/item/W as obj, mob/user as mob)
	if(!isScrewdriver(W))
		return ..()

	if(is_spent)
		to_chat(user, SPAN_NOTICE("There is no bullet in the casing to inscribe anything into."))
		return

	var/tmp_label = ""
	var/label_text = sanitizeSafe(input(user, "Inscribe some text into \the [initial(projectile_type["name"])]","Inscription",tmp_label), MAX_NAME_LEN)
	if(length(label_text) > 20)
		to_chat(user, SPAN_WARNING("The inscription can be at most 20 characters long."))
	else if(!label_text)
		to_chat(user, SPAN_NOTICE("You scratch the inscription off of [initial(projectile_type["name"])]."))
		projectile_label = null
	else
		to_chat(user, SPAN_NOTICE("You inscribe \"[label_text]\" into \the [initial(projectile_type["name"])]."))
		projectile_label = label_text

/obj/item/ammo_casing/on_update_icon()
	if(spent_icon && is_spent)
		icon_state = spent_icon

/obj/item/ammo_casing/examine(mob/user)
	. = ..()
	if(caliber)
		to_chat(user, "Its caliber is [caliber].")
	if(is_spent)
		to_chat(user, "This one is spent.")

// 1:1 - Gives random casing of same caliber
// Fine - Refills the casing if it's spent, otherwise gives absolutely random casing
// Very Fine - Shoots the loaded projectile at random people nearby
/obj/item/ammo_casing/Conversion914(mode = MODE_ONE_TO_ONE, mob/user = usr)
	switch(mode)
		if(MODE_ONE_TO_ONE)
			var/list/potential_return = list()
			for(var/thing in subtypesof(/obj/item/ammo_casing))
				var/obj/item/ammo_casing/A = thing
				if(A.caliber != caliber)
					continue
				potential_return += A
			if(!LAZYLEN(potential_return))
				return src
			var/casing_type = pick(potential_return)
			var/obj/item/ammo_casing/new_casing = new casing_type(get_turf(src))
			new_casing.is_spent = is_spent
			return new_casing
		if(MODE_FINE)
			if(ispath(projectile_type) && is_spent)
				is_spent = FALSE
				return src
			return pick(subtypesof(/obj/item/ammo_casing))
		if(MODE_VERY_FINE)
			if(!ispath(projectile_type) || is_spent)
				return src
			var/turf/my_turf = get_turf(src)
			var/list/potential_targets = list()
			for(var/mob/living/L in view(9, my_turf))
				if(L.stat == DEAD)
					continue
				potential_targets += L
			if(!LAZYLEN(potential_targets))
				for(var/turf/T in view(2, my_turf))
					if(T.density)
						continue
					potential_targets += T
			var/obj/item/projectile/P = new projectile_type(my_turf)
			var/target = pick(potential_targets)
			playsound(my_turf, P.fire_sound, 50, TRUE)
			P.firer = user
			P.launch(target, pick(BP_ALL_LIMBS))
			return null
	return ..()

//An item that holds casings and can be used to put them inside guns
/obj/item/ammo_magazine
	name = "magazine"
	desc = "A magazine for some kind of gun."
	icon_state = "357"
	icon = 'icons/obj/ammo.dmi'
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT
	item_state = "syringe_kit"
	matter = list(MATERIAL_STEEL = 500)
	throwforce = 5
	w_class = ITEM_SIZE_SMALL
	throw_speed = 4
	throw_range = 10

	/// rounds that exist so far; empty until create_stored_ammo() runs, so count with get_stored_ammo_count()
	var/list/stored_ammo = list()
	var/mag_type = SPEEDLOADER //ammo_magazines can only be used with compatible guns. This is not a bitflag, the load_method var on guns is.
	var/caliber = ".357"
	var/max_ammo = 7

	var/ammo_type = /obj/item/ammo_casing //ammo type that is initially loaded
	/// starting rounds that haven't been created yet; null means max_ammo
	var/initial_ammo = null

	var/multiple_sprites = 0
	var/list/labels						//If something should be added to name on spawn aside from caliber
	//because BYOND doesn't support numbers as keys in associative lists
	var/list/icon_keys = list()		//keys
	var/list/ammo_states = list()	//values

	/// Icon state drawn over SCP guns while this magazine is loaded, taken from the gun's icon
	var/gun_mag_icon = "mag"
	/// Percent chance that an SCP gun fails to feed a round from this magazine
	var/misfeed_chance = 1

/obj/item/ammo_magazine/box
	w_class = ITEM_SIZE_NORMAL
	pickup_sound = 'sounds/items/pickup/ammobox.ogg'
	throw_impact_sound = 'sounds/items/drop/ammobox.ogg'
	/// time to load one round from this box into a gun
	var/gun_load_delay = 0.8 SECONDS
	/// time to load one round from this box into a magazine or speedloader
	var/magazine_load_delay = 0.3 SECONDS

/obj/item/ammo_magazine/Initialize()
	. = ..()
	if(multiple_sprites)
		initialize_magazine_icondata(src)

	if(isnull(initial_ammo))
		initial_ammo = max_ammo

	update_icon()

/obj/item/ammo_magazine/Destroy()
	QDEL_NULL_LIST(stored_ammo)
	return ..()

/obj/item/ammo_magazine/proc/get_stored_ammo_count()
	return length(stored_ammo) + initial_ammo

// creates the starting rounds; call it before taking from or adding to stored_ammo
/obj/item/ammo_magazine/proc/create_stored_ammo()
	if(!initial_ammo)
		return
	var/rounds_to_create = initial_ammo
	initial_ammo = 0
	for(var/i in 1 to rounds_to_create)
		stored_ammo += new ammo_type(src)

// whether a round from an ammo box fits right now; silent skips the reason once loading is under way
/obj/item/proc/can_take_box_round(mob/user, silent = FALSE)
	return FALSE

/obj/item/proc/take_box_round(obj/item/ammo_casing/casing, mob/user)
	return

/obj/item/ammo_magazine/can_take_box_round(mob/user, silent = FALSE)
	if(get_stored_ammo_count() < max_ammo)
		return TRUE
	if(!silent)
		to_chat(user, SPAN_WARNING("[src] is full!"))
	return FALSE

/obj/item/ammo_magazine/take_box_round(obj/item/ammo_casing/casing, mob/user)
	create_stored_ammo()
	casing.forceMove(src)
	stored_ammo.Insert(1, casing) // the head of the list fires last
	playsound(user, SFX_BULLET_INSERT, rand(45, 60), FALSE)
	update_icon()

// loads one round per delay until the target is full or the box is empty; walking is fine but swapping hands stops it
/obj/item/ammo_magazine/box/proc/load_rounds_into(obj/item/target, mob/user, delay)
	set waitfor = FALSE

	if(DOING_INTERACTION(user, "ammo_box_loading")) // extra clicks while loading do nothing
		return
	if(!get_stored_ammo_count())
		to_chat(user, SPAN_WARNING("\The [src] is empty!"))
		return
	if(!target.can_take_box_round(user))
		return

	user.visible_message(SPAN_NOTICE("\The [user] starts reloading \the [target.name]."), SPAN_NOTICE("You start reloading \the [target.name]."), range = 3)
	var/atom/target_loc = target.loc
	while(get_stored_ammo_count() && target.can_take_box_round(user, silent = TRUE))
		if(!do_after(user, delay, target, DO_DEFAULT | DO_USER_CAN_MOVE, interaction_key = "ammo_box_loading"))
			return
		// a target on a table can be walked away from or picked up by someone else
		if(target.loc != target_loc || !CanPhysicallyInteractWith(user, target))
			return
		if(!get_stored_ammo_count() || !target.can_take_box_round(user, silent = TRUE))
			return
		create_stored_ammo()
		var/obj/item/ammo_casing/casing = stored_ammo[1]
		stored_ammo -= casing
		target.take_box_round(casing, user)
		update_icon()
		if(!get_stored_ammo_count())
			to_chat(user, SPAN_WARNING("\The [src] has run empty."))

/obj/item/ammo_magazine/handle_atom_del(atom/A)
	stored_ammo -= A
	update_icon()

/obj/item/ammo_magazine/afterattack(atom/target, mob/living/user, proximity_flag)
	if(!proximity_flag || (!istype(target, /turf) && !istype(target, /obj/item/ammo_casing)))
		return ..()

	var/turf/T = istype(target, /turf) ? target : get_turf(target)
	if(istype(target, /turf))
		if(!locate(/obj/item/ammo_casing) in T)
			return ..()

	var/curr_ammo = get_stored_ammo_count()
	if(curr_ammo >= max_ammo)
		to_chat(user, "<span class='warning'>[src] is full!</span>")
		return

	to_chat(user, SPAN_NOTICE("You begin inserting casings into \the [src]..."))
	if(!do_after(user, (max_ammo - curr_ammo) * 2, src))
		return

	create_stored_ammo()
	for(var/obj/item/ammo_casing/C in T)
		if(stored_ammo.len >= max_ammo)
			break
		if(C.caliber != caliber)
			continue
		stored_ammo.Add(C)
		C.forceMove(src)

	if(length(stored_ammo) - curr_ammo)
		to_chat(user, SPAN_NOTICE("You insert [length(stored_ammo) - curr_ammo] casings into \the [src]."))
		update_icon()
	else
		to_chat(user, SPAN_WARNING("You fail to collect any casings!"))

/obj/item/ammo_magazine/attackby(obj/item/W as obj, mob/user as mob)
	if(istype(W, /obj/item/ammo_casing))
		var/obj/item/ammo_casing/C = W
		if(C.caliber != caliber)
			to_chat(user, SPAN_WARNING("[C] does not fit into [src]."))
			return
		if(get_stored_ammo_count() >= max_ammo)
			to_chat(user, SPAN_WARNING("[src] is full!"))
			return
		if(!user.unEquip(C, src))
			return
		create_stored_ammo()
		stored_ammo.Add(C)
		playsound(user, SFX_BULLET_INSERT, rand(45, 60), FALSE)
		update_icon()
	else ..()

	if(istype(W, /obj/item/ammo_magazine/box))
		var/obj/item/ammo_magazine/box/ammo_box = W
		if(ammo_box.caliber != caliber)
			to_chat(user, SPAN_WARNING("The ammo in [ammo_box] does not fit into [src]."))
			return
		ammo_box.load_rounds_into(src, user, ammo_box.magazine_load_delay)
	update_icon()

/obj/item/ammo_magazine/attack_self(mob/user)
	if(!get_stored_ammo_count())
		to_chat(user, SPAN_NOTICE("[src] is already empty!"))
		return
	if(!do_after(user, 10, src))
		return
	to_chat(user, SPAN_NOTICE("You empty [src]."))
	create_stored_ammo()
	var/curr_sounds = 0
	var/max_sounds = clamp(round(length(stored_ammo) * 0.2), 1, 10)
	for(var/obj/item/ammo_casing/C in stored_ammo)
		C.forceMove(user.loc)
		C.setDir(pick(GLOB.alldirs))
		C.setDir(pick(GLOB.alldirs))
		if(C.fall_sounds && curr_sounds < max_sounds)
			playsound(user.loc, C.fall_sounds, 20, TRUE)
			curr_sounds += 1
	stored_ammo.Cut()
	update_icon()

/obj/item/ammo_magazine/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		if(!get_stored_ammo_count())
			to_chat(user, SPAN_NOTICE("[src] is already empty!"))
		else
			create_stored_ammo()
			var/obj/item/ammo_casing/C = stored_ammo[stored_ammo.len]
			stored_ammo-=C
			user.put_in_hands(C)
			user.visible_message("\The [user] removes \a [C] from [src].", SPAN_NOTICE("You remove \a [C] from [src]."))
			update_icon()
	else
		..()
		return

/obj/item/ammo_magazine/on_update_icon()
	if(multiple_sprites)
		//find the lowest key greater than or equal to the round count
		var/new_state = null
		var/rounds = get_stored_ammo_count()
		for(var/idx in 1 to icon_keys.len)
			var/ammo_count = icon_keys[idx]
			if (ammo_count >= rounds)
				new_state = ammo_states[idx]
				break
		icon_state = (new_state)? new_state : initial(icon_state)

/obj/item/ammo_magazine/examine(mob/user)
	. = ..()
	var/rounds = get_stored_ammo_count()
	to_chat(user, "There [(rounds == 1)? "is" : "are"] [rounds] round\s left!")

//magazine icon state caching
/var/global/list/magazine_icondata_keys = list()
/var/global/list/magazine_icondata_states = list()

/proc/initialize_magazine_icondata(obj/item/ammo_magazine/M)
	var/typestr = "[M.type]"
	if(!(typestr in magazine_icondata_keys) || !(typestr in magazine_icondata_states))
		magazine_icondata_cache_add(M)

	M.icon_keys = magazine_icondata_keys[typestr]
	M.ammo_states = magazine_icondata_states[typestr]

/proc/magazine_icondata_cache_add(obj/item/ammo_magazine/M)
	var/list/icon_keys = list()
	var/list/ammo_states = list()
	var/list/states = icon_states(M.icon)
	for(var/i = 0, i <= M.max_ammo, i++)
		var/ammo_state = "[M.icon_state]-[i]"
		if(ammo_state in states)
			icon_keys += i
			ammo_states += ammo_state

	magazine_icondata_keys["[M.type]"] = icon_keys
	magazine_icondata_states["[M.type]"] = ammo_states

/obj/item/ammo_magazine/smart
	name = "smart magazine"
	desc = "A Hephaestus Industries brand Smart Magazine. It uses advanced matter manipulation technology to create bullets from energy."
	icon_state = "smartmag-empty"
	max_ammo = 5
	mag_type = MAGAZINE
	caliber = null
	ammo_type = null
	initial_ammo = 0
	var/production_time = 6 SECONDS
	var/last_production_time = 0
	var/charge_per_bullet = 100
	var/obj/item/gun/holding_gun = null
	var/obj/item/cell/device/attached_cell = null
	var/emagged = FALSE

/obj/item/ammo_magazine/smart/Initialize()
	. = ..()
	START_PROCESSING(SSprocessing, src)
	return .

/obj/item/ammo_magazine/smart/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	attached_cell = null
	holding_gun = null
	return ..()

/obj/item/ammo_magazine/smart/Process()
	if(!holding_gun && istype(loc, /obj/item/gun))
		holding_gun = loc
	if(!caliber || !ammo_type || !attached_cell)
		return
	if(length(stored_ammo) >= max_ammo)
		last_production_time = world.time
		return
	if(holding_gun && world.time < holding_gun.next_fire_time)
		return
	if(world.time > last_production_time + production_time)
		last_production_time = world.time
		if(attached_cell.checked_use(charge_per_bullet))
			var/obj/item/ammo_casing/C = new ammo_type(src)
			stored_ammo.Insert(1, C)
			update_icon()

/obj/item/ammo_magazine/smart/on_update_icon()
	icon_state = attached_cell ? "smartmag-filled" : "smartmag-empty"

/obj/item/ammo_magazine/smart/examine(mob/user, distance, infix, suffix)
	. = ..()
	if(attached_cell)
		. += SPAN_NOTICE("\The [src] is loaded with a [attached_cell.name]. It is [round(attached_cell.percent())]% charged.")
	else
		. += SPAN_WARNING("\The [src] does not appear to have a power source installed.")

/obj/item/ammo_magazine/smart/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/cell/device))
		if(attached_cell)
			to_chat(user, SPAN_NOTICE("\The [src] already has a [attached_cell.name] attached."))
			return TRUE
		to_chat(user, SPAN_NOTICE("You begin inserting \the [I] into \the [src]."))
		if(do_after(user, 25, target = src))
			if(!user.unEquip(I, src))
				return TRUE
			I.forceMove(src)
			attached_cell = I
			update_icon()
		return TRUE
	if(istype(I, /obj/item/ammo_magazine) || istype(I, /obj/item/ammo_casing))
		scan_ammo(I, user)
		return TRUE
	return ..()

/obj/item/ammo_magazine/smart/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	if(loc == user)
		scan_ammo(target, user)
	return ..()

/obj/item/ammo_magazine/smart/emp_act(severity)
	..()
	if(attached_cell)
		attached_cell.emp_act(severity)

/obj/item/ammo_magazine/smart/get_cell()
	return attached_cell

/obj/item/ammo_magazine/smart/emag_act(remaining_charges, mob/user, emag_source)
	if(!emagged)
		emagged = TRUE
		to_chat(user, SPAN_NOTICE("You overload \the [src]'s security measures causing widespread destabilisation."))
		return TRUE
	return FALSE

/obj/item/ammo_magazine/smart/proc/scan_ammo(atom/target, mob/user)
	if(!istype(target))
		return
	var/new_caliber = caliber
	var/new_ammo_type = ammo_type
	if(istype(target, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/M = target
		if(!new_caliber)
			new_caliber = M.caliber
		if(new_caliber && new_caliber != M.caliber)
			return
		if(!new_ammo_type)
			new_ammo_type = M.ammo_type
	else if(istype(target, /obj/item/ammo_casing))
		var/obj/item/ammo_casing/C = target
		if(!new_caliber)
			new_caliber = C.caliber
		if(new_caliber && new_caliber != C.caliber)
			return
		new_ammo_type = C.type
	else
		return
	if(new_caliber != caliber || new_ammo_type != ammo_type)
		caliber = new_caliber
		ammo_type = new_ammo_type
		to_chat(user, SPAN_NOTICE("You scan \the [target] with \the [src], copying its ammunition data."))

/obj/item/ammo_pile
	name = "ammo pile"
	desc = "A handful of some kind of ammunition."
	w_class = ITEM_SIZE_SMALL
	var/list/ammo = list()
	var/list/image/ammo_overlays = list()
	var/ammo_type
	var/max_ammo = 5
	var/spent_ammo = FALSE

/obj/item/ammo_pile/Destroy()
	ammo_overlays.Cut()
	for(var/obj/item/ammo_casing/C in ammo)
		UnregisterSignal(C, COMSIG_PARENT_QDELETING)
		qdel(C)
	ammo.Cut()
	. = ..()

/obj/item/ammo_pile/Initialize(mapload, provided_ammo)
	. = ..()
	if(islist(provided_ammo))
		if(!istype(provided_ammo[1], /obj/item/ammo_casing))
			return
		var/obj/item/ammo_casing/first_round = provided_ammo[1]
		add_ammo(first_round)
		check_name_and_ammo()
		if(first_round.is_spent)
			spent_ammo = TRUE
		provided_ammo -= first_round
		for(var/obj/item/ammo_casing/rounds in provided_ammo)
			add_ammo(rounds)
	else if(ammo_type)
		var/obj/item/ammo_casing/first_round = new ammo_type(src)
		add_ammo(first_round)
		check_name_and_ammo()
		if(first_round.is_spent)
			spent_ammo = TRUE
		for(var/i = 1, i <= max_ammo - 1, i++)
			var/obj/item/ammo_casing/C = new ammo_type(src)
			add_ammo(C)
	check_ammo()

/obj/item/ammo_pile/attack(mob/living/target_mob, mob/living/user, target_zone)
	return

/obj/item/ammo_pile/afterattack(atom/A, mob/living/user, proximity_flag, params)
	if(!proximity_flag || !A)
		return
	if(!length(ammo))
		check_ammo()
		if(QDELETED(src))
			return

	if(A.type == ammo_type)
		if(length(ammo) >= max_ammo)
			to_chat(user, SPAN_WARNING("\The [src] is already fully stacked."))
			return
		var/obj/item/ammo_casing/B = A
		if(B.is_spent != spent_ammo)
			to_chat(user, SPAN_WARNING("\The [B] is [B.is_spent ? "spent" : "not spent"]!"))
			return
		to_chat(user, SPAN_NOTICE("You add \the [A] to \the [src]."))
		add_ammo(A)
		return
	else if(istype(A, /obj/item/ammo_casing))
		to_chat(user, SPAN_WARNING("\The [A] has a different type of ammunition!"))
		return
	else if(istype(A, /obj/item/ammo_pile))
		if(length(ammo) >= max_ammo)
			to_chat(user, SPAN_WARNING("\The [src] is already fully stacked."))
			return
		var/obj/item/ammo_pile/target_pile = A
		if(target_pile.ammo_type != src.ammo_type)
			to_chat(user, SPAN_WARNING("\The [target_pile] has a different type of ammunition!"))
			return
		if(target_pile.spent_ammo != spent_ammo)
			to_chat(user, SPAN_WARNING("\The [target_pile] has different spent casings!"))
			return
		var/amount_taken = 0
		for(var/obj/item/bullet in target_pile.ammo)
			if(length(src.ammo) >= src.max_ammo)
				break
			src.add_ammo(bullet)
			target_pile.remove_ammo()
			amount_taken++
		to_chat(user, SPAN_NOTICE("You take [amount_taken] round\s from the other pile and add it to yours."))
		return
	else if(istype(A, /obj/item/gun) || istype(A, /obj/item/ammo_magazine))
		var/obj/item/ammo_casing/bullet = get_next_ammo()
		if(QDELETED(bullet) || !bullet)
			return
		A.attackby(bullet, user)
		if(bullet.loc != src && !(bullet in src))
			remove_ammo()
		return

/obj/item/ammo_pile/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/ammo_casing))
		if(attacking_item.type != ammo_type)
			to_chat(user, SPAN_WARNING("\The [attacking_item] has a different type of ammunition!"))
			return TRUE
		if(length(ammo) >= max_ammo)
			to_chat(user, SPAN_WARNING("\The [src] is already fully stacked."))
			return TRUE
		var/obj/item/ammo_casing/B = attacking_item
		if(B.is_spent != spent_ammo)
			to_chat(user, SPAN_WARNING("\The [attacking_item] is [B.is_spent ? "spent" : "not spent"]!"))
			return TRUE
		to_chat(user, SPAN_NOTICE("You add \the [attacking_item] to \the [src]."))
		add_ammo(attacking_item)
		return TRUE
	return ..()

/obj/item/ammo_pile/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		var/obj/item/ammo_casing/C = get_next_ammo()
		if(QDELETED(C) || !C)
			return
		user.put_in_hands(C)
		remove_ammo()
	else
		return ..()

/obj/item/ammo_pile/proc/check_name_and_ammo()
	if(length(ammo))
		var/obj/item/ammo_casing/first_round = ammo[1]
		name = "[first_round.caliber] pile"
		desc = "A pile of [first_round.caliber] rounds."
		ammo_type = first_round.type

/obj/item/ammo_pile/proc/get_next_ammo()
	if(!length(ammo))
		qdel(src)
		return null
	return ammo[1]

/obj/item/ammo_pile/proc/check_ammo()
	var/ammo_amount = length(ammo)
	if(ammo_amount > 1)
		var/obj/item/ammo_casing/first_round = ammo[1]
		if(ammo_amount >= 6)
			w_class = first_round.w_class + 2
		else
			w_class = first_round.w_class + 1
		return

	switch(ammo_amount)
		if(0)
			qdel(src)
		if(1)
			var/obj/item/ammo_casing/bullet = ammo[1]
			ammo -= bullet
			bullet.forceMove(get_turf(src))
			var/mob/gunman = ismob(loc) ? loc : null
			qdel(src)
			if(gunman)
				gunman.put_in_hands(bullet)

/obj/item/ammo_pile/proc/add_ammo(obj/item/ammo_casing/bullet)
	if(bullet in ammo)
		return
	if(bullet.is_spent != spent_ammo)
		return
	RegisterSignal(bullet, COMSIG_PARENT_QDELETING, PROC_REF(clear_ammo))
	if(ismob(bullet.loc))
		var/mob/gunman = bullet.loc
		gunman.drop_from_inventory(bullet, src)
	if(istype(bullet.loc, /obj/item/storage))
		var/obj/item/storage/S = bullet.loc
		S.remove_from_storage(bullet, src)
	if(bullet.loc != src)
		bullet.forceMove(src)
	ammo += bullet
	var/image/ammo_picture = image(bullet.icon, bullet.icon_state)
	ammo_picture.transform = turn(ammo_picture.transform, rand(360))
	ammo_picture.pixel_x = rand(-6, 6)
	ammo_picture.pixel_y = rand(-6, 6)
	ammo_overlays[bullet] = ammo_picture
	add_overlay(ammo_overlays[bullet])
	if(length(ammo) >= 2)
		check_ammo()

/obj/item/ammo_pile/proc/clear_ammo(datum/source)
	SIGNAL_HANDLER
	if(ammo_overlays[source])
		cut_overlay(ammo_overlays[source])
		ammo_overlays -= source
	ammo -= source
	UnregisterSignal(source, COMSIG_PARENT_QDELETING)

/obj/item/ammo_pile/proc/remove_ammo(atom/target)
	if(!length(ammo))
		return
	var/obj/item/ammo_casing/bullet = ammo[1]
	if(target)
		bullet.forceMove(target)
	if(ammo_overlays[bullet])
		cut_overlay(ammo_overlays[bullet])
		ammo_overlays -= bullet
	ammo -= bullet
	UnregisterSignal(bullet, COMSIG_PARENT_QDELETING)
	check_ammo()

/obj/item/ammo_pile/proc/scatter()
	var/turf/T = get_turf(src)
	for(var/thing in ammo)
		var/obj/item/ammo_casing/bullet = thing
		UnregisterSignal(bullet, COMSIG_PARENT_QDELETING)
		bullet.forceMove(T)
		bullet.throw_at_random(FALSE, 2, 7)
	ammo.Cut()
	ammo_overlays.Cut()
	cut_overlays()
	qdel(src)

/obj/item/ammo_pile/throw_at()
	..()
	scatter()

/obj/item/ammo_pile/slug
	ammo_type = /obj/item/ammo_casing/shotgun

/obj/item/ammo_pile/shotgun_blanks
	ammo_type = /obj/item/ammo_casing/shotgun/blank

/obj/item/ammo_pile/shotgun_beanbag
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag

/obj/item/ammo_pile/shotgun_flash
	ammo_type = /obj/item/ammo_casing/shotgun/flash

/obj/item/ammo_pile/shotgun_pellet
	ammo_type = /obj/item/ammo_casing/shotgun/pellet

/obj/item/ammo_pile/shotgun_stunshell
	ammo_type = /obj/item/ammo_casing/shotgun/stunshell

/obj/item/ammo_pile/shotgun_practice
	ammo_type = /obj/item/ammo_casing/shotgun/practice

/obj/item/ammo_pile/pistol
	ammo_type = /obj/item/ammo_casing/pistol

/obj/item/ammo_pile/revolver
	ammo_type = /obj/item/ammo_casing/revolver
