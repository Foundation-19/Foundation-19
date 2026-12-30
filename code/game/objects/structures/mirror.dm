/obj/structure/mirror
	name = "mirror"
	desc = "Mirror mirror on the wall, who's the most robust of them all?"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "mirror"
	density = FALSE
	anchored = TRUE
	damage_hitsound = 'sounds/effects/Glasshit.ogg'
	var/broken = FALSE
	var/magic_mirror = FALSE
	var/allow_restricted_races = FALSE
	var/only_joinable_races = FALSE
	var/list/selectable_races = list()

/obj/structure/mirror/Initialize(mapload)
	. = ..()
	set_max_health(200)
	if(icon_state == "mirror_broke" && !broken)
		break_mirror(silent = TRUE)
		set_health(0, skip_death_state_change = TRUE)
	return .

/obj/structure/mirror/attack_hand(mob/user)
	. = ..()
	if(.)
		return TRUE
	if(broken || !Adjacent(user))
		return TRUE
	if(!ishuman(user))
		return TRUE

	var/mob/living/carbon/human/hairdresser = user
	if(magic_mirror)
		return magic_interact(hairdresser)
	return groom_menu(hairdresser)

/obj/structure/mirror/examine(mob/user)
	. = ..()
	if(broken)
		to_chat(user, SPAN_WARNING("It is shattered, though a welder could probably melt it back together."))

/obj/structure/mirror/handle_death_change(new_death_state)
	. = ..()
	if(new_death_state && !broken)
		break_mirror()

/obj/structure/mirror/proc/break_mirror(silent = FALSE)
	if(broken)
		return FALSE
	broken = TRUE
	icon_state = "mirror_broke"
	if(desc == initial(desc))
		desc = "Oh no, seven years of bad luck!"
	if(!silent)
		playsound(src, SFX_SHATTER, 70, TRUE)
	update_icon()
	return TRUE

/obj/structure/mirror/proc/repair_mirror(mob/user)
	if(!broken)
		return FALSE
	broken = FALSE
	icon_state = initial(icon_state)
	desc = initial(desc)
	restore_health(get_max_health())
	update_icon()
	if(user)
		to_chat(user, SPAN_NOTICE("You repair \the [src]."))
	return TRUE

/obj/structure/mirror/attackby(obj/item/I, mob/user)
	if(broken && isWelder(I) && user && user.a_intent != I_HURT)
		var/obj/item/weldingtool/WT = I
		if(!WT.isOn())
			to_chat(user, SPAN_WARNING("\The [WT] needs to be lit before repairing \the [src]."))
			return TRUE
		to_chat(user, SPAN_NOTICE("You begin repairing \the [src]..."))
		if(do_after(user, 2 SECONDS, src, bonus_percentage = 25) && broken && WT.isOn())
			if(WT.remove_fuel(1, user))
				repair_mirror(user)
		return TRUE

	var/was_broken = broken
	. = ..()
	if(!was_broken && broken && isliving(user))
		to_chat(user, SPAN_WARNING("A chill runs down your spine as \the [src] shatters..."))
		user.AddComponent(/datum/component/omen, silent = TRUE)
	return .

/obj/structure/mirror/bullet_act(obj/item/projectile/P, def_zone)
	var/was_broken = broken
	. = ..()
	if(!was_broken && broken && isliving(P?.firer))
		var/mob/living/unlucky_dude = P.firer
		to_chat(unlucky_dude, SPAN_WARNING("A chill runs down your spine as \the [src] shatters..."))
		unlucky_dude.AddComponent(/datum/component/omen, silent = TRUE)
	return .

/obj/structure/mirror/proc/deconstruct(disassembled = TRUE)
	if(!disassembled)
		new /obj/item/material/shard(drop_location())
	return qdel(src)

/obj/structure/mirror/proc/groom_menu(mob/user)
	if(!ishuman(user))
		return TRUE
	var/mob/living/carbon/human/hairdresser = user
	var/choice = tgui_input_list(user, "What would you like to change?", "Grooming", list("Hairstyle", "Facial Hairstyle", "Reset Grooming"))
	if(isnull(choice))
		return TRUE
	if(!Adjacent(user))
		return TRUE

	switch(choice)
		if("Hairstyle")
			var/list/valid_styles = hairdresser.generate_valid_hairstyles()
			var/new_style = tgui_input_list(user, "Select a hairstyle", "Grooming", valid_styles, hairdresser.h_style)
			if(isnull(new_style) || !Adjacent(user))
				return TRUE
			apply_hairstyle(hairdresser, new_style)
		if("Facial Hairstyle")
			var/list/valid_facial = hairdresser.generate_valid_facial_hairstyles()
			var/new_facial = tgui_input_list(user, "Select a facial hairstyle", "Grooming", valid_facial, hairdresser.f_style)
			if(isnull(new_facial) || !Adjacent(user))
				return TRUE
			apply_facial_hairstyle(hairdresser, new_facial)
		if("Reset Grooming")
			reset_grooming(hairdresser)

	add_fingerprint(hairdresser)
	return TRUE

/obj/structure/mirror/proc/apply_hairstyle(mob/living/carbon/human/H, new_style)
	if(!istype(H) || !new_style)
		return FALSE
	var/list/valid_styles = H.generate_valid_hairstyles()
	if(!(new_style in valid_styles))
		return FALSE
	H.change_hair(new_style)
	H.update_hair()
	return H.h_style == new_style

/obj/structure/mirror/proc/apply_facial_hairstyle(mob/living/carbon/human/H, new_style)
	if(!istype(H) || !new_style)
		return FALSE
	var/list/valid_facial = H.generate_valid_facial_hairstyles()
	if(!(new_style in valid_facial))
		return FALSE
	H.change_facial_hair(new_style)
	H.update_hair()
	return H.f_style == new_style

/obj/structure/mirror/proc/reset_grooming(mob/living/carbon/human/H)
	if(!istype(H))
		return FALSE
	H.change_hair("Bald")
	H.change_facial_hair("Shaved")
	H.h_style = "Bald"
	H.f_style = "Shaved"
	H.update_hair()
	return H.h_style == "Bald" && H.f_style == "Shaved"

/obj/structure/mirror/proc/set_hair_color(mob/living/carbon/human/H, new_color)
	if(!istype(H) || !new_color)
		return FALSE
	var/list/color_parts = rgb2num(new_color)
	if(!islist(color_parts) || length(color_parts) < 3)
		return FALSE
	H.change_hair_color(color_parts[1], color_parts[2], color_parts[3])
	H.update_dna()
	return TRUE

/obj/structure/mirror/proc/set_facial_hair_color(mob/living/carbon/human/H, new_color)
	if(!istype(H) || !new_color)
		return FALSE
	var/list/color_parts = rgb2num(new_color)
	if(!islist(color_parts) || length(color_parts) < 3)
		return FALSE
	H.change_facial_hair_color(color_parts[1], color_parts[2], color_parts[3])
	H.update_dna()
	return TRUE

/obj/structure/mirror/proc/set_eye_color(mob/living/carbon/human/H, new_color)
	if(!istype(H) || !new_color)
		return FALSE
	var/list/color_parts = rgb2num(new_color)
	if(!islist(color_parts) || length(color_parts) < 3)
		return FALSE
	H.change_eye_color(color_parts[1], color_parts[2], color_parts[3])
	H.update_dna()
	return TRUE

/obj/structure/mirror/proc/magic_interact(mob/user)
	if(!ishuman(user))
		return TRUE
	var/mob/living/carbon/human/amazed_human = user
	var/list/options = list("name")
	if(length(selectable_races))
		options += "race"
	options += list("gender", "hair", "eyes")

	var/choice = tgui_input_list(user, "Something to change?", "Magical Grooming", options)
	if(isnull(choice))
		return TRUE
	if(!Adjacent(user))
		return TRUE

	switch(choice)
		if("name")
			var/raw_name = tgui_input_text(amazed_human, "Who are we again?", "Name change", amazed_human.name, MAX_NAME_LEN)
			if(!raw_name || !Adjacent(user))
				return TRUE
			var/newname = sanitizeName(raw_name, MAX_NAME_LEN, allow_numbers = TRUE)
			if(!newname)
				return TRUE
			amazed_human.real_name = newname
			amazed_human.name = newname
			if(amazed_human.dna)
				amazed_human.dna.real_name = newname
			if(amazed_human.mind)
				amazed_human.mind.name = newname
			amazed_human.update_dna()

		if("race")
			if(!length(selectable_races))
				return TRUE
			var/default_race = amazed_human.species ? amazed_human.species.name : null
			var/racechoice = tgui_input_list(amazed_human, "What are we again?", "Race change", selectable_races, default_race)
			if(isnull(racechoice) || !Adjacent(user))
				return TRUE
			if(!(racechoice in selectable_races) || !all_species[racechoice])
				return TRUE
			amazed_human.change_species(racechoice)
			amazed_human.update_body()
			amazed_human.update_hair()
			amazed_human.update_dna()

		if("gender")
			if(!(amazed_human.gender in list(MALE, FEMALE)))
				return TRUE
			var/target_gender = (amazed_human.gender == MALE) ? FEMALE : MALE
			if(!(target_gender in amazed_human.species.genders))
				to_chat(amazed_human, SPAN_WARNING("[amazed_human] cannot become that gender."))
				return TRUE
			var/question = (target_gender == FEMALE) ? "Become a Witch?" : "Become a Warlock?"
			if(tgui_alert(amazed_human, question, "Confirmation", list("Yes", "No")) != "Yes")
				return TRUE
			if(!Adjacent(user))
				return TRUE
			amazed_human.change_gender(target_gender)
			to_chat(amazed_human, SPAN_NOTICE(target_gender == FEMALE ? "Man, you feel like a woman!" : "Whoa man, you feel like a man!"))

		if("hair")
			var/hairchoice = tgui_alert(amazed_human, "Hairstyle or hair color?", "Change Hair", list("Style", "Color"))
			if(isnull(hairchoice) || !Adjacent(user))
				return TRUE
			if(hairchoice == "Style")
				return groom_menu(user)
			var/new_hair_color = tgui_input_color(amazed_human, "Choose your hair color", "Hair Color", rgb(amazed_human.r_hair, amazed_human.g_hair, amazed_human.b_hair))
			if(!isnull(new_hair_color) && Adjacent(user))
				set_hair_color(amazed_human, new_hair_color)
			if(amazed_human.gender == MALE)
				var/new_face_color = tgui_input_color(amazed_human, "Choose your facial hair color", "Hair Color", rgb(amazed_human.r_facial, amazed_human.g_facial, amazed_human.b_facial))
				if(!isnull(new_face_color) && Adjacent(user))
					set_facial_hair_color(amazed_human, new_face_color)

		if("eyes")
			var/new_eye_color = tgui_input_color(amazed_human, "Choose your eye color", "Eye Color", rgb(amazed_human.r_eyes, amazed_human.g_eyes, amazed_human.b_eyes))
			if(!isnull(new_eye_color) && Adjacent(user))
				set_eye_color(amazed_human, new_eye_color)

	amazed_human.update_dna()
	return TRUE

/obj/structure/mirror/magic
	name = "magic mirror"
	desc = "Turn and face the strange... face."
	icon_state = "mirror"
	magic_mirror = TRUE

/obj/structure/mirror/magic/Initialize(mapload)
	. = ..()
	if(length(selectable_races))
		return .
	for(var/species_name in all_species)
		var/datum/species/S = all_species[species_name]
		if(!S)
			continue
		if(!allow_restricted_races && (S.spawn_flags & SPECIES_IS_RESTRICTED))
			continue
		if(only_joinable_races && !(S.spawn_flags & SPECIES_CAN_JOIN))
			continue
		selectable_races += S.name
	selectable_races = sortList(selectable_races)
	return .

/obj/structure/mirror/magic/lesser
	only_joinable_races = TRUE

/obj/structure/mirror/magic/badmin
	allow_restricted_races = TRUE
