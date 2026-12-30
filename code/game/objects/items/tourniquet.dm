// how long a tourniquet can stay on before the limb starts to hurt
#define TOURNIQUET_SAFE_TIME (10 MINUTES)
// how much of the bleeding gets past it
#define TOURNIQUET_BLEED_TIGHT 0.2
#define TOURNIQUET_BLEED_LOOSE 0.5

/obj/item/tourniquet
	name = "tourniquet"
	desc = "A strap with a windlass. Slows bleeding from the limb it's tightened on, stops most cut arteries and makes veins easier to find. Don't leave it on for more than ten minutes."
	icon = 'icons/obj/emergency_medicine.dmi'
	icon_state = "tourniquet"
	item_state = "brutepack"
	w_class = ITEM_SIZE_SMALL
	matter = list(MATERIAL_PLASTIC = 250)
	origin_tech = list(TECH_BIO = 1)
	/// How much of the limb's bleeding gets past it; depends on who put it on.
	var/bleed_mult = TOURNIQUET_BLEED_TIGHT
	/// Timer for the next ache in the limb it's on.
	var/ache_timer

/obj/item/tourniquet/Destroy()
	var/obj/item/organ/external/limb = loc
	if(istype(limb) && limb.tourniquet == src)
		limb.tourniquet = null
	return ..()

/obj/item/tourniquet/attack(mob/living/carbon/human/target, mob/living/user)
	if(!istype(target) || user.a_intent == I_HURT)
		return ..()

	var/limb_tag
	switch(user.zone_sel?.selecting)
		if(BP_R_ARM, BP_R_HAND)
			limb_tag = BP_R_ARM
		if(BP_L_ARM, BP_L_HAND)
			limb_tag = BP_L_ARM
		if(BP_R_LEG, BP_R_FOOT)
			limb_tag = BP_R_LEG
		if(BP_L_LEG, BP_L_FOOT)
			limb_tag = BP_L_LEG
		else
			to_chat(user, SPAN_WARNING("\The [src] only goes on an arm or a leg."))
			return TRUE

	var/obj/item/organ/external/limb = target.get_organ(limb_tag)
	if(!limb || BP_IS_ROBOTIC(limb))
		to_chat(user, SPAN_WARNING("There's nothing there to tighten \the [src] on."))
		return TRUE
	if(limb.tourniquet)
		to_chat(user, SPAN_WARNING("There's already \a [limb.tourniquet] on \the [target]'s [limb.name]."))
		return TRUE

	if(!user.can_treat(target, SKILL_MIN, limb_tag))
		return TRUE

	user.visible_message(SPAN_NOTICE("\The [user] starts tightening \the [src] on \the [target]'s [limb.name]."), SPAN_NOTICE("You start tightening \the [src] on \the [target]'s [limb.name]."))
	if(!user.do_skilled(3 SECONDS, SKILL_MEDICAL, target))
		return TRUE
	if(limb.tourniquet || limb.owner != target || !user.Adjacent(target) || !user.unEquip(src, limb))
		return TRUE

	put_on(limb, user)
	user.visible_message(SPAN_NOTICE("\The [user] tightens \the [src] on \the [target]'s [limb.name]."), SPAN_NOTICE("You tighten \the [src] on \the [target]'s [limb.name]."))
	if(bleed_mult > TOURNIQUET_BLEED_TIGHT)
		to_chat(user, SPAN_WARNING("It doesn't feel quite tight enough. Someone with medical training could do better."))
	target.custom_pain(SPAN_WARNING("\The [src] squeezes your [limb.name]."), 10, TRUE, limb)
	return TRUE

/obj/item/tourniquet/proc/put_on(obj/item/organ/external/limb, mob/living/user)
	forceMove(limb)
	limb.tourniquet = src
	if(!user.skill_check(SKILL_MEDICAL, SKILL_BASIC))
		bleed_mult = TOURNIQUET_BLEED_LOOSE
		name = "loose [initial(name)]"
	add_verb(limb.owner, /mob/living/carbon/human/proc/remove_limb_devices)
	ache_timer = addtimer(CALLBACK(src, PROC_REF(ache)), TOURNIQUET_SAFE_TIME, TIMER_STOPPABLE)

// hurts once a minute after it's been on for too long
/obj/item/tourniquet/proc/ache()
	ache_timer = null
	var/obj/item/organ/external/limb = loc
	if(!istype(limb) || !limb.owner)
		return

	limb.owner.custom_pain(SPAN_DANGER("Your [limb.name] throbs under \the [src]!"), 40, TRUE, limb)
	ache_timer = addtimer(CALLBACK(src, PROC_REF(ache)), 1 MINUTE, TIMER_STOPPABLE)

// loosens it; a user gets it in hand, otherwise it drops
/obj/item/tourniquet/proc/take_off(mob/user)
	var/obj/item/organ/external/limb = loc
	if(!istype(limb))
		return
	if(ache_timer)
		deltimer(ache_timer)
		ache_timer = null

	limb.tourniquet = null
	bleed_mult = initial(bleed_mult)
	name = initial(name)
	dropInto(limb.owner ? limb.owner.loc : limb.loc)
	if(user)
		user.visible_message(SPAN_NOTICE("\The [user] takes \the [src] off [limb.owner ? "\the [limb.owner]'s " : ""][limb.name]."), SPAN_NOTICE("You take \the [src] off [limb.owner ? "\the [limb.owner]'s " : ""][limb.name]."))
		user.put_in_hands(src)

#undef TOURNIQUET_SAFE_TIME
#undef TOURNIQUET_BLEED_TIGHT
#undef TOURNIQUET_BLEED_LOOSE
