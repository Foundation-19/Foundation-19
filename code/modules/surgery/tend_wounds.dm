/decl/surgery_step/tend_wounds
	name = "Repair tissue damage"
	allowed_tools = list(
		/obj/item/FixOVein = 100,
		/obj/item/stack/cable_coil = 75,
		/obj/item/tape_roll = 50
	)
	can_infect = 1
	blood_level = 1
	min_duration = 30
	max_duration = 50
	shock_level = 10
	surgery_candidate_flags = SURGERY_NO_CRYSTAL | SURGERY_NO_ROBOTIC | SURGERY_NO_STUMP
	var/cant_heal_below = 25
	var/heal_per_iteration = 15

/decl/surgery_step/tend_wounds/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && (affected.brute_dam > cant_heal_below || affected.burn_dam > cant_heal_below))
		return affected

/decl/surgery_step/tend_wounds/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] starts mending the trauma in [their] [affected.name] with \the [tool].",
		"You start mending the trauma in [your] [affected.name] with \the [tool].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts mending the trauma in your [affected.name] with \the [tool].", VISIBLE_MESSAGE)
	target.custom_pain("The pain in your [affected.name] is agonizing!", 80, affecting = affected)
	..()

/decl/surgery_step/tend_wounds/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/heal_brute = affected.brute_dam > cant_heal_below ? min(heal_per_iteration, affected.brute_dam - cant_heal_below) : 0
	var/heal_burn = affected.burn_dam > cant_heal_below ? min(heal_per_iteration, affected.burn_dam - cant_heal_below) : 0
	if(heal_brute || heal_burn)
		affected.heal_damage(heal_brute, heal_burn)
		affected.update_damages()
		user.visible_message(
			SPAN_NOTICE("[user] has mended the trauma in [their] [affected.name] with \the [tool]."),
			SPAN_NOTICE("You have mended the trauma in [your] [affected.name] with \the [tool]."),
			exclude_mobs = list(patient)
		)
		patient?.show_message(SPAN_NOTICE("[user] has mended the trauma in your [affected.name] with \the [tool]."), VISIBLE_MESSAGE)
	else
		user.visible_message(
			SPAN_NOTICE("[target]'s [affected.name] cannot be mended further through surgery."),
			SPAN_NOTICE("The remaining damage in [your] [affected.name] is too deep to repair surgically."),
			exclude_mobs = list(patient)
		)
		patient?.show_message(SPAN_NOTICE("Your [affected.name] cannot be mended further through surgery."), VISIBLE_MESSAGE)

/decl/surgery_step/tend_wounds/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, worsening the trauma in [their] [affected.name]."),
		SPAN_WARNING("Your hand slips, worsening the trauma in [your] [affected.name]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("[user]'s hand slips, worsening the trauma in your [affected.name]."), VISIBLE_MESSAGE)
	affected.take_external_damage(5, used_weapon = tool)
