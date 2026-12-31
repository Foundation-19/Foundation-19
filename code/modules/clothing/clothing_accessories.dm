/obj/item/clothing/proc/can_attach_accessory(obj/item/clothing/accessory/A, mob/user)
	if (!length(valid_accessory_slots))
		if (user)
			to_chat(user, SPAN_WARNING("\The [src] can't take any attachments."))
		return FALSE

	if (!istype(A) || !(A.slot in valid_accessory_slots))
		if (user)
			to_chat(user, SPAN_WARNING("\The [A] can't attach to \the [src]."))
		return FALSE

	if (accessories.len && restricted_accessory_slots && (A.slot in restricted_accessory_slots))
		for (var/obj/item/clothing/accessory/AC in accessories)
			if (AC.slot == A.slot)
				if (user)
					to_chat(user, SPAN_WARNING("\The [src] can't attach more accessories of that type."))
				return FALSE

	var/bulky = A.get_bulky_coverage()
	if (bulky)
		if (bulky & get_bulky_coverage())
			if (user)
				to_chat(user, SPAN_WARNING("\The [src] is already too bulky to attach \the [A]."))
			return FALSE

		if (ishuman(loc))
			var/mob/living/carbon/human/H = loc
			if (src != H.l_hand && src != H.r_hand)
				for (var/obj/item/clothing/C in H.get_equipped_items())
					if ((C != src) && (C.get_bulky_coverage() & bulky))
						if (user)
							to_chat(user, SPAN_WARNING("\The [A] is too bulky to wear with \the [C]."))
						return FALSE
	return TRUE

/obj/item/clothing/attackby(obj/item/I, mob/user)
	if (istype(I, /obj/item/clothing/accessory))
		if (can_attach_accessory(I, user) && user.unEquip(I))
			attach_accessory(user, I)
		return
	if (try_repair_armor(I, user))
		return TRUE
	if (length(accessories))
		for (var/obj/item/clothing/accessory/A in accessories)
			A.attackby(I, user)
		return
	..()

/obj/item/clothing/attack_hand(mob/user)
	//only forward to the attached accessory if the clothing is equipped (not in a storage)
	if(accessories.len && src.loc == user)
		for(var/obj/item/clothing/accessory/A in accessories)
			A.attack_hand(user)
		return
	return ..()

/obj/item/clothing/MouseDrop(obj/over_object)
	if(!(ishuman(usr) || issmall(usr)))
		return

	if(!over_object || over_object == src)
		return

	//makes sure that the clothing is equipped so that we can't drag it into our hand from miles away.
	if (!(src.loc == usr))
		return

	if (usr.incapacitated())
		return

	// dragging worn clothing off costs its time_to_unequip like clicking it does; it can be stripped meanwhile~
	if(time_to_unequip && (!usr.do_equip_delay(src, time_to_unequip, TRUE) || loc != usr))
		return

	if (!usr.unEquip(src))
		return

	switch(over_object.name)
		if("r_hand")
			usr.put_in_r_hand(src)
		if("l_hand")
			usr.put_in_l_hand(src)
	src.add_fingerprint(usr)

/obj/item/clothing/examine(mob/user)
	. = ..()
	for(var/obj/item/clothing/accessory/A in accessories)
		var/condition = A.get_armor_condition()
		to_chat(user, "[icon2html(A, user)] \A [A] is attached to it.[condition ? " It is [condition]." : ""]")
	switch(ironed_state)
		if(WRINKLES_WRINKLY)
			to_chat(user, SPAN_BAD("It's wrinkly."))
		if(WRINKLES_NONE)
			to_chat(user, SPAN_NOTICE("It's completely wrinkle-free!"))
	switch(smell_state)
		if(SMELL_CLEAN)
			to_chat(user, SPAN_NOTICE("It smells clean!"))
		if(SMELL_STINKY)
			to_chat(user, SPAN_BAD("It's quite stinky!"))


/obj/item/clothing/proc/update_accessory_slowdown()
	slowdown_accessory = 0
	for(var/obj/item/clothing/accessory/A in accessories)
		slowdown_accessory += A.slowdown

/**
 *  Attach accessory A to src
 *
 *  user is the user doing the attaching. Can be null, such as when attaching
 *  items on spawn
 */
/obj/item/clothing/proc/attach_accessory(mob/user, obj/item/clothing/accessory/A)
	accessories += A
	A.on_attached(src, user)
	if(A.removable)
		src.verbs |= /obj/item/clothing/proc/removetie_verb
	update_accessory_slowdown()
	update_clothing_icon()

/obj/item/clothing/proc/remove_accessory(mob/user, obj/item/clothing/accessory/A)
	if(!A || !(A in accessories))
		return

	A.on_removed(user)
	accessories -= A
	if(!length(get_removable_accessories()))
		verbs -= /obj/item/clothing/proc/removetie_verb
	update_accessory_slowdown()
	update_clothing_icon()

/obj/item/clothing/proc/get_removable_accessories()
	. = list()
	for(var/obj/item/clothing/accessory/A in accessories)
		if(A.removable)
			. += A

// Asks user which of these accessories they mean, with a radial menu around anchor; a lone accessory is picked without asking.
/obj/item/clothing/proc/choose_accessory(mob/user, atom/anchor, list/choices)
	if(length(choices) <= 1)
		return length(choices) ? choices[1] : null
	var/list/options = list()
	for(var/obj/item/clothing/accessory/A in choices)
		options[A] = A
	return show_radial_menu(user, anchor, options, radius = 42, require_near = TRUE)

/obj/item/clothing/proc/removetie_verb()
	set name = "Remove Accessory"
	set category = "Object"
	set src in usr
	if(!isliving(usr) || usr.stat)
		return
	var/obj/item/clothing/accessory/A = choose_accessory(usr, usr, get_removable_accessories())
	// the clothing may have left them while the menu was open.
	if(!A || usr.stat || !(src in usr))
		return
	remove_accessory(usr, A)

/obj/item/clothing/emp_act(severity)
	if(accessories.len)
		for(var/obj/item/clothing/accessory/A in accessories)
			A.emp_act(severity)
	..()
