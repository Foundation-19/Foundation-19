var/global/list/sparring_attack_cache = list()

//Species unarmed attacks
/datum/unarmed_attack
	var/attack_verb = list("attack")	// Empty hand hurt intent verb.
	var/attack_noun = list("fist")
	var/damage = 0						// Extra empty hand attack damage.
	var/attack_sound = SFX_PUNCH
	var/miss_sound = 'sounds/weapons/punchmiss.ogg'
	var/shredding = FALSE // Calls the old attack_alien() behavior on objects/mobs when on harm intent.
	var/sharp = FALSE
	var/edge = FALSE
	var/delay = 0

	var/deal_halloss
	var/sparring_variant_type = /datum/unarmed_attack/light_strike

	var/eye_attack_text
	var/eye_attack_text_victim

	var/attack_name = "fist"
	var/should_attack_log = TRUE

/datum/unarmed_attack/proc/get_damage_type()
	if(deal_halloss)
		return PAIN
	return BRUTE

/datum/unarmed_attack/proc/get_sparring_variant()
	if(sparring_variant_type)
		if(!sparring_attack_cache[sparring_variant_type])
			sparring_attack_cache[sparring_variant_type] = new sparring_variant_type()
		return sparring_attack_cache[sparring_variant_type]

/datum/unarmed_attack/proc/is_usable(mob/living/carbon/human/user, mob/target, zone)
	if(user.restrained())
		return FALSE

	// Check if they have a functioning hand.
	var/obj/item/organ/external/E = user.organs_by_name[BP_L_HAND]
	if(E && !E.is_stump())
		return TRUE

	E = user.organs_by_name[BP_R_HAND]
	if(E && !E.is_stump())
		return TRUE

	return FALSE

/datum/unarmed_attack/proc/get_unarmed_damage()
	return damage

/datum/unarmed_attack/proc/apply_effects(mob/living/carbon/human/user,mob/living/carbon/human/target,attack_damage,zone)

	if(target.stat == DEAD)
		return

	var/stun_chance = rand(0, 100)
	var/armour = target.get_blocked_ratio(zone, BRUTE, damage = attack_damage)

	if(attack_damage >= 5 && armour < 1 && !(target == user) && stun_chance <= attack_damage * 5) // 25% standard chance
		switch(zone) // strong punches can have effects depending on where they hit
			if(BP_HEAD, BP_EYES, BP_MOUTH)
				// Induce blurriness
				target.visible_message(SPAN_DANGER("[target] looks momentarily disoriented."), SPAN_DANGER("You see stars."))
				target.adjust_eye_blur(attack_damage SECONDS)
			if(BP_L_ARM, BP_L_HAND)
				if (target.l_hand)
					// Disarm left hand
					//Urist McAssistant dropped the macguffin with a scream just sounds odd.
					target.visible_message(SPAN_DANGER("\The [target.l_hand] was knocked right out of [target]'s grasp!"), SPAN_DANGER("\The [target.l_hand] was knocked right out of your grasp!"))
					target.drop_l_hand()
			if(BP_R_ARM, BP_R_HAND)
				if (target.r_hand)
					// Disarm right hand
					target.visible_message(SPAN_DANGER("\The [target.r_hand] was knocked right out of [target]'s grasp!"), SPAN_DANGER("\The [target.r_hand] was knocked right out of your grasp!"))
					target.drop_r_hand()
			if(BP_CHEST)
				if(!target.lying)
					var/turf/T = get_step(get_turf(target), get_dir(get_turf(user), get_turf(target)))
					if(!T.density)
						step(target, get_dir(get_turf(user), get_turf(target)))
						if(prob(50))
							target.visible_message(SPAN_DANGER("[target] was sent flying backward!"), SPAN_DANGER("You were sent flying backward!"))
						else
							target.visible_message(SPAN_DANGER("[target] staggers back from the impact!"), SPAN_DANGER("You stagger back from the impact!"))
					if(prob(50))
						target.setDir(GLOB.reverse_dir[target.dir])
					target.apply_effect(attack_damage * 0.4, WEAKEN, armour)
			if(BP_GROIN)
				target.visible_message(SPAN_WARNING("[target] looks like \he is in pain!"), SPAN_WARNING("[(target.gender=="female") ? "Oh god that hurt!" : "Oh no, not your [pick("testicles", "crown jewels", "clockweights", "family jewels", "marbles", "bean bags", "teabags", "sweetmeats", "goolies")]!"]"))
				target.adjust_stutter((attack_damage/5) SECONDS)
				target.apply_effects(agony = attack_damage* 3, blocked = armour)
			if(BP_L_LEG, BP_L_FOOT, BP_R_LEG, BP_R_FOOT)
				if(!target.lying)
					target.visible_message(SPAN_WARNING("[target] gives way slightly."), SPAN_WARNING("You give way slightly."))
					target.apply_effect(attack_damage*3, PAIN, armour)
	else if(attack_damage >= 5 && !(target == user) && (stun_chance + attack_damage * 5 >= 100) && armour < 1) // Chance to get the usual throwdown as well (25% standard chance)
		if(!target.lying)
			var/fall_verb = pick("slump", "fall", "drop")
			target.visible_message(SPAN_DANGER("[target] [fall_verb]s down to the ground!"), SPAN_DANGER("You [fall_verb] down to the ground!"))
		else
			target.visible_message(SPAN_DANGER("[target] has been weakened!"), SPAN_DANGER("You have been weakened!"))
		target.apply_effect(3, WEAKEN, armour * 100)

	var/obj/item/clothing/C = target.get_covering_equipped_item_by_zone(zone)
	if(istype(C) && prob(10))
		C.leave_evidence(user)

// onlookers and the attacker and the target each read their own line~
/datum/unarmed_attack/proc/show_attack_message(mob/living/user, mob/living/target, others_text, user_text, target_text)
	if(user == target)
		var/self_verb = pick(attack_verb)
		user.visible_message(SPAN_DANGER("[user] [self_verb] [user.p_themself()]!"), SPAN_DANGER("You [self_verb] yourself!"))
		return
	user.visible_message(SPAN_DANGER(others_text), SPAN_DANGER(user_text), exclude_mobs = list(target))
	target.show_message(SPAN_DANGER(target_text), VISIBLE_MESSAGE)

/datum/unarmed_attack/proc/show_attack(mob/living/carbon/human/user, mob/living/carbon/human/target, zone, attack_damage)
	var/obj/item/organ/external/affecting = target.get_organ(zone)
	var/used_verb = pick(attack_verb)
	show_attack_message(user, target, "[user] [used_verb] [target] in the [affecting.name]!", "You [used_verb] [target] in the [affecting.name]!", "[user] [used_verb] you in the [affecting.name]!")
	playsound(user.loc, attack_sound, 25, 1, -1)

/datum/unarmed_attack/proc/handle_eye_attack(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name[BP_EYES]
	if(eyes)
		eyes.take_internal_damage(rand(3,4), 1)
		user.visible_message(
			SPAN_DANGER("[user] presses \his [eye_attack_text] into [target]'s [eyes.name]!"),
			SPAN_DANGER("You press your [eye_attack_text] into [target]'s [eyes.name]!"),
			exclude_mobs = target == user ? null : list(target)
		)
		var/eye_pain = eyes.can_feel_pain()
		to_chat(target, SPAN_DANGER("You experience[(eye_pain) ? "" : " immense pain as you feel" ] [eye_attack_text_victim] being pressed into your [eyes.name][(eye_pain)? "." : "!"]"))
		return
	user.visible_message(
		SPAN_DANGER("[user] attempts to press \his [eye_attack_text] into [target]'s eyes, but they don't have any!"),
		SPAN_DANGER("You attempt to press your [eye_attack_text] into [target]'s eyes, but they don't have any!"),
		exclude_mobs = target == user ? null : list(target)
	)
	if(target != user)
		target.show_message(SPAN_DANGER("[user] attempts to press \his [eye_attack_text] into your eyes, but you don't have any!"), VISIBLE_MESSAGE)

/datum/unarmed_attack/proc/damage_flags()
	return (src.sharp? DAM_SHARP : 0)|(src.edge? DAM_EDGE : 0)

/datum/unarmed_attack/bite
	attack_verb = list("bit")
	attack_sound = 'sounds/weapons/bite.ogg'
	damage = 0
	attack_name = "bite"

/datum/unarmed_attack/bite/sharp
	attack_verb = list("bit", "chomped")
	sharp = TRUE
	edge = TRUE

/datum/unarmed_attack/bite/is_usable(mob/living/carbon/human/user, mob/living/carbon/human/target, zone)

	if(istype(user.wear_mask, /obj/item/clothing/mask))
		return FALSE
	for(var/obj/item/clothing/C in list(user.wear_mask, user.head, user.wear_suit))
		if(C && (C.body_parts_covered & FACE) && (C.item_flags & ITEM_FLAG_THICKMATERIAL))
			return FALSE //prevent biting through a space helmet or similar
	if (user == target && (zone == BP_HEAD || zone == BP_EYES || zone == BP_MOUTH))
		return FALSE //how do you bite yourself in the head?
	return TRUE

/datum/unarmed_attack/punch
	attack_verb = list("punched")
	attack_noun = list("fist")
	eye_attack_text = "fingers"
	eye_attack_text_victim = "digits"
	damage = 0
	attack_name = "punch"

/datum/unarmed_attack/punch/show_attack(mob/living/carbon/human/user, mob/living/carbon/human/target, zone, attack_damage)
	var/obj/item/organ/external/affecting = target.get_organ(zone)
	var/organ = affecting.name

	attack_damage = Clamp(attack_damage, 1, 5) // We expect damage input of 1 to 5 for this proc. But we leave this check juuust in case.
	playsound(user.loc, attack_sound, 25, 1, -1)

	var/used_verb = pick(attack_verb)
	var/used_noun = pick(attack_noun)

	if(target == user)
		user.visible_message(SPAN_DANGER("[user] [used_verb] [user.p_themself()] in the [organ]!"), SPAN_DANGER("You [used_verb] yourself in the [organ]!"))
		return FALSE

	if(!target.lying)
		switch(zone)
			if(BP_HEAD, BP_MOUTH, BP_EYES)
				// ----- HEAD ----- //
				switch(attack_damage)
					if(1 to 2)
						show_attack_message(user, target, "[user] slapped [target] across [target.p_their()] cheek!", "You slapped [target] across [target.p_their()] cheek!", "[user] slapped you across your cheek!")
					if(3 to 4)
						switch(pick(80;1, 20;2, 50;3))
							if(1)
								show_attack_message(user, target, "[user] [used_verb] [target] in the head!", "You [used_verb] [target] in the head!", "[user] [used_verb] you in the head!")
							if(2)
								var/how = pick("", " with a closed fist")
								show_attack_message(user, target, "[user] struck [target] in the head[how]!", "You struck [target] in the head[how]!", "[user] struck you in the head[how]!")
							if(3)
								show_attack_message(user, target, "[user] threw a hook against [target]'s head!", "You threw a hook against [target]'s head!", "[user] threw a hook against your head!")
					if(5)
						if(prob(10))
							show_attack_message(user, target, "[user] gave [target] a solid slap across [target.p_their()] face!", "You gave [target] a solid slap across [target.p_their()] face!", "[user] gave you a solid slap across your face!")
						else
							var/hit_part = pick("[organ]", "face", "jaw")
							show_attack_message(user, target, "[user] smashed [user.p_their()] [used_noun] into [target]'s [hit_part]!", "You smashed your [used_noun] into [target]'s [hit_part]!", "[user] smashed [user.p_their()] [used_noun] into your [hit_part]!")
			else
				// ----- BODY ----- //
				switch(attack_damage)
					if(1 to 2)
						show_attack_message(user, target, "[user] threw a glancing punch at [target]'s [organ]!", "You threw a glancing punch at [target]'s [organ]!", "[user] threw a glancing punch at your [organ]!")
					if(1 to 4)
						show_attack_message(user, target, "[user] [used_verb] [target] in [target.p_their()] [organ]!", "You [used_verb] [target] in [target.p_their()] [organ]!", "[user] [used_verb] you in your [organ]!")
					if(5)
						show_attack_message(user, target, "[user] smashed [user.p_their()] [used_noun] into [target]'s [organ]!", "You smashed your [used_noun] into [target]'s [organ]!", "[user] smashed [user.p_their()] [used_noun] into your [organ]!")
	else //why do we have a separate set of verbs for lying targets?
		var/downed_verb = pick("punched", "threw a punch at", "struck", "slammed")
		if(downed_verb == "slammed")
			show_attack_message(user, target, "[user] slammed [user.p_their()] [used_noun] into [target]'s [organ]!", "You slammed your [used_noun] into [target]'s [organ]!", "[user] slammed [user.p_their()] [used_noun] into your [organ]!")
		else
			show_attack_message(user, target, "[user] [downed_verb] [target]'s [organ]!", "You [downed_verb] [target]'s [organ]!", "[user] [downed_verb] your [organ]!")

/datum/unarmed_attack/kick
	attack_verb = list("kicked", "kicked", "kicked", "kneed")
	attack_noun = list("kick", "kick", "kick", "knee strike")
	attack_sound = SFX_SWING_HIT
	damage = 0
	attack_name = "kick"

/datum/unarmed_attack/kick/is_usable(mob/living/carbon/human/user, mob/living/carbon/human/target, zone)
	if(!(zone in list(BP_L_LEG, BP_R_LEG, BP_L_FOOT, BP_R_FOOT, BP_GROIN)))
		return FALSE

	var/obj/item/organ/external/E = user.organs_by_name[BP_L_FOOT]
	if(E && !E.is_stump())
		return TRUE

	E = user.organs_by_name[BP_R_FOOT]
	if(E && !E.is_stump())
		return TRUE

	return TRUE

/datum/unarmed_attack/kick/get_unarmed_damage(mob/living/carbon/human/user)
	var/obj/item/clothing/shoes = user.shoes
	if(!istype(shoes))
		return damage
	return damage + (shoes ? shoes.force : 0)

/datum/unarmed_attack/kick/show_attack(mob/living/carbon/human/user, mob/living/carbon/human/target, zone, attack_damage)
	var/obj/item/organ/external/affecting = target.get_organ(zone)
	var/organ = affecting.name

	attack_damage = Clamp(attack_damage, 1, 5)
	playsound(user.loc, attack_sound, 25, 1, -1)

	var/used_verb = pick(attack_verb)
	var/used_noun = pick(attack_noun)
	switch(attack_damage)
		if(1 to 2) //it's not that they're kicking lightly, it's that the kick didn't quite connect
			show_attack_message(user, target, "[user] threw [target] a glancing [used_noun] to the [organ]!", "You threw [target] a glancing [used_noun] to the [organ]!", "[user] threw you a glancing [used_noun] to the [organ]!")
		if(3 to 4)
			show_attack_message(user, target, "[user] [used_verb] [target] in [target.p_their()] [organ]!", "You [used_verb] [target] in [target.p_their()] [organ]!", "[user] [used_verb] you in your [organ]!")
		if(5)
			show_attack_message(user, target, "[user] landed a strong [used_noun] against [target]'s [organ]!", "You landed a strong [used_noun] against [target]'s [organ]!", "[user] landed a strong [used_noun] against your [organ]!")

/datum/unarmed_attack/stomp
	attack_verb = list("stomped on")
	attack_noun = list("stomp")
	attack_sound = SFX_SWING_HIT
	damage = 0
	attack_name = "stomp"

/datum/unarmed_attack/stomp/is_usable(mob/living/carbon/human/user, mob/living/carbon/human/target, zone)
	if(!istype(target))
		return FALSE

	if (!user.lying && (target.lying || (zone in list(BP_L_FOOT, BP_R_FOOT))))
		if(target.grabbed_by == user && target.lying)
			return FALSE
		var/obj/item/organ/external/E = user.organs_by_name[BP_L_FOOT]
		if(E && !E.is_stump())
			return TRUE

		E = user.organs_by_name[BP_R_FOOT]
		if(E && !E.is_stump())
			return TRUE

		return FALSE

/datum/unarmed_attack/stomp/get_unarmed_damage(mob/living/carbon/human/user)
	var/obj/item/clothing/shoes = user.shoes
	return damage + (shoes ? shoes.force : 0)

/datum/unarmed_attack/stomp/show_attack(mob/living/carbon/human/user, mob/living/carbon/human/target, zone, attack_damage)
	var/obj/item/organ/external/affecting = target.get_organ(zone)
	var/organ = affecting.name
	var/obj/item/clothing/shoes = user.shoes

	attack_damage = Clamp(attack_damage, 1, 5)
	playsound(user.loc, attack_sound, 25, 1, -1)

	var/shoe_text = shoes ? copytext(shoes.name, 1, -1) : "foot"
	switch(attack_damage)
		if(1 to 4)
			if(prob(50))
				var/with_shoe = prob(50)
				show_attack_message(user, target, "[user] stomped on [target]'s [organ][with_shoe ? " with [user.p_their()] [shoe_text]" : ""]!", "You stomped on [target]'s [organ][with_shoe ? " with your [shoe_text]" : ""]!", "[user] stomped on your [organ][with_shoe ? " with [user.p_their()] [shoe_text]" : ""]!")
			else
				show_attack_message(user, target, "[user] stomped [user.p_their()] [shoe_text] down onto [target]'s [organ]!", "You stomped your [shoe_text] down onto [target]'s [organ]!", "[user] stomped [user.p_their()] [shoe_text] down onto your [organ]!")
		if(5)
			if(prob(50))
				var/with_shoe = prob(50)
				show_attack_message(user, target, "[user] stomped down hard onto [target]'s [organ][with_shoe ? " with [user.p_their()] [shoe_text]" : ""]!", "You stomped down hard onto [target]'s [organ][with_shoe ? " with your [shoe_text]" : ""]!", "[user] stomped down hard onto your [organ][with_shoe ? " with [user.p_their()] [shoe_text]" : ""]!")
			else
				show_attack_message(user, target, "[user] slammed [user.p_their()] [shoe_text] down onto [target]'s [organ]!", "You slammed your [shoe_text] down onto [target]'s [organ]!", "[user] slammed [user.p_their()] [shoe_text] down onto your [organ]!")

/datum/unarmed_attack/light_strike
	deal_halloss = 3
	attack_noun = list("tap","light strike")
	attack_verb = list("tapped", "lightly struck")
	damage = 0
	sharp = TRUE
	edge = TRUE
	attack_name = "light hit"
	should_attack_log = FALSE
