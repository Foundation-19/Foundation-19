//Procedures in this file: Putting items in body cavity. Implant removal. Items removal.

//////////////////////////////////////////////////////////////////
//					ITEM PLACEMENT SURGERY						//
//////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////
//	 generic implant surgery step datum
//////////////////////////////////////////////////////////////////
/decl/surgery_step/cavity
	shock_level = 40
	delicate = 1
	surgery_candidate_flags = SURGERY_NO_CRYSTAL | SURGERY_NO_STUMP | SURGERY_NEEDS_ENCASEMENT

/decl/surgery_step/cavity/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/chest/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_WARNING("[user]'s hand slips, scraping around inside [their] [affected.name] with \the [tool]!"),
		SPAN_WARNING("Your hand slips, scraping around inside [your] [affected.name] with \the [tool]!"),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_WARNING("[user]'s hand slips, scraping around inside your [affected.name] with \the [tool]!"), VISIBLE_MESSAGE)
	affected.take_external_damage(20, 0, (DAM_SHARP|DAM_EDGE), used_weapon = tool)

//////////////////////////////////////////////////////////////////
//	 create implant space surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/cavity/make_space
	name = "Hollow out cavity"
	allowed_tools = list(
		/obj/item/surgicaldrill = 100,
		/obj/item/pen = 75,
		/obj/item/stack/material/rods = 50
	)
	min_duration = 50
	max_duration = 60

/decl/surgery_step/cavity/make_space/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && affected.cavity_name && !affected.cavity)
		return affected

/decl/surgery_step/cavity/make_space/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] starts making some space inside [their] [affected.cavity_name] cavity with \the [tool].",
		"You start making some space inside [your] [affected.cavity_name] cavity with \the [tool].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts making some space inside your [affected.cavity_name] cavity with \the [tool].", VISIBLE_MESSAGE)
	target.custom_pain("The pain in your chest is living hell!",1,affecting = affected)
	affected.cavity = TRUE
	..()

/decl/surgery_step/cavity/make_space/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/chest/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_NOTICE("[user] makes some space inside [their] [affected.cavity_name] cavity with \the [tool]."),
		SPAN_NOTICE("You make some space inside [your] [affected.cavity_name] cavity with \the [tool]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] makes some space inside your [affected.cavity_name] cavity with \the [tool]."), VISIBLE_MESSAGE)

//////////////////////////////////////////////////////////////////
//	 implant cavity sealing surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/cavity/close_space
	name = "Close cavity"
	allowed_tools = list(
		/obj/item/cautery = 100,
		/obj/item/clothing/mask/smokable/cigarette = 75,
		/obj/item/flame/lighter = 50,
		/obj/item/weldingtool = 25
	)
	min_duration = 50
	max_duration = 60

/decl/surgery_step/cavity/close_space/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && affected.cavity)
		return affected

/decl/surgery_step/cavity/close_space/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] starts mending [their] [affected.cavity_name] cavity wall with \the [tool].",
		"You start mending [your] [affected.cavity_name] cavity wall with \the [tool].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts mending your [affected.cavity_name] cavity wall with \the [tool].", VISIBLE_MESSAGE)
	target.custom_pain("The pain in your chest is living hell!",1,affecting = affected)
	..()

/decl/surgery_step/cavity/close_space/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/chest/affected = target.get_organ(target_zone)
	user.visible_message(
		SPAN_NOTICE("[user] mends [their] [affected.cavity_name] cavity walls with \the [tool]."),
		SPAN_NOTICE("You mend [your] [affected.cavity_name] cavity walls with \the [tool]."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] mends your [affected.cavity_name] cavity walls with \the [tool]."), VISIBLE_MESSAGE)
	affected.cavity = FALSE

//////////////////////////////////////////////////////////////////
//	 implanting surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/cavity/place_item
	name = "Place item in cavity"
	allowed_tools = list(/obj/item = 100)
	min_duration = 60
	max_duration = 80

/decl/surgery_step/cavity/place_item/can_use(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	if(istype(user,/mob/living/silicon/robot))
		return FALSE
	. = ..()

/decl/surgery_step/cavity/place_item/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected && affected.cavity)
		return affected

/decl/surgery_step/cavity/place_item/pre_surgery_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	if(affected && affected.cavity)
		var/max_volume = BASE_STORAGE_CAPACITY(affected.cavity_max_w_class)
		if(tool.w_class > affected.cavity_max_w_class)
			to_chat(user, SPAN_WARNING("\The [tool] is too big for [affected.cavity_name] cavity."))
			return FALSE
		var/total_volume = tool.get_storage_cost()
		for(var/obj/item/I in affected.implants)
			if(istype(I,/obj/item/implant))
				continue
			total_volume += I.get_storage_cost()
		if(total_volume > max_volume)
			to_chat(user, SPAN_WARNING("There isn't enough space left in [affected.cavity_name] cavity for [tool]."))
			return FALSE
		return TRUE

/decl/surgery_step/cavity/place_item/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] starts putting \the [tool] inside [their] [affected.cavity_name] cavity.",
		"You start putting \the [tool] inside [your] [affected.cavity_name] cavity.",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts putting \the [tool] inside your [affected.cavity_name] cavity.", VISIBLE_MESSAGE)
	target.custom_pain("The pain in your chest is living hell!",1,affecting = affected)
	playsound(target.loc, 'sounds/effects/squelch1.ogg', 25, 1)
	..()

/decl/surgery_step/cavity/place_item/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/chest/affected = target.get_organ(target_zone)
	if(!user.unEquip(tool, affected))
		return
	user.visible_message(
		SPAN_NOTICE("[user] puts \the [tool] inside [their] [affected.cavity_name] cavity."),
		SPAN_NOTICE("You put \the [tool] inside [your] [affected.cavity_name] cavity."),
		exclude_mobs = list(patient)
	)
	patient?.show_message(SPAN_NOTICE("[user] puts \the [tool] inside your [affected.cavity_name] cavity."), VISIBLE_MESSAGE)
	if (tool.w_class > affected.cavity_max_w_class/2 && prob(50) && !BP_IS_ROBOTIC(affected) && affected.sever_artery())
		to_chat(user, SPAN_WARNING("You tear some blood vessels trying to fit such a big object in this cavity."))
		affected.owner.custom_pain("You feel something rip in your [affected.name]!", 1,affecting = affected)
	affected.implants += tool
	affected.cavity = 0

//////////////////////////////////////////////////////////////////
//	 implant removal surgery step
//////////////////////////////////////////////////////////////////
/decl/surgery_step/cavity/implant_removal
	name = "Remove foreign body"
	allowed_tools = list(
		/obj/item/hemostat = 100,
		/obj/item/wirecutters = 75,
		/obj/item/material/kitchen/utensil/fork = 20
	)
	min_duration = 60
	max_duration = 80

/decl/surgery_step/cavity/implant_removal/assess_bodypart(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/obj/item/organ/external/affected = ..()
	if(affected)
		for(var/atom/movable/A in affected.implants)
			if(!istype(A, /obj/item/organ/internal))
				return affected
	return FALSE

/decl/surgery_step/cavity/implant_removal/begin_step(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	user.visible_message(
		"[user] starts poking around inside [their] [affected.name] with \the [tool].",
		"You start poking around inside [your] [affected.name] with \the [tool].",
		exclude_mobs = list(patient)
	)
	patient?.show_message("[user] starts poking around inside your [affected.name] with \the [tool].", VISIBLE_MESSAGE)
	target.custom_pain("The pain in your [affected.name] is living hell!",1,affecting = affected)
	..()

/decl/surgery_step/cavity/implant_removal/end_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	var/obj/item/organ/external/chest/affected = target.get_organ(target_zone)
	// TRUE reaches implants inside the limb; FALSE only things stuck in its wounds~
	var/exposed = FALSE
	if(affected.how_open() >= (affected.encased ? SURGERY_ENCASED : SURGERY_RETRACTED))
		exposed = TRUE
	else if(BP_IS_ROBOTIC(affected) && affected.hatch_state == HATCH_OPENED)
		exposed = TRUE

	var/find_prob = 0
	var/list/loot = list()
	if(exposed)
		loot = affected.implants
	else
		for(var/datum/wound/wound in affected.wounds)
			if(LAZYLEN(wound.embedded_objects))
				loot |= wound.embedded_objects
			find_prob += 50

	if(length(loot))

		var/atom/movable/A = pick(loot)

		if(istype(A, /obj/item/implant))
			var/obj/item/implant/imp = A
			if (imp.islegal())
				find_prob += 60
			else
				find_prob += 40
		else
			find_prob += 50

		if(prob(find_prob))
			user.visible_message(
				SPAN_NOTICE("[user] takes something out of the incision on [their] [affected.name] with \the [tool]."),
				SPAN_NOTICE("You take \the [A] out of the incision on [your] [affected.name] with \the [tool]."),
				exclude_mobs = list(patient)
			)
			patient?.show_message(SPAN_NOTICE("[user] takes something out of the incision on your [affected.name] with \the [tool]."), VISIBLE_MESSAGE)
			target.remove_implant(A, TRUE, affected)

			BITSET(target.hud_updateflag, IMPLOYAL_HUD)

			playsound(target.loc, 'sounds/effects/squelch1.ogg', 15, 1)
		else
			user.visible_message(
				SPAN_NOTICE("[user] removes \the [tool] from [their] [affected.name]."),
				SPAN_NOTICE("There's something inside [your] [affected.name], but you just missed it this time."),
				exclude_mobs = list(patient)
			)
			patient?.show_message(SPAN_NOTICE("[user] removes \the [tool] from your [affected.name]."), VISIBLE_MESSAGE)
	else
		user.visible_message(
			SPAN_NOTICE("[user] could not find anything inside [their] [affected.name], and pulls \the [tool] out."),
			SPAN_NOTICE("You could not find anything inside [your] [affected.name]."),
			exclude_mobs = list(patient)
		)
		patient?.show_message(SPAN_NOTICE("[user] could not find anything inside your [affected.name], and pulls \the [tool] out."), VISIBLE_MESSAGE)

/decl/surgery_step/cavity/implant_removal/fail_step(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool)
	var/mob/patient = target == user ? null : target // null when operating on yourself~
	var/their = patient ? "[target]'s" : user.p_their()
	var/your = patient ? "[target]'s" : "your"
	..()
	var/obj/item/organ/external/affected = target.get_organ(target_zone)
	for(var/obj/item/implant/imp in affected.implants)
		var/fail_prob = 10
		fail_prob += 100 - tool_quality(tool)
		if (prob(fail_prob))
			user.visible_message(
				SPAN_WARNING("Something beeps inside [their] [affected.name]!"),
				SPAN_WARNING("Something beeps inside [your] [affected.name]!"),
				exclude_mobs = list(patient)
			)
			patient?.show_message(SPAN_WARNING("Something beeps inside your [affected.name]!"), VISIBLE_MESSAGE)
			playsound(imp.loc, 'sounds/items/countdown.ogg', 75, TRUE, -3)
			addtimer(CALLBACK(imp, TYPE_PROC_REF(/obj/item/implant, activate)), 2.5 SECONDS)

