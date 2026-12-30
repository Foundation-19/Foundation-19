// pressure of one squeeze; enough for the best breath from pure oxygen
#define BAG_BREATH_PRESSURE (ONE_ATMOSPHERE * 0.5)

/obj/item/bag_valve_mask
	name = "ambu bag"
	desc = "A self-inflating bag with a face mask, for breathing for someone who can't. Takes a small gas tank, and holds up to 15 units of chemicals to breathe in with each squeeze."
	icon = 'icons/obj/emergency_medicine.dmi'
	icon_state = "valvemask"
	item_state = "firstaid-o2"
	w_class = ITEM_SIZE_SMALL // fits first-aid kits and personal emergency kits
	atom_flags = ATOM_FLAG_OPEN_CONTAINER
	matter = list(MATERIAL_PLASTIC = 1000)
	origin_tech = list(TECH_BIO = 2)
	/// Gas source; without one the bag fills with the air around the patient.
	var/obj/item/tank/tank
	/// Who the user is squeezing it for; null while it's idle.
	var/mob/living/carbon/human/patient

/obj/item/bag_valve_mask/Initialize()
	. = ..()
	create_reagents(15)

/obj/item/bag_valve_mask/Destroy()
	patient = null
	QDEL_NULL(tank)
	return ..()

/obj/item/bag_valve_mask/examine(mob/user, distance)
	. = ..()
	if(distance > 2)
		return
	if(tank)
		to_chat(user, SPAN_NOTICE("\The [tank] is attached, its gauge reads [tank.get_gauge_text()]."))
	else
		to_chat(user, SPAN_NOTICE("No tank is attached, so it uses room air."))
	if(reagents.total_volume)
		to_chat(user, SPAN_NOTICE("It holds [round(reagents.total_volume, 0.1)] units of liquid."))

/obj/item/bag_valve_mask/attackby(obj/item/attacking_item, mob/user)
	if(!istype(attacking_item, /obj/item/tank))
		return ..()
	if(tank)
		to_chat(user, SPAN_WARNING("\The [tank] is already attached to \the [src]."))
	else if(attacking_item.w_class > ITEM_SIZE_NORMAL)
		to_chat(user, SPAN_WARNING("\The [attacking_item] is too big for \the [src]."))
	else if(attacking_item.w_class > w_class && !isturf(loc) && !user.is_holding(src)) // it would outgrow the box or pocket it's in
		to_chat(user, SPAN_WARNING("Take \the [src] out first, it won't fit in there with \the [attacking_item] attached."))
	else if(user.unEquip(attacking_item, src))
		tank = attacking_item
		w_class = max(w_class, tank.w_class)
		to_chat(user, SPAN_NOTICE("You attach \the [tank] to \the [src]."))
	return TRUE

/obj/item/bag_valve_mask/attack_self(mob/user)
	if(tank)
		to_chat(user, SPAN_NOTICE("You take \the [tank] off \the [src]."))
		tank.dropInto(user.loc)
		user.put_in_hands(tank)
		tank = null
		w_class = initial(w_class)
	else if(reagents.total_volume)
		to_chat(user, SPAN_NOTICE("You empty \the [src] out."))
		reagents.clear_reagents()

/obj/item/bag_valve_mask/attack(mob/living/carbon/human/target, mob/living/user)
	if(!istype(target) || user.a_intent != I_HELP)
		return ..()
	if(patient == target) // a second click stops it
		patient = null
	else if(patient)
		to_chat(user, SPAN_WARNING("You are already squeezing \the [src] for \the [patient]."))
	else
		squeeze_loop(target, user)
	return TRUE

/obj/item/bag_valve_mask/proc/squeeze_loop(mob/living/carbon/human/target, mob/living/user)
	set waitfor = FALSE

	if(!user.can_treat(target, SKILL_MIN) || !can_ventilate(target, user))
		return

	var/obj/item/organ/internal/lungs/claimed_lungs = claim_lungs(target, user)
	if(!claimed_lungs)
		return

	patient = target
	user.visible_message(SPAN_NOTICE("\The [user] presses \the [src] over \the [target]'s mouth."), SPAN_NOTICE("You press \the [src] over \the [target]'s mouth and start squeezing. Click \the [target] again to stop."))
	log_contents(target, user)

	while(patient == target && user.Adjacent(target) && can_ventilate(target, user))
		if(!do_after(user, 2 SECONDS * user.skill_delay_mult(SKILL_MEDICAL, 0.2), target, interaction_key = "ambu", bonus_percentage = 25))
			break
		if(QDELETED(src) || patient != target || !user.Adjacent(target)) // do_after() lets the patient be dragged off
			break
		if(give_breath(target, user))
			user.visible_message(SPAN_NOTICE("\The [user] squeezes \the [src]. \The [target]'s chest rises."), SPAN_NOTICE("You squeeze \the [src]. \The [target]'s chest rises."))
		else
			to_chat(user, SPAN_WARNING("You squeeze \the [src], but \the [target] isn't getting enough to breathe!"))

	release_lungs(claimed_lungs)
	if(patient == target)
		patient = null
	if(!QDELETED(user))
		to_chat(user, SPAN_NOTICE("You stop squeezing \the [src]."))

// takes the patient's lungs, so two bags can't breathe for them at once. Returns them, or null if another bag has them
/obj/item/bag_valve_mask/proc/claim_lungs(mob/living/carbon/human/target, mob/user)
	var/obj/item/organ/internal/lungs/target_lungs = target.internal_organs_by_name[target.species.breathing_organ]
	if(target_lungs.ventilator)
		to_chat(user, SPAN_WARNING("Someone is already using \a [target_lungs.ventilator] on \the [target]."))
		return null

	target_lungs.ventilator = src
	return target_lungs

// lets another bag be used on these lungs again
/obj/item/bag_valve_mask/proc/release_lungs(obj/item/organ/internal/lungs/claimed_lungs)
	if(claimed_lungs?.ventilator == src)
		claimed_lungs.ventilator = null

/obj/item/bag_valve_mask/proc/log_contents(mob/living/carbon/human/target, mob/living/user)
	if(reagents.should_admin_log())
		admin_inject_log(user, target, src, reagents.get_reagents(), 1)

/obj/item/bag_valve_mask/proc/can_ventilate(mob/living/carbon/human/target, mob/user)
	if(target == user)
		to_chat(user, SPAN_WARNING("You can't squeeze \the [src] for yourself; someone else has to do it."))
		return FALSE
	if(!target.can_reach_airway(user))
		return FALSE
	if(!target.need_breathe() || !target.internal_organs_by_name[target.species.breathing_organ])
		to_chat(user, SPAN_WARNING("\The [target] has no lungs to fill."))
		return FALSE
	return TRUE

// pushes one breath into the target. Returns TRUE if there was enough in it to breathe.
/obj/item/bag_valve_mask/proc/give_breath(mob/living/carbon/human/target, mob/living/user)
	var/obj/item/organ/internal/lungs/lungs = target.internal_organs_by_name[target.species.breathing_organ]
	if(!lungs)
		return FALSE
	if(user?.skill_fail_prob(SKILL_MEDICAL, 40, SKILL_TRAINED)) // holding the mask tight takes practice
		to_chat(user, SPAN_WARNING("Air hisses out around the mask; it isn't sealed!"))
		return FALSE

	var/datum/gas_mixture/breath
	if(tank?.air_contents?.return_pressure() >= BAG_BREATH_PRESSURE)
		var/breath_moles = BAG_BREATH_PRESSURE * STD_BREATH_VOLUME / (R_IDEAL_GAS_EQUATION * tank.air_contents.temperature)
		breath = tank.remove_air(breath_moles)
		breath?.volume = STD_BREATH_VOLUME
	else
		var/datum/gas_mixture/room_air = target.loc?.return_air_for_internal_lifeform()
		breath = room_air?.remove_volume(STD_BREATH_VOLUME)

	. = !lungs.handle_breath(breath, TRUE)
	if(breath)
		target.handle_post_breath(breath)
	if(!.)
		return

	lungs.last_bag_breath = world.time
	if(!lungs.is_bruised()) // torn lungs keep losing air no matter who breathes for them
		target.losebreath = 0
	if(reagents.total_volume)
		reagents.trans_to_mob(target, 1, CHEM_BLOOD)

#undef BAG_BREATH_PRESSURE
