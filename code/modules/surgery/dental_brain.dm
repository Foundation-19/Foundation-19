// Dental implant + brain repair surgery steps, and the dental-activation verb.

/mob/living/carbon/human
	var/list/dental_implants

/decl/surgery_step/dental_implant
	name = "Insert dental implant"
	allowed_tools = list(
		/obj/item/reagent_containers/pill = 100
	)
	can_infect = 1
	blood_level = 1
	min_duration = 30
	max_duration = 50
	shock_level = 5
	surgery_candidate_flags = SURGERY_NO_CRYSTAL | SURGERY_NO_ROBOTIC | SURGERY_NO_STUMP | SURGERY_NEEDS_RETRACTED

/decl/surgery_step/dental_implant/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && target_zone == BP_HEAD)
		return affected

/decl/surgery_step/dental_implant/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] begins implanting the contents of \the [tool] into [their] [affected.name].",
		"You begin implanting \the [tool] into [your] [affected.name].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] begins implanting the contents of \the [tool] into your [affected.name].", VISIBLE_MESSAGE)
	..()

/decl/surgery_step/dental_implant/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	if(!istype(tool, /obj/item/reagent_containers/pill))
		return
	var/obj/item/reagent_containers/pill/pill = tool
	if(ishuman(user))
		var/mob/living/carbon/human/U = user
		U.drop_from_inventory(pill)
	pill.forceMove(target)
	LAZYADD(target.dental_implants, pill)
	add_verb(target, /mob/living/carbon/human/proc/activate_dental_implant)
	user.visible_message(
		SPAN_NOTICE("[user] implants \the [pill] beneath [their] tooth."),
		SPAN_NOTICE("You implant \the [pill] beneath [your] tooth."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] implants \the [pill] beneath your tooth."), VISIBLE_MESSAGE)

/decl/surgery_step/dental_implant/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, and \the [tool] goes flying!"),
		SPAN_WARNING("Your hand slips, and \the [tool] goes flying!"))
	if(ishuman(user))
		var/mob/living/carbon/human/U = user
		U.drop_from_inventory(tool)
	tool.forceMove(get_turf(target))

/mob/living/carbon/human/proc/activate_dental_implant()
	set name = "Activate Dental Implant"
	set category = "IC"
	set desc = "Bite down hard to burst an implanted pill."
	if(!length(dental_implants))
		to_chat(src, SPAN_WARNING("You have no dental implant to activate."))
		remove_verb(src, /mob/living/carbon/human/proc/activate_dental_implant)
		return
	var/obj/item/reagent_containers/pill/pill = dental_implants[1]
	LAZYREMOVE(dental_implants, pill)
	if(!length(dental_implants))
		remove_verb(src, /mob/living/carbon/human/proc/activate_dental_implant)
	if(!pill || QDELETED(pill))
		return
	visible_message(
		SPAN_DANGER("[src] grinds their teeth with a sharp crack."),
		SPAN_NOTICE("You bite down hard, bursting the implanted pill!"))
	if(pill.reagents)
		pill.reagents.trans_to_mob(src, pill.reagents.total_volume, CHEM_INGEST)
	qdel(pill)

/decl/surgery_step/repair_brain
	name = "Repair brain damage"
	allowed_tools = list(
		/obj/item/FixOVein = 100,
		/obj/item/stack/cable_coil = 60
	)
	can_infect = 1
	blood_level = 1
	min_duration = 60
	max_duration = 80
	shock_level = 20
	delicate = 1
	surgery_candidate_flags = SURGERY_NO_CRYSTAL | SURGERY_NO_ROBOTIC | SURGERY_NO_STUMP | SURGERY_NEEDS_RETRACTED
	var/heal_per_iteration = 10

/decl/surgery_step/repair_brain/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && target_zone == BP_HEAD && target.getBrainLoss() > 0)
		return affected

/decl/surgery_step/repair_brain/begin_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] begins carefully mending the tissue deep within [their] [affected.name].",
		"You begin carefully mending the tissue deep within [your] [affected.name].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] begins carefully mending the tissue deep within your [affected.name].", VISIBLE_MESSAGE)
	target.custom_pain("Your [affected.name] throbs with searing pain!", 100, affecting = affected)
	..()

/decl/surgery_step/repair_brain/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	target.adjustBrainLoss(-heal_per_iteration)
	user.visible_message(
		SPAN_NOTICE("[user] has repaired some of the damage within [their] [affected.name]."),
		SPAN_NOTICE("You have repaired some of the damage within [your] [affected.name]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] has repaired some of the damage within your [affected.name]."), VISIBLE_MESSAGE)

/decl/surgery_step/repair_brain/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, further injuring [their] [affected.name]!"),
		SPAN_WARNING("Your hand slips, further injuring [your] [affected.name]!"),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("[user]'s hand slips, further injuring your [affected.name]!"), VISIBLE_MESSAGE)
	target.adjustBrainLoss(5)
	affected.take_external_damage(3, used_weapon = tool)
