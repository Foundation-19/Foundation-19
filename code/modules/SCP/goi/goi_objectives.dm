GLOBAL_LIST_EMPTY(goi_objective_pool_cache)

/proc/get_goi_objective_pool(group)
	if(!group)
		return list()
	var/list/cached = GLOB.goi_objective_pool_cache[group]
	if(!isnull(cached))
		return cached
	var/list/pool = list()
	for(var/type in subtypesof(/datum/goi_objective))
		var/datum/goi_objective/O = new type()
		if(!O.id || O.id == "objective")
			qdel(O)
			continue
		var/weight = O.faction_weights[group]
		if(isnum(weight) && weight > 0)
			pool[type] = weight
		qdel(O)
	GLOB.goi_objective_pool_cache[group] = pool
	return pool

/datum/goi_objective
	var/id = "objective"
	var/name = "Directive"
	var/description = ""
	var/target = 1
	var/progress = 0
	var/completed = FALSE
	var/reward_favour = 5
	var/reward_relation = 1
	var/procurement = FALSE
	var/list/faction_weights = list(
		FACTION_GOC = 1,
		FACTION_UIU = 1,
		FACTION_MC_D = 1,
		FACTION_GOLDBACKER_REINZ = 1
	)
	var/list/event_keys = list()
	var/list/required_event_types = null
	var/designation_filter = null
	var/summary_filter = null
	var/require_actor_group = FALSE
	var/min_depth = null
	var/value_key = null

/datum/goi_objective/proc/is_procurement()
	return procurement

/datum/goi_objective/proc/get_progress_text()
	return "[progress]/[target]"

/datum/goi_objective/proc/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	return

/datum/goi_objective/proc/on_rep_absent(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	return

/datum/goi_objective/proc/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	return

/datum/goi_objective/proc/on_goi_event(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, event_key, list/data)
	if(completed || !(event_key in event_keys))
		return
	if(!islist(data))
		data = list()
	if(designation_filter && data["designation"] != designation_filter)
		return
	if(summary_filter && data["summary"] != summary_filter)
		return
	if(min_depth != null)
		var/event_depth = data["depth"]
		if(!isnum(event_depth) || event_depth < min_depth)
			return
	if(required_event_types && length(required_event_types))
		var/event_type = data["event_type"]
		var/type_matched = FALSE
		for(var/req_type in required_event_types)
			if(ispath(event_type, req_type))
				type_matched = TRUE
				break
		if(!type_matched)
			return
	if(require_actor_group)
		var/mob/actor = data["actor"]
		if(!actor || ss.get_mob_group(actor, TRUE) != state.group)
			return
	if(value_key)
		var/value = data[value_key]
		if(!isnum(value) || value <= 0)
			return
		add_progress(ss, state, value)
	else
		add_progress(ss, state, 1)

/datum/goi_objective/proc/add_progress(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, amount = 1)
	if(completed || !ss || !state || !isnum(amount) || amount <= 0)
		return
	progress = min(target, progress + amount)
	if(progress >= target)
		completed = TRUE
		ss.complete_objective(state.group, src)

/datum/goi_objective/proc/try_turn_in(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, obj/item/I, mob/living/carbon/human/user)
	return FALSE

/datum/goi_objective/procurement
	procurement = TRUE
	var/list/accepted_types = list()

/datum/goi_objective/procurement/try_turn_in(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, obj/item/I, mob/living/carbon/human/user)
	if(completed || !I)
		return FALSE
	var/matched = FALSE
	for(var/item_path in accepted_types)
		if(istype(I, item_path))
			matched = TRUE
			break
	if(!matched)
		return FALSE
	if(istype(I, /obj/item/stack))
		var/obj/item/stack/stack = I
		if(!stack.use(1))
			return FALSE
	else
		qdel(I)
	add_progress(ss, state, 1)
	return TRUE

/datum/goi_objective/research_points
	var/starting_points = 0

/datum/goi_objective/research_points/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	starting_points = GLOB.scp_research_director ? GLOB.scp_research_director.total_points_earned : 0

/datum/goi_objective/research_points/on_rep_absent(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	starting_points = GLOB.scp_research_director ? GLOB.scp_research_director.total_points_earned : 0

/datum/goi_objective/research_points/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed)
		return
	var/current = GLOB.scp_research_director ? GLOB.scp_research_director.total_points_earned : 0
	var/delta = max(0, current - starting_points)
	if(delta >= target)
		completed = TRUE
		progress = target
		ss.complete_objective(state.group, src)
		return
	progress = delta

/datum/goi_objective/research_points/research_support
	id = "research_support"
	name = "Research Support"
	description = "Support the site's research efforts by helping the research pool earn 60 points while you are on duty."
	target = 60
	reward_favour = 5
	reward_relation = 1
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 2, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/research_points/research_grant
	id = "research_grant"
	name = "Research Grant"
	description = "Direct a major research push: earn 120 site research points while you are on duty."
	target = 120
	reward_favour = 7
	reward_relation = 2
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/reputation_growth
	var/department = "Supply"
	var/starting_value = 0

/datum/goi_objective/reputation_growth/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	starting_value = SSdepartment_reputation ? SSdepartment_reputation.get_reputation(department) : 0

/datum/goi_objective/reputation_growth/on_rep_absent(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	starting_value = SSdepartment_reputation ? SSdepartment_reputation.get_reputation(department) : 0

/datum/goi_objective/reputation_growth/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed || !SSdepartment_reputation)
		return
	var/current = SSdepartment_reputation.get_reputation(department)
	var/delta = max(0, current - starting_value)
	if(delta >= target)
		completed = TRUE
		progress = target
		ss.complete_objective(state.group, src)
		return
	progress = delta

/datum/goi_objective/reputation_growth/supply_growth
	id = "supply_growth"
	name = "Supply Growth"
	description = "Improve the site's Logistics standing: raise Supply department reputation by 5 while you are on duty."
	department = "Supply"
	target = 5
	reward_favour = 5
	reward_relation = 1
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 4)

/datum/goi_objective/department_liaison
	id = "department_liaison"
	name = "Department Liaison"
	description = "Strengthen interdepartmental relations: raise any department's reputation by 5 while you are on duty."
	target = 5
	reward_favour = 4
	reward_relation = 1
	var/list/start_values = list()

/datum/goi_objective/department_liaison/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	start_values = list()
	if(SSdepartment_reputation)
		for(var/dept in SSdepartment_reputation.department_reputation)
			start_values[dept] = SSdepartment_reputation.department_reputation[dept]

/datum/goi_objective/department_liaison/on_rep_absent(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(!SSdepartment_reputation)
		return
	start_values = list()
	for(var/dept in SSdepartment_reputation.department_reputation)
		start_values[dept] = SSdepartment_reputation.department_reputation[dept]

/datum/goi_objective/department_liaison/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed || !SSdepartment_reputation)
		return
	var/best_delta = 0
	for(var/dept in SSdepartment_reputation.department_reputation)
		var/start = start_values[dept]
		if(!isnum(start))
			continue
		var/delta = SSdepartment_reputation.department_reputation[dept] - start
		if(delta > best_delta)
			best_delta = delta
	if(best_delta >= target)
		completed = TRUE
		progress = target
		ss.complete_objective(state.group, src)
		return
	progress = best_delta

/datum/goi_objective/morale_growth
	id = "morale_officer"
	name = "Morale Officer"
	description = "Keep up site spirits: raise facility morale by 5 while you are on duty."
	target = 5
	reward_favour = 5
	reward_relation = 1
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 2, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 3)
	var/starting_morale = 0

/datum/goi_objective/morale_growth/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	starting_morale = SSfacility_morale ? SSfacility_morale.global_morale : 0

/datum/goi_objective/morale_growth/on_rep_absent(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	starting_morale = SSfacility_morale ? SSfacility_morale.global_morale : 0

/datum/goi_objective/morale_growth/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed || !SSfacility_morale)
		return
	var/delta = max(0, SSfacility_morale.global_morale - starting_morale)
	if(delta >= target)
		completed = TRUE
		progress = target
		ss.complete_objective(state.group, src)
		return
	progress = delta

/datum/goi_objective/containment_hold
	id = "site_stabilization"
	name = "Site Stabilization"
	description = "Hold the line: keep containment integrity above 85 percent with no active breaches for a total of 5 minutes while on duty."
	target = 300
	reward_favour = 7
	reward_relation = 2
	faction_weights = list(FACTION_GOC = 3, FACTION_UIU = 3, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)
	var/held_seconds = 0

/datum/goi_objective/containment_hold/get_progress_text()
	return "[round(held_seconds)]/[target] seconds"

/datum/goi_objective/containment_hold/on_rep_absent(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	held_seconds = 0
	progress = 0

/datum/goi_objective/containment_hold/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed || !SScontainment_integrity)
		return
	var/breaches = SSintensity_director ? SSintensity_director.get_active_breach_count() : 0
	if(SScontainment_integrity.overall_integrity >= 85 && breaches == 0)
		held_seconds += ss.wait / (1 SECONDS)
		progress = min(target, held_seconds)
		if(held_seconds >= target)
			completed = TRUE
			ss.complete_objective(state.group, src)
	else
		held_seconds = 0
		progress = 0

/datum/goi_objective/containment_recovery
	id = "containment_recovery"
	name = "Containment Recovery"
	description = "If containment integrity drops below 50 percent, help bring it back to at least 75 percent while you are on duty."
	target = 1
	reward_favour = 7
	reward_relation = 2
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)
	var/seen_low = FALSE

/datum/goi_objective/containment_recovery/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(SScontainment_integrity && SScontainment_integrity.overall_integrity < 50)
		seen_low = TRUE

/datum/goi_objective/containment_recovery/get_progress_text()
	var/integrity = SScontainment_integrity ? round(SScontainment_integrity.overall_integrity) : 0
	if(seen_low)
		return "restore containment integrity to 75% (currently [integrity]%)"
	return "await containment integrity below 50% (currently [integrity]%)"

/datum/goi_objective/containment_recovery/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed || !SScontainment_integrity)
		return
	var/integrity = SScontainment_integrity.overall_integrity
	if(integrity < 50)
		seen_low = TRUE
		return
	if(seen_low && integrity >= 75)
		completed = TRUE
		progress = 1
		ss.complete_objective(state.group, src)

/datum/goi_objective/security_reached
	var/min_level_path = /decl/security_level/code_red

/datum/goi_objective/security_reached/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed)
		return
	var/decl/security_state/security_state = scp_get_security_state()
	if(!security_state)
		return
	var/decl/security_level/min_level = decls_repository.get_decl(min_level_path)
	if(min_level && security_state.current_security_level_is_same_or_higher_than(min_level))
		completed = TRUE
		progress = 1
		ss.complete_objective(state.group, src)

/datum/goi_objective/security_reached/crisis_posting
	id = "crisis_posting"
	name = "Crisis Posting"
	description = "Stand your post during a site emergency: remain on duty when the site reaches Code Red or higher."
	target = 1
	reward_favour = 5
	reward_relation = 1
	min_level_path = /decl/security_level/code_red
	faction_weights = list(FACTION_GOC = 3, FACTION_UIU = 3, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/security_reached/code_black_vigil
	id = "code_black_vigil"
	name = "Code Black Vigil"
	description = "Remain on duty through a catastrophic emergency when the site reaches Code Black or Code Pitch Black."
	target = 1
	reward_favour = 7
	reward_relation = 2
	min_level_path = /decl/security_level/code_black
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/security_deescalation
	id = "deescalation"
	name = "De-escalation"
	description = "Help return the site to normal operations: remain on duty through Code Red or higher and then see the alert return below Code Red."
	target = 1
	reward_favour = 6
	reward_relation = 2
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 4, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)
	var/seen_crisis = FALSE

/datum/goi_objective/security_deescalation/on_start(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	var/decl/security_state/security_state = scp_get_security_state()
	if(!security_state)
		return
	var/decl/security_level/red_level = decls_repository.get_decl(/decl/security_level/code_red)
	if(red_level && security_state.current_security_level_is_same_or_higher_than(red_level))
		seen_crisis = TRUE

/datum/goi_objective/security_deescalation/get_progress_text()
	return seen_crisis ? "await alert level below Code Red" : "await Code Red or higher, then de-escalation"

/datum/goi_objective/security_deescalation/poll(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state)
	if(completed)
		return
	var/decl/security_state/security_state = scp_get_security_state()
	if(!security_state)
		return
	var/decl/security_level/red_level = decls_repository.get_decl(/decl/security_level/code_red)
	if(!red_level)
		return
	if(security_state.current_security_level_is_same_or_higher_than(red_level))
		seen_crisis = TRUE
		return
	if(seen_crisis)
		completed = TRUE
		progress = 1
		ss.complete_objective(state.group, src)

/datum/goi_objective/containment_support
	id = "containment_support"
	name = "Containment Support"
	description = "Assist site security: remain on duty while an alertable anomaly is recontained."
	target = 1
	reward_favour = 6
	reward_relation = 2
	event_keys = list("scp_recontained")
	faction_weights = list(FACTION_GOC = 4, FACTION_UIU = 4, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/contained_crisis
	id = "contained_crisis"
	name = "Contained Crisis"
	description = "Help weather a major incident: remain on duty while two anomalies are recontained."
	target = 2
	reward_favour = 8
	reward_relation = 2
	event_keys = list("scp_recontained")
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/parathreat_termination
	id = "parathreat_termination"
	name = "Parathreat Termination"
	description = "Ensure a persistent threat is neutralized: one anomaly is terminated while you are on duty."
	target = 1
	reward_favour = 6
	reward_relation = 2
	event_keys = list("scp_terminated")
	faction_weights = list(FACTION_GOC = 4, FACTION_UIU = 2, FACTION_MC_D = 1)

/datum/goi_objective/goi_interference_response
	id = "goi_interference_response"
	name = "GOI Interference Response"
	description = "Remain on duty through a hostile Group of Interest sabotage or incursion operation."
	target = 1
	reward_favour = 6
	reward_relation = 2
	event_keys = list("foundation_event_completed")
	required_event_types = list(/datum/foundation_event/goi_sabotage, /datum/foundation_event/goi_incursion)
	faction_weights = list(FACTION_GOC = 4, FACTION_UIU = 4, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/crisis_event_response
	id = "crisis_event_response"
	name = "Crisis Event Response"
	description = "Stay alert during a site-wide incident: remain on duty through any Foundation event."
	target = 1
	reward_favour = 4
	reward_relation = 1
	event_keys = list("foundation_event_completed")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/breach_aftermath_aid
	id = "breach_aftermath_aid"
	name = "Breach Aftermath Aid"
	description = "Assist with recovery after a breach: perform structural repair or decontamination work on an active breach aftermath."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("aftermath_repair", "aftermath_decon")
	require_actor_group = TRUE
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/combat_support
	id = "combat_support"
	name = "Combat Support"
	description = "Support hostile action against an anomaly: deal or take 20 points of SCP combat damage as a representative or deployed team member."
	target = 20
	reward_favour = 5
	reward_relation = 1
	event_keys = list("scp_combat")
	value_key = "damage"
	require_actor_group = TRUE
	faction_weights = list(FACTION_GOC = 4, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/experiment_oversight
	id = "experiment_oversight"
	name = "Experiment Oversight"
	description = "Observe the site's research progress: an SCP experiment occurs while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("scp_experiment")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/research_assistance
	id = "research_assistance"
	name = "Research Assistance"
	description = "Encourage scientific work: two SCP research actions occur while you are on duty."
	target = 2
	reward_favour = 4
	reward_relation = 1
	event_keys = list("scp_research")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/research_tier_up
	id = "research_tier_up"
	name = "Advanced Understanding"
	description = "Further the site's understanding of an anomaly: any SCP research advances a tier while you are on duty."
	target = 1
	reward_favour = 6
	reward_relation = 2
	event_keys = list("scp_research_tier_up")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 2, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/tech_advancement
	id = "tech_advancement"
	name = "Tech Advancement"
	description = "Back a breakthrough: unlock one research tech node while you are on duty."
	target = 1
	reward_favour = 7
	reward_relation = 2
	event_keys = list("tech_unlocked")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/anomaly_cleanup
	id = "anomaly_cleanup"
	name = "Anomaly Cleanup"
	description = "Protect site personnel: one environmental anomaly is neutralized while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("anomaly_neutralized")
	faction_weights = list(FACTION_GOC = 4, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/anomaly_harvest
	id = "anomaly_harvest"
	name = "Anomaly Harvest"
	description = "Secure an anomalous resource: harvest one anomaly core while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("anomaly_core_harvested")
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/artifact_study
	id = "artifact_study"
	name = "Artifact Study"
	description = "Document the unknown: complete one anomaly analyser report on an anomalous artifact while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("artifact_analysed")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 2, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/scp914_trial
	id = "scp914_trial"
	name = "Clockworks Trial"
	description = "Test the limits of the machine: perform two SCP-914 refinements while you are on duty."
	target = 2
	reward_favour = 4
	reward_relation = 1
	event_keys = list("scp914_refinement")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/cross_anomaly_trial
	id = "cross_anomaly_trial"
	name = "Cross-Anomaly Trial"
	description = "Observe an interaction between anomalies: one SCP cross-interaction occurs while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("scp_cross_interaction")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/field_observation
	id = "field_observation"
	name = "Field Observation"
	description = "Gather field data: two SCP observation events occur while you are on duty."
	target = 2
	reward_favour = 4
	reward_relation = 1
	event_keys = list("scp_observation")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 2, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/anomaly_dialogue
	id = "anomaly_dialogue"
	name = "Anomaly Dialogue"
	description = "Open a channel: one SCP communication event occurs while you are on duty."
	target = 1
	reward_favour = 4
	reward_relation = 1
	event_keys = list("scp_communication")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 3, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/anomaly_care
	id = "anomaly_care"
	name = "Anomaly Care"
	description = "See to the well-being of an anomaly: one SCP care action occurs while you are on duty."
	target = 1
	reward_favour = 4
	reward_relation = 1
	event_keys = list("scp_care")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 3, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/stairwell_descent
	id = "stairwell_descent"
	name = "Stairwell Descent"
	description = "Investigate the stairwell: enter SCP-087 while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("scp_exploration")
	designation_filter = "087"
	min_depth = 1
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/stairwell_deep_survey
	id = "stairwell_deep_survey"
	name = "Stairwell Deep Survey"
	description = "Push deeper into SCP-087: reach depth 5 while you are on duty."
	target = 1
	reward_favour = 7
	reward_relation = 2
	event_keys = list("scp_exploration")
	designation_filter = "087"
	min_depth = 5
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/infinite_interior
	id = "infinite_interior"
	name = "Infinite Interior"
	description = "Survey the endless store: explore SCP-3008 while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("scp_exploration")
	designation_filter = "3008"
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/mirror_world_visit
	id = "mirror_world_visit"
	name = "Mirror World Visit"
	description = "Experience the other side: explore SCP-1499 while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("scp_interaction")
	designation_filter = "1499"
	summary_filter = "exploration"
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/supply_contract
	id = "supply_contract"
	name = "Supply Contract"
	description = "Facilitate site logistics: one supply contract is signed while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("supply_contract_signed")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/contract_broker
	id = "contract_broker"
	name = "Contract Broker"
	description = "Expand the site's supplier network: two supply contracts are signed while you are on duty."
	target = 2
	reward_favour = 6
	reward_relation = 2
	event_keys = list("supply_contract_signed")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/trade_accepted
	id = "trade_accepted"
	name = "Trade Accepted"
	description = "Keep goods moving: one Trading Post offer is accepted while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("trading_offer_accepted")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/market_activity
	id = "market_activity"
	name = "Market Activity"
	description = "Stimulate the site market: two Trading Post offers are accepted while you are on duty."
	target = 2
	reward_favour = 6
	reward_relation = 2
	event_keys = list("trading_offer_accepted")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/export_market
	id = "export_market"
	name = "Export Market"
	description = "Move surplus goods: the site exports 100 credits worth of goods through the export scanner while you are on duty."
	target = 100
	reward_favour = 5
	reward_relation = 1
	event_keys = list("export_sale")
	value_key = "value"
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/chem_request_fulfilled
	id = "chem_request_fulfilled"
	name = "Chemistry Request Fulfilled"
	description = "Support site chemistry: one chemistry request is marked fulfilled while you are on duty."
	target = 1
	reward_favour = 5
	reward_relation = 1
	event_keys = list("chem_request_fulfilled")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/station_goal_contributor
	id = "station_goal_contributor"
	name = "Station Goal Contributor"
	description = "See the site's primary objective through: the site objective completes while you are on duty."
	target = 1
	reward_favour = 7
	reward_relation = 2
	event_keys = list("station_goal_completed")
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/procurement/cigar_requisition
	id = "cigar_requisition"
	name = "Cigar Requisition"
	description = "Turn in 2 sealed cigar or cigarette packs for delegation use."
	target = 2
	reward_favour = 3
	reward_relation = 1
	accepted_types = list(/obj/item/storage/fancy/cigarettes, /obj/item/storage/fancy/cigar)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/procurement/premium_tobacco
	id = "premium_tobacco"
	name = "Premium Tobacco"
	description = "Turn in 2 premium cigars for the delegation's private stock."
	target = 2
	reward_favour = 4
	reward_relation = 1
	accepted_types = list(/obj/item/clothing/mask/smokable/cigarette/cigar)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/procurement/liquor_delivery
	id = "liquor_delivery"
	name = "Liquor Delivery"
	description = "Turn in 2 bottles of champagne, cognac, special whiskey, or wine for client hospitality."
	target = 2
	reward_favour = 4
	reward_relation = 1
	accepted_types = list(
		/obj/item/reagent_containers/food/drinks/bottle/champagne,
		/obj/item/reagent_containers/food/drinks/bottle/cognac,
		/obj/item/reagent_containers/food/drinks/bottle/specialwhiskey,
		/obj/item/reagent_containers/food/drinks/bottle/wine
	)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/procurement/field_medical_kit
	id = "field_medical_kit"
	name = "Field Medical Kit"
	description = "Turn in 1 standard, advanced, combat, or stabilization first-aid kit for field operations."
	target = 1
	reward_favour = 5
	reward_relation = 1
	accepted_types = list(
		/obj/item/storage/firstaid/regular,
		/obj/item/storage/firstaid/adv,
		/obj/item/storage/firstaid/combat,
		/obj/item/storage/firstaid/stab
	)
	faction_weights = list(FACTION_GOC = 3, FACTION_UIU = 3, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/procurement/medical_supplies
	id = "medical_supplies"
	name = "Medical Supplies"
	description = "Turn in 2 medical stacks of gauze or ointment for the delegation's medical stock."
	target = 2
	reward_favour = 4
	reward_relation = 1
	accepted_types = list(/obj/item/stack/medical)
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/procurement/coffee_donuts
	id = "coffee_donuts"
	name = "Coffee and Donuts"
	description = "Turn in 2 donuts to keep the delegation's field staff going."
	target = 2
	reward_favour = 4
	reward_relation = 1
	accepted_types = list(/obj/item/reagent_containers/food/snacks/donut)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 3, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/procurement/working_lunch
	id = "working_lunch"
	name = "Working Lunch"
	description = "Turn in 1 prepared meal, such as a burger, for a working lunch with corporate partners."
	target = 1
	reward_favour = 4
	reward_relation = 1
	accepted_types = list(/obj/item/reagent_containers/food/snacks/burger)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 3)

/datum/goi_objective/procurement/anomalous_sample
	id = "anomalous_sample"
	name = "Anomalous Sample"
	description = "Turn in 1 harvested anomaly core as a research and brokerage sample."
	target = 1
	reward_favour = 6
	reward_relation = 2
	accepted_types = list(/obj/item/anomaly_core)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 3, FACTION_GOLDBACKER_REINZ = 1)

/datum/goi_objective/procurement/field_ammunition
	id = "field_ammunition"
	name = "Field Ammunition"
	description = "Turn in 2 ammunition magazines for the delegation's security detail."
	target = 2
	reward_favour = 3
	reward_relation = 1
	accepted_types = list(/obj/item/ammo_magazine)
	faction_weights = list(FACTION_GOC = 2, FACTION_UIU = 2, FACTION_MC_D = 2, FACTION_GOLDBACKER_REINZ = 2)

/datum/goi_objective/procurement/goi_communique
	id = "goi_communique"
	name = "GOI Communique"
	description = "Turn in 1 printed GOI Communique form for the diplomatic record."
	target = 1
	reward_favour = 4
	reward_relation = 1
	accepted_types = list(/obj/item/paper/foundation/goi_communique)
	faction_weights = list(FACTION_GOC = 1, FACTION_UIU = 1, FACTION_MC_D = 1, FACTION_GOLDBACKER_REINZ = 1)
