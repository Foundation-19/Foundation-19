/obj/machinery/artifact_test_apparatus
	name = "artifact test apparatus"
	desc = "A device designed to expose anomalous artifacts to controlled stimuli."
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "xenoarch_scanner"
	anchored = TRUE
	density = FALSE
	use_power = POWER_USE_OFF
	uncreated_component_parts = null
	interact_offline = TRUE
	var/last_reading = ""
	var/last_strength = null

/obj/machinery/artifact_test_apparatus/proc/get_targets()
	var/list/targets = list()
	var/turf/T = get_turf(src)
	if(!T)
		return targets
	for(var/obj/machinery/anomalous_artifact/A in T)
		if(!QDELETED(A) && A.artifact_core)
			targets += A
	return targets

/obj/machinery/artifact_test_apparatus/proc/has_targets(mob/user)
	if(length(get_targets()))
		return TRUE
	if(user)
		to_chat(user, SPAN_WARNING("No anomalous artifact is placed on \the [src]."))
	return FALSE

/obj/machinery/artifact_test_apparatus/interface_interact(mob/user)
	interact_with(user)
	return TRUE

/obj/machinery/artifact_test_apparatus/proc/interact_with(mob/user)
	return

/obj/machinery/artifact_test_apparatus/examine(mob/user)
	. = ..()
	if(!isnull(last_strength))
		. += SPAN_NOTICE("Last test strength: [last_strength].")
	if(last_reading)
		. += SPAN_NOTICE("Last reading: [last_reading]")

/obj/machinery/artifact_test_apparatus/impact_pad
	name = "impact sensor pad"
	desc = "A floor pad that measures the physical reactions of artifacts placed on it and can deliver a calibrated strike."
	color = "#cc9966"
	var/last_impact = 0

/obj/machinery/artifact_test_apparatus/impact_pad/interact_with(mob/user)
	if(!has_targets(user))
		return
	var/list/options = list("Measure impact response", "Strike (5)", "Strike (20)", "Strike (50)", "Strike (100)", "Cancel")
	var/choice = tgui_input_list(user, "Select an action:", "Impact Pad", options)
	if(!choice || choice == "Cancel")
		return
	if(choice == "Measure impact response")
		measure(user)
		return
	var/strength = 0
	switch(choice)
		if("Strike (5)")
			strength = 5
		if("Strike (20)")
			strength = 20
		if("Strike (50)")
			strength = 50
		if("Strike (100)")
			strength = 100
	if(strength <= 0)
		return
	apply_strike(user, strength)

/obj/machinery/artifact_test_apparatus/impact_pad/proc/apply_strike(mob/user, strength)
	if(!has_targets(user))
		return
	var/turf/T = get_turf(src)
	if(T)
		T.visible_message(SPAN_NOTICE("\The [src] delivers a sharp mechanical blow!"))
	playsound(T || src, 'sounds/items/Deconstruct.ogg', 50, 1)
	last_strength = strength
	last_impact = strength
	for(var/obj/machinery/anomalous_artifact/A in get_targets())
		A.artifact_stimulus("force", strength)
	measure(user)

/obj/machinery/artifact_test_apparatus/impact_pad/proc/get_impact_reading(datum/artifact_core/AC, force)
	var/amplitude = force * AC.react_mpct[1]
	var/frequency = force * AC.react_mpct[2]
	if(frequency != 0 && length(AC.faults))
		var/fault_pad = max(1, round(length(AC.faults) / 2))
		frequency += rand(fault_pad, length(AC.faults) * 2)
	if(AC.origin && AC.origin.name == "eldritch" && prob(25))
		amplitude *= 5
		frequency *= 5
	return "vibration amplitude [amplitude], frequency [frequency]"

/obj/machinery/artifact_test_apparatus/impact_pad/proc/measure(mob/user)
	var/list/targets = get_targets()
	if(!length(targets))
		return
	var/obj/machinery/anomalous_artifact/A = targets[1]
	if(!A || !A.artifact_core)
		return
	var/datum/artifact_core/AC = A.artifact_core
	var/strength = last_strength ? last_strength : 10
	last_reading = get_impact_reading(AC, strength)
	to_chat(user, SPAN_NOTICE("\The [src] reports: [last_reading]"))

/obj/machinery/artifact_test_apparatus/impact_pad/proc/sense_impact(obj/machinery/anomalous_artifact/A, damage)
	if(!A || !A.artifact_core)
		return
	last_impact = damage
	last_strength = damage
	var/datum/artifact_core/AC = A.artifact_core
	last_reading = get_impact_reading(AC, damage)
	var/turf/T = get_turf(src)
	if(T)
		T.visible_message(SPAN_NOTICE("\The [src] reports: [last_reading]"))

/obj/machinery/artifact_test_apparatus/electrobox
	name = "electrobox"
	desc = "A grounded cage that exposes artifacts to a controlled electrical discharge and measures their reaction."
	color = "#99ccff"
	var/list/strengths = list(5, 50, 250, 1000, 2500, 5000)

/obj/machinery/artifact_test_apparatus/electrobox/interact_with(mob/user)
	if(!has_targets(user))
		return
	var/choice = tgui_input_list(user, "Select discharge strength:", "Electrobox", strengths)
	if(!choice)
		return
	var/turf/T = get_turf(src)
	if(T)
		T.visible_message(SPAN_ALERT("\The [src] crackles and discharges [choice] watts!"))
	var/datum/effect/effect/system/spark_spread/sparks = new /datum/effect/effect/system/spark_spread()
	sparks.set_up(4, 1, T || get_turf(src))
	sparks.start()
	playsound(T || src, 'sounds/effects/sparks1.ogg', 60, 1)
	last_strength = choice
	var/list/targets = get_targets()
	for(var/obj/machinery/anomalous_artifact/A in targets)
		A.artifact_stimulus("elec", choice)
	var/obj/machinery/anomalous_artifact/A = length(targets) ? targets[1] : null
	if(A && A.artifact_core)
		var/datum/artifact_core/AC = A.artifact_core
		var/current = choice * AC.react_elec[1]
		var/capacity = AC.react_elec[2]
		var/interference = AC.react_elec[3]
		if(AC.origin && AC.origin.name == "eldritch" && prob(25))
			interference += rand(-7, 7)
		last_reading = "current [current], capacity [capacity], interference [interference]"
		to_chat(user, SPAN_NOTICE("\The [src] reports: [last_reading]"))

/obj/machinery/artifact_test_apparatus/xray
	name = "x-ray scanner"
	desc = "Performs radiography on an artifact placed on it, revealing its internal structure, while exposing it to a low dose of radiation."
	color = "#99ff99"

/obj/machinery/artifact_test_apparatus/xray/interact_with(mob/user)
	if(!has_targets(user))
		return
	var/strength = tgui_input_number(user, "Select radiation strength (1-10):", "X-Ray Scanner", 1, 10, 1)
	if(!strength)
		return
	strength = clamp(round(strength), 1, 10)
	last_strength = strength * 10
	scan(user, strength)

/obj/machinery/artifact_test_apparatus/xray/proc/scan(mob/user, rad_strength)
	var/list/targets = get_targets()
	if(!length(targets))
		return
	var/obj/machinery/anomalous_artifact/A = targets[1]
	var/datum/artifact_core/AC = A.artifact_core
	if(!AC)
		return
	var/turf/T = get_turf(src)
	if(T)
		T.visible_message(SPAN_NOTICE("\The [src] hums as it scans \the [A]."))
	playsound(T || src, 'sounds/machines/chime.ogg', 50, 1)
	var/density = AC.react_xray[1]
	var/consistency = AC.react_xray[2]
	var/integrity = AC.react_xray[3]
	var/responsive = AC.react_xray[4]
	var/features = AC.react_xray[5]
	if(AC.origin)
		switch(AC.origin.name)
			if("eldritch")
				if(prob(33))
					var/rv = rand(2, 6)
					if(prob(50))
						density *= rv
					else
						density /= rv
				if(prob(6))
					density = 666
				if(prob(20))
					consistency *= rand(2, 6)
				if(prob(33))
					var/iv = rand(2, 4)
					if(prob(50))
						integrity *= iv
					else
						integrity /= iv
				if(prob(33))
					responsive += rand(-2, 2)
				if(prob(6))
					features = "ERROR"
			if("martian")
				consistency = min(consistency, 85)
				integrity = min(integrity, 80)
				responsive -= 3
				features += ", ORGANIC"
	integrity -= 7 * length(AC.faults)
	var/response_label = "NO RESPONSE"
	if(responsive <= rad_strength)
		response_label = "WEAK RESPONSE"
	if(AC.get_trigger_by_string("radiate"))
		if(response_label == "WEAK RESPONSE")
			response_label = "POWERFUL RESPONSE"
		else
			response_label = "STRONG RESPONSE"
	var/integrity_label = "[integrity]"
	if(integrity < 0)
		integrity_label = "< 1"
	last_reading = "density [density], consistency [consistency], integrity [integrity_label], response [response_label], traits [features]"
	to_chat(user, SPAN_NOTICE("\The [src] reports: [last_reading]"))
	A.artifact_stimulus("radiate", rad_strength)

/obj/machinery/artifact_test_apparatus/heater
	name = "heater plate"
	desc = "A heated plate that exposes artifacts to controlled temperatures and measures their thermal response."
	color = "#ff9966"
	var/min_temp = 200
	var/max_temp = 1000

/obj/machinery/artifact_test_apparatus/heater/interact_with(mob/user)
	if(!has_targets(user))
		return
	var/temp = tgui_input_number(user, "Select target temperature in Kelvin ([min_temp] - [max_temp]):", "Heater Plate", 310, max_temp, min_temp)
	if(!temp)
		return
	temp = clamp(round(temp), min_temp, max_temp)
	last_strength = temp
	var/turf/T = get_turf(src)
	if(T)
		T.visible_message(SPAN_NOTICE("\The [src] glows cherry-red as it heats to [temp] K."))
	playsound(T || src, 'sounds/effects/fastbeep.ogg', 35, 1)
	var/list/targets = get_targets()
	for(var/obj/machinery/anomalous_artifact/A in targets)
		A.artifact_stimulus("heat", temp)
	var/obj/machinery/anomalous_artifact/A = length(targets) ? targets[1] : null
	if(A && A.artifact_core)
		var/datum/artifact_core/AC = A.artifact_core
		var/resonance = "none detected"
		for(var/datum/artifact_core_trigger/AT in AC.triggers)
			if(AT.stimulus_required == "heat" && AT.check_hint(temp))
				resonance = "faint resonance"
				break
		last_reading = "thermal response [AC.react_heat[1]] ([AC.react_heat[2]]), [resonance]"
		to_chat(user, SPAN_NOTICE("\The [src] reports: [last_reading]"))

/obj/machinery/artifact_test_apparatus/gas_sensor
	name = "gas sensor"
	desc = "A floor sensor that reports the composition and temperature of the air around an artifact."
	color = "#9999ff"

/obj/machinery/artifact_test_apparatus/gas_sensor/interact_with(mob/user)
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/datum/gas_mixture/air = T.return_air()
	if(!air)
		to_chat(user, SPAN_WARNING("\The [src] cannot read the atmosphere here."))
		return
	var/total_moles = max(air.total_moles, 1)
	var/list/parts = list()
	for(var/gas_id in list(GAS_OXYGEN, GAS_NITROGEN, GAS_CO2, GAS_PHORON))
		var/amount = air.gas[gas_id]
		if(isnum(amount) && amount > 0)
			parts += "[gas_id] [round(100 * amount / total_moles, 0.1)]%"
	var/out = "pressure [round(air.return_pressure(), 0.1)] kPa, temperature [round(air.temperature, 0.1)] K"
	if(length(parts))
		out += ", composition [parts.Join(", ")]"
	last_reading = out
	to_chat(user, SPAN_NOTICE("\The [src] reports: [last_reading]"))

/obj/machinery/artifact_test_apparatus/laser_emitter
	name = "laser emitter"
	desc = "Emits a calibrated laser beam for testing artifact responses. Point it at an artifact or a laser receiver."
	color = "#ff6666"
	var/max_strength = 5

/obj/machinery/artifact_test_apparatus/laser_emitter/interact_with(mob/user)
	var/strength = tgui_input_number(user, "Select laser strength (1-[max_strength]):", "Laser Emitter", 1, max_strength, 1)
	if(!strength)
		return
	strength = clamp(round(strength), 1, max_strength)
	fire_laser(user, strength)

/obj/machinery/artifact_test_apparatus/laser_emitter/proc/fire_laser(mob/user, strength)
	last_strength = strength
	var/turf/current = get_turf(src)
	if(!current)
		return
	var/turf/T = get_step(current, dir)
	if(!T)
		to_chat(user, SPAN_WARNING("\The [src] has nothing to aim at."))
		return
	to_chat(user, SPAN_NOTICE("\The [src] fires a laser beam at strength [strength]."))
	playsound(current, 'sounds/effects/sparks1.ogg', 45, 1)
	var/turf/T_hit = T
	var/tiles = 0
	var/attenuated = FALSE
	while(T_hit && tiles < 12)
		tiles++
		var/hit_something = FALSE
		for(var/obj/machinery/anomalous_artifact/A in T_hit)
			if(!A.artifact_core)
				continue
			hit_something = TRUE
			var/heat_strength = 310 + (strength * 200)
			A.artifact_stimulus("heat", heat_strength)
			attenuated = TRUE
		for(var/obj/machinery/artifact_test_apparatus/laser_receiver/R in T_hit)
			R.receive_beam(user, strength, attenuated)
			return
		if(T_hit.density && !hit_something)
			break
		if(hit_something && prob(50 + strength * 10))
			break
		T_hit = get_step(T_hit, dir)
	if(!attenuated && T_hit)
		to_chat(user, SPAN_NOTICE("The beam hits \the [T_hit] and dissipates."))

/obj/machinery/artifact_test_apparatus/laser_receiver
	name = "laser receiver"
	desc = "Catches a laser beam and analyses how it was changed since emission."
	color = "#ff99ff"

/obj/machinery/artifact_test_apparatus/laser_receiver/proc/receive_beam(mob/user, strength, attenuated)
	last_strength = strength
	if(attenuated)
		last_reading = "beam strength [strength], detected obstruction along the beam path"
	else
		last_reading = "beam strength [strength], clean signal"
	var/turf/T = get_turf(src)
	if(T)
		T.visible_message(SPAN_NOTICE("\The [src] reports: [last_reading]"))
	if(user)
		to_chat(user, SPAN_NOTICE("\The [src] reports: [last_reading]"))
