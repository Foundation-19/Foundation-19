/obj/item/auto_cpr
	name = "auto-compressor"
	desc = "A device that gives regular compression to the victim's ribcage, used in case of urgent heart issues."
	icon = 'icons/obj/auto_cpr.dmi'
	icon_state = "pumper"
	w_class = ITEM_SIZE_NORMAL
	origin_tech = list(TECH_MAGNET = 2, TECH_BIO = 2)
	slot_flags = SLOT_OCLOTHING
	var/last_pump
	var/skilled_setup

/obj/item/auto_cpr/mob_can_equip(mob/living/carbon/human/H, slot, disable_warning = 0, force = 0)
	. = ..()
	if(force || !istype(H) || slot != slot_wear_suit)
		return
	if(H.species.get_bodytype() in list(SPECIES_HUMAN, SPECIES_SKRELL, SPECIES_UNATHI, SPECIES_ALIEN)) //non-humanoids btfo
		return
	else
		return FALSE

/obj/item/auto_cpr/attack(mob/living/carbon/human/M, mob/living/user, target_zone)
	if(istype(M) && user.a_intent == I_HELP)
		if(M.wear_suit)
			to_chat(user, SPAN_WARNING("Their [M.wear_suit] is in the way, remove it first!"))
			return 1
		if(user == M)
			user.visible_message(
				SPAN_NOTICE("[user] starts fitting [src] onto [user.p_their()] chest."),
				SPAN_NOTICE("You start fitting [src] onto your chest.")
			)
		else
			user.visible_message(
				SPAN_NOTICE("[user] starts fitting [src] onto \the [M]'s chest."),
				SPAN_NOTICE("You start fitting [src] onto \the [M]'s chest."),
				exclude_mobs = list(M)
			)
			M.show_message(SPAN_NOTICE("[user] starts fitting [src] onto your chest."), VISIBLE_MESSAGE)

		if(!do_after(user, 2.5 SECONDS, M, bonus_percentage = 25))
			return

		if(user.unEquip(src))
			if(!M.equip_to_slot_if_possible(src, slot_wear_suit, del_on_fail=0, disable_warning=1, redraw_mob=1))
				user.put_in_active_hand(src)
			return 1
	else
		return ..()

/obj/item/auto_cpr/equipped(mob/user, slot)
	..()
	START_PROCESSING(SSobj,src)

/obj/item/auto_cpr/attack_hand(mob/user)
	skilled_setup = user.skill_check(SKILL_ANATOMY, SKILL_BASIC) && user.skill_check(SKILL_MEDICAL, SKILL_BASIC)
	..()

/obj/item/auto_cpr/dropped(mob/user)
	STOP_PROCESSING(SSobj,src)
	..()

/obj/item/auto_cpr/Process()
	if(!ishuman(loc))
		return PROCESS_KILL

	var/mob/living/carbon/human/H = loc
	if(H.get_inventory_slot(src) != slot_wear_suit)
		return PROCESS_KILL

	if(world.time > last_pump + 15 SECONDS)
		last_pump = world.time
		playsound(src, 'sounds/machines/pump.ogg', 25)
		if(!skilled_setup && prob(20))
			var/obj/item/organ/external/E = H.get_organ(BP_CHEST)
			E.add_pain(15)
			to_chat(H, SPAN_DANGER("Your [E] is compressed painfully!"))
			if(prob(5))
				E.fracture()
		else
			var/obj/item/organ/internal/heart/heart = H.internal_organs_by_name[BP_HEART]
			if(heart)
				heart.external_pump = list(world.time, 0.6)

/obj/item/device/ocular_implanter
	name = "ocular implanter (cybereyes)"
	desc = "A worrying looking medical device for automated eye implants. The suction cup fills you with dread."
	icon = 'icons/obj/device.dmi'
	icon_state = "implant"
	w_class = ITEM_SIZE_SMALL
	/// Bitmask: 1 = left eye available, 2 = right eye available.
	var/implants_available = 3

/obj/item/device/ocular_implanter/attack_self(mob/living/user)
	if(!ishuman(user))
		to_chat(user, SPAN_WARNING("Only humans can use \the [src]."))
		return
	var/mob/living/carbon/human/H = user
	var/list/options = list()
	if(implants_available & 1)
		options += "Left eye"
	if(implants_available & 2)
		options += "Right eye"
	if(!length(options))
		to_chat(H, SPAN_WARNING("The implanter is empty."))
		return
	options += "Cancel"
	var/choice = tgui_alert(H, "Which eye do you want to replace with a cybernetic eye?", "Ocular Implanter", options)
	if(!choice || choice == "Cancel")
		return
	if(H.glasses || (H.head && (H.head.body_parts_covered & EYES)))
		to_chat(H, SPAN_WARNING("You need to remove your eyewear first."))
		return
	var/side = choice == "Left eye" ? 1 : 2
	H.add_fingerprint(H)
	to_chat(H, SPAN_WARNING("The implanter whirrs and hums as it locks onto your eye!"))
	playsound(H, 'sounds/machines/quiet_beep.ogg', 50, TRUE)
	if(!do_after(H, 3 SECONDS, src))
		return
	var/obj/item/organ/internal/eyes/old_eyes = H.internal_organs_by_name[BP_EYES]
	if(old_eyes)
		old_eyes.removed(H, 1)
	var/obj/item/organ/internal/eyes/robot/new_eyes = new /obj/item/organ/internal/eyes/robot(H)
	new_eyes.replaced(H, H.get_organ(BP_HEAD))
	implants_available &= ~side
	H.emote("scream")
	H.adjustBruteLoss(5)
	H.update_body()
	H.visible_message(SPAN_DANGER("\The [H] convulses as a cybernetic eye is fitted!"), SPAN_DANGER("You convulse as the cybernetic eye is fitted!"))

/obj/item/device/ocular_implanter/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		var/left = (implants_available & 1) ? "left" : null
		var/right = (implants_available & 2) ? "right" : null
		if(left && right)
			to_chat(user, SPAN_NOTICE("It still contains implants for both eyes."))
		else if(left || right)
			to_chat(user, SPAN_NOTICE("It still contains an implant for the [left ? "left" : "right"] eye."))
		else
			to_chat(user, SPAN_NOTICE("It is empty."))

