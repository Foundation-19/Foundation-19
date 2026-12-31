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
					target.visible_message(SPAN_DANGER("\The [target.l_hand] was knocked right out of [target]'s grasp!"))
					target.drop_l_hand()
			if(BP_R_ARM, BP_R_HAND)
				if (target.r_hand)
					// Disarm right hand
					target.visible_message(SPAN_DANGER("\The [target.r_hand] was knocked right out of [target]'s grasp!"))
					target.drop_r_hand()
			if(BP_CHEST)
				if(!target.lying)
					var/turf/T = get_step(get_turf(target), get_dir(get_turf(user), get_turf(target)))
					if(!T.density)
						step(target, get_dir(get_turf(user), get_turf(target)))
						target.visible_message(SPAN_DANGER("[pick("[target] was sent flying backward!", "[target] staggers back from the impact!")]"))
					if(prob(50))
						target.setDir(GLOB.reverse_dir[target.dir])
					target.apply_effect(attack_damage * 0.4, WEAKEN, armour)
			if(BP_GROIN)
				target.visible_message(SPAN_WARNING("[target] looks like \he is in pain!"), SPAN_WARNING("[(target.gender=="female") ? "Oh god that hurt!" : "Oh no, not your[pick("testicles", "crown jewels", "clockweights", "family jewels", "marbles", "bean bags", "teabags", "sweetmeats", "goolies")]!"]"))
				target.adjust_stutter((attack_damage/5) SECONDS)
				target.apply_effects(agony = attack_damage* 3, blocked = armour)
			if(BP_L_LEG, BP_L_FOOT, BP_R_LEG, BP_R_FOOT)
				if(!target.lying)
					target.visible_message(SPAN_WARNING("[target] gives way slightly."))
					target.apply_effect(attack_damage*3, PAIN, armour)
	else if(attack_damage >= 5 && !(target == user) && (stun_chance + attack_damage * 5 >= 100) && armour < 1) // Chance to get the usual throwdown as well (25% standard chance)
		if(!target.lying)
			target.visible_message(SPAN_DANGER("[target] [pick("slumps", "falls", "drops")] down to the ground!"))
		else
			target.visible_message(SPAN_DANGER("[target] has been weakened!"))
		target.apply_effect(3, WEAKEN, armour * 100)

	var/obj/item/clothing/C = target.get_covering_equipped_item_by_zone(zone)
	if(istype(C) && prob(10))
		C.leave_evidence(user)

/datum/unarmed_attack/proc/show_attack(mob/living/carbon/human/user, mob/living/carbon/human/target, zone, attack_damage)
	var/obj/item/organ/external/affecting = target.get_organ(zone)
	user.visible_message(SPAN_WARNING("[user] [pick(attack_verb)] [target] in the [affecting.name]!"))
	playsound(user.loc, attack_sound, 25, 1, -1)

/datum/unarmed_attack/proc/handle_eye_attack(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/organ/internal/eyes/eyes = target.internal_organs_by_name[BP_EYES]
	if(eyes)
		eyes.take_internal_damage(rand(3,4), 1)
		user.visible_message(SPAN_DANGER("[user] presses \his [eye_attack_text] into [target]'s [eyes.name]!"))
		var/eye_pain = eyes.can_feel_pain()
		to_chat(target, SPAN_DANGER("You experience[(eye_pain) ? "" : " immense pain as you feel" ] [eye_attack_text_victim] being pressed into your [eyes.name][(eye_pain)? "." : "!"]"))
		return
	user.visible_message(SPAN_DANGER("[user] attempts to press \his [eye_attack_text] into [target]'s eyes, but they don't have any!"))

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

	if(target == user)
		user.visible_message(SPAN_DANGER("[user] [pick(attack_verb)] \himself in the [organ]!"))
		return FALSE

	if(!target.lying)
		switch(zone)
			if(BP_HEAD, BP_MOUTH, BP_EYES)
				// ----- HEAD ----- //
				switch(attack_damage)
					if(1 to 2)
						user.visible_message(SPAN_DANGER("[user] slapped [target] across \his cheek!"))
					if(3 to 4)
						user.visible_message(pick(
							80; SPAN_DANGER("[user] [pick(attack_verb)] [target] in the head!"),
							20; SPAN_DANGER("[user] struck [target] in the head[pick("", " with a closed fist")]!"),
							50; SPAN_DANGER("[user] threw a hook against [target]'s head!")
							))
					if(5)
						user.visible_message(pick(
							10; SPAN_DANGER("[user] gave [target] a solid slap across \his face!"),
							90; SPAN_DANGER("[user] smashed \his [pick(attack_noun)] into [target]'s [pick("[organ]", "face", "jaw")]!")
							))
			else
				// ----- BODY ----- //
				switch(attack_damage)
					if(1 to 2)	user.visible_message(SPAN_DANGER("[user] threw a glancing punch at [target]'s [organ]!"))
					if(1 to 4)	user.visible_message(SPAN_DANGER("[user] [pick(attack_verb)] [target] in \his [organ]!"))
					if(5)		user.visible_message(SPAN_DANGER("[user] smashed \his [pick(attack_noun)] into [target]'s [organ]!"))
	else
		user.visible_message(SPAN_DANGER("[user] [pick("punched", "threw a punch at", "struck", "slammed their [pick(attack_noun)] into")] [target]'s [organ]!")) //why do we have a separate set of verbs for lying targets?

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

	switch(attack_damage)
		if(1 to 2)	user.visible_message(SPAN_DANGER("[user] threw [target] a glancing [pick(attack_noun)] to the [organ]!")) //it's not that they're kicking lightly, it's that the kick didn't quite connect
		if(3 to 4)	user.visible_message(SPAN_DANGER("[user] [pick(attack_verb)] [target] in \his [organ]!"))
		if(5)		user.visible_message(SPAN_DANGER("[user] landed a strong [pick(attack_noun)] against [target]'s [organ]!"))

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
			user.visible_message(pick(
				SPAN_DANGER("[user] stomped on [target]'s [organ][pick("", "with their [shoe_text]")]!"),
				SPAN_DANGER("[user] stomped \his [shoe_text] down onto [target]'s [organ]!")))
		if(5)
			user.visible_message(pick(
				SPAN_DANGER("[user] stomped down hard onto [target]'s [organ][pick("", "with their [shoe_text]")]!"),
				SPAN_DANGER("[user] slammed \his [shoe_text] down onto [target]'s [organ]!")))

/datum/unarmed_attack/light_strike
	deal_halloss = 3
	attack_noun = list("tap","light strike")
	attack_verb = list("tapped", "lightly struck")
	damage = 0
	sharp = TRUE
	edge = TRUE
	attack_name = "light hit"
	should_attack_log = FALSE

#define KICK_STAMINA_COST 10

// tiles a kicked item flies by w_class, tiny to huge; a light kick of 0.2, 0.5, 1.35, 2.5 and 7.5 kg sliding to a stop
var/global/list/kick_distances = list(7, 6, 3, 2, 1)

// what the middle mouse button kicks; anything that can't be kicked costs nothing. TRUE if the kick was spent
/atom/proc/kick_act(mob/living/carbon/human/kicker)
	return FALSE

/mob/living/carbon/human/middle_click_action(atom/target)
	if(!get_kick_attack())
		return ..()
	kick(target)

// a species without a kick stomps instead. null if it has neither
/mob/living/carbon/human/proc/get_kick_attack()
	return (locate(/datum/unarmed_attack/kick) in species.unarmed_attacks) || (locate(/datum/unarmed_attack/stomp) in species.unarmed_attacks)

/mob/living/carbon/human/proc/kick(atom/target)
	if(target == src || !(ishuman(target) || isitem(target)) || !target.Adjacent(src) || !can_kick())
		return
	face_atom(target)
	if(!target.kick_act(src))
		return
	setClickCooldown(CLICK_CD_ATTACK * 2)
	adjust_stamina(-KICK_STAMINA_COST)

/mob/living/carbon/human/proc/can_kick()
	if(GAME_STATE < RUNLEVEL_GAME || !canClick() || !isturf(loc))
		return FALSE
	if(incapacitated(INCAPACITATION_DISRUPTED|INCAPACITATION_BUCKLED_PARTIALLY|INCAPACITATION_BUCKLED_FULLY) || length(pinned))
		return FALSE
	if(istype(wear_suit, /obj/item/clothing/suit/straight_jacket))
		return FALSE
	for(var/leg_tag in list(BP_L_LEG, BP_R_LEG))
		var/obj/item/organ/external/leg = organs_by_name[leg_tag]
		if(!leg || !leg.is_usable() || leg.is_broken())
			to_chat(src, SPAN_WARNING("You need two working legs to kick!"))
			return FALSE
	if(get_stamina() < KICK_STAMINA_COST)
		to_chat(src, SPAN_WARNING("You are too tired to kick!"))
		return FALSE
	return TRUE

// drops the kicker on the floor
/mob/living/carbon/human/proc/fall_from_kick(atom/target)
	visible_message(SPAN_WARNING("\The [src] loses \his balance trying to kick \the [target]!"), SPAN_WARNING("You lose your balance!"))
	Weaken(1)

/obj/item/kick_act(mob/living/carbon/human/kicker)
	if(anchored || throwing || !isturf(loc))
		return FALSE
	if(w_class > length(kick_distances))
		to_chat(kicker, SPAN_WARNING("\The [src] won't budge!"))
		return FALSE
	if(kicker.handcuffed && !kicker.lying && prob(50))
		kicker.fall_from_kick(src)
		return TRUE
	kicker.do_attack_animation(src)
	kicker.visible_message(SPAN_NOTICE("\The [kicker] kicks \the [src]."), SPAN_NOTICE("You kick \the [src]."))
	playsound(src, 'sounds/weapons/punchmiss.ogg', 25, TRUE, -1)
	// an item on the kicker's own tile flies the way they face
	var/distance = kick_distances[max(w_class, ITEM_SIZE_TINY)]
	throw_at(get_ranged_target_turf(src, get_dir(kicker, src) || kicker.dir, distance), distance, throw_speed, kicker)
	return TRUE

/mob/living/carbon/human/kick_act(mob/living/carbon/human/kicker)
	if(kicker.a_intent == I_HELP)
		to_chat(kicker, SPAN_WARNING("You're not trying to hurt \the [src]."))
		return FALSE
	if(HAS_TRAIT(kicker, TRAIT_PACIFISM))
		to_chat(kicker, SPAN_WARNING("You don't want to harm other living beings!"))
		return FALSE

	var/datum/unarmed_attack/attack = kicker.get_kick_attack()
	var/hit_zone = kicker.zone_sel.selecting
	if(lying && !kicker.lying)
		attack = (locate(/datum/unarmed_attack/stomp) in kicker.species.unarmed_attacks) || attack
	else if(!(hit_zone in list(BP_GROIN, BP_L_LEG, BP_R_LEG, BP_L_FOOT, BP_R_FOOT)))
		hit_zone = pick(BP_L_LEG, BP_R_LEG) // nobody kicks a standing person in the head
	if(kicker.pulling_punches)
		attack = attack.get_sparring_variant() || attack

	var/obj/item/organ/external/affecting = get_organ(hit_zone)
	if(!affecting || affecting.is_stump())
		to_chat(kicker, SPAN_DANGER("They are missing that limb!"))
		return FALSE

	remove_cloaking_source(species)
	if(kicker.handcuffed && !kicker.lying && prob(50))
		kicker.fall_from_kick(src)
		return TRUE
	kicker.do_attack_animation(src)
	if(check_shields(0, null, kicker, hit_zone, "\the [kicker]'s kick"))
		return TRUE

	// same odds as a punch; someone held, helpless or off guard takes the full blow
	var/kick_damage = rand(1, 5)
	var/attack_result = "hit"
	if(a_intent == I_HELP || length(grabbed_by) || !MayMove() || (kicker.species.species_flags & SPECIES_FLAG_NO_BLOCK))
		kick_damage = 5
	else if((a_intent in list(I_HURT, I_GRAB)) && prob(20))
		attack_result = "blocked"
		visible_message(SPAN_DANGER("\The [kicker]'s kick at \the [src]'s [affecting.name] was blocked!"))
	else if(prob(15))
		attack_result = "missed"
		visible_message(SPAN_DANGER("\The [kicker] tried to kick \the [src] in the [affecting.name], but missed!"))
		if(!kicker.lying && kicker.skill_fail_prob(SKILL_COMBAT, 40, SKILL_EXPERIENCED))
			kicker.fall_from_kick(src)

	if(attack.should_attack_log)
		admin_attack_log(kicker, src, "Kicked their victim ([attack_result]).", "Was kicked ([attack_result]).", "kicked ([attack_result])")
	if(attack_result != "hit")
		playsound(src, attack.miss_sound, 25, TRUE, -1)
		return TRUE

	attack.show_attack(kicker, src, hit_zone, kick_damage)
	attack.apply_effects(kicker, src, kick_damage, hit_zone)
	apply_damage(max(1, kick_damage + attack.get_unarmed_damage(kicker)) * kicker.damage_multiplier, attack.get_damage_type(), hit_zone, damage_flags = attack.damage_flags())
	ai_react_to_attack(kicker)
	return TRUE

#undef KICK_STAMINA_COST
