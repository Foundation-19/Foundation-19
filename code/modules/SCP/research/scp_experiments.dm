GLOBAL_LIST_INIT(scp_experiment_typepaths, list(
	/datum/scp_experiment/baseline_observation,
	/datum/scp_experiment/field_interaction,
	/datum/scp_experiment/instrumented_assay,
	/datum/scp_experiment/controlled_exposure,
	/datum/scp_experiment/stress_assay,
	/datum/scp_experiment/cross_anomaly_test,
	/datum/scp_experiment/scp173_blink_audit,
	/datum/scp_experiment/scp682_regeneration,
	/datum/scp_experiment/scp939_vocal_analysis,
	/datum/scp_experiment/scp049_cure_analysis,
	/datum/scp_experiment/scp096_facial_audit,
	/datum/scp_experiment/scp106_corrosion_trial,
	/datum/scp_experiment/scp966_sleep_study,
	/datum/scp_experiment/scp999_tactile_study,
	/datum/scp_experiment/scp3199_reproductive,
	/datum/scp_experiment/scp247_affection_threshold,
	/datum/scp_experiment/scp1507_flock_dynamics,
	/datum/scp_experiment/scp082_isolation_trial,
	/datum/scp_experiment/scp079_subsystem_interrogation,
	/datum/scp_experiment/containment_audit,
	/datum/scp_experiment/scp457_combustion_assay,
	/datum/scp_experiment/scp1048_assembly_study,
	/datum/scp_experiment/scp610_infection_assay,
	/datum/scp_experiment/scp343_compliance_interview,
	/datum/scp_experiment/scp2427_starvation_study,
))

GLOBAL_LIST_EMPTY(scp_experiment_registry)

/proc/ensure_scp_experiments()
	if(length(GLOB.scp_experiment_registry))
		return
	for(var/experiment_type in GLOB.scp_experiment_typepaths)
		var/datum/scp_experiment/experiment = new experiment_type
		GLOB.scp_experiment_registry[experiment.id] = experiment

/proc/scp_experiment_get(experiment_id)
	ensure_scp_experiments()
	return GLOB.scp_experiment_registry[experiment_id]

/proc/scp_experiments_for(designation)
	ensure_scp_experiments()
	var/list/out = list()
	for(var/experiment_id in GLOB.scp_experiment_registry)
		var/datum/scp_experiment/experiment = GLOB.scp_experiment_registry[experiment_id]
		if(!experiment.designation || experiment.designation == designation)
			out += experiment
	return out

/proc/scp_researcher_has_tool(mob/living/carbon/human/user, tool_type)
	if(!ishuman(user) || !ispath(tool_type))
		return FALSE
	return istype(user.get_active_hand(), tool_type) || istype(user.get_inactive_hand(), tool_type)

/proc/scp_second_scp_in_range(designation, range_val = 8)
	if(!GLOB.scp_research_tracker)
		return FALSE
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research(designation)
	var/atom/first = research && research.parent ? research.parent.parent : null
	if(!first)
		return FALSE
	for(var/atom/A in GLOB.SCP_list)
		if(!A || QDELETED(A) || A == first)
			continue
		if(!A.SCP || !A.SCP.designation || A.SCP.designation == designation)
			continue
		if(isliving(A))
			var/mob/living/L = A
			if(L.stat == DEAD)
				continue
		if(A.z == first.z && get_dist(A, first) <= range_val)
			return TRUE
	return FALSE

/datum/scp_experiment
	var/id = "experiment"
	var/name = "Experiment"
	var/description = ""
	var/designation = null
	var/required_tier = SCP_RESEARCH_NONE
	var/subject_required = FALSE
	var/requires_tool = null
	var/second_scp_required = FALSE
	var/second_scp_range = 8
	var/test_category = null
	var/risk = "low"
	var/points = 25
	var/duration = 60 SECONDS
	var/cooldown = 5 MINUTES
	var/insight_trigger = null
	var/steps = 3
	var/list/step_names = list("Setup", "Procedure", "Analysis")

/datum/scp_experiment/proc/equipment_label()
	if(requires_tool == /obj/item/device/scp_anomaly_scanner)
		return "an anomalous object scanner"
	if(requires_tool == /obj/item/device/scp_containment_meter)
		return "a containment meter"
	return "specialized equipment"

/datum/scp_experiment/proc/get_test_category()
	if(test_category)
		return test_category
	switch(id)
		if("baseline_observation")
			return "observation"
		if("field_interaction")
			return "interaction"
		if("instrumented_assay")
			return "passive"
		if("controlled_exposure", "stress_assay")
			return "dclass"
		if("cross_anomaly_test")
			return "crosstest"
	if(subject_required)
		return "dclass"
	return "passive"

/datum/scp_experiment/proc/get_dynamic_reason(mob/user, designation)
	if(requires_tool && !scp_researcher_has_tool(user, requires_tool))
		return "[equipment_label()] is no longer held"
	if(second_scp_required && !scp_second_scp_in_range(designation, second_scp_range))
		return "the second anomaly is no longer nearby"
	return null

/datum/scp_experiment/proc/get_reasons(datum/scp_research/research, designation, mob/user)
	var/list/reasons = list()
	if(!research)
		reasons += "No research record for this anomaly."
		return reasons
	if(research.research_level < required_tier)
		reasons += "Requires [SCP_RESEARCH_TIER_NAME(required_tier)] research tier."
	if(SSscp_experiments)
		if(SSscp_experiments.is_running(designation, id))
			reasons += "Already running."
		else if(SSscp_experiments.is_running_for_designation(designation))
			reasons += "Another procedure is already running on this anomaly."
		else if(SSscp_experiments.on_cooldown(designation, id))
			reasons += "On cooldown ([SSscp_experiments.cooldown_left(designation, id)]s)."
		if(SSscp_experiments.is_running_for_researcher(user))
			reasons += "You are already conducting another procedure."
	if(subject_required)
		var/datum/dclass_request/request = get_open_dclass_request(designation)
		if(!request || request.status != DCLASS_REQUEST_ARRIVED)
			reasons += "Requires an arrived Class-D subject."
	if(requires_tool && !scp_researcher_has_tool(user, requires_tool))
		reasons += "Requires [equipment_label()] in hand."
	if(second_scp_required && !scp_second_scp_in_range(designation, second_scp_range))
		reasons += "Requires another anomaly within [second_scp_range] tiles."
	return reasons

/datum/scp_experiment/baseline_observation
	id = "baseline_observation"
	name = "Baseline Observation"
	description = "Document the anomaly's inert state and confirm current containment assumptions."
	required_tier = SCP_RESEARCH_NONE
	risk = "low"
	points = 35
	duration = 40 SECONDS
	cooldown = 2 MINUTES

/datum/scp_experiment/field_interaction
	id = "field_interaction"
	name = "Direct Interaction Trial"
	description = "Interact with the anomaly directly under monitoring and document its reactions."
	required_tier = SCP_RESEARCH_NONE
	risk = "medium"
	points = 45
	duration = 60 SECONDS
	cooldown = 3 MINUTES

/datum/scp_experiment/instrumented_assay
	id = "instrumented_assay"
	name = "Instrumented Assay"
	description = "Deploy an anomalous object scanner and record quantitative readings over a sustained interval."
	required_tier = SCP_RESEARCH_PRELIMINARY
	requires_tool = /obj/item/device/scp_anomaly_scanner
	risk = "low"
	points = 50
	duration = 75 SECONDS
	cooldown = 4 MINUTES

/datum/scp_experiment/controlled_exposure
	id = "controlled_exposure"
	name = "Controlled Class-D Exposure"
	description = "Expose a Class-D subject to the anomaly under observation and log the response."
	required_tier = SCP_RESEARCH_PRELIMINARY
	subject_required = TRUE
	risk = "medium"
	points = 70
	duration = 90 SECONDS
	cooldown = 5 MINUTES

/datum/scp_experiment/stress_assay
	id = "stress_assay"
	name = "Extreme Stress Assay"
	description = "Push the anomaly far past its safe tolerances with a Class-D subject and an anomalous object scanner. High yield, poor safety record."
	required_tier = SCP_RESEARCH_BASIC
	subject_required = TRUE
	requires_tool = /obj/item/device/scp_anomaly_scanner
	risk = "extreme"
	points = 110
	duration = 120 SECONDS
	cooldown = 8 MINUTES

/datum/scp_experiment/containment_audit
	id = "containment_audit"
	name = "Containment Stress Audit"
	description = "Carry a containment meter through the chamber and map integrity stress points."
	required_tier = SCP_RESEARCH_PRELIMINARY
	requires_tool = /obj/item/device/scp_containment_meter
	risk = "low"
	points = 40
	duration = 60 SECONDS
	cooldown = 3 MINUTES

/datum/scp_experiment/cross_anomaly_test
	id = "cross_anomaly_test"
	name = "Cross-Anomaly Trial"
	description = "Expose this anomaly to a second anomaly under controlled conditions and record the interaction. Requires an anomalous object scanner and another anomaly within 8 tiles."
	required_tier = SCP_RESEARCH_BASIC
	second_scp_required = TRUE
	requires_tool = /obj/item/device/scp_anomaly_scanner
	risk = "high"
	points = 95
	duration = 120 SECONDS
	cooldown = 6 MINUTES

SUBSYSTEM_DEF(scp_experiments)
	name = "SCP Experiments"
	wait = 3 SECONDS
	runlevels = RUNLEVELS_DEFAULT
	var/list/runs = list()
	var/list/cooldowns = list()

/datum/controller/subsystem/scp_experiments/Initialize()
	ensure_scp_experiments()
	. = ..()

/datum/controller/subsystem/scp_experiments/fire()
	for(var/datum/scp_experiment_run/run in runs.Copy())
		run.tick()

/datum/controller/subsystem/scp_experiments/proc/key_for(designation, experiment_id)
	return "[designation]:[experiment_id]"

/datum/controller/subsystem/scp_experiments/proc/is_running(designation, experiment_id)
	for(var/datum/scp_experiment_run/run in runs)
		if(run.designation == designation && run.definition && run.definition.id == experiment_id)
			return TRUE
	return FALSE

/datum/controller/subsystem/scp_experiments/proc/is_running_for_designation(designation)
	for(var/datum/scp_experiment_run/run in runs)
		if(run.designation == designation)
			return TRUE
	return FALSE

/datum/controller/subsystem/scp_experiments/proc/is_running_for_researcher(mob/user)
	if(!user)
		return FALSE
	for(var/datum/scp_experiment_run/run in runs)
		if(run.researcher == user)
			return TRUE
	return FALSE

/datum/controller/subsystem/scp_experiments/proc/on_cooldown(designation, experiment_id)
	var/ready_at = cooldowns[key_for(designation, experiment_id)]
	return ready_at && world.time < ready_at

/datum/controller/subsystem/scp_experiments/proc/cooldown_left(designation, experiment_id)
	var/ready_at = cooldowns[key_for(designation, experiment_id)]
	return ready_at ? max(0, round((ready_at - world.time) / 10)) : 0

/datum/scp_experiment_run
	var/datum/scp_experiment/definition
	var/datum/scp_research/research
	var/designation
	var/mob/living/carbon/human/researcher
	var/datum/dclass_request/subject
	var/started_at
	var/end_at
	var/current_step = 1
	var/status = "running"

/datum/scp_experiment_run/proc/progress()
	if(end_at <= started_at)
		return 100
	return clamp(round((world.time - started_at) / (end_at - started_at) * 100), 0, 100)

/datum/scp_experiment_run/proc/tick()
	if(status != "running")
		return
	if(!definition || !research)
		abort("research record lost")
		return
	if(!researcher || QDELETED(researcher) || researcher.stat == DEAD)
		abort("researcher unavailable")
		return
	if(!scp_experiment_location_ok(researcher, designation))
		abort("researcher left the anomaly")
		return
	var/dynamic_reason = definition.get_dynamic_reason(researcher, designation)
	if(dynamic_reason)
		abort(dynamic_reason)
		return
	if(subject && (QDELETED(subject) || subject.status != DCLASS_REQUEST_ARRIVED))
		abort("Class-D subject unavailable")
		return
	var/new_step = clamp(round(progress() / 100 * definition.steps) + 1, 1, definition.steps)
	if(new_step > current_step)
		current_step = new_step
		var/step_name = (current_step <= length(definition.step_names)) ? definition.step_names[current_step] : "Analysis"
		to_chat(researcher, SPAN_NOTICE("Experiment stage [current_step]/[definition.steps]: [step_name]."))
	if(world.time >= end_at)
		complete()

/datum/scp_experiment_run/proc/complete()
	if(status != "running")
		return
	status = "complete"
	SSscp_experiments.runs -= src
	SSscp_experiments.cooldowns[SSscp_experiments.key_for(designation, definition.id)] = world.time + definition.cooldown
	if(!research)
		return
	var/progression_mult = SSresearcher_progression ? SSresearcher_progression.get_test_multiplier(researcher?.ckey, definition.get_test_category()) : 1
	var/awarded = round(definition.points * progression_mult)
	var/xp_gain = 0
	if(SSresearcher_progression)
		xp_gain = SSresearcher_progression.register_test(researcher, designation, "experiment", awarded)
	var/pool_gain = research.add_research_points(awarded, "experiment_[definition.id]", researcher)
	if(GLOB.scp_research_tracker)
		GLOB.scp_research_tracker.log_test(research.parent, researcher, "experiment", "[definition.name] completed: +[awarded] points (+[pool_gain] site pool, +[xp_gain] XP).")
	if(GLOB.scp_research_director)
		if(definition.insight_trigger)
			GLOB.scp_research_director.observe_event(definition.insight_trigger, designation, researcher)
		if(definition.risk == "extreme")
			GLOB.scp_research_director.on_extreme_test(designation)
		else if(definition.risk == "high")
			GLOB.scp_research_director.record_safety_violation("safety_standard")
		else if(definition.risk == "medium")
			GLOB.scp_research_director.restore_safety(1)
		else
			GLOB.scp_research_director.restore_safety(2)
		GLOB.scp_research_director.add_research_log("EXPERIMENT", "[key_name(researcher)] completed '[definition.name]' on SCP-[designation] (+[awarded] pts).")
	scp_research_grant_codex(designation, researcher, research)
	if(definition.second_scp_required && SSscp_cross_interactions && SSscp_cross_interactions.setup_complete && researcher)
		SSscp_cross_interactions.try_discover_interaction(designation, researcher.ckey)
	if(subject && !QDELETED(subject))
		subject.complete(researcher)
	if(researcher && !QDELETED(researcher))
		to_chat(researcher, SPAN_NOTICE("Experiment '[definition.name]' complete: SCP-[designation] +[awarded] | Site pool +[pool_gain] | XP +[xp_gain]."))

/datum/scp_experiment_run/proc/abort(reason)
	if(status != "running")
		return
	status = "aborted"
	SSscp_experiments.runs -= src
	if(researcher && !QDELETED(researcher))
		to_chat(researcher, SPAN_WARNING("Experiment aborted: [reason]."))

/proc/scp_experiment_location_ok(mob/tester, designation)
	if(!tester || !GLOB.scp_research_tracker)
		return FALSE
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research(designation)
	return scp_test_range_ok(tester, research?.parent?.parent)

/proc/start_scp_experiment(experiment_id, mob/user, designation)
	if(!experiment_id || !user || !designation)
		return FALSE
	var/datum/scp_experiment/experiment = scp_experiment_get(experiment_id)
	if(!experiment)
		to_chat(user, SPAN_WARNING("Unknown experiment."))
		return FALSE
	if(experiment.designation && experiment.designation != designation)
		return FALSE
	var/datum/scp_research/research = GLOB.scp_research_tracker ? GLOB.scp_research_tracker.get_research(designation) : null
	var/list/reasons = experiment.get_reasons(research, designation, user)
	if(length(reasons))
		to_chat(user, SPAN_WARNING("Cannot start [experiment.name]: [reasons[1]]"))
		return FALSE
	if(!scp_experiment_location_ok(user, designation))
		to_chat(user, SPAN_WARNING("You must be with the anomaly to conduct this experiment."))
		return FALSE
	var/datum/dclass_request/subject = experiment.subject_required ? get_open_dclass_request(designation) : null
	var/datum/scp_experiment_run/run = new
	run.definition = experiment
	run.research = research
	run.designation = designation
	run.researcher = user
	run.subject = subject
	run.started_at = world.time
	run.end_at = world.time + experiment.duration
	run.current_step = 1
	SSscp_experiments.runs += run
	to_chat(user, SPAN_NOTICE("You begin '[experiment.name]' on SCP-[designation]. Estimated [round(experiment.duration / 10)]s."))
	if(GLOB.scp_research_director)
		GLOB.scp_research_director.add_research_log("EXPERIMENT", "[key_name(user)] began '[experiment.name]' on SCP-[designation].")
	return TRUE

/proc/abort_scp_experiment(designation, mob/user, force = FALSE)
	for(var/datum/scp_experiment_run/run in SSscp_experiments.runs.Copy())
		if(run.designation != designation)
			continue
		if(user && !force && run.researcher != user)
			continue
		run.abort("cancelled by operator")
		return TRUE
	return FALSE

/proc/scp_experiment_active_data(designation = null)
	ensure_scp_experiments()
	var/list/active = list()
	if(!SSscp_experiments)
		return active
	for(var/datum/scp_experiment_run/run in SSscp_experiments.runs)
		if(designation && run.designation != designation)
			continue
		active += list(list(
			"id" = run.definition ? run.definition.id : "unknown",
			"name" = run.definition ? run.definition.name : "Unknown",
			"designation" = run.designation,
			"progress" = run.progress(),
			"step" = run.current_step,
			"steps" = run.definition ? run.definition.steps : 1,
			"researcher" = run.researcher ? run.researcher.real_name : "Unknown",
		))
	return active

/proc/scp_experiment_data(mob/user, designation)
	ensure_scp_experiments()
	var/list/experiments = list()
	var/datum/scp_research/research = GLOB.scp_research_tracker ? GLOB.scp_research_tracker.get_research(designation) : null
	for(var/datum/scp_experiment/experiment in scp_experiments_for(designation))
		var/list/reasons = experiment.get_reasons(research, designation, user)
		var/subject_ready = !experiment.subject_required
		if(experiment.subject_required)
			var/datum/dclass_request/subject_request = get_open_dclass_request(designation)
			subject_ready = !!(subject_request && subject_request.status == DCLASS_REQUEST_ARRIVED)
		experiments += list(list(
			"id" = experiment.id,
			"name" = experiment.name,
			"description" = experiment.description,
			"risk" = experiment.risk,
			"points" = experiment.points,
			"duration" = round(experiment.duration / 10),
			"required_tier" = SCP_RESEARCH_TIER_NAME(experiment.required_tier),
			"subject_required" = experiment.subject_required,
			"subject_ready" = subject_ready,
			"requires_scanner" = (experiment.requires_tool == /obj/item/device/scp_anomaly_scanner),
			"scanner_ready" = !!(!experiment.requires_tool || scp_researcher_has_tool(user, experiment.requires_tool)),
			"requires_second_scp" = experiment.second_scp_required,
			"second_scp_ready" = !!(!experiment.second_scp_required || scp_second_scp_in_range(designation, experiment.second_scp_range)),
			"can_start" = !length(reasons),
			"reasons" = reasons,
		))
	var/list/active = list()
	for(var/list/run_data in scp_experiment_active_data(designation))
		var/list/entry = run_data.Copy()
		entry -= "designation"
		active += list(entry)
	return list("experiments" = experiments, "active" = active)

/datum/scp_experiment/scp173_blink_audit
	id = "scp173_blink_audit"
	name = "Blink-Budget Audit"
	description = "Quantify the statue's movement budget with a controlled blink-decoy protocol."
	designation = "173"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "high"
	points = 60
	duration = 90 SECONDS
	cooldown = 6 MINUTES

/datum/scp_experiment/scp682_regeneration
	id = "scp682_regeneration"
	name = "Regenerative Limit Assay"
	description = "Apply graded trauma and chart the reptile's adaptive regeneration curve."
	designation = "682"
	required_tier = SCP_RESEARCH_BASIC
	risk = "high"
	points = 90
	duration = 150 SECONDS
	cooldown = 8 MINUTES
	step_names = list("Baseline", "Provocation", "Recovery")

/datum/scp_experiment/scp939_vocal_analysis
	id = "scp939_vocal_analysis"
	name = "Vocal Mimicry Analysis"
	description = "Record and decode the pack's learned vocalizations into a usable signature library."
	designation = "939"
	required_tier = SCP_RESEARCH_BASIC
	risk = "medium"
	points = 70
	duration = 120 SECONDS
	cooldown = 7 MINUTES
	insight_trigger = "n939_vocal_cords"

/datum/scp_experiment/scp049_cure_analysis
	id = "scp049_cure_analysis"
	name = "Cure Protocol Analysis"
	description = "Observe a full 'cure' procedure on a Class-D subject and isolate the transformation vector."
	designation = "049"
	required_tier = SCP_RESEARCH_ADVANCED
	subject_required = TRUE
	risk = "extreme"
	points = 110
	duration = 150 SECONDS
	cooldown = 10 MINUTES
	insight_trigger = "resurrection_pathology"
	step_names = list("Preparation", "Cure Trial", "Autopsy")

/datum/scp_experiment/scp096_facial_audit
	id = "scp096_facial_audit"
	name = "Facial Recognition Audit"
	description = "Expose a Class-D observer to a documented likeness and record the agitation response."
	designation = "096"
	required_tier = SCP_RESEARCH_BASIC
	subject_required = TRUE
	risk = "high"
	points = 85
	duration = 120 SECONDS
	cooldown = 8 MINUTES

/datum/scp_experiment/scp106_corrosion_trial
	id = "scp106_corrosion_trial"
	name = "Corrosion Resistance Trial"
	description = "Expose graded material samples to the old man's corrosion and log breakdown rates."
	designation = "106"
	required_tier = SCP_RESEARCH_ADVANCED
	risk = "extreme"
	points = 100
	duration = 150 SECONDS
	cooldown = 10 MINUTES

/datum/scp_experiment/scp966_sleep_study
	id = "scp966_sleep_study"
	name = "Sleep Deprivation Study"
	description = "Chart fatigue progression in the predator's vicinity under instrumented monitoring."
	designation = "966"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "medium"
	points = 55
	duration = 120 SECONDS
	cooldown = 6 MINUTES

/datum/scp_experiment/scp999_tactile_study
	id = "scp999_tactile_study"
	name = "Tactile Comfort Study"
	description = "Establish a positive-interaction baseline with the goo. Low yield, excellent staff morale."
	designation = "999"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "low"
	points = 40
	duration = 75 SECONDS
	cooldown = 5 MINUTES

/datum/scp_experiment/scp3199_reproductive
	id = "scp3199_reproductive"
	name = "Reproductive Cycle Study"
	description = "Document egg-laying intervals and hatchling viability under monitored containment."
	designation = "3199"
	required_tier = SCP_RESEARCH_BASIC
	risk = "high"
	points = 75
	duration = 150 SECONDS
	cooldown = 8 MINUTES

/datum/scp_experiment/scp247_affection_threshold
	id = "scp247_affection_threshold"
	name = "Affection Threshold Study"
	description = "Observe how long SCP-247 tolerates affection from a Class-D subject before it strikes."
	designation = "247"
	required_tier = SCP_RESEARCH_PRELIMINARY
	subject_required = TRUE
	risk = "high"
	points = 70
	duration = 100 SECONDS
	cooldown = 6 MINUTES
	step_names = list("Introduce Subject", "Affection Window", "Withdrawal")

/datum/scp_experiment/scp1507_flock_dynamics
	id = "scp1507_flock_dynamics"
	name = "Flock Dynamics Survey"
	description = "Chart the flock's territorial responses, silent coordination and handler attachment."
	designation = "1507"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "low"
	points = 50
	duration = 90 SECONDS
	cooldown = 5 MINUTES

/datum/scp_experiment/scp082_isolation_trial
	id = "scp082_isolation_trial"
	name = "Isolation Hunger Trial"
	description = "Isolate SCP-082 with a Class-D subject and document the onset of its hunger response."
	designation = "082"
	required_tier = SCP_RESEARCH_BASIC
	subject_required = TRUE
	risk = "extreme"
	points = 95
	duration = 140 SECONDS
	cooldown = 8 MINUTES

/datum/scp_experiment/scp079_subsystem_interrogation
	id = "scp079_subsystem_interrogation"
	name = "Subsystem Interrogation"
	description = "Query SCP-079 through a hardened terminal and log its responses to subsystem access prompts."
	designation = "079"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "medium"
	points = 60
	duration = 110 SECONDS
	cooldown = 6 MINUTES

/datum/scp_experiment/scp457_combustion_assay
	id = "scp457_combustion_assay"
	name = "Combustion Profile Assay"
	description = "Measure SCP-457's heat output and fuel-selection behavior under controlled observation."
	designation = "457"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "high"
	points = 75
	duration = 120 SECONDS
	cooldown = 6 MINUTES

/datum/scp_experiment/scp1048_assembly_study
	id = "scp1048_assembly_study"
	name = "Replica Assembly Study"
	description = "Monitor SCP-1048's construction behavior and document its replica-making process."
	designation = "1048"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "medium"
	points = 65
	duration = 100 SECONDS
	cooldown = 6 MINUTES

/datum/scp_experiment/scp610_infection_assay
	id = "scp610_infection_assay"
	name = "Infection Vector Assay"
	description = "Study SCP-610's flesh-conversion progression under strict isolation and record infection vectors."
	designation = "610"
	required_tier = SCP_RESEARCH_BASIC
	risk = "high"
	points = 90
	duration = 140 SECONDS
	cooldown = 8 MINUTES

/datum/scp_experiment/scp343_compliance_interview
	id = "scp343_compliance_interview"
	name = "Reality Compliance Interview"
	description = "Conduct a structured interview with SCP-343 and document its claimed capabilities."
	designation = "343"
	required_tier = SCP_RESEARCH_PRELIMINARY
	risk = "low"
	points = 55
	duration = 90 SECONDS
	cooldown = 5 MINUTES

/datum/scp_experiment/scp2427_starvation_study
	id = "scp2427_starvation_study"
	name = "Starvation Response Study"
	description = "Document SCP-2427-3's aggression curve under controlled fasting with a Class-D subject."
	designation = "2427-3"
	required_tier = SCP_RESEARCH_BASIC
	subject_required = TRUE
	risk = "high"
	points = 85
	duration = 130 SECONDS
	cooldown = 7 MINUTES
