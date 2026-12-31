/obj/item/grab/normal
	type_name = GRAB_NORMAL
	start_grab_name = NORM_PASSIVE

/obj/item/grab/normal/init()
	if(!(. = ..()))
		return
	var/obj/O = get_targeted_organ()
	if(affecting != assailant)
		assailant.visible_message(
			SPAN_WARNING("[assailant] has grabbed [affecting]'s [O.name]!"),
			SPAN_WARNING("You have grabbed [affecting]'s [O.name]!"),
			exclude_mobs = list(affecting)
		)
		affecting.show_message(SPAN_WARNING("[assailant] has grabbed your [O.name]!"), VISIBLE_MESSAGE)
	else
		assailant.visible_message(
			SPAN_NOTICE("[assailant] has grabbed [assailant.p_their()] [O.name]!"),
			SPAN_NOTICE("You have grabbed your [O.name]!")
		)

	if(!(affecting.a_intent == I_HELP))
		upgrade(TRUE)

/datum/grab/normal
	type_name = GRAB_NORMAL

	var/drop_headbutt = 1

	icon = 'icons/mob/screen1.dmi'

	help_action = "inspect"
	disarm_action = "pin"
	grab_action = "jointlock"
	harm_action = "dislocate"

/datum/grab/normal/on_hit_help(obj/item/grab/normal/G)
	var/obj/item/organ/external/O = G.get_targeted_organ()
	if(O)
		return O.inspect(G.assailant)

/datum/grab/normal/on_hit_disarm(obj/item/grab/G)
	var/mob/living/carbon/human/affecting = G.affecting
	var/mob/living/carbon/human/assailant = G.assailant

	if(!G.attacking && !affecting.lying)

		if(assailant == affecting)
			assailant.visible_message(
				SPAN_NOTICE("[assailant] is trying to pin [assailant.p_themself()] to the ground!"),
				SPAN_NOTICE("You are trying to pin yourself to the ground!")
			)
		else
			assailant.visible_message(
				SPAN_NOTICE("[assailant] is trying to pin [affecting] to the ground!"),
				SPAN_NOTICE("You are trying to pin [affecting] to the ground!"),
				exclude_mobs = list(affecting)
			)
			affecting.show_message(SPAN_NOTICE("[assailant] is trying to pin you to the ground!"), VISIBLE_MESSAGE)
		G.attacking = 1

		if(do_after(assailant, action_cooldown - 1, affecting))
			G.attacking = 0
			G.action_used()
			affecting.Weaken(2)
			if(assailant == affecting)
				assailant.visible_message(
					SPAN_NOTICE("[assailant] pins [assailant.p_themself()] to the ground!"),
					SPAN_NOTICE("You pin yourself to the ground!")
				)
			else
				assailant.visible_message(
					SPAN_NOTICE("[assailant] pins [affecting] to the ground!"),
					SPAN_NOTICE("You pin [affecting] to the ground!"),
					exclude_mobs = list(affecting)
				)
				affecting.show_message(SPAN_NOTICE("[assailant] pins you to the ground!"), VISIBLE_MESSAGE)

			return TRUE
		else
			if(assailant == affecting)
				assailant.visible_message(
					SPAN_NOTICE("[assailant] fails to pin [assailant.p_themself()] to the ground."),
					SPAN_NOTICE("You fail to pin yourself to the ground.")
				)
			else
				assailant.visible_message(
					SPAN_NOTICE("[assailant] fails to pin [affecting] to the ground."),
					SPAN_NOTICE("You fail to pin [affecting] to the ground."),
					exclude_mobs = list(affecting)
				)
				affecting.show_message(SPAN_NOTICE("[assailant] fails to pin you to the ground."), VISIBLE_MESSAGE)
			G.attacking = 0
			return 0
	else
		return 0


/datum/grab/normal/on_hit_grab(obj/item/grab/G)
	var/obj/item/organ/external/O = G.get_targeted_organ()
	var/mob/living/carbon/human/assailant = G.assailant
	var/mob/living/carbon/human/affecting = G.affecting

	if(!assailant.skill_check(SKILL_COMBAT, SKILL_TRAINED))
		return

	if(!O)
		to_chat(assailant, SPAN_WARNING("[affecting] is missing that body part!"))
		return 0

	var/twist_verb = pick("bend", "twist")
	if(assailant == affecting)
		assailant.visible_message(
			SPAN_DANGER("[assailant] begins to [twist_verb] [assailant.p_their()] [O.name] into a jointlock!"),
			SPAN_DANGER("You begin to [twist_verb] your [O.name] into a jointlock!")
		)
	else
		assailant.visible_message(
			SPAN_DANGER("[assailant] begins to [twist_verb] [affecting]'s [O.name] into a jointlock!"),
			SPAN_DANGER("You begin to [twist_verb] [affecting]'s [O.name] into a jointlock!"),
			exclude_mobs = list(affecting)
		)
		affecting.show_message(SPAN_DANGER("[assailant] begins to [twist_verb] your [O.name] into a jointlock!"), VISIBLE_MESSAGE)
	G.attacking = 1

	if(do_after(assailant, action_cooldown - 1, affecting))
		if (!G.has_hold_on_organ(O))
			to_chat(assailant, SPAN_WARNING("You must keep a hold on your target to jointlock!"))
			return


		G.attacking = 0
		G.action_used()
		O.jointlock(assailant)
		if(assailant == affecting)
			assailant.visible_message(SPAN_DANGER("[assailant]'s [O.name] is twisted!"), SPAN_DANGER("You twist your own [O.name]!"))
		else
			assailant.visible_message(
				SPAN_DANGER("[affecting]'s [O.name] is twisted!"),
				SPAN_DANGER("You twist [affecting]'s [O.name]!"),
				exclude_mobs = list(affecting)
			)
			affecting.show_message(SPAN_DANGER("Your [O.name] is twisted!"), VISIBLE_MESSAGE)
		playsound(assailant.loc, 'sounds/weapons/thudswoosh.ogg', 50, 1, -1)
		return TRUE

	else

		if(assailant == affecting)
			assailant.visible_message(
				SPAN_NOTICE("[assailant] fails to jointlock [assailant.p_their()] [O.name]."),
				SPAN_NOTICE("You fail to jointlock your [O.name].")
			)
		else
			assailant.visible_message(
				SPAN_NOTICE("[assailant] fails to jointlock [affecting]'s [O.name]."),
				SPAN_NOTICE("You fail to jointlock [affecting]'s [O.name]."),
				exclude_mobs = list(affecting)
			)
			affecting.show_message(SPAN_NOTICE("[assailant] fails to jointlock your [O.name]."), VISIBLE_MESSAGE)
		G.attacking = 0
		return 0


/datum/grab/normal/on_hit_harm(obj/item/grab/G)
	var/obj/item/organ/external/O = G.get_targeted_organ()
	var/mob/living/carbon/human/assailant = G.assailant
	var/mob/living/carbon/human/affecting = G.affecting

	if(!assailant.skill_check(SKILL_COMBAT, SKILL_TRAINED))
		return

	if(!O)
		to_chat(assailant, SPAN_WARNING("[affecting] is missing that body part!"))
		return 0

	if(!O.dislocated)

		if(assailant == affecting)
			assailant.visible_message(
				SPAN_WARNING("[assailant] begins to dislocate [assailant.p_their()] [O.joint]!"),
				SPAN_WARNING("You begin to dislocate your [O.joint]!")
			)
		else
			assailant.visible_message(
				SPAN_WARNING("[assailant] begins to dislocate [affecting]'s [O.joint]!"),
				SPAN_WARNING("You begin to dislocate [affecting]'s [O.joint]!"),
				exclude_mobs = list(affecting)
			)
			affecting.show_message(SPAN_WARNING("[assailant] begins to dislocate your [O.joint]!"), VISIBLE_MESSAGE)
		G.attacking = 1

		if(do_after(assailant, action_cooldown - 1, affecting))

			if (!G.has_hold_on_organ(O))
				to_chat(assailant, SPAN_WARNING("You must keep a hold on your target to dislocate!"))
				return

			G.attacking = 0
			G.action_used()
			O.dislocate(1)
			var/joint_result = pick("gives way", "caves in", "crumbles", "collapses")
			if(assailant == affecting)
				assailant.visible_message(
					SPAN_DANGER("[assailant]'s [O.joint] [joint_result]!"),
					SPAN_DANGER("Your [O.joint] [joint_result]!")
				)
			else
				assailant.visible_message(
					SPAN_DANGER("[affecting]'s [O.joint] [joint_result]!"),
					SPAN_DANGER("[affecting]'s [O.joint] [joint_result]!"),
					exclude_mobs = list(affecting)
				)
				affecting.show_message(SPAN_DANGER("Your [O.joint] [joint_result]!"), VISIBLE_MESSAGE)
			playsound(assailant.loc, 'sounds/weapons/thudswoosh.ogg', 50, 1, -1)
			return TRUE

		else

			if(assailant == affecting)
				assailant.visible_message(
					SPAN_NOTICE("[assailant] fails to dislocate [assailant.p_their()] [O.joint]."),
					SPAN_NOTICE("You fail to dislocate your [O.joint].")
				)
			else
				assailant.visible_message(
					SPAN_NOTICE("[assailant] fails to dislocate [affecting]'s [O.joint]."),
					SPAN_NOTICE("You fail to dislocate [affecting]'s [O.joint]."),
					exclude_mobs = list(affecting)
				)
				affecting.show_message(SPAN_NOTICE("[assailant] fails to dislocate your [O.joint]."), VISIBLE_MESSAGE)
			G.attacking = 0
			return 0

	else if (O.dislocated > 0)
		to_chat(assailant, SPAN_WARNING("[affecting]'s [O.joint] is already dislocated!"))
		return 0
	else
		to_chat(assailant, SPAN_WARNING("You can't dislocate [affecting]'s [O.joint]!"))
		return 0

/datum/grab/normal/resolve_openhand_attack(obj/item/grab/G)
	if(G.assailant.a_intent != I_HELP)
		if(G.assailant.zone_sel.selecting == BP_HEAD)
			if(headbutt(G))
				if(drop_headbutt)
					let_go()
				return TRUE
		else if(G.assailant.zone_sel.selecting == BP_EYES)
			if(attack_eye(G))
				return TRUE
	return 0

/datum/grab/normal/proc/attack_eye(obj/item/grab/G)
	var/mob/living/carbon/human/attacker = G.assailant
	var/mob/living/carbon/human/target = G.affecting

	var/datum/unarmed_attack/attack = attacker.get_unarmed_attack(target, BP_EYES)

	if(!attack)
		return
	for(var/obj/item/protection in list(target.head, target.wear_mask, target.glasses))
		if(protection && (protection.body_parts_covered & EYES))
			to_chat(attacker, SPAN_DANGER("You're going to need to remove the eye covering first."))
			return
	if(!target.has_eyes())
		to_chat(attacker, SPAN_DANGER("You cannot locate any eyes on [target]!"))
		return

	admin_attack_log(attacker, target, "Grab attacked the victim's eyes.", "Had their eyes grab attacked.", "attacked the eyes, using a grab action, of")

	attack.handle_eye_attack(attacker, target)
	return TRUE

/datum/grab/normal/proc/headbutt(obj/item/grab/G)
	var/mob/living/carbon/human/attacker = G.assailant
	var/mob/living/carbon/human/target = G.affecting

	if(!attacker.skill_check(SKILL_COMBAT, SKILL_BASIC))
		return

	if(target.lying)
		return

	var/damage = 20
	var/obj/item/clothing/hat = attacker.head
	var/damage_flags = 0
	if(istype(hat))
		damage += hat.force * 3
		damage_flags = hat.damage_flags()

	if(damage_flags & DAM_SHARP)
		attacker.visible_message(
			SPAN_DANGER("[attacker] gores [target][istype(hat)? " with \the [hat]" : ""]!"),
			SPAN_DANGER("You gore [target][istype(hat)? " with \the [hat]" : ""]!"),
			exclude_mobs = list(target)
		)
		target.show_message(SPAN_DANGER("[attacker] gores you[istype(hat)? " with \the [hat]" : ""]!"), VISIBLE_MESSAGE)
	else
		attacker.visible_message(
			SPAN_DANGER("[attacker] thrusts \his head into [target]'s skull!"),
			SPAN_DANGER("You thrust your head into [target]'s skull!"),
			exclude_mobs = list(target)
		)
		target.show_message(SPAN_DANGER("[attacker] thrusts \his head into your skull!"), VISIBLE_MESSAGE)

	var/armor = target.get_blocked_ratio(BP_HEAD, BRUTE, damage = 10)
	target.apply_damage(damage, BRUTE, BP_HEAD, damage_flags)
	attacker.apply_damage(10, BRUTE, BP_HEAD)

	if(armor < 0.5 && target.headcheck(BP_HEAD) && prob(damage))
		target.apply_effect(20, PARALYZE)
		target.visible_message(SPAN_DANGER("[target] [target.species.get_knockout_message(target)]"), SPAN_DANGER("You have been knocked unconscious!"))

	playsound(attacker.loc, SFX_SWING_HIT, 25, 1, -1)

	admin_attack_log(attacker, target, "Headbutted their victim.", "Was headbutted.", "headbutted")
	return TRUE

// Handles special targeting like eyes and mouth being covered.
/datum/grab/normal/special_target_effect(obj/item/grab/G)
	if(G.special_target_functional)
		switch(G.target_zone)
			if(BP_MOUTH)
				G.affecting.set_silence_if_lower(2 SECONDS)
			if(BP_EYES)
				G.affecting.set_temp_blindness_if_lower(2 SECONDS)

// Handles when they change targeted areas and something is supposed to happen.
/datum/grab/normal/special_target_change(obj/item/grab/G, old_zone, new_zone)
	if(old_zone != BP_HEAD && old_zone != BP_CHEST)
		return
	switch(new_zone)
		if(BP_MOUTH)
			G.assailant.visible_message(
				SPAN_WARNING("\The [G.assailant] covers [G.affecting]'s mouth!"),
				SPAN_WARNING("You cover [G.affecting]'s mouth!"),
				exclude_mobs = list(G.affecting)
			)
			G.affecting.show_message(SPAN_WARNING("\The [G.assailant] covers your mouth!"), VISIBLE_MESSAGE)
		if(BP_EYES)
			G.assailant.visible_message(
				SPAN_WARNING("\The [G.assailant] covers [G.affecting]'s eyes!"),
				SPAN_WARNING("You cover [G.affecting]'s eyes!"),
				exclude_mobs = list(G.affecting)
			)
			G.affecting.show_message(SPAN_WARNING("\The [G.assailant] covers your eyes!"), VISIBLE_MESSAGE)


/datum/grab/normal/check_special_target(obj/item/grab/G)
	switch(G.target_zone)
		if(BP_MOUTH)
			if(!G.affecting.check_has_mouth())
				to_chat(G.assailant, SPAN_DANGER("You cannot locate a mouth on [G.affecting]!"))
				return 0
		if(BP_EYES)
			if(!G.affecting.has_eyes())
				to_chat(G.assailant, SPAN_DANGER("You cannot locate any eyes on [G.affecting]!"))
				return 0
	return TRUE

/datum/grab/normal/resolve_item_attack(obj/item/grab/G, mob/living/carbon/human/user, obj/item/I)
	switch(G.assailant.zone_sel.selecting)
		if(BP_HEAD, BP_MOUTH)
			return attack_throat(G, I, user)
		else
			return attack_tendons(G, I, user, G.assailant.zone_sel.selecting)

/datum/grab/normal/proc/attack_throat(obj/item/grab/G, obj/item/W, mob/living/carbon/human/user)
	var/mob/living/carbon/human/affecting = G.affecting

	if(user.a_intent != I_HURT)
		return 0 // Not trying to hurt them.

	if(!W.edge || !W.force || W.damtype != BRUTE)
		return 0 //unsuitable weapon
	user.visible_message(
		SPAN_DANGER("\The [user] begins to slit [affecting]'s throat with \the [W]!"),
		SPAN_DANGER("You begin to slit [affecting]'s throat with \the [W]!"),
		exclude_mobs = list(affecting)
	)
	affecting.show_message(SPAN_DANGER("\The [user] begins to slit your throat with \the [W]!"), VISIBLE_MESSAGE)

	user.setClickCooldown(2 SECONDS)

	if(!do_after(user, 2 SECONDS * user.skill_delay_mult(SKILL_COMBAT), do_flags = DO_DEFAULT | DO_SHOW_TARGET))
		return 0
	if(!(G?.affecting == affecting)) //check that we still have a grab
		return 0

	var/damage_mod = 1
	var/damage_flags = W.damage_flags()
	//presumably, if they are wearing a helmet that stops pressure effects, then it probably covers the throat as well
	var/obj/item/clothing/head/helmet = affecting.get_equipped_item(slot_head)
	if(istype(helmet) && (helmet.body_parts_covered & HEAD) && (helmet.item_flags & ITEM_FLAG_AIRTIGHT) && !isnull(helmet.max_pressure_protection))
		var/datum/extension/armor/armor_datum = get_extension(helmet, /datum/extension/armor)
		if(armor_datum)
			damage_mod -= armor_datum.get_blocked(BRUTE, damage_flags, W.armor_penetration, W.force*1.5)

	var/total_damage = 0
	for(var/i in 1 to 3)
		var/damage = min(W.force*2.5, 30)*damage_mod
		affecting.apply_damage(damage, W.damtype, BP_HEAD, damage_flags, armor_pen = 100, used_weapon=W)
		total_damage += damage


	if(total_damage)
		user.visible_message(
			SPAN_DANGER("\The [user] slits [affecting]'s throat open with \the [W]!"),
			SPAN_DANGER("You slit [affecting]'s throat open with \the [W]!"),
			exclude_mobs = list(affecting)
		)
		affecting.show_message(SPAN_DANGER("\The [user] slits your throat open with \the [W]!"), VISIBLE_MESSAGE)

		if(W.hitsound)
			playsound(affecting.loc, W.hitsound, 50, 1, -1)

	G.last_action = world.time

	admin_attack_log(user, affecting, "Knifed their victim", "Was knifed", "knifed")
	return TRUE

/datum/grab/normal/proc/attack_tendons(obj/item/grab/G, obj/item/W, mob/living/carbon/human/user, target_zone)
	var/mob/living/carbon/human/affecting = G.affecting

	if(!user.skill_check(SKILL_COMBAT, SKILL_TRAINED))
		return

	if(user.a_intent != I_HURT)
		return 0 // Not trying to hurt them.

	if(!W.edge || !W.force || W.damtype != BRUTE)
		return 0 //unsuitable weapon

	var/obj/item/organ/external/O = affecting.get_organ(target_zone)
	if(!O || O.is_stump() || !(O.limb_flags & ORGAN_FLAG_HAS_TENDON) || (O.status & ORGAN_TENDON_CUT))
		return FALSE

	if(user == affecting)
		user.visible_message(
			SPAN_DANGER("\The [user] begins to cut [user.p_their()] [O.tendon_name] with \the [W]!"),
			SPAN_DANGER("You begin to cut your [O.tendon_name] with \the [W]!")
		)
	else
		user.visible_message(
			SPAN_DANGER("\The [user] begins to cut \the [affecting]'s [O.tendon_name] with \the [W]!"),
			SPAN_DANGER("You begin to cut \the [affecting]'s [O.tendon_name] with \the [W]!"),
			exclude_mobs = list(affecting)
		)
		affecting.show_message(SPAN_DANGER("\The [user] begins to cut your [O.tendon_name] with \the [W]!"), VISIBLE_MESSAGE)
	user.next_move = world.time + 20

	if(!do_after(user, 2 SECONDS, do_flags = DO_DEFAULT | DO_SHOW_TARGET, bonus_percentage = 25))
		return 0
	if(!(G?.affecting == affecting)) //check that we still have a grab
		return 0
	if(!O || O.is_stump() || !O.sever_tendon())
		return 0

	if(user == affecting)
		user.visible_message(
			SPAN_DANGER("\The [user] cuts [user.p_their()] [O.tendon_name] with \the [W]!"),
			SPAN_DANGER("You cut your [O.tendon_name] with \the [W]!")
		)
	else
		user.visible_message(
			SPAN_DANGER("\The [user] cuts \the [affecting]'s [O.tendon_name] with \the [W]!"),
			SPAN_DANGER("You cut \the [affecting]'s [O.tendon_name] with \the [W]!"),
			exclude_mobs = list(affecting)
		)
		affecting.show_message(SPAN_DANGER("\The [user] cuts your [O.tendon_name] with \the [W]!"), VISIBLE_MESSAGE)
	if(W.hitsound) playsound(affecting.loc, W.hitsound, 50, 1, -1)
	G.last_action = world.time
	admin_attack_log(user, affecting, "hamstrung their victim", "was hamstrung", "hamstrung")
	return TRUE
