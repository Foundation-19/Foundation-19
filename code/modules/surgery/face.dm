//////////////////////////////////////////////////////////////////
//	facial reconstruction surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/fix_face
	name = "Repair face"
	allowed_tools = list(
		/obj/item/hemostat = 100,
		/obj/item/stack/cable_coil = 75,
		/obj/item/device/assembly/mousetrap = 10,
		/obj/item/material/kitchen/utensil/fork = 75
	)
	min_duration = 80
	max_duration = 100
	surgery_candidate_flags = SURGERY_NO_ROBOTIC | SURGERY_NO_CRYSTAL | SURGERY_NEEDS_RETRACTED
	strict_access_requirement = FALSE

/decl/surgery_step/fix_face/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(target_zone == BP_HEAD)
		var/obj/item/organ/external/affected = ..()
		if(affected && (affected.status & ORGAN_DISFIGURED))
			return affected

/decl/surgery_step/fix_face/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	user.visible_message(
		"[user] starts repairing damage to [their] face with \the [tool].",
		"You start repairing damage to [your] face with \the [tool].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts repairing damage to your face with \the [tool].", VISIBLE_MESSAGE)
	..()

/decl/surgery_step/fix_face/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	user.visible_message(
		SPAN_NOTICE("[user] repairs [their] face with \the [tool]."),
		SPAN_NOTICE("You repair [your] face with \the [tool]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] repairs your face with \the [tool]."), VISIBLE_MESSAGE)
	var/obj/item/organ/external/head/h = target.get_organ(target_zone)
	if(h)
		h.status &= ~ORGAN_DISFIGURED

/decl/surgery_step/fix_face/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, tearing skin on [their] face with \the [tool]!"),
		SPAN_WARNING("Your hand slips, tearing skin on [your] face with \the [tool]!"),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("[user]'s hand slips, tearing skin on your face with \the [tool]!"), VISIBLE_MESSAGE)
	affected.take_external_damage(10, 0, (DAM_SHARP|DAM_EDGE), used_weapon = tool)
