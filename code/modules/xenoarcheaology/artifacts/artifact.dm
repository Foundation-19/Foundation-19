/obj/machinery/artifact
	name = "anomalous artifact"
	desc = "A large anomalous device."
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "ano00"
	var/icon_num = 0
	density = TRUE
	var/datum/artifact_effect/my_effect
	var/datum/artifact_effect/secondary_effect
	var/being_used = 0
	waterproof = FALSE
	var/predefined_icon_num
	var/list/predefined_effects

/obj/machinery/artifact/Initialize()
	. = ..()
	if(islist(predefined_effects) && length(predefined_effects))
		for(var/i = 1 to min(length(predefined_effects), 2))
			var/effecttype = predefined_effects[i]
			if(!ispath(effecttype, /datum/artifact_effect))
				continue
			var/datum/artifact_effect/new_effect = new effecttype(src)
			if(i == 1)
				my_effect = new_effect
			else
				secondary_effect = new_effect
		if(secondary_effect && prob(75))
			secondary_effect.ToggleActivate(0)
		icon_num = isnull(predefined_icon_num) ? rand(0, 11) : predefined_icon_num
		icon_state = "ano[icon_num]0"
		return

	var/effecttype = pick(typesof(/datum/artifact_effect) - /datum/artifact_effect)
	my_effect = new effecttype(src)

	if(prob(75))
		effecttype = pick(typesof(/datum/artifact_effect) - /datum/artifact_effect)
		secondary_effect = new effecttype(src)
		if(prob(75))
			secondary_effect.ToggleActivate(0)

	icon_num = rand(0, 11)
	icon_state = "ano[icon_num]0"
	if(icon_num == 7 || icon_num == 8)
		name = "large crystal"
		desc = pick("It shines faintly as it catches the light.",
		"It appears to have a faint inner glow.",
		"It seems to draw you inward as you look it at.",
		"Something twinkles faintly as you look at it.",
		"It's mesmerizing to behold.")
	else if(icon_num == 9)
		name = "alien computer"
		desc = "It is covered in strange markings."
	else if(icon_num == 10)
		desc = "A large anomalous device, there appear to be some kind of vents in the side."
	else if(icon_num == 11)
		name = "sealed alien pod"
		desc = "A strange alien device."

/obj/machinery/artifact/Destroy()
	QDEL_NULL(my_effect)
	QDEL_NULL(secondary_effect)
	. = ..()

/obj/machinery/artifact/proc/check_triggers(trigger_proc)
	. = FALSE
	for(var/datum/artifact_effect/effect in list(my_effect, secondary_effect))
		if (!effect.trigger)
			return

		var/triggered = call(effect.trigger, trigger_proc)(arglist(args.Copy(2)))
		if(effect.trigger.toggle && triggered)
			effect.ToggleActivate(1)
			. = TRUE
		else if(effect.activated != triggered)
			effect.ToggleActivate(1)
			. = TRUE

		if (. && istype(effect.trigger, /datum/artifact_trigger/touch))
			effect.DoEffectTouch(arglist(args.Copy(2)))

/obj/machinery/artifact/Process()
	var/turf/T = loc
	if(!istype(T)) 	// We're inside a container or on null turf, either way stop processing effects
		return

	if(pulledby)
		check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_touch), pulledby)

	var/datum/gas_mixture/enivonment = T.return_air()
	if(enivonment.return_pressure() >= SOUND_MINIMUM_PRESSURE)
		check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_gas_exposure), enivonment)

	for(var/datum/artifact_effect/effect in list(my_effect, secondary_effect))
		effect.process()

/obj/machinery/artifact/attack_robot(mob/living/user)
	if(!CanPhysicallyInteract(user))
		return
	check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_touch), user)

/obj/machinery/artifact/attack_hand(mob/living/user)
	. = ..()
	user.visible_message("[user] touches \the [src].", "You touch \the [src].")
	check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_touch), user)

/obj/machinery/artifact/attackby(obj/item/W, mob/living/user)
	. = ..()
	check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_hit), W, user)

/obj/machinery/artifact/Bumped(M)
	..()
	check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_bump), M)

/obj/machinery/artifact/bullet_act(obj/item/projectile/P)
	check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_hit), P)

/obj/machinery/artifact/ex_act(severity)
	if(check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_explosion), severity))
		return
	switch(severity)
		if(1)
			qdel(src)
		if(2)
			if (prob(50))
				qdel(src)

/obj/machinery/artifact/Move()
	..()
	if(my_effect)
		my_effect.UpdateMove()
	if(secondary_effect)
		secondary_effect.UpdateMove()

/obj/machinery/artifact/water_act(depth)
	check_triggers(TYPE_PROC_REF(/datum/artifact_trigger, on_water_act), depth)

/obj/machinery/artifact/predefined
	name = "alien artifact"
	desc = "A large alien device."

/obj/machinery/artifact/predefined/hungry_statue
	name = "intricately carved statue"
	desc = "A strange statue."
	predefined_icon_num = 14
	predefined_effects = list(/datum/artifact_effect/animate_anomaly, /datum/artifact_effect/vampire)
