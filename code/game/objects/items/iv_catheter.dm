// a catheter younger than this leaves a hole that keeps bleeding until it's treated when it gets ripped out
#define IV_CATHETER_FRESH   (5 MINUTES)
// a catheter older than this has settled in and barely bleeds
#define IV_CATHETER_SETTLED (15 MINUTES)

/obj/item/iv_catheter
	name = "IV catheter"
	desc = "A thin sterile tube with an injection port. Once it's in a vein, IV lines and syringes can use it without another needle. Single use."
	icon = 'icons/obj/emergency_medicine.dmi'
	icon_state = "catheter"
	item_state = "syringe_0"
	w_class = ITEM_SIZE_TINY
	matter = list(MATERIAL_PLASTIC = 100)
	origin_tech = list(TECH_BIO = 1)
	/// World time it went into the vein.
	var/inserted_at
	/// Taped down; a pulled line pops off the port instead of ripping the catheter out.
	var/taped = FALSE
	/// The IV stand, roller bed or IV bag plugged into it.
	var/obj/iv_source
	/// Comes out along with its IV line, unless it's taped down.
	var/comes_out_with_iv = FALSE

// the plain needle every IV line comes with; used when there's no catheter in the arm yet
/obj/item/iv_catheter/needle
	name = "IV needle"
	desc = "The needle at the end of an IV line."
	comes_out_with_iv = TRUE

/obj/item/iv_catheter/Destroy()
	disconnect_iv()
	var/obj/item/organ/external/arm = loc
	if(istype(arm) && arm.catheter == src)
		arm.catheter = null
	return ..()

/obj/item/iv_catheter/examine(mob/user)
	. = ..()
	if(taped)
		to_chat(user, SPAN_NOTICE("It's taped down."))

/obj/item/iv_catheter/attack(mob/living/carbon/human/target, mob/living/user)
	if(!istype(target) || user.a_intent == I_HURT)
		return ..()

	var/obj/item/organ/external/arm = target.get_iv_arm(user)
	if(!arm)
		to_chat(user, SPAN_WARNING("\The [target] has no arm you could put \the [src] into."))
	else if(find_vein(target, user, arm) && user.unEquip(src))
		place_in(arm)
		user.visible_message(SPAN_NOTICE("\The [user] slides \the [src] into \the [target]'s [arm.name]."), SPAN_NOTICE("You slide \the [src] into \the [target]'s [arm.name]. Tape or gauze will keep it from being ripped out."))
	return TRUE

// whose arm this is in, if any
/obj/item/iv_catheter/proc/get_patient()
	var/obj/item/organ/external/arm = loc
	return istype(arm) ? arm.owner : null

// looks for a vein in the arm; a miss stabs the patient. Returns TRUE if the needle may go in.
/obj/item/iv_catheter/proc/find_vein(mob/living/carbon/human/target, mob/user, obj/item/organ/external/arm)
	if(arm.catheter)
		to_chat(user, SPAN_WARNING("There's already \a [arm.catheter] in \the [target]'s [arm.name]."))
		return FALSE

	// a tourniquet makes the veins stand out enough for anyone to try, but not on yourself
	if(!user.can_treat(target, (arm.tourniquet && user != target) ? SKILL_MIN : SKILL_BASIC, arm.organ_tag))
		return FALSE

	var/injection_access = target.can_inject(user, arm.organ_tag)
	if(!injection_access)
		return FALSE
	if(injection_access == INJECTION_PORT)
		user.visible_message(SPAN_WARNING("\The [user] begins hunting for an injection port on \the [target]'s suit!"))
		if(!user.do_skilled(INJECTION_PORT_DELAY, SKILL_MEDICAL, target))
			return FALSE

	user.visible_message(SPAN_NOTICE("\The [user] starts looking for a vein in \the [target]'s [arm.name]."), SPAN_NOTICE("You start looking for a vein in \the [target]'s [arm.name]."))
	var/search_time = arm.tourniquet ? 1 SECOND : 2 SECONDS
	if(user == target)
		search_time *= 2
	if(!user.do_skilled(search_time, SKILL_MEDICAL, target))
		return FALSE
	if(QDELETED(src) || arm.catheter || arm.owner != target || !user.Adjacent(target)) // plenty can change during the search
		return FALSE

	if(user.skill_fail_prob(SKILL_MEDICAL, 20, SKILL_BASIC))
		user.visible_message(SPAN_WARNING("\The [user] fails to find the vein in \the [target]'s [arm.name], stabbing them instead!"))
		target.apply_damage(2, BRUTE, arm.organ_tag, damage_flags = DAM_SHARP)
		return FALSE
	return TRUE

/obj/item/iv_catheter/proc/place_in(obj/item/organ/external/arm)
	forceMove(arm)
	arm.catheter = src
	inserted_at = world.time
	add_verb(arm.owner, /mob/living/carbon/human/proc/remove_limb_devices)
	arm.owner.custom_pain(SPAN_WARNING("The needle stings a bit."), 2, TRUE, arm)

/obj/item/iv_catheter/proc/connect_iv(obj/new_source)
	iv_source = new_source
	new_source.on_iv_connected(src)

/obj/item/iv_catheter/proc/disconnect_iv()
	var/obj/old_source = iv_source
	iv_source = null
	old_source?.on_iv_disconnected(src)

// the line was taken off on purpose. Anyone without basic medical training just yanks it.
/obj/item/iv_catheter/proc/detach_iv(mob/user)
	if(!user?.skill_check(SKILL_MEDICAL, SKILL_BASIC))
		pull_iv()
		return

	var/mob/living/carbon/human/patient = get_patient()
	patient?.visible_message(SPAN_NOTICE("\The [patient] is taken off \the [iv_source]."))
	come_off_iv()

// the line is gone. A bare needle goes with it; a catheter or anything taped down stays in the arm
/obj/item/iv_catheter/proc/come_off_iv()
	disconnect_iv()
	if(comes_out_with_iv && !taped)
		qdel(src)

// the line was pulled away from the arm
/obj/item/iv_catheter/proc/pull_iv()
	if(!taped)
		rip_out()
		return

	var/mob/living/carbon/human/patient = get_patient()
	patient?.visible_message(SPAN_WARNING("\The [iv_source] pops off \the [src] taped to \the [patient]'s [loc.name]."))
	disconnect_iv()

// takes the catheter itself out. Anyone without basic medical training rips it out unless it's taped.
/obj/item/iv_catheter/proc/take_out(mob/user)
	var/mob/living/carbon/human/patient = get_patient()
	if(!patient)
		return
	if(!taped && !user.skill_check(SKILL_MEDICAL, SKILL_BASIC))
		rip_out()
		return

	user.visible_message(SPAN_NOTICE("\The [user] carefully takes \the [src] out of \the [patient]'s [loc.name]."), SPAN_NOTICE("You carefully take \the [src] out of \the [patient]'s [loc.name] and throw it away."))
	qdel(src)

/obj/item/iv_catheter/proc/rip_out()
	set waitfor = FALSE // the pain can make them emote; a deleting bed must not wait for that

	var/obj/item/organ/external/arm = loc
	var/mob/living/carbon/human/patient = get_patient()
	if(!patient)
		qdel(src)
		return

	// punctures above 10 damage bleed until someone treats them; smaller ones clot on their own
	var/wound_damage = 4
	var/time_in_vein = world.time - inserted_at
	if(time_in_vein < IV_CATHETER_FRESH)
		wound_damage = 12
	else if(time_in_vein < IV_CATHETER_SETTLED)
		wound_damage = 8

	patient.visible_message(SPAN_DANGER("\The [src] is ripped out of \the [patient]'s [arm.name]!"), SPAN_DANGER("\The [src] is ripped out of your [arm.name]!"))
	arm.createwound(PIERCE, wound_damage) // not apply_damage(); that could break the bone
	arm.update_damages()
	patient.bad_external_organs |= arm
	patient.custom_pain(SPAN_DANGER("Your [arm.name] burns where the needle tore out!"), wound_damage * 2, TRUE, arm)
	patient.drip(wound_damage / 2)

	patient.updatehealth()
	patient.UpdateDamageIcon()
	qdel(src)

// tapes or wraps the catheter so nothing can rip it out
/obj/item/iv_catheter/proc/secure(mob/user, obj/item/tool)
	var/mob/living/carbon/human/patient = get_patient()
	if(!patient)
		return FALSE
	if(taped)
		to_chat(user, SPAN_WARNING("\The [src] is already taped down."))
		return FALSE

	user.visible_message(SPAN_NOTICE("\The [user] starts securing \the [src] in \the [patient]'s [loc.name] with \the [tool]."), SPAN_NOTICE("You start securing \the [src] in \the [patient]'s [loc.name] with \the [tool]."))
	if(!do_after(user, 1.5 SECONDS, patient, bonus_percentage = 25) || QDELETED(src) || taped || get_patient() != patient)
		return FALSE

	taped = TRUE
	user.visible_message(SPAN_NOTICE("\The [user] secures \the [src] in \the [patient]'s [loc.name]."), SPAN_NOTICE("You secure \the [src] in \the [patient]'s [loc.name]."))
	return TRUE

// called on whatever feeds an IV line once it's plugged into a catheter
/obj/proc/on_iv_connected(obj/item/iv_catheter/new_catheter)
	return

// called on whatever feeds an IV line when it comes off, however that happened
/obj/proc/on_iv_disconnected(obj/item/iv_catheter/old_catheter)
	return

// whether this IV is still free to go into target. new_bag is the bag about to be hung on it, if there's one
/obj/proc/can_connect_iv(mob/living/carbon/human/target, obj/item/reagent_containers/ivbag/new_bag)
	return !QDELETED(src)

// a bag can't run from inside a stand or bed, so if it's already hooked up to someone its line has to be able to move over
/obj/proc/can_hang_iv_bag(obj/item/reagent_containers/ivbag/new_bag, mob/user)
	var/mob/living/carbon/human/patient = new_bag.catheter?.get_patient()
	if(!patient || can_connect_iv(patient, new_bag))
		return TRUE

	to_chat(user, SPAN_WARNING("\The [new_bag] is still running into \the [patient], and \the [src] can't take over that line. Unhook it first."))
	return FALSE

// keeps a bag that was already running going after it's hung up here
/obj/proc/take_over_iv_line(obj/item/reagent_containers/ivbag/new_bag)
	var/obj/item/iv_catheter/running_catheter = new_bag.catheter
	if(!running_catheter)
		return

	running_catheter.disconnect_iv()
	if(running_catheter.get_patient()) // null once the arm it's in has come off
		running_catheter.connect_iv(src)

// hooks this IV up to someone's arm, through a catheter if there's one in it
/obj/proc/hook_up_iv(mob/living/carbon/human/target, mob/user)
	var/obj/item/organ/external/arm = target.get_iv_arm(user)
	if(!arm)
		to_chat(user, SPAN_WARNING("\The [target] has no arm free for \the [src]."))
		return FALSE

	var/obj/item/iv_catheter/catheter = arm.catheter
	if(catheter)
		if(catheter.iv_source)
			to_chat(user, SPAN_WARNING("\The [target]'s [arm.name] is already hooked up to \the [catheter.iv_source]."))
			return FALSE

		to_chat(user, SPAN_NOTICE("You start to plug \the [src] into \the [catheter] in \the [target]'s [arm.name]."))
		if(!do_after(user, 1 SECOND, target, bonus_percentage = 25))
			return FALSE
		if(QDELETED(catheter) || catheter.iv_source || catheter.get_patient() != target)
			return FALSE
	else
		catheter = new /obj/item/iv_catheter/needle
		if(!catheter.find_vein(target, user, arm))
			qdel(catheter)
			return FALSE

		catheter.place_in(arm)

	if(!can_connect_iv(target)) // someone else may have used this line in the meantime
		catheter.come_off_iv()
		return FALSE

	catheter.connect_iv(src)
	user.visible_message(SPAN_NOTICE("\The [user] hooks \the [target]'s [arm.name] up to \the [src]."), SPAN_NOTICE("You hook \the [target]'s [arm.name] up to \the [src]."))
	return TRUE

// the arm an IV would go into: the one aimed at, otherwise one with an unused catheter, otherwise any bare one
/mob/living/carbon/human/proc/get_iv_arm(mob/user)
	switch(user.zone_sel?.selecting)
		if(BP_R_ARM, BP_R_HAND)
			return get_usable_iv_arm(BP_R_ARM)
		if(BP_L_ARM, BP_L_HAND)
			return get_usable_iv_arm(BP_L_ARM)

	var/obj/item/organ/external/bare_arm

	// on yourself, the arm that isn't doing the work comes first
	for(var/arm_tag in ((user == src && !user.hand) ? list(BP_L_ARM, BP_R_ARM) : list(BP_R_ARM, BP_L_ARM)))
		var/obj/item/organ/external/arm = get_usable_iv_arm(arm_tag)
		if(!arm)
			continue
		if(!arm.catheter)
			if(!bare_arm)
				bare_arm = arm
		else if(!arm.catheter.iv_source)
			return arm
	return bare_arm

/mob/living/carbon/human/proc/get_usable_iv_arm(arm_tag)
	var/obj/item/organ/external/arm = get_organ(arm_tag)
	if(arm && !arm.is_stump() && !BP_IS_ROBOTIC(arm))
		return arm

// the catheter in the limb the user is aiming at
/mob/living/proc/get_iv_port(mob/user)
	return

/mob/living/carbon/human/get_iv_port(mob/user)
	var/obj/item/organ/external/limb = get_organ(check_zone(user.zone_sel?.selecting))
	return limb?.catheter

/mob/living/carbon/human/proc/remove_limb_devices()
	set category = "Object"
	set name = "Remove Catheter or Tourniquet"
	set desc = "Take a catheter or tourniquet off someone's limb. Aim at the limb if there's more than one."
	set src in view(1)
	var/mob/living/user = usr
	if(!istype(user) || user.incapacitated() || !user.Adjacent(src))
		return

	var/list/devices = list()
	var/obj/item/organ/external/aimed_at = get_organ(check_zone(user.zone_sel?.selecting))

	for(var/obj/item/organ/external/limb in organs)
		if(limb == aimed_at && (limb.tourniquet || limb.catheter))
			devices = list()
		if(limb.tourniquet)
			devices["[limb.tourniquet.name] ([limb.name])"] = limb.tourniquet
		if(limb.catheter)
			devices["[limb.catheter.name] ([limb.name])"] = limb.catheter
		if(limb == aimed_at && length(devices))
			break

	if(!length(devices))
		to_chat(user, SPAN_WARNING("\The [src] has nothing like that on."))
		remove_verb(src, /mob/living/carbon/human/proc/remove_limb_devices)
		return

	var/choice = devices[1]
	if(length(devices) > 1)
		choice = input(user, "What do you want to remove?", "Remove from [src]") as null|anything in devices

	var/obj/item/device = devices[choice]
	if(!device || !do_after(user, 1 SECOND, src, bonus_percentage = 25) || QDELETED(device))
		return

	var/obj/item/organ/external/limb = device.loc
	if(!istype(limb) || limb.owner != src)
		return
	if(device == limb.tourniquet)
		limb.tourniquet.take_off(user)
	else if(device == limb.catheter)
		limb.catheter.take_out(user)

#undef IV_CATHETER_FRESH
#undef IV_CATHETER_SETTLED
