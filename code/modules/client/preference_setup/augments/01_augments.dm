/datum/category_group/player_setup_category/augment_preferences
	name = "Augments" // the panel finds this tab's data by name; CharacterSetup.js uses the same key
	sort_order = 5
	category_item_type = /datum/category_item/player_setup_item/augments

// the loadout's augments sorted by body part; the loadout item answers every button and owns the saved gear_list
/datum/category_item/player_setup_item/augments
	name = "Cybernetics"
	sort_order = 1
	/// limbs that can hold an augment, each with its slots and the name the panel shows for them
	var/static/list/limb_slots = list(
		BP_HEAD = list(BP_AUGMENT_HEAD = "Major implant", BP_AUGMENT_EYES = "Eyes", BP_AUGMENT_HEAD_MINOR = "Minor implant"),
		BP_CHEST = list(BP_AUGMENT_CHEST_ACTIVE = "Active implant", BP_AUGMENT_CHEST_ARMOUR = "Lining"),
		BP_R_ARM = list(BP_AUGMENT_R_ARM = "Forearm"),
		BP_L_ARM = list(BP_AUGMENT_L_ARM = "Forearm"),
		BP_R_HAND = list(BP_AUGMENT_R_HAND = "Hand"),
		BP_L_HAND = list(BP_AUGMENT_L_HAND = "Hand"),
		BP_R_LEG = list(BP_AUGMENT_R_LEG = "Leg"),
		BP_L_LEG = list(BP_AUGMENT_L_LEG = "Leg")
	)
	/// limb names for the panel
	var/static/list/limb_names = list(
		BP_HEAD = "head",
		BP_CHEST = "torso",
		BP_R_ARM = "right arm",
		BP_L_ARM = "left arm",
		BP_R_HAND = "right hand",
		BP_L_HAND = "left hand",
		BP_R_LEG = "right leg",
		BP_L_LEG = "left leg"
	)

// "cyborg" for a prosthetic limb, "amputated" for a missing one, null for flesh
/datum/category_item/player_setup_item/augments/proc/get_limb_state(limb)
	var/datum/species/species = preference_species()
	if(!species.has_limbs[limb])
		return "amputated"
	if(istype(species, /datum/species/machine) || istype(species, /datum/species/adherent)) // their limbs are made robotic at spawn
		return "cyborg"
	return pref.organ_data[limb]

// why this augment won't install on the character as it's set up now; null when it will
/datum/category_item/player_setup_item/augments/proc/get_fit_problem(obj/item/organ/internal/augment/augment_type)
	var/slot = initial(augment_type.organ_tag)
	var/fits = initial(augment_type.augment_flags)
	for(var/limb in limb_slots)
		if(!(slot in limb_slots[limb]))
			continue
		switch(get_limb_state(limb))
			if("amputated")
				return "No [limb_names[limb]] to install it in"
			if("cyborg")
				if(!(fits & AUGMENTATION_MECHANIC))
					return "Can't go in a prosthetic [limb_names[limb]]"
			else
				if(!(fits & AUGMENTATION_ORGANIC))
					return "Needs a prosthetic [limb_names[limb]]"
		return

/datum/category_item/player_setup_item/augments/get_setup_data(mob/user)
	var/datum/category_group/loadout_category = category.collection.categories_by_name["Loadout"]
	var/datum/category_item/player_setup_item/loadout/loadout = loadout_category.items_by_name["Loadout"]
	var/list/data = loadout.get_slot_data()
	var/list/gears = pref.gear_list[pref.gear_slot]
	var/list/chosen_jobs = pref.job_medium | pref.job_low
	if(pref.job_high)
		chosen_jobs |= pref.job_high

	var/list/slot_holders = list() // slot; the first pick that fills it, in the order they spawn
	for(var/gear_name in gears)
		var/datum/gear/augment/G = gear_datums[gear_name]
		if(!istype(G))
			continue
		var/obj/item/organ/internal/augment/augment_type = G.get_augment_type(gears[gear_name])
		var/slot = initial(augment_type.organ_tag)
		if(!slot_holders[slot])
			slot_holders[slot] = gear_name

	var/list/augments = list()
	for(var/gear_name in loadout.valid_gear_choices())
		var/datum/gear/augment/G = gear_datums[gear_name]
		if(!istype(G))
			continue
		var/list/entry = loadout.get_gear_entry(G)
		// a selected pick has one type; an unselected one could still become any of its options
		var/list/augment_types = entry["selected"] ? list(G.get_augment_type(gears[gear_name])) : G.get_augment_types()
		var/list/slots = list()
		var/list/shared_with = list()
		var/list/problems = list()
		var/can_fit = FALSE
		for(var/obj/item/organ/internal/augment/augment_type as anything in augment_types)
			var/slot = initial(augment_type.organ_tag)
			slots |= slot
			var/holder = slot_holders[slot]
			if(holder && holder != gear_name)
				shared_with |= holder
			var/problem = get_fit_problem(augment_type)
			if(problem)
				problems |= problem
			else
				can_fit = TRUE
		entry["slots"] = slots
		if(length(shared_with) >= length(slots)) // every side is taken
			entry["shared_with"] = english_list(shared_with)
		if(!can_fit)
			entry["problem"] = jointext(problems, " / ")
		if(length(chosen_jobs) && ("allowed_jobs" in entry) && !length(chosen_jobs & entry["allowed_jobs"]))
			entry["wrong_job"] = TRUE
		augments += list(entry)
	data["augments"] = augments

	var/list/limbs = list()
	for(var/limb in limb_slots)
		var/list/slots = list()
		for(var/slot in limb_slots[limb])
			slots += list(list("tag" = slot, "name" = limb_slots[limb][slot]))
		limbs += list(list(
			"limb" = limb,
			"name" = limb_names[limb],
			"state" = get_limb_state(limb),
			"slots" = slots
		))
	data["limbs"] = limbs
	return data
