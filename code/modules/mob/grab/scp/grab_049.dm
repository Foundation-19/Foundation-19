/obj/item/grab/plague_doctor
	type_name = GRAB_PLAGUE_DOCTOR
	start_grab_name = GRAB_PLAGUE_DOCTOR_PASSIVE

/obj/item/grab/plague_doctor/init()
	. = ..()
	if(!.)
		return
	assailant.visible_message(
		SPAN_WARNING("[assailant] has grabbed [affecting] passively!"),
		SPAN_WARNING("You have grabbed [affecting] passively!"),
		exclude_mobs = list(affecting)
	)
	affecting.show_message(SPAN_WARNING("[assailant] has grabbed you passively!"), VISIBLE_MESSAGE)

/datum/grab/plague_doctor
	type_name = GRAB_PLAGUE_DOCTOR
	icon = 'icons/mob/screen1.dmi'

	ladder_carry = TRUE
	force_danger = TRUE
	stop_move = TRUE
	can_grab_self = FALSE

	action_cooldown = 10 SECONDS

	/// When TRUE - blocks QuickStabs() proc from continuing
	var/stop_effects = FALSE

/// This causes the user to temporarily stun and weaken the target, dealing pain and slight brute damage
/datum/grab/plague_doctor/proc/AttemptCure(obj/item/grab/normal/G)
	var/mob/living/carbon/human/scp049/user = G.assailant
	var/mob/living/carbon/human/target = G.affecting

	if(isspecies(target, SPECIES_SCP049_1))
		// Heal em up!
		if(target.stat == DEAD)
			user.visible_message(
				SPAN_DANGER("[user] swiftly slices with the scalpel, causing [target] to rise again."),
				SPAN_NOTICE("You swiftly restore the bodily functions of [target]."),
				exclude_mobs = list(target)
			)
			target.show_message(SPAN_DANGER("[user] swiftly slices with the scalpel, causing you to rise again."), VISIBLE_MESSAGE)
			playsound(target, 'sounds/weapons/bladeslice.ogg', 50, TRUE, 7)
			target.revive()
			return
		to_chat(user, SPAN_WARNING("They have been thoroughly cured already."))
		return

	if(!target.humanStageHandler.getStage("Pestilence"))
		to_chat(user, SPAN_WARNING("They are not infected with the Pestilence."))
		return

	stop_effects = FALSE
	QuickStabs(G)
	for(var/stage = 1, stage <=4, stage++)
		user.balloon_alert_to_viewers("curing [stage]/4...")
		switch(stage)
			if(1)
				user.visible_message(
					SPAN_DANGER("[user] looms over [target]!"),
					SPAN_NOTICE("The disease has taken hold. We must work quickly..."),
					exclude_mobs = list(target)
				)
				target.show_message(SPAN_DANGER("[user] looms over you!"), VISIBLE_MESSAGE)
				target.adjustBruteLoss(25)
				playsound(target, 'sounds/weapons/thudswoosh.ogg', 50, TRUE, 7)
			if(2)
				target.Weaken(3)
				user.visible_message(
					SPAN_WARNING("[user] draws a rolled set of surgical equipment from their bag!"),
					SPAN_NOTICE("You gather your tools.")
				)
				playsound(user, pick(list('sounds/scp/voice/SCP049_Cure1.ogg','sounds/scp/voice/SCP049_Cure2.ogg')), 30)
			if(3)
				target.Weaken(8)
				user.visible_message(
					SPAN_DANGER("[user] begins slicing open [target] with a scalpel!"),
					SPAN_NOTICE("You create your first incision."),
					exclude_mobs = list(target)
				)
				target.show_message(SPAN_DANGER("[user] begins slicing you open with a scalpel!"), VISIBLE_MESSAGE)
				to_chat(target, SPAN_DANGER("You feel a sharp stabbing pain as your life begins to wane."))
				new /obj/effect/decal/cleanable/blood/splatter(get_turf(target), target.species.blood_color)
				playsound(target, 'sounds/weapons/bladeslice.ogg', 50, TRUE, 7)
			if(4)
				target.Weaken(12)
				target.Paralyse(4)
				user.visible_message(
					SPAN_DANGER("[user] begins performing a horrifying procedure on [target]!"),
					SPAN_NOTICE("You spend a great deal of time expertly curing this victim's disease."),
					exclude_mobs = list(target)
				)
				target.show_message(SPAN_DANGER("[user] begins performing a horrifying procedure on you!"), VISIBLE_MESSAGE)
				playsound(target, 'sounds/weapons/bladeslice.ogg', 50, TRUE, 7)

		if(!do_after(user, 10 SECONDS, target))
			user.balloon_alert_to_viewers("curing interuptted!")
			stop_effects = TRUE
			return

	user.PlagueDoctorCure(target)
	stop_effects = TRUE
	to_chat(src, SPAN_NOTICE("You have cured [target]!"))
	admin_attack_log(user, target, "'Cured' their victim.", "Was 'cured'.", "'cured'")
	qdel(G)

/// This proc repeatedly does minor Brute damage to the target with a few visual effects (bloodspatters, random noises, etc)
/datum/grab/plague_doctor/proc/QuickStabs(obj/item/grab/normal/G)
	if(QDELETED(G) || stop_effects)
		return

	var/mob/living/carbon/human/H = G.affecting
	if(QDELETED(H) || !ishuman(H))
		return

	// Just a fail-safe
	if(isspecies(H, SPECIES_SCP049_1))
		return

	H.adjustBruteLoss(2)
	var/obj/effect/temp_visual/bloodsplatter/B = new (get_turf(H), pick(GLOB.alldirs), H.species.blood_color)
	B.transform *= pick(0.3, 0.5, 0.7, 1)
	if(prob(20))
		var/sound_path = pickweight(list(\
		'sounds/weapons/bladeslice.ogg' = 50,\
		'sounds/weapons/pierce.ogg' = 25,\
		'sounds/weapons/circsawhit.ogg' = 25,\
		'sounds/effects/rip1.ogg' = 10,\
		'sounds/effects/rip2.ogg' = 10,\
		'sounds/effects/rustle1.ogg' = 10,\
		'sounds/effects/rustle2.ogg' = 10,\
		'sounds/effects/rustle3.ogg' = 10,\
		))
		playsound(get_turf(H), sound_path, rand(15, 35), TRUE)
		show_sound_effect(get_turf(H), H)

	addtimer(CALLBACK(src, PROC_REF(QuickStabs), G), rand(0.3 SECONDS, 0.8 SECONDS))
