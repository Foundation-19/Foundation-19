/datum/artifact_core/heatwave
	type_name = "Heat Surge"
	rarity_weight = 365
	valid_origins = list("ancient", "eldritch", "precursor")
	valid_triggers = list(
		/datum/artifact_core_trigger/force,
		/datum/artifact_core_trigger/radiation,
		/datum/artifact_core_trigger/carbon_touch,
		/datum/artifact_core_trigger/silicon_touch,
		/datum/artifact_core_trigger/heat
	)
	activ_text = "erupts into a column of roaring flame!"
	deact_text = "smothers its flames."
	react_xray = list(12, 35, 85, 5, "POROUS")
	examine_hint = "It is covered in very conspicuous scorched markings."
	var/fire_range = 4
	var/temperature = 7000
	var/recharge_time = 20 SECONDS
	var/next_burst = 0

/datum/artifact_core/heatwave/New()
	..()
	fire_range = rand(2, 6)
	temperature = rand(4000, 8900)
	if(prob(25))
		fire_range = rand(2, 10)
		temperature = rand(1000, 10000)
	recharge_time = rand(10, 30) SECONDS

/datum/artifact_core/heatwave/may_activate(obj/machinery/anomalous_artifact/O)
	if(!..())
		return FALSE
	if(world.time < next_burst)
		if(O)
			O.visible_message(SPAN_WARNING("\The [O] shudders but nothing happens!"))
		return FALSE
	return TRUE

/datum/artifact_core/heatwave/effect_activate(obj/machinery/anomalous_artifact/O)
	if(..())
		return
	var/turf/T = get_turf(O)
	if(!T)
		return
	O.visible_message(SPAN_DANGER("<b>\The [O] erupts into a huge column of flames!</b>"))
	playsound(T, 'sounds/effects/Explosion1.ogg', 60, 1)
	for(var/turf/affected in range(fire_range, T))
		affected.hotspot_expose(max(temperature, 700), 200)
	for(var/mob/living/L in range(fire_range, T))
		L.adjust_fire_stacks(3)
		L.IgniteMob()
		shake_camera(L, 5, 4)
	next_burst = world.time + recharge_time
	addtimer(CALLBACK(src, PROC_REF(finish_burst), O), 3 SECONDS)

/datum/artifact_core/heatwave/proc/finish_burst(obj/machinery/anomalous_artifact/O)
	if(!QDELETED(O))
		O.artifact_deactivate()

/datum/artifact_core/lamp
	type_name = "Light Emitter"
	rarity_weight = 450
	valid_origins = list("martian", "wizard", "precursor")
	valid_triggers = list(
		/datum/artifact_core_trigger/force,
		/datum/artifact_core_trigger/electric,
		/datum/artifact_core_trigger/heat,
		/datum/artifact_core_trigger/radiation,
		/datum/artifact_core_trigger/carbon_touch,
		/datum/artifact_core_trigger/silicon_touch
	)
	activ_text = "begins to emit a steady light!"
	deact_text = "goes dark and quiet."
	react_xray = list(10, 90, 90, 11, "NONE")
	var/light_brightness = 1
	var/light_range = 6
	var/light_color = "#ffffff"

/datum/artifact_core/lamp/New()
	..()
	light_brightness = max(0.5, rand(5, 10) / 10)
	light_range = rand(4, 9)
	light_color = rgb(rand(80, 255), rand(80, 255), rand(80, 255))

/datum/artifact_core/lamp/effect_activate(obj/machinery/anomalous_artifact/O)
	if(..())
		return
	if(!O)
		return
	O.anchored = TRUE
	O.set_light(light_brightness, 1, light_range, l_color = light_color)
	playsound(O, 'sounds/machines/chime.ogg', 40, 1)

/datum/artifact_core/lamp/effect_deactivate(obj/machinery/anomalous_artifact/O)
	if(..())
		return
	if(!O)
		return
	O.anchored = FALSE
	O.set_light(0)
	playsound(O, 'sounds/machines/buzz-two.ogg', 40, 1)

/datum/artifact_core/injector
	type_name = "Reagent Injector"
	rarity_weight = 350
	valid_origins = list("ancient", "martian", "eldritch", "precursor")
	valid_triggers = list(
		/datum/artifact_core_trigger/force,
		/datum/artifact_core_trigger/electric,
		/datum/artifact_core_trigger/heat,
		/datum/artifact_core_trigger/radiation,
		/datum/artifact_core_trigger/carbon_touch,
		/datum/artifact_core_trigger/silicon_touch
	)
	activ_text = "opens up, revealing an array of strange needles!"
	deact_text = "closes itself up."
	react_xray = list(8, 60, 75, 11, "SEGMENTED")
	var/list/reagent_types = list()
	var/injection_amount = 10
	var/recharge_time = 0
	var/recharging = FALSE

/datum/artifact_core/injector/New()
	..()
	injection_amount = rand(3, 25)
	recharge_time = rand(10, 60) SECONDS
	if(prob(10))
		recharge_time = 0

/datum/artifact_core/injector/post_setup()
	..()
	var/list/medicine_pool = list(
		/datum/reagent/medicine/bicaridine,
		/datum/reagent/medicine/kelotane,
		/datum/reagent/medicine/dylovene,
		/datum/reagent/medicine/dexalin,
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/tricordrazine,
		/datum/reagent/medicine/stimulant
	)
	var/list/toxin_pool = list(
		/datum/reagent/toxin,
		/datum/reagent/toxin/chlorine,
		/datum/reagent/toxin/phoron,
		/datum/reagent/toxin/plasticide,
		/datum/reagent/medicine/painkiller/tramadol,
		/datum/reagent/medicine/antidepressant/paroxetine,
		/datum/reagent/ethanol/vodka
	)
	var/list/ancient_pool = list(
		/datum/reagent/medicine/hyronalin,
		/datum/reagent/medicine/dexalin,
		/datum/reagent/medicine/alkysine,
		/datum/reagent/medicine/stimulant,
		/datum/reagent/toxin/plasticide,
		/datum/reagent/toxin/chlorine
	)
	var/list/pool = medicine_pool + toxin_pool
	if(origin)
		switch(origin.name)
			if("martian")
				pool = medicine_pool
			if("eldritch")
				pool = toxin_pool
			if("ancient")
				pool = ancient_pool
	reagent_types = list()
	var/loops = rand(1, 3)
	while(loops > 0)
		loops--
		reagent_types += pick(pool)

/datum/artifact_core/injector/effect_touch(obj/machinery/anomalous_artifact/O, mob/living/user)
	if(..())
		return
	if(!user || !iscarbon(user))
		return
	var/mob/living/carbon/C = user
	if(!C.reagents || !length(reagent_types))
		return
	if(recharging)
		to_chat(C, SPAN_WARNING("\The [O] clicks but nothing happens."))
		return
	var/turf/T = get_turf(O)
	if(T)
		T.visible_message(SPAN_ALERT("\The [O] jabs [user] with a needle and injects something!"))
	playsound(T || O, 'sounds/effects/fastbeep.ogg', 40, 1)
	for(var/reagent_type in reagent_types)
		if(QDELETED(C) || !C.reagents)
			break
		C.reagents.add_reagent(reagent_type, injection_amount)
	O.artifact_fault_used(C)
	if(recharge_time > 0)
		recharging = TRUE
		addtimer(CALLBACK(src, PROC_REF(finish_recharge), O), recharge_time)

/datum/artifact_core/injector/proc/finish_recharge(obj/machinery/anomalous_artifact/O)
	recharging = FALSE
	if(!QDELETED(O))
		var/turf/T = get_turf(O)
		if(T)
			T.visible_message(SPAN_NOTICE("<b>\The [O]</b> fills its needles again."))

/datum/artifact_core/flinger
	type_name = "Launcher"
	rarity_weight = 350
	valid_origins = list("martian", "precursor", "wizard", "eldritch", "ancient")
	valid_triggers = list(
		/datum/artifact_core_trigger/force,
		/datum/artifact_core_trigger/electric,
		/datum/artifact_core_trigger/heat,
		/datum/artifact_core_trigger/radiation,
		/datum/artifact_core_trigger/carbon_touch
	)
	activ_text = "begins to build tension."
	deact_text = "relaxes."
	react_xray = list(11, 70, 90, 9, "FIBROUS")
	var/fling_range = 1
	var/throw_speed = 3
	var/recharge_time = 10 SECONDS
	var/recharging = FALSE
	var/random_dir_every_time = TRUE

/datum/artifact_core/flinger/New()
	..()
	fling_range = rand(1, 15)
	if(prob(25))
		random_dir_every_time = FALSE
	recharge_time = rand(1, 10) SECONDS
	if(prob(5))
		recharge_time = 0

/datum/artifact_core/flinger/effect_touch(obj/machinery/anomalous_artifact/O, mob/living/user)
	if(..())
		return
	if(!user || !isturf(user.loc))
		return
	if(recharging)
		to_chat(user, SPAN_NOTICE("\The [O] twitches, but nothing else happens."))
		return
	var/turf/T = get_turf(O)
	if(T)
		T.visible_message(SPAN_NOTICE("<b>\The [O]</b> lunges!"))
	playsound(T || O, 'sounds/effects/fastbeep.ogg', 50, 1)
	var/throw_dir = get_dir(O, user)
	if(random_dir_every_time || !throw_dir)
		throw_dir = pick(GLOB.cardinal)
	var/turf/target = get_edge_target_turf(user, throw_dir)
	if(target)
		user.throw_at(target, fling_range, throw_speed)
	O.artifact_fault_used(user)
	if(recharge_time > 0)
		recharging = TRUE
		addtimer(CALLBACK(src, PROC_REF(tension_again), O), recharge_time)

/datum/artifact_core/flinger/proc/tension_again(obj/machinery/anomalous_artifact/O)
	recharging = FALSE
	if(!QDELETED(O))
		var/turf/T = get_turf(O)
		if(T)
			T.visible_message(SPAN_NOTICE("<b>\The [O]</b> tenses up again!"))

/datum/artifact_core/recaller
	type_name = "Recaller"
	rarity_weight = 450
	valid_origins = list("wizard", "eldritch", "precursor")
	valid_triggers = list(
		/datum/artifact_core_trigger/force,
		/datum/artifact_core_trigger/electric,
		/datum/artifact_core_trigger/heat,
		/datum/artifact_core_trigger/radiation,
		/datum/artifact_core_trigger/carbon_touch,
		/datum/artifact_core_trigger/silicon_touch
	)
	react_xray = list(15, 75, 90, 3, "ANOMALOUS")
	var/recall_delay = 10 SECONDS
	var/list/pending_recalls = list()

/datum/artifact_core/recaller/New()
	..()
	recall_delay = rand(5, 60) SECONDS

/datum/artifact_core/recaller/effect_touch(obj/machinery/anomalous_artifact/O, mob/living/user)
	if(..())
		return
	if(!user || !ismob(user))
		return
	var/weakref/user_ref = weakref(user)
	if(!user_ref || (user_ref in pending_recalls))
		return
	pending_recalls += user_ref
	to_chat(user, SPAN_WARNING("You feel a strange pull at your core."))
	var/turf/T = get_turf(O)
	playsound(T || O, 'sounds/effects/fastbeep.ogg', 40, 1)
	O.artifact_fault_used(user)
	addtimer(CALLBACK(src, PROC_REF(recall_mob), user_ref, weakref(O)), recall_delay)

/datum/artifact_core/recaller/proc/recall_mob(weakref/user_ref, weakref/artifact_ref)
	pending_recalls -= user_ref
	if(QDELETED(src) || !user_ref)
		return
	var/mob/living/M = user_ref.resolve()
	var/obj/machinery/anomalous_artifact/O = artifact_ref ? artifact_ref.resolve() : null
	if(!istype(M) || !istype(O) || !activated || QDELETED(O) || O.artifact_core != src)
		return
	var/turf/T = get_turf(O)
	if(!T)
		return
	M.visible_message(SPAN_ALERT("<b>\The [M]</b> is suddenly pulled through space!"))
	playsound(M, 'sounds/effects/fastbeep.ogg', 50, 1)
	M.forceMove(T)
	O.artifact_fault_used(M)

/datum/artifact_core/mutator
	type_name = "Mutagenic Field"
	rarity_weight = 200
	valid_origins = list("martian", "wizard", "eldritch", "precursor")
	valid_triggers = list(
		/datum/artifact_core_trigger/force,
		/datum/artifact_core_trigger/electric,
		/datum/artifact_core_trigger/heat,
		/datum/artifact_core_trigger/radiation,
		/datum/artifact_core_trigger/carbon_touch,
		/datum/artifact_core_trigger/silicon_touch
	)
	activ_text = "begins glowing with an eerie light!"
	deact_text = "falls dark and quiet."
	react_xray = list(10, 90, 80, 10, "NONE")
	var/mutation_granted = null
	var/mutation_time = 0
	var/recharge_time = 30 SECONDS
	var/ready = TRUE
	var/list/mutation_pool = list(
		MUTATION_XRAY,
		MUTATION_COLD_RESISTANCE,
		MUTATION_LASER,
		MUTATION_HEAL,
		MUTATION_SPACERES,
		MUTATION_CLUMSY,
		MUTATION_HULK
	)

/datum/artifact_core/mutator/New()
	..()
	mutation_granted = pick(mutation_pool)
	mutation_time = rand(30, 180) SECONDS
	if(prob(5))
		mutation_time = 0
	recharge_time = rand(30, 120) SECONDS
	if(prob(5))
		recharge_time = 0

/datum/artifact_core/mutator/effect_touch(obj/machinery/anomalous_artifact/O, mob/living/user)
	if(..())
		return
	if(!user || !ishuman(user) || !ready || !mutation_granted)
		return
	if(mutation_granted in user.mutations)
		to_chat(user, SPAN_NOTICE("You already feel altered by \the [O]."))
		return
	var/turf/T = get_turf(O)
	if(T)
		T.visible_message(SPAN_ALERT("<b>\The [O]</b> envelops [user] in a strange light!"))
	playsound(T || O, 'sounds/effects/fastbeep.ogg', 50, 1)
	user.mutations.Add(mutation_granted)
	user.update_mutations()
	O.artifact_fault_used(user)
	ready = FALSE
	var/weakref/user_ref = weakref(user)
	var/this_mutation = mutation_granted
	var/effect_time = mutation_time > 0 ? mutation_time : rand(60, 300) SECONDS
	addtimer(CALLBACK(src, PROC_REF(remove_mutation), user_ref, this_mutation), effect_time)
	if(recharge_time > 0)
		addtimer(CALLBACK(src, PROC_REF(glow_again), O), recharge_time)

/datum/artifact_core/mutator/proc/remove_mutation(weakref/user_ref, mutation_id)
	var/mob/living/M = user_ref ? user_ref.resolve() : null
	if(!istype(M))
		return
	M.mutations.Remove(mutation_id)
	M.update_mutations()
	if(M.client)
		to_chat(M, SPAN_NOTICE("The strange alteration fades from your body."))

/datum/artifact_core/mutator/proc/glow_again(obj/machinery/anomalous_artifact/O)
	ready = TRUE
	if(!QDELETED(O) && activated)
		var/turf/T = get_turf(O)
		if(T)
			T.visible_message(SPAN_NOTICE("<b>\The [O]</b> begins to glow again."))
