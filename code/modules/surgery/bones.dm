//Procedures in this file: Fracture repair surgery
//////////////////////////////////////////////////////////////////
//						BONE SURGERY							//
//////////////////////////////////////////////////////////////////

/decl/surgery_step/bone
	surgery_candidate_flags = SURGERY_NO_ROBOTIC | SURGERY_NO_CRYSTAL | SURGERY_NEEDS_ENCASEMENT
	var/required_stage = 0

/decl/surgery_step/bone/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && (affected.status & ORGAN_BROKEN) && affected.stage == required_stage)
		return affected

//////////////////////////////////////////////////////////////////
//	bone gelling surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/bone/glue
	name = "Begin bone repair"
	allowed_tools = list(
		/obj/item/bonegel = 100,
		/obj/item/tape_roll = 75
	)
	can_infect = 1
	blood_level = 1
	min_duration = 40
	max_duration = 50
	shock_level = 20

/decl/surgery_step/bone/glue/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/site = affected.encased ? "" : "bones in " // goes before the owner, "bones in your arm" or "your skull"~
	var/bone = affected.encased ? affected.encased : affected.name
	if (affected.stage == 0)
		user.visible_message(
			"\The [user] starts applying \the [tool] to [site][their] [bone].",
			"You start applying \the [tool] to [site][your] [bone].",
			exclude_mobs = list(patient)
		)
		patient?.show_message("\The [user] starts applying \the [tool] to [site]your [bone].", VISIBLE_MESSAGE)
	target.custom_pain("Something in your [affected.name] is causing you a lot of pain!",50, affecting = affected)
	..()

/decl/surgery_step/bone/glue/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/site = affected.encased ? "" : "bones in " // goes before the owner, "bones in your arm" or "your skull"~
	var/bone = affected.encased ? affected.encased : affected.name
	user.visible_message(
		SPAN_NOTICE("[user] applies some [tool.name] to [site][their] [bone]"),
		SPAN_NOTICE("You apply some [tool.name] to [site][your] [bone]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] applies some [tool.name] to [site]your [bone]"), VISIBLE_MESSAGE)
	if(affected.stage == 0)
		affected.stage = 1
	affected.status &= ~ORGAN_BRITTLE

/decl/surgery_step/bone/glue/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, smearing [tool] in the incision in [their] [affected.name]!"),
		SPAN_WARNING("Your hand slips, smearing [tool] in the incision in [your] [affected.name]!"),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("[user]'s hand slips, smearing [tool] in the incision in your [affected.name]!"), VISIBLE_MESSAGE)


//////////////////////////////////////////////////////////////////
//	bone setting surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/bone/set_bone
	name = "Set bone"
	allowed_tools = list(
		/obj/item/bonesetter = 100,
		/obj/item/wrench = 75
	)
	min_duration = 50
	max_duration = 60
	shock_level = 40
	delicate = 1
	surgery_candidate_flags = SURGERY_NO_ROBOTIC | SURGERY_NEEDS_ENCASEMENT
	required_stage = 1

/decl/surgery_step/bone/set_bone/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/site = affected.encased ? "" : "bones in " // goes before the owner, "bones in your arm" or "your skull"~
	var/bone = affected.encased ? affected.encased : affected.name
	if(affected.encased == "skull")
		user.visible_message(
			"[user] is beginning to piece [site][their] [bone] back together with \the [tool].",
			"You are beginning to piece [site][your] [bone] back together with \the [tool].",
			exclude_mobs = list(patient)
		)
		patient?.show_message("[user] is beginning to piece [site]your [bone] back together with \the [tool].", VISIBLE_MESSAGE)
	else
		user.visible_message(
			"[user] is beginning to set [site][their] [bone] in place with \the [tool].",
			"You are beginning to set [site][your] [bone] in place with \the [tool].",
			exclude_mobs = list(patient)
		)
		patient?.show_message("[user] is beginning to set [site]your [bone] in place with \the [tool].", VISIBLE_MESSAGE)
	target.custom_pain("The pain in your [affected.name] is going to make you pass out!",50, affecting = affected)
	..()

/decl/surgery_step/bone/set_bone/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/site = affected.encased ? "" : "bones in " // goes before the owner, "bones in your arm" or "your skull"~
	var/bone = affected.encased ? affected.encased : affected.name
	if (affected.status & ORGAN_BROKEN)
		if(affected.encased == "skull")
			user.visible_message(
				SPAN_NOTICE("\The [user] pieces [site][their] [bone] back together with \the [tool]."),
				SPAN_NOTICE("You piece [site][your] [bone] back together with \the [tool]."),
				exclude_mobs = list(patient)
			)
			patient?.show_message(SPAN_NOTICE("\The [user] pieces [site]your [bone] back together with \the [tool]."), VISIBLE_MESSAGE)
		else
			user.visible_message(
				SPAN_NOTICE("\The [user] sets [site][their] [bone] in place with \the [tool]."),
				SPAN_NOTICE("You set [site][your] [bone] in place with \the [tool]."),
				exclude_mobs = list(patient)
			)
			patient?.show_message(SPAN_NOTICE("\The [user] sets [site]your [bone] in place with \the [tool]."), VISIBLE_MESSAGE)
		affected.stage = 2
	else
		user.visible_message(
			SPAN_NOTICE("\The [user] sets [site][their] [bone]</span> <span class='warning'>in the WRONG place with \the [tool]."),
			SPAN_NOTICE("You set [site][your] [bone]</span> <span class='warning'>in the WRONG place with \the [tool]."),
			exclude_mobs = list(patient)
		)
		patient?.show_message(SPAN_NOTICE("\The [user] sets [site]your [bone]</span> <span class='warning'>in the WRONG place with \the [tool]."), VISIBLE_MESSAGE)
		affected.fracture()

/decl/surgery_step/bone/set_bone/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("\The [user]'s hand slips, damaging the [affected.encased ? affected.encased : "bones"] in [their] [affected.name] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, damaging the [affected.encased ? affected.encased : "bones"] in [your] [affected.name] with \the [tool]!"),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("\The [user]'s hand slips, damaging the [affected.encased ? affected.encased : "bones"] in your [affected.name] with \the [tool]!"), VISIBLE_MESSAGE)
	affected.fracture()
	affected.take_external_damage(5, used_weapon = tool)

//////////////////////////////////////////////////////////////////
//	post setting bone-gelling surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/bone/finish
	name = "Finish bone repair"
	allowed_tools = list(
		/obj/item/bonegel = 100,
		/obj/item/tape_roll = 75
	)
	can_infect = 1
	blood_level = 1
	min_duration = 40
	max_duration = 50
	shock_level = 20
	required_stage = 2

/decl/surgery_step/bone/finish/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/site = affected.encased ? "" : "damaged bones in " // goes before the owner, "bones in your arm" or "your skull"~
	var/bone = affected.encased ? "damaged [affected.encased]" : affected.name
	user.visible_message(
		"[user] starts to finish mending [site][their] [bone] with \the [tool].",
		"You start to finish mending [site][your] [bone] with \the [tool].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts to finish mending [site]your [bone] with \the [tool].", VISIBLE_MESSAGE)
	..()

/decl/surgery_step/bone/finish/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	var/site = affected.encased ? "" : "damaged bones in " // goes before the owner, "bones in your arm" or "your skull"~
	var/bone = affected.encased ? "damaged [affected.encased]" : affected.name
	user.visible_message(
		SPAN_NOTICE("[user] has mended [site][their] [bone] with \the [tool]."),
		SPAN_NOTICE("You have mended [site][your] [bone] with \the [tool]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] has mended [site]your [bone] with \the [tool]."), VISIBLE_MESSAGE)
	affected.status &= ~ORGAN_BROKEN
	affected.stage = 0
	affected.update_wounds()

/decl/surgery_step/bone/finish/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, smearing [tool] in the incision in [their] [affected.name]!"),
		SPAN_WARNING("Your hand slips, smearing [tool] in the incision in [your] [affected.name]!"),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("[user]'s hand slips, smearing [tool] in the incision in your [affected.name]!"), VISIBLE_MESSAGE)
