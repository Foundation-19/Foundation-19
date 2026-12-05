/datum/keybinding/human
	category = CATEGORY_HUMAN

/datum/keybinding/human/can_use(client/user)
	return ishuman(user.mob)

/datum/keybinding/human/quick_equip
	hotkey_keys = list("E")
	name = "quick_equip"
	full_name = "Quick Equip"
	description = "Quickly puts an item in the best slot available"

/datum/keybinding/human/quick_equip/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	H.quick_equip()
	return TRUE

/datum/keybinding/human/holster
	hotkey_keys = list("J")
	name = "holster"
	full_name = "Holster"
	description = "Draw or holster weapon"

/datum/keybinding/human/holster/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	if(H.incapacitated())
		return

	var/obj/item/holster_item = H.get_active_hand()
	// Holster what we hold in the first free holster that takes it, the same pick quick-equip makes,
	// so the key always draws back out whatever quick-equip put away.
	if(holster_item && H.canUnEquip(holster_item))
		var/datum/extension/holster/free = H.free_holster_for(holster_item)
		if(free)
			free.holster(holster_item, H)
			return

	// Otherwise draw from the first holster with something in it: the uniform's, then the belt's.
	var/has_holster = FALSE
	var/obj/item/clothing/under/U = H.w_uniform
	for(var/obj/item/clothing/accessory/storage/holster/acc in U?.accessories)
		var/datum/extension/holster/E = get_extension(acc, /datum/extension/holster)
		if(!E)
			continue
		has_holster = TRUE
		if(E.holstered)
			E.unholster(H, TRUE)
			return
	if(istype(H.belt, /obj/item/storage/belt/holster))
		var/datum/extension/holster/E = get_extension(H.belt, /datum/extension/holster)
		if(E)
			has_holster = TRUE
			if(E.holstered)
				E.unholster(H, TRUE)
				return

	if(!has_holster)
		return TRUE
	if(holster_item)
		to_chat(H, SPAN_WARNING("You can't holster \the [holster_item]."))
	else
		to_chat(H, SPAN_WARNING("You're not holding anything to holster."))

/datum/keybinding/human/give
	hotkey_keys = list("G")
	name = "give_item"
	full_name = "Give Item"
	description = "Give the item you're currently holding"

/datum/keybinding/human/give/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	var/list/valid_mobs = list()
	for(var/mob/living/carbon/human/target in orange(1, H))
		if(!istype(target) || target.incapacitated() || target.client == null)
			continue
		valid_mobs += target
	if(!LAZYLEN(valid_mobs))
		to_chat(H, SPAN_WARNING("There's nobody nearby to give items to."))
		return
	H.give(pick(valid_mobs))
	return TRUE

/datum/keybinding/human/delay_blink
	hotkey_keys = list("SPACEBAR")
	name = "d_blink"
	full_name = "Delay Blink"
	description = "Spam in order to delay blinking."

/datum/keybinding/human/delay_blink/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	var/obj/item/organ/internal/eyes/h_eyes = H.internal_organs_by_name[BP_EYES]
	h_eyes.delay_blink()
	return TRUE

