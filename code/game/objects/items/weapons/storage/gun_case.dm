/*
 *	Contains:
 *		Gun case selections (pick one sidearm, get its case)
 *		Gun cases
 */

// -----------------------------
//      Gun case selections
// -----------------------------
/obj/item/selection/gun_case
	name = "gun case"
	desc = "A case for storing a sidearm safely. It has an ID lock, and what you can take out of it depends on your job."
	icon = 'icons/obj/gun_case.dmi'
	icon_state = "gun_case"
	item_state = "sec-case"
	w_class = ITEM_SIZE_NORMAL
	req_access = list(ACCESS_SECURITY_LVL4)
	selection_options = list(
		"MK9 pistol (9mm)" = /obj/item/storage/gun_case/mk9,
		"MK45 Tactical pistol (.45)" = /obj/item/storage/gun_case/usp45,
		"Rhino revolver (.357)" = /obj/item/storage/gun_case/rhino
	)
	/// Guns each job may take, job type = list of gun case types. Jobs not listed may take any
	var/list/job_options = list(
		/datum/job/hos = list(/obj/item/storage/gun_case/mk9, /obj/item/storage/gun_case/usp45),
		/datum/job/ltofficerlcz = list(/obj/item/storage/gun_case/mk9, /obj/item/storage/gun_case/usp45),
		/datum/job/ltofficerhcz = list(/obj/item/storage/gun_case/mk9, /obj/item/storage/gun_case/usp45),
		/datum/job/ltofficerez = list(/obj/item/storage/gun_case/mk9, /obj/item/storage/gun_case/usp45),
		/datum/job/ncoofficerez = list(/obj/item/storage/gun_case/mk9, /obj/item/storage/gun_case/rhino),
		/datum/job/enlistedofficerez = list(/obj/item/storage/gun_case/mk9, /obj/item/storage/gun_case/rhino)
	)
	/// Choices unlocked by the last ID swiped, null while the case is locked
	var/list/unlocked_options
	/// Whether the lock was shorted out, which leaves it open for good
	var/broken = FALSE

/obj/item/selection/gun_case/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, SPAN_NOTICE("The ID lock is [broken ? "broken" : (unlocked_options ? "open" : "closed")]."))

/obj/item/selection/gun_case/attackby(obj/item/tool, mob/user)
	var/obj/item/card/id/card = tool.GetIdCard()
	if(!istype(card))
		return ..()
	if(broken)
		to_chat(user, SPAN_WARNING("The lock on \the [src] is broken."))
		return TRUE
	if(!check_access(card))
		to_chat(user, SPAN_WARNING("Access denied."))
		return TRUE
	unlocked_options = unlocked_options ? null : get_card_options(card)
	to_chat(user, SPAN_NOTICE("You [unlocked_options ? "unlock" : "lock"] \the [src]."))
	return TRUE

/obj/item/selection/gun_case/emag_act(remaining_charges, mob/user, emag_source)
	if(broken)
		return EMAG_NO_ACT
	broken = TRUE
	unlocked_options = selection_options
	to_chat(user, SPAN_NOTICE("You short out the lock on \the [src]."))
	return 1

/obj/item/selection/gun_case/attack_self(mob/living/user)
	if(!unlocked_options)
		to_chat(user, SPAN_WARNING("\The [src] is locked, swipe an ID card to open it."))
		return
	return ..()

/obj/item/selection/gun_case/get_options(mob/user)
	return unlocked_options

/obj/item/selection/gun_case/get_option_image(obj/item/storage/gun_case/option_path)
	var/obj/item/gun/projectile/scp/gun_path = initial(option_path.gun_type)
	var/image/gun_image = image(initial(gun_path.icon), initial(gun_path.icon_state))
	// the slide of a pistol is a separate icon state
	if(initial(gun_path.has_bolt_icon))
		gun_image.overlays += image(initial(gun_path.icon), "bolt_closed")
	return gun_image

// a shorted lock stays shorted on the case that was picked
/obj/item/selection/gun_case/on_pick(obj/item/storage/gun_case/picked_item)
	picked_item.broken = broken

/obj/item/selection/gun_case/proc/get_card_options(obj/item/card/id/card)
	for(var/datum/job/job_path as anything in job_options)
		if(initial(job_path.title) != card.rank)
			continue
		. = list()
		for(var/option in selection_options)
			if(selection_options[option] in job_options[job_path])
				.[option] = selection_options[option]
		return
	return selection_options

// -----------------------------
//          Gun cases
// -----------------------------
/obj/item/storage/gun_case
	name = "gun case"
	abstract_type = /obj/item/storage/gun_case
	icon = 'icons/obj/gun_case.dmi'
	icon_state = "gun_case"
	item_state = "sec-case"
	w_class = ITEM_SIZE_NORMAL
	max_w_class = ITEM_SIZE_NORMAL
	storage_slots = 5
	req_access = list(ACCESS_SECURITY_LVL4)
	use_sound = 'sounds/effects/storage/briefcase.ogg'
	/// Gun this case is made for, shown in the selection menu
	var/gun_type
	/// Whether the ID lock is closed
	var/locked = FALSE
	/// Whether the lock was shorted out, which leaves it open for good
	var/broken = FALSE

/obj/item/storage/gun_case/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, SPAN_NOTICE("The ID lock is [broken ? "broken" : (locked ? "closed" : "open")]."))

/obj/item/storage/gun_case/attackby(obj/item/tool, mob/user)
	var/obj/item/card/id/card = tool.GetIdCard()
	if(!istype(card))
		return ..()
	if(broken)
		to_chat(user, SPAN_WARNING("The lock on \the [src] is broken."))
		return TRUE
	if(!check_access(card))
		to_chat(user, SPAN_WARNING("Access denied."))
		return TRUE
	locked = !locked
	if(locked)
		close_all()
	to_chat(user, SPAN_NOTICE("You [locked ? "lock" : "unlock"] \the [src]."))
	return TRUE

/obj/item/storage/gun_case/emag_act(remaining_charges, mob/user, emag_source)
	if(broken)
		return EMAG_NO_ACT
	broken = TRUE
	locked = FALSE
	to_chat(user, SPAN_NOTICE("You short out the lock on \the [src]."))
	return 1

/obj/item/storage/gun_case/open(mob/user)
	if(locked)
		to_chat(user, SPAN_WARNING("\The [src] is locked, swipe an ID card to open it."))
		return
	return ..()

/obj/item/storage/gun_case/can_be_inserted(obj/item/W, mob/user, stop_messages = 0)
	if(locked)
		if(!stop_messages)
			to_chat(user, SPAN_WARNING("\The [src] is locked."))
		return 0
	return ..()

/obj/item/storage/gun_case/mk9
	name = "MK9 pistol case"
	desc = "A case for storing an MK9 Foundation pistol, its spare magazines and a box of ammunition."
	gun_type = /obj/item/gun/projectile/scp/pistol/mk9
	can_hold = list(
		/obj/item/gun/projectile/scp/pistol/mk9,
		/obj/item/ammo_magazine/scp/mk9,
		/obj/item/ammo_magazine/box/a9mm
	)
	startswith = list(
		/obj/item/gun/projectile/scp/pistol/mk9 = 1,
		/obj/item/ammo_magazine/scp/mk9 = 3,
		/obj/item/ammo_magazine/box/a9mm = 1
	)

/obj/item/storage/gun_case/usp45
	name = "MK45 Tactical pistol case"
	desc = "A case for storing an MK45 Tactical pistol, its spare magazines and a box of ammunition."
	gun_type = /obj/item/gun/projectile/scp/pistol/usp45tac
	can_hold = list(
		/obj/item/gun/projectile/scp/pistol/usp45tac,
		/obj/item/ammo_magazine/scp/usp45,
		/obj/item/ammo_magazine/box/acp45
	)
	startswith = list(
		/obj/item/gun/projectile/scp/pistol/usp45tac = 1,
		/obj/item/ammo_magazine/scp/usp45 = 3,
		/obj/item/ammo_magazine/box/acp45 = 1
	)

/obj/item/storage/gun_case/rhino
	name = "Rhino revolver case"
	desc = "A case for storing a Rhino revolver and a box of ammunition."
	storage_slots = 2
	gun_type = /obj/item/gun/projectile/scp/revolver/rhino
	can_hold = list(
		/obj/item/gun/projectile/scp/revolver/rhino,
		/obj/item/ammo_magazine/box/a357
	)
	startswith = list(
		/obj/item/gun/projectile/scp/revolver/rhino = 1,
		/obj/item/ammo_magazine/box/a357 = 1
	)
