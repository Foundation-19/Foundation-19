/datum/unit_test/foundation
	name = "FOUNDATION template"
	template = /datum/unit_test/foundation
	async = 0

/datum/unit_test/foundation/step_shall_return_true_on_success
	name = "FOUNDATION: step() shall return true on success"

/datum/unit_test/foundation/step_shall_return_true_on_success/start_test()
	var/mob_step_result = TestStep(/mob)
	var/obj_step_result = TestStep(/obj)

	if(mob_step_result && obj_step_result)
		pass("step() returned true.")
	else
		fail("step() did not return true: Mob result: [mob_step_result] - Obj result: [obj_step_result].")

	return 1

/datum/unit_test/foundation/proc/TestStep(type_to_test)
	var/turf/start = get_safe_turf()
	var/atom/movable/T = new type_to_test(start)

	. = step(T, NORTH)
	. = . && start.x == T.x
	. = . && start.y + 1 == T.y
	. = . && start.z == T.z

/datum/unit_test/foundation/event_controller_lanes
	name = "FOUNDATION: event controller lanes are populated and unique"

/datum/unit_test/foundation/event_controller_lanes/start_test()
	var/datum/controller/subsystem/foundation_events/FE = SSfoundation_events
	TEST_ASSERT(FE, "Foundation events subsystem is missing.")
	TEST_ASSERT(length(FE.available_events) >= 18, "Expected at least 18 foundation events.")
	var/list/seen_ids = list()
	for(var/datum/foundation_event/E in FE.available_events)
		TEST_ASSERT(E.id, "Foundation event [E.type] has no id.")
		TEST_ASSERT(!(E.id in seen_ids), "Duplicate foundation event id [E.id].")
		seen_ids += E.id
		TEST_ASSERT(E.lane in FE.lane_timings, "Event [E.id] has invalid lane [E.lane].")
		TEST_ASSERT(E in FE.lane_events[E.lane], "Event [E.id] is missing from its lane list.")
	TEST_ASSERT(length(FE.lane_events[FOUNDATION_EVENT_LANE_MAJOR]) > 0, "Major lane is empty.")
	TEST_ASSERT(length(FE.lane_events[FOUNDATION_EVENT_LANE_MINOR]) > 0, "Minor lane is empty.")
	pass("Foundation event lanes are populated and unique.")
	return 1

/datum/unit_test/foundation/event_controller_policy_timings
	name = "FOUNDATION: storyteller policies adjust event lane timings"

/datum/unit_test/foundation/event_controller_policy_timings/start_test()
	var/datum/storyteller_policy/standard = new /datum/storyteller_policy
	var/datum/storyteller_policy/calm = new /datum/storyteller_policy/calm
	var/datum/storyteller_policy/chaotic = new /datum/storyteller_policy/chaotic
	var/list/standard_major = standard.get_lane_timing(FOUNDATION_EVENT_LANE_MAJOR)
	var/list/calm_major = calm.get_lane_timing(FOUNDATION_EVENT_LANE_MAJOR)
	var/list/chaotic_major = chaotic.get_lane_timing(FOUNDATION_EVENT_LANE_MAJOR)
	TEST_ASSERT(calm_major["start"] > standard_major["start"], "Calm major lane should start later than Standard.")
	TEST_ASSERT(chaotic_major["start"] < standard_major["start"], "Chaotic major lane should start earlier than Standard.")
	TEST_ASSERT(calm.get_lane_timing(FOUNDATION_EVENT_LANE_START)["start"] == 0, "Start lane should not have an automatic timer.")
	TEST_ASSERT_EQUAL(calm.breach_chance_multiplier, 0, "Calm policy should disable automatic breach rolls.")
	TEST_ASSERT_EQUAL(calm.containment_drain_multiplier, 0, "Calm policy should disable passive containment drain.")
	TEST_ASSERT(!calm.allow_automatic_containment_threats, "Calm policy should block containment-threat events.")
	TEST_ASSERT(standard.allow_automatic_containment_threats, "Standard policy should allow containment-threat events.")
	pass("Storyteller policy lane timings and containment rules differ as expected.")
	return 1

/datum/unit_test/foundation/event_controller_queue
	name = "FOUNDATION: event controller queue add and remove"

/datum/unit_test/foundation/event_controller_queue/start_test()
	var/datum/controller/subsystem/foundation_events/FE = SSfoundation_events
	var/datum/foundation_event/event = FE.find_event_by_id("interdepartmental_meeting")
	TEST_ASSERT(event, "Expected interdepartmental_meeting event to exist.")
	var/old_len = length(FE.queued_events)
	var/queue_id = FE.queue_event(event, world.time + 10 MINUTES)
	TEST_ASSERT(queue_id, "queue_event should return a queue id (got [queue_id], next=[FE.next_queue_id], len=[length(FE.queued_events)]).")
	TEST_ASSERT(length(FE.queued_events) == old_len + 1, "queue_event should add an entry.")
	TEST_ASSERT(FE.unschedule_event(queue_id), "unschedule_event should remove the queued event.")
	TEST_ASSERT(length(FE.queued_events) == old_len, "unschedule_event should restore queue length.")
	pass("Foundation event queue add/remove works.")
	return 1

/datum/unit_test/foundation/event_controller_fairness_and_legacy
	name = "FOUNDATION: storyteller fairness metrics and legacy event queue"

/datum/unit_test/foundation/event_controller_fairness_and_legacy/start_test()
	var/datum/controller/subsystem/foundation_events/FE = SSfoundation_events
	var/chance = FE.get_latejoin_antag_chance()
	TEST_ASSERT(isnum(chance) && chance >= 0 && chance <= 100, "Latejoin antag chance should be a percentage.")
	TEST_ASSERT(FE.get_autoantag_next_spawn(FALSE) > world.time, "Autoantag next spawn should be in the future.")
	var/list/metrics = FE.get_player_metrics()
	TEST_ASSERT(!isnull(metrics["security"]), "Player metrics should include security count.")
	var/datum/storyteller_policy/calm = new /datum/storyteller_policy/calm
	var/datum/storyteller_policy/chaotic = new /datum/storyteller_policy/chaotic
	TEST_ASSERT(calm.latejoin_antag_chance_base < chaotic.latejoin_antag_chance_base, "Chaotic policy should roll latejoin antags more often.")
	TEST_ASSERT(SSevent && SSevent.event_containers, "Legacy event subsystem is unavailable.")
	var/datum/event_container/EC = SSevent.event_containers[EVENT_LEVEL_MUNDANE]
	TEST_ASSERT(EC && length(EC.available_events), "Legacy mundane container has no events.")
	var/datum/event_meta/EM = EC.available_events[1]
	var/old_len = length(FE.queued_events)
	var/queue_id = FE.queue_legacy_event(EM, world.time + 10 MINUTES)
	TEST_ASSERT(queue_id, "queue_legacy_event should return a queue id.")
	TEST_ASSERT(length(FE.queued_events) == old_len + 1, "queue_legacy_event should add an entry.")
	TEST_ASSERT(FE.unschedule_event(queue_id), "unschedule_event should remove the legacy queue entry.")
	TEST_ASSERT(length(FE.queued_events) == old_len, "Legacy queue removal should restore queue length.")
	pass("Fairness metrics and legacy queue scheduling work.")
	return 1

/datum/unit_test/foundation/event_controller_spawn_lanes_and_customization
	name = "FOUNDATION: spawn/respawn lane content and event customization"

/datum/unit_test/foundation/event_controller_spawn_lanes_and_customization/start_test()
	var/datum/controller/subsystem/foundation_events/FE = SSfoundation_events
	TEST_ASSERT(length(FE.lane_events[FOUNDATION_EVENT_LANE_SPAWN]) > 0, "Spawn lane should contain an event.")
	TEST_ASSERT(length(FE.lane_events[FOUNDATION_EVENT_LANE_RESPAWN]) > 0, "Respawn lane should contain an event.")
	TEST_ASSERT(length(FE.lane_events[FOUNDATION_EVENT_LANE_START]) > 0, "Start lane should contain an event.")
	TEST_ASSERT(length(FE.lane_events[FOUNDATION_EVENT_LANE_SPECIAL]) > 0, "Special lane should contain an event.")
	TEST_ASSERT(SSintensity_director && length(SSintensity_director.get_tier_event_options()) > 0, "Intensity director should expose tier event options.")
	var/datum/storyteller_policy/calm = new /datum/storyteller_policy/calm
	var/datum/storyteller_policy/standard = new /datum/storyteller_policy
	var/datum/foundation_event/degradation = FE.find_event_by_id("containment_degradation")
	TEST_ASSERT(degradation && degradation.containment_threat, "Containment degradation should be flagged as a containment threat.")
	TEST_ASSERT(!FE.is_event_allowed_for_policy(degradation, calm), "Calm policy should block automatic containment degradation.")
	TEST_ASSERT(FE.is_event_allowed_for_policy(degradation, standard), "Standard policy should allow containment degradation.")
	var/datum/foundation_event/research_boost/boost = FE.find_event_by_id("research_boost")
	TEST_ASSERT(boost && boost.customizable, "Research boost should be customizable.")
	var/old_value = boost.boost_multiplier
	TEST_ASSERT(boost.set_custom_value("boost_multiplier", 4), "Customization should accept multiplier changes.")
	TEST_ASSERT(boost.boost_multiplier == 4, "Customization should update the event value.")
	boost.set_custom_value("boost_multiplier", old_value)
	var/datum/foundation_event/emergency_medical_resupply/medical = FE.find_event_by_id("emergency_medical_resupply")
	TEST_ASSERT(medical && medical.customizable, "Emergency medical resupply should be customizable.")
	TEST_ASSERT(medical.set_custom_value("cache_count", 5), "Customization should accept cache count changes.")
	TEST_ASSERT(medical.cache_count == 5, "Medical resupply cache count should update.")
	medical.set_custom_value("cache_count", 3)
	pass("Spawn/respawn lanes and event customization work.")
	return 1

/datum/unit_test/foundation/event_controller_content_batch
	name = "FOUNDATION: metric snapshot, ghost query, and event content"

/datum/unit_test/foundation/event_controller_content_batch/start_test()
	var/datum/controller/subsystem/foundation_events/FE = SSfoundation_events
	TEST_ASSERT(GLOB.round_metric, "Round metric datum is missing.")
	TEST_ASSERT(length(GLOB.round_metric.departments) > 0, "Metric should define departments.")
	var/datum/job/site_director = SSjobs.get_by_title("Site Director")
	TEST_ASSERT(site_director, "Expected Site Director job to exist.")
	var/list/depts = GLOB.round_metric.get_job_departments(site_director)
	TEST_ASSERT(METRIC_DEPT_COMMAND in depts, "Site Director should map to the Command department.")
	var/list/snapshot = FE.get_metric_snapshot()
	TEST_ASSERT(islist(snapshot) && islist(snapshot["departments"]), "Metric snapshot should contain department data.")
	TEST_ASSERT(isnum(snapshot["playerActivity"]), "Metric snapshot should contain player activity.")
	for(var/id in list("stowaway_pod", "rogue_drones", "carp_migration", "airlock_failure", "atmospheric_leak", "window_breach", "security_screening"))
		TEST_ASSERT(FE.find_event_by_id(id), "Expected event [id] to be registered.")
	var/datum/foundation_event/stowaway_pod/pod_event = FE.find_event_by_id("stowaway_pod")
	TEST_ASSERT(pod_event && pod_event.customizable, "Stowaway pod event should be customizable.")
	TEST_ASSERT(pod_event.set_custom_value("pod_count", 2), "Stowaway pod count should accept customization.")
	TEST_ASSERT(pod_event.pod_count == 2, "Stowaway pod count should update.")
	pod_event.set_custom_value("pod_count", 1)
	var/datum/ghost_query/stowaway/query = new()
	TEST_ASSERT(query.role_name == "Stowaway", "Ghost query stowaway subtype should exist.")
	pass("Metric snapshot, ghost query, and event content work.")
	return 1

/datum/unit_test/anomalous_and_containment
	name = "SCP: anomalous content, apparition, and containment upgrades"

/datum/unit_test/anomalous_and_containment/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for anomalous content test.")
	var/datum/hallucination/apparition/app = new()
	TEST_ASSERT(app, "Apparition hallucination type failed to instantiate.")
	qdel(app)
	for(var/item_type in list(
		/obj/item/anomalous/mirror,
		/obj/item/anomalous/pen,
		/obj/item/anomalous/coin,
		/obj/item/anomalous/map,
		/obj/item/anomalous/radio,
		/obj/item/anomalous/stone,
		/obj/item/anomalous/compass,
		/obj/item/anomalous/watch,
		/obj/item/anomalous/photo,
		/obj/item/anomalous/phone,
		/obj/item/anomalous/die,
		/obj/item/anomalous/eye,
		/obj/item/anomalous/music_box,
		/obj/item/anomalous/candle,
		/obj/item/anomalous/note,
		/obj/item/anomalous/helmet,
	))
		var/obj/item/anomalous/item = new item_type(T)
		TEST_ASSERT(item, "Anomalous item [item_type] failed to initialize.")
		qdel(item)
	TEST_ASSERT(spawn_anomalous_item(T), "spawn_anomalous_item failed.")
	for(var/obj/item/anomalous/spawned_item in T)
		qdel(spawned_item)
	TEST_ASSERT(spawn_anomalous_fauna(T, 4), "spawn_anomalous_fauna failed.")
	var/list/fauna = list()
	for(var/mob/living/simple_animal/basic/anomalous/F in T)
		fauna += F
	TEST_ASSERT(length(fauna) == 4, "spawn_anomalous_fauna did not create the requested fauna.")
	for(var/mob/living/simple_animal/basic/anomalous/F in fauna)
		qdel(F)
	var/mob/living/simple_animal/hostile/retaliate/scp1507/flamingo = new(T)
	TEST_ASSERT(flamingo.scp_containment_system, "SCP-1507 did not create its containment system.")
	var/list/options = flamingo.scp_containment_system.get_interact_options()
	var/found_flock = FALSE
	var/found_stand = FALSE
	for(var/list/entry in options)
		if(entry["id"] == "flock_call")
			found_flock = TRUE
		if(entry["id"] == "stand_still")
			found_stand = TRUE
	TEST_ASSERT(found_flock && found_stand, "SCP-1507 containment interactions are missing.")
	var/list/stress_data = flamingo.scp_containment_system.stress.get_data()
	TEST_ASSERT(islist(stress_data) && islist(stress_data["available_work_types"]) && length(stress_data["available_work_types"]) > 0, "Containment stress data is missing work types.")
	qdel(flamingo)
	pass("Anomalous content, apparition, and containment upgrades work.")
	return 1

/datum/unit_test/weather_fsm_upgrade
	name = "FOUNDATION: weather state transitions and markers"

/datum/unit_test/weather_fsm_upgrade/start_test()
	var/datum/weather/rain = new /datum/weather/rain
	TEST_ASSERT(rain.state_key == "rain" && length(rain.transitions), "Rain weather state metadata is missing.")
	var/datum/weather/hail_state = new /datum/weather/hail
	TEST_ASSERT(hail_state.state_key == "hail", "Hail weather state is missing.")
	TEST_ASSERT(SSweather.get_weather_type("Hail") == /datum/weather/hail, "Hail weather type lookup failed.")
	TEST_ASSERT(SSweather.get_weather_type("Sandfall") == /datum/weather/sandfall, "Sandfall weather type lookup failed.")
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for weather test.")
	var/obj/effect/weather_marker/marker = new /obj/effect/weather_marker(T)
	marker.has_icy_weather = TRUE
	marker.has_water_weather = FALSE
	marker.autostart = FALSE
	SSweather.register_weather_marker(marker)
	TEST_ASSERT(marker in SSweather.weather_markers, "Weather marker was not registered.")
	TEST_ASSERT(SSweather.weather_state_supported(T.z, /datum/weather/snow), "Icy weather marker should allow snow.")
	TEST_ASSERT(!SSweather.weather_state_supported(T.z, /datum/weather/rain), "Icy-only weather marker should block rain.")
	TEST_ASSERT(SSweather.set_weather(T.z, "Hail", 1), "Set Weather failed for Hail.")
	var/datum/weather/active = SSweather.get_weather_for_z(T.z)
	TEST_ASSERT(active && active.state_key == "hail", "Set Weather did not activate the Hail state.")
	SSweather.set_weather(T.z, "Clear")
	var/datum/weather/ambient_check = new /datum/weather
	ambient_check.ambient_sound = 'sounds/effects/weather/rain_heavy.ogg'
	ambient_check.lightning = TRUE
	ambient_check.last_ambient = -1
	var/mob/living/carbon/human/weather_mob = new /mob/living/carbon/human(T)
	ambient_check.tick(list(weather_mob))
	TEST_ASSERT(ambient_check.last_ambient > world.time, "Weather ambient tick should advance even for clientless mobs without playing globally.")
	QDEL_IN(weather_mob, 1)
	qdel(ambient_check)
	qdel(marker)
	qdel(rain)
	qdel(hail_state)
	pass("Weather state transitions and markers work.")
	return 1

/datum/unit_test/recontainment_upgrades
	name = "FOUNDATION: remaining recontainment devices"

/datum/unit_test/recontainment_upgrades/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for recontainment test.")
	var/obj/machinery/scp_recontainment/light_chamber/chamber = new(T)
	TEST_ASSERT(chamber, "SCP-017 light chamber failed to initialize.")
	var/list/chamber_data = chamber.tgui_data(null)
	TEST_ASSERT(islist(chamber_data) && istext(chamber_data["scp017_status"]), "SCP-017 chamber data missing.")
	var/obj/machinery/scp_recontainment/remote_shutoff/shutoff = new(T)
	TEST_ASSERT(shutoff, "SCP-263 remote shutoff failed to initialize.")
	var/list/shutoff_data = shutoff.tgui_data(null)
	TEST_ASSERT(islist(shutoff_data) && ("tv_active" in shutoff_data), "SCP-263 shutoff data missing.")
	var/obj/machinery/scp_recontainment/sealing_terminal/terminal = new(T)
	TEST_ASSERT(terminal, "SCP-076 sealing terminal failed to initialize.")
	var/list/terminal_data = terminal.tgui_data(null)
	TEST_ASSERT(islist(terminal_data) && ("scp_state" in terminal_data), "SCP-076 terminal data missing.")
	var/obj/item/stock_parts/circuitboard/scp076_sealing_terminal/board = new(T)
	TEST_ASSERT(board.build_path == /obj/machinery/scp_recontainment/sealing_terminal, "SCP-076 circuitboard build path mismatch.")
	var/obj/item/scp017_light_suppressor/suppressor = new(T)
	var/obj/item/scp939_sound_lure/lure = new(T)
	TEST_ASSERT(suppressor && lure, "Portable recontainment items failed to initialize.")
	var/obj/scp263/tv = new(T)
	TEST_ASSERT(tv && !tv.shutdown_contest(), "Idle SCP-263 should report no active broadcast to shut down.")
	qdel(tv)
	qdel(lure)
	qdel(suppressor)
	qdel(board)
	qdel(terminal)
	qdel(shutoff)
	qdel(chamber)
	pass("Remaining recontainment devices initialize and expose controls.")
	return 1

/datum/unit_test/roundstart_containment_reset
	name = "FOUNDATION: stale persistence does not trigger cascade at round start"

/datum/unit_test/roundstart_containment_reset/start_test()
	var/datum/scp_persistence_manager/M = SSscp_persistence.manager
	TEST_ASSERT(M, "SCP persistence manager is missing.")
	var/datum/scp_instance/stale = new /datum/scp_instance("9999")
	stale.containment_status = SCP_STATUS_BREACHED
	stale.containment_health = 0
	stale.current_state = "breached"
	M.scp_instances["9999"] = stale
	var/datum/scp_chain_breach/CB = new /datum/scp_chain_breach()
	TEST_ASSERT(CB.count_breached() == 0, "Stale persisted breach should not count as an active breach.")
	M.reset_round_state()
	TEST_ASSERT(stale.containment_status == "contained" && stale.containment_health == 100, "Round state reset should clear loaded breach state.")
	TEST_ASSERT(M.active_breaches == 0, "Round state reset should clear active breaches.")
	M.scp_instances.Remove("9999")
	qdel(CB)
	qdel(stale)
	pass("Round-start persistence reset prevents stale cascade alerts.")
	return 1

/datum/unit_test/scp457_skill_ai
	name = "SCP-457: AI evaluates and uses its skills"

/datum/unit_test/scp457_skill_ai/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-457 AI test.")
	var/mob/living/simple_animal/hostile/scp457/flame = new /mob/living/simple_animal/hostile/scp457(T)
	TEST_ASSERT(flame && istype(flame.ai_controller, /datum/ai_controller/scp457), "SCP-457 did not initialize its AI controller.")
	var/datum/ai_controller/scp457/controller = flame.ai_controller
	var/mob/living/carbon/human/test_target = new /mob/living/carbon/human(T)
	flame.faction = "test_flame"
	test_target.faction = "test_target"
	var/obj/item/paper/fuel = new /obj/item/paper(T)
	flame.current_heat = 10
	var/list/scores = controller.score_skills(flame)
	TEST_ASSERT((scores["consume"] || 0) >= 20, "AI should value consuming nearby fuel when heat is low.")
	flame.current_heat = 100
	controller.set_blackboard_key(AI_BB_TARGET, test_target)
	scores = controller.score_skills(flame)
	TEST_ASSERT((scores["heat_vent"] || 0) > 0, "AI should value Heat Vent against a nearby threat.")
	TEST_ASSERT((scores["fire_wall"] || 0) > 0, "AI should value Fire Wall against a nearby threat.")
	TEST_ASSERT(controller.execute_best_skill(flame), "AI failed to execute a selected skill.")
	TEST_ASSERT(controller.last_skill_used, "AI did not record the skill it used.")
	qdel(fuel)
	qdel(test_target)
	qdel(flame)
	pass("SCP-457 AI evaluates and uses its skills.")
	return 1

/datum/unit_test/scp_unique_ais
	name = "SCP-082, SCP-049 and SCP-106: tailored AIs evaluate and use their skills"

/datum/unit_test/scp_unique_ais/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP unique AI test.")

	var/mob/living/carbon/human/scp082/gourmand = new /mob/living/carbon/human/scp082(T)
	TEST_ASSERT(istype(gourmand.ai_controller, /datum/ai_controller/scp082), "SCP-082 did not initialize its AI controller.")
	var/datum/ai_controller/scp082/gourmand_ai = gourmand.ai_controller
	var/mob/living/carbon/human/victim = new /mob/living/carbon/human(T)
	gourmand.last_interaction_time = world.time
	gourmand.hungering = TRUE
	gourmand_ai.set_blackboard_key(AI_BB_TARGET, victim)
	var/list/scores = gourmand_ai.score_skills(gourmand)
	TEST_ASSERT((scores["feast"] || 0) > 0, "SCP-082 AI should value feasting on an adjacent human while hungering.")
	TEST_ASSERT(gourmand_ai.execute_best_skill(gourmand), "SCP-082 AI failed to execute its feast skill.")
	TEST_ASSERT(gourmand_ai.last_skill_used == "feast", "SCP-082 AI did not record its feast skill.")
	TEST_ASSERT(!gourmand.hungering, "SCP-082 feast should sate its hunger.")
	qdel(victim)
	qdel(gourmand)

	var/mob/living/carbon/human/scp049/doctor = new /mob/living/carbon/human/scp049(T)
	TEST_ASSERT(istype(doctor.ai_controller, /datum/ai_controller/scp049), "SCP-049 did not initialize its AI controller.")
	var/datum/ai_controller/scp049/doctor_ai = doctor.ai_controller
	var/mob/living/carbon/human/patient = new /mob/living/carbon/human(T)
	doctor.last_interaction_time = world.time
	patient.humanStageHandler.setStage("Pestilence", 1)
	doctor_ai.set_blackboard_key(AI_BB_TARGET, patient)
	scores = doctor_ai.score_skills(doctor)
	TEST_ASSERT((scores["cure"] || 0) > 0, "SCP-049 AI should value curing an adjacent infected human.")
	TEST_ASSERT(doctor_ai.execute_best_skill(doctor), "SCP-049 AI failed to execute its cure skill.")
	TEST_ASSERT(doctor_ai.last_skill_used == "cure", "SCP-049 AI did not record its cure skill.")
	TEST_ASSERT(patient.stat == DEAD, "SCP-049 AI should attempt to cure a live infected human.")
	doctor_ai.set_blackboard_key(AI_BB_TARGET, patient)
	TEST_ASSERT(doctor_ai.execute_best_skill(doctor), "SCP-049 AI failed to prepare its cure grab.")
	var/obj/item/grab/cure_grab = doctor.get_active_hand()
	TEST_ASSERT(istype(cure_grab) && istype(cure_grab.current_grab, /datum/grab/plague_doctor/aggressive), "SCP-049 AI did not ready an aggressive cure grab.")
	qdel(patient)
	qdel(doctor)

	var/mob/living/carbon/human/scp106/oldman = new /mob/living/carbon/human/scp106(T)
	TEST_ASSERT(istype(oldman.ai_controller, /datum/ai_controller/scp106), "SCP-106 did not initialize its AI controller.")
	var/datum/ai_controller/scp106/oldman_ai = oldman.ai_controller
	var/mob/living/carbon/human/prey = new /mob/living/carbon/human(T)
	oldman_ai.set_blackboard_key(AI_BB_TARGET, prey)
	scores = oldman_ai.score_skills(oldman)
	TEST_ASSERT((scores["strike"] || 0) > 0, "SCP-106 AI should value striking an adjacent human.")
	TEST_ASSERT(oldman_ai.execute_best_skill(oldman), "SCP-106 AI failed to execute its strike skill.")
	TEST_ASSERT(oldman_ai.last_skill_used == "strike", "SCP-106 AI did not record its strike skill.")
	TEST_ASSERT(prey.weakened > 0, "SCP-106 strike should knock down its prey.")
	qdel(prey)
	qdel(oldman)

	pass("SCP-082, SCP-049 and SCP-106 have tailored AIs that evaluate and use their skills.")
	return 1

/datum/unit_test/scp_lowpop_policy
	name = "SCP low-pop policy gates autonomous AI and breaches"

/datum/unit_test/scp_lowpop_policy/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP low-pop policy test.")
	var/list/old_round_players = GLOB.round_player_list.Copy()
	GLOB.round_player_list.Cut()
	var/mob/living/carbon/human/scp082/gourmand = new /mob/living/carbon/human/scp082(T)
	TEST_ASSERT(scp_lowpop_suppression_active(), "Low-pop suppression should be active with no joined players.")
	TEST_ASSERT(get_scp_autonomous_threat_cap() == 0, "Low-pop threat cap should be zero.")
	TEST_ASSERT(scp_autonomous_containment_scale() == 0, "Low-pop containment pressure should be disabled.")
	TEST_ASSERT(!scp_can_run_autonomous_ai(gourmand), "Low-pop should suppress unpossessed hostile SCP AI.")
	TEST_ASSERT(!scp_can_autonomously_breach(gourmand), "Low-pop should suppress autonomous hostile SCP breaches.")
	TEST_ASSERT(scp_can_autonomously_breach(gourmand, TRUE), "Forced breaches should bypass low-pop suppression.")
	var/datum/controller/subsystem/foundation_events/foundation = SSfoundation_events
	TEST_ASSERT(foundation, "Foundation events subsystem missing.")
	foundation.scp_lowpop_override = TRUE
	TEST_ASSERT(scp_lowpop_override_active(), "Admin low-pop override flag should be active.")
	TEST_ASSERT(!scp_lowpop_suppression_active(), "Admin override should disable low-pop suppression.")
	TEST_ASSERT(get_scp_autonomous_threat_cap() > 0, "Admin override should lift the low-pop threat cap.")
	TEST_ASSERT(scp_can_run_autonomous_ai(gourmand), "Admin override should allow SCP autonomous AI below population threshold.")
	TEST_ASSERT(scp_can_autonomously_breach(gourmand), "Admin override should allow autonomous SCP breaches below population threshold.")
	foundation.scp_lowpop_override = FALSE
	for(var/i in 1 to SCP_LOWPOP_THRESHOLD)
		GLOB.round_player_list += new /datum()
	TEST_ASSERT(!scp_lowpop_suppression_active(), "Reaching the low-pop threshold should exit suppression.")
	TEST_ASSERT(get_scp_autonomous_threat_cap() >= 1, "Threat cap should be positive at the low-pop threshold.")
	TEST_ASSERT(scp_autonomous_containment_scale() > 0, "Containment pressure should resume at the low-pop threshold.")
	GLOB.round_player_list.Cut()
	GLOB.round_player_list += old_round_players
	qdel(gourmand)
	pass("SCP low-pop policy gates autonomous AI and breaches.")
	return 1

/datum/unit_test/scp247_1507_theming
	name = "SCP-247 and SCP-1507: lore-aligned AI, containment and codex"

/datum/unit_test/scp247_1507_theming/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-247/1507 theming test.")

	var/mob/living/simple_animal/hostile/scp247/kitty = new(T)
	TEST_ASSERT(istype(kitty.ai_controller, /datum/ai_controller/scp247), "SCP-247 did not initialize its lure AI controller.")
	TEST_ASSERT(kitty.min_fire_distance >= 7, "SCP-247 illusion field should cover a wider range.")
	var/datum/ai_controller/scp247/kitty_ai = kitty.ai_controller
	var/mob/living/carbon/human/victim = new /mob/living/carbon/human(T)
	kitty_ai.begin_lure(victim)
	TEST_ASSERT(kitty_ai.luring_target == victim && !kitty_ai.mauling, "SCP-247 should begin by luring its target.")
	for(var/i in 1 to 4)
		kitty_ai.on_petted(victim)
	TEST_ASSERT(kitty_ai.mauling, "SCP-247 should maul after accepting enough affection.")
	qdel(victim)
	qdel(kitty)

	var/mob/living/simple_animal/hostile/retaliate/scp1507/flamingo = new(T)
	TEST_ASSERT(flamingo.SCP && flamingo.SCP.min_playercount == 15, "SCP-1507 should have a population gate.")
	SSweather.set_weather(T.z, "Clear")
	TEST_ASSERT(!flamingo.is_in_rain(), "SCP-1507 should not be distressed without active rain.")
	TEST_ASSERT(SSscp_codex && SSscp_codex.manager && SSscp_codex.manager.entries["1507"], "SCP-1507 codex entry missing.")
	qdel(flamingo)

	var/obj/machinery/scp_recontainment/speaker/lure = new(T)
	TEST_ASSERT(findtext(lure.name, "Handler Lure"), "SCP-1507 recontainment device should be framed as a handler lure.")
	qdel(lure)

	pass("SCP-247 and SCP-1507 match their lore: lure-and-maul AI, wider illusion, silent rain-averse flock, handler lure and codex.")
	return 1

/datum/unit_test/scp_research_phase1
	name = "SCP research: unified console data, next steps, insight progress, safety and decay"

/datum/unit_test/scp_research_phase1/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP research phase 1 test.")

	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	var/mob/living/simple_animal/hostile/scp017/voidling = null
	if(!research)
		voidling = new /mob/living/simple_animal/hostile/scp017(T)
		research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 did not register a research datum.")
	var/list/data = scp_database_full_data(null, "017", "detail")
	TEST_ASSERT(islist(data["tier_thresholds"]) && length(data["tier_thresholds"]) == 5, "Research tier thresholds missing from console data.")
	TEST_ASSERT(islist(data["tier_names"]) && length(data["tier_names"]) == 6, "Research tier names missing from console data.")
	TEST_ASSERT(islist(data["experiments"]) && length(data["experiments"]) > 0, "Experiments not included in unified console data.")
	var/found_step = FALSE
	if(islist(data["next_steps"]))
		for(var/list/step in data["next_steps"])
			if(istext(step["text"]))
				found_step = TRUE
				break
	TEST_ASSERT(found_step, "Next steps did not include any actionable research step.")

	var/datum/scp_research_director/D = GLOB.scp_research_director
	var/datum/scp_tech_tree/tree = D.tech_tree
	D.observe_progress("anomaly_residual_charge", 5, 15, "017", null)
	var/list/progress = tree.insight_progress["anomaly_residual_charge"]
	TEST_ASSERT(islist(progress) && progress["current"] >= 5 && progress["target"] == 15, "Insight progress was not tracked.")

	D.safety_rating = 100
	D.record_safety_violation("safety_standard")
	TEST_ASSERT(D.safety_rating == 95, "Safety violation should reduce the site safety rating.")
	D.restore_safety(2)
	TEST_ASSERT(D.safety_rating == 97, "Safe practice should restore the safety rating.")
	D.safety_rating = 100

	var/mob/living/carbon/human/scp106/oldman = new /mob/living/carbon/human/scp106(T)
	if(!tree.nodes["basic_containment"].unlocked)
		tree.unlock_node("basic_containment", "test")
	var/datum/scp_tech_node/victim = tree.apply_round_decay("106")
	TEST_ASSERT(victim, "Keter breach decay should select an unlocked capability node.")
	TEST_ASSERT(!victim.unlocked && victim.decayed, "Decayed node should be locked and marked degraded.")
	TEST_ASSERT(!tree.unlocked_nodes[victim.node_id], "Decayed node should be removed from unlocked nodes.")
	TEST_ASSERT(victim.research_cost == round(victim.base_research_cost / 2), "Decayed node should re-purchase at half cost.")
	victim.unlocked = TRUE
	victim.decayed = FALSE
	victim.research_cost = victim.base_research_cost
	tree.unlocked_nodes[victim.node_id] = victim
	qdel(oldman)
	if(voidling)
		qdel(voidling)
	pass("SCP research phase 1 data, tracker, safety and decay behavior works.")
	return 1

/datum/unit_test/scp_research_phase2
	name = "SCP research: timed procedures replace instant tests and enforce requirements"

/datum/unit_test/scp_research_phase2/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP research phase 2 test.")
	var/mob/living/scp/scp1128/voidling = new /mob/living/scp/scp1128(T)
	TEST_ASSERT(voidling && voidling.SCP && voidling.SCP.research, "SCP-1128 did not register a research datum.")
	var/datum/scp_research/research = voidling.SCP.research
	research.research_level = SCP_RESEARCH_BASIC
	var/datum/scp_experiment/instrumented = scp_experiment_get("instrumented_assay")
	TEST_ASSERT(instrumented && instrumented.requires_tool == /obj/item/device/scp_anomaly_scanner, "Instrumented Assay should require an anomalous object scanner.")
	var/datum/scp_experiment/cross_test = scp_experiment_get("cross_anomaly_test")
	TEST_ASSERT(cross_test && cross_test.second_scp_required, "Cross-Anomaly Trial should require a second anomaly.")
	var/datum/scp_experiment/field = scp_experiment_get("field_interaction")
	TEST_ASSERT(field, "Direct Interaction Trial procedure is missing.")
	TEST_ASSERT(scp_experiment_get("scp1507_flock_dynamics") && scp_experiment_get("scp247_affection_threshold"), "New per-SCP procedures are missing.")

	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	var/list/reasons_no_tool = instrumented.get_reasons(research, "1128", researcher)
	TEST_ASSERT(reasons_no_tool.len && findtext(jointext(reasons_no_tool, " "), "scanner"), "Missing scanner should be reported as a procedure requirement.")
	var/obj/item/device/scp_anomaly_scanner/scanner = new /obj/item/device/scp_anomaly_scanner(researcher)
	researcher.put_in_active_hand(scanner)
	var/list/reasons_with_tool = instrumented.get_reasons(research, "1128", researcher)
	TEST_ASSERT(!findtext(jointext(reasons_with_tool, " "), "scanner"), "Holding a scanner should satisfy the tool requirement.")
	cross_test.second_scp_range = -1
	var/list/cross_reasons = cross_test.get_reasons(research, "1128", researcher)
	TEST_ASSERT(findtext(jointext(cross_reasons, " "), "another anomaly"), "Cross-Anomaly Trial should report the missing second anomaly.")
	cross_test.second_scp_range = 8
	TEST_ASSERT(scp_researcher_has_tool(researcher, /obj/item/device/scp_anomaly_scanner), "Scanner should be detected in hand.")
	TEST_ASSERT(!scp_second_scp_in_range("1128", -1), "Lone anomaly should not satisfy the second anomaly requirement.")

	TEST_ASSERT(!scp_research_handle_action("PRG_log_test", list("test_type" = "observation", "risk" = "low"), researcher, "1128", T, TRUE), "Instant test action should no longer be handled.")
	TEST_ASSERT(start_scp_experiment("field_interaction", researcher, "1128"), "Direct Interaction Trial procedure should start.")
	TEST_ASSERT(SSscp_experiments.is_running_for_designation("1128"), "Started procedure should be running.")
	TEST_ASSERT(jointext(field.get_reasons(research, "1128", researcher), " "), "Second procedure on same anomaly should be blocked while one runs.")
	TEST_ASSERT(abort_scp_experiment("1128", researcher), "Started procedure should abort cleanly.")
	qdel(researcher)
	qdel(voidling)
	pass("SCP research phase 2 procedures enforce requirements and replace instant test actions.")
	return 1

/datum/unit_test/scp_research_phase3
	name = "SCP research: project templates, team bonuses and specialization lock"

/datum/unit_test/scp_research_phase3/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP research phase 3 test.")
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	D.reset_round_state()
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase3"
	var/datum/scp_project_template/template = get_scp_project_template("containment_reinforcement")
	TEST_ASSERT(template && template.required_points == 300 && template.reward_buff_stat == "containment_floor", "Containment Reinforcement template missing or malformed.")
	var/datum/scp_project_template/cm_template = get_scp_project_template("countermeasure_trial")
	TEST_ASSERT(cm_template && cm_template.requires_target && cm_template.reward_unlock_cm_node, "Countermeasure Field Trial template missing or malformed.")
	TEST_ASSERT(scp_countermeasure_node_for_designation("513") == "cm_513_dampener", "Countermeasure node mapping helper failed.")

	var/datum/scp_research_team/team = D.create_team("Phase 3 Test Team", researcher)
	TEST_ASSERT(team && (researcher.ckey in team.members), "Team creation failed.")
	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 research datum missing.")

	var/datum/researcher_profile/profile = SSresearcher_progression.get_profile(researcher.ckey)
	var/xp_before = profile.xp
	var/datum/scp_research_project/project = D.create_project_from_template("containment_reinforcement", researcher)
	TEST_ASSERT(project && project.template_id == "containment_reinforcement", "Project creation from template failed.")
	TEST_ASSERT(project.team_id == team.id, "Project should auto-link to the creator's team.")
	TEST_ASSERT(project.proposed_by_ckey == researcher.ckey && (researcher.ckey in project.contributors), "Project proposer should be recorded as contributor.")
	TEST_ASSERT(D.approve_project(project, researcher), "Project approval failed.")
	project.milestones_reached = list(25, 50, 75)
	var/pool_before = D.site_research_points
	project.contributed_points = project.required_points - 5
	D.on_points_earned(research, 10, "phase3_test", researcher)
	TEST_ASSERT(project.status == "completed", "Project should complete when contributed points reach required points.")
	TEST_ASSERT(D.get_buff_bonus("containment_floor") >= 5, "Completed containment project should grant the containment floor buff.")
	TEST_ASSERT(D.site_research_points > pool_before, "Completed project should award a site pool bonus.")
	var/expected_xp = round(template.reward_xp * 1.1)
	TEST_ASSERT(profile.xp - xp_before == expected_xp, "Team project should award reward XP plus 10% team bonus.")
	TEST_ASSERT(length(D.get_active_buffs_data()) >= 1, "Active project buff data missing.")

	var/datum/scp_experiment/instrumented = scp_experiment_get("instrumented_assay")
	TEST_ASSERT(instrumented.get_test_category() == "passive", "Procedure test category mapping failed.")
	TEST_ASSERT(SSresearcher_progression.set_specialization(researcher.ckey, "memetic_science"), "Initial specialization selection should be allowed.")
	TEST_ASSERT(profile.round_active, "Research activity should mark the researcher active for the round.")
	TEST_ASSERT(!SSresearcher_progression.set_specialization(researcher.ckey, "field_research"), "Specialization should lock after research activity starts this round.")
	TEST_ASSERT(SSresearcher_progression.can_change_specialization(researcher.ckey, "field_research"), "Locked specialization change should report a reason.")
	D.reset_round_state()
	TEST_ASSERT(!profile.round_active, "Round reset should clear researcher activity lock.")
	TEST_ASSERT(SSresearcher_progression.set_specialization(researcher.ckey, "field_research"), "Specialization change should be allowed again after round reset.")
	TEST_ASSERT(D.get_buff_bonus("containment_floor") == 0, "Round reset should clear active project buffs.")
	SSresearcher_progression.profiles -= researcher.ckey
	qdel(voidling)
	qdel(researcher)
	pass("SCP research phase 3 project templates, team XP and specialization locks work.")
	return 1

/datum/unit_test/scp_research_phase4
	name = "SCP research: buff display, codex hints, expanded procedures and team picker"

/datum/unit_test/scp_research_phase4/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP research phase 4 test.")
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	D.reset_round_state()
	D.add_site_buff("ut_buff", "Test Research Buff", "research_multiplier", 0.10, 5 MINUTES)
	var/list/buffs = D.get_active_buffs_data()
	TEST_ASSERT(length(buffs) == 1 && findtext(buffs[1]["display"], "+10% research"), "Buff data should include a formatted display string.")
	D.reset_round_state()

	var/mob/living/carbon/human/scp912/armor = new /mob/living/carbon/human/scp912(T)
	TEST_ASSERT(armor && armor.SCP && armor.SCP.research, "SCP-912 did not register a research datum.")
	var/list/research_data = armor.SCP.research.get_data()
	TEST_ASSERT(!("can_test" in research_data), "Legacy can_test field should be removed from research data.")

	var/datum/scp_experiment/meter_audit = scp_experiment_get("containment_audit")
	TEST_ASSERT(meter_audit && meter_audit.requires_tool == /obj/item/device/scp_containment_meter, "Containment Stress Audit should require a containment meter.")
	TEST_ASSERT(meter_audit.equipment_label() == "a containment meter", "Containment meter equipment label incorrect.")
	TEST_ASSERT(scp_experiment_get("scp457_combustion_assay") && scp_experiment_get("scp1048_assembly_study") && scp_experiment_get("scp610_infection_assay") && scp_experiment_get("scp343_compliance_interview") && scp_experiment_get("scp2427_starvation_study"), "New per-SCP procedures are missing.")

	var/list/cm_data = get_countermeasure_data("096")
	TEST_ASSERT(cm_data && cm_data["name"] == "SCRAMBLE Goggles" && cm_data["node_id"] == "cm_096_scramble_goggles", "SCP-096 countermeasure data missing.")
	TEST_ASSERT(scp_countermeasure_node_for_designation("035") == "cm_035_memetic_scrubber" && scp_countermeasure_node_for_designation("966") == "cm_966_thermal_optics", "New countermeasure node mappings missing.")
	TEST_ASSERT(D.tech_tree.get_node("cm_096_scramble_goggles") && D.tech_tree.get_node("cm_035_memetic_scrubber") && D.tech_tree.get_node("cm_966_thermal_optics"), "New countermeasure tech nodes missing.")
	TEST_ASSERT(D.tech_tree.get_node("peer_review_boards") && D.tech_tree.get_node("trauma_mitigation") && D.tech_tree.get_node("signal_analysis") && D.tech_tree.get_node("prototype_machining"), "New capability tech nodes missing.")

	var/list/codex_display = SSscp_codex?.manager ? SSscp_codex.manager.get_entry_display("ut_phase4_ckey", "999") : null
	TEST_ASSERT(islist(codex_display) && istext(codex_display["next_unlock"]), "Codex display should explain the next unlock step.")
	if(SSscp_codex?.manager)
		SSscp_codex.manager.player_codexes -= "ut_phase4_ckey"

	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase4"
	var/datum/scp_research_team/team_a = D.create_team("Alpha Phase 4 Team", researcher)
	var/datum/scp_research_team/team_b = D.create_team("Beta Phase 4 Team", researcher)
	var/datum/scp_research_project/project = D.create_project_from_template("cross_anomaly_survey", researcher, null, team_b.id)
	TEST_ASSERT(project && project.team_id == team_b.id && team_b.id != team_a.id, "Explicit team picker should override auto team assignment.")
	D.reset_round_state()
	SSresearcher_progression.profiles -= researcher.ckey
	qdel(researcher)
	qdel(armor)
	pass("SCP research phase 4 formatting, content and team picker behavior works.")
	return 1

/datum/unit_test/scp939_sound_ai
	name = "SCP-939: own AI only pursues heard sounds and does not smash windows"

/datum/unit_test/scp939_sound_ai/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-939 AI test.")
	var/turf/mid
	var/turf/target_turf
	for(var/direction in list(EAST, WEST, NORTH, SOUTH))
		var/turf/a = get_step(T, direction)
		var/turf/b = a ? get_step(a, direction) : null
		if(!a || !b || a.density || b.density || a.opacity || b.opacity)
			continue
		var/blocked = FALSE
		for(var/atom/A in a)
			if(A.opacity)
				blocked = TRUE
				break
		for(var/atom/A in b)
			if(A.opacity)
				blocked = TRUE
				break
		if(blocked)
			continue
		mid = a
		target_turf = b
		break
	TEST_ASSERT(mid && target_turf, "No clear 2-tile test line available for SCP-939 AI test.")
	var/mob/living/simple_animal/hostile/scp939/hunter = new /mob/living/simple_animal/hostile/scp939(T)
	TEST_ASSERT(hunter && istype(hunter.ai_controller, /datum/ai_controller/scp939), "SCP-939 did not initialize its own AI controller.")
	var/datum/ai_controller/scp939/controller = hunter.ai_controller
	controller.paused = TRUE
	var/mob/living/carbon/human/prey = new /mob/living/carbon/human(target_turf)
	prey.noise_level = 0
	hunter.add_perceived(prey, "sound")
	controller.set_blackboard_key(AI_BB_TARGET, prey)
	var/datum/bt_node/action/scp939_validate/validate = new
	TEST_ASSERT(validate.tick(controller) == BT_FAILURE, "Silent targets should be rejected even if a stale perceived entry exists.")
	TEST_ASSERT(!controller.get_blackboard_value(AI_BB_TARGET), "Silent target should be cleared from the blackboard.")

	prey.noise_level = 10
	hunter.add_perceived(prey, "sound")
	controller.set_blackboard_key(AI_BB_TARGET, prey)
	TEST_ASSERT(validate.tick(controller) == BT_SUCCESS, "A noisy target in earshot should validate as prey.")

	var/obj/structure/window/basic/glass = new /obj/structure/window/basic(mid)
	TEST_ASSERT(glass && glass.density, "Test window did not initialize.")
	var/window_health = glass.get_current_health()
	hunter.add_perceived(prey, "pack")
	controller.use_pathfinding = FALSE
	var/datum/bt_node/action/scp939_move_to_sound/mover = new
	TEST_ASSERT(mover.tick(controller) == BT_FAILURE, "939 should give up on prey behind a dense window instead of smashing it.")
	TEST_ASSERT(glass.get_current_health() == window_health, "939 should not damage windows while moving.")
	TEST_ASSERT(!controller.get_blackboard_value(AI_BB_TARGET), "Blocked target should be cleared.")
	qdel(glass)
	qdel(prey)
	qdel(hunter)
	pass("SCP-939 AI only hunts heard prey and refuses to smash windows.")
	return 1

/datum/unit_test/scp_cross_interactions
	name = "SCP cross-interactions: registry coverage, research gating and 294/500 hook"

/datum/unit_test/scp_cross_interactions/start_test()
	var/datum/controller/subsystem/scp_cross_interactions/S = SSscp_cross_interactions
	TEST_ASSERT(S && S.setup_complete, "Cross-interaction subsystem is missing or not initialized.")
	TEST_ASSERT(length(S.interactions) >= 70, "Expected at least 70 registered cross-interactions, found [length(S.interactions)].")
	var/list/expected = list(
		"914_refine_500", "914_refine_113", "914_refine_513", "914_refine_427",
		"500_cure_008", "500_cure_049_touch", "500_cure_513_stalked", "500_cure_013",
		"427_heal_008_infection", "5000_suit_035", "3349_liquid_008", "216_vault_500",
		"263_quiz_012", "682_999", "682_076", "682_096", "073_076", "073_096",
		"076_079", "939_079", "247_1507", "082_1507", "1128_1507", "999_966",
		"999_1048", "178_966", "714_035", "079_263", "079_2427-3", "049_sense_610_flesh",
		"610_3199", "294_500", "105_966", "408_173", "458_082", "458_999",
		"420-J_999", "079_1981", "106_1499", "399_914", "078_999", "912_076",
		"912_035", "1102_079",
	)
	for(var/id in expected)
		TEST_ASSERT(S.interactions[id], "Cross-interaction '[id]' is not registered.")

	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for cross-interaction test.")
	var/obj/machinery/scp294/machine = new /obj/machinery/scp294(T)
	var/obj/item/reagent_containers/pill/scp500/pill = new /obj/item/reagent_containers/pill/scp500(T)
	TEST_ASSERT(machine && pill, "Failed to create test atoms for cross-interaction test.")
	var/list/found294 = find_scp_atoms("294")
	var/list/found500 = find_scp_atoms("500")
	TEST_ASSERT(machine in found294, "find_scp_atoms did not include the test SCP-294.")
	TEST_ASSERT(pill in found500, "find_scp_atoms did not include the test SCP-500.")

	var/datum/cross_scp_interaction/I = S.interactions["294_500"]
	TEST_ASSERT(I, "SCP-294/SCP-500 interaction datum missing.")
	var/old_discovered = I.discovered
	var/old_last = I.last_trigger_time
	var/old_count = I.trigger_count
	I.discovered = FALSE
	I.last_trigger_time = world.time - I.cooldown - 1
	I.trigger_count = 0
	TEST_ASSERT(!S.trigger_cross_interaction("294_500", machine, pill), "Undiscovered interaction should not trigger.")

	I.discovered = FALSE
	var/list/masked_data = scp_database_full_data(null, null, "overview")
	var/masked_ok = FALSE
	if(islist(masked_data["interactions"]))
		for(var/list/entry in masked_data["interactions"])
			if(entry["id"] == "294_500")
				masked_ok = entry["scp1"] == "?" && entry["scp2"] == "?" && entry["name"] != I.name
				break
	TEST_ASSERT(masked_ok, "Undiscovered interactions should be masked in console data.")

	I.discovered = FALSE
	var/datum/scp_research/r294 = GLOB.scp_research_tracker.get_research("294")
	var/datum/scp_research/r500 = GLOB.scp_research_tracker.get_research("500")
	TEST_ASSERT(r294 && r500, "Research datums for SCP-294/SCP-500 missing.")
	var/old_l294 = r294.research_level
	var/old_l500 = r500.research_level
	r294.research_level = SCP_RESEARCH_FULL
	r500.research_level = SCP_RESEARCH_FULL
	var/found_lead = FALSE
	for(var/list/step in scp_research_build_next_steps(null))
		if(step["kind"] == "cross_interaction")
			found_lead = TRUE
			break
	TEST_ASSERT(found_lead, "Next steps should surface ready cross-interaction leads.")

	I.discovered = TRUE
	I.last_trigger_time = world.time - I.cooldown - 1
	TEST_ASSERT(S.trigger_cross_interaction("294_500", machine, pill), "Discovered interaction with sufficient research should trigger.")
	TEST_ASSERT(I.trigger_count == 1, "Trigger count should increment on a successful interaction.")
	TEST_ASSERT(!(/datum/reagent/scp500 in machine.blacklist), "SCP-294 should synthesize SCP-500 after the interaction.")
	TEST_ASSERT(!S.trigger_cross_interaction("294_500", machine, pill), "Cooldown should block an immediate re-trigger.")

	var/obj/structure/scp078/sign = new /obj/structure/scp078(T)
	var/mob/living/scp999/slime = new /mob/living/scp999(T)
	TEST_ASSERT(sign && slime, "Failed to create SCP-078/SCP-999 test atoms.")
	var/datum/cross_scp_interaction/I_sign = S.interactions["078_999"]
	TEST_ASSERT(I_sign, "SCP-078/SCP-999 interaction datum missing.")
	var/old_disc_sign = I_sign.discovered
	var/old_last_sign = I_sign.last_trigger_time
	var/old_count_sign = I_sign.trigger_count
	I_sign.discovered = FALSE
	I_sign.last_trigger_time = world.time - I_sign.cooldown - 1
	I_sign.trigger_count = 0
	TEST_ASSERT(S.trigger_cross_interaction("078_999", sign, slime, TRUE), "Forced SCP-078/SCP-999 interaction should execute.")
	TEST_ASSERT(I_sign.trigger_count == 1, "Forced interaction should record a trigger.")
	I_sign.discovered = old_disc_sign
	I_sign.last_trigger_time = old_last_sign
	I_sign.trigger_count = old_count_sign
	qdel(sign)
	qdel(slime)

	I.discovered = old_discovered
	I.last_trigger_time = old_last
	I.trigger_count = old_count
	r294.research_level = old_l294
	r500.research_level = old_l500
	qdel(machine)
	qdel(pill)
	pass("Cross-interaction registry coverage, research gating, masking and event hook work.")
	return 1

/datum/unit_test/scp_research_ui_data
	name = "SCP research UI data: readiness flags, active runs, team permissions and template rewards"

/datum/unit_test/scp_research_ui_data/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP research UI data test.")
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	D.reset_round_state()

	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 research datum missing.")

	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_ui_leader"
	var/mob/living/carbon/human/outsider = new /mob/living/carbon/human(T)
	outsider.ckey = "ut_research_ui_outsider"

	var/list/data = scp_database_full_data(researcher, "017", "detail")
	TEST_ASSERT(islist(data["active_experiments_all"]), "UI data should include active_experiments_all.")
	TEST_ASSERT(islist(data["countermeasure_designations"]) && ("096" in data["countermeasure_designations"]), "UI data should include countermeasure designations.")
	TEST_ASSERT(islist(data["experiments"]) && length(data["experiments"]), "UI data should include experiments.")

	var/scanner_flag_checked = FALSE
	var/subject_flag_checked = FALSE
	for(var/list/procedure in data["experiments"])
		var/p_id = procedure["id"]
		var/p_subject = procedure["subject_ready"]
		var/p_scanner = procedure["scanner_ready"]
		var/p_second = procedure["second_scp_ready"]
		TEST_ASSERT(!isnull(p_subject) && !isnull(p_scanner) && !isnull(p_second), "Experiment entry '[p_id]' readiness: subject=[p_subject] scanner=[p_scanner] second=[p_second].")
		if(procedure["id"] == "instrumented_assay")
			scanner_flag_checked = TRUE
			TEST_ASSERT(procedure["requires_scanner"] && !procedure["scanner_ready"], "Scanner readiness should be false without a scanner in hand.")
		if(procedure["id"] == "controlled_exposure")
			subject_flag_checked = TRUE
			TEST_ASSERT(procedure["subject_required"] && !procedure["subject_ready"], "Subject readiness should be false without an arrived Class-D.")
	TEST_ASSERT(scanner_flag_checked && subject_flag_checked, "Expected generic procedures missing from UI experiment data.")

	var/obj/item/device/scp_anomaly_scanner/scanner = new /obj/item/device/scp_anomaly_scanner(researcher)
	researcher.put_in_active_hand(scanner)
	var/list/with_scanner = scp_experiment_data(researcher, "017")
	for(var/list/procedure in with_scanner["experiments"])
		if(procedure["id"] == "instrumented_assay")
			TEST_ASSERT(procedure["scanner_ready"], "Scanner readiness should be true while holding a scanner.")
			break

	var/list/web_nodes = data["director"]["tech_nodes"]
	var/found_blocked_ids = FALSE
	for(var/list/node in web_nodes)
		if(islist(node["missing_prereqs"]) && length(node["missing_prereqs"]))
			TEST_ASSERT(islist(node["missing_prereq_ids"]) && length(node["missing_prereq_ids"]) == length(node["missing_prereqs"]), "Blocked web nodes should expose missing prerequisite ids.")
			found_blocked_ids = TRUE
			break
	TEST_ASSERT(found_blocked_ids, "Expected at least one blocked web node with missing prerequisites.")

	var/list/templates = data["director"]["project_templates"]
	var/cm_template_ok = FALSE
	var/plain_template_ok = FALSE
	for(var/list/template in templates)
		if(template["id"] == "countermeasure_trial")
			cm_template_ok = template["reward_unlock_cm_node"] == TRUE
		if(template["id"] == "containment_reinforcement")
			plain_template_ok = template["reward_unlock_cm_node"] == FALSE
	TEST_ASSERT(cm_template_ok && plain_template_ok, "Template data should expose reward_unlock_cm_node flags.")

	var/old_level = research.research_level
	research.research_level = SCP_RESEARCH_BASIC
	TEST_ASSERT(start_scp_experiment("field_interaction", researcher, "017"), "Test procedure should start.")
	var/list/active = scp_experiment_active_data()
	var/found_run = FALSE
	for(var/list/run in active)
		if(run["designation"] == "017" && run["id"] == "field_interaction")
			found_run = TRUE
			break
	TEST_ASSERT(found_run, "scp_experiment_active_data should report the running procedure with its designation.")
	TEST_ASSERT(scp_research_handle_action("PRG_abort_experiment", list("designation" = "017"), outsider, null, T, TRUE), "Manager abort by designation should be handled.")
	TEST_ASSERT(!SSscp_experiments.is_running_for_designation("017"), "Manager abort should stop another researcher's procedure.")
	research.research_level = old_level

	var/datum/scp_research_team/team = D.create_team("UI Data Team", researcher)
	TEST_ASSERT(team, "Team creation failed.")
	TEST_ASSERT(D.request_team_join(team, outsider), "Join request failed.")
	TEST_ASSERT(!D.approve_join(team, outsider.ckey, outsider), "Non-leader should not approve join requests.")
	TEST_ASSERT(outsider.ckey in team.join_requests, "Failed approval should leave the join request pending.")
	TEST_ASSERT(!D.deny_join(team, outsider.ckey, outsider), "Non-leader should not deny join requests.")
	TEST_ASSERT(outsider.ckey in team.join_requests, "Failed denial should leave the join request pending.")
	TEST_ASSERT(D.approve_join(team, outsider.ckey, researcher), "Team leader should approve join requests.")
	var/out_ckey = outsider.ckey
	var/members_text = jointext(team.members, ",")
	var/requests_text = jointext(team.join_requests, ",")
	var/team_dump = "leader=[team.leader_ckey] members=[members_text] requests=[requests_text]"
	TEST_ASSERT(out_ckey in team.members, "Approved member '[out_ckey]' missing from team membership ([team_dump]).")
	TEST_ASSERT(!(out_ckey in team.join_requests), "Approved member '[out_ckey]' still in pending requests ([team_dump]).")
	TEST_ASSERT(!D.request_team_join(team, outsider), "Existing members should not be able to request join again.")

	D.reset_round_state()
	SSresearcher_progression.profiles -= researcher.ckey
	SSresearcher_progression.profiles -= outsider.ckey
	qdel(scanner)
	qdel(outsider)
	qdel(researcher)
	qdel(voidling)
	pass("Research UI data exposes readiness flags, active runs, template rewards and hardened team permissions.")
	return 1

/datum/unit_test/scp_research_phase5
	name = "SCP research phase 5: node effects, fabrication economy, countermeasure coverage and procedures"

/datum/unit_test/scp_research_phase5/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D && D.tech_tree, "Research director/tech tree missing.")
	var/datum/scp_tech_tree/tree = D.tech_tree

	var/list/effect_nodes = list(
		"automated_telemetry", "data_consensus", "project_overwatch", "saferoom_autonomy",
		"mobile_containment", "stress_dampening", "rapid_response_protocol", "dream_analysis",
		"hume_profiling", "anti_memetic_writing", "noosphere_model", "scranton_prototype",
		"telekill_forging", "fabrication_automation", "countermeasure_mass_production",
	)
	for(var/node_id in effect_nodes)
		var/datum/scp_tech_node/node = tree.get_node(node_id)
		TEST_ASSERT(node, "Expected tech node '[node_id]' missing.")
		TEST_ASSERT(length(node.get_effect_lines()) > 0, "Tech node '[node_id]' should expose functional effect lines.")

	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 5 test.")
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase5"

	// Node effect aggregation + fabrication economy.
	var/datum/scp_tech_node/fab_node = tree.get_node("fabrication_automation")
	var/datum/scp_tech_node/cm_node = tree.get_node("countermeasure_mass_production")
	var/list/added_nodes = list()
	for(var/datum/scp_tech_node/temp_node in list(fab_node, cm_node))
		if(!temp_node.unlocked)
			tree.unlocked_nodes[temp_node.node_id] = temp_node
			added_nodes += temp_node
	TEST_ASSERT(D.get_tech_effect("fabrication_cost") == 0.5, "Fabrication Automation should grant 50% fabrication discount.")
	TEST_ASSERT(D.get_fabrication_cost("catalog") == 10, "Discounted catalog fabrication cost should be 10 site points.")
	TEST_ASSERT(D.get_fabrication_cost("countermeasure") == 25, "Discounted countermeasure fabrication cost should be 25 site points.")
	var/old_pool = D.site_research_points
	D.site_research_points = 100
	var/fab_key = "[T]"
	TEST_ASSERT(D.try_pay_fabrication("catalog", fab_key, researcher), "Fabrication should succeed with enough points and no cooldown.")
	TEST_ASSERT(D.site_research_points == 90, "Fabrication should deduct the site-point cost.")
	TEST_ASSERT(D.get_fabrication_cooldown_left("catalog", fab_key) > 0, "Fabrication should start a cooldown.")
	TEST_ASSERT(!D.try_pay_fabrication("catalog", fab_key, researcher), "Fabrication should be blocked while on cooldown.")
	D.fabrication_cooldowns = list()
	D.site_research_points = old_pool
	for(var/datum/scp_tech_node/temp_node in added_nodes)
		tree.unlocked_nodes.Remove(temp_node.node_id)

	// Countermeasure registry/mapping/item completeness for every countermeasure node.
	for(var/node_id in tree.nodes)
		var/datum/scp_tech_node/node = tree.nodes[node_id]
		if(!node || node.node_type != TECH_TYPE_COUNTERMEASURE || !node.cm_scp_designation)
			continue
		var/list/entry = GLOB.scp_countermeasure_registry[node.cm_scp_designation]
		TEST_ASSERT(entry, "Countermeasure node '[node_id]' has no registry entry for SCP-[node.cm_scp_designation].")
		TEST_ASSERT(entry["type"] && ispath(entry["type"]), "Countermeasure registry item type for SCP-[node.cm_scp_designation] is invalid.")
		var/mapped = scp_countermeasure_node_for_designation(node.cm_scp_designation)
		TEST_ASSERT(mapped == node.node_id, "Countermeasure mapping for SCP-[node.cm_scp_designation] should point at '[node.node_id]' (got '[mapped]').")
	for(var/desg in GLOB.scp_countermeasure_registry)
		var/list/cm = get_countermeasure_data(desg)
		TEST_ASSERT(cm && cm["name"], "Countermeasure data missing for SCP-[desg].")
		TEST_ASSERT(text2path(cm["type"]), "Countermeasure type path invalid for SCP-[desg].")
		TEST_ASSERT(!isnull(cm["cost"]) && !isnull(cm["cooldown_left"]), "Countermeasure data should expose fabrication fields for SCP-[desg].")
	TEST_ASSERT(get_countermeasure_data("106") && get_countermeasure_data("939") && get_countermeasure_data("049") && get_countermeasure_data("682"), "New countermeasure programs should resolve.")

	// Registry coverage for item types.
	TEST_ASSERT(ispath(/obj/item/clothing/suit/bio_suit/scp_corrosion_coating), "Corrosion-resistant suit item missing.")
	TEST_ASSERT(ispath(/obj/item/clothing/ears/scp_mimic_scrambler), "Mimic scrambler item missing.")
	TEST_ASSERT(ispath(/obj/item/clothing/mask/gas/scp_plague_filter), "Plague-doctor filter mask item missing.")
	TEST_ASSERT(ispath(/obj/item/scp_regeneration_inhibitor), "Regeneration inhibitor item missing.")

	// New procedures + capstones registered.
	for(var/exp_id in list("advanced_field_study", "comprehensive_review", "scp017_shadow_observation", "scp035_influence_trial", "scp078_compulsion_mapping", "scp080_shadow_assay", "scp105_photo_study", "scp131_escort_study", "scp1499_dimension_journal", "scp1981_broadcast_analysis", "scp527_observation", "scp513_auditory_study", "scp895_viewer_trial", "scp294_dispense_audit", "scp087_descent_telemetry"))
		TEST_ASSERT(scp_experiment_get(exp_id), "Procedure '[exp_id]' is not registered.")
	var/datum/scp_experiment/advanced = scp_experiment_get("advanced_field_study")
	var/datum/scp_experiment/review = scp_experiment_get("comprehensive_review")
	TEST_ASSERT(advanced.required_tier == SCP_RESEARCH_EXPERT && review.required_tier == SCP_RESEARCH_FULL, "Tier capstone procedure tiers incorrect.")
	var/list/procs_017 = scp_experiments_for("017")
	var/found_017 = FALSE
	for(var/datum/scp_experiment/exp in procs_017)
		if(exp.id == "scp017_shadow_observation")
			found_017 = TRUE
			break
	TEST_ASSERT(found_017, "Signature procedure should appear for SCP-017.")

	qdel(researcher)
	pass("Node effects, fabrication economy, countermeasure coverage and new procedures validate.")
	return 1

/datum/unit_test/scp_research_phase6
	name = "SCP research phase 6: rank perks, new specializations and expanded project templates"

/datum/unit_test/scp_research_phase6/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D && D.tech_tree, "Research director/tech tree missing.")
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 6 test.")
	D.reset_round_state()
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase6"
	var/datum/researcher_profile/profile = SSresearcher_progression.get_profile(researcher.ckey)
	TEST_ASSERT(profile, "Researcher profile missing.")
	profile.xp = 0
	profile.round_active = FALSE
	profile.specialization_id = null
	profile.first_contacts = list()

	// Specializations registered.
	for(var/spec_id in list("countermeasure_engineering", "project_administration", "insight_analysis", "ethics_officer"))
		TEST_ASSERT(SSresearcher_progression.get_specialization(spec_id), "New specialization '[spec_id]' is missing.")

	// Rank thresholds: L2 300, L3 800, L4 1500, L5 2500, L6 4000, L7 6000.
	profile.xp = 300
	TEST_ASSERT(SSresearcher_progression.get_procedure_duration_mult(researcher.ckey) == 0.9, "Level 2 rank should reduce procedure duration by 10%.")
	var/list/perks = SSresearcher_progression.get_rank_perks_data(researcher.ckey)
	TEST_ASSERT(length(perks) >= 6, "Rank perks data should list all rank perks.")
	var/l2_active = FALSE
	var/l3_active = TRUE
	for(var/list/perk in perks)
		if(perk["level"] == 2)
			l2_active = perk["active"]
		if(perk["level"] == 3)
			l3_active = perk["active"]
	TEST_ASSERT(l2_active && !l3_active, "Rank perk active flags should follow level.")

	// First-contact XP bonus at L3.
	profile.xp = 800
	var/xp_before = profile.xp
	SSresearcher_progression.register_test(researcher, "017", "experiment", 0)
	TEST_ASSERT(profile.xp - xp_before > 80, "Level 3 first contact should award bonus XP.")
	profile.first_contacts = list()

	// Level 7 discovery bonus.
	profile.xp = 6000
	TEST_ASSERT(SSresearcher_progression.get_discovery_xp_mult(researcher.ckey) >= 1.25, "Level 7 should grant +25% discovery XP.")

	// New specialization effects.
	profile.xp = 0
	profile.specialization_id = "countermeasure_engineering"
	TEST_ASSERT(SSresearcher_progression.get_fabrication_discount_bonus(researcher.ckey) == 0.25, "Countermeasure Engineering should grant 25% fabrication discount.")
	TEST_ASSERT(D.get_fabrication_cost("catalog", researcher) < D.get_fabrication_cost("catalog", null), "Specialization fabrication discount should reduce user fabrication cost.")

	profile.specialization_id = "project_administration"
	profile.xp = 2500
	var/credit_mult = SSresearcher_progression.get_project_credit_mult(researcher.ckey)
	TEST_ASSERT(credit_mult > 1.19 && credit_mult < 1.21, "Project Administration + L5 should total +20% project credit (got [credit_mult]).")
	profile.xp = 4000
	var/xp_mult = SSresearcher_progression.get_project_xp_mult(researcher.ckey)
	TEST_ASSERT(xp_mult > 1.19 && xp_mult < 1.21, "Project Administration + L6 should boost project XP (got [xp_mult]).")

	profile.xp = 0
	profile.specialization_id = "insight_analysis"
	TEST_ASSERT(SSresearcher_progression.get_insight_progress_bonus(researcher.ckey) == 0.25, "Insight Analysis should grant +25% insight progress.")
	TEST_ASSERT(SSresearcher_progression.get_discovery_xp_mult(researcher.ckey) >= 1.25, "Insight Analysis should boost discovery XP.")

	profile.specialization_id = "ethics_officer"
	TEST_ASSERT(SSresearcher_progression.get_safety_recovery_mult(researcher.ckey) == 1.5, "Ethics Officer should grant +50% safety recovery.")
	TEST_ASSERT(SSresearcher_progression.get_dclass_duration_mult(researcher.ckey) == 1.25, "Ethics Officer should extend D-Class request windows by 25%.")

	// New project templates and reward fields.
	for(var/template_id in list("anomaly_deep_study", "field_medicine_trial", "rapid_response_exercise", "archive_digitization", "dclass_safety_protocol", "cross_division_trial"))
		TEST_ASSERT(get_scp_project_template(template_id), "New project template '[template_id]' is missing.")
	var/datum/scp_project_template/deep_tpl = get_scp_project_template("anomaly_deep_study")
	TEST_ASSERT(deep_tpl.requires_target && deep_tpl.reward_scp_points > 0, "Anomaly Deep Study should require a target and award SCP points.")
	var/datum/scp_project_template/archive_tpl = get_scp_project_template("archive_digitization")
	TEST_ASSERT(archive_tpl.reward_bonus_points > 0, "Archive Digitization should award bonus site points.")
	var/datum/scp_project_template/dclass_tpl = get_scp_project_template("dclass_safety_protocol")
	TEST_ASSERT(dclass_tpl.reward_buff_stat == "dclass_duration", "D-Class Safety Protocol should grant the D-Class duration buff.")

	// Complete a targeted template project and verify rewards/data.
	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research_017 = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research_017, "SCP-017 research datum missing.")
	var/points_before = research_017.research_points
	var/datum/scp_research_project/project = D.create_project_from_template("anomaly_deep_study", researcher, "017")
	TEST_ASSERT(project && project.reward_scp_points == deep_tpl.reward_scp_points, "Template project should copy reward_scp_points.")
	TEST_ASSERT(D.approve_project(project, researcher), "Project approval failed.")
	project.contributed_points = project.required_points
	D.complete_project(project)
	TEST_ASSERT(project.status == "completed", "Project should complete.")
	TEST_ASSERT(research_017.research_points > points_before, "Completed targeted project should award SCP research points.")
	var/list/tpl_data = D.get_project_templates_data()
	var/deep_data_ok = FALSE
	for(var/list/tpl in tpl_data)
		if(tpl["id"] == "anomaly_deep_study" && tpl["reward_scp_points"] > 0 && findtext(tpl["reward_text"], "SCP points"))
			deep_data_ok = TRUE
			break
	TEST_ASSERT(deep_data_ok, "Template data should expose new reward fields/text.")

	D.reset_round_state()
	SSresearcher_progression.profiles -= researcher.ckey
	if(voidling)
		qdel(voidling)
	qdel(researcher)
	pass("Rank perks, new specializations and project templates validate.")
	return 1

/datum/unit_test/scp_research_phase7
	name = "SCP research phase 7: advanced equipment, research goals/events and codex coverage"

/datum/unit_test/scp_research_phase7/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	var/datum/scp_tech_tree/tree = D.tech_tree
	TEST_ASSERT(D && tree, "Research director/tech tree missing.")

	// Advanced equipment items and catalog unlock wiring.
	TEST_ASSERT(ispath(/obj/item/device/scp_anomaly_scanner/advanced), "Advanced anomaly scanner type missing.")
	TEST_ASSERT(ispath(/obj/item/device/scp_containment_meter/advanced), "Advanced containment meter type missing.")
	var/obj/item/device/scp_anomaly_scanner/advanced/adv_scanner = new /obj/item/device/scp_anomaly_scanner/advanced(get_safe_turf())
	var/obj/item/device/scp_containment_meter/advanced/adv_meter = new /obj/item/device/scp_containment_meter/advanced(get_safe_turf())
	TEST_ASSERT(adv_scanner.scan_cooldown < 10 SECONDS && adv_scanner.scan_progress > 1, "Advanced scanner should scan faster and give extra progress.")
	TEST_ASSERT(adv_meter.show_detailed, "Advanced containment meter should enable detailed mode.")
	qdel(adv_scanner)
	qdel(adv_meter)

	var/list/added_nodes = list()
	for(var/node_id in list("prototype_machining", "automated_telemetry", "insight_anomalous_materials"))
		var/datum/scp_tech_node/node = tree.get_node(node_id)
		TEST_ASSERT(node, "Tech node '[node_id]' missing.")
		if(!node.unlocked)
			tree.unlocked_nodes[node_id] = node
			added_nodes += node
	var/list/catalog = tree.get_catalog_items()
	TEST_ASSERT(catalog[/obj/item/device/scp_anomaly_scanner/advanced], "Advanced scanner should unlock in the research catalog.")
	TEST_ASSERT(catalog[/obj/item/device/scp_containment_meter/advanced], "Advanced containment meter should unlock in the research catalog.")
	TEST_ASSERT(D.get_tech_effect("deconstruction_bonus") >= 0.5, "Anomalous Materials should boost deconstruction yield.")
	for(var/datum/scp_tech_node/temp_node in added_nodes)
		tree.unlocked_nodes.Remove(temp_node.node_id)

	// Station goals registration and polling.
	SSstation_goals.register_goal_types()
	var/has_archive_goal = FALSE
	var/has_tech_goal = FALSE
	for(var/datum/station_goal/goal in SSstation_goals.goal_pool)
		if(goal.id == "cross_anomaly_archive")
			has_archive_goal = TRUE
		if(goal.id == "research_tech_initiative")
			has_tech_goal = TRUE
	TEST_ASSERT(has_archive_goal && has_tech_goal, "New research station goals are not registered.")
	var/datum/station_goal/cross_anomaly_archive/archive_goal = new
	archive_goal.poll(SSstation_goals)
	var/discovered_count = 0
	if(SSscp_cross_interactions && SSscp_cross_interactions.setup_complete)
		for(var/iid in SSscp_cross_interactions.interactions)
			var/datum/cross_scp_interaction/I = SSscp_cross_interactions.interactions[iid]
			if(I && I.discovered)
				discovered_count++
	TEST_ASSERT(archive_goal.progress == discovered_count, "Cross-Anomaly Archive goal should track discovered interactions.")
	var/datum/station_goal/research_tech_initiative/tech_goal = new
	tech_goal.on_start(SSstation_goals)
	var/datum/scp_tech_node/noop_node = tree.get_node("observational_basics")
	var/added_noop = FALSE
	if(noop_node && !noop_node.unlocked)
		tree.unlocked_nodes[noop_node.node_id] = noop_node
		added_noop = TRUE
	tech_goal.poll(SSstation_goals)
	TEST_ASSERT(tech_goal.progress >= 1, "Applied Research Initiative goal should track new node unlocks.")
	if(added_noop)
		tree.unlocked_nodes.Remove(noop_node.node_id)

	// Research foundation events.
	var/datum/foundation_event/grant_event = null
	var/datum/foundation_event/symposium_event = null
	for(var/datum/foundation_event/event in SSfoundation_events.available_events)
		if(event.id == "research_funding_grant")
			grant_event = event
		if(event.id == "research_symposium")
			symposium_event = event
	TEST_ASSERT(grant_event && symposium_event, "New research foundation events are not registered.")
	var/old_pool = D.site_research_points
	D.site_research_points = 0
	grant_event.on_start()
	TEST_ASSERT(D.site_research_points > 0, "Research Funding Grant should add site research points.")
	D.site_research_points = old_pool
	D.active_buffs = list()
	symposium_event.on_start()
	TEST_ASSERT(D.get_buff_bonus("research_multiplier") >= 0.10, "Research Symposium should add a research multiplier buff.")
	D.active_buffs = list()

	// Codex coverage entries.
	var/list/new_codex_ids = list("017", "078", "080", "087", "105", "1048", "1128", "1471", "1499", "1981", "3199", "458", "714", "966", "280", "073", "076", "178", "408")
	TEST_ASSERT(SSscp_codex && SSscp_codex.manager, "Codex manager missing.")
	for(var/desg in new_codex_ids)
		TEST_ASSERT(SSscp_codex.manager.entries[desg], "Codex entry for SCP-[desg] missing.")

	pass("Advanced equipment, research goals/events and codex coverage validate.")
	return 1

/datum/unit_test/scp_research_phase8
	name = "SCP research phase 8: cooperative procedures, risk mishaps and hypothesis trial"

/datum/unit_test/scp_research_phase8/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 8 test.")
	var/datum/scp_experiment/hyp = scp_experiment_get("hypothesis_trial")
	TEST_ASSERT(hyp && hyp.second_scp_required && hyp.requires_tool == /obj/item/device/scp_anomaly_scanner, "Hypothesis Trial should require a scanner and second anomaly.")
	TEST_ASSERT(hyp.interaction_bonus > 0, "Hypothesis Trial should boost cross-interaction discovery chance.")

	// Mishap chance scales with risk and safety rating.
	var/datum/scp_experiment/low_exp = scp_experiment_get("baseline_observation")
	var/datum/scp_experiment/high_exp = scp_experiment_get("scp035_influence_trial")
	var/datum/scp_experiment/extreme_exp = scp_experiment_get("stress_assay")
	TEST_ASSERT(scp_experiment_mishap_chance(low_exp, 10) == 0, "Low-risk procedures should not trigger mishaps.")
	TEST_ASSERT(scp_experiment_mishap_chance(high_exp, 100) == 0, "High safety should prevent mishap chance.")
	TEST_ASSERT(scp_experiment_mishap_chance(high_exp, 40) > 0, "Low safety should introduce mishap chance for high-risk procedures.")
	TEST_ASSERT(scp_experiment_mishap_chance(extreme_exp, 10) >= scp_experiment_mishap_chance(high_exp, 10), "Extreme-risk procedures should have at least as much mishap risk as high-risk.")

	// Cooperative assistants detection and duration reduction.
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase8"
	researcher.job = "Researcher"
	var/mob/living/carbon/human/assistant = new /mob/living/carbon/human(T)
	assistant.ckey = "ut_research_phase8_assist"
	assistant.job = "Researcher"
	var/list/assistants = scp_experiment_assistants(researcher, "017")
	var/assist_found = FALSE
	for(var/ckey_name in assistants)
		if(ckey_name == assistant.ckey)
			assist_found = TRUE
	TEST_ASSERT(assist_found, "Nearby science colleague should be detected as a procedure assistant.")

	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 research datum missing.")
	research.research_level = SCP_RESEARCH_BASIC
	var/datum/scp_experiment/field = scp_experiment_get("field_interaction")
	TEST_ASSERT(start_scp_experiment("field_interaction", researcher, "017"), "Direct Interaction Trial should start.")
	var/datum/scp_experiment_run/run = null
	for(var/datum/scp_experiment_run/candidate in SSscp_experiments.runs)
		if(candidate.designation == "017")
			run = candidate
			break
	TEST_ASSERT(run && length(run.assistants) >= 1, "Started procedure should record assistants.")
	TEST_ASSERT(run.end_at - run.started_at < field.duration, "Assisted procedure should run faster than its base duration.")
	TEST_ASSERT(abort_scp_experiment("017", researcher), "Started procedure should abort cleanly.")

	SSresearcher_progression.profiles -= researcher.ckey
	SSresearcher_progression.profiles -= assistant.ckey
	qdel(assistant)
	qdel(researcher)
	qdel(voidling)
	pass("Cooperative assistants, mishap risk and hypothesis trial validate.")
	return 1

/datum/unit_test/scp_research_phase9
	name = "SCP research phase 9: interaction batch and remaining codex coverage"

/datum/unit_test/scp_research_phase9/start_test()
	var/datum/controller/subsystem/scp_cross_interactions/S = SSscp_cross_interactions
	TEST_ASSERT(S && S.setup_complete, "Cross-interaction subsystem missing.")
	for(var/id in list("013_999_comfort", "458_294_lunch_special", "078_012_compulsion_resonance", "087_966_night_terrors", "105_178_double_exposure", "1048_458_picnic"))
		TEST_ASSERT(S.interactions[id], "Interaction '[id]' is not registered.")
	TEST_ASSERT(length(S.interactions) >= 83, "Expected at least 83 interactions after batch, found [length(S.interactions)].")
	TEST_ASSERT(SSscp_codex && SSscp_codex.manager, "Codex manager missing.")
	for(var/desg in list("008", "013", "427", "529", "2020", "2343", "2398", "2427-3", "3008", "3349", "420-J", "5000", "399", "1102-RU"))
		TEST_ASSERT(SSscp_codex.manager.entries[desg], "Codex entry for SCP-[desg] missing.")
	pass("Interaction batch and codex coverage validate.")
	return 1

/datum/unit_test/scp_research_phase10
	name = "SCP research phase 10: signature procedure coverage batch 2"

/datum/unit_test/scp_research_phase10/start_test()
	var/list/new_procs = list(
		"scp008_pestilence_assay", "scp013_blue_lady_trial", "scp073_identity_interview",
		"scp076_sarcophagus_scan", "scp1128_water_probe", "scp1471_manifestation_log",
		"scp178_perception_trial", "scp2020_phase_survey", "scp2343_benevolence_study",
		"scp2398_kinetic_assay", "scp263_broadcast_analysis", "scp280_dark_mass_tracking",
		"scp347_stealth_calibration", "scp399_atomic_assay", "scp408_swarm_observation",
		"scp420j_psychoactive_study", "scp458_pizza_analysis", "scp500_panacea_assay",
		"scp5000_harness_test", "scp529_feline_observation", "scp714_ring_trial",
		"scp914_calibration", "scp912_armor_interview",
	)
	for(var/proc_id in new_procs)
		var/datum/scp_experiment/exp = scp_experiment_get(proc_id)
		TEST_ASSERT(exp, "Procedure '[proc_id]' is not registered.")
		TEST_ASSERT(exp.designation, "Procedure '[proc_id]' should be designations-specific.")
	var/datum/scp_experiment/pest = scp_experiment_get("scp008_pestilence_assay")
	var/datum/scp_experiment/harness = scp_experiment_get("scp5000_harness_test")
	TEST_ASSERT(pest && pest.subject_required, "Pestilence Vector Assay should require a Class-D subject.")
	TEST_ASSERT(harness && harness.requires_tool == /obj/item/device/scp_containment_meter, "Exclusion Harness Field Test should require a containment meter.")
	var/list/procs_914 = scp_experiments_for("914")
	var/found_914 = FALSE
	for(var/datum/scp_experiment/exp in procs_914)
		if(exp.id == "scp914_calibration")
			found_914 = TRUE
			break
	TEST_ASSERT(found_914, "SCP-914 calibration procedure should appear for SCP-914.")
	pass("Signature procedure coverage batch 2 validates.")
	return 1

/datum/unit_test/scp_research_phase11
	name = "SCP research phase 11: scranton anchor, fabrication/insight buffs, extra goals and events"

/datum/unit_test/scp_research_phase11/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	var/datum/scp_tech_tree/tree = D.tech_tree
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 11 test.")
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase11"

	TEST_ASSERT(ispath(/obj/item/device/scp_scranton_anchor), "Scranton reality anchor type missing.")
	var/obj/item/device/scp_scranton_anchor/anchor = new /obj/item/device/scp_scranton_anchor(T)
	TEST_ASSERT(anchor.afterattack(T, researcher, TRUE), "Scranton anchor should deploy on a floor.")
	TEST_ASSERT(anchor.deployed && area_has_active_scranton_anchor(get_area(T)), "Deployed scranton anchor should register in its area.")
	anchor.attack_self(researcher)
	TEST_ASSERT(!anchor.deployed, "Scranton anchor should fold back up.")
	qdel(anchor)

	var/datum/scp_tech_node/scranton_node = tree.get_node("scranton_prototype")
	var/added_scranton = FALSE
	if(scranton_node && !scranton_node.unlocked)
		tree.unlocked_nodes[scranton_node.node_id] = scranton_node
		added_scranton = TRUE
	TEST_ASSERT(tree.get_catalog_items()[/obj/item/device/scp_scranton_anchor], "Scranton anchor should unlock in the research catalog.")
	if(added_scranton)
		tree.unlocked_nodes.Remove(scranton_node.node_id)

	// Fabrication discount buff and insight progress buff.
	D.active_buffs = list()
	var/base_fab_cost = D.get_fabrication_cost("catalog", null)
	D.add_site_buff("ut_fab", "Test Fabrication Discount", "fabrication_discount", 0.25, 5 MINUTES)
	TEST_ASSERT(D.get_fabrication_cost("catalog", null) < base_fab_cost, "Fabrication discount buff should reduce fabrication cost.")
	TEST_ASSERT(findtext(D.get_active_buffs_data()[1]["display"], "fabrication discount"), "Buff display should describe fabrication discounts.")
	D.active_buffs = list()
	D.add_site_buff("ut_insight", "Test Insight Seminar", "insight_progress", 0.25, 5 MINUTES)
	TEST_ASSERT(D.get_buff_bonus("insight_progress") == 0.25, "Insight progress buff should be tracked.")
	D.active_buffs = list()

	// New station goals.
	SSstation_goals.register_goal_types()
	var/has_project_goal = FALSE
	var/has_insight_goal = FALSE
	for(var/datum/station_goal/goal in SSstation_goals.goal_pool)
		if(goal.id == "project_delivery")
			has_project_goal = TRUE
		if(goal.id == "insight_discovery")
			has_insight_goal = TRUE
	TEST_ASSERT(has_project_goal && has_insight_goal, "New research station goals are not registered.")
	var/datum/station_goal/project_delivery/pgoal = new
	var/datum/scp_research_project/fake_project = new
	fake_project.status = "completed"
	D.projects += fake_project
	pgoal.poll(SSstation_goals)
	TEST_ASSERT(pgoal.progress >= 1, "Project Delivery goal should track completed projects.")
	D.projects -= fake_project
	var/datum/station_goal/insight_discovery/igoal = new
	igoal.on_start(SSstation_goals)
	var/datum/scp_tech_node/insight_node = tree.get_node("insight_breach_forensics")
	var/added_insight = FALSE
	if(insight_node && !insight_node.unlocked)
		tree.unlocked_nodes[insight_node.node_id] = insight_node
		added_insight = TRUE
	igoal.poll(SSstation_goals)
	TEST_ASSERT(igoal.progress >= 1, "Insight Discovery goal should track newly unlocked insight nodes.")
	if(added_insight)
		tree.unlocked_nodes.Remove(insight_node.node_id)

	// New foundation events.
	var/datum/foundation_event/surplus_event = null
	var/datum/foundation_event/seminar_event = null
	for(var/datum/foundation_event/event in SSfoundation_events.available_events)
		if(event.id == "equipment_surplus")
			surplus_event = event
		if(event.id == "insight_seminar")
			seminar_event = event
	TEST_ASSERT(surplus_event && seminar_event, "New research foundation events are not registered.")
	D.active_buffs = list()
	surplus_event.on_start()
	TEST_ASSERT(D.get_buff_bonus("fabrication_discount") >= 0.25, "Equipment Surplus event should add a fabrication discount buff.")
	D.active_buffs = list()
	seminar_event.on_start()
	TEST_ASSERT(D.get_buff_bonus("insight_progress") >= 0.25, "Insight Seminar event should add an insight progress buff.")
	D.active_buffs = list()

	SSresearcher_progression.profiles -= researcher.ckey
	qdel(researcher)
	pass("Scranton anchor, buff hooks, station goals and events validate.")
	return 1

/datum/unit_test/scp_research_phase12
	name = "SCP research phase 12: project milestone rewards"

/datum/unit_test/scp_research_phase12/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 12 test.")
	D.reset_round_state()
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase12"
	var/datum/researcher_profile/profile = SSresearcher_progression.get_profile(researcher.ckey)
	profile.xp = 0
	profile.round_active = FALSE
	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 research datum missing.")

	var/datum/scp_research_project/project = D.create_project("Milestone Test Project", "Milestone validation.", list("017"), 100, researcher, null, null)
	TEST_ASSERT(project, "Project creation failed.")
	if(!(researcher.ckey in project.contributors))
		project.contributors += researcher.ckey
	D.approve_project(project, researcher)

	var/xp_before = profile.xp
	project.contributed_points = 30
	D.check_project_milestones(project)
	TEST_ASSERT((25 in project.milestones_reached) && !(50 in project.milestones_reached), "25% milestone should be recorded at 30% progress.")
	TEST_ASSERT(profile.xp == xp_before + project.milestone_xp, "25% milestone should award milestone XP.")
	project.contributed_points = 60
	D.check_project_milestones(project)
	TEST_ASSERT((50 in project.milestones_reached) && !(75 in project.milestones_reached), "50% milestone should be recorded at 60% progress.")
	project.contributed_points = 80
	D.check_project_milestones(project)
	TEST_ASSERT((75 in project.milestones_reached), "75% milestone should be recorded at 80% progress.")
	var/xp_after_three = profile.xp
	D.check_project_milestones(project)
	TEST_ASSERT(profile.xp == xp_after_three, "Milestone rewards should not duplicate on re-check.")
	var/list/pdata = project.get_data()
	TEST_ASSERT(islist(pdata["milestones_reached"]) && length(pdata["milestones_reached"]) == 3, "Project UI data should expose reached milestones.")
	TEST_ASSERT(findtext(project.get_reward_text(), "milestone"), "Project reward text should mention milestones.")

	D.reset_round_state()
	SSresearcher_progression.profiles -= researcher.ckey
	qdel(voidling)
	qdel(researcher)
	pass("Project milestone rewards validate.")
	return 1

/datum/unit_test/scp_research_phase13
	name = "SCP research phase 13: project anti-stacking limits and duplicate guards"

/datum/unit_test/scp_research_phase13/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	D.reset_round_state()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 13 test.")
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase13"
	TEST_ASSERT(D.get_max_active_projects() >= 1 && D.get_max_open_projects() >= D.get_max_active_projects(), "Project caps should be sensible.")

	// Duplicate target guard.
	var/datum/scp_research_project/p1 = D.create_project("Targeted Project A", "Test", list("017"), 100, researcher, null, null)
	TEST_ASSERT(p1, "First targeted project should be created.")
	var/datum/scp_research_project/p1_dup = D.create_project("Targeted Project B", "Test", list("017"), 100, researcher, null, null)
	TEST_ASSERT(!p1_dup, "Duplicate targeted project on same open SCP should be rejected.")
	TEST_ASSERT(D.last_project_error && findtext(D.last_project_error, "SCP-017"), "Duplicate target rejection should report the conflicting SCP.")

	// Duplicate template guard.
	D.reset_round_state()
	var/datum/scp_research_project/t1 = D.create_project_from_template("containment_reinforcement", researcher)
	TEST_ASSERT(t1, "First template project should be created (error: [D.last_project_error]).")
	var/datum/scp_research_project/t2 = D.create_project_from_template("containment_reinforcement", researcher)
	TEST_ASSERT(!t2, "Duplicate template project should be rejected while an instance exists.")
	TEST_ASSERT(D.last_project_error, "Duplicate template rejection should set an error message.")

	// Active project cap.
	D.reset_round_state()
	var/list/created = list()
	var/list/cap_targets = list("017", "096", "173", "682", "999")
	for(var/i in 1 to D.get_max_active_projects())
		var/desg = cap_targets[i]
		var/datum/scp_research_project/p = D.create_project("Cap Project [i]", "Test", list(desg), 100, researcher, null, null)
		TEST_ASSERT(p, "Project [i] should be created under open cap.")
		created += p
	for(var/datum/scp_research_project/proj in created)
		TEST_ASSERT(D.approve_project(proj, researcher), "Project '[proj.title]' should approve within active cap.")
	TEST_ASSERT(D.get_active_project_count() == D.get_max_active_projects(), "Active project count should match the cap.")
	var/datum/scp_research_project/over = D.create_project("Over Cap Project", "Test", list("182"), 100, researcher, null, null)
	TEST_ASSERT(over, "Could not create over-cap proposed project for test.")
	if(over)
		TEST_ASSERT(!D.approve_project(over, researcher), "Approving beyond the active project cap should fail.")
		TEST_ASSERT(D.last_project_error && findtext(D.last_project_error, "limit"), "Over-cap rejection should report the active project limit.")

	// Only one active project credits a point award (targeted beats any-SCP).
	D.reset_round_state()
	var/datum/scp_research_project/targeted = D.create_project("Credit Target", "Test", list("017"), 500, researcher, null, null)
	if(!(researcher.ckey in targeted.contributors))
		targeted.contributors += researcher.ckey
	D.approve_project(targeted, researcher)
	var/datum/scp_research_project/anyproj = new
	anyproj.id = 9999
	anyproj.title = "Any SCP Overlap"
	anyproj.required_points = 500
	anyproj.status = "active"
	D.projects += anyproj
	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 research datum missing.")
	D.on_points_earned(research, 10, "phase13_test", researcher)
	TEST_ASSERT(targeted.contributed_points > 0, "Targeted project should receive the point award.")
	TEST_ASSERT(anyproj.contributed_points == 0, "Overlapping any-SCP project should not also receive the same point award.")

	D.reset_round_state()
	SSresearcher_progression.profiles -= researcher.ckey
	qdel(voidling)
	qdel(researcher)
	pass("Project anti-stacking limits and duplicate guards validate.")
	return 1

/datum/unit_test/scp_research_phase14
	name = "SCP research phase 14: interaction batch 4, research events and counter goals"

/datum/unit_test/scp_research_phase14/start_test()
	var/datum/scp_research_director/D = GLOB.scp_research_director
	TEST_ASSERT(D, "Research director missing.")
	D.reset_round_state()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for research phase 14 test.")
	var/mob/living/carbon/human/researcher = new /mob/living/carbon/human(T)
	researcher.ckey = "ut_research_phase14"

	// New interaction registrations.
	var/datum/controller/subsystem/scp_cross_interactions/S = SSscp_cross_interactions
	for(var/id in list("013_714_bluelady_ward", "073_682_cains_curse", "076_096_abel_blade", "1048_714_bear_ward", "1128_3199_brood_tide", "2020_1499_rift", "280_096_shadow_face", "408_096_butterfly_veil", "529_966_half_cat_sense", "079_113_data_analysis"))
		TEST_ASSERT(S.interactions[id], "Interaction '[id]' is not registered.")

	// New station goals and counters.
	SSstation_goals.register_goal_types()
	var/has_cm_goal = FALSE
	var/has_verify_goal = FALSE
	for(var/datum/station_goal/goal in SSstation_goals.goal_pool)
		if(goal.id == "countermeasure_program")
			has_cm_goal = TRUE
		if(goal.id == "containment_verification")
			has_verify_goal = TRUE
	TEST_ASSERT(has_cm_goal && has_verify_goal, "New countermeasure/verification goals are not registered.")
	D.countermeasures_fabricated = 2
	D.verification_scans = 3
	var/datum/station_goal/countermeasure_program/cmgoal = new
	var/datum/station_goal/containment_verification/vgoal = new
	cmgoal.poll(SSstation_goals)
	vgoal.poll(SSstation_goals)
	TEST_ASSERT(cmgoal.progress == 2, "Countermeasure Program goal should track fabricated countermeasures.")
	TEST_ASSERT(vgoal.progress == 3, "Containment Verification Sweep goal should track verification scans.")
	D.countermeasures_fabricated = 0
	D.verification_scans = 0

	// New foundation events.
	var/datum/foundation_event/windfall_event = null
	var/datum/foundation_event/audit_event = null
	var/datum/foundation_event/exchange_event = null
	var/datum/foundation_event/shortage_event = null
	for(var/datum/foundation_event/event in SSfoundation_events.available_events)
		switch(event.id)
			if("anomalous_data_windfall")
				windfall_event = event
			if("containment_audit")
				audit_event = event
			if("research_exchange")
				exchange_event = event
			if("equipment_shortage")
				shortage_event = event
	TEST_ASSERT(windfall_event && audit_event && exchange_event && shortage_event, "New research foundation events are not registered.")

	var/mob/living/simple_animal/hostile/scp017/voidling = new /mob/living/simple_animal/hostile/scp017(T)
	var/datum/scp_research/research = GLOB.scp_research_tracker.get_research("017")
	TEST_ASSERT(research, "SCP-017 research datum missing.")
	var/pts_before = 0
	for(var/key in GLOB.scp_research_tracker.research_datums)
		var/datum/scp_research/R = GLOB.scp_research_tracker.research_datums[key]
		if(R)
			pts_before += R.research_points
	windfall_event.on_start()
	var/pts_after = 0
	for(var/key in GLOB.scp_research_tracker.research_datums)
		var/datum/scp_research/R = GLOB.scp_research_tracker.research_datums[key]
		if(R)
			pts_after += R.research_points
	TEST_ASSERT(pts_after > pts_before, "Anomalous Data Windfall should add research points to a tracked anomaly.")

	D.safety_rating = 80
	var/pool_before = D.site_research_points
	audit_event.on_start()
	TEST_ASSERT(D.safety_rating > 80, "Containment Audit should restore safety rating when no breaches are active.")
	TEST_ASSERT(D.site_research_points > pool_before, "Containment Audit should award site pool points when no breaches are active.")

	D.active_buffs = list()
	exchange_event.on_start()
	TEST_ASSERT(D.get_buff_bonus("project_xp") >= 0.25, "Research Exchange should add a project XP buff.")
	D.active_buffs = list()
	shortage_event.on_start()
	TEST_ASSERT(D.get_buff_bonus("fabrication_penalty") >= 0.25, "Equipment Shortage should add a fabrication penalty buff.")
	D.active_buffs = list()

	D.reset_round_state()
	SSresearcher_progression.profiles -= researcher.ckey
	qdel(voidling)
	qdel(researcher)
	pass("Interaction batch 4, research events and counter goals validate.")
	return 1

/datum/unit_test/scp_ai_behavior_fixes
	name = "SCP AI behavior fixes: 076 controller, 966 controller, 173 eyepod sight, 1507 flock call and obstacle clearing"

/datum/unit_test/scp_ai_behavior_fixes/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP AI behavior test.")

	var/turf/adjacent_turf = null
	for(var/d in GLOB.alldirs)
		var/turf/candidate = get_step(T, d)
		if(candidate && !candidate.density)
			adjacent_turf = candidate
			break
	TEST_ASSERT(adjacent_turf, "No adjacent turf for SCP AI behavior test.")

	var/mob/living/scp173/statue = new /mob/living/scp173(T)
	var/mob/living/simple_animal/friendly/scp131/eyepod = new(adjacent_turf)
	eyepod.dir = get_dir(adjacent_turf, T)
	TEST_ASSERT(statue.IsBeingWatched(), "SCP-173 should be watched by an eyepod looking at it.")
	eyepod.dir = turn(get_dir(adjacent_turf, T), 180)
	TEST_ASSERT(!statue.IsBeingWatched(), "SCP-173 should not be watched by an eyepod facing away.")
	var/obj/structure/scp173_cage/cage = new(T)
	statue.forceMove(cage)
	eyepod.dir = get_dir(adjacent_turf, T)
	TEST_ASSERT(statue.IsBeingWatched(), "Caged SCP-173 should be watched when an eyepod looks at the cage.")
	qdel(eyepod)
	qdel(cage)
	qdel(statue)

	var/datum/controller/subsystem/foundation_events/foundation = SSfoundation_events
	TEST_ASSERT(foundation, "Foundation events subsystem missing.")
	var/old_override = foundation.scp_lowpop_override
	foundation.scp_lowpop_override = TRUE
	var/mob/living/scp076/abel = new /mob/living/scp076(T)
	TEST_ASSERT(istype(abel.ai_controller, /datum/ai_controller/scp076), "SCP-076 did not initialize its controller.")
	var/mob/living/carbon/human/target = new /mob/living/carbon/human(T)
	target.a_intent = I_HURT
	abel.ai_controller.next_process = 0
	abel.ai_controller.process()
	TEST_ASSERT(!abel.ai_controller.get_blackboard_value(AI_BB_TARGET), "Dormant SCP-076 AI should not acquire targets.")
	TEST_ASSERT(!abel.is_valid_ai_target(target), "Dormant SCP-076 should reject AI targets.")
	abel.current_state = "active"
	abel.SetParalysis(0)
	target.a_intent = I_HELP
	TEST_ASSERT(!abel.is_valid_ai_target(target), "SCP-076 should reject unworthy humans.")
	target.a_intent = I_HURT
	TEST_ASSERT(abel.is_valid_ai_target(target), "SCP-076 should accept a hostile human as a worthy opponent.")
	var/brute_before = target.getBruteLoss()
	abel.ai_controller.next_process = 0
	abel.ai_controller.process()
	TEST_ASSERT(abel.ai_controller.get_blackboard_value(AI_BB_TARGET) == target, "Active SCP-076 AI should acquire a worthy opponent.")
	TEST_ASSERT(target.getBruteLoss() > brute_before, "Active SCP-076 AI should strike an adjacent worthy opponent.")
	qdel(target)
	qdel(abel)
	foundation.scp_lowpop_override = old_override

	var/mob/living/scp/scp966/sleeper = new /mob/living/scp/scp966(T)
	TEST_ASSERT(istype(sleeper.ai_controller, /datum/ai_controller/scp966), "SCP-966 should use its dedicated sleep-hunter AI controller.")
	qdel(sleeper)

	var/mob/living/simple_animal/hostile/retaliate/scp1507/flock_leader = new(T)
	var/mob/living/simple_animal/hostile/retaliate/scp1507/responder = new(adjacent_turf)
	var/mob/living/carbon/human/lure = new /mob/living/carbon/human(T)
	flock_leader.ai_controller.set_blackboard_key(AI_BB_TARGET, lure)
	flock_leader.FlockCall()
	TEST_ASSERT(responder.ai_controller.get_blackboard_value(AI_BB_TARGET) == lure, "SCP-1507 FlockCall should relay the target to nearby flamingos.")
	SSweather.set_weather(T.z, "Clear")
	responder.ai_controller.clear_blackboard_key(AI_BB_TARGET)
	flock_leader.next_flock_call = 0
	flock_leader.Life()
	TEST_ASSERT(responder.ai_controller.get_blackboard_value(AI_BB_TARGET) == lure, "SCP-1507 Life should relay an active target through FlockCall.")
	qdel(lure)
	qdel(responder)
	qdel(flock_leader)

	var/obj/structure/window/W = new(adjacent_turf)
	TEST_ASSERT(W.density, "Test window should block movement.")
	var/window_health = W.get_current_health()
	var/mob/living/carbon/human/pawn = new /mob/living/carbon/human(T)
	var/datum/bt_node/action/move_to_key/mover = new
	TEST_ASSERT(mover.clear_obstacle(pawn, adjacent_turf), "clear_obstacle should handle a window for non-simple mobs.")
	TEST_ASSERT(QDELETED(W) || W.get_current_health() < window_health, "Non-simple mobs should damage an obstacle they clear.")
	qdel(pawn)
	qdel(W)

	pass("SCP AI behavior fixes validate: 076, 966, 173, 1507 and obstacle clearing.")
	return 1

/datum/unit_test/scp_ai_movement_perception
	name = "SCP AI movement and perception: IMove cooldowns, glide, path generations, reactions and target memory"

/datum/unit_test/scp_ai_movement_perception/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP AI movement test.")
	var/turf/free_turf = null
	for(var/d in GLOB.alldirs)
		var/turf/candidate = get_step(T, d)
		if(!candidate || candidate.density)
			continue
		var/blocked = FALSE
		for(var/atom/A in candidate)
			if(A.density)
				blocked = TRUE
				break
		if(!blocked)
			free_turf = candidate
			break
	TEST_ASSERT(free_turf, "No free adjacent turf for SCP AI movement test.")

	var/mob/living/simple_animal/hostile/creature/subject = new /mob/living/simple_animal/hostile/creature(T)
	subject.melee_attack_delay = 0
	TEST_ASSERT(subject.ai_controller, "Generic hostile did not initialize a controller.")
	var/datum/ai_controller/controller = subject.ai_controller
	var/expected_delay = max(1, subject.movement_delay())
	TEST_ASSERT(controller.move_to_turf(free_turf) == MOVEMENT_SUCCESSFUL, "Controller movement should succeed on a clear tile.")
	TEST_ASSERT(get_turf(subject) == free_turf, "Controller movement should actually move the mob.")
	TEST_ASSERT(subject.glide_size == ADJUSTED_GLIDE_SIZE(expected_delay), "Controller movement should set glide_size from movement delay.")
	TEST_ASSERT(controller.move_to_turf(T) == MOVEMENT_ON_COOLDOWN, "Movement should respect the movement handler cooldown.")
	TEST_ASSERT(get_turf(subject) == free_turf, "Mob should not move while on movement cooldown.")

	var/mob/living/carbon/human/attacker = new /mob/living/carbon/human(T)
	attacker.a_intent = I_HURT
	subject.ai_react_to_attack(attacker)
	TEST_ASSERT(controller.get_blackboard_value(AI_BB_TARGET) == attacker, "Being attacked should immediately set the controller target.")
	TEST_ASSERT(controller.get_blackboard_value(AI_BB_LAST_SEEN) == get_turf(attacker), "Being attacked should record the attacker's last seen turf.")
	TEST_ASSERT(controller.next_process == 0, "Being attacked should wake the controller immediately.")
	controller.current_path = list(T)
	controller.path_pending = TRUE
	controller.path_generation = 7
	controller.build_path(attacker, 6)
	TEST_ASSERT(controller.path_pending && controller.current_path && controller.current_path[1] == T, "Stale async paths should not overwrite a newer pending request.")
	controller.build_path(attacker, 7)
	TEST_ASSERT(!controller.path_pending, "Current path generation should clear path_pending.")
	var/brute_before = attacker.getBruteLoss()
	controller.next_process = 0
	controller.process()
	TEST_ASSERT(controller.get_blackboard_value(AI_BB_TARGET) == attacker, "Controller should keep an adjacent attacker as target.")
	TEST_ASSERT(attacker.getBruteLoss() > brute_before, "Controller should retaliate against an adjacent attacker.")
	qdel(attacker)
	qdel(subject)

	var/mob/living/simple_animal/hostile/scp2427_3/spider = new /mob/living/simple_animal/hostile/scp2427_3(T)
	TEST_ASSERT(spider.ai_controller, "SCP-2427-3 did not initialize a controller.")
	spider.is_sleeping = TRUE
	TEST_ASSERT(spider.ai_controller.move_to_turf(free_turf) == MOVEMENT_ON_COOLDOWN, "SCP-2427-3 sleeping IMove override should block controller movement.")
	TEST_ASSERT(get_turf(spider) == T, "Sleeping SCP-2427-3 should not move.")
	qdel(spider)

	var/mob/living/carbon/human/scp082/gourmand = new /mob/living/carbon/human/scp082(T)
	var/mob/living/carbon/human/assailant = new /mob/living/carbon/human(free_turf)
	gourmand.attack_generic(assailant, 1, "punches")
	TEST_ASSERT(gourmand.ai_controller && gourmand.ai_controller.get_blackboard_value(AI_BB_TARGET) == assailant, "Human SCP damage should wake and target its attacker controller.")
	TEST_ASSERT(gourmand.ai_controller.next_process == 0, "Human SCP controller should wake immediately on damage.")
	qdel(assailant)
	qdel(gourmand)

	var/mob/living/scp173/statue = new /mob/living/scp173(T)
	TEST_ASSERT(istype(statue.ai_controller, /datum/ai_controller/scp173), "SCP-173 should initialize its fast watch-aware controller.")
	TEST_ASSERT(statue.ai_controller.move_interval == 2, "SCP-173 controller should use a smooth fast step interval.")
	qdel(statue)

	var/mob/living/scp096/sad = new /mob/living/scp096(T)
	TEST_ASSERT(istype(sad.ai_controller, /datum/ai_controller/scp096), "SCP-096 should initialize its fast chase controller.")
	TEST_ASSERT(sad.ai_controller.move_interval == 2, "SCP-096 controller should use a smooth fast step interval.")
	qdel(sad)

	var/mob/living/scp/scp966/sleeper = new /mob/living/scp/scp966(T)
	var/mob/living/carbon/human/drowsy = new /mob/living/carbon/human(T)
	drowsy.adjust_drowsiness(20 SECONDS)
	TEST_ASSERT(istype(sleeper.ai_controller, /datum/ai_controller/scp966), "SCP-966 should use its dedicated controller.")
	TEST_ASSERT(sleeper.ai_find_drowsy_target() == drowsy, "SCP-966 should prioritize drowsy prey.")
	var/drowsy_brute = drowsy.getBruteLoss()
	sleeper.next_ai_attack = 0
	sleeper.ai_attack_drowsy(drowsy)
	TEST_ASSERT(drowsy.getBruteLoss() > drowsy_brute, "SCP-966 should slash drowsy prey in melee range.")
	qdel(drowsy)
	qdel(sleeper)

	var/mob/living/scp/scp1048/bear = new /mob/living/scp/scp1048(T)
	TEST_ASSERT(istype(bear.ai_controller, /datum/ai_controller/scp1048), "SCP-1048 should use its dedicated controller.")
	qdel(bear)

	var/mob/living/scp/scp3008_staff/staff = new /mob/living/scp/scp3008_staff(T)
	TEST_ASSERT(istype(staff.ai_controller, /datum/ai_controller/scp3008_staff), "SCP-3008 staff should use its dedicated controller.")
	qdel(staff)

	var/mob/living/scp513_1/stalker = new /mob/living/scp513_1(T)
	TEST_ASSERT(istype(stalker.ai_controller, /datum/ai_controller/scp513_1), "SCP-513-1 should use its dedicated smooth stalker controller.")
	qdel(stalker)

	var/mob/living/scp/scp3199/guardian = new /mob/living/scp/scp3199(T)
	var/mob/living/scp/scp3199/hatchling = new /mob/living/scp/scp3199(T)
	TEST_ASSERT(istype(guardian.ai_controller, /datum/ai_controller/scp3199), "SCP-3199 should use its dedicated controller.")
	hatchling.scp_health = 20
	TEST_ASSERT(guardian.ai_protect_hatchlings_check(guardian.ai_controller), "SCP-3199 should react to a wounded hatchling.")
	TEST_ASSERT(hatchling.scp_health > 20, "SCP-3199 should protect and heal a wounded hatchling.")
	qdel(hatchling)
	qdel(guardian)

	var/turf/space_turf = get_space_turf()
	TEST_ASSERT(space_turf, "No space turf for hearing/alert test.")
	var/turf/space_adj = get_step(space_turf, EAST)
	if(!space_adj)
		space_adj = get_step(space_turf, NORTH)
	TEST_ASSERT(space_adj, "No adjacent space turf for hearing/alert test.")
	for(var/mob/living/M in GLOB.living_mob_list_)
		M.noise_level = 0
	var/mob/living/simple_animal/hostile/creature/caller_creature = new /mob/living/simple_animal/hostile/creature(space_turf)
	var/mob/living/simple_animal/hostile/creature/ally_creature = new /mob/living/simple_animal/hostile/creature(space_adj)
	var/mob/living/carbon/human/noisy_human = new /mob/living/carbon/human(space_adj)
	noisy_human.make_noise(8)
	TEST_ASSERT(caller_creature.ai_controller.find_heard_target(5) == noisy_human, "AI should hear and locate a noisy target without seeing it.")
	caller_creature.ai_react_to_attack(noisy_human)
	TEST_ASSERT(caller_creature.ai_controller.last_attacker == noisy_human, "AI should remember its most recent attacker.")
	TEST_ASSERT(ally_creature.ai_controller.get_blackboard_value(AI_BB_TARGET) == noisy_human, "Allied AI should be alerted when a pack member is attacked.")
	qdel(noisy_human)
	qdel(ally_creature)
	qdel(caller_creature)

	pass("SCP AI movement and perception validate.")
	return 1

/datum/unit_test/scp106_map_diag
	name = "SCP-106 map spawn state: map-spawned human SCPs stay conscious and controller-active"

/datum/unit_test/scp106_map_diag/start_test()
	var/found_106 = FALSE
	for(var/atom/A in GLOB.SCP_list)
		if(istype(A, /mob/living/carbon/human/scp106))
			found_106 = TRUE
			var/mob/living/carbon/human/scp106/map_oldman = A
			var/datum/ai_controller/scp106/map_ai = map_oldman.ai_controller
			TEST_ASSERT(map_oldman.stat == CONSCIOUS, "Map-spawned SCP-106 should be conscious, not SSD-asleep.")
			TEST_ASSERT(!map_oldman.incapacitated(), "Map-spawned SCP-106 should not be incapacitated.")
			TEST_ASSERT(map_ai && !map_ai.paused && (map_ai in SSai_controllers.active), "Map-spawned SCP-106 controller should be active and unpaused.")
			TEST_ASSERT(map_ai.behavior, "Map-spawned SCP-106 controller should have behavior initialized.")
	TEST_ASSERT(found_106, "No map-spawned SCP-106 found in GLOB.SCP_list.")
	for(var/atom/A in GLOB.SCP_list)
		if(istype(A, /mob/living/carbon/human/scp049) || istype(A, /mob/living/carbon/human/scp082))
			var/mob/living/carbon/human/human_scp = A
			TEST_ASSERT(human_scp.stat == CONSCIOUS && !human_scp.incapacitated(), "Map-spawned human SCP [human_scp.type] should stay conscious and not SSD-asleep.")
	pass("Map-spawned human SCPs stay conscious with active AI controllers.")
	return 1

/datum/unit_test/scp106_unphase_doafter
	name = "SCP-106 wall unphase completes during do_after and exits onto floor"
	async = 1
	var/mob/living/carbon/human/scp106/oldman
	var/turf/wall_turf
	var/check_at = 0

/datum/unit_test/scp106_unphase_doafter/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-106 unphase test.")
	oldman = new /mob/living/carbon/human/scp106(T)
	for(var/turf/simulated/wall/candidate_wall in range(15, T))
		if(oldman.scp106_find_wall_exit(candidate_wall))
			wall_turf = candidate_wall
			break
	TEST_ASSERT(wall_turf, "No wall with open exit found for SCP-106 unphase test.")
	oldman.WallEye.possess(oldman)
	oldman.WallEye.forceMove(wall_turf)
	oldman.forceMove(oldman.WallEye)
	oldman.phasing = TRUE
	INVOKE_ASYNC(oldman, TYPE_PROC_REF(/mob/living/carbon/human/scp106, wall_unphase), 1)
	check_at = world.time + 3 SECONDS
	return 1

/datum/unit_test/scp106_unphase_doafter/check_result()
	if(world.time < check_at)
		return 0
	TEST_ASSERT(!oldman.phasing, "SCP-106 unphase do_after should complete and clear phasing.")
	TEST_ASSERT(get_turf(oldman) != wall_turf && isfloor(get_turf(oldman)), "SCP-106 unphase should exit onto an open floor.")
	var/mob/living/carbon/human/scp106/subject = oldman
	oldman = null
	qdel(subject)
	pass("SCP-106 unphase do_after completes and exits onto floor.")
	return 1

/datum/unit_test/scp106_ai_runtime
	name = "SCP-106 AI runtime: controller acquires targets and uses skills"

/datum/unit_test/scp106_ai_runtime/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-106 AI runtime test.")
	var/turf/adjacent_turf = null
	for(var/d in GLOB.alldirs)
		var/turf/candidate = get_step(T, d)
		if(!candidate || candidate.density)
			continue
		var/blocked = FALSE
		for(var/atom/A in candidate)
			if(A.density)
				blocked = TRUE
				break
		if(!blocked)
			adjacent_turf = candidate
			break
	TEST_ASSERT(adjacent_turf, "No free adjacent turf for SCP-106 AI test.")
	var/datum/controller/subsystem/foundation_events/foundation = SSfoundation_events
	TEST_ASSERT(foundation, "Foundation events subsystem missing.")
	var/old_override = foundation.scp_lowpop_override
	foundation.scp_lowpop_override = TRUE
	var/mob/living/carbon/human/scp106/oldman = new /mob/living/carbon/human/scp106(T)
	TEST_ASSERT(istype(oldman.ai_controller, /datum/ai_controller/scp106), "SCP-106 did not initialize its controller.")
	var/datum/ai_controller/scp106/oldman_ai = oldman.ai_controller
	TEST_ASSERT(!oldman.incapacitated(), "SCP-106 should not be incapacitated at spawn.")
	var/mob/living/carbon/human/victim = new /mob/living/carbon/human(adjacent_turf)
	oldman_ai.next_process = 0
	oldman_ai.process()
	TEST_ASSERT(oldman_ai.get_blackboard_value(AI_BB_TARGET) == victim, "SCP-106 AI should acquire a nearby human target.")
	TEST_ASSERT(oldman_ai.last_skill_used == "strike", "SCP-106 AI should strike an adjacent target.")
	TEST_ASSERT(victim.weakened > 0 || !victim.loc || istype(get_area(victim), oldman.pocket_dimension_area_type), "SCP-106 strike should weaken or warp its target.")
	oldman_ai.next_process = 0
	oldman_ai.next_skill_time = 0
	oldman_ai.process()
	TEST_ASSERT(istype(get_area(victim), oldman.pocket_dimension_area_type), "SCP-106 AI should warp weakened prey into its pocket dimension on a later tick.")
	TEST_ASSERT(oldman_ai.last_skill_used == "strike", "SCP-106 AI should keep striking after the chase tick.")
	oldman_ai.next_process = 0
	oldman_ai.next_skill_time = 0
	oldman_ai.process()
	TEST_ASSERT(oldman.scp106_ai_range >= 25, "SCP-106 should sense prey across its containment complex.")
	var/turf/far_turf = locate(T.x + 20 <= world.maxx ? T.x + 20 : T.x - 20, T.y, T.z)
	if(!far_turf)
		far_turf = locate(T.x, T.y + 20 <= world.maxy ? T.y + 20 : T.y - 20, T.z)
	TEST_ASSERT(far_turf, "No far turf for SCP-106 sensing test.")
	victim.stat = DEAD
	var/mob/living/carbon/human/far_victim = new /mob/living/carbon/human(far_turf)
	TEST_ASSERT(oldman.scp106_find_prey(oldman.scp106_ai_range) == far_victim, "SCP-106 should sense prey through walls at extended range.")
	var/turf/wall_turf = null
	var/turf/wall_exit = null
	for(var/turf/simulated/wall/candidate_wall in range(15, T))
		var/turf/candidate_exit = oldman.scp106_find_wall_exit(candidate_wall)
		if(candidate_exit)
			wall_turf = candidate_wall
			wall_exit = candidate_exit
			break
	TEST_ASSERT(wall_turf && wall_exit, "No wall with an open exit tile found near SCP-106 test.")
	TEST_ASSERT(!wall_exit.density && isfloor(wall_exit), "SCP-106 wall exit should be an open floor turf.")
	oldman.WallEye.possess(oldman)
	oldman.WallEye.forceMove(wall_turf)
	oldman.forceMove(oldman.WallEye)
	oldman.phasing = TRUE
	oldman.wall_unphase(0)
	TEST_ASSERT(!oldman.phasing, "SCP-106 should leave phasing state after wall_unphase.")
	TEST_ASSERT(get_turf(oldman) != wall_turf && isfloor(get_turf(oldman)), "SCP-106 should emerge onto an open floor tile instead of staying in the wall.")
	qdel(far_victim)
	qdel(victim)
	qdel(oldman)
	foundation.scp_lowpop_override = old_override
	pass("SCP-106 AI runtime acquires targets and uses skills.")
	return 1

/datum/state_machine_test_holder
	var/advance = FALSE

/decl/state/unit_test/idle
	transitions = list(/decl/state_transition/unit_test_to_run)

/decl/state/unit_test/run
	transitions = list(/decl/state_transition/unit_test_to_idle)

/decl/state_transition/unit_test_to_run
	target = /decl/state/unit_test/run

/decl/state_transition/unit_test_to_run/is_open(datum/holder)
	var/datum/state_machine_test_holder/H = holder
	return istype(H) && H.advance

/decl/state_transition/unit_test_to_idle
	target = /decl/state/unit_test/idle

/decl/state_transition/unit_test_to_idle/is_open(datum/holder)
	var/datum/state_machine_test_holder/H = holder
	return istype(H) && !H.advance

/datum/state_machine/unit_test_machine
	current_state = /decl/state/unit_test/idle

/obj/random/unit_test_spawnlist
	spawnlist = list(/obj/item/crowbar)

/datum/unit_test/utility_systems_and_tools
	name = "State machine, tips, compass waypoints, random spawnlist, slides, exercise and damage menu"

/datum/unit_test/utility_systems_and_tools/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for utilities test.")

	var/datum/state_machine_test_holder/holder = new()
	TEST_ASSERT(!holder.has_state_machine, "Fresh datum should not have a state machine.")
	var/datum/state_machine/unit_test_machine/machine = add_state_machine(holder, /datum/state_machine/unit_test_machine)
	TEST_ASSERT(machine && holder.has_state_machine, "State machine should register on its holder.")
	TEST_ASSERT(get_state_machine(holder, /datum/state_machine/unit_test_machine) == machine, "State machine lookup should return the cached machine.")
	TEST_ASSERT(istype(machine.current_state, /decl/state/unit_test/idle), "State machine should start in its initial state.")
	holder.advance = TRUE
	machine.evaluate()
	TEST_ASSERT(istype(machine.current_state, /decl/state/unit_test/run), "Open state transition should move the machine to the run state.")
	holder.advance = FALSE
	machine.evaluate()
	TEST_ASSERT(istype(machine.current_state, /decl/state/unit_test/idle), "Closing transition should return the machine to the idle state.")
	machine.set_state(/decl/state/unit_test/run)
	TEST_ASSERT(istype(machine.current_state, /decl/state/unit_test/run), "set_state should force the requested state.")
	machine.reset()
	TEST_ASSERT(istype(machine.current_state, /decl/state/unit_test/idle), "reset should return to the initial state.")
	TEST_ASSERT(remove_state_machine(holder, /datum/state_machine/unit_test_machine), "State machine removal should succeed.")
	TEST_ASSERT(!holder.has_state_machine && !get_state_machine(holder, /datum/state_machine/unit_test_machine), "Holder should no longer report a state machine.")
	qdel(machine)

	populate_tip_list()
	TEST_ASSERT(length(GLOB.tips_by_category) >= 5, "Tip categories should be populated.")
	var/tip_text = get_random_tip()
	TEST_ASSERT(istext(tip_text) && length(tip_text), "Random tip should return text.")

	var/mob/living/simple_animal/bee/compass_owner = new /mob/living/simple_animal/bee(T)
	var/obj/compass_holder/compass = new(null)
	compass.owner = compass_owner
	compass.set_waypoint("alpha", "Alpha", T.x + 5, T.y, T.z, "#ff0000")
	TEST_ASSERT(compass.compass_waypoints && compass.compass_waypoints["alpha"], "Compass waypoint should be recorded.")
	TEST_ASSERT(compass.compass_waypoint_markers && length(compass.compass_waypoint_markers) == 1, "Visible waypoint should add a marker overlay.")
	compass.hide_waypoint("alpha")
	TEST_ASSERT(!compass.compass_waypoint_markers, "Hidden waypoint should remove its marker overlay.")
	compass.show_waypoint("alpha")
	TEST_ASSERT(compass.compass_waypoint_markers && length(compass.compass_waypoint_markers) == 1, "Shown waypoint should restore its marker overlay.")
	compass.clear_waypoint("alpha")
	TEST_ASSERT(!compass.compass_waypoints || !compass.compass_waypoints["alpha"], "Cleared waypoint should be removed.")
	qdel(compass)
	qdel(compass_owner)

	var/obj/random/unit_test_spawnlist/spawner = new /obj/random/unit_test_spawnlist(T)
	TEST_ASSERT(spawner.spawnlist && length(spawner.spawnlist) == 1, "Random spawnlist test spawner should define its spawnlist.")
	TEST_ASSERT(pickweight(spawner.spawnlist) == /obj/item/crowbar, "pickweight should return the only entry in a flat spawnlist.")
	#ifdef UNIT_TEST
	TEST_ASSERT(istype(GLOB.unit_test_last_obj_random_creation, /obj/item/crowbar), "Random spawnlist spawner should create its listed item.")
	qdel(GLOB.unit_test_last_obj_random_creation)
	GLOB.unit_test_last_obj_random_creation = null
	#endif
	var/list/pick_choices = list(/obj/item/pen = 1, /obj/item/crowbar = 1)
	var/first_pick = pick_area_consistent(pick_choices, get_area(T), "unit_test_consistent")
	var/second_pick = pick_area_consistent(pick_choices, get_area(T), "unit_test_consistent")
	TEST_ASSERT(first_pick == second_pick, "Area-consistent picks should be identical within the same area.")
	GLOB.consistent_pick_cache.Cut()

	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)
	var/obj/item/forensics/slide/slide = new /obj/item/forensics/slide(T)
	var/obj/item/forensics/swab/swab = new /obj/item/forensics/swab(T)
	swab.used = TRUE
	swab.gunshot_residue_sample = list("test residue")
	slide.attackby(swab, tester)
	TEST_ASSERT(slide.has_swab == swab && slide.icon_state == "slideswab", "Microscope slide should accept and display a swab sample.")
	slide.attack_self(tester)
	TEST_ASSERT(!slide.has_swab && slide.icon_state == "slide", "Microscope slide should eject its sample when used in hand.")
	var/obj/item/sample/fibers/fibers = new /obj/item/sample/fibers(T)
	fibers.evidence = list("fiber evidence")
	fibers.object = "test surface"
	slide.attackby(fibers, tester)
	TEST_ASSERT(slide.has_sample == fibers && slide.icon_state == "slidefiber", "Microscope slide should accept and display a fiber sample.")
	slide.attack_self(tester)
	TEST_ASSERT(!slide.has_sample, "Microscope slide should eject its fiber sample.")
	qdel(slide)
	qdel(fibers)
	qdel(swab)

	tester.resting = TRUE
	TEST_ASSERT(tester.has_stamina_for_pushup(), "Human with full stamina should be able to do pushups.")
	TEST_ASSERT(tester.calculate_stamina_loss_per_pushup(FALSE) >= 2, "Pushup stamina loss should be positive.")
	TEST_ASSERT(tester.calculate_stamina_loss_per_pushup(TRUE) <= tester.calculate_stamina_loss_per_pushup(FALSE), "Knee pushups should cost no more stamina than regular pushups.")

	var/datum/damage_menu/menu = new(tester)
	TEST_ASSERT(menu.target_human.resolve() == tester, "Damage menu should track its target human.")
	TEST_ASSERT(istype(GLOB.pp_actions["damage_menu"], /datum/player_action/damage_menu), "Damage menu player action should be registered.")
	qdel(menu)
	QDEL_IN(tester, 1)

	pass("Utilities and tools validate.")
	return 1

/datum/unit_test/beekeeping_and_halloween
	name = "Beekeeping completion and Halloween content"

/datum/unit_test/beekeeping_and_halloween/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for beekeeping and Halloween test.")

	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)
	var/obj/machinery/beehive/hive = new /obj/machinery/beehive(T)
	hive.bee_count = 50
	hive.smoked = 0
	hive.closed = FALSE
	hive.release_bees(0.1, 5)
	var/mob/living/simple_animal/bee/swarm = locate() in range(2, T)
	TEST_ASSERT(istype(swarm), "Beehive release_bees should spawn a bee swarm.")
	TEST_ASSERT(swarm.feral == 5 && swarm.strength > 0, "Released swarm should be angry with positive strength.")

	var/obj/item/bee_net/net = new /obj/item/bee_net(T)
	swarm.feral = 0
	swarm.strength = 2
	swarm.target_mob = null
	net.capture_bees(swarm, null)
	TEST_ASSERT(net.caught_bees == 2, "Bee net should capture docile bees.")
	TEST_ASSERT(QDELETED(swarm), "Fully captured bee swarm should be deleted.")
	hive.bee_count = 10
	net.deposit_bees(hive, tester)
	TEST_ASSERT(hive.bee_count == 12 && net.caught_bees == 0, "Bee net should deposit captured bees into an open hive.")
	qdel(net)
	qdel(hive)

	var/obj/item/clothing/suit/dog_costume/onesie = new(T)
	TEST_ASSERT(onesie.icon_state == "dog_costume", "Halloween costume should use its costume icon state.")
	var/obj/item/clothing/head/dark_witch_hat/witch_hat = new(T)
	TEST_ASSERT(witch_hat.icon_state == "dark_witch_hat", "Halloween hat should use its costume icon state.")
	var/obj/item/clothing/suit/storage/target_costume/target_suit = new(T)
	TEST_ASSERT(target_suit.pockets, "Halloween storage costume should initialize its pockets.")
	var/obj/item/clothing/accessory/ice_fairy_wings/wings = new(T)
	TEST_ASSERT(wings.icon_state == "ice_fairy_wings", "Halloween accessory should initialize.")
	var/obj/item/flame/candle/waxcandles/candles = new(T)
	TEST_ASSERT(candles.lit, "Halloween candle pile should start lit.")
	var/obj/structure/sign/halloween/sign = new(T)
	TEST_ASSERT(sign.icon_state == "halloween", "Halloween banner should initialize.")
	qdel(onesie)
	qdel(witch_hat)
	qdel(target_suit)
	qdel(wings)
	qdel(candles)
	qdel(sign)
	QDEL_IN(tester, 1)

	pass("Beekeeping completion and Halloween content validate.")
	return 1

/datum/unit_test/small_items_bundle
	name = "Small items: hearing aid, clothes dyer and gumball machine"

/datum/unit_test/small_items_bundle/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for small items bundle test.")
	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)

	var/obj/item/hearing_aid/aid = new /obj/item/hearing_aid(T)
	TEST_ASSERT(aid.icon_state == "hearing_aid" && aid.icon_override, "Hearing aid should initialize with worn overlays.")
	var/obj/item/storage/hearing_aid_case/case = new /obj/item/storage/hearing_aid_case(T)
	TEST_ASSERT(length(case.contents) == 2, "Hearing aid case should start with a pair of hearing aids.")
	qdel(aid)
	qdel(case)

	var/obj/item/clothing/suit/apron/apron = new /obj/item/clothing/suit/apron(T)
	var/obj/item/device/clothes_dyer/dyer = new /obj/item/device/clothes_dyer(T)
	dyer.selected_color = "#ff0000"
	dyer.afterattack(apron, tester, TRUE, null)
	TEST_ASSERT(apron.color == "#ff0000", "Clothes dyer should recolor clothing.")
	qdel(apron)
	qdel(dyer)

	var/obj/machinery/gumballmachine/gumball = new /obj/machinery/gumballmachine(T)
	TEST_ASSERT(gumball.icon_state == "gumball_100", "Gumball machine should start full.")
	gumball.stat &= ~NOPOWER
	var/obj/item/spacecash/bundle/cash = new /obj/item/spacecash/bundle(T)
	cash.worth = 5
	gumball.attackby(cash, tester)
	TEST_ASSERT(gumball.amountleft == 19, "Gumball machine should dispense one candy per payment.")
	TEST_ASSERT(locate(/obj/item/clothing/mask/chewable/candy/gum) in T, "Gumball machine should spawn a gumball.")
	TEST_ASSERT(istype(locate(/obj/item/spacecash/bundle) in T, /obj/item/spacecash/bundle), "Gumball machine should return change.")
	for(var/obj/item/clothing/mask/chewable/candy/gum/gum in T)
		qdel(gum)
	for(var/obj/item/spacecash/bundle/bundle in T)
		qdel(bundle)
	qdel(gumball)
	QDEL_IN(tester, 1)

	pass("Hearing aid, clothes dyer and gumball machine validate.")
	return 1

/datum/unit_test/chat_audio_helpers
	name = "Chat/audio helpers: emoji, pointing, chatter, 3D sound and ATC pipeline"

/datum/unit_test/chat_audio_helpers/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for chat/audio test.")
	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)

	var/parsed_emoji = emoji_parse("Hello :ai: world", tester)
	TEST_ASSERT(findtext(parsed_emoji, "<img") && findtext(parsed_emoji, "Hello"), "emoji_parse should convert known :emoji: tokens into chat icons.")
	TEST_ASSERT(emoji_parse(":notanemoji:", tester) == ":notanemoji:", "emoji_parse should leave unknown colon tokens intact.")
	TEST_ASSERT(findtext(emoji_sanitize("hi :ai: :not:"), ":ai:"), "emoji_sanitize should keep only valid emoji tokens.")

	var/obj/item/pen/hand_item = new(tester)
	var/obj/effect/decal/point/point_visual = tester.point_at(T)
	TEST_ASSERT(istype(point_visual, /obj/effect/decal/point), "point_at should create a pointing arrow.")
	TEST_ASSERT(tester.point_at(hand_item) == FALSE, "point_at should use a thought bubble for contained atoms instead of an arrow.")
	qdel(point_visual)
	qdel(hand_item)

	TEST_ASSERT(chatter_get_delay_multiplier("griffin") == 0.05 SECONDS, "chatter should provide phoneme-specific pacing.")
	TEST_ASSERT(fexists("sounds/runtime/chatter/griffin_1.ogg"), "Chatter phoneme sound assets should exist.")

	var/datum/threed_sound/threed = new /datum/threed_sound(T, sound('sounds/effects/spray.ogg'), list(), FALSE, 40, 4, 2 SECONDS)
	TEST_ASSERT(threed && istype(threed.token, /datum/sound_token), "threed_sound should create a Foundation sound token.")
	threed.set_sound_range(5)
	TEST_ASSERT(threed.token && threed.token.range == 5, "threed_sound should update its sound range.")
	qdel(threed)

	TEST_ASSERT(SSatc_chatter, "ATC chatter subsystem should initialize.")
	var/list/atc_lines = SSatc_chatter.build_conversation()
	TEST_ASSERT(islist(atc_lines) && length(atc_lines) == 3, "ATC chatter should build a three-line exchange.")
	TEST_ASSERT(atc_lines[1]["message"] && atc_lines[2]["message"] && atc_lines[3]["message"], "ATC chatter lines should contain messages.")
	TEST_ASSERT(length(SSatc_chatter.get_organizations()) >= 5, "ATC chatter should have Foundation organization traffic sources.")
	var/datum/atc_conversation/convo = new()
	TEST_ASSERT(convo.atc_name && convo.vessel_name && convo.vessel_prefix, "Supply-dock ATC conversation should initialize vessel and station names.")
	qdel(convo)
	QDEL_IN(tester, 1)

	pass("Emoji parsing, pointing, chatter, 3D sound and ATC helpers validate.")
	return 1

/datum/unit_test/forensics_additions
	name = "Forensics: fibers, hiddenprints, legacy sync, scanner output and clean act"

/datum/unit_test/forensics_additions/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for forensics test.")
	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)
	tester.real_name = "Test Subject"
	tester.key = "TesterKey"
	tester.ckey = "tester"

	var/obj/item/pen/evidence = new(T)
	var/datum/forensic_holder/holder = evidence.ensure_forensic_holder()
	holder.add_fiber("Material from a test suit.")
	holder.add_fiber_list(list("Fibers from a test uniform."))
	holder.add_hiddenprint(tester)
	holder.add_hiddenprint_list(list("legacy hidden entry"))
	TEST_ASSERT(LAZYLEN(holder.fibers) == 2, "forensic_holder should store fibers.")
	TEST_ASSERT(LAZYLEN(holder.hiddenprints) >= 2, "forensic_holder should store hiddenprints.")

	evidence.suit_fibers = list("fiber from legacy suit_fibers")
	evidence.fingerprintshidden = list("hidden legacy print")
	evidence.fingerprints = list("legacyprint"="legacyprint")
	evidence.blood_DNA = list("legacydna"="legacy donor")
	TEST_ASSERT(evidence.sync_legacy_forensics(), "sync_legacy_forensics should import legacy detective evidence.")
	TEST_ASSERT(LAZYLEN(evidence.forensic_holder.fibers) >= 3, "Legacy fibers should sync into forensic_holder.")
	TEST_ASSERT(LAZYLEN(evidence.forensic_holder.hiddenprints) >= 3, "Legacy hiddenprints should sync into forensic_holder.")
	TEST_ASSERT(LAZYLEN(evidence.forensic_holder.fingerprints) >= 1, "Legacy fingerprints should sync into forensic_holder.")
	TEST_ASSERT(LAZYLEN(evidence.forensic_holder.dna_samples) >= 1, "Legacy blood DNA should sync into forensic_holder.")

	var/obj/item/scp_scanner/experimental/scanner = new(T)
	scanner.scan_forensic(evidence, tester)
	TEST_ASSERT(findtext(scanner.last_scan_result, "Fibers"), "Experimental scanner output should list fibers.")
	TEST_ASSERT(findtext(scanner.last_scan_result, "Concealed trace signatures"), "Non-admin scanner output should hide hiddenprint details.")
	qdel(scanner)

	evidence.fingerprints = list("print"="print")
	evidence.suit_fibers = list("cleanable fiber")
	evidence.forensic_holder.add_fingerprint(tester)
	evidence.forensic_holder.add_fiber("cleanable holder fiber")
	evidence.clean()
	TEST_ASSERT(isnull(evidence.fingerprints), "Cleaning should wipe legacy fingerprints.")
	TEST_ASSERT(isnull(evidence.suit_fibers), "Cleaning should wipe legacy fibers.")
	TEST_ASSERT(isnull(evidence.forensic_holder.fibers), "Cleaning should wipe forensic_holder fibers.")
	TEST_ASSERT(isnull(evidence.forensic_holder.fingerprints), "Cleaning should wipe forensic_holder fingerprints.")
	TEST_ASSERT(LAZYLEN(evidence.forensic_holder.hiddenprints) >= 3, "Cleaning should preserve admin hiddenprints.")
	qdel(evidence)
	QDEL_IN(tester, 1)

	pass("Fibers, hiddenprints, legacy sync, scanner output and clean act validate.")
	return 1

/datum/unit_test/misc_items_test
	name = "Misc items: poster, cursed form, deadringer, telecube, Speech Pro, ticket writer and clue scroll"

/datum/unit_test/misc_items_test/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for item test.")
	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)
	tester.real_name = "Item Tester"

	var/obj/item/sticky_pad/poster/poster_pad = new /obj/item/sticky_pad/poster(T)
	TEST_ASSERT(poster_pad.icon_state == "poster_full" && poster_pad.paper_type == /obj/item/paper/sticky/poster, "Poster stack should initialize full with poster paper type.")
	var/obj/item/paper/sticky/poster/sticky_poster = new /obj/item/paper/sticky/poster(T)
	TEST_ASSERT(sticky_poster.stickytype == /datum/persistent/paper/sticky/poster, "Sticky poster should use its persistent poster datum.")
	qdel(poster_pad)
	qdel(sticky_poster)

	var/obj/item/paper/carbon/cursedform/form = new(T)
	TEST_ASSERT(findtext(form.info, "paper_field") && form.fields > 0, "Cursed requisition form should initialize writable fields.")
	qdel(form)

	var/obj/item/deadringer/watch = new /obj/item/deadringer(tester)
	watch.attack_self(tester)
	TEST_ASSERT(watch.activated, "Deadringer should activate when used in hand.")
	tester.adjustBruteLoss(5)
	watch.Process()
	TEST_ASSERT(tester.alpha == 15 && watch.corpse, "Deadringer should hide its owner and create a fake corpse on injury.")
	watch.reveal()
	TEST_ASSERT(tester.alpha == 255, "Deadringer reveal should restore owner opacity.")
	QDEL_IN(watch, 1)

	var/obj/item/telecube/paired/cube = new(T)
	TEST_ASSERT(cube.mate && cube.mate.mate == cube, "Paired telecube should initialize with a linked mate.")
	TEST_ASSERT(cube.ready && cube.mate.ready, "Fresh telecubes should be ready.")
	TEST_ASSERT(cube.teleport_to_mate(tester), "Telecube should translocate a touching mob to its mate.")
	cube.cooldown(TRUE)
	TEST_ASSERT(!cube.ready && !cube.mate.ready, "Telecube cooldown should apply to both cubes.")
	cube.mate.mate = null
	cube.mate = null
	qdel(cube)

	var/obj/item/device/speech_pro/speech = new(T)
	TEST_ASSERT(length(speech.phrases) >= 10, "Speech Pro should have a phrase list.")
	qdel(speech)

	var/obj/item/device/ticket_writer/ticket_writer = new(T)
	TEST_ASSERT(ticket_writer.name == "security ticket writer", "Ticket writer should initialize.")
	qdel(ticket_writer)

	var/obj/item/chem_hint/scroll = new(T)
	scroll.attack_self(tester)
	TEST_ASSERT(scroll.has_been_read && scroll.chem_name != "An unnamed compound", "Clue scroll should reveal a chemical hint when read.")
	qdel(scroll)

	QDEL_IN(tester, 1)

	pass("Items validate.")
	return 1

/datum/unit_test/devices_and_paperwork_test
	name = "Devices and paperwork items: sound tape, floor flusher, ocular implanter, fingerprinter, orbital shaker, hamster wheel, glass recycler, paper charms and business card"

/datum/unit_test/devices_and_paperwork_test/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for device test.")
	var/mob/living/carbon/human/tester = new /mob/living/carbon/human(T)
	tester.real_name = "Device Tester"
	tester.key = "DeviceKey"
	tester.ckey = "devicetester"

	var/obj/item/sound_tape/tape = new(T)
	tape.attack_self(tester)
	TEST_ASSERT(tape.ammo == 3, "Sound tape should consume one use when played.")
	qdel(tape)

	var/obj/item/pen/floor_item = new(T)
	floor_item.fingerprints = list("print"="print")
	var/obj/effect/decal/cleanable/dirt/dirt = new(T)
	var/obj/machinery/floor_flusher/flusher = new(T)
	flusher.attack_hand(tester)
	TEST_ASSERT(isnull(floor_item.fingerprints), "Floor flusher should clean items on the floor.")
	TEST_ASSERT(QDELETED(dirt), "Floor flusher should wash away cleanable decals.")
	TEST_ASSERT(flusher.use_cooldown > world.time, "Floor flusher should enter cooldown after flushing.")
	qdel(floor_item)
	qdel(flusher)

	var/obj/item/device/ocular_implanter/implanter = new(T)
	TEST_ASSERT(implanter.implants_available == 3, "Ocular implanter should start with both eye implants available.")
	qdel(implanter)

	var/obj/item/pen/target_item = new(T)
	target_item.add_forensic_fingerprint(tester)
	target_item.add_forensic_fiber("test fiber")
	var/obj/item/device/fingerprinter/printer = new(T)
	printer.mode = "read"
	printer.handle_target(target_item, tester)
	TEST_ASSERT(LAZYLEN(printer.stored_evidence.fingerprints) >= 1 && LAZYLEN(printer.stored_evidence.fibers) >= 1, "Fingerprinter should read prints and fibers.")
	printer.mode = "plant"
	printer.handle_target(floor_item, tester)
	TEST_ASSERT(LAZYLEN(floor_item.forensic_holder.fingerprints) >= 1, "Fingerprinter should plant stored prints.")
	qdel(printer)
	qdel(target_item)
	qdel(floor_item)

	var/obj/machinery/orbital_shaker/shaker = new(T)
	shaker.stat &= ~NOPOWER
	var/obj/item/reagent_containers/glass/beaker/shaker_beaker = new(T)
	tester.put_in_hands(shaker_beaker)
	shaker.attackby(shaker_beaker, tester)
	TEST_ASSERT(length(shaker.held_containers) == 1, "Orbital shaker should hold glass containers.")
	shaker.attack_hand(tester)
	TEST_ASSERT(shaker.active, "Orbital shaker should toggle active on use.")
	shaker.Process()
	qdel(shaker_beaker)
	qdel(shaker)

	var/obj/machinery/power/hamster_wheel/wheel = new(T)
	TEST_ASSERT(wheel.buckle_mob(tester), "Hamster wheel should accept a buckled occupant.")
	TEST_ASSERT(wheel.occupant == tester, "Hamster wheel should track its buckled occupant.")
	wheel.Process()
	wheel.unbuckle_mob()
	TEST_ASSERT(!wheel.occupant, "Hamster wheel should clear its occupant when unbuckled.")
	qdel(wheel)

	var/obj/machinery/glass_recycler/recycler = new(T)
	recycler.stat &= ~NOPOWER
	var/obj/item/reagent_containers/glass/beaker/junk_beaker = new(T)
	tester.put_in_hands(junk_beaker)
	recycler.attackby(junk_beaker, tester)
	TEST_ASSERT(recycler.glass_amt == 6, "Glass recycler should accept glassware for glass.")
	TEST_ASSERT(recycler.create_product("beaker", tester), "Glass recycler should create listed products.")
	TEST_ASSERT(recycler.glass_amt == 5, "Glass recycler should spend glass when creating a product.")
	TEST_ASSERT(locate(/obj/item/reagent_containers/glass/beaker) in tester, "Glass recycler should give the created glassware to the user.")
	for(var/obj/item/reagent_containers/glass/glass_item in T)
		qdel(glass_item)
	qdel(recycler)

	var/obj/item/paper/charm_paper = new(T)
	charm_paper.info = "Words of protection."
	var/obj/item/clothing/suit/charm/charm = new(T, charm_paper)
	TEST_ASSERT(charm.paper == charm_paper, "Paper charm should hold its source paper.")
	TEST_ASSERT(!charm.mob_can_equip(tester, slot_wear_suit), "Unstrung charm should not be wearable.")
	charm.strung = TRUE
	charm.stain_with_reagent(/datum/reagent/blood, tester)
	TEST_ASSERT(charm.stain_kind == "ward" && charm.charges == 3, "Blood-stained charm should become a warding charm.")
	var/adjusted = charm.apply_sanity_ward(tester, -10)
	TEST_ASSERT(adjusted == -5 && charm.charges == 2, "Warding charm should halve sanity loss and consume a charge.")
	qdel(charm)

	var/obj/item/clothing/head/paper_hat/hat = new(T)
	TEST_ASSERT(hat.name == "paper hat", "Paper hat should initialize.")
	qdel(hat)

	var/obj/item/business_card/card = new(T)
	card.card_name = "Test Name"
	card.card_title = "Test Title"
	TEST_ASSERT(card.card_name == "Test Name" && card.card_title == "Test Title", "Business card should store contact details.")
	qdel(card)

	QDEL_IN(tester, 1)

	pass("Device items validate.")
	return 1

/datum/unit_test/scp106_container_escape
	name = "SCP-106 breaks out of lockers, body bags, stasis bags and the crematorium"

/datum/unit_test/scp106_container_escape/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-106 container escape test.")
	var/mob/living/carbon/human/scp106/oldman = new /mob/living/carbon/human/scp106(T)

	var/obj/structure/closet/locker = new /obj/structure/closet(T)
	locker.locked = TRUE
	locker.welded = TRUE
	locker.opened = FALSE
	oldman.forceMove(locker)
	TEST_ASSERT(oldman.loc == locker, "SCP-106 should be inside the test locker.")
	TEST_ASSERT(oldman.process_resist(), "SCP-106 should be able to resist inside a locker.")
	TEST_ASSERT(oldman.loc != locker, "SCP-106 should break out of a locked and welded locker.")
	qdel(locker)

	var/obj/structure/closet/body_bag/bag = new /obj/structure/closet/body_bag(T)
	oldman.forceMove(bag)
	TEST_ASSERT(oldman.loc == bag, "SCP-106 should be inside the test body bag.")
	TEST_ASSERT(bag.mob_breakout(oldman), "SCP-106 should break out of a body bag.")
	TEST_ASSERT(oldman.loc != bag, "SCP-106 should no longer be inside the body bag.")
	qdel(bag)

	var/obj/structure/closet/body_bag/cryobag/stasis_bag = new /obj/structure/closet/body_bag/cryobag(T)
	oldman.forceMove(stasis_bag)
	TEST_ASSERT(oldman.loc == stasis_bag, "SCP-106 should be inside the test stasis bag.")
	TEST_ASSERT(stasis_bag.mob_breakout(oldman), "SCP-106 should break out of a stasis bag.")
	TEST_ASSERT(oldman.loc != stasis_bag, "SCP-106 should no longer be inside the stasis bag.")
	qdel(stasis_bag)

	var/obj/structure/crematorium/crematorium = new /obj/structure/crematorium(T)
	oldman.forceMove(crematorium)
	TEST_ASSERT(oldman.loc == crematorium, "SCP-106 should be inside the test crematorium.")
	crematorium.cremate(null)
	TEST_ASSERT(oldman.loc != crematorium, "SCP-106 should escape the crematorium instead of being cremated.")
	TEST_ASSERT(crematorium.cremating == FALSE && crematorium.locked == FALSE, "The crematorium should unlock after SCP-106 forces his way out.")
	TEST_ASSERT(oldman.stat != DEAD, "SCP-106 should survive the crematorium attempt.")
	oldman.forceMove(crematorium)
	crematorium.locked = TRUE
	crematorium.relaymove(oldman)
	TEST_ASSERT(oldman.loc != crematorium, "SCP-106 should break out of a locked crematorium by moving.")
	qdel(crematorium)
	QDEL_IN(oldman, 1)

	pass("SCP-106 breaks out of lockers, body bags, stasis bags and the crematorium.")
	return 1

/datum/foundation_event/typed_field_test
	id = "typed_field_test"
	name = "Typed field test"
	customizable = TRUE
	var/test_number = 5
	var/test_string = "initial"
	var/test_bool = FALSE
	var/test_select = "alpha"
	var/list/test_list = list()

/datum/foundation_event/typed_field_test/get_custom_fields()
	return list(
		list("key" = "number", "label" = "Number", "type" = "number", "value" = test_number, "min" = 0, "max" = 10, "step" = 1),
		list("key" = "string", "label" = "String", "type" = "string", "value" = test_string, "max_length" = 16),
		list("key" = "bool", "label" = "Bool", "type" = "bool", "value" = test_bool),
		list("key" = "select", "label" = "Select", "type" = "select", "value" = test_select, "options" = list("alpha", "beta")),
		list("key" = "list", "label" = "List", "type" = "list", "value" = test_list),
	)

/datum/foundation_event/typed_field_test/set_custom_value(key, value)
	switch(key)
		if("number")
			test_number = value
			return TRUE
		if("string")
			test_string = value
			return TRUE
		if("bool")
			test_bool = value
			return TRUE
		if("select")
			test_select = value
			return TRUE
		if("list")
			test_list = value
			return TRUE
	return FALSE

/datum/unit_test/scp_amnestic_system
	name = "SCP amnestic system: dispenser, injector, implant, gas vent, surgery steps"

/datum/unit_test/scp_amnestic_system/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for amnestic test.")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	TEST_ASSERT(H.humanStageHandler, "Human missing stage handler.")
	TEST_ASSERT(H.sanity, "Human missing sanity datum.")
	H.humanStageHandler.setStage("BlueLady", 2)
	H.humanStageHandler.setStage("513_victim", 1)
	H.sanity.hallucination_level = 50
	H.sanity.insanity_level = 40
	apply_amnestic_effects(H, AMNESTIC_CLASS_C)
	TEST_ASSERT(H.humanStageHandler.getStage("BlueLady") == 0, "Class-C amnestics should cure Bluelady stage 2.")
	TEST_ASSERT(H.humanStageHandler.getStage("513_victim") == 0, "Class-C amnestics should cure SCP-513.")
	TEST_ASSERT(H.sanity.hallucination_level < 50, "Class-C amnestics should reduce hallucination level.")
	TEST_ASSERT(H.sanity.insanity_level < 40, "Class-C amnestics should reduce insanity level.")

	var/obj/machinery/amnestic_dispenser/dispenser = new /obj/machinery/amnestic_dispenser(T)
	TEST_ASSERT(dispenser, "Failed to create amnestic dispenser.")
	dispenser.selected_class = AMNESTIC_CLASS_B
	var/b_stock_before = dispenser.amnestic_stock_b
	TEST_ASSERT(dispenser.dispense_injector(H), "Dispenser failed to dispense an injector.")
	TEST_ASSERT(dispenser.amnestic_stock_b == b_stock_before - 1, "Dispenser should consume Class-B stock.")
	var/obj/item/reagent_containers/syringe/amnestic/injector
	for(var/obj/item/reagent_containers/syringe/amnestic/candidate in H.contents)
		injector = candidate
		break
	if(!injector)
		for(var/obj/item/reagent_containers/syringe/amnestic/candidate in T.contents)
			injector = candidate
			break
	TEST_ASSERT(injector && injector.amnestic_class == AMNESTIC_CLASS_B, "Dispensed injector missing or wrong class.")
	if(injector)
		qdel(injector)
	dispenser.dispense_cooldown = 0
	dispenser.selected_class = AMNESTIC_CLASS_A
	var/a_stock_before = dispenser.amnestic_stock_a
	H.humanStageHandler.setStage("BlueLady", 2)
	TEST_ASSERT(dispenser.administer_amnestic(H, H), "Dispenser failed to administer amnestics.")
	TEST_ASSERT(dispenser.amnestic_stock_a == a_stock_before - 1, "Dispenser should consume Class-A stock.")
	TEST_ASSERT(H.humanStageHandler.getStage("BlueLady") == 0, "Dispenser administration should cure Bluelady stage 2.")

	var/mob/living/carbon/human/H2 = new /mob/living/carbon/human(T)
	H2.humanStageHandler.setStage("BlueLady", 2)
	var/obj/item/reagent_containers/syringe/amnestic/manual_injector = new /obj/item/reagent_containers/syringe/amnestic(T)
	manual_injector.amnestic_class = AMNESTIC_CLASS_A
	manual_injector.afterattack(H2, H2, TRUE)
	TEST_ASSERT(H2.humanStageHandler.getStage("BlueLady") == 0, "Injector should cure Bluelady stage 2.")
	TEST_ASSERT(QDELETED(manual_injector), "Injector should be consumed on use.")

	var/mob/living/carbon/human/H3 = new /mob/living/carbon/human(T)
	H3.humanStageHandler.setStage("BlueLady", 2)
	var/obj/item/implant/amnestic/implant = new /obj/item/implant/amnestic(H3)
	implant.imp_in = H3
	implant.implanted = TRUE
	implant.amnestic_class = AMNESTIC_CLASS_A
	TEST_ASSERT(implant.activate(), "Amnestic implant should activate for a human.")
	TEST_ASSERT(H3.humanStageHandler.getStage("BlueLady") == 0, "Amnestic implant should cure Bluelady stage 2.")
	TEST_ASSERT(QDELETED(implant), "Amnestic implant should be consumed on activation.")

	var/mob/living/carbon/human/H4 = new /mob/living/carbon/human(T)
	H4.humanStageHandler.setStage("BlueLady", 2)
	var/obj/machinery/amnestic_gas_vent/vent = new /obj/machinery/amnestic_gas_vent(T)
	vent.release_gas()
	TEST_ASSERT(H4.humanStageHandler.getStage("BlueLady") == 0, "Gas vent should administer Class-A amnestics in range.")

	var/decl/surgery_step/anomalous_purge/purge_step = new /decl/surgery_step/anomalous_purge
	var/decl/surgery_step/memetic_shielding/shield_step = new /decl/surgery_step/memetic_shielding
	TEST_ASSERT(purge_step && purge_step.name, "Anomalous purge surgery step missing.")
	TEST_ASSERT(shield_step && shield_step.name, "Memetic shielding surgery step missing.")

	qdel(vent)
	qdel(dispenser)
	qdel(H)
	qdel(H2)
	qdel(H3)
	qdel(H4)
	pass("Amnestic dispenser, injector, implant, gas vent, and surgery steps work.")
	return 1

/datum/unit_test/scp148_telekill_shielding
	name = "SCP-148 telekill shielding: gear, status effects, trait, material, cognitohazard protection"

/datum/unit_test/scp148_telekill_shielding/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for telekill test.")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	TEST_ASSERT(H.get_telekill_shield_level() == TELEKILL_SHIELD_NONE, "Unaffected human should have no telekill shielding.")
	var/obj/item/clothing/head/helmet/telekill/helmet = new /obj/item/clothing/head/helmet/telekill(T)
	var/obj/item/clothing/suit/armor/vest/telekill/vest = new /obj/item/clothing/suit/armor/vest/telekill(T)
	H.head = helmet
	TEST_ASSERT(H.get_telekill_shield_level() == TELEKILL_SHIELD_PARTIAL, "Telekill helmet should grant partial shielding.")
	H.wear_suit = vest
	TEST_ASSERT(H.get_telekill_shield_level() == TELEKILL_SHIELD_FULL, "Telekill helmet and vest together should grant full shielding.")
	apply_cognitohazard_exposure(H, 25, "unit_test")
	var/datum/status_effect/cognitohazard_exposure/exposure = H.has_status_effect(/datum/status_effect/cognitohazard_exposure)
	TEST_ASSERT(exposure, "Cognitohazard exposure status effect missing.")
	if(exposure)
		TEST_ASSERT(exposure.protection_level >= COGNITOHAZARD_PROTECTION_FULL, "Full telekill gear should give full cognitohazard protection.")

	var/mob/living/carbon/human/H2 = new /mob/living/carbon/human(T)
	H2.apply_status_effect(/datum/status_effect/telekill_shield)
	TEST_ASSERT(H2.get_telekill_shield_level() == TELEKILL_SHIELD_PARTIAL, "Telekill aura should grant partial shielding.")
	H2.apply_status_effect(/datum/status_effect/telekill_shield/strong)
	TEST_ASSERT(H2.get_telekill_shield_level() == TELEKILL_SHIELD_FULL, "Strong telekill shielding should grant full shielding.")

	var/mob/living/carbon/human/H3 = new /mob/living/carbon/human(T)
	ADD_TRAIT(H3, TRAIT_MEMETIC_SHIELDING, "unit_test")
	TEST_ASSERT(H3.get_telekill_shield_level() == TELEKILL_SHIELD_FULL, "Surgical memetic shielding trait should grant full shielding.")

	var/obj/item/stack/material/telekill/stack = new /obj/item/stack/material/telekill(T, 5)
	TEST_ASSERT(stack.material && stack.material.name == MATERIAL_TELEKILL, "Telekill stack should initialize with the telekill material.")
	TEST_ASSERT(stack.amount == 5, "Telekill stack should preserve the requested amount.")
	qdel(stack)

	var/obj/item/storage/box/telekill_kit/kit = new /obj/item/storage/box/telekill_kit(T)
	TEST_ASSERT(kit, "Telekill kit failed to initialize.")
	TEST_ASSERT(length(kit.contents) >= 2, "Telekill kit should contain equipment.")
	qdel(kit)

	H.head = null
	H.wear_suit = null
	qdel(helmet)
	qdel(vest)
	qdel(H)
	qdel(H2)
	qdel(H3)
	pass("Telekill gear, status effects, trait, stack material, and kit work.")
	return 1

/datum/unit_test/event_custom_field_types
	name = "Foundation event controller: typed custom field coercion"

/datum/unit_test/event_custom_field_types/start_test()
	var/datum/foundation_event/typed_field_test/E = new /datum/foundation_event/typed_field_test
	TEST_ASSERT(E.apply_custom_value("number", "7"), "Numeric string should coerce for number field.")
	TEST_ASSERT(E.test_number == 7, "Number field should receive coerced value.")
	TEST_ASSERT(E.apply_custom_value("string", "hello"), "String field should accept text.")
	TEST_ASSERT(E.test_string == "hello", "String field should store text.")
	TEST_ASSERT(E.apply_custom_value("string", "12345678901234567890"), "Long string should be accepted and truncated.")
	TEST_ASSERT(length(E.test_string) <= 16, "Long string should be truncated to max_length.")
	TEST_ASSERT(E.apply_custom_value("bool", "true"), "Truthy string should coerce for bool field.")
	TEST_ASSERT(E.test_bool == TRUE, "Bool field should become TRUE.")
	TEST_ASSERT(E.apply_custom_value("bool", 0), "Zero should coerce to FALSE for bool field.")
	TEST_ASSERT(E.test_bool == FALSE, "Bool field should become FALSE.")
	TEST_ASSERT(E.apply_custom_value("select", "beta"), "Valid select option should be accepted.")
	TEST_ASSERT(E.test_select == "beta", "Select field should store selected option.")
	TEST_ASSERT(!E.apply_custom_value("select", "gamma"), "Invalid select option should be rejected.")
	TEST_ASSERT(E.apply_custom_value("list", "one, two, three"), "Comma-separated text should coerce to list.")
	TEST_ASSERT(length(E.test_list) == 3, "List field should contain three entries.")
	TEST_ASSERT(E.test_list[2] == "two", "List field should trim entries.")
	TEST_ASSERT(!E.apply_custom_value("missing", "x"), "Unknown custom field should be rejected.")

	var/datum/foundation_event/security_screening/SS = new /datum/foundation_event/security_screening
	var/list/scope_field = SS.get_custom_field_descriptor("screening_scope")
	var/list/anonymous_field = SS.get_custom_field_descriptor("anonymous")
	TEST_ASSERT(scope_field && scope_field["type"] == "select", "Security screening scope should be a select field.")
	TEST_ASSERT(anonymous_field && anonymous_field["type"] == "bool", "Security screening anonymous flag should be a bool field.")
	TEST_ASSERT(SS.apply_custom_value("screening_scope", "all"), "Security screening scope should accept all.")
	TEST_ASSERT(SS.screening_scope == "all", "Security screening scope should update.")
	TEST_ASSERT(!SS.apply_custom_value("screening_scope", "invalid"), "Security screening scope should reject invalid values.")
	TEST_ASSERT(SS.apply_custom_value("anonymous", "1"), "Security screening anonymous flag should accept 1.")
	TEST_ASSERT(SS.anonymous == TRUE, "Security screening anonymous flag should update.")

	var/datum/foundation_event/research_funding_grant/RF = new /datum/foundation_event/research_funding_grant
	var/list/grant_source_field = RF.get_custom_field_descriptor("grant_source")
	TEST_ASSERT(grant_source_field && grant_source_field["type"] == "string", "Grant source should be a string field.")
	TEST_ASSERT(RF.apply_custom_value("grant_source", "Unit Test Board"), "Grant source should accept text.")
	TEST_ASSERT(RF.grant_source == "Unit Test Board", "Grant source should update.")
	TEST_ASSERT(RF.apply_custom_value("grant_points", "150"), "Grant points should still accept numeric strings.")
	TEST_ASSERT(RF.grant_points == 150, "Grant points should update.")

	qdel(E)
	qdel(SS)
	qdel(RF)
	pass("Typed custom event fields coerce and validate values.")
	return 1

/datum/unit_test/scp_content_2343_2020
	name = "SCP-2343 deals/tricks and SCP-2020 narrative content"

/datum/unit_test/scp_content_2343_2020/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-2343/2020 test.")
	var/mob/living/carbon/human/scp343/scp2343/trickster = new /mob/living/carbon/human/scp343/scp2343(T)
	var/mob/living/carbon/human/target = new /mob/living/carbon/human(T)
	target.ckey = "ut_scp2343_target"
	var/victim_key = target.ckey
	trickster.active_deals[victim_key] = list("victim" = target, "type" = 1, "timer" = world.time + 60 SECONDS, "accepted" = FALSE)
	target.adjustBruteLoss(30)
	TEST_ASSERT(trickster.accept_deal(target), "SCP-2343 should accept a pending deal.")
	var/list/deal = trickster.active_deals[victim_key]
	TEST_ASSERT(deal && deal["accepted"] == TRUE, "SCP-2343 deal should be marked accepted.")
	trickster.ironic_backfires = 0
	trickster.trigger_deal_backfire(target, deal)
	TEST_ASSERT(trickster.ironic_backfires == 1, "SCP-2343 backfire should increment counter.")
	var/list/trickster_status = trickster.get_status_tab_items()
	TEST_ASSERT(islist(trickster_status) && length(trickster_status) > 0, "SCP-2343 status tab items missing.")

	var/mob/living/carbon/human/scp2020/artie = new /mob/living/carbon/human/scp2020(T)
	artie.update_narrative_phase()
	TEST_ASSERT(artie.narrative_phase, "SCP-2020 narrative phase should be set.")
	artie.narrative_cooldown = 0
	artie.give_dramatic_speech()
	TEST_ASSERT(artie.dramatic_speeches == 1, "SCP-2020 dramatic speech should increment counter.")
	artie.narrative_cooldown = 0
	artie.identify_cliche()
	TEST_ASSERT(artie.cliche_count >= 1, "SCP-2020 cliche identification should increment counter.")
	var/list/artie_status = artie.get_status_tab_items()
	TEST_ASSERT(islist(artie_status) && length(artie_status) > 0, "SCP-2020 status tab items missing.")

	qdel(artie)
	qdel(trickster)
	qdel(target)
	pass("SCP-2343 deals/tricks and SCP-2020 narrative content work.")
	return 1

/datum/unit_test/scp_content_1102_527_529
	name = "SCP-1102 depth/logging, SCP-527 aquatic, SCP-529 pet/feed content"

/datum/unit_test/scp_content_1102_527_529/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-1102/527/529 test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.ckey = "ut_scp_entity_target"

	var/obj/item/storage/briefcase/scp1102ru/portal_case = new /obj/item/storage/briefcase/scp1102ru(T)
	var/obj/structure/ladder/scp1102ladder/ladder = new /obj/structure/ladder/scp1102ladder(T)
	ladder.linked_case = portal_case
	TEST_ASSERT(ladder.get_linked_case() == portal_case, "SCP-1102 ladder should link to the briefcase.")
	TEST_ASSERT(ladder.getTargetLadder(H) == portal_case, "SCP-1102 ladder should target the briefcase.")
	portal_case.log_exploration(H, "unit_test")
	TEST_ASSERT(length(portal_case.exploration_log) >= 1, "SCP-1102 exploration log should record entries.")
	portal_case.apply_dimension_effect(H)
	TEST_ASSERT(portal_case.dimension_stability <= portal_case.max_dimension_stability, "SCP-1102 stability should remain bounded.")

	var/mob/living/carbon/human/scp527/fish = new /mob/living/carbon/human/scp527(T)
	var/comfort_before = fish.comfort
	fish.hear_say("Hello there", "says", null, "", 0, H)
	TEST_ASSERT(fish.conversations_held >= 1, "SCP-527 should count conversations.")
	TEST_ASSERT(fish.comfort >= min(100, comfort_before), "SCP-527 comfort should not decrease from conversation.")
	TEST_ASSERT(!scp527_is_water_turf(null), "Null turf should not be water.")
	fish.dive()
	fish.communicate_with_fish()
	var/list/fish_status = fish.get_status_tab_items()
	TEST_ASSERT(islist(fish_status) && length(fish_status) > 0, "SCP-527 status tab items missing.")

	var/mob/living/simple_animal/friendly/cat/fluff/scp529/cat = new /mob/living/simple_animal/friendly/cat/fluff/scp529(T)
	H.a_intent = I_HELP
	cat.attack_hand(H)
	TEST_ASSERT(cat.pets_received >= 1, "SCP-529 should count pets.")
	TEST_ASSERT(cat.happiness_level > 50, "SCP-529 petting should raise happiness.")
	var/obj/item/reagent_containers/food/snacks/cakeslice/apple/slice = new /obj/item/reagent_containers/food/snacks/cakeslice/apple(T)
	cat.attackby(slice, H)
	TEST_ASSERT(cat.food_given >= 1, "SCP-529 should count food.")
	TEST_ASSERT(QDELETED(slice), "SCP-529 should consume offered food.")
	var/list/cat_status = cat.get_status_tab_items()
	TEST_ASSERT(islist(cat_status) && length(cat_status) > 0, "SCP-529 status tab items missing.")

	qdel(cat)
	qdel(fish)
	qdel(ladder)
	qdel(portal_case)
	qdel(H)
	pass("SCP-1102 depth/logging, SCP-527 aquatic and SCP-529 pet/feed content work.")
	return 1

/datum/unit_test/scp294_custom_liquids
	name = "SCP-294 custom abstract liquids and cup effects"

/datum/unit_test/scp294_custom_liquids/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for SCP-294 test.")
	var/obj/machinery/scp294/dispenser = new /obj/machinery/scp294(T)
	TEST_ASSERT(length(dispenser.custom_effect_definitions) >= 3, "SCP-294 should initialize custom liquid definitions.")
	var/datum/scp294_custom_effect/music/music_effect = new /datum/scp294_custom_effect/music
	var/datum/scp294_custom_effect/purity/purity_effect = new /datum/scp294_custom_effect/purity
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	music_effect.apply_effect(H)
	TEST_ASSERT(H.has_movespeed_modifier(/datum/movespeed_modifier/scp294_music_buff), "Music liquid should apply its speed buff.")
	dispenser.dispense_custom_effect(H, purity_effect)
	var/obj/item/reagent_containers/food/drinks/sillycup/scp294cup/cup
	for(var/obj/item/reagent_containers/food/drinks/sillycup/scp294cup/candidate in T)
		cup = candidate
		break
	TEST_ASSERT(cup && cup.custom_effect == purity_effect, "SCP-294 should create a custom cup with the chosen effect.")
	if(cup)
		TEST_ASSERT(cup.reagents.total_volume > 0, "Custom SCP-294 cup should contain liquid.")
		cup.standard_feed_mob(H, H)
		TEST_ASSERT(cup.custom_effect_applied, "Drinking a custom SCP-294 cup should apply its effect once.")
		qdel(cup)
	qdel(H)
	qdel(dispenser)
	pass("SCP-294 custom liquids and cup effects work.")
	return 1

/datum/unit_test/scp_specimen_and_dclass_restraints
	name = "SCP specimen kit/vials and D-class escort restraints"

/datum/unit_test/scp_specimen_and_dclass_restraints/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for specimen/restraints test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.ckey = "ut_specimen_user"
	var/obj/item/scp_sample_vial/vial = new /obj/item/scp_sample_vial(T)
	vial.scp_designation = "294"
	vial.scp_class = "Euclid"
	vial.research_value = 25
	TEST_ASSERT(vial.analyze(H), "Specimen vial should analyze once.")
	TEST_ASSERT(vial.analyzed, "Specimen vial should be marked analyzed.")
	TEST_ASSERT(!vial.analyze(H), "Analyzed specimen vial should not analyze twice.")
	var/obj/item/scp_sample_kit/kit = new /obj/item/scp_sample_kit(T)
	kit.vials_remaining = 4
	var/obj/item/scp_sample_vial/unanalyzed = new /obj/item/scp_sample_vial(T)
	TEST_ASSERT(kit.attackby(unanalyzed, H, list()), "Kit should accept an unanalyzed vial back.")
	TEST_ASSERT(QDELETED(unanalyzed), "Returned vial should be consumed.")
	TEST_ASSERT(kit.vials_remaining == 5, "Returned vial should restore kit stock.")

	var/obj/item/storage/box/foundation_restraints/restraint_box = new /obj/item/storage/box/foundation_restraints(T)
	TEST_ASSERT(length(restraint_box.contents) == 4, "Restraint kit should contain four Foundation restraints.")

	var/mob/living/carbon/human/escort = new /mob/living/carbon/human(T)
	escort.ckey = "ut_dclass_escort"
	if(SSdclass && SSdclass.manager)
		SSdclass.manager.get_or_create_player(H.ckey, H)
		var/obj/item/handcuffs/foundation/cuffs = new /obj/item/handcuffs/foundation(T)
		H.equip_to_slot(cuffs, slot_handcuffed)
		dclass_on_handcuffed(H, escort)
		var/tracker_key = "[REF(H)]"
		var/datum/dclass_restraint_tracker/tracker = GLOB.dclass_restraint_trackers[tracker_key]
		TEST_ASSERT(tracker, "D-class escort tracker should be created.")
		if(tracker)
			TEST_ASSERT(tracker.escort == escort, "D-class tracker should hold the escort.")
			TEST_ASSERT(H.has_movespeed_modifier(/datum/movespeed_modifier/dclass_escorted), "Escorted D-class should get escort movespeed modifier.")
			tracker.on_escort_lost()
			TEST_ASSERT(!H.has_movespeed_modifier(/datum/movespeed_modifier/dclass_escorted), "Lost escort should remove movespeed modifier.")
			qdel(tracker)
		SSdclass.manager.dclass_players.Remove(H.ckey)

	qdel(restraint_box)
	qdel(kit)
	qdel(vial)
	qdel(escort)
	qdel(H)
	pass("Specimen vials/kits and D-class escort restraints work.")
	return 1

/datum/unit_test/scp914_recipe_expansion
	name = "SCP-914 recipe expansion: medical, light, armor and storage recipes"

/datum/unit_test/scp914_recipe_expansion/start_test()
	var/obj/item/reagent_containers/syringe/syringe = new
	var/obj/item/reagent_containers/pill/pill = new
	var/obj/item/device/flashlight/flashlight = new
	var/obj/item/clothing/head/helmet/helmet = new
	var/obj/item/clothing/suit/armor/vest/vest = new
	var/obj/item/storage/toolbox/toolbox = new
	var/datum/scp914_recipe/syringe_recipe = scp914_find_recipe(syringe)
	var/datum/scp914_recipe/pill_recipe = scp914_find_recipe(pill)
	var/datum/scp914_recipe/flashlight_recipe = scp914_find_recipe(flashlight)
	var/datum/scp914_recipe/helmet_recipe = scp914_find_recipe(helmet)
	var/datum/scp914_recipe/vest_recipe = scp914_find_recipe(vest)
	var/datum/scp914_recipe/toolbox_recipe = scp914_find_recipe(toolbox)
	TEST_ASSERT(syringe_recipe && syringe_recipe.get_output(MODE_FINE) == /obj/item/reagent_containers/pill, "Syringe should refine into a pill.")
	TEST_ASSERT(pill_recipe && pill_recipe.get_output(MODE_FINE) == /obj/item/reagent_containers/syringe, "Pill should refine into a syringe.")
	TEST_ASSERT(flashlight_recipe && flashlight_recipe.get_output(MODE_ROUGH) == /obj/item/stack/cable_coil, "Flashlight should refine into cable.")
	TEST_ASSERT(helmet_recipe && helmet_recipe.get_output(MODE_ROUGH) == /obj/item/stack/material/iron, "Helmet should refine into iron.")
	TEST_ASSERT(vest_recipe && vest_recipe.get_output(MODE_ROUGH) == /obj/item/stack/material/iron, "Vest should refine into iron.")
	TEST_ASSERT(toolbox_recipe && toolbox_recipe.get_output(MODE_ROUGH) == /obj/item/stack/material/iron, "Toolbox should refine into iron.")
	qdel(syringe)
	qdel(pill)
	qdel(flashlight)
	qdel(helmet)
	qdel(vest)
	qdel(toolbox)
	pass("SCP-914 expanded recipes resolve correctly.")
	return 1

/datum/unit_test/scp_objectives_and_zone_atmosphere
	name = "SCP possession objectives and zone lighting/ambient generator"

/datum/unit_test/scp_objectives_and_zone_atmosphere/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for objectives/zone atmosphere test.")
	var/mob/living/carbon/human/scp2020/artie = new /mob/living/carbon/human/scp2020(T)
	var/datum/scp_objective/O = assign_scp_objective(artie)
	TEST_ASSERT(O, "Assigning an SCP objective should create one.")
	TEST_ASSERT(scp_get_objective(artie.SCP) == O, "SCP objective lookup should find the assigned objective.")
	TEST_ASSERT(artie.SCP.research, "SCP-2020 should have a research datum.")
	if(O && artie.SCP.research)
		artie.SCP.research.containment_status = SCP_BREACHED
		O.progress = O.target - 10
		O.process_tick(10)
		TEST_ASSERT(O.completed, "Breach objective should complete after being uncontained for the target duration.")
		TEST_ASSERT(scp_get_objective(artie.SCP) == O, "Completed objective should remain visible until cleanup.")
		SSscp_objectives.active_objectives.Remove(O)
		qdel(O)
	TEST_ASSERT(!scp_get_objective(null), "Null SCP datum should have no objective.")
	TEST_ASSERT(artie.verbs.Find(/mob/proc/scp_objective_status), "SCP mobs should have the SCP Objective verb.")
	var/mob/living/carbon/human/non_scp = new /mob/living/carbon/human(T)
	TEST_ASSERT(!non_scp.verbs.Find(/mob/proc/scp_objective_status), "Non-SCP mobs should not have the SCP Objective verb.")
	QDEL_IN(non_scp, 1)

	var/datum/zone_lighting_controller/C = new /datum/zone_lighting_controller("testzone")
	TEST_ASSERT(C.get_default_color() == "#fffee0", "Unknown zone should use the default light color.")
	TEST_ASSERT(C.get_default_brightness() > 0, "Zone controller should define default brightness.")
	var/transition = C.transition_color("#000000", "#ffffff", 2)
	TEST_ASSERT(!isnull(transition), "Zone lighting color transition should return a color.")
	C.set_color("#ff0000", 0.4, 5)
	qdel(C)

	var/obj/machinery/ambient_generator/gen = new /obj/machinery/ambient_generator(T)
	gen.detect_zone_type()
	gen.stop_ambient()
	qdel(gen)
	TEST_ASSERT(SSzone_ambience && islist(SSzone_ambience.ambient_by_zone) && length(SSzone_ambience.ambient_by_zone) >= 5, "Zone ambience subsystem should define ambience for all facility zones.")
	TEST_ASSERT(GLOB.zone_ambience_sound_channel && GLOB.zone_ambience_sound_channel != GLOB.ambience_sound_channel, "Zone ambience should use its own sound channel.")
	TEST_ASSERT(GLOB.forced_ambience_sound_channel && GLOB.forced_ambience_sound_channel != GLOB.zone_ambience_sound_channel && GLOB.forced_ambience_sound_channel != GLOB.lobby_sound_channel, "Forced ambience should use its own sound channel.")
	var/area/site53/llcz/hallways/lower_hall = new /area/site53/llcz/hallways()
	TEST_ASSERT(!LAZYLEN(lower_hall.forced_ambience), "Lower LCZ hallways should not force a looping alarm.")
	qdel(lower_hall)
	SSzone_ambience.fire()
	conditional_restore_zone_lighting("testzone")

	QDEL_IN(artie, 1)
	pass("SCP possession objectives and zone lighting/ambient generator work.")
	return 1

/datum/mapPrefab/prefab_runtime_test
	stored_as_subtypes = TRUE

/datum/mapPrefab/prefab_runtime_test/tall
	name = "tall"
	prefabSizeX = 2
	prefabSizeY = 4

/datum/mapPrefab/prefab_runtime_test/short
	name = "short"
	prefabSizeX = 3
	prefabSizeY = 2

/datum/unit_test/observer_map_mapping_helpers_and_prefab_plan
	name = "Observer map, mapping helpers and prefab runtime plan"

/datum/unit_test/observer_map_mapping_helpers_and_prefab_plan/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for observer/mapping helper test.")

	var/obj/machinery/door/airlock/test_airlock = new /obj/machinery/door/airlock(T)
	new /obj/mapping_helper/airlock_bolter(T)
	TEST_ASSERT(test_airlock.locked, "Airlock bolter should lock the airlock.")
	new /obj/mapping_helper/access_spawn/security(T)
	TEST_ASSERT(ACCESS_SECURITY in test_airlock.req_access, "Access spawn should add security access to the airlock.")
	var/obj/machinery/camera/test_camera = new /obj/machinery/camera(T)
	new /obj/mapping_helper/disable_camera(T)
	TEST_ASSERT(test_camera.status == 0, "Disable camera helper should disable the camera.")
	new /obj/mapping_helper/glassware_spawn(T)
	var/obj/item/reagent_containers/glass/beaker/large/beaker = locate(/obj/item/reagent_containers/glass/beaker/large, T)
	TEST_ASSERT(beaker, "Glassware spawn should create a beaker.")
	new /obj/mapping_helper/firedoor_spawn(T)
	var/obj/machinery/door/firedoor/firedoor = locate(/obj/machinery/door/firedoor, T)
	TEST_ASSERT(firedoor, "Firedoor spawn should create a firedoor.")

	var/mob/observer/ghost/G = new /mob/observer/ghost(T)
	G.ckey = "ut_observer_map"
	var/datum/observer_minimap/map = new /datum/observer_minimap(G)
	var/list/map_data = map.tgui_data(G)
	TEST_ASSERT(islist(map_data), "Observer map tgui_data should return a list.")
	TEST_ASSERT(map_data["z"] >= 1, "Observer map should report a valid z level.")
	TEST_ASSERT(islist(map_data["levels"]), "Observer map should expose deck levels.")
	TEST_ASSERT(islist(map_data["markers"]), "Observer map should expose markers list.")
	qdel(map)
	qdel(G)

	var/datum/mapPrefab/tall = new /datum/mapPrefab
	tall.name = "tall"
	tall.prefabSizeX = 2
	tall.prefabSizeY = 4
	var/datum/mapPrefab/short = new /datum/mapPrefab
	short.name = "short"
	short.prefabSizeX = 3
	short.prefabSizeY = 2
	var/list/plan = prefab_runtime_plan(list(tall, short), 12, 10, 1, 1)
	TEST_ASSERT(length(plan) == 2, "Prefab runtime plan should place both prefabs.")
	if(length(plan) == 2)
		TEST_ASSERT(plan[1]["prefab"] == tall, "Prefab runtime plan should place taller prefabs first.")
		TEST_ASSERT(plan[1]["x"] == 1 && plan[1]["y"] == 1, "Tall prefab should start at the margin.")
		TEST_ASSERT(plan[2]["x"] == 4 && plan[2]["y"] == 1, "Short prefab should be placed after the tall prefab with gap.")
	var/list/wrapped = prefab_runtime_plan(list(tall, short), 6, 10, 1, 1)
	TEST_ASSERT(length(wrapped) == 2, "Narrow map should still fit both prefabs on separate rows.")
	if(length(wrapped) == 2)
		TEST_ASSERT(wrapped[2]["prefab"] == short && wrapped[2]["x"] == 1 && wrapped[2]["y"] == 6, "Short prefab should wrap to the next row with gap.")
	qdel(tall)
	qdel(short)

	if(firedoor)
		qdel(firedoor)
	if(beaker)
		qdel(beaker)
	qdel(test_camera)
	qdel(test_airlock)
	pass("Observer map, mapping helpers and prefab runtime plan work.")
	return 1

/datum/unit_test/power_lawrack_and_robot_systems
	name = "Power switchgear/stats, AI law rack and cyborg upgrade/docking systems"

/datum/unit_test/power_lawrack_and_robot_systems/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for power/law/robot test.")

	var/obj/machinery/power/switchgear/gear = new /obj/machinery/power/switchgear(T)
	TEST_ASSERT(gear.set_main_supply(FALSE), "Switchgear should accept main supply off.")
	TEST_ASSERT(!gear.mainsupply, "Switchgear main supply should be off.")
	TEST_ASSERT(gear.set_main_supply(TRUE), "Switchgear should accept main supply on.")
	TEST_ASSERT(gear.mainsupply, "Switchgear main supply should be on.")
	var/obj/machinery/power/reactor_stats/stats = new /obj/machinery/power/reactor_stats(T)
	var/list/sample = stats.sample_data()
	TEST_ASSERT(islist(sample) && ("connected" in sample), "Reactor stats should return a sample map.")
	var/obj/machinery/stats_meter/meter = new /obj/machinery/stats_meter(T)
	meter.get_sample()

	var/obj/machinery/lawrack/rack = new /obj/machinery/lawrack(T)
	var/obj/item/aiModule/asimov/module = new /obj/item/aiModule/asimov(T)
	TEST_ASSERT(rack.SetLaw(module, 1), "Law rack should accept an AI module.")
	TEST_ASSERT(rack.laws && length(rack.laws.inherent_laws) > 0, "Law rack should populate inherent laws from the module.")
	rack.cause_law_glitch("Glitch law", 1, TRUE)
	rack.UpdateLaws()
	TEST_ASSERT(rack.laws && rack.laws.inherent_laws[1] && rack.laws.inherent_laws[1].law == "Glitch law", "Law rack glitch should replace the first law.")
	TEST_ASSERT(rack.DeleteLaw(1), "Law rack should allow non-secured module removal.")
	TEST_ASSERT(!rack.law_circuits[1], "Law slot should be empty after removal.")

	var/mob/living/silicon/robot/R = new /mob/living/silicon/robot(T)
	TEST_ASSERT(R, "Failed to create test cyborg.")
	var/obj/item/borg/upgrade/speed/speed_upgrade = new
	var/speed_before = R.speed
	TEST_ASSERT(speed_upgrade.action(R), "Speed upgrade should apply to the cyborg.")
	TEST_ASSERT(R.speed < speed_before, "Speed upgrade should increase cyborg speed.")
	qdel(speed_upgrade)
	var/obj/item/borg/upgrade/recharge_pack/recharge_pack = new
	if(R.cell)
		R.cell.charge = 0
		TEST_ASSERT(recharge_pack.action(R), "Recharge pack should apply to the cyborg.")
		TEST_ASSERT(R.cell.charge > 0, "Recharge pack should restore cyborg cell charge.")
	qdel(recharge_pack)
	var/obj/machinery/recharge_station/robot_docking_station/dock = new /obj/machinery/recharge_station/robot_docking_station(T)
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	var/obj/item/borg/upgrade/mag_boot/boot = new(T)
	TEST_ASSERT(dock.attackby(boot, H, list()), "Docking station should accept an upgrade module.")
	TEST_ASSERT(length(dock.stored_upgrades) == 1, "Docking station should store the loaded upgrade.")
	var/obj/machinery/robot_module_rewriter/rewriter = new /obj/machinery/robot_module_rewriter(T)
	TEST_ASSERT(rewriter, "Module rewriter should initialize.")

	qdel(rewriter)
	qdel(dock)
	qdel(H)
	qdel(R)
	qdel(meter)
	qdel(stats)
	qdel(gear)
	qdel(rack)
	qdel(module)
	pass("Power switchgear/stats, AI law rack and cyborg upgrade/docking systems work.")
	return 1

/datum/unit_test/teleport_jammer_and_coords_rack
	name = "Teleportation jammer and telescience coordinates rack"

/datum/unit_test/teleport_jammer_and_coords_rack/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for telejam test.")
	var/turf/D = locate(T.x + 5, T.y, T.z)
	if(!istype(D))
		D = locate(T.x - 5, T.y, T.z)
	if(!istype(D))
		D = locate(T.x, T.y + 5, T.z)
	if(!istype(D))
		D = locate(T.x, T.y - 5, T.z)
	TEST_ASSERT(istype(D), "No far turf for telejam test.")

	var/obj/machinery/telejam/jammer = new /obj/machinery/telejam(T)
	TEST_ASSERT(jammer.cell, "Telejam should start with a power cell.")
	var/initial_charge = jammer.cell.charge
	TEST_ASSERT(jammer.turn_on(), "Telejam should turn on with a charged cell.")
	TEST_ASSERT(jammer.active, "Telejam should report active after turn_on.")
	TEST_ASSERT(jammer in GLOB.active_telejammers, "Active telejam should register globally.")
	jammer.Process()
	TEST_ASSERT(jammer.cell.charge < initial_charge, "Telejam should drain its cell while active.")

	var/obj/item/paper/item = new /obj/item/paper(T)
	TEST_ASSERT(!do_teleport(item, D), "Teleport should be blocked when origin is jammed.")
	TEST_ASSERT(get_turf(item) == T, "Jammed item should remain at origin.")

	var/obj/item/paper/item2 = new /obj/item/paper(D)
	TEST_ASSERT(!do_teleport(item2, T), "Teleport should be blocked when destination is jammed.")
	TEST_ASSERT(get_turf(item2) == D, "Item teleported into jammer field should stay put.")

	jammer.turn_off()
	TEST_ASSERT(!jammer.active, "Telejam should be inactive after turn_off.")
	TEST_ASSERT(!(jammer in GLOB.active_telejammers), "Inactive telejam should unregister.")
	var/obj/item/paper/item3 = new /obj/item/paper(T)
	TEST_ASSERT(do_teleport(item3, D), "Teleport should succeed once jammer is off.")
	TEST_ASSERT(get_turf(item3) == D, "Unjammed item should arrive at destination.")

	var/obj/machinery/coords_rack/rack = new /obj/machinery/coords_rack(T)
	var/datum/stored_coords/alpha = rack.add_destination("Alpha", 10, 20, 3)
	TEST_ASSERT(alpha && alpha.name == "Alpha" && alpha.x == 10 && alpha.y == 20 && alpha.z == 3, "Coords rack should store a destination.")
	var/datum/stored_coords/beta = rack.add_destination("Beta", 30, 40, 5)
	TEST_ASSERT(beta && length(rack.destinations) == 2, "Coords rack should store multiple destinations.")
	TEST_ASSERT(rack.remove_destination(alpha), "Coords rack should remove a destination.")
	TEST_ASSERT(length(rack.destinations) == 1 && (beta in rack.destinations), "Coords rack should retain other destinations.")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	var/datum/computer_file/program/telescience/program = new /datum/computer_file/program/telescience
	TEST_ASSERT(rack in program.find_racks(H), "Telescience program should find nearby coordinates racks.")
	TEST_ASSERT(program.load_destination_from_rack(beta, H), "Telescience program should load a rack destination.")
	TEST_ASSERT(program.has_dest && program.dest_x == 30 && program.dest_y == 40 && program.dest_z == 5, "Loaded destination coordinates should match the rack entry.")

	qdel(program)
	qdel(H)
	qdel(rack)
	qdel(item)
	qdel(item2)
	qdel(item3)
	qdel(jammer)
	pass("Teleportation jammer and telescience coordinates rack work.")
	return 1

/datum/unit_test/dclass_riot_system
	name = "D-Class riot negotiation, suppression, escalation and consequences"

/datum/unit_test/dclass_riot_system/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for D-class riot test.")
	if(SSdclass && !SSdclass.manager)
		SSdclass.manager = new /datum/dclass_manager
	TEST_ASSERT(SSdclass && SSdclass.manager, "D-class manager should be available for the riot test.")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.job = "Class D"
	H.ckey = "riottestckey"
	TEST_ASSERT(dclass_is_dclass_mob(H), "Class D job should be recognized as D-Class.")

	var/mob/living/carbon/human/H2 = new /mob/living/carbon/human(T)
	H2.job = "Class D"
	H2.ckey = "riottestckey2"

	var/mob/living/carbon/human/sec = new /mob/living/carbon/human(T)
	sec.job = "LCZ Guard"
	var/obj/item/card/id/sec_id = new /obj/item/card/id(sec)
	sec_id.access = list(ACCESS_SECURITY_LVL1)
	sec.wear_id = sec_id
	TEST_ASSERT(dclass_is_security_mob(sec), "LCZ Guard job should be recognized as security.")

	var/datum/dclass_riot/R = new
	SSdclass_riot.current_riot = R
	TEST_ASSERT(R.start_riot(FALSE), "Riot should start on an idle subsystem.")
	TEST_ASSERT(R.riot_active && R.stage == DCLASS_RIOT_STAGE_UNREST, "Riot should start at unrest stage.")
	TEST_ASSERT(length(R.demands) >= 2 && length(R.demands) <= 3, "Riot should pick 2-3 demands.")
	TEST_ASSERT(R.dclass_join(H), "D-Class should be able to join the riot.")
	TEST_ASSERT((H in R.rioting_dclass) && (H in R.willing_dclass), "Joined D-Class should be tracked as rioting.")
	TEST_ASSERT(R.dclass_join(H2), "Second D-Class should be able to join the riot.")
	TEST_ASSERT(R.dclass_refuse(H2), "D-Class should be able to refuse the riot.")
	TEST_ASSERT(!(H2 in R.rioting_dclass) && (H2 in R.refused_dclass), "Refused D-Class should leave the rioting group.")
	R.collect_rioting_dclass()
	TEST_ASSERT(!(H2 in R.rioting_dclass), "Refused D-Class should not be re-added while refused.")
	TEST_ASSERT(H in R.rioting_dclass, "Rioting D-Class should remain after collection.")

	var/stage_before = R.stage
	TEST_ASSERT(R.escalate_riot(), "Riot should escalate.")
	TEST_ASSERT(R.stage == stage_before + 1, "Escalation should advance the stage.")
	R.timer_until_escalation = 1
	R.tick()
	TEST_ASSERT(R.stage == stage_before + 2, "Ticking past the escalation timer should escalate again.")
	TEST_ASSERT(H in R.rioting_dclass, "Rioter should still be tracked after escalation tick.")

	var/data_before = R.get_ui_data()
	TEST_ASSERT(data_before["riot_active"] && data_before["stage_name"] == R.get_stage_name(), "Riot UI data should reflect active stage.")

	TEST_ASSERT(R.suppress_riot(100), "Suppression should end the riot.")
	TEST_ASSERT(!R.riot_active, "Riot should be inactive after suppression.")
	var/datum/dclass_player/DP = SSdclass?.manager?.dclass_players["riottestckey"]
	TEST_ASSERT(DP, "Suppressed rioter should have a D-class record created (ckey=[H.ckey], records=[(SSdclass && SSdclass.manager) ? length(SSdclass.manager.dclass_players) : -1]).")
	TEST_ASSERT(DP && DP.strikes == 1, "Suppressed rioter should receive a strike.")
	TEST_ASSERT(DP && DP.faction == DCLASS_FACTION_REBELS, "Suppressed rioter should be marked as a rebel.")

	DP.trust_points = 50
	DP.faction = DCLASS_FACTION_NONE
	var/datum/dclass_riot/R2 = new
	SSdclass_riot.current_riot = R2
	TEST_ASSERT(R2.start_riot(FALSE), "Second riot should start.")
	TEST_ASSERT(R2.dclass_join(H), "Rioter should join the second riot.")
	TEST_ASSERT(!R2.attempt_negotiation(H), "Non-security mob should not be allowed to negotiate.")
	TEST_ASSERT(R2.attempt_negotiation(sec), "Security should be able to begin negotiation.")
	TEST_ASSERT(R2.negotiator == sec, "Negotiator should be recorded.")
	TEST_ASSERT(R2.progress_negotiation(50), "Negotiation progress should apply.")
	TEST_ASSERT(R2.riot_active && R2.negotiation_progress == 50, "Partial negotiation should keep the riot active.")
	TEST_ASSERT(R2.progress_negotiation(60), "Completing negotiation should resolve the riot.")
	TEST_ASSERT(!R2.riot_active, "Negotiated riot should end.")
	TEST_ASSERT(DP.trust_points == 55, "Peacefully resolved riot should restore some trust.")

	DP.trust_points = 50
	var/datum/dclass_riot/R3 = new
	SSdclass_riot.current_riot = R3
	TEST_ASSERT(R3.start_riot(FALSE), "Third riot should start.")
	TEST_ASSERT(R3.dclass_join(H), "Rioter should join the third riot.")
	R3.demands = list("Better food rations", "Access to medical care")
	var/demand_one = R3.demands[1]
	var/demand_two = R3.demands[2]
	TEST_ASSERT(R3.meet_demand(demand_one), "Meeting a valid demand should succeed.")
	TEST_ASSERT(R3.riot_active && (demand_one in R3.met_demands), "Meeting one demand should keep the riot active.")
	TEST_ASSERT(!R3.meet_demand(demand_one), "Meeting the same demand twice should fail.")
	TEST_ASSERT(R3.meet_demand(demand_two), "Meeting the final demand should resolve the riot.")
	TEST_ASSERT(!R3.riot_active, "Riot should end once all demands are met.")
	TEST_ASSERT(DP.trust_points == 60, "Partially winning rioters should gain greater trust.")

	var/obj/machinery/computer/dclass_riot_console/console = new /obj/machinery/computer/dclass_riot_console(T)
	var/datum/dclass_riot/R4 = new
	SSdclass_riot.current_riot = R4
	TEST_ASSERT(R4.start_riot(FALSE), "Fourth riot should start for console test.")
	var/list/console_data = console.tgui_data(sec)
	TEST_ASSERT(console_data["has_access"], "Security ID should have console access.")
	TEST_ASSERT(console_data["riot_active"], "Console should report the active riot.")
	TEST_ASSERT(console_data["can_manage"], "Console should allow management for security.")
	TEST_ASSERT(!console.allowed(H), "D-class should not have console access.")
	R4.end_riot(FALSE, "test_cleanup")

	SSdclass.manager.dclass_players -= "riottestckey"
	qdel(console)
	qdel(sec)
	qdel(H2)
	qdel(H)
	pass("D-Class riot negotiation, suppression, escalation and consequences work.")
	return 1

/datum/unit_test/story_arcs_and_journals
	name = "Narrative story arcs, hooks and journals"

/datum/unit_test/story_arcs_and_journals/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for story arc test.")
	if(SSstory_arcs && !SSstory_arcs.manager)
		SSstory_arcs.manager = new /datum/story_arc_manager
	TEST_ASSERT(SSstory_arcs && SSstory_arcs.manager, "Story arc manager should be available.")
	var/datum/story_arc_manager/M = SSstory_arcs.manager
	var/list/created = list()

	var/datum/story_arc/breach_arc = M.create_arc(STORY_ARC_BREACH, "999")
	TEST_ASSERT(breach_arc, "Story arc manager should create a breach arc.")
	if(breach_arc)
		created += breach_arc.arc_id
		TEST_ASSERT(breach_arc.arc_type == STORY_ARC_BREACH && breach_arc.stage == STORY_BREACH_DETECTED, "Breach arc should start at detected stage.")
		TEST_ASSERT(M.find_arc_by_scp("999", STORY_ARC_BREACH) == breach_arc, "Arc lookup by SCP should find the arc.")
		TEST_ASSERT(length(M.find_arc_by_type(STORY_ARC_BREACH)) >= 1, "Arc lookup by type should find the arc.")
		TEST_ASSERT(breach_arc.advance_stage(STORY_BREACH_RESPONSE), "Breach arc should advance.")
		TEST_ASSERT(breach_arc.stage == STORY_BREACH_RESPONSE, "Breach arc stage should update.")
		TEST_ASSERT(breach_arc.complete(STORY_BREACH_RECONTAINED), "Breach arc should complete.")
		TEST_ASSERT(breach_arc.completed && breach_arc.outcome == STORY_BREACH_RECONTAINED, "Completed arc should record outcome.")
		TEST_ASSERT((!(breach_arc.arc_id in M.active_arcs)) && (breach_arc.arc_id in M.completed_arcs), "Completed arc should move to completed list.")
		TEST_ASSERT(!breach_arc.complete("again"), "Already completed arc should not complete twice.")

	var/datum/story_arc/riot_arc = M.create_arc(STORY_ARC_RIOT, "Class D")
	TEST_ASSERT(riot_arc && riot_arc.stage == STORY_RIOT_UNREST, "Riot arc should start at unrest.")
	if(riot_arc)
		created += riot_arc.arc_id
		TEST_ASSERT(riot_arc.advance_stage(STORY_RIOT_PROTEST), "Riot arc should advance to protest.")
		TEST_ASSERT(riot_arc.complete("suppressed"), "Riot arc should complete.")

	var/datum/story_arc/hooked = hook_story_arc_breach("998", null)
	TEST_ASSERT(hooked && hooked.arc_type == STORY_ARC_BREACH, "Breach hook should create an arc.")
	if(hooked)
		created += hooked.arc_id
		TEST_ASSERT(hook_story_arc_breach("998", null) == hooked, "Breach hook should not duplicate an active arc for the same SCP.")
	hook_story_arc_recontained("998")
	TEST_ASSERT(hooked && hooked.completed && hooked.outcome == STORY_BREACH_RECONTAINED, "Recontainment hook should complete the breach arc.")

	var/datum/story_arc/b1 = hook_story_arc_breach("997", null)
	var/datum/story_arc/b2 = hook_story_arc_breach("996", null)
	var/datum/story_arc/b3 = hook_story_arc_breach("995", null)
	TEST_ASSERT(b1 && b2 && b3, "Breach hooks should create arcs.")
	TEST_ASSERT(b3 && b3.arc_type == STORY_ARC_CASCADE, "Third concurrent breach should create a cascade arc.")
	if(b1)
		created += b1.arc_id
	if(b2)
		created += b2.arc_id
	if(b3)
		created += b3.arc_id
	hook_story_arc_recontained("997")
	hook_story_arc_recontained("996")
	hook_story_arc_recontained("995")

	var/datum/story_arc/goi_arc = hook_story_arc_goi_raid()
	TEST_ASSERT(goi_arc && goi_arc.arc_type == STORY_ARC_GOI_RAID, "GOI hook should create a raid arc.")
	if(goi_arc)
		created += goi_arc.arc_id
		goi_arc.complete("repelled")
	var/datum/story_arc/outbreak_arc = hook_story_arc_outbreak()
	TEST_ASSERT(outbreak_arc && outbreak_arc.arc_type == STORY_ARC_OUTBREAK, "Outbreak hook should create an outbreak arc.")
	if(outbreak_arc)
		created += outbreak_arc.arc_id
		outbreak_arc.complete("contained")

	var/datum/story_arc/corruption_arc = hook_story_arc_corruption("memetic")
	TEST_ASSERT(corruption_arc && corruption_arc.arc_type == STORY_ARC_CORRUPTION, "Corruption hook should create a corruption arc.")
	if(corruption_arc)
		created += corruption_arc.arc_id
		corruption_arc.complete("resisted")
	var/datum/story_arc/takeover_arc = hook_story_arc_takeover("079")
	TEST_ASSERT(takeover_arc && takeover_arc.arc_type == STORY_ARC_TAKEOVER, "Takeover hook should create a takeover arc.")
	if(takeover_arc)
		created += takeover_arc.arc_id
		takeover_arc.complete("purged")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.ckey = "storytestckey"
	H.name = "Test Author"
	H.job = "Researcher"
	TEST_ASSERT(M.write_journal(H, "First entry"), "Journal should accept a valid entry.")
	TEST_ASSERT(!M.write_journal(H, "Second entry"), "Journal cooldown should reject an immediate second entry.")
	TEST_ASSERT(length(M.get_journal_for("storytestckey")) >= 1, "Journal lookup should return the written entry.")
	TEST_ASSERT(!M.write_journal(null, "No author"), "Journal should reject a null author.")
	TEST_ASSERT(!M.write_journal(H, ""), "Journal should reject an empty entry.")
	M.journal_cooldowns["storytestckey"] = world.time - STORY_JOURNAL_COOLDOWN - 1
	TEST_ASSERT(M.write_journal(H, "Second entry"), "Journal should accept an entry after the cooldown.")

	var/list/summary = M.get_round_summary()
	TEST_ASSERT(islist(summary) && summary["total_arcs"] >= 1 && islist(summary["arcs"]), "Round summary should expose arc data.")
	var/list/chronicle_lines = M.get_chronicle_lines()
	TEST_ASSERT(islist(chronicle_lines) && length(chronicle_lines) > 0, "Chronicle lines should be generated.")

	for(var/arc_id in created)
		M.active_arcs -= arc_id
		M.completed_arcs -= arc_id
	M.journal_entries = list()
	M.journal_cooldowns -= "storytestckey"
	qdel(H)
	pass("Narrative story arcs, hooks and journals work.")
	return 1

/datum/unit_test/crew_apparition_system
	name = "Crew apparition hallucinations"

/datum/unit_test/crew_apparition_system/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for apparition test.")
	var/mob/living/carbon/human/victim = new /mob/living/carbon/human(T)
	victim.ckey = "apparitionvictim"
	victim.name = "Test Victim"
	var/mob/living/carbon/human/source = new /mob/living/carbon/human(T)
	source.ckey = "apparitionsource"
	source.name = "Test Source"
	TEST_ASSERT(crew_apparition_human_eligible(victim, source, 15), "Nearby human should be eligible as apparition source.")
	TEST_ASSERT(!crew_apparition_human_eligible(victim, victim, 15), "Victim should not be eligible against themselves.")
	source.stat = DEAD
	TEST_ASSERT(!crew_apparition_human_eligible(victim, source, 15), "Dead human should not be eligible as apparition source.")
	source.stat = CONSCIOUS
	source.invisibility = 101
	TEST_ASSERT(!crew_apparition_human_eligible(victim, source, 15), "Invisible human should not be eligible as apparition source.")
	source.invisibility = 0
	var/mob/picked = crew_apparition_pick_human(victim, 1)
	TEST_ASSERT(picked && crew_apparition_human_eligible(victim, picked, 1), "Apparition source picker should select an eligible human.")

	var/turf/spawn_turf = crew_apparition_pick_turf(victim, "watcher")
	TEST_ASSERT(spawn_turf && !spawn_turf.density, "Apparition turf picker should return a passable turf.")

	var/obj/crew_apparition_actor/A = spawn_crew_apparition(victim, "watcher", 5 SECONDS, 1)
	TEST_ASSERT(A, "Watcher apparition should spawn.")
	if(A)
		TEST_ASSERT(A.viewer == victim, "Apparition should track its viewer.")
		TEST_ASSERT(A.appearance_source && crew_apparition_human_eligible(victim, A.appearance_source, 15), "Apparition should copy an eligible human's appearance.")
		TEST_ASSERT(A.is_active() && A.remaining_ttl() > 0, "Apparition should start active with a TTL.")
		TEST_ASSERT(A.appearance_source && A.name == A.appearance_source.name, "Apparition should copy the source's name.")
		TEST_ASSERT(A.say_phrase("Hello?"), "Apparition should be able to speak to its viewer.")
		TEST_ASSERT(A.dissolve(), "Apparition should dissolve on demand.")
		TEST_ASSERT(QDELETED(A), "Dissolved apparition should be deleted.")

	var/obj/crew_apparition_actor/walker = spawn_crew_apparition(victim, "walker", 5 SECONDS, 1)
	TEST_ASSERT(walker, "Walker apparition should spawn.")
	if(walker)
		walker.dissolve()
		TEST_ASSERT(QDELETED(walker), "Walker apparition should dissolve.")
	var/obj/crew_apparition_actor/chatter = spawn_crew_apparition(victim, "chatter", 5 SECONDS, 1)
	TEST_ASSERT(chatter, "Chatter apparition should spawn.")
	if(chatter)
		chatter.dissolve()
		TEST_ASSERT(QDELETED(chatter), "Chatter apparition should dissolve.")

	var/obj/crew_apparition_actor/expired = spawn_crew_apparition(victim, "watcher", 5 SECONDS, 1)
	TEST_ASSERT(expired, "Expiry test apparition should spawn.")
	if(expired)
		expired.expiry_time = world.time - 1
		TEST_ASSERT(!expired.is_active(), "Apparition past its expiry should be inactive.")
		TEST_ASSERT(expired.remaining_ttl() == 0, "Expired apparition should report zero remaining TTL.")
		expired.dissolve()

	TEST_ASSERT(!spawn_crew_apparition(null), "Apparition spawn should reject a null victim.")

	qdel(source)
	qdel(victim)
	pass("Crew apparition hallucinations work.")
	return 1

/datum/unit_test/mtf_tactical_squad
	name = "MTF tactical squad state, formations, directives and leader orders"

/datum/unit_test/mtf_tactical_squad/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for MTF tactical test.")
	if(!GLOB.ert)
		GLOB.ert = new /datum/antagonist/ert
	TEST_ASSERT(GLOB.ert, "ERT singleton should be available.")
	if(!GLOB.ert)
		return 0
	if(GLOB.ert.squad)
		GLOB.ert.squad.clear_squad()
		GLOB.ert.squad = null

	var/datum/mtf_task_force/mtf = GLOB.mtf_task_forces[/datum/mtf_task_force/epsilon_11]
	TEST_ASSERT(mtf, "Epsilon-11 task force should be registered.")
	var/datum/mtf_squad/S = reset_mtf_squad(mtf, "Unit test dispatch")
	TEST_ASSERT(S && GLOB.ert.squad == S, "reset_mtf_squad should register the squad on GLOB.ert.")
	if(!S)
		return 0
	TEST_ASSERT(S.task_force == mtf, "Squad should store the dispatched task force.")
	TEST_ASSERT(S.status == MTF_SQUAD_STATUS_STAGING, "New squad should begin in staging status.")
	TEST_ASSERT(S.reason == "Unit test dispatch", "Squad should store the dispatch reason.")

	var/mob/living/carbon/human/leader = new /mob/living/carbon/human(T)
	leader.ckey = "mtftestleader"
	leader.name = "MTF Leader"
	leader.real_name = "MTF Leader"
	leader.mind_initialize()
	var/datum/mind/leader_mind = leader.mind
	leader_mind.key = leader.ckey

	var/mob/living/carbon/human/member = new /mob/living/carbon/human(T)
	member.ckey = "mtftestmember"
	member.name = "MTF Member"
	member.real_name = "MTF Member"
	member.mind_initialize()
	var/datum/mind/member_mind = member.mind
	member_mind.key = member.ckey

	TEST_ASSERT(S.add_member(leader_mind, TRUE), "Squad leader should be added.")
	TEST_ASSERT(S.leader == leader_mind, "Added leader should become squad leader.")
	TEST_ASSERT(S.status == MTF_SQUAD_STATUS_ACTIVE && S.deployed_time > 0, "Adding the first member should deploy the squad.")
	TEST_ASSERT(length(S.members) == 1, "Squad should track the leader as a member.")
	TEST_ASSERT(leader.verbs.Find(/mob/living/carbon/human/proc/mtf_squad_status), "Squad member should receive the status verb.")
	TEST_ASSERT(leader.verbs.Find(/mob/living/carbon/human/proc/mtf_squad_set_formation), "Squad leader should receive the formation verb.")
	TEST_ASSERT(leader.verbs.Find(/mob/living/carbon/human/proc/mtf_squad_set_objective), "Squad leader should receive the objective verb.")
	TEST_ASSERT(leader.verbs.Find(/mob/living/carbon/human/proc/mtf_squad_set_protocol), "Squad leader should receive the protocol verb.")
	TEST_ASSERT(S.add_member(member_mind, FALSE), "Second member should be added.")
	TEST_ASSERT(!S.add_member(member_mind, FALSE), "Duplicate member should be rejected.")
	TEST_ASSERT(length(S.members) == 2, "Squad should track both members.")
	TEST_ASSERT(mtf_squad_for_member(leader) == S, "Leader should resolve their active squad.")
	TEST_ASSERT(mtf_squad_for_leader(leader) == S, "Leader should resolve leader-only verbs.")
	TEST_ASSERT(!mtf_squad_for_leader(member), "Non-leader should not resolve leader-only verbs.")

	var/list/leader_offset = S.get_formation_offset(leader_mind)
	var/list/member_offset = S.get_formation_offset(member_mind)
	TEST_ASSERT(leader_offset[1] == 0 && leader_offset[2] == 0, "Leader should occupy formation origin.")
	TEST_ASSERT(member_offset[1] == 1 && member_offset[2] == 1, "Second member should occupy the wedge slot offset.")
	var/turf/member_turf = S.get_formation_turf(member_mind)
	TEST_ASSERT(istype(member_turf, /turf) && get_dist(T, member_turf) <= 2, "Formation turf should resolve near the leader.")
	TEST_ASSERT(S.set_formation("column"), "Formation should update.")
	member_offset = S.get_formation_offset(member_mind)
	TEST_ASSERT(member_offset[1] == 0 && member_offset[2] == 1, "Column formation should place the second member north of the leader.")
	TEST_ASSERT(!S.set_formation("invalid_formation"), "Invalid formation should be rejected.")
	TEST_ASSERT(S.set_objective("recontain", "173"), "Objective should update with a target SCP.")
	TEST_ASSERT(S.objective == "recontain" && S.target_scp == "173", "Objective and target SCP should be stored.")
	TEST_ASSERT(!S.set_objective("invalid_objective"), "Invalid objective should be rejected.")
	TEST_ASSERT(S.set_engagement_protocol("nonlethal"), "Engagement protocol should update.")
	TEST_ASSERT(!S.set_engagement_protocol("invalid_protocol"), "Invalid engagement protocol should be rejected.")
	TEST_ASSERT(S.set_required_gear(list(/obj/item/card/id)), "Required gear should update.")
	TEST_ASSERT(length(S.required_gear) == 1, "Required gear list should store entries.")
	var/list/squad_ui = S.get_ui_data()
	TEST_ASSERT(islist(squad_ui) && islist(squad_ui["members"]) && length(squad_ui["members"]) == 2, "Squad UI data should include members.")
	TEST_ASSERT(islist(squad_ui["required_gear"]) && length(squad_ui["required_gear"]) == 1, "Squad UI data should include required gear.")
	TEST_ASSERT(findtext(S.get_status_text(), "173"), "Squad status text should include the target SCP.")
	TEST_ASSERT(S.notify_engage(), "Engage notification should succeed.")
	TEST_ASSERT(S.status == MTF_SQUAD_STATUS_ENGAGED && S.engaged_time > 0, "Engage notification should update status and time.")
	TEST_ASSERT(S.notify_extract(), "Extract notification should succeed.")
	TEST_ASSERT(S.status == MTF_SQUAD_STATUS_EXTRACTED && S.extracted_time > 0, "Extract notification should update status and time.")

	TEST_ASSERT(S.remove_member(leader_mind), "Leader should be removable.")
	TEST_ASSERT(S.leader == member_mind, "Removing the leader should promote the next member.")
	TEST_ASSERT(!leader.verbs.Find(/mob/living/carbon/human/proc/mtf_squad_set_formation), "Removed leader should lose leader verbs.")
	TEST_ASSERT(!mtf_squad_for_member(leader), "Removed leader should no longer resolve the squad.")

	TEST_ASSERT(S.clear_squad(), "Clearing the squad should succeed.")
	TEST_ASSERT(length(S.members) == 0 && !S.leader, "Clearing the squad should empty members and leader.")
	GLOB.ert.squad = null
	qdel(leader)
	qdel(member)
	qdel(leader_mind)
	qdel(member_mind)
	pass("MTF tactical squad state, formations, directives and leader orders work.")
	return 1

/datum/unit_test/rotating_alarm_visual_isolation
	name = "Rotating alarms own independent spin effects and update visuals"

/datum/unit_test/rotating_alarm_visual_isolation/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for rotating alarm test.")
	var/obj/machinery/rotating_alarm/security_alarm/A = new /obj/machinery/rotating_alarm/security_alarm(T)
	var/obj/machinery/rotating_alarm/security_alarm/B = new /obj/machinery/rotating_alarm/security_alarm(T)
	A.set_alert("code red", "on", COLOR_RED)
	B.set_alert("code red", "on", COLOR_RED)
	TEST_ASSERT(A.on && B.on, "Alarms should turn on for an active alert.")
	TEST_ASSERT(A.icon_state == "code red" && B.icon_state == "code red", "Alarms should adopt the alert icon state.")
	TEST_ASSERT(A.alarm_light_color == COLOR_RED && B.alarm_light_color == COLOR_RED, "Alarms should adopt the alert color.")
	TEST_ASSERT(A.spin_effect && B.spin_effect, "Active alarms should have a spin effect.")
	TEST_ASSERT(A.spin_effect != B.spin_effect, "Each alarm should own an independent spin effect.")
	TEST_ASSERT(A.vis_contents.Find(A.spin_effect) && B.vis_contents.Find(B.spin_effect), "Each alarm should display its own spin effect.")
	TEST_ASSERT(!A.vis_contents.Find(B.spin_effect) && !B.vis_contents.Find(A.spin_effect), "Alarms should not share spin effects.")
	A.set_alert("code green", "off", COLOR_GREEN)
	B.set_alert("code green", "off", COLOR_GREEN)
	TEST_ASSERT(!A.on && !B.on, "Alarms should turn off for an inactive alert.")
	TEST_ASSERT(!A.vis_contents.Find(A.spin_effect) && !B.vis_contents.Find(B.spin_effect), "Inactive alarms should hide spin effects.")
	TEST_ASSERT(A.alarm_light_color == COLOR_GREEN && B.alarm_light_color == COLOR_GREEN, "Alarms should adopt the inactive alert color.")
	var/obj/spinning_light/effectA = A.spin_effect
	qdel(A)
	TEST_ASSERT(QDELETED(effectA), "Destroying an alarm should delete its owned spin effect.")
	qdel(B)
	pass("Rotating alarms own independent spin effects and update visuals.")
	return 1

/datum/unit_test/zone_lighting_security_levels
	name = "Zone lighting responds to security code changes"

/datum/unit_test/zone_lighting_security_levels/start_test()
	var/decl/security_state/state = scp_get_security_state()
	TEST_ASSERT(state, "Security state should be available.")
	if(!state)
		return 0
	var/decl/security_level/green = decls_repository.get_decl(/decl/security_level/code_green)
	var/decl/security_level/yellow = decls_repository.get_decl(/decl/security_level/code_yellow)
	var/decl/security_level/red = decls_repository.get_decl(/decl/security_level/code_red)
	TEST_ASSERT(green && yellow && red, "Security levels should be available.")
	if(!green || !yellow || !red)
		return 0
	if(!GLOB.zone_lighting_controllers || !length(GLOB.zone_lighting_controllers))
		init_zone_lighting_controllers()
	var/datum/zone_lighting_controller/C = get_zone_lighting_controller(SCP_ZONE_HCZ)
	TEST_ASSERT(C, "HCZ zone lighting controller should exist.")
	if(!C)
		return 0
	TEST_ASSERT(SSzone_lighting && SSzone_lighting.security_signal_source == state, "Zone lighting subsystem should listen to the security state signal.")
	var/area/medical_area
	var/area/cafeteria_area
	for(var/area/A in world)
		if(!medical_area && istype(A, /area/site53/medical/infirmary))
			medical_area = A
		if(!cafeteria_area && istype(A, /area/site53/lowertrams/restaurantkitchenarea))
			cafeteria_area = A
		if(medical_area && cafeteria_area)
			break
	TEST_ASSERT(medical_area && scp_zone_lighting_bucket(medical_area) == "facility", "Medical areas should use the facility lighting bucket.")
	TEST_ASSERT(cafeteria_area && scp_zone_lighting_bucket(cafeteria_area) == "facility", "Cafeteria/lowertrams areas should use the facility lighting bucket.")
	var/datum/zone_lighting_controller/facility = get_zone_lighting_controller("facility")
	TEST_ASSERT(facility, "Facility lighting controller should exist.")
	if(!facility)
		return 0
	C.breach_mode = FALSE
	C.current_color = C.get_default_color()
	C.current_brightness = C.get_default_brightness()
	C.current_range = C.get_default_range()
	C.target_color = C.current_color
	C.target_brightness = C.current_brightness
	C.target_range = C.current_range
	facility.breach_mode = FALSE
	facility.current_color = facility.get_default_color()
	facility.current_brightness = facility.get_default_brightness()
	facility.current_range = facility.get_default_range()
	facility.target_color = facility.current_color
	facility.target_brightness = facility.current_brightness
	facility.target_range = facility.current_range
	var/list/green_profile = C.get_security_light_profile(SEC_LEVEL_GREEN)
	var/list/yellow_profile = C.get_security_light_profile(SEC_LEVEL_YELLOW)
	var/list/blue_profile = C.get_security_light_profile(SEC_LEVEL_BLUE)
	var/list/red_profile = C.get_security_light_profile(SEC_LEVEL_RED)
	TEST_ASSERT(yellow_profile["brightness"] < green_profile["brightness"], "Yellow alert should dim zone brightness.")
	TEST_ASSERT(blue_profile["brightness"] < green_profile["brightness"], "Blue alert should dim zone brightness.")
	TEST_ASSERT(red_profile["color"] == "#8b0000", "Red alert should use emergency red zone lighting.")
	if(state.current_security_level != green)
		state.set_security_level(green, TRUE)
	state.set_security_level(red, TRUE)
	TEST_ASSERT(C.target_color == "#8b0000" && C.target_brightness <= 0.35, "Red alert signal should apply emergency zone lighting.")
	TEST_ASSERT(C.current_color == "#8b0000" && C.current_brightness <= 0.35, "Red alert lighting should apply immediately without waiting for a processing tick.")
	TEST_ASSERT(facility.target_color == "#8b0000" && facility.target_brightness <= 0.35, "Red alert signal should apply emergency lighting to unzoned facility areas.")
	state.set_security_level(yellow, TRUE)
	TEST_ASSERT(C.target_color == C.get_default_color() && C.target_brightness < C.get_default_brightness(), "Yellow alert signal should dim zone lighting.")
	TEST_ASSERT(facility.target_color == facility.get_default_color() && facility.target_brightness < facility.get_default_brightness(), "Yellow alert signal should dim unzoned facility lighting.")
	state.set_security_level(green, TRUE)
	TEST_ASSERT(C.target_color == C.get_default_color() && C.target_brightness == C.get_default_brightness(), "Green alert signal should restore default zone lighting.")
	TEST_ASSERT(facility.target_color == facility.get_default_color() && facility.target_brightness == facility.get_default_brightness(), "Green alert signal should restore default unzoned facility lighting.")
	C.breach_mode = TRUE
	C.target_color = "#8b0000"
	C.target_brightness = 0.35
	TEST_ASSERT(!C.apply_security_level(SEC_LEVEL_GREEN), "Active breach sequence should ignore security lighting overrides.")
	TEST_ASSERT(C.target_color == "#8b0000", "Active breach sequence should retain its target color.")
	C.breach_mode = FALSE
	C.apply_security_level(SEC_LEVEL_GREEN)
	state.set_security_level(green, TRUE)
	pass("Zone lighting responds to security code changes.")
	return 1

/datum/unit_test/scp_medical_triage
	name = "SCP medical triage, quarantine and psychology workflows"

/datum/unit_test/scp_medical_triage/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for medical triage test.")
	var/datum/controller/subsystem/scp_triage/TR = SSscp_triage
	TEST_ASSERT(TR, "Medical triage subsystem missing.")
	if(!TR)
		return 0
	TR.reset_round_state()
	var/mob/living/carbon/human/doctor = new /mob/living/carbon/human(T)
	doctor.ckey = "uttriagedoc"
	doctor.real_name = "Dr Triage"
	doctor.name = "Dr Triage"
	var/mob/living/carbon/human/patient = new /mob/living/carbon/human(T)
	patient.ckey = "uttriagepat"
	patient.real_name = "Patient One"
	patient.name = "Patient One"
	patient.adjustBruteLoss(40)
	var/case_id = TR.report_patient(patient, "physical_trauma", 4, "Unit test", doctor)
	TEST_ASSERT(case_id, "Reporting a patient should create a triage case.")
	TEST_ASSERT(length(TR.triage_queue) == 1, "Reported patient should enter the triage queue.")
	TEST_ASSERT(TR.report_patient(patient, "physical_trauma", 4, "Unit test", doctor) == case_id, "Duplicate patient report should return the existing case.")
	TEST_ASSERT(length(TR.triage_queue) == 1, "Duplicate report should not queue the patient twice.")
	TEST_ASSERT(TR.triage_patient(case_id, 4, doctor), "Triage should move the patient to active cases.")
	TEST_ASSERT(length(TR.active_cases) == 1 && TR.total_patients_triaged == 1, "Triage should increment active and total counters.")
	TEST_ASSERT(TR.diagnose_patient(case_id, "Blunt trauma", "standard", doctor), "Diagnosis should set the treatment plan.")
	var/brute_before = patient.getBruteLoss()
	TEST_ASSERT(TR.treat_patient(case_id, doctor), "Treatment should complete the case.")
	TEST_ASSERT(patient.getBruteLoss() < brute_before, "Standard treatment should reduce brute damage.")
	TEST_ASSERT(length(TR.treatment_log) == 1 && !length(TR.active_cases), "Completed case should move to the treatment log.")
	var/list/stats = TR.get_doctor_stats(doctor.ckey)
	TEST_ASSERT(stats && stats["total_treated"] == 1, "Treating a case should update doctor statistics.")
	TEST_ASSERT(TR.total_research_contributions > 0, "Treating a patient should contribute medical research.")

	var/mob/living/carbon/human/patient2 = new /mob/living/carbon/human(T)
	patient2.ckey = "uttriagepat2"
	patient2.real_name = "Patient Two"
	patient2.name = "Patient Two"
	patient2.adjustToxLoss(30)
	var/case2 = TR.report_patient(patient2, "toxin_exposure", 3, "Unit test", doctor)
	TEST_ASSERT(case2 && TR.triage_patient(case2, 3, doctor), "Second patient should report and triage.")
	TEST_ASSERT(TR.diagnose_patient(case2, "Toxin exposure", "decontamination", doctor), "Decontamination diagnosis should be accepted.")
	var/tox_before = patient2.getToxLoss()
	TEST_ASSERT(TR.perform_decontamination(case2, doctor), "Decontamination procedure should run.")
	TEST_ASSERT(patient2.getToxLoss() < tox_before, "Decontamination should reduce toxin damage.")
	TEST_ASSERT(TR.treat_patient(case2, doctor), "Decontamination case should complete.")
	TEST_ASSERT(TR.total_decontaminations == 1, "Decontamination counter should increment.")

	var/case3 = TR.report_patient(patient2, "quarantine_risk", 3, "Unit test", doctor)
	TEST_ASSERT(case3 && case3 != case2, "New report should create a new case after the prior case completed.")
	TEST_ASSERT(TR.triage_patient(case3, 3, doctor), "Quarantine patient should triage.")
	TEST_ASSERT(TR.diagnose_patient(case3, "Observation", "quarantine", doctor), "Quarantine diagnosis should be accepted.")
	TEST_ASSERT(TR.quarantine_patient(case3, 60, doctor), "Quarantine action should move the patient to quarantine.")
	TEST_ASSERT(length(TR.quarantine_list) == 1 && TR.total_quarantines == 1, "Quarantine list and counter should update.")
	TEST_ASSERT(TR.release_from_quarantine(case3, doctor), "Releasing from quarantine should complete the case.")
	TEST_ASSERT(!length(TR.quarantine_list) && length(TR.treatment_log) >= 3, "Released case should leave quarantine and enter the log.")

	if(patient.sanity)
		patient.sanity.sanity_level = 40
	var/eval_id = TR.start_evaluation(patient, doctor, "Routine")
	TEST_ASSERT(eval_id && TR.pending_evals == 1, "Starting a psychological evaluation should queue it.")
	var/record_id = TR.record_exposure(patient, "SCP-096", "memetic", "Auditory distress")
	TEST_ASSERT(record_id, "Recording an SCP exposure should create a record.")
	TEST_ASSERT(TR.complete_evaluation(eval_id, "Moderate distress", "Counseling", "Class-B", doctor), "Completing an evaluation should succeed.")
	TEST_ASSERT(TR.completed_evals == 1 && TR.pending_evals == 0 && TR.amnestics_recommended == 1, "Evaluation completion counters should update.")
	var/list/eval_entry = null
	for(var/list/E in TR.evaluations)
		if(E["eval_id"] == eval_id)
			eval_entry = E
			break
	TEST_ASSERT(eval_entry && eval_entry["sanity_score"] == 40 && eval_entry["exposure_level"] > 0, "Evaluation should snapshot sanity and exposure state.")
	var/list/assessment = TR.assess_sanity(patient)
	TEST_ASSERT(assessment["exposure"] > 0, "Assessment should report untreated SCP exposure.")
	TEST_ASSERT(TR.treat_exposure(record_id, "Amnestics"), "Treating an exposure record should succeed.")
	TEST_ASSERT(!TR.treat_exposure(record_id, "Amnestics"), "Treated exposure records should not be treated twice.")
	if(patient.sanity)
		patient.sanity.sanity_level = 20
	var/sanity_before = patient.sanity ? patient.sanity.sanity_level : 0
	TEST_ASSERT(TR.conduct_counseling(patient, doctor), "Counseling should run.")
	TEST_ASSERT(!patient.sanity || patient.sanity.sanity_level > sanity_before, "Counseling should restore sanity.")
	TEST_ASSERT(TR.counseling_sessions == 1, "Counseling counter should increment.")

	TR.reset_round_state()
	TEST_ASSERT(!length(TR.triage_queue) && !length(TR.treatment_log) && TR.completed_evals == 0, "Reset should clear round triage state.")
	qdel(doctor)
	qdel(patient)
	qdel(patient2)
	pass("Medical triage, quarantine and psychology workflows validate.")
	return 1

/obj/item/mapping_helper_test_item
	name = "mapping helper test item"
	var/element_test_value

/datum/component/mapping_helper_test
	var/value

/datum/component/mapping_helper_test/Initialize(new_value)
	value = new_value

/datum/element/mapping_helper_test
	var/value

/datum/element/mapping_helper_test/Attach(datum/target, new_value)
	. = ..()
	if(. == ELEMENT_INCOMPATIBLE)
		return
	if(istype(target, /obj/item/mapping_helper_test_item))
		var/obj/item/mapping_helper_test_item/test_item = target
		test_item.element_test_value = new_value

/obj/mapping_helper/atom_injector/obj_flag/test
	target_type = /obj/item/mapping_helper_test_item
	inject_flags = OBJ_FLAG_CONDUCTIBLE

/obj/mapping_helper/atom_injector/component_injector/test
	target_type = /obj/item/mapping_helper_test_item
	component_type = /datum/component/mapping_helper_test
	component_args = list("injected")

/obj/mapping_helper/atom_injector/element_injector/test
	target_type = /obj/item/mapping_helper_test_item
	element_type = /datum/element/mapping_helper_test
	element_args = list("example")

/obj/mapping_helper/atom_injector/trait_injector/test
	target_type = /obj/item/mapping_helper_test_item
	trait_name = TRAIT_PACIFISM

/datum/unit_test/mapping_smart_cable_and_atom_injector
	name = "Mapping smart cables and atom injectors"

/datum/unit_test/mapping_smart_cable_and_atom_injector/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for mapping helper test.")
	var/turf/T2 = null
	var/direction_to_T2 = 0
	for(var/cardinal in GLOB.cardinal)
		var/turf/adjacent = get_step(T, cardinal)
		if(adjacent && adjacent.z == T.z)
			T2 = adjacent
			direction_to_T2 = cardinal
			break
	TEST_ASSERT(T2, "No adjacent turf for smart cable test.")

	SSatoms.map_loader_begin()
	var/obj/structure/cable/smart_cable/A = new /obj/structure/cable/smart_cable/color/yellow(T)
	var/obj/structure/cable/smart_cable/B = new /obj/structure/cable/smart_cable/color/yellow(T2)
	SSatoms.map_loader_stop()
	SSatoms.InitAtom(A, list(TRUE))
	SSatoms.created_atoms -= A
	SSatoms.InitAtom(B, list(TRUE))
	SSatoms.created_atoms -= B
	TEST_ASSERT(A.d1 == 0 && A.d2 == direction_to_T2, "Smart cable should create a knot toward its only neighbor.")
	TEST_ASSERT(B.d1 == 0 && B.d2 == turn(direction_to_T2, 180), "Adjacent smart cable should point back toward its neighbor.")
	TEST_ASSERT(A.powernet && A.powernet == B.powernet, "Adjacent smart cables should share a powernet.")
	qdel(A)
	qdel(B)

	SSatoms.map_loader_begin()
	var/obj/structure/cable/smart_cable/C = new /obj/structure/cable/smart_cable/color/yellow(T)
	var/obj/structure/cable/smart_cable/D = new /obj/structure/cable/smart_cable/color_connector/red(T2)
	SSatoms.map_loader_stop()
	SSatoms.InitAtom(C, list(TRUE))
	SSatoms.created_atoms -= C
	SSatoms.InitAtom(D, list(TRUE))
	SSatoms.created_atoms -= D
	TEST_ASSERT(C.d1 == 0 && C.d2 == direction_to_T2, "Color smart cable should connect to a differently colored connector.")
	TEST_ASSERT(D.d1 == 0 && D.d2 == turn(direction_to_T2, 180), "Color connector should connect to a differently colored smart cable.")
	qdel(C)
	qdel(D)

	var/obj/item/mapping_helper_test_item/target = new /obj/item/mapping_helper_test_item(T)
	new /obj/mapping_helper/atom_injector/obj_flag/test(T)
	TEST_ASSERT(target.obj_flags & OBJ_FLAG_CONDUCTIBLE, "Obj flag injector should set obj_flags.")
	new /obj/mapping_helper/atom_injector/component_injector/test(T)
	var/datum/component/mapping_helper_test/component = target.GetExactComponent(/datum/component/mapping_helper_test)
	TEST_ASSERT(component && component.value == "injected", "Component injector should add a configured component.")
	new /obj/mapping_helper/atom_injector/element_injector/test(T)
	TEST_ASSERT(target.element_test_value == "example", "Element injector should attach a configured element.")
	new /obj/mapping_helper/atom_injector/trait_injector/test(T)
	TEST_ASSERT(HAS_TRAIT_FROM(target, TRAIT_PACIFISM, "mapping-helper"), "Trait injector should add the configured trait from the mapping helper source.")
	qdel(target)

	pass("Mapping smart cables and atom injectors validate.")
	return 1

/obj/mapping_helper/airlock/cyclelink_helper_multi/test
	cycle_id = "TEST_CYCLE"

/obj/mapping_helper/button/test
	id = "TEST_BUTTON_ID"

/obj/mapping_helper/button_control/airlock/open/test
	master_tag = "TEST_AIRLOCK_CONTROL_ID"

/obj/mapping_helper/airlock/external/test
	master_tag = "TEST_EXTERNAL_AIRLOCK"

/obj/mapping_helper/airlock_cycler/test
	cycle_id = "TEST_RING"

/obj/mapping_helper/large_tank/test
	master_tag = "TEST_LARGE_TANK"

/obj/mapping_helper/mining_conveyor/test
	master_tag = "TEST_CONVEYOR"

/obj/mapping_helper/access_spawn/test
	access_list = list(ACCESS_SECURITY)
	one_of_access = list(ACCESS_MEDICAL, ACCESS_SCIENCE_LVL1)

/obj/mapping_helper/access_spawn/test_clear
	clear_access = TRUE

/datum/unit_test/mapping_helpers_integration
	name = "Mapping helpers integration"

/datum/unit_test/mapping_helpers_integration/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for mapping helper test.")
	var/turf/T2 = null
	for(var/cardinal in GLOB.cardinal)
		var/turf/adjacent = get_step(T, cardinal)
		if(adjacent && adjacent.z == T.z)
			T2 = adjacent
			break
	TEST_ASSERT(T2, "No adjacent turf for mapping helper test.")

	var/obj/machinery/door/airlock/door = new /obj/machinery/door/airlock(T)
	var/obj/machinery/door/airlock/door2 = new /obj/machinery/door/airlock(T2)
	var/area/our_area = get_area(T)
	var/initial_lightswitch = our_area.lightswitch
	if(isnull(initial_lightswitch))
		initial_lightswitch = TRUE

	new /obj/mapping_helper/airlock/locked(T)
	TEST_ASSERT(door.locked, "Airlock lock helper should lock the airlock.")
	door.locked = FALSE
	door.update_icon()
	new /obj/mapping_helper/airlock/autoname(T)
	TEST_ASSERT(door.name == our_area.name, "Airlock autoname helper should name the airlock after its area.")
	new /obj/mapping_helper/airlock/cutaiwire(T)
	TEST_ASSERT(door.wires && door.wires.is_cut(WIRE_AI_CONTROL), "Airlock cut-ai-wire helper should cut the AI control wire.")
	door2.closeOtherId = "TEST_CYCLE"
	new /obj/mapping_helper/airlock/cyclelink_helper_multi/test(T)
	TEST_ASSERT(door.closeOtherId == door2.closeOtherId, "Cyclelink multi helper should set closeOtherId.")
	TEST_ASSERT(door.closeOther == door2, "Cyclelink multi helper should link the other airlock.")
	new /obj/mapping_helper/paint_wall/medical(T)
	TEST_ASSERT(door.door_color == COLOR_PALE_BLUE_GRAY && door.stripe_color == COLOR_WHITE, "Paint wall helper should paint airlocks.")
	new /obj/mapping_helper/access_spawn/forensics(T)
	TEST_ASSERT(ACCESS_FORENSICS_LOCKERS in door.req_access, "Access spawn helper should add forensics access.")
	var/obj/mapping_helper/windoor/windoor_helper = new /obj/mapping_helper/windoor(T)
	TEST_ASSERT(!windoor_helper || QDELETED(windoor_helper), "Windoor helper should remove itself after running.")
	new /obj/mapping_helper/lightsout(T)
	TEST_ASSERT(!our_area.lightswitch, "Lights-out helper should disable the area lightswitch.")
	our_area.set_lightswitch(initial_lightswitch)

	door.closeOtherId = null
	door.closeOther = null
	door2.closeOtherId = null
	door2.closeOther = null
	new /obj/mapping_helper/button/test(T)
	TEST_ASSERT(door.id_tag == "TEST_BUTTON_ID", "Button helper should set id_tag on target machinery.")
	qdel(door)
	qdel(door2)

	door = new /obj/machinery/door/airlock(T)
	door2 = new /obj/machinery/door/airlock(T2)
	new /obj/mapping_helper/airlock_cycler/test(T)
	new /obj/mapping_helper/airlock_cycler/test(T2)
	TEST_ASSERT(door.closeOtherId == "TEST_RING" && door2.closeOtherId == "TEST_RING", "Airlock cycler should set closeOtherId on both airlocks.")
	TEST_ASSERT(door.closeOther == door2 && door2.closeOther == door, "Airlock cycler should link both airlocks.")

	new /obj/mapping_helper/access_spawn/test(T)
	TEST_ASSERT(ACCESS_SECURITY in door.req_access, "Access spawn helper should add required access.")
	var/found_or = FALSE
	for(var/entry in door.req_access)
		if(islist(entry) && (ACCESS_MEDICAL in entry) && (ACCESS_SCIENCE_LVL1 in entry))
			found_or = TRUE
	TEST_ASSERT(found_or, "Access spawn helper should add nested OR access requirements.")
	new /obj/mapping_helper/access_spawn/test_clear(T)
	TEST_ASSERT(!length(door.req_access), "Access spawn helper should clear access with clear_access.")

	new /obj/mapping_helper/paint_wall/fill/red(T)
	TEST_ASSERT(door.door_color == COLOR_RED_GRAY, "Airlock fill paint helper should paint the airlock fill color.")
	new /obj/mapping_helper/paint_wall/stripe/gold(T)
	TEST_ASSERT(door.stripe_color == COLOR_GOLD, "Airlock stripe paint helper should paint the airlock stripe color.")

	var/obj/machinery/button/alternate/door/control_button = new /obj/machinery/button/alternate/door(T)
	new /obj/mapping_helper/button_control/airlock/open/test(T)
	TEST_ASSERT(control_button.id_tag == "TEST_AIRLOCK_CONTROL_ID", "Button control helper should set the button tag.")
	TEST_ASSERT(door.id_tag == "TEST_AIRLOCK_CONTROL_ID", "Button control helper should set the airlock tag.")
	qdel(control_button)

	var/obj/effect/map_effect/perma_light/light = new /obj/effect/map_effect/perma_light(T)
	TEST_ASSERT(light.light_outer_range == 3 && light.light_max_bright == 1, "Perma light should configure lighting.")
	var/obj/mapping_helper/mark_good/marker = new /obj/mapping_helper/mark_good(T)
	TEST_ASSERT(!marker || QDELETED(marker), "Mark helper should remove itself after running.")
	qdel(light)
	qdel(door)
	qdel(door2)

	door = new /obj/machinery/door/airlock(T)
	var/obj/machinery/airlock_sensor/sensor = new /obj/machinery/airlock_sensor(T)
	new /obj/mapping_helper/airlock_role/interior(T)
	new /obj/mapping_helper/airlock/external/test(T)
	var/found_external = FALSE
	for(var/entry in door.req_access)
		if(entry == ACCESS_EXTERNAL_AIRLOCKS || (islist(entry) && (ACCESS_EXTERNAL_AIRLOCKS in entry)))
			found_external = TRUE
	TEST_ASSERT(found_external, "External airlock helper should apply external airlock access.")
	TEST_ASSERT(door.id_tag == "TEST_EXTERNAL_AIRLOCK_door_interior", "External airlock helper should apply the interior role to the door tag.")
	TEST_ASSERT(sensor.id_tag == "TEST_EXTERNAL_AIRLOCK_sensor_interior", "External airlock helper should apply the interior role to the sensor tag.")
	TEST_ASSERT(sensor.master_tag == "TEST_EXTERNAL_AIRLOCK", "External airlock helper should configure the sensor master tag.")
	qdel(door)
	qdel(sensor)

	var/obj/machinery/conveyor/conveyor = new /obj/machinery/conveyor(T2)
	var/obj/machinery/conveyor_switch/conveyor_switch = new /obj/machinery/conveyor_switch(T2)
	new /obj/mapping_helper/mining_conveyor/test(T2)
	TEST_ASSERT(conveyor.id == "TEST_CONVEYOR", "Mining conveyor helper should set conveyor id.")
	TEST_ASSERT(conveyor_switch.id == "TEST_CONVEYOR", "Mining conveyor helper should set switch id.")
	TEST_ASSERT(conveyor in conveyor_switch.conveyors, "Mining conveyor helper should link the switch to the conveyor.")
	qdel(conveyor)
	qdel(conveyor_switch)

	var/obj/machinery/computer/air_control/control = new /obj/machinery/computer/air_control(T2)
	var/obj/machinery/air_sensor/tank_sensor = new /obj/machinery/air_sensor(T2)
	new /obj/mapping_helper/large_tank/test(T2)
	TEST_ASSERT(control.sensor_tag == "TEST_LARGE_TANK_sensor", "Large tank helper should set the sensor tag.")
	TEST_ASSERT(control.input_tag == "TEST_LARGE_TANK_sensor_injector", "Large tank helper should set the injector tag.")
	TEST_ASSERT(control.output_tag == "TEST_LARGE_TANK_sensor_pump", "Large tank helper should set the pump tag.")
	TEST_ASSERT(tank_sensor.id_tag == "TEST_LARGE_TANK_sensor", "Large tank helper should tag the air sensor.")
	qdel(control)
	qdel(tank_sensor)

	new /obj/mapping_helper/landing_zone_border(T2)
	TEST_ASSERT(GLOB.landing_zone_borders[T2], "Landing zone border helper should register its turf.")
	TEST_ASSERT(check_collision(get_area(T2), list(T2)), "Landing zone border turf should count as a collision.")
	GLOB.landing_zone_borders -= T2

	pass("Mapping helpers validate.")
	return 1

/datum/unit_test/particle_fx_holder_and_hooks
	name = "Particle FX holder API and hooks"

/datum/unit_test/particle_fx_holder_and_hooks/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for particle FX test.")
	var/particles/embers = new /particles/fx/embers
	var/obj/item/target = new /obj/item(T)
	var/obj/effect/particle_holder/holder = target.update_particles(embers, "test_embers")
	TEST_ASSERT(holder, "update_particles should create a particle holder.")
	TEST_ASSERT(holder.parent == target, "Particle holder should reference its parent.")
	TEST_ASSERT(holder in target.vis_contents, "Particle holder should be attached to parent vis_contents.")
	TEST_ASSERT(target.get_particles("test_embers") == embers, "get_particles should return the particles datum.")
	var/particles/steam = new /particles/fx/steam_leak
	var/obj/effect/particle_holder/again = target.update_particles(steam, "test_embers")
	TEST_ASSERT(again == holder, "update_particles should reuse the existing holder for a key.")
	TEST_ASSERT(target.get_particles("test_embers") == steam && holder.particles == steam, "update_particles should replace the particles instance.")
	target.clear_specific_particles("test_embers")
	TEST_ASSERT(QDELETED(holder), "clear_specific_particles should delete the holder.")
	TEST_ASSERT(!target.get_particle_holder("test_embers"), "Cleared particle key should be removed.")
	TEST_ASSERT(!(holder in target.vis_contents), "Destroyed holder should detach from vis_contents.")
	var/obj/effect/particle_holder/burst = particle_burst(target, /particles/fx/spark, 1 SECOND)
	TEST_ASSERT(burst && burst.parent == target, "particle_burst should create an attached temporary holder.")
	TEST_ASSERT(burst in target.vis_contents, "particle_burst holder should be visible in parent vis_contents.")
	qdel(burst)
	var/obj/effect/temp_visual/shockwave/wave = new /obj/effect/temp_visual/shockwave(T, 2)
	TEST_ASSERT(wave.duration == 10, "Shockwave should scale its duration with radius.")
	qdel(wave)
	var/obj/item/weldingtool/welder = new /obj/item/weldingtool(T)
	welder.setWelding(TRUE)
	TEST_ASSERT(welder.get_particle_holder("welding"), "Welding tool should attach welding particles when turned on.")
	welder.setWelding(FALSE)
	TEST_ASSERT(!welder.get_particle_holder("welding"), "Welding tool should clear welding particles when turned off.")
	qdel(welder)
	var/obj/machinery/atmospherics/pipe/simple/pipe = new /obj/machinery/atmospherics/pipe/simple(T)
	pipe.set_leaking(TRUE)
	TEST_ASSERT(pipe.get_particle_holder("steam_leak"), "Leaking pipes should attach steam particles.")
	pipe.set_leaking(FALSE)
	TEST_ASSERT(!pipe.get_particle_holder("steam_leak"), "Repaired pipes should clear steam particles.")
	qdel(pipe)
	var/obj/effect/fake_fire/fire = new /obj/effect/fake_fire(T)
	TEST_ASSERT(fire.get_particle_holder("fire_embers") && fire.get_particle_holder("fire_smoke"), "Fake fire should attach embers and smoke particles.")
	qdel(fire)
	qdel(target)
	pass("Particle holder API, bursts and hooks validate.")
	return 1

/datum/unit_test/spooky_and_ecto
	name = "FOUNDATION: spooky area levels, spook components, ghost abilities and ecto sniffer"

/datum/unit_test/spooky_and_ecto/proc/make_test_ghost(turf/T, test_ckey)
	var/mob/observer/ghost/G = new /mob/observer/ghost(T)
	G.forceMove(T)
	G.ckey = test_ckey
	return G

/datum/unit_test/spooky_and_ecto/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for spooky system test.")
	var/area/A = get_area(T)
	TEST_ASSERT(A, "No area for spooky system test.")
	var/old_spook = A.spook_level

	// Area spook level adjustment and string helpers.
	A.adjust_spook_level(-A.spook_level)
	TEST_ASSERT_EQUAL(A.spook_level, 0, "Resetting spook_level should clear it.")
	TEST_ASSERT_EQUAL(A.get_spook_level_string(), "calm", "Zero spook level should be calm.")
	A.adjust_spook_level(5)
	TEST_ASSERT_EQUAL(A.spook_level, 5, "adjust_spook_level should add to spook_level.")
	TEST_ASSERT_EQUAL(A.get_spook_level_string(), "unsettling", "Low spook level should be unsettling.")
	A.adjust_spook_level(5)
	TEST_ASSERT_EQUAL(A.get_spook_level_string(), "elevated", "Weak spook threshold should be elevated.")
	A.adjust_spook_level(20)
	TEST_ASSERT_EQUAL(A.get_spook_level_string(), "severe", "Medium spook threshold should be severe.")
	A.adjust_spook_level(40)
	TEST_ASSERT_EQUAL(A.get_spook_level_string(), "catastrophic", "Destructive spook threshold should be catastrophic.")
	A.adjust_spook_level(-70)
	TEST_ASSERT_EQUAL(A.spook_level, 0, "adjust_spook_level should subtract from spook_level.")

	// Spook factor component attach, duplicate inheritance and deletion.
	var/obj/item/paper/spook_paper = new /obj/item/paper(T)
	var/datum/component/spook_factor/factor = spook_paper.AddComponent(/datum/component/spook_factor, 4)
	TEST_ASSERT(istype(factor, /datum/component/spook_factor), "spook_factor component should attach to a movable.")
	TEST_ASSERT_EQUAL(A.spook_level, 4, "spook_factor should raise its area spook level.")
	var/datum/component/spook_factor/factor_again = spook_paper.AddComponent(/datum/component/spook_factor, 7)
	TEST_ASSERT(factor_again == factor, "Duplicate spook_factor should reuse the existing component.")
	TEST_ASSERT_EQUAL(A.spook_level, 7, "Duplicate spook_factor should update its contribution.")
	qdel(spook_paper)
	TEST_ASSERT_EQUAL(A.spook_level, 0, "Deleting a spook_factor parent should remove its contribution.")

	// Ghost abilities via existing spooky helpers/verbs without a client.
	var/mob/observer/ghost/G = make_test_ghost(T, "ut_spooky_ability_ghost")
	TEST_ASSERT(G.spooky_ready("ut_test"), "Fresh spooky cooldown key should be ready.")
	G.spooky_use("ut_test", 10 SECONDS)
	TEST_ASSERT(!G.spooky_ready("ut_test"), "spooky_use should block immediate reuse.")
	G.spooky_cooldowns["ut_test"] = 0
	TEST_ASSERT(G.spooky_ready("ut_test"), "Expired spooky cooldown should be ready again.")

	TEST_ASSERT(G.spooky_activate_ghost_light(), "Ghastly Light should activate.")
	TEST_ASSERT_EQUAL(G.light_color, "#7bfc6a", "Ghastly Light should color the ghost's light.")
	TEST_ASSERT(G.light_outer_range > 0, "Ghastly Light should enable ghost lighting.")
	TEST_ASSERT(G.spooky_cooldowns["ghost_light"] > world.time, "Ghastly Light should start its cooldown.")
	G.spooky_disable_light()
	TEST_ASSERT_EQUAL(G.light_outer_range, 0, "Ghastly Light cleanup should turn the light off.")

	var/obj/structure/window/basic/resonance_window = new /obj/structure/window/basic(T)
	TEST_ASSERT(G.spooky_resonance_target(resonance_window), "Resonance should shatter a normal window.")
	TEST_ASSERT(QDELETED(resonance_window), "Resonanced window should be destroyed.")
	TEST_ASSERT(G.spooky_cooldowns["resonance"] > world.time, "Resonance should start its cooldown.")
	G.spooky_cooldowns["resonance"] = 0
	var/obj/structure/table/glass/test_glass_table = new /obj/structure/table/glass(T)
	TEST_ASSERT(G.spooky_resonance_target(test_glass_table), "Resonance should shatter a glass table.")
	TEST_ASSERT(QDELETED(test_glass_table), "Resonanced glass table should be destroyed.")
	G.spooky_cooldowns["resonance"] = 0
	var/obj/structure/window/reinforced/reinforced_window = new /obj/structure/window/reinforced(T)
	TEST_ASSERT(!G.spooky_resonance_target(reinforced_window), "Resonance should reject reinforced windows.")
	TEST_ASSERT(!QDELETED(reinforced_window), "Reinforced window should survive Resonance.")
	qdel(reinforced_window)
	qdel(G)

	// Ecto sniffer wires, ghost activation and positronic role request path.
	var/obj/machinery/ecto_sniffer/sniffer = new /obj/machinery/ecto_sniffer(T)
	sniffer.stat &= ~(NOPOWER | BROKEN)
	sniffer.on = TRUE
	TEST_ASSERT(istype(sniffer.wires, /datum/wires/ecto_sniffer), "Ecto sniffer should initialize Foundation wires.")
	var/datum/wires/ecto_sniffer/ecto_wires = sniffer.wires
	ecto_wires.cut(WIRE_ECTO_SNIFFER_ACTIVATE)
	TEST_ASSERT(!sniffer.sensor_enabled, "Cutting the activation wire should disable the ecto sensor.")
	ecto_wires.cut(WIRE_ECTO_SNIFFER_ACTIVATE)
	TEST_ASSERT(sniffer.sensor_enabled, "Mending the activation wire should re-enable the ecto sensor.")
	TEST_ASSERT("server-on" in icon_states('icons/obj/machines/research.dmi'), "Ecto sniffer icon state should exist.")

	var/mob/observer/ghost/ecto_ghost = make_test_ghost(T, "utectoghost")
	sniffer.attack_ghost(ecto_ghost)
	TEST_ASSERT("utectoghost" in sniffer.ectoplasmic_residues, "Ghost activation should leave ectoplasmic residue.")
	var/obj/item/organ/internal/posibrain/ecto_brain = null
	for(var/obj/item/organ/internal/posibrain/candidate in T)
		if(candidate.brainmob && candidate.brainmob.ckey == "utectoghost")
			ecto_brain = candidate
			break
	TEST_ASSERT(istype(ecto_brain, /obj/item/organ/internal/posibrain), "Ecto sniffer should create a positronic brain shell.")
	TEST_ASSERT(istype(ecto_brain.brainmob, /mob/living/silicon/sil_brainmob), "Positronic shell should contain a real Foundation sil_brainmob.")
	TEST_ASSERT_EQUAL(ecto_brain.brainmob.ckey, "utectoghost", "Activating ghost should enter the positronic personality role.")
	TEST_ASSERT(istype(get_ghost_trap("ecto-sniffer positronic personality"), /datum/ghosttrap/ecto_positronic), "Ecto positronic ghost trap should be registered.")
	sniffer.clear_residue("utectoghost")
	TEST_ASSERT(!("utectoghost" in sniffer.ectoplasmic_residues), "Residue should clear via clear_residue.")
	if(ecto_brain && !QDELETED(ecto_brain))
		if(ecto_brain.brainmob)
			ecto_brain.brainmob.key = null
		qdel(ecto_brain)
	qdel(ecto_ghost)
	qdel(sniffer)

	A.adjust_spook_level(old_spook - A.spook_level)
	pass("Area spook levels, spook factor, ghost abilities and ecto sniffer role request work.")
	return 1


/*
 * Unit test
 */

/datum/unit_test/paperwork_and_library
	name = "Paperwork and library content"

/datum/unit_test/paperwork_and_library/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf available for paperwork/library test.")

	var/obj/item/papercutter/cutter = new /obj/item/papercutter(T)
	TEST_ASSERT(cutter.storedcutter, "Paper cutter did not initialize with a cutter blade.")
	var/obj/item/paper/cut_sheet = new /obj/item/paper(T)
	cutter.attackby(cut_sheet, null)
	TEST_ASSERT(cutter.storedpaper == cut_sheet, "Paper was not stored in the paper cutter.")
	var/slips_before = 0
	for(var/obj/item/paperslip/existing_slip in T)
		slips_before++
	cutter.attack_hand(null)
	var/slips_after = 0
	for(var/obj/item/paperslip/new_slip in T)
		slips_after++
	TEST_ASSERT(isnull(cutter.storedpaper), "Paper cutter did not clear stored paper after cutting.")
	TEST_ASSERT(slips_after >= slips_before + 2, "Paper cutter did not produce two paper slips.")

	var/obj/item/paper/plane_paper = new /obj/item/paper(T)
	var/obj/item/paperplane/plane = plane_paper.make_plane(null, null, /obj/item/paperplane)
	TEST_ASSERT(istype(plane, /obj/item/paperplane), "Paper did not fold into a paper plane.")
	TEST_ASSERT(plane.internalPaper == plane_paper, "Paper plane did not retain its internal paper.")
	TEST_ASSERT(plane_paper.loc == plane, "Internal paper was not moved into the paper plane.")

	var/obj/machinery/ticket_machine/ticket_machine = new /obj/machinery/ticket_machine(T)
	var/obj/machinery/button/ticket_machine/ticket_button = new /obj/machinery/button/ticket_machine(T)
	TEST_ASSERT(ticket_machine.id_tag == ticket_button.id_tag, "Ticket button and machine default id_tags do not match.")
	TEST_ASSERT(ticket_button.get_linked_machine() == ticket_machine, "Ticket button did not link to the ticket machine.")
	var/obj/item/ticket_machine_ticket/ticket = ticket_machine.dispense_ticket(null)
	TEST_ASSERT(istype(ticket, /obj/item/ticket_machine_ticket), "Ticket machine did not dispense a ticket.")
	TEST_ASSERT(ticket_machine.ticket_number == 1, "Ticket machine did not increment its dispensed ticket number.")
	ticket_button.activate(null)
	TEST_ASSERT(ticket_machine.current_number == 1, "Ticket button did not increment the current ticket number.")

	var/obj/item/barcodescanner/scanner = new /obj/item/barcodescanner(T)
	TEST_ASSERT(scanner.mode == 0, "Barcode scanner did not start in mode 0.")
	scanner.attack_self(null)
	TEST_ASSERT(scanner.mode == 1, "Barcode scanner attack_self did not cycle its mode.")
	var/obj/machinery/libraryscanner/library_scanner = new /obj/machinery/libraryscanner(T)
	scanner.resolve_attackby(library_scanner, null)
	TEST_ASSERT(scanner.computer_ref && scanner.computer_ref.resolve() == library_scanner, "Barcode scanner did not associate with a library scanner.")
	var/obj/item/book/test_book = new /obj/item/book(T)
	test_book.title = "Test Book"
	test_book.author = "Test Author"
	test_book.dat = "Test Content"
	scanner.mode = 3
	scanner.scan_book(test_book, null)
	TEST_ASSERT(scanner.book_data && scanner.book_data.title == "Test Book", "Barcode scanner did not buffer the scanned book.")
	TEST_ASSERT(library_scanner.inventory && length(library_scanner.inventory) >= 1, "Barcode scanner mode 3 did not add the book to general inventory.")

	var/obj/structure/bookcase/bookcase = new /obj/structure/bookcase(T)
	var/obj/item/book/book_to_shelve = new /obj/item/book(T)
	TEST_ASSERT(bookcase.shelve_book(book_to_shelve, null), "Bookcase refused to store a book.")
	TEST_ASSERT(book_to_shelve.loc == bookcase, "Book was not moved into the bookcase.")
	var/obj/item/book/book_retrieved = bookcase.retrieve_book(null, book_to_shelve)
	TEST_ASSERT(book_retrieved == book_to_shelve, "Bookcase did not retrieve the stored book.")
	TEST_ASSERT(book_to_shelve.loc != bookcase, "Retrieved book is still inside the bookcase.")

	var/list/spawned_random_books = create_random_books(1, T)
	TEST_ASSERT(islist(spawned_random_books) && length(spawned_random_books) >= 1, "Random book creation did not spawn a book.")

	var/obj/item/paper/fluff/sop/sop = new /obj/item/paper/fluff/sop(T)
	TEST_ASSERT(length(sop.info) > 0, "Premade SOP paper was created without content.")
	var/obj/item/paper/employment_contract/contract = new /obj/item/paper/employment_contract(T, "Test Employee")
	TEST_ASSERT(contract.employee_name == "Test Employee", "Employment contract did not record the employee name.")
	TEST_ASSERT(findtext(contract.info, "Test Employee") != 0, "Employment contract content is missing the employee name.")
	var/obj/item/folder/documents/document_folder = new /obj/item/folder/documents(T)
	var/obj/item/documents/nanotrasen/found_docs = locate() in document_folder
	TEST_ASSERT(istype(found_docs), "Premade documents folder did not contain secret documents.")
	var/obj/item/folder/blue/blue_folder = new /obj/item/folder/blue(T)
	TEST_ASSERT(blue_folder.bg_color == "#355e9f", "Premade blue folder did not receive its background color.")

	pass("Paperwork and library ports passed all core behavior checks.")
	return 1

/datum/unit_test/qol_structures
	name = "QOL structures (mirror, dresser, spirit board)"

/datum/unit_test/qol_structures/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf available for QOL structures test.")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	TEST_ASSERT(istype(H) && H.species, "Failed to create a human for structure tests.")
	if(H.gender != MALE)
		H.change_gender(MALE)

	// Mirror creation, grooming, reset, breaking and repair.
	var/obj/structure/mirror/mirror = new /obj/structure/mirror(T)
	TEST_ASSERT(istype(mirror), "Mirror did not create.")
	TEST_ASSERT_EQUAL(mirror.get_max_health(), 200, "Mirror max health should be set.")
	TEST_ASSERT(!mirror.broken, "New mirror should not start broken.")

	var/list/valid_hair = H.generate_valid_hairstyles()
	TEST_ASSERT(length(valid_hair) > 1, "Human should have multiple valid hairstyles.")
	var/selected_hair = null
	for(var/hair_name in valid_hair)
		if(hair_name != H.h_style)
			selected_hair = hair_name
			break
	TEST_ASSERT(selected_hair, "Could not find an alternate hairstyle.")
	TEST_ASSERT(mirror.apply_hairstyle(H, selected_hair), "Mirror failed to apply hairstyle.")
	TEST_ASSERT_EQUAL(H.h_style, selected_hair, "Hairstyle was not applied to the human.")

	var/list/valid_facial = H.generate_valid_facial_hairstyles()
	TEST_ASSERT(length(valid_facial) > 1, "Human should have multiple valid facial hairstyles.")
	var/selected_facial = null
	for(var/facial_name in valid_facial)
		if(facial_name != H.f_style)
			selected_facial = facial_name
			break
	TEST_ASSERT(selected_facial, "Could not find an alternate facial hairstyle.")
	TEST_ASSERT(mirror.apply_facial_hairstyle(H, selected_facial), "Mirror failed to apply facial hairstyle.")
	TEST_ASSERT_EQUAL(H.f_style, selected_facial, "Facial hairstyle was not applied to the human.")

	TEST_ASSERT(mirror.reset_grooming(H), "Mirror failed to reset grooming.")
	TEST_ASSERT_EQUAL(H.h_style, "Bald", "Reset grooming should restore bald hair.")
	TEST_ASSERT_EQUAL(H.f_style, "Shaved", "Reset grooming should restore shaved facial hair.")

	mirror.kill_health()
	TEST_ASSERT(mirror.broken, "Mirror should break when its health reaches zero.")
	TEST_ASSERT_EQUAL(mirror.icon_state, "mirror_broke", "Broken mirror should use the broken icon state.")
	TEST_ASSERT(mirror.repair_mirror(H), "Mirror should be repairable.")
	TEST_ASSERT(!mirror.broken, "Repaired mirror should not be broken.")
	TEST_ASSERT_EQUAL(mirror.get_current_health(), 200, "Repaired mirror should be restored to full health.")

	// Magic mirror hook, race list and color helpers.
	var/obj/structure/mirror/magic/magic_mirror = new /obj/structure/mirror/magic(T)
	TEST_ASSERT(magic_mirror.magic_mirror, "Magic mirror subtype should enable the magic_mirror hook.")
	TEST_ASSERT(length(magic_mirror.selectable_races), "Magic mirror should populate selectable races.")
	TEST_ASSERT("Human" in magic_mirror.selectable_races, "Magic mirror should include the Human species.")
	TEST_ASSERT(magic_mirror.set_hair_color(H, "#123456"), "Magic mirror hair color hook should apply a color.")
	TEST_ASSERT_EQUAL(H.r_hair, 18, "Hair red channel should match the chosen color.")
	TEST_ASSERT_EQUAL(H.g_hair, 52, "Hair green channel should match the chosen color.")
	TEST_ASSERT_EQUAL(H.b_hair, 86, "Hair blue channel should match the chosen color.")
	TEST_ASSERT(magic_mirror.set_facial_hair_color(H, "#654321"), "Magic mirror facial hair color hook should apply a color.")
	TEST_ASSERT_EQUAL(H.r_facial, 101, "Facial hair red channel should match the chosen color.")
	TEST_ASSERT_EQUAL(H.g_facial, 67, "Facial hair green channel should match the chosen color.")
	TEST_ASSERT_EQUAL(H.b_facial, 33, "Facial hair blue channel should match the chosen color.")
	TEST_ASSERT(magic_mirror.set_eye_color(H, "#ABCDEF"), "Magic mirror eye color hook should apply a color.")
	TEST_ASSERT_EQUAL(H.r_eyes, 171, "Eye red channel should match the chosen color.")
	TEST_ASSERT_EQUAL(H.g_eyes, 205, "Eye green channel should match the chosen color.")
	TEST_ASSERT_EQUAL(H.b_eyes, 239, "Eye blue channel should match the chosen color.")

	// Dresser creation, wardrobe TGUI data and underwear mechanics.
	var/obj/structure/dresser/dresser = new /obj/structure/dresser(T)
	TEST_ASSERT(istype(dresser), "Dresser did not create.")
	TEST_ASSERT(istype(dresser, /obj/structure/undies_wardrobe), "Dresser should inherit the underwear wardrobe system.")
	TEST_ASSERT(dresser.human_who_can_use_underwear(H), "Dresser should reuse wardrobe usability checks.")

	var/list/dresser_data = dresser.tgui_data(H)
	TEST_ASSERT(islist(dresser_data), "Dresser TGUI data should be a list.")
	var/list/category_names = list()
	if(islist(dresser_data["categories"]))
		for(var/list/category_entry in dresser_data["categories"])
			TEST_ASSERT(category_entry["name"], "Dresser category entry should have a name.")
			category_names += category_entry["name"]
	TEST_ASSERT(length(category_names) > 0, "Dresser TGUI data should expose underwear categories.")
	TEST_ASSERT("Remove all underwear" in category_names, "Dresser TGUI data should include the remove-all category.")

	var/datum/category_item/underwear/selected_uw = null
	var/datum/category_group/underwear/selected_group = null
	if(GLOB.underwear)
		for(var/datum/category_group/underwear/UWC in GLOB.underwear.categories)
			for(var/datum/category_item/underwear/UWI in UWC.items)
				if(UWI.underwear_type)
					selected_uw = UWI
					selected_group = UWC
					break
			if(selected_uw)
				break
	TEST_ASSERT(selected_uw && selected_group, "Could not find a wearable underwear category entry.")
	TEST_ASSERT(selected_group.name in category_names, "Dresser TGUI categories should include the selected underwear category.")

	var/obj/item/underwear/direct_worn = selected_uw.create_underwear(H, list())
	TEST_ASSERT(istype(direct_worn, /obj/item/underwear), "Underwear datum failed to create an item.")
	TEST_ASSERT(direct_worn.ForceEquipUnderwear(H), "Foundation underwear equip failed.")
	TEST_ASSERT(direct_worn in H.worn_underwear, "Foundation underwear equip did not add the item to worn underwear.")
	TEST_ASSERT_EQUAL(direct_worn.loc, H, "Equipped underwear should be inside the human.")
	TEST_ASSERT(direct_worn.RemoveUnderwear(H, H), "Foundation underwear removal failed.")
	TEST_ASSERT(!(direct_worn in H.worn_underwear), "Removed underwear should no longer be worn.")
	if(!QDELETED(direct_worn))
		qdel(direct_worn)

	var/obj/item/underwear/worn = dresser.change_worn_underwear(H, selected_uw, list(), H)
	TEST_ASSERT(istype(worn, /obj/item/underwear), "Dresser failed to create underwear through the wardrobe system.")
	TEST_ASSERT(worn in H.worn_underwear, "Dresser did not equip underwear onto the human.")
	TEST_ASSERT_EQUAL(worn.loc, H, "Equipped underwear should be inside the human.")
	TEST_ASSERT(dresser.remove_worn_underwear_type(H, selected_uw.underwear_type, H), "Dresser failed to remove underwear by type.")
	TEST_ASSERT(!(worn in H.worn_underwear), "Removed underwear should no longer be worn.")
	if(!QDELETED(worn))
		qdel(worn)

	var/datum/category_item/underwear/none_entry = null
	for(var/datum/category_item/underwear/UWI in selected_group.items)
		if(!UWI.underwear_type)
			none_entry = UWI
			break
	TEST_ASSERT(none_entry, "Underwear category should include a None option.")

	var/obj/item/underwear/final_worn = dresser.change_worn_underwear(H, selected_uw, list(), H)
	TEST_ASSERT(istype(final_worn), "Dresser failed to apply final underwear item.")
	TEST_ASSERT(isnull(dresser.change_worn_underwear(H, none_entry, list(), H)), "Selecting None should remove underwear without creating a new item.")
	TEST_ASSERT_EQUAL(length(H.worn_underwear), 0, "Human should have no worn underwear after selecting None.")
	if(!QDELETED(final_worn))
		qdel(final_worn)

	var/obj/item/underwear/removed_worn = dresser.change_worn_underwear(H, selected_uw, list(), H)
	TEST_ASSERT(istype(removed_worn), "Dresser failed to apply underwear before remove-all check.")
	TEST_ASSERT(dresser.remove_all_worn_underwear(H, H), "Dresser failed to remove all underwear.")
	TEST_ASSERT_EQUAL(length(H.worn_underwear), 0, "Human should have no worn underwear after remove-all.")
	if(!QDELETED(removed_worn))
		qdel(removed_worn)

	// Spirit board creation, ghost interaction and planchette handling.
	var/obj/structure/spirit_board/board = new /obj/structure/spirit_board(T)
	TEST_ASSERT(istype(board), "Spirit board did not create.")
	TEST_ASSERT_EQUAL(board.planchette, "A", "Spirit board planchette should start at A.")
	TEST_ASSERT(board.virgin, "Fresh spirit board should be virgin.")
	TEST_ASSERT("GOODBYE" in board.get_planchette_choices(), "Spirit board planchette choices should include extended replies.")

	var/mob/observer/ghost/G = new /mob/observer/ghost(T)
	G.forceMove(T)
	G.ckey = "utqolghost"
	TEST_ASSERT(!board.spirit_board_checks(G), "Spirit board checks should fail without nearby living participants.")
	TEST_ASSERT(board.move_planchette(G, "M"), "Spirit board should let an adjacent ghost move the planchette.")
	TEST_ASSERT_EQUAL(board.planchette, "M", "Spirit board planchette should move to the selected letter.")
	TEST_ASSERT_EQUAL(board.lastuser, "utqolghost", "Spirit board should record the moving ghost ckey.")
	TEST_ASSERT(board.next_use > world.time, "Spirit board should start its cooldown after a move.")
	TEST_ASSERT(!board.move_planchette(G, "Q"), "Spirit board should reject moves during cooldown.")
	TEST_ASSERT_EQUAL(board.planchette, "M", "Rejected cooldown move should not change the planchette.")
	board.next_use = 0
	TEST_ASSERT(!board.move_planchette(G, "INVALID"), "Spirit board should reject invalid planchette targets.")
	TEST_ASSERT_EQUAL(board.planchette, "M", "Invalid target should not change the planchette.")
	TEST_ASSERT(board.move_planchette(G, "GOODBYE"), "Spirit board should accept extended planchette targets.")
	TEST_ASSERT_EQUAL(board.planchette, "GOODBYE", "Spirit board should update to extended planchette target.")

	qdel(G)
	qdel(board)
	qdel(dresser)
	qdel(magic_mirror)
	qdel(mirror)
	QDEL_IN(H, 1)

	pass("Mirror, dresser and spirit board QOL structures passed all core behavior checks.")
	return 1

/datum/unit_test/devices_and_vending
	name = "FOUNDATION: slot machine, roulette, autoclave, custom vendor and handheld monitor"

/datum/unit_test/devices_and_vending/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf available for devices and vending test.")

	var/datum/money_account/vendor_house = new /datum/money_account(ACCOUNT_TYPE_PERSONAL)
	vendor_house.account_name = "Vendor Test Account"
	vendor_house.owner_name = "Test Owner"
	vendor_house.account_number = 700001
	vendor_house.money = 1000
	var/datum/money_account/customer = new /datum/money_account(ACCOUNT_TYPE_PERSONAL)
	customer.account_name = "Customer Test Account"
	customer.owner_name = "Test Customer"
	customer.account_number = 700002
	customer.money = 1000

	var/obj/machinery/vending/custom/vendor = new /obj/machinery/vending/custom(T)
	TEST_ASSERT(istype(vendor), "Custom vendor did not create.")
	TEST_ASSERT(vendor.link_account(vendor_house, null), "Custom vendor failed to link to an account.")
	TEST_ASSERT(vendor.linked_account == vendor_house, "Custom vendor did not retain linked account.")
	TEST_ASSERT(vendor.get_vendor_account() == vendor_house, "Custom vendor did not expose its linked account.")
	TEST_ASSERT(vendor.set_vendor_identity("Test Vendor", "A test vendor", "Buy test goods!"), "Custom vendor identity configuration failed.")
	TEST_ASSERT_EQUAL(vendor.name, "Test Vendor", "Custom vendor name was not updated.")
	TEST_ASSERT_EQUAL(vendor.desc, "A test vendor", "Custom vendor description was not updated.")
	TEST_ASSERT(length(vendor.slogan_list) == 1 && vendor.slogan_list[1] == "Buy test goods!", "Custom vendor slogan was not updated.")
	var/obj/item/pen/test_widget = new /obj/item/pen(T)
	test_widget.SetName("Test Widget")
	var/datum/stored_items/vending_products/record = vendor.stock_item(test_widget, null, 25)
	TEST_ASSERT(record, "Custom vendor failed to stock an item.")
	TEST_ASSERT_EQUAL(record.get_amount(), 1, "Custom vendor stock count should be one after stocking.")
	TEST_ASSERT_EQUAL(record.price, 25, "Custom vendor stock price should match supplied price.")
	TEST_ASSERT(test_widget.loc == vendor, "Stocked item was not moved into the custom vendor.")
	TEST_ASSERT(vendor.set_record_price(record, 30, null), "Custom vendor failed to update product price.")
	TEST_ASSERT_EQUAL(record.price, 30, "Custom vendor product price was not updated.")
	TEST_ASSERT(vendor.set_record_price(record, 25, null), "Custom vendor failed to restore product price.")
	vendor.currently_vending = record
	TEST_ASSERT(vendor.charge_account(customer), "Custom vendor failed to charge the customer account.")
	TEST_ASSERT_EQUAL(customer.money, 975, "Customer account should be debited by the item price.")
	TEST_ASSERT_EQUAL(vendor_house.money, 1025, "Vendor owner account should be credited by the item price.")
	TEST_ASSERT(vendor.vend(record, null), "Custom vendor failed to deliver the purchased item.")
	TEST_ASSERT_EQUAL(record.get_amount(), 0, "Custom vendor stock count should be zero after vending.")
	TEST_ASSERT(test_widget.loc == T, "Vended item was not delivered to the vendor drop turf.")
	TEST_ASSERT(isnull(vendor.currently_vending), "Custom vendor should clear currently_vending after vending.")

	var/obj/machinery/computer/slot_machine/slot = new /obj/machinery/computer/slot_machine(T)
	TEST_ASSERT(istype(slot), "Slot machine did not create.")
	slot.stat &= ~(NOPOWER | BROKEN)
	slot.balance = 10
	slot.money = 1000
	var/plays_before = slot.plays
	TEST_ASSERT(slot.spin(null), "Slot machine spin did not start.")
	TEST_ASSERT_EQUAL(slot.balance, 5, "Slot machine should deduct the spin price.")
	TEST_ASSERT_EQUAL(slot.plays, plays_before + 1, "Slot machine should increment plays after a spin.")
	TEST_ASSERT(slot.working, "Slot machine should be working after a spin starts.")
	var/slot_symbol = "<font color='orange'>&</font>"
	for(var/list/reel in slot.reels)
		reel[1] = slot_symbol
		reel[2] = slot_symbol
		reel[3] = slot_symbol
	var/payout_before = 0
	for(var/obj/item/spacecash/bundle/existing_cash in T)
		payout_before += existing_cash.worth
	TEST_ASSERT(slot.finish_spin(null, "Test Tester"), "Slot machine finish_spin failed.")
	TEST_ASSERT(!slot.working, "Slot machine should stop working after finish_spin.")
	var/payout_after = 0
	for(var/obj/item/spacecash/bundle/new_cash in T)
		payout_after += new_cash.worth
	TEST_ASSERT(payout_after >= payout_before + 1000, "Slot machine did not pay out the big winner prize.")
	TEST_ASSERT_EQUAL(slot.money, 5, "Slot machine prize pool should decrease by the prize amount.")

	var/obj/machinery/roulette/roulette = new /obj/machinery/roulette(T)
	TEST_ASSERT(istype(roulette), "Roulette table did not create.")
	TEST_ASSERT(roulette.link_house_account(vendor_house, null, "Test Roulette"), "Roulette table failed to link an owner account.")
	TEST_ASSERT(roulette.house_account == vendor_house, "Roulette table did not retain owner account.")
	TEST_ASSERT(roulette.check_win("17", 17), "Roulette single-number win check failed.")
	TEST_ASSERT(!roulette.check_win("17", 18), "Roulette single-number loss check failed.")
	TEST_ASSERT(roulette.check_win("red", 1), "Roulette red win check failed.")
	TEST_ASSERT(roulette.check_win("black", 2), "Roulette black win check failed.")
	TEST_ASSERT(roulette.check_win("s1-18", 18), "Roulette low range win check failed.")
	TEST_ASSERT(roulette.check_win("s19-36", 19), "Roulette high range win check failed.")
	TEST_ASSERT(roulette.check_win("odd", 3), "Roulette odd win check failed.")
	TEST_ASSERT(roulette.check_win("even", 4), "Roulette even win check failed.")
	TEST_ASSERT(roulette.play_bet(null, customer, "17", 10, 17), "Roulette winning bet failed to resolve.")
	TEST_ASSERT(roulette.last_win, "Roulette winning bet should set last_win.")
	TEST_ASSERT_EQUAL(roulette.last_spin, 17, "Roulette should record the rolled number.")
	TEST_ASSERT_EQUAL(customer.money, 965, "Roulette player should lose the bet amount from their account.")
	TEST_ASSERT_EQUAL(vendor_house.money, 675, "Roulette owner account should receive the bet and pay the prize.")
	TEST_ASSERT_EQUAL(roulette.last_payout, 360, "Roulette winner should be paid 36x the single-number bet.")
	TEST_ASSERT(roulette.play_bet(null, customer, "17", 10, 18), "Roulette losing bet failed to resolve.")
	TEST_ASSERT(!roulette.last_win, "Roulette losing bet should clear last_win.")
	TEST_ASSERT_EQUAL(customer.money, 955, "Roulette player should lose the losing bet amount.")
	TEST_ASSERT_EQUAL(vendor_house.money, 685, "Roulette owner should keep the losing bet.")

	var/obj/machinery/autoclave/autoclave = new /obj/machinery/autoclave(T)
	TEST_ASSERT(istype(autoclave), "Autoclave did not create.")
	TEST_ASSERT(autoclave.reagents && autoclave.reagents.has_reagent(/datum/reagent/water, 20), "Autoclave did not initialize with water.")
	autoclave.stat &= ~(NOPOWER | BROKEN)
	var/obj/item/pen/contaminated = new /obj/item/pen(T)
	contaminated.germ_level = 100
	contaminated.blood_DNA = list("test")
	TEST_ASSERT(autoclave.insert_item(contaminated, null), "Autoclave failed to accept an item.")
	TEST_ASSERT(autoclave.occupant == contaminated, "Autoclave did not record inserted occupant.")
	TEST_ASSERT(contaminated in autoclave.stored_items, "Autoclave did not retain the item in its legacy stored_items list.")
	TEST_ASSERT(contaminated.loc == autoclave, "Autoclave did not move item inside.")
	TEST_ASSERT(autoclave.try_start(), "Autoclave failed to start a cycle.")
	TEST_ASSERT(autoclave.work_timer_id, "Autoclave should have an active cycle timer.")
	TEST_ASSERT(autoclave.processing, "Autoclave should mark itself processing during a cycle.")
	TEST_ASSERT_EQUAL(autoclave.use_power, POWER_USE_ACTIVE, "Autoclave should use active power during a cycle.")
	TEST_ASSERT(autoclave.finish_cycle(), "Autoclave failed to finish a cycle.")
	TEST_ASSERT(isnull(autoclave.work_timer_id), "Autoclave should clear its cycle timer after finishing.")
	TEST_ASSERT(!autoclave.processing, "Autoclave should clear processing after finishing.")
	TEST_ASSERT_EQUAL(autoclave.use_power, POWER_USE_IDLE, "Autoclave should return to idle power after a cycle.")
	TEST_ASSERT_EQUAL(autoclave.cycles_completed, 1, "Autoclave should count completed cycles.")
	TEST_ASSERT_EQUAL(contaminated.germ_level, 0, "Autoclave should sanitize germs from the occupant.")
	TEST_ASSERT(isnull(contaminated.blood_DNA), "Autoclave should clean blood evidence from the occupant.")
	TEST_ASSERT(autoclave.reagents.get_reagent_amount(/datum/reagent/water) < 120, "Autoclave should consume water during a cycle.")
	TEST_ASSERT(autoclave.try_eject(null), "Autoclave failed to eject its occupant.")
	TEST_ASSERT(isnull(autoclave.occupant), "Autoclave should clear its occupant after ejection.")
	TEST_ASSERT(contaminated.loc == T, "Autoclave ejection should place the item on the turf.")

	var/obj/item/sensor_device/sensor = new /obj/item/sensor_device(T)
	TEST_ASSERT(istype(sensor), "Handheld crew monitor did not create.")
	TEST_ASSERT(istype(sensor.crew_monitor, /datum/nano_module/crew_monitor), "Handheld crew monitor did not create its monitoring module.")
	var/mob/living/carbon/human/crew_member = new /mob/living/carbon/human(T)
	TEST_ASSERT(crew_member, "Could not create a crew member for monitor test.")
	crew_member.equip_to_slot_or_del(new /obj/item/clothing/under/color/orange(crew_member), slot_w_uniform)
	TEST_ASSERT(crew_member.w_uniform, "Crew member test uniform was not equipped.")
	if(crew_repository.cache_data)
		crew_repository.cache_data.Cut()
	if(crew_repository.cache_data_alert)
		crew_repository.cache_data_alert.Cut()
	var/list/crew_data = sensor.get_crew_data(T.z)
	TEST_ASSERT(islist(crew_data) && length(crew_data) >= 1, "Handheld crew monitor returned no crew sensor data.")
	var/found_member = FALSE
	for(var/list/member in crew_data)
		if(member["sensor_type"] == SUIT_SENSOR_TRACKING && member["x"] == T.x && member["y"] == T.y && member["z"] == T.z)
			found_member = TRUE
			break
	TEST_ASSERT(found_member, "Handheld crew monitor did not report the tracking-sensor crew member.")
	TEST_ASSERT_EQUAL(sensor.get_current_z(), T.z, "Handheld crew monitor should determine its current z-level.")
	TEST_ASSERT_EQUAL(sensor.crew_monitor.get_host_z(), T.z, "Crew monitor module should resolve the handheld device z-level.")

	QDEL_IN(crew_member, 1)
	qdel(sensor)
	qdel(autoclave)
	qdel(roulette)
	qdel(slot)
	qdel(vendor)

	pass("Slot machine, roulette, autoclave, custom vendor and handheld crew monitor passed all core behavior checks.")
	return 1

/datum/unit_test/foundation/text_prefix_suffix_helpers
	name = "FOUNDATION: Text prefix and suffix helpers"

/datum/unit_test/foundation/text_prefix_suffix_helpers/start_test()
	TEST_ASSERT(dd_hasprefix("/", "/"), "dd_hasprefix should match a single-character prefix.")
	TEST_ASSERT(dd_hasprefix("/a", "/"), "dd_hasprefix should match a leading character.")
	TEST_ASSERT(!dd_hasprefix("a/", "/"), "dd_hasprefix should not match a trailing character.")
	TEST_ASSERT(!dd_hasprefix("/", "//"), "dd_hasprefix should reject prefixes longer than the text.")
	TEST_ASSERT(dd_hasprefix("//", "//"), "dd_hasprefix should match an identical multi-character string.")
	TEST_ASSERT(dd_hasprefix("//a", "//"), "dd_hasprefix should match multi-character prefixes.")
	TEST_ASSERT(!dd_hasprefix("a//", "//"), "dd_hasprefix should only match at the start of the text.")
	TEST_ASSERT(dd_hassuffix("/", "/"), "dd_hassuffix should match a single-character suffix.")
	TEST_ASSERT(dd_hassuffix("a/", "/"), "dd_hassuffix should match a trailing character.")
	TEST_ASSERT(!dd_hassuffix("/a", "/"), "dd_hassuffix should not match a leading character.")
	TEST_ASSERT(!dd_hassuffix("/", "//"), "dd_hassuffix should reject suffixes longer than the text.")
	TEST_ASSERT(dd_hassuffix("//", "//"), "dd_hassuffix should match an identical multi-character string.")
	TEST_ASSERT(dd_hassuffix("a//", "//"), "dd_hassuffix should match multi-character suffixes.")
	TEST_ASSERT(!dd_hassuffix("//a", "//"), "dd_hassuffix should only match at the end of the text.")
	TEST_ASSERT(dd_hasprefix_case("ABC", "A"), "dd_hasprefix_case should match a single-character prefix.")
	TEST_ASSERT(dd_hasprefix_case("ABC", "AB"), "dd_hasprefix_case should match a multi-character prefix.")
	TEST_ASSERT(!dd_hasprefix_case("ABC", "a"), "dd_hasprefix_case should be case sensitive.")
	TEST_ASSERT(dd_hassuffix_case("ABC", "C"), "dd_hassuffix_case should match a single-character suffix.")
	TEST_ASSERT(dd_hassuffix_case("ABC", "BC"), "dd_hassuffix_case should match a multi-character suffix.")
	TEST_ASSERT(!dd_hassuffix_case("ABC", "c"), "dd_hassuffix_case should be case sensitive.")
	pass("Text prefix and suffix helpers behaved as expected.")
	return 1

/datum/unit_test/foundation/abstract_type_annotations
	name = "FOUNDATION: Abstract type annotations shall reference ancestor types"

/datum/unit_test/foundation/abstract_type_annotations/start_test()
	var/list/problems = list()
	for(var/type in typesof(/datum))
		var/datum/datum_type = type
		var/abstract = initial(datum_type.abstract_type)
		if(isnull(abstract))
			continue
		if(!ispath(abstract, /datum))
			problems += "[type] has a non-datum abstract_type: [abstract]."
			continue
		if(!ispath(type, abstract))
			problems += "[type] claims abstract_type [abstract], which is not an ancestor."
	if(length(problems))
		for(var/problem in problems)
			log_bad(problem)
		fail("[length(problems)] abstract_type annotation issue\s found.")
	else
		pass("All abstract_type annotations reference ancestor datum types.")
	TEST_ASSERT(is_abstract(/datum/quirk), "is_abstract() should identify an abstract type.")
	TEST_ASSERT(!is_abstract(/datum/quirk/sturdy), "is_abstract() should reject a concrete type.")
	return 1

/datum/unit_test/foundation/supermatter_and_shutoff_monitors
	name = "FOUNDATION: Supermatter and shutoff valve monitors"

/datum/unit_test/foundation/supermatter_and_shutoff_monitors/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for monitor test.")

	var/obj/machinery/power/supermatter/sm = new(T)
	TEST_ASSERT(sm, "Supermatter crystal did not create.")
	TEST_ASSERT_EQUAL(sm.get_status(), SUPERMATTER_INACTIVE, "An unpowered supermatter should report inactive.")
	sm.crystal_power = 50
	TEST_ASSERT_EQUAL(sm.get_status(), SUPERMATTER_NORMAL, "A stable powered supermatter should report normal.")
	sm.crystal_damage = 100
	TEST_ASSERT_EQUAL(sm.get_status(), SUPERMATTER_WARNING, "A damaged supermatter should report warning.")
	sm.crystal_damage = 600
	TEST_ASSERT_EQUAL(sm.get_status(), SUPERMATTER_DANGER, "A supermatter below 50% integrity should report danger.")
	sm.crystal_damage = 800
	TEST_ASSERT_EQUAL(sm.get_status(), SUPERMATTER_EMERGENCY, "A supermatter below 25% integrity should report emergency.")
	sm.exploded = TRUE
	TEST_ASSERT_EQUAL(sm.get_status(), SUPERMATTER_DELAMINATING, "An exploded supermatter should report delaminating.")
	sm.exploded = FALSE
	sm.crystal_damage = 0
	TEST_ASSERT(isnum(sm.get_epr()) && sm.get_epr() >= 0, "Supermatter EPR should be a non-negative number.")

	var/obj/machinery/computer/station_alert/host = new(T)
	TEST_ASSERT(host, "Monitor test host console did not create.")
	sm.crystal_power = 50
	var/datum/tgui_module/supermatter_monitor/monitor = new(host)
	TEST_ASSERT(monitor, "Supermatter monitor module did not create.")
	monitor.refresh()
	TEST_ASSERT(sm in monitor.supermatters, "Supermatter monitor did not detect the test crystal.")
	TEST_ASSERT_EQUAL(monitor.get_status(), SUPERMATTER_NORMAL, "Supermatter monitor should aggregate crystal status.")

	var/datum/tgui/mock_ui = new(null, monitor, "MonitorTest")
	var/list/list_data = monitor.tgui_data(null)
	TEST_ASSERT(!list_data["active"], "Supermatter monitor should start on the crystal list.")
	TEST_ASSERT(islist(list_data["supermatters"]) && length(list_data["supermatters"]) >= 1, "Supermatter list data missing.")
	TEST_ASSERT_EQUAL(monitor.tgui_act("set", list("set" = "[sm.uid]"), mock_ui, GLOB.default_tgui_state), TRUE, "Selecting a supermatter should succeed.")
	TEST_ASSERT(monitor.active == sm, "Supermatter monitor did not select the requested crystal.")
	var/list/active_data = monitor.tgui_data(null)
	TEST_ASSERT(active_data["active"], "Supermatter monitor should switch to the active view.")
	TEST_ASSERT_EQUAL(active_data["SM_integrity"], sm.get_integrity(), "Active data should include crystal integrity.")
	TEST_ASSERT_EQUAL(active_data["SM_power"], sm.crystal_power, "Active data should include crystal power.")
	TEST_ASSERT(isnum(active_data["SM_ambienttemp"]) && isnum(active_data["SM_ambientpressure"]), "Active data should include chamber atmosphere.")
	TEST_ASSERT(isnum(active_data["SM_EPR"]), "Active data should include chamber EPR.")
	TEST_ASSERT(isnum(active_data["SM_gas_O2"]) && isnum(active_data["SM_gas_N2"]), "Active data should include gas composition.")
	TEST_ASSERT_EQUAL(monitor.tgui_act("clear", list(), mock_ui, GLOB.default_tgui_state), TRUE, "Clearing the active crystal should succeed.")
	TEST_ASSERT(isnull(monitor.active), "Supermatter monitor should clear its active crystal.")

	var/datum/computer_file/program/supermatter_monitor/program = new()
	var/datum/tgui_module/supermatter_monitor/program_monitor = new(host)
	program.TM = program_monitor
	sm.crystal_damage = 600
	program_monitor.refresh()
	TEST_ASSERT(program.process_tick(), "Supermatter monitor program tick should succeed.")
	TEST_ASSERT_EQUAL(program.program_icon_state, "smmon_[SUPERMATTER_DANGER]", "Supermatter monitor program should update its icon state.")
	TEST_ASSERT_EQUAL(program.ui_header, "smmon_[SUPERMATTER_DANGER].gif", "Supermatter monitor program should update its header.")
	program.TM = null

	var/obj/machinery/atmospherics/valve/shutoff/valve = new(T)
	TEST_ASSERT(valve, "Shutoff valve did not create.")
	var/datum/tgui_module/shutoff_monitor/shutoff = new(host)
	var/list/shutoff_data = shutoff.tgui_data(null)
	TEST_ASSERT(islist(shutoff_data["valves"]) && length(shutoff_data["valves"]) >= 1, "Shutoff monitor did not list any valves.")
	var/list/valve_entry
	for(var/list/entry in shutoff_data["valves"])
		if(entry["ref"] == REF(valve))
			valve_entry = entry
			break
	TEST_ASSERT(valve_entry, "Shutoff monitor did not list the test valve.")
	TEST_ASSERT(valve_entry["enabled"], "Shutoff valve should be automatic by default.")
	TEST_ASSERT(valve_entry["open"], "Shutoff valve should start open.")
	TEST_ASSERT_EQUAL(shutoff.tgui_act("toggle_enable", list("valve" = REF(valve)), mock_ui, GLOB.default_tgui_state), TRUE, "Toggling valve automation should succeed.")
	TEST_ASSERT(!valve.close_on_leaks, "Shutoff monitor did not disable the valve automatic circuit.")
	TEST_ASSERT_EQUAL(shutoff.tgui_act("toggle_enable", list("valve" = REF(valve)), mock_ui, GLOB.default_tgui_state), TRUE, "Re-enabling valve automation should succeed.")
	TEST_ASSERT(valve.close_on_leaks, "Shutoff monitor did not re-enable the valve automatic circuit.")
	valve.close()
	TEST_ASSERT(!valve.open, "Shutoff valve did not close.")
	TEST_ASSERT_EQUAL(shutoff.tgui_act("toggle_open", list("valve" = REF(valve)), mock_ui, GLOB.default_tgui_state), TRUE, "Toggling valve state should succeed.")
	TEST_ASSERT(valve.open, "Shutoff monitor did not reopen the valve.")

	var/obj/machinery/computer/shutoff_monitor/console = new(T)
	TEST_ASSERT(console && istype(console.monitor, /datum/tgui_module/shutoff_monitor), "Shutoff monitor console should create its module.")
	var/obj/item/stock_parts/circuitboard/shutoff_monitor/board = new(T)
	TEST_ASSERT(board && board.build_path == /obj/machinery/computer/shutoff_monitor, "Shutoff monitor circuitboard should build the monitor console.")

	qdel(board)
	qdel(console)
	qdel(valve)
	qdel(monitor)
	qdel(program_monitor)
	qdel(host)
	qdel(sm)
	qdel(mock_ui)

	pass("Supermatter and shutoff valve monitors passed all checks.")
	return 1

/datum/unit_test/foundation/autosurgeon_implants
	name = "FOUNDATION: Autosurgeon organ and augment installation"

/datum/unit_test/foundation/autosurgeon_implants/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for autosurgeon test.")

	var/mob/living/carbon/human/patient = new /mob/living/carbon/human(T)
	var/mob/living/carbon/human/surgeon = new /mob/living/carbon/human(T)
	TEST_ASSERT(patient && surgeon, "Autosurgeon test humans did not create.")

	var/obj/item/autosurgeon/auto = new(T)
	TEST_ASSERT(auto && !auto.storedorgan, "An empty autosurgeon should start without a stored organ.")
	TEST_ASSERT_EQUAL(auto.uses, -1, "The base autosurgeon should have infinite uses.")

	var/obj/item/organ/internal/appendix/donor = new(T)
	TEST_ASSERT(donor, "Test appendix did not create.")
	surgeon.put_in_active_hand(donor)
	auto.attackby(donor, surgeon)
	TEST_ASSERT_EQUAL(auto.storedorgan, donor, "Autosurgeon did not accept a loaded internal organ.")
	TEST_ASSERT_EQUAL(donor.loc, auto, "Loaded organ should be stored inside the autosurgeon.")
	TEST_ASSERT(findtext(auto.name, donor.name), "Autosurgeon name should reflect its stored organ.")

	var/obj/item/organ/internal/appendix/old_appendix = patient.internal_organs_by_name[BP_APPENDIX]
	TEST_ASSERT(old_appendix, "Test human should start with an appendix.")
	old_appendix.removed(null, 1)
	qdel(old_appendix)
	TEST_ASSERT(!patient.internal_organs_by_name[BP_APPENDIX], "Removing the appendix should clear its slot.")
	TEST_ASSERT(auto.use_on_target(surgeon, patient), "Autosurgeon failed to install a valid organ.")
	TEST_ASSERT_EQUAL(patient.internal_organs_by_name[BP_APPENDIX], donor, "Installed organ did not occupy the expected slot.")
	TEST_ASSERT_EQUAL(donor.owner, patient, "Installed organ should belong to the patient.")
	TEST_ASSERT(donor in patient.internal_organs, "Installed organ should be tracked in the patient's internal organs.")
	TEST_ASSERT(isnull(auto.storedorgan), "Autosurgeon should empty itself after a successful installation.")

	var/obj/item/autosurgeon/medical_hud/med = new(T)
	TEST_ASSERT(med && istype(med.storedorgan, /obj/item/organ/internal/augment/active/hud/health), "Medical autosurgeon did not start loaded with a health HUD augment.")
	TEST_ASSERT_EQUAL(med.uses, 1, "Medical autosurgeon should be single use.")
	var/obj/item/organ/internal/augment/hud_aug = med.storedorgan
	med.attack_self(patient)
	TEST_ASSERT_EQUAL(patient.internal_organs_by_name[BP_AUGMENT_EYES], hud_aug, "Health HUD augment did not install into the eye augment slot.")
	TEST_ASSERT_EQUAL(hud_aug.owner, patient, "Installed augment should belong to the patient.")
	var/obj/item/organ/external/head_organ = patient.get_organ(BP_HEAD)
	TEST_ASSERT(hud_aug in head_organ.internal_organs, "Installed augment should be tracked on the head.")
	TEST_ASSERT_EQUAL(med.uses, 0, "Medical autosurgeon should consume its single use.")
	TEST_ASSERT_EQUAL(med.name, "medical autosurgeon", "Autosurgeon name should reset after use.")
	TEST_ASSERT(!med.can_install(patient, surgeon), "A used autosurgeon should reject further installations.")

	var/obj/item/autosurgeon/medical_hud/duplicate = new(T)
	TEST_ASSERT(!duplicate.can_install(patient, surgeon), "Autosurgeon should reject an augment whose slot is already occupied.")
	var/obj/item/organ/internal/augment/duplicate_augment = duplicate.storedorgan
	qdel(duplicate)
	qdel(duplicate_augment)

	var/obj/item/autosurgeon/reusable = new(T)
	var/obj/item/organ/internal/appendix/spare_appendix = new(T)
	TEST_ASSERT(reusable && spare_appendix, "Reusable autosurgeon test items did not create.")
	reusable.load_organ(spare_appendix)
	var/obj/item/screwdriver/sd = new(T)
	TEST_ASSERT(sd, "Test screwdriver did not create.")
	surgeon.put_in_active_hand(sd)
	reusable.attackby(sd, surgeon)
	TEST_ASSERT(isnull(reusable.storedorgan), "Screwdriver should remove the stored organ.")
	TEST_ASSERT_EQUAL(spare_appendix.loc, surgeon.drop_location(), "Removed organ should drop at the user's location.")
	TEST_ASSERT_EQUAL(reusable.name, "autosurgeon", "Autosurgeon name should reset after screwdriver removal.")
	qdel(spare_appendix)

	var/obj/item/autosurgeon/syndicate/wrist_blade/blade_auto = new(T)
	var/obj/item/autosurgeon/syndicate/popout_shotgun/shotgun_auto = new(T)
	var/obj/item/autosurgeon/syndicate/nerve_dampeners/nerve_auto = new(T)
	TEST_ASSERT(istype(blade_auto.storedorgan, /obj/item/organ/internal/augment/active/simple/wrist_blade), "Wrist blade autosurgeon loaded the wrong augment.")
	TEST_ASSERT(istype(shotgun_auto.storedorgan, /obj/item/organ/internal/augment/active/simple/popout_shotgun), "Pop-out shotgun autosurgeon loaded the wrong augment.")
	TEST_ASSERT(istype(nerve_auto.storedorgan, /obj/item/organ/internal/augment/active/nerve_dampeners), "Nerve dampener autosurgeon loaded the wrong augment.")
	TEST_ASSERT_EQUAL(blade_auto.surgery_speed, 0.75, "Syndicate autosurgeon should install faster.")

	var/obj/item/organ/internal/blade_aug = blade_auto.storedorgan
	var/obj/item/organ/internal/shotgun_aug = shotgun_auto.storedorgan
	var/obj/item/organ/internal/nerve_aug = nerve_auto.storedorgan
	qdel(blade_aug)
	qdel(shotgun_aug)
	qdel(nerve_aug)
	QDEL_IN(patient, 1)
	QDEL_IN(surgeon, 1)
	qdel(blade_auto)
	qdel(shotgun_auto)
	qdel(nerve_auto)
	qdel(reusable)
	qdel(sd)
	qdel(med)
	qdel(auto)

	pass("Autosurgeon organ and augment installation passed all checks.")
	return 1

/datum/unit_test/foundation/utility_augments
	name = "FOUNDATION: Utility augments"

/datum/unit_test/foundation/utility_augments/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for utility augment test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	TEST_ASSERT(H, "Utility augment test human did not create.")

	var/list/problems = list()
	problems += check_deployable(/obj/item/organ/internal/augment/active/simple/integrated_lighter, /obj/item/flame/lighter/zippo, H)
	problems += check_deployable(/obj/item/organ/internal/augment/active/simple/integrated_pen, /obj/item/pen, H)
	problems += check_deployable(/obj/item/organ/internal/augment/active/simple/integrated_crayon, /obj/item/pen/crayon, H)
	problems += check_deployable(/obj/item/organ/internal/augment/active/simple/integrated_drill, /obj/item/pickaxe/drill, H)
	if(length(problems))
		for(var/problem in problems)
			log_bad(problem)
		fail("[length(problems)] deployable tool augment issue\s found.")

	var/obj/item/organ/external/head = H.get_organ(BP_HEAD)
	TEST_ASSERT(head, "Test human has no head organ.")

	var/obj/item/organ/internal/augment/active/timepiece/timepiece = new()
	timepiece.replaced(H, head)
	TEST_ASSERT_EQUAL(timepiece.owner, H, "Timepiece augment did not install.")
	TEST_ASSERT(timepiece.can_activate(), "Timepiece augment should be activatable.")
	timepiece.activate()
	timepiece.removed(null, 1)
	qdel(timepiece)

	var/obj/item/organ/internal/augment/active/gustatorial/gustatorial = new()
	gustatorial.replaced(H, head)
	TEST_ASSERT_EQUAL(gustatorial.owner, H, "Gustatorial centre did not install.")
	var/obj/item/reagent_containers/glass/beaker/beaker = new(T)
	TEST_ASSERT(beaker && beaker.reagents, "Taste test beaker did not create.")
	beaker.reagents.add_reagent(/datum/reagent/water, 5)
	H.put_in_active_hand(beaker)
	TEST_ASSERT_EQUAL(H.get_active_hand(), beaker, "Taste test beaker was not placed in the active hand.")
	TEST_ASSERT(istext(beaker.reagents.generate_taste_message(H, TASTE_DULL)), "Taste generation with an explicit sensitivity should return text.")
	gustatorial.activate()
	H.drop_from_inventory(beaker)
	qdel(beaker)
	gustatorial.removed(null, 1)
	qdel(gustatorial)

	var/base_taste = H.get_taste_sensitivity()
	var/obj/item/organ/internal/augment/taste_booster/booster = new()
	booster.replaced(H, head)
	TEST_ASSERT_EQUAL(H.get_taste_sensitivity(), TASTE_SENSITIVE, "Taste booster should raise taste sensitivity.")
	booster.removed(null, 1)
	TEST_ASSERT_EQUAL(H.get_taste_sensitivity(), base_taste, "Removing the taste booster should restore base taste sensitivity.")
	qdel(booster)
	var/obj/item/organ/internal/augment/taste_booster/dull/duller = new()
	duller.replaced(H, head)
	TEST_ASSERT_EQUAL(H.get_taste_sensitivity(), TASTE_DULL, "Taste duller should lower taste sensitivity.")
	duller.removed(null, 1)
	qdel(duller)

	QDEL_IN(H, 1)
	if(!length(problems))
		pass("Utility augments passed all checks.")
	return 1

/datum/unit_test/foundation/selected_round_events
	name = "FOUNDATION: Selected round events"

/datum/unit_test/foundation/selected_round_events/start_test()
	var/list/registered = list()
	for(var/severity in list(EVENT_LEVEL_MUNDANE, EVENT_LEVEL_MODERATE, EVENT_LEVEL_MAJOR))
		var/datum/event_container/EC = SSevent.event_containers[severity]
		if(!EC)
			continue
		for(var/datum/event_meta/EM in EC.available_events)
			registered += EM.event_type
	TEST_ASSERT(/datum/event/false_alarm in registered, "False alarm event is not registered in any event container.")
	TEST_ASSERT(/datum/event/vent_clog in registered, "Clogged vents event is not registered in any event container.")
	TEST_ASSERT(/datum/event/supply_drop in registered, "Supply drop event is not registered in any event container.")

	var/datum/event_meta/fa_meta = new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Test False Alarm", /datum/event/false_alarm, 1)
	fa_meta.add_to_queue = 0
	var/datum/event/false_alarm/fa = new /datum/event/false_alarm(fa_meta)
	TEST_ASSERT(fa.endWhen > 0, "False alarm should schedule its end time.")
	fa.announce()
	TEST_ASSERT(istext(fa.event_name) && length(fa.event_name), "False alarm should pick an event name to announce.")
	fa.end()
	SSevent.active_events -= fa
	qdel(fa)
	qdel(fa_meta)

	var/datum/event_meta/vc_meta = new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Test Vent Clog", /datum/event/vent_clog, 1)
	vc_meta.add_to_queue = 0
	var/datum/event/vent_clog/vc = new /datum/event/vent_clog(vc_meta)
	TEST_ASSERT(vc.endWhen > 0, "Vent clog should schedule its end time.")
	for(var/reagent_type in vc.gunk)
		TEST_ASSERT(ispath(reagent_type, /datum/reagent), "Vent clog gunk list contains an invalid reagent path.")
		TEST_ASSERT(isnum(vc.gunk[reagent_type]) && vc.gunk[reagent_type] > 0, "Vent clog gunk list contains a non-positive weight.")
	vc.announce()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for vent clog test.")
	var/obj/machinery/atmospherics/unary/vent_scrubber/vent = new(T)
	TEST_ASSERT(vent, "Test vent scrubber did not create.")
	vc.vents = list(vent)
	vc.activeFor = 0
	vc.tick()
	TEST_ASSERT(!length(vc.vents), "Vent clog should consume a vent when it ticks.")
	qdel(vent)
	SSevent.active_events -= vc
	qdel(vc)
	qdel(vc_meta)

	var/datum/event_meta/sd_meta = new /datum/event_meta(EVENT_LEVEL_MUNDANE, "Test Supply Drop", /datum/event/supply_drop, 1)
	sd_meta.add_to_queue = 0
	var/datum/event/supply_drop/sd = new /datum/event/supply_drop(sd_meta)
	sd.location_name = "Test Storage"
	sd.announce()
	TEST_ASSERT(sd.spawn_loc == null || istype(sd.spawn_loc, /turf), "Supply drop spawn location should be a turf or unset.")
	SSevent.active_events -= sd
	qdel(sd)
	qdel(sd_meta)

	pass("Selected round events are registered and function correctly.")
	return 1

/datum/unit_test/foundation/utility_augments/proc/check_deployable(aug_type, expected_type, mob/living/carbon/human/H)
	var/list/problems = list()
	var/obj/item/organ/internal/augment/active/simple/A = new aug_type()
	if(!istype(A))
		return list("[aug_type] did not create.")
	if(!istype(A.holding, expected_type))
		problems += "[aug_type] started with the wrong tool: [A.holding ? A.holding.type : "none"]."
		qdel(A)
		return problems
	var/obj/item/organ/external/limb = H.get_organ(A.parent_organ)
	if(!limb)
		problems += "[aug_type] has no parent limb."
		qdel(A)
		return problems
	A.replaced(H, limb)
	if(!A.owner)
		problems += "[aug_type] did not install."
		qdel(A)
		return problems
	A.activate()
	if(!A.holding || A.holding.loc != H)
		problems += "[aug_type] failed to deploy its tool."
	else if(A.holding != H.l_hand && A.holding != H.r_hand)
		problems += "[aug_type] deployed its tool without equipping it in a hand."
	A.activate()
	if(A.holding && A.holding.loc != A)
		problems += "[aug_type] failed to retract its tool."
	A.removed(null, 1)
	qdel(A)
	return problems

/datum/unit_test/foundation/mining_qol_rigpress_and_lazarus
	name = "FOUNDATION: Hardsuit module press and lazarus injector"

/datum/unit_test/foundation/mining_qol_rigpress_and_lazarus/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for mining QoL test.")

	var/obj/machinery/mineral/rigpress/rigpress = new(T)
	TEST_ASSERT(rigpress, "Hardsuit module press did not create.")
	var/obj/item/tank/jetpack/oxygen/press_jetpack = new(T)
	var/obj/item/pickaxe/drill/press_drill = new(T)
	var/obj/item/pickaxe/diamonddrill/press_diamonddrill = new(T)
	var/obj/item/device/scanner/mining/press_scanner = new(T)
	var/obj/item/gun/energy/plasmacutter/press_cutter = new(T)
	var/obj/item/pen/press_pen = new(T)
	TEST_ASSERT_EQUAL(rigpress.find_product(press_jetpack), /obj/item/rig_module/maneuvering_jets, "Jetpack should press into maneuvering jets.")
	TEST_ASSERT_EQUAL(rigpress.find_product(press_drill), /obj/item/rig_module/device/drill/basic, "Mining drill should press into a basic drill module.")
	TEST_ASSERT_EQUAL(rigpress.find_product(press_diamonddrill), /obj/item/rig_module/device/drill, "Diamond drill should press into a mounted drill module.")
	TEST_ASSERT_EQUAL(rigpress.find_product(press_scanner), /obj/item/rig_module/device/orescanner, "Mining scanner should press into an ore scanner module.")
	TEST_ASSERT_EQUAL(rigpress.find_product(press_cutter), /obj/item/rig_module/mounted/plasmacutter, "Plasma cutter should press into a mounted plasma cutter module.")
	TEST_ASSERT(isnull(rigpress.find_product(press_pen)), "Incompatible items should not have a press product.")
	qdel(press_jetpack)
	qdel(press_drill)
	qdel(press_diamonddrill)
	qdel(press_scanner)
	qdel(press_cutter)
	qdel(press_pen)
	for(var/press_input in rigpress.press_types)
		TEST_ASSERT(ispath(press_input), "Press input [press_input] is not a valid type.")
		TEST_ASSERT(ispath(rigpress.press_types[press_input]), "Press product for [press_input] is not a valid type.")

	var/obj/item/rig_module/device/drill/basic/basic_drill_module = new(T)
	TEST_ASSERT(basic_drill_module && istype(basic_drill_module.device, /obj/item/pickaxe/drill), "Basic drill module should contain a mining drill.")
	qdel(basic_drill_module)

	rigpress.pressing = TRUE
	rigpress.finish_pressing(/obj/item/rig_module/device/drill/basic)
	TEST_ASSERT(!rigpress.pressing, "Module press should clear its pressing state after finishing.")
	var/obj/item/rig_module/device/drill/basic/produced_module = locate(/obj/item/rig_module/device/drill/basic) in T
	TEST_ASSERT(produced_module, "Module press did not produce the expected module.")
	qdel(produced_module)
	qdel(rigpress)

	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	TEST_ASSERT(user, "Lazarus injector test human did not create.")

	var/mob/living/simple_animal/friendly/cat/pet = new(T)
	pet.death()
	TEST_ASSERT(pet.stat == DEAD, "Test cat should be dead before injection.")
	var/obj/item/lazarus_injector/injector = new(T)
	injector.attack(pet, user, BP_CHEST)
	TEST_ASSERT(!injector.loaded, "Lazarus injector should be empty after use.")
	TEST_ASSERT(pet.stat != DEAD, "Lazarus injector did not revive the dead animal.")
	TEST_ASSERT_EQUAL(pet.icon_state, pet.icon_living, "Revived animal should return to its living icon.")
	var/obj/item/lazarus_injector/spent = new(T)
	spent.loaded = FALSE
	var/mob/living/simple_animal/friendly/cat/untargeted_pet = new(T)
	untargeted_pet.death()
	spent.attack(untargeted_pet, user, BP_CHEST)
	TEST_ASSERT(untargeted_pet.stat == DEAD, "Spent lazarus injector should not revive animals.")
	qdel(untargeted_pet)
	qdel(spent)
	qdel(pet)

	var/mob/living/simple_animal/friendly/cat/alive_pet = new(T)
	var/obj/item/lazarus_injector/loaded_injector = new(T)
	loaded_injector.attack(alive_pet, user, BP_CHEST)
	TEST_ASSERT(loaded_injector.loaded, "Lazarus injector should not be consumed on a living animal.")
	qdel(loaded_injector)
	qdel(alive_pet)

	var/mob/living/simple_animal/hostile/creature/monster = new(T)
	monster.death()
	TEST_ASSERT(monster.stat == DEAD, "Hostile test mob should be dead before injection.")
	var/obj/item/lazarus_injector/bad_injector = new(T)
	bad_injector.malfunctioning = TRUE
	bad_injector.attack(monster, user, BP_CHEST)
	TEST_ASSERT(monster.stat != DEAD, "Malfunctioning lazarus injector did not revive the hostile mob.")
	var/expected_faction = "lazarus_[REF(user)]"
	TEST_ASSERT_EQUAL(monster.faction, expected_faction, "Malfunctioning injector should give the hostile a unique faction.")
	TEST_ASSERT(monster.attack_same, "Malfunctioning injector should enable attack_same on the hostile.")
	TEST_ASSERT(user in monster.friends, "Malfunctioning injector should make the hostile friendly to its user.")
	qdel(bad_injector)
	qdel(monster)

	var/obj/item/lazarus_injector/emp_injector = new(T)
	emp_injector.emp_act(1)
	TEST_ASSERT(emp_injector.malfunctioning, "EMP should cause a lazarus injector to malfunction.")
	qdel(emp_injector)

	QDEL_IN(user, 1)
	qdel(injector)
	pass("Hardsuit module press and lazarus injector passed all checks.")
	return 1

/datum/unit_test/foundation/holiday_calendar
	name = "FOUNDATION: Holiday calendar"

/datum/unit_test/foundation/holiday_calendar/start_test()
	var/list/holidays = holiday_list()
	TEST_ASSERT(length(holidays) >= 20, "Holiday catalog should contain the calendar entries.")
	var/list/holiday_names = list()
	for(var/datum/holiday/H in holidays)
		TEST_ASSERT(istext(H.name) && length(H.name), "Every holiday should have a readable name.")
		TEST_ASSERT(!(H.name in holiday_names), "Duplicate holiday name: [H.name].")
		holiday_names += H.name

	TEST_ASSERT_EQUAL(holiday_weekday_index(2026, 1, 1), 4, "January 1, 2026 should be a Thursday.")
	TEST_ASSERT_EQUAL(holiday_first_weekday(2026, 11), 7, "November 1, 2026 should be a Sunday.")
	TEST_ASSERT_EQUAL(holiday_weekday_index(2026, 11, 26), 4, "November 26, 2026 should be a Thursday.")
	TEST_ASSERT_EQUAL(holiday_weekday_index(2024, 2, 29), 4, "February 29, 2024 should be a Thursday.")

	var/datum/holiday/christmas = get_current_holiday(25, 12, 2026)
	TEST_ASSERT(christmas && christmas.name == "Christmas", "December 25 should resolve to Christmas.")
	TEST_ASSERT_EQUAL(christmas.greet(), "Merry Christmas!", "Christmas should use its seasonal greeting.")
	var/datum/holiday/halloween = get_current_holiday(31, 10, 2026)
	TEST_ASSERT(halloween && halloween.name == "Halloween", "October 31 should resolve to Halloween.")
	var/datum/holiday/new_years = get_current_holiday(1, 1, 2026)
	TEST_ASSERT(new_years && new_years.name == "New Year's Day", "January 1 should resolve to New Year's Day.")
	var/datum/holiday/earth_day = get_current_holiday(22, 4, 2026)
	TEST_ASSERT(earth_day && earth_day.name == "Earth Day", "April 22 should resolve to Earth Day.")
	TEST_ASSERT(isnull(get_current_holiday(11, 9, 2026)), "September 11 should not resolve to a listed holiday.")
	TEST_ASSERT(isnull(get_current_holiday(25, 11, 2026)) || get_current_holiday(25, 11, 2026).name != "Thanksgiving", "The day before Thanksgiving should not resolve to Thanksgiving.")
	var/datum/holiday/thanksgiving = get_current_holiday(26, 11, 2026)
	TEST_ASSERT(thanksgiving && thanksgiving.name == "Thanksgiving", "November 26, 2026 should resolve to Thanksgiving.")
	var/datum/holiday/friday_13 = get_current_holiday(13, 8, 2027)
	TEST_ASSERT(friday_13 && friday_13.name == "Friday the 13th", "Friday the 13th should resolve on a Friday the 13th.")

	var/datum/holiday/valentines = get_current_holiday(14, 2, 2026)
	TEST_ASSERT(valentines && valentines.name == "Valentine's Day", "February 14 should resolve to Valentine's Day.")
	TEST_ASSERT(!get_current_holiday(12, 2, 2026) || get_current_holiday(12, 2, 2026).name != "Valentine's Day", "Valentine's Day should not start on February 12.")
	TEST_ASSERT(!get_current_holiday(16, 2, 2026) || get_current_holiday(16, 2, 2026).name != "Valentine's Day", "Valentine's Day should not run on February 16.")
	TEST_ASSERT(find_holiday_by_name("Christmas") == christmas, "Holiday lookup by name should find Christmas.")
	TEST_ASSERT(isnull(find_holiday_by_name("Nonexistent Holiday")), "Unknown holiday names should not resolve.")

	var/old_holiday = Holiday
	var/old_forced = holiday_forced
	var/datum/holiday/old_current = GLOB.current_holiday
	holiday_forced = TRUE
	Holiday = "Christmas"
	GLOB.current_holiday = christmas
	Holiday_Game_Start()
	Get_Holiday()
	TEST_ASSERT_EQUAL(Holiday, "Christmas", "Forced holidays should persist across holiday checks.")
	Holiday = old_holiday
	holiday_forced = old_forced
	GLOB.current_holiday = old_current

	pass("Holiday calendar passed all checks.")
	return 1

/datum/unit_test/foundation/language_manuals_and_languages
	name = "FOUNDATION: Language manuals and additional languages"

/datum/unit_test/foundation/language_manuals_and_languages/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for language test.")
	var/datum/language/aphasia = all_languages[LANGUAGE_APHASIA]
	var/datum/language/buzzwords = all_languages[LANGUAGE_BUZZWORDS]
	var/datum/language/codespeak = all_languages[LANGUAGE_CODESPEAK]
	TEST_ASSERT(aphasia && buzzwords && codespeak, "Additional languages were not registered.")
	TEST_ASSERT_EQUAL(language_keys["i"], aphasia, "Gibbering should use the 'i' language prefix.")
	TEST_ASSERT_EQUAL(language_keys["v"], buzzwords, "Buzzwords should use the 'v' language prefix.")
	TEST_ASSERT_EQUAL(language_keys["l"], codespeak, "Codespeak should use the 'l' language prefix.")
	TEST_ASSERT(istext(aphasia.scramble("hello world", list())) && length(aphasia.scramble("hello world", list())), "Gibbering should scramble text.")
	TEST_ASSERT(istext(buzzwords.scramble("hello world", list())) && length(buzzwords.scramble("hello world", list())), "Buzzwords should scramble text.")
	TEST_ASSERT(istext(codespeak.scramble("attack now", list())) && length(codespeak.scramble("attack now", list())), "Codespeak should generate a codephrase sentence.")

	var/mob/living/carbon/human/teacher = new /mob/living/carbon/human(T)
	var/mob/living/carbon/human/student = new /mob/living/carbon/human(T)
	TEST_ASSERT(teacher && student, "Language test humans did not create.")
	TEST_ASSERT(!(codespeak in teacher.languages), "Humans should not start knowing Codespeak.")

	var/obj/item/language_manual/manual = new(T)
	manual.language = /datum/language/codespeak
	manual.charges = 2
	manual.attack_self(teacher)
	TEST_ASSERT(codespeak in teacher.languages, "Reading a manual should teach its language.")
	TEST_ASSERT_EQUAL(manual.charges, 1, "Reading a manual should consume a charge.")
	manual.attack(student, teacher, BP_HEAD)
	TEST_ASSERT(codespeak in student.languages, "Beating another mob with a manual should teach the language.")
	TEST_ASSERT(QDELETED(manual), "A spent manual should be consumed.")
	var/obj/item/book/manual/spent_book = locate(/obj/item/book/manual) in T
	TEST_ASSERT(spent_book, "A spent manual should leave a random manual behind.")
	qdel(spent_book)

	var/mob/living/carbon/human/unlimited_student = new /mob/living/carbon/human(T)
	var/obj/item/language_manual/codespeak_manual/unlimited/deluxe = new(T)
	TEST_ASSERT(deluxe && deluxe.get_language_datum() == codespeak, "Deluxe codespeak manual should teach Codespeak.")
	deluxe.attack_self(unlimited_student)
	TEST_ASSERT(codespeak in unlimited_student.languages, "Deluxe codespeak manual should teach Codespeak.")
	TEST_ASSERT_EQUAL(deluxe.charges, -1, "Deluxe codespeak manual should not consume charges.")
	qdel(deluxe)

	var/obj/item/language_manual/random_human/random_manual = new(T)
	var/datum/language/random_language = random_manual.get_language_datum()
	TEST_ASSERT(random_language, "Random human language manual should select a valid language.")
	TEST_ASSERT(findtext(random_manual.name, random_language.name), "Random human language manual name should match its language.")
	qdel(random_manual)

	QDEL_IN(teacher, 1)
	QDEL_IN(student, 1)
	QDEL_IN(unlimited_student, 1)
	pass("Language manuals and additional languages passed all checks.")
	return 1

/datum/unit_test/zlevel_fall_onto_mob
	name = "Z-level: falling onto a mob does not loop with bump swapping"

/datum/unit_test/zlevel_fall_onto_mob/start_test()
	var/turf/simulated/open/open_t
	var/turf/floor_t
	for(var/turf/simulated/open/candidate in world)
		var/turf/below = GetBelow(candidate)
		if(!below || below.density || !isfloor(below))
			continue
		if(get_area(below) != get_area(candidate))
			continue
		if(locate(/obj/structure/stairs, below))
			continue
		var/blocked = FALSE
		for(var/atom/A in below)
			if(A.density)
				blocked = TRUE
				break
		if(blocked)
			continue
		open_t = candidate
		floor_t = below
		break
	if(!open_t || !floor_t)
		skip("No usable open/floor pair available for fall test.")
		return TRUE

	var/mob/living/carbon/human/faller = new /mob/living/carbon/human(floor_t)
	faller.status_flags |= GODMODE
	var/mob/living/simple_animal/friendly/scp131/eyepod = new(floor_t)
	faller.loc = open_t
	TEST_ASSERT(faller.z == floor_t.z + 1, "Test setup should put the faller on the open level above the landing.")
	TEST_ASSERT(!faller.can_swap_with(eyepod), "Mobs on different z-levels should never swap through bumping.")
	faller.handle_fall(floor_t)
	TEST_ASSERT(get_turf(faller) == floor_t, "A falling mob should land on the turf beneath the open space.")
	TEST_ASSERT(get_turf(eyepod) == floor_t && eyepod.z == floor_t.z, "A mob standing on the landing turf should not be moved up to the open level.")
	QDEL_IN(eyepod, 1)
	QDEL_IN(faller, 1)
	pass("Fall landing onto a mob resolves on the lower level without swapping across z-levels.")
	return 1

/datum/unit_test/zcopy_mimic_light_plane
	name = "Z-mimic: mimicked light fixtures do not render above the upper z-level lighting plane"

/datum/unit_test/zcopy_mimic_light_plane/start_test()
	var/turf/simulated/open/open_t
	var/turf/floor_t
	for(var/turf/simulated/open/candidate in world)
		var/turf/below = GetBelow(candidate)
		if(!below || below.density || !isfloor(below))
			continue
		if(get_area(below) != get_area(candidate))
			continue
		if(locate(/obj/structure/stairs, below))
			continue
		var/blocked = FALSE
		for(var/atom/A in below)
			if(A.density)
				blocked = TRUE
				break
		if(blocked)
			continue
		open_t = candidate
		floor_t = below
		break
	if(!open_t || !floor_t)
		skip("No usable open/floor pair available for z-mimic light test.")
		return TRUE

	var/obj/machinery/light/lamp = new(floor_t)
	lamp.on = TRUE
	lamp.update_icon(0)
	TEST_ASSERT(length(lamp.overlays) == 1, "Test light fixture should have one lit overlay.")
	var/image/source_overlay = lamp.overlays[1]
	TEST_ASSERT(source_overlay.plane == EFFECTS_ABOVE_LIGHTING_PLANE, "A lit fixture overlay should sit above the lighting plane on its own z-level.")

	open_t.update_mimic()
	SSzcopy.fire(FALSE, TRUE)
	var/atom/movable/openspace/overlay/mimic = lamp.bound_overlay
	TEST_ASSERT(mimic, "A light fixture under open space should receive a z-mimic overlay.")
	var/expected_plane = OPENTURF_MAX_PLANE - mimic.depth
	TEST_ASSERT(mimic.plane == expected_plane, "The mimic overlay should render on its depth plane.")
	TEST_ASSERT(length(mimic.overlays) == 1, "The mimic overlay should keep the fixture's lit overlay.")
	var/image/copied_overlay = mimic.overlays[1]
	TEST_ASSERT(copied_overlay.plane == expected_plane, "Copied fixture overlays should be rebased onto the mimic depth plane instead of rendering above the upper lighting.")
	TEST_ASSERT(copied_overlay.layer > mimic.layer, "Rebased fixture overlays should draw above the mimicked fixture sprite.")
	TEST_ASSERT(source_overlay.plane == EFFECTS_ABOVE_LIGHTING_PLANE, "Rebasing the mimic copy should not modify the source fixture overlay.")

	qdel(lamp)
	open_t.update_mimic()
	SSzcopy.fire(FALSE, TRUE)
	pass("Mimicked light fixture overlays are rebased onto the z-copy depth plane.")
	return 1

/datum/unit_test/foundation/custom_ka_modular_accelerator
	name = "FOUNDATION: Modular kinetic accelerator assembly, firing and mining"

/datum/unit_test/foundation/custom_ka_modular_accelerator/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for kinetic accelerator test.")

	var/tx = T.x
	var/ty = T.y
	var/tz = T.z
	var/orig_type = T.type
	var/turf/simulated/mineral/rock = T.ChangeTurf(/turf/simulated/mineral)
	TEST_ASSERT(istype(rock), "Mineral turf should be created for the kinetic mining test.")
	var/initial_rock_health = rock.rock_health
	TEST_ASSERT(initial_rock_health >= 10 && initial_rock_health <= 20, "Mineral turf should roll rock health between 10 and 20.")
	var/obj/item/projectile/kinetic/blast = new /obj/item/projectile/kinetic(rock)
	blast.mineral_damage = 5
	blast.strike_thing(rock)
	TEST_ASSERT_EQUAL(rock.rock_health, initial_rock_health - 5, "A kinetic blast should reduce rock health by its mining damage.")
	for(var/obj/effect/temp_visual/kinetic_blast/temp in range(1, rock))
		qdel(temp)
	qdel(blast)
	rock.kinetic_hit(rock.rock_health)
	var/turf/mined_turf = locate(tx, ty, tz)
	TEST_ASSERT(istype(mined_turf, /turf/simulated/floor/asteroid), "Depleted rock should be turned into asteroid floor.")
	mined_turf.ChangeTurf(orig_type)
	var/turf/base = locate(tx, ty, tz)
	TEST_ASSERT(istype(base), "Test turf should exist after restoring the original turf type.")

	var/mob/living/carbon/human/user = new /mob/living/carbon/human(base)
	TEST_ASSERT(user, "Kinetic accelerator test human did not create.")

	var/obj/item/gun/custom_ka/frame01/prebuilt/ka = new(base)
	TEST_ASSERT(istype(ka.installed_cell, /obj/item/custom_ka_upgrade/cells/cell01), "Class E accelerator should install a pump cell.")
	TEST_ASSERT(istype(ka.installed_barrel, /obj/item/custom_ka_upgrade/barrels/barrel01), "Class E accelerator should install a standard barrel.")
	TEST_ASSERT(istype(ka.installed_upgrade_chip, /obj/item/custom_ka_upgrade/upgrade_chips/focusing), "Class E accelerator should install a focusing chip.")
	TEST_ASSERT_EQUAL(ka.damage_increase, 25, "Class E accelerator damage total should match its installed parts.")
	TEST_ASSERT_EQUAL(ka.range_increase, 3, "Class E accelerator range total should match its installed parts.")
	TEST_ASSERT_EQUAL(ka.cost_increase, 1, "Class E accelerator shot cost should match its installed parts.")
	TEST_ASSERT_EQUAL(ka.aoe_increase, 1, "Class E accelerator blast radius should be at least 1.")
	TEST_ASSERT_EQUAL(ka.name, "custom kinetic accelerator", "Assembled accelerator should be named custom kinetic accelerator.")
	TEST_ASSERT(findtext(ka.official_name, "pump-recharging"), "Official designation should include the cell build name.")
	TEST_ASSERT(findtext(ka.official_name, "Standard"), "Official designation should include the barrel build name.")
	TEST_ASSERT(findtext(ka.official_name, "compact"), "Official designation should include the frame build name.")

	ka.installed_cell.stored_charge = ka.installed_cell.cell_increase
	TEST_ASSERT_EQUAL(ka.get_ammo(), 4, "A full pump cell should provide four shots.")
	var/obj/item/projectile/kinetic/shot = ka.consume_next_projectile()
	TEST_ASSERT(istype(shot, /obj/item/projectile/kinetic), "Accelerator should produce a kinetic projectile.")
	TEST_ASSERT_EQUAL(ka.installed_cell.stored_charge, 3, "Firing should consume one charge.")
	TEST_ASSERT_EQUAL(shot.range, 3, "Projectile range should match the accelerator range.")
	TEST_ASSERT_EQUAL(shot.aoe, 1, "Projectile blast radius should match the accelerator blast radius.")
	TEST_ASSERT_EQUAL(shot.mineral_damage, 25, "Projectile mining damage should match the accelerator damage.")
	TEST_ASSERT(shot.base_damage == 25 || shot.base_damage == 5, "Projectile base damage should match the accelerator damage or be reduced by atmosphere.")
	qdel(shot)

	var/obj/item/gun/custom_ka/frame01/fresh = new(base)
	var/obj/item/custom_ka_upgrade/cells/cell01/test_cell = new(base)
	fresh.attackby(test_cell, user)
	TEST_ASSERT(fresh.installed_cell == test_cell, "A power cell should install into an empty frame.")
	TEST_ASSERT(test_cell.loc == fresh, "An installed cell should be stored inside the accelerator.")
	TEST_ASSERT_EQUAL(fresh.get_ammo(), 0, "A drained pump cell should have no shots ready.")
	test_cell.pump_delay = 0
	test_cell.attack_self(user)
	TEST_ASSERT_EQUAL(test_cell.stored_charge, 1, "Pumping a pump cell should restore one charge.")
	TEST_ASSERT_EQUAL(fresh.get_ammo(), 1, "A single pumped charge should be reported as one shot.")
	var/obj/item/custom_ka_upgrade/barrels/barrel01/test_barrel = new(base)
	fresh.attackby(test_barrel, user)
	TEST_ASSERT(fresh.installed_barrel == test_barrel, "A barrel should install into a charged frame.")
	var/obj/item/custom_ka_upgrade/upgrade_chips/damage/test_chip = new(base)
	fresh.attackby(test_chip, user)
	TEST_ASSERT(fresh.installed_upgrade_chip == test_chip, "An upgrade chip should install into an assembled accelerator.")
	var/obj/item/wrench/test_wrench = new(base)
	fresh.attackby(test_wrench, user)
	TEST_ASSERT(isnull(fresh.installed_upgrade_chip), "A wrench should remove the upgrade chip first.")
	TEST_ASSERT_EQUAL(test_chip.loc, base, "A removed chip should drop on the user's turf.")
	fresh.attackby(test_wrench, user)
	TEST_ASSERT(isnull(fresh.installed_barrel), "A wrench should remove the barrel after the chip.")
	fresh.attackby(test_wrench, user)
	TEST_ASSERT(isnull(fresh.installed_cell), "A wrench should remove the cell last.")

	var/obj/item/custom_ka_upgrade/cells/loader/test_loader = new(base)
	var/obj/item/stack/material/phoron/test_sheet = new(base)
	test_sheet.amount = 3
	TEST_ASSERT(test_loader.attackby(test_sheet, user), "A phoron sheet should be accepted by a phoron loading cell.")
	TEST_ASSERT_EQUAL(test_loader.stored_charge, 100, "A phoron sheet should add its charge to the loading cell.")
	TEST_ASSERT_EQUAL(test_sheet.amount, 2, "The loading cell should consume one sheet.")
	var/obj/item/stack/material/uranium/wrong_sheet = new(base)
	TEST_ASSERT(!test_loader.attackby(wrong_sheet, user), "A loading cell should reject the wrong material.")
	qdel(wrong_sheet)
	qdel(test_sheet)
	qdel(test_loader)

	var/obj/item/custom_ka_upgrade/cells/cell04/recharge_cell = new(base)
	recharge_cell.on_update(null)
	TEST_ASSERT_EQUAL(recharge_cell.stored_charge, 3, "A uranium charging cell should recharge over time.")
	qdel(recharge_cell)

	var/obj/item/gun/custom_ka/frame04/illegal/illegal_ka = new(base)
	TEST_ASSERT(istype(illegal_ka.installed_cell, /obj/item/custom_ka_upgrade/cells/illegal), "Illegal accelerator should install an illegal cell.")
	TEST_ASSERT(istype(illegal_ka.installed_barrel, /obj/item/custom_ka_upgrade/barrels/illegal), "Illegal accelerator should install a laser barrel.")
	TEST_ASSERT(illegal_ka.installed_barrel.projectile_type == /obj/item/projectile/beam/midlaser, "Laser barrel should fire a laser beam projectile.")
	illegal_ka.emp_act(1)
	TEST_ASSERT(illegal_ka.is_emped, "EMP should mark an accelerator as disrupted.")
	illegal_ka.emag_act(1, user)
	TEST_ASSERT(illegal_ka.is_emagged, "Emagging should override accelerator safeties.")

	var/obj/item/kinetic_analyzer/analyzer = new(base)
	analyzer.afterattack(ka, user, TRUE)
	TEST_ASSERT(!QDELETED(analyzer), "A kinetic analyzer should survive scanning an accelerator.")
	qdel(analyzer)

	qdel(ka)
	qdel(illegal_ka)
	qdel(fresh)
	qdel(test_cell)
	qdel(test_barrel)
	qdel(test_chip)
	qdel(test_wrench)
	QDEL_IN(user, 1)
	pass("Modular kinetic accelerator assembly, firing and mining passed all checks.")
	return 1

/datum/unit_test/foundation/gun_ux_bundle
	name = "FOUNDATION: Firing pins, suppressor, ammo display, ammo piles and gun HUD actions"

/datum/unit_test/foundation/gun_ux_bundle/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for gun UX test.")
	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	TEST_ASSERT(user, "Gun UX test human did not create.")

	var/obj/item/gun/energy/egun = new(T)
	TEST_ASSERT(egun.needspin && istype(egun.pin, /obj/item/firing_pin), "Energy guns should spawn with an electronic firing pin.")
	TEST_ASSERT(egun.pin.pin_auth(user), "A default electronic firing pin should authorize the user.")
	TEST_ASSERT(egun.get_ammo() > 0, "Energy guns should report remaining shots.")
	var/obj/item/firing_pin/base_pin = egun.pin
	egun.pin = null
	qdel(base_pin)

	var/obj/item/firing_pin/dna/dpin = new(T)
	user.put_in_hands(dpin)
	TEST_ASSERT(egun.try_insert_pin(dpin, user), "A firing pin should insert into an empty pin slot.")
	TEST_ASSERT(egun.pin == dpin, "Inserted DNA pin should be installed in the gun.")
	TEST_ASSERT(!dpin.pin_auth(null), "An unlinked DNA pin should reject authorization.")
	dpin.auth_fail(user)
	TEST_ASSERT(dpin.pin_auth(user), "A DNA pin should DNA-link to the first user that fails authorization.")
	dpin.emag_act(1, user)
	TEST_ASSERT(dpin.emagged, "Emagging a firing pin should set its emagged flag.")

	var/obj/item/firing_pin/clown/cpin = new(T)
	user.put_in_hands(cpin)
	egun.attackby(cpin, user)
	TEST_ASSERT(egun.pin == cpin, "A force-replace pin should replace an installed firing pin.")
	TEST_ASSERT(cpin.loc == egun, "The replacement pin should be stored in the gun.")
	qdel(dpin)

	var/obj/item/ammo_display/display = new(T)
	user.put_in_hands(display)
	egun.attackby(display, user)
	TEST_ASSERT(egun.ammo_display == display, "An ammo display should attach to a compatible gun.")
	TEST_ASSERT(display.loc == egun, "An attached ammo display should be stored in the gun.")
	egun.detach_ammo_display(user)
	TEST_ASSERT(isnull(egun.ammo_display), "Detaching an ammo display should clear the gun's display.")
	user.drop_from_inventory(display)

	var/datum/firemode/test_mode = new /datum/firemode()
	test_mode.name = "stun"
	TEST_ASSERT_EQUAL(egun.get_firemode_action_icon(test_mode), "mode_stun", "Stun firemodes should map to the stun HUD icon.")
	test_mode.name = "full auto"
	TEST_ASSERT_EQUAL(egun.get_firemode_action_icon(test_mode), "mode_auto", "Full auto firemodes should map to the auto HUD icon.")
	test_mode.name = "3-round bursts"
	TEST_ASSERT_EQUAL(egun.get_firemode_action_icon(test_mode), "mode_burst", "Burst firemodes should map to the burst HUD icon.")
	test_mode.name = "shock"
	TEST_ASSERT_EQUAL(egun.get_firemode_action_icon(test_mode), "mode_stun", "Shock firemodes should map to the stun HUD icon.")
	test_mode.name = "single fire"
	TEST_ASSERT_EQUAL(egun.get_firemode_action_icon(test_mode), "mode_semi", "Single fire firemodes should map to the semi HUD icon.")
	qdel(test_mode)
	TEST_ASSERT(!egun.get_scope_action(), "Guns without a scope should not report a scope HUD action.")

	var/obj/item/gun/energy/taser/taser = new(T)
	var/datum/firemode/switched_mode = taser.firemode_switch_action(user)
	TEST_ASSERT(switched_mode && taser.firemodes[taser.sel_mode] == switched_mode, "The gun firemode action should switch and report the selected firemode.")
	qdel(taser)

	var/atom/movable/screen/gun_action/mode_button = new
	mode_button.icon_state = "mode_stun"
	var/list/static_bounds = mode_button.get_sprite_bounds()
	mode_button.icon_state = "fire mode"
	var/list/animated_bounds = mode_button.get_sprite_bounds()
	TEST_ASSERT(static_bounds && length(static_bounds) == 4 && animated_bounds && length(animated_bounds) == 4, "Gun HUD action sprites should report visible bounds.")
	TEST_ASSERT(static_bounds[2] != animated_bounds[2], "Gun HUD action icons have different bottom padding and placement should compensate vertically.")
	qdel(mode_button)

	var/obj/item/suppressor/supp = new(T)
	user.put_in_hands(supp)
	egun.attackby(supp, user)
	TEST_ASSERT(isnull(egun.suppressor), "Guns that do not support suppressors should reject them.")
	user.drop_from_inventory(supp)

	var/obj/item/gun/projectile/pgun = new(T)
	TEST_ASSERT(pgun.needspin && istype(pgun.pin, /obj/item/firing_pin), "Projectile guns should spawn with an electronic firing pin.")
	TEST_ASSERT(pgun.can_suppress, "Projectile guns should support suppressors.")
	user.put_in_hands(supp)
	pgun.attackby(supp, user)
	TEST_ASSERT(pgun.suppressor == supp, "A suppressor should attach to a compatible gun.")
	TEST_ASSERT(pgun.silenced, "An attached suppressor should silence the gun.")
	TEST_ASSERT_EQUAL(supp.loc, pgun, "An attached suppressor should be stored in the gun.")
	pgun.detach_suppressor(user)
	TEST_ASSERT(isnull(pgun.suppressor), "Detaching a suppressor should clear the gun's suppressor.")
	TEST_ASSERT(!pgun.silenced, "Detaching a suppressor should restore the gun's unsilenced state.")
	pgun.silenced = TRUE
	pgun.attackby(supp, user)
	pgun.detach_suppressor(user)
	TEST_ASSERT(pgun.silenced, "Detaching a suppressor should restore a gun's original silenced state.")
	pgun.silenced = FALSE
	user.drop_from_inventory(supp)

	var/obj/item/ammo_pile/shotgun_pellet/pile = new(T)
	TEST_ASSERT_EQUAL(length(pile.ammo), 5, "An ammo pile subtype should start with a full stack of rounds.")
	TEST_ASSERT(pile.ammo_type == /obj/item/ammo_casing/shotgun/pellet, "A shotgun pellet pile should hold pellet shells.")
	TEST_ASSERT(findtext(pile.name, "12g"), "An ammo pile should be named after its caliber.")
	var/obj/item/ammo_casing/shotgun/pellet/next_round = pile.get_next_ammo()
	TEST_ASSERT(istype(next_round, /obj/item/ammo_casing/shotgun/pellet), "An ammo pile should return its stored casing type.")
	pile.remove_ammo(T)
	TEST_ASSERT_EQUAL(length(pile.ammo), 4, "Removing a round should shrink the pile.")
	qdel(next_round)
	var/obj/item/ammo_casing/shotgun/pellet/extra_round = new(T)
	TEST_ASSERT(pile.attackby(extra_round, user), "A compatible live casing should be accepted by a live ammo pile.")
	TEST_ASSERT_EQUAL(length(pile.ammo), 5, "Adding a compatible casing should grow the pile.")
	pile.remove_ammo(T)
	var/obj/item/ammo_casing/shotgun/pellet/rounded = pile.ammo[1]
	pile.remove_ammo(T)
	qdel(rounded)
	var/obj/item/ammo_casing/shotgun/pellet/spent_round = new(T)
	spent_round.is_spent = TRUE
	pile.attackby(spent_round, user)
	TEST_ASSERT_EQUAL(length(pile.ammo), 3, "Spent casings should not be added to a pile of live rounds.")
	qdel(spent_round)
	qdel(pile)

	qdel(egun)
	qdel(pgun)
	qdel(supp)
	qdel(display)
	qdel(cpin)
	QDEL_IN(user, 1)
	pass("Firing pins, suppressors, ammo displays, ammo piles and gun HUD actions passed all checks.")
	return 1

/datum/unit_test/foundation/modular_laser_prototype
	name = "FOUNDATION: Modular laser assembly, prototype stats and disassembly"

/datum/unit_test/foundation/modular_laser_prototype/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for modular laser test.")
	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	TEST_ASSERT(user, "Modular laser test human did not create.")

	var/obj/item/laser_assembly/assembly = new(T)
	assembly.ready_to_craft = TRUE
	var/obj/item/laser_components/capacitor/cap = new(T)
	user.put_in_hands(cap)
	TEST_ASSERT(assembly.attackby(cap, user), "A capacitor should install into an empty assembly.")
	TEST_ASSERT_EQUAL(assembly.stage, 2, "Installing a capacitor should advance the assembly to stage 2.")
	TEST_ASSERT(assembly.capacitor == cap && cap.loc == assembly, "The capacitor should be stored in the assembly.")
	var/obj/item/laser_components/focusing_lens/lens = new(T)
	user.put_in_hands(lens)
	TEST_ASSERT(assembly.attackby(lens, user), "A focusing lens should install at stage 2.")
	TEST_ASSERT_EQUAL(assembly.stage, 3, "Installing a focusing lens should advance the assembly to stage 3.")
	var/obj/item/laser_components/modulator/mod = new(T)
	user.put_in_hands(mod)
	TEST_ASSERT(assembly.attackby(mod, user), "A modulator should complete the assembly.")
	TEST_ASSERT(QDELETED(assembly), "Completing the assembly should consume the assembly item.")
	var/obj/item/gun/energy/laser/prototype/proto = locate(/obj/item/gun/energy/laser/prototype) in T
	TEST_ASSERT(proto, "Completing an assembly should create a laser prototype.")
	TEST_ASSERT(proto.capacitor == cap && proto.focusing_lens == lens && proto.modulator == mod, "The prototype should hold its assembled components.")
	TEST_ASSERT_EQUAL(proto.projectile_type, /obj/item/projectile/beam, "A standard modulator should fire the standard beam projectile.")
	TEST_ASSERT_EQUAL(proto.get_ammo(), 5, "A standard capacitor should provide five shots.")
	TEST_ASSERT_EQUAL(proto.w_class, ITEM_SIZE_SMALL, "A small assembly should produce a small prototype.")
	TEST_ASSERT_EQUAL(proto.fire_delay, 5, "A standard capacitor should determine the fire delay.")
	TEST_ASSERT_EQUAL(proto.accuracy, 1, "A standard focusing lens should contribute its accuracy.")
	var/obj/item/projectile/shot = proto.consume_next_projectile()
	TEST_ASSERT(istype(shot, /obj/item/projectile/beam), "The prototype should produce a beam projectile.")
	TEST_ASSERT_EQUAL(shot.damage, 10, "The prototype projectile damage should match the capacitor and modulator stats.")
	TEST_ASSERT_EQUAL(proto.get_ammo(), 4, "Firing should consume one shot from the prototype power supply.")
	qdel(shot)

	var/obj/item/screwdriver/disassembler = new(T)
	user.put_in_hands(disassembler)
	proto.attackby(disassembler, user)
	TEST_ASSERT(QDELETED(proto), "Using a screwdriver on a prototype should disassemble it.")
	var/obj/item/laser_assembly/disassembled = locate(/obj/item/laser_assembly) in T
	TEST_ASSERT(disassembled, "Disassembling a small prototype should produce a small assembly.")
	TEST_ASSERT(cap.loc == T && lens.loc == T && mod.loc == T, "Disassembling should drop the prototype components.")
	user.drop_from_inventory(disassembler)
	qdel(disassembler)
	qdel(disassembled)
	qdel(cap)
	qdel(lens)
	qdel(mod)

	var/obj/item/laser_assembly/medium/assembly2 = new(T)
	assembly2.ready_to_craft = TRUE
	var/obj/item/laser_components/modifier/scope/scope_mod = new(T)
	user.put_in_hands(scope_mod)
	TEST_ASSERT(assembly2.attackby(scope_mod, user), "A modifier should install into an assembly.")
	TEST_ASSERT(length(assembly2.gun_mods) == 1, "The assembly should track installed modifiers.")
	var/obj/item/laser_components/capacitor/reinforced/cap2 = new(T)
	user.put_in_hands(cap2)
	assembly2.attackby(cap2, user)
	var/obj/item/laser_components/focusing_lens/sniper/lens2 = new(T)
	user.put_in_hands(lens2)
	assembly2.attackby(lens2, user)
	var/obj/item/laser_components/modulator/taser/mod2 = new(T)
	user.put_in_hands(mod2)
	assembly2.attackby(mod2, user)
	var/obj/item/gun/energy/laser/prototype/proto2 = locate(/obj/item/gun/energy/laser/prototype) in T
	TEST_ASSERT(proto2, "The medium assembly should create a laser prototype.")
	TEST_ASSERT_EQUAL(proto2.origin_chassis, 2, "The prototype should remember its medium chassis.")
	TEST_ASSERT_EQUAL(proto2.item_state, "medium_3", "A medium prototype should use the medium sprite state.")
	TEST_ASSERT_EQUAL(proto2.projectile_type, /obj/item/projectile/beam/stun, "A TASER modulator should fire the stun beam projectile.")
	TEST_ASSERT_EQUAL(proto2.zoomdevicename, "proto-scope", "A telescopic sight modifier should add a scope.")
	TEST_ASSERT_EQUAL(proto2.scope_zoom, 2, "A telescopic sight modifier should enable zoom.")
	TEST_ASSERT(/obj/item/gun/proc/scope in proto2.verbs, "A telescopic sight modifier should grant the scope verb.")
	TEST_ASSERT_EQUAL(length(proto2.gun_mods), 1, "The prototype should retain its installed modifier.")
	TEST_ASSERT(proto2.gun_mods[1] == scope_mod && scope_mod.loc == proto2, "The prototype should hold the scope modifier.")
	TEST_ASSERT_EQUAL(proto2.w_class, ITEM_SIZE_NORMAL, "A medium assembly should produce a normal-sized prototype.")
	TEST_ASSERT_EQUAL(proto2.get_ammo(), 5, "A reinforced capacitor should provide five shots through the TASER modulator.")
	qdel(proto2)
	qdel(cap2)
	qdel(lens2)
	qdel(mod2)
	qdel(scope_mod)
	QDEL_IN(user, 1)
	pass("Modular laser assembly, prototype stats and disassembly passed all checks.")
	return 1

/datum/unit_test/foundation/xenoarch_predefined_artifact
	name = "FOUNDATION: Predefined xenoarchaeology artifact statue"

/datum/unit_test/foundation/xenoarch_predefined_artifact/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for predefined artifact test.")
	var/obj/machinery/artifact/predefined/hungry_statue/statue = new(T)
	TEST_ASSERT(statue, "Predefined hungry statue did not create.")
	TEST_ASSERT_EQUAL(statue.icon_num, 14, "The hungry statue should use predefined artifact icon number 14.")
	TEST_ASSERT_EQUAL(statue.icon_state, "ano140", "The hungry statue should start with the inactive statue icon.")
	TEST_ASSERT("ano140" in icon_states(statue.icon), "The xenoarchaeology icon file should contain ano140.")
	TEST_ASSERT("ano141" in icon_states(statue.icon), "The xenoarchaeology icon file should contain ano141.")
	TEST_ASSERT(istype(statue.my_effect, /datum/artifact_effect/animate_anomaly), "The hungry statue should have the animate anomaly primary effect.")
	TEST_ASSERT(istype(statue.secondary_effect, /datum/artifact_effect/vampire), "The hungry statue should have the vampire secondary effect.")
	TEST_ASSERT(statue.my_effect.trigger, "The hungry statue primary effect should have a trigger.")
	TEST_ASSERT(statue.secondary_effect.trigger, "The hungry statue secondary effect should have a trigger.")
	TEST_ASSERT_EQUAL(statue.icon_num, 14, "Predefined artifact icon number should not be randomized.")
	var/obj/machinery/artifact/predefined/plain_artifact = new(T)
	TEST_ASSERT(plain_artifact, "Predefined artifact base type did not create.")
	TEST_ASSERT(istype(plain_artifact.my_effect, /datum/artifact_effect), "A plain predefined artifact should still roll a random effect.")
	qdel(plain_artifact)
	qdel(statue)
	pass("Predefined xenoarchaeology artifact statue passed all checks.")
	return 1

/datum/unit_test/foundation/battle_monsters_card_game
	name = "FOUNDATION: Battle Monsters collectible card game"

/datum/unit_test/foundation/battle_monsters_card_game/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for Battle Monsters test.")
	TEST_ASSERT(SSbattle_monsters, "Battle Monsters subsystem should exist.")
	TEST_ASSERT(length(SSbattle_monsters.monster_elements) > 0, "Battle Monsters element pool should be populated.")
	TEST_ASSERT(length(SSbattle_monsters.monster_roots) > 0, "Battle Monsters monster pool should be populated.")
	TEST_ASSERT(length(SSbattle_monsters.monster_titles) > 0, "Battle Monsters title pool should be populated.")
	TEST_ASSERT(length(SSbattle_monsters.traps) > 0, "Battle Monsters trap pool should be populated.")
	TEST_ASSERT(length(SSbattle_monsters.spells) > 0, "Battle Monsters spell pool should be populated.")

	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	TEST_ASSERT(user, "Battle Monsters test human did not create.")

	var/obj/item/battle_monsters/card/card = SSbattle_monsters.CreateCard("fire,human_male,no_title", T)
	TEST_ASSERT(istype(card), "Creating a monster card should return a Battle Monsters card.")
	TEST_ASSERT(card.prefix_datum && card.prefix_datum.id == "fire", "A monster card should use its requested element.")
	TEST_ASSERT(card.root_datum && card.root_datum.id == "human_male", "A monster card should use its requested monster.")
	TEST_ASSERT(card.suffix_datum && card.suffix_datum.id == "no_title", "A monster card should use its requested title.")
	TEST_ASSERT(card.facedown && card.icon_state == "back", "A new card should start face down.")
	TEST_ASSERT("back" in icon_states(card.icon), "The card icon file should contain the card back state.")
	TEST_ASSERT("front_r_1" in icon_states(card.icon), "The card icon file should contain the front card frame state.")
	card.flip_card(user)
	TEST_ASSERT(!card.facedown, "Flipping a card should reveal it.")
	TEST_ASSERT(findtext(card.icon_state, "front_r_"), "A revealed card should use a front frame icon state.")
	var/formatted = SSbattle_monsters.FormatMonsterText(SSbattle_monsters.GetMonsterFormatting(), card.prefix_datum, card.root_datum, card.suffix_datum)
	TEST_ASSERT(findtext(formatted, "ATK:") && findtext(formatted, "DEF:"), "Formatted monster card text should include attack and defense stats.")

	var/obj/item/battle_monsters/card/spell_card = SSbattle_monsters.CreateCard("spell_type,draw3,no_title", T)
	TEST_ASSERT(istype(spell_card), "Creating a spell card should return a Battle Monsters card.")
	TEST_ASSERT(spell_card.spell_datum && spell_card.spell_datum.id == "draw3", "A spell card should use its requested spell.")
	qdel(spell_card)
	var/obj/item/battle_monsters/card/trap_card = SSbattle_monsters.CreateCard("trap_type,slip,no_title", T)
	TEST_ASSERT(istype(trap_card), "Creating a trap card should return a Battle Monsters card.")
	TEST_ASSERT(trap_card.trap_datum && trap_card.trap_datum.id == "slip", "A trap card should use its requested trap.")
	qdel(trap_card)

	var/obj/item/battle_monsters/wrapped/basic/pack = new(T)
	user.put_in_hands(pack)
	pack.attack_self(user)
	TEST_ASSERT(QDELETED(pack), "Unwrapping a booster pack should consume the pack.")
	var/obj/item/battle_monsters/deck/deck = user.get_active_hand()
	TEST_ASSERT(istype(deck, /obj/item/battle_monsters/deck), "Unwrapping a booster pack should place a deck in the user's hand.")
	TEST_ASSERT_EQUAL(length(deck.stored_card_names), 7, "A basic booster pack should generate seven cards.")
	user.drop_from_inventory(deck)
	deck.take_card(user)
	var/obj/item/battle_monsters/card/drawn = user.get_active_hand()
	TEST_ASSERT(istype(drawn, /obj/item/battle_monsters/card), "Drawing a card from a deck should place a card in a free hand.")
	TEST_ASSERT_EQUAL(length(deck.stored_card_names), 6, "Drawing a card should remove it from the deck.")
	qdel(drawn)
	qdel(deck)

	user.drop_from_inventory(card)
	var/obj/item/battle_monsters/card/second_card = SSbattle_monsters.CreateCard("fire,human_male,no_title", T)
	card.attackby(second_card, user)
	TEST_ASSERT(QDELETED(card) && QDELETED(second_card), "Combining two cards should consume the cards into a hand.")
	var/obj/item/battle_monsters/deck/hand_deck = locate(/obj/item/battle_monsters/deck) in T
	TEST_ASSERT(hand_deck, "Combining two cards should create a deck at their location.")
	TEST_ASSERT_EQUAL(length(hand_deck.stored_card_names), 2, "A hand made from two cards should hold two cards.")
	qdel(hand_deck)

	var/obj/structure/dueling_table/table = new(T)
	var/obj/item/battle_monsters/card/played_card = SSbattle_monsters.CreateCard("fire,human_male,no_title", T)
	TEST_ASSERT(table.attackby(played_card, user, "icon-x=16;icon-y=16"), "A dueling table should accept a card played onto it.")
	TEST_ASSERT_EQUAL(played_card.loc, T, "A card played on a dueling table should be placed on its turf.")
	TEST_ASSERT_EQUAL(played_card.layer, table.layer + 0.1, "A card played on a dueling table should render over the table.")
	TEST_ASSERT_EQUAL(played_card.pixel_x, 2, "A card played on a dueling table should snap to the clicked grid.")
	qdel(played_card)
	qdel(table)
	QDEL_IN(user, 1)
	pass("Battle Monsters collectible card game passed all checks.")
	return 1

/datum/unit_test/foundation/fishing_rods_nets_and_water
	name = "FOUNDATION: Fishing rods, nets and fishable water turfs"

/datum/unit_test/foundation/fishing_rods_nets_and_water/start_test()
	var/turf/original_turf = get_safe_turf()
	TEST_ASSERT(original_turf, "No safe turf for fishing test.")
	var/tx = original_turf.x
	var/ty = original_turf.y
	var/tz = original_turf.z
	var/orig_type = original_turf.type
	var/turf/simulated/floor/beach/water/water = original_turf.ChangeTurf(/turf/simulated/floor/beach/water)
	TEST_ASSERT(istype(water), "Could not create a water turf for the fishing test.")

	var/mob/living/carbon/human/user = new /mob/living/carbon/human(water)
	TEST_ASSERT(user, "Fishing test human did not create.")

	var/obj/item/material/fishing_rod/rod = new(water)
	TEST_ASSERT(rod, "Fishing rod did not create.")
	TEST_ASSERT(rod.strung, "A crude fishing rod should start strung.")
	TEST_ASSERT_EQUAL(rod.icon_state, "fishing_rod", "A crude fishing rod should use its rod icon state.")
	TEST_ASSERT("fishing_rod_string" in icon_states(rod.icon), "The weapon icon file should contain the fishing rod string state.")

	var/obj/item/wirecutters/cutters = new(water)
	rod.attackby(cutters, user)
	TEST_ASSERT(!rod.strung, "Wirecutters should cut a fishing rod string.")
	user.drop_from_inventory(cutters)
	qdel(cutters)

	user.put_in_hands(rod)
	var/obj/item/reagent_containers/food/snacks/bait = new(water)
	rod.attackby(bait, user)
	TEST_ASSERT(rod.Bait == bait && bait.loc == rod, "Food bait should be attached to the fishing rod.")
	TEST_ASSERT(rod.toolspeed <= 0.75, "Attaching food bait should speed up fishing.")
	rod.consume_bait()
	TEST_ASSERT(isnull(rod.Bait) && QDELETED(bait), "Consuming bait should delete it and clear the rod's bait.")

	rod.strung = TRUE
	water.fishing = new /datum/fishing_water()
	water.fishing.min_fishing_time = 0
	water.fishing.max_fishing_time = 0
	water.fishing.fishing_loot = list("rare" = 1)
	water.fishing.rare_fish_list = list(/mob/living/simple_animal/aquatic/fish/carp = 1)
	TEST_ASSERT(water.attackby(rod, user), "Casting a fishing rod on water should be accepted.")
	var/mob/living/simple_animal/aquatic/fish/carp/caught_carp = locate(/mob/living/simple_animal/aquatic/fish/carp) in water
	TEST_ASSERT(caught_carp, "Fishing with a prepared rare fish list should spawn a carp.")
	TEST_ASSERT(!rod.cast && !water.fishing.being_fished, "A completed cast should clear the rod and water busy flags.")
	TEST_ASSERT(water.fishing.last_fished > 0, "A successful fishing attempt should set the fishing cooldown timestamp.")

	var/obj/item/material/fishing_net/net = new(water)
	var/mob/living/simple_animal/aquatic/fish/net_fish = new(water)
	net.afterattack(net_fish, user, TRUE)
	TEST_ASSERT_EQUAL(net_fish.loc, net, "A fishing net should capture an accepted fish mob.")
	TEST_ASSERT_EQUAL(net.icon_state, "net_full", "A filled fishing net should use its full icon state.")
	TEST_ASSERT_EQUAL(net.reach, 1, "A filled fishing net should have reduced reach.")
	TEST_ASSERT_EQUAL(net.slowdown, 1, "A filled fishing net should be heavier.")
	net.attack_self(user)
	TEST_ASSERT_EQUAL(net_fish.loc, water, "Activating a filled fishing net should release its catch.")
	TEST_ASSERT_EQUAL(net.icon_state, "net", "An emptied fishing net should return to its empty icon state.")
	TEST_ASSERT_EQUAL(net.reach, 2, "An emptied fishing net should restore its reach.")
	TEST_ASSERT_EQUAL(net.slowdown, 0.5, "An emptied fishing net should restore its weight.")

	var/turf/unsimulated_beach = locate(tx, ty, tz)
	if(unsimulated_beach)
		unsimulated_beach.ChangeTurf(orig_type)
	qdel(net_fish)
	qdel(caught_carp)
	qdel(net)
	qdel(rod)
	QDEL_IN(user, 1)
	pass("Fishing rods, nets and fishable water turfs passed all checks.")
	return 1

/datum/unit_test/foundation/barber_tools_and_wig
	name = "FOUNDATION: Barber scissors, razor blade and wig"

/datum/unit_test/foundation/barber_tools_and_wig/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for barber test.")
	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	var/mob/living/carbon/human/target = new /mob/living/carbon/human(T)
	TEST_ASSERT(user && target, "Barber test humans did not create.")

	var/list/hair_styles = target.generate_valid_hairstyles()
	TEST_ASSERT(length(hair_styles), "The target should have valid hairstyles.")
	var/new_hair = null
	for(var/hair_style in hair_styles)
		if(hair_style != target.h_style)
			new_hair = hair_style
			break
	TEST_ASSERT(new_hair, "The target should have an alternative hairstyle.")

	var/obj/item/scissors/scissors = new(T)
	TEST_ASSERT(scissors, "Scissors did not create.")
	TEST_ASSERT(scissors.apply_haircut(target, user, new_hair), "Scissors should cut the target's hair.")
	TEST_ASSERT_EQUAL(target.h_style, new_hair, "The target's hair should change to the chosen style.")
	TEST_ASSERT(scissors.apply_haircut(target, user, "Definitely Not A Hairstyle") == FALSE, "Invalid hairstyles should be rejected.")
	TEST_ASSERT_EQUAL(scissors.icon_state, "scissors", "Scissors should use the scissors sprite.")

	var/obj/item/clothing/head/helmet/hat = new(T)
	target.head = hat
	hat.forceMove(target)
	var/old_hair = target.h_style
	TEST_ASSERT(scissors.apply_haircut(target, user, target.h_style) == FALSE, "Headgear covering hair should block haircuts.")
	TEST_ASSERT_EQUAL(target.h_style, old_hair, "Blocked haircuts should not change hair.")
	target.head = null
	qdel(hat)

	var/list/facial_styles = target.generate_valid_facial_hairstyles()
	TEST_ASSERT(length(facial_styles), "The target should have valid facial hairstyles.")
	var/new_facial = null
	for(var/f_style in facial_styles)
		if(f_style != target.f_style)
			new_facial = f_style
			break
	TEST_ASSERT(new_facial, "The target should have an alternative facial hairstyle.")
	var/obj/item/razor_blade/razor = new(T)
	TEST_ASSERT(razor, "Razor blade did not create.")
	TEST_ASSERT(razor.apply_shave(target, user, new_facial), "A razor should shave the target's facial hair.")
	TEST_ASSERT_EQUAL(target.f_style, new_facial, "The target's facial hair should change to the chosen style.")
	TEST_ASSERT(razor.apply_shave(target, user, "Definitely Not A Facial Style") == FALSE, "Invalid facial hairstyles should be rejected.")
	qdel(razor)

	var/obj/item/clothing/head/wig/wig = new(T)
	var/current_hair = target.h_style
	var/alt_hair = null
	for(var/hair_style in hair_styles)
		if(hair_style != current_hair)
			alt_hair = hair_style
			break
	TEST_ASSERT(alt_hair, "The target should have another alternative hairstyle for wig testing.")
	wig.wig_style = alt_hair
	wig.equipped(target, slot_head)
	TEST_ASSERT_EQUAL(target.h_style, alt_hair, "Wearing a wig should apply its stored hairstyle.")
	wig.dropped(target)
	TEST_ASSERT_EQUAL(target.h_style, current_hair, "Removing a wig should restore the previous hairstyle.")

	qdel(wig)
	qdel(scissors)
	QDEL_IN(user, 1)
	QDEL_IN(target, 1)
	pass("Barber scissors, razor blade and wig passed all checks.")
	return 1

/datum/unit_test/foundation/dartboard_lawn_darts
	name = "FOUNDATION: Dartboard and lawn darts"

/datum/unit_test/foundation/dartboard_lawn_darts/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for dartboard test.")
	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	var/obj/structure/dartboard/board = new(T)
	TEST_ASSERT(istype(board), "Dartboard did not create.")
	TEST_ASSERT("dartboard" in icon_states(board.icon), "The small games icon file should contain the dartboard state.")
	var/obj/item/dart/dart = new(T)
	TEST_ASSERT("dart" in icon_states(dart.icon), "The small games icon file should contain the dart state.")
	TEST_ASSERT(board.attackby(dart, user), "A dartboard should accept a thrown dart.")
	TEST_ASSERT_EQUAL(board.darts_thrown, 1, "Scoring a dart should count one thrown dart.")
	TEST_ASSERT(board.last_score >= 1 && board.last_score <= 60, "A dart score should be between 1 and 60.")
	TEST_ASSERT_EQUAL(board.total_score, board.last_score, "The first dart should set the total score.")
	TEST_ASSERT_EQUAL(dart.loc, T, "The dart should drop on the dartboard's turf after scoring.")
	var/first_total = board.total_score
	board.score_dart(dart, user)
	TEST_ASSERT_EQUAL(board.darts_thrown, 2, "Scoring a second dart should increment the dart count.")
	TEST_ASSERT_EQUAL(board.total_score, first_total + board.last_score, "Scoring a second dart should add to the total score.")
	var/obj/item/storage/box/darts/box = new(T)
	TEST_ASSERT(istype(box), "Lawn darts box did not create.")
	TEST_ASSERT_EQUAL(length(box.contents), 3, "A lawn darts box should contain three darts.")
	TEST_ASSERT(locate(/obj/item/dart) in box, "A lawn darts box should hold dart items.")
	qdel(box)
	qdel(dart)
	qdel(board)
	QDEL_IN(user, 1)
	pass("Dartboard and lawn darts passed all checks.")
	return 1

/datum/unit_test/foundation/go_board_and_yacht_dice
	name = "FOUNDATION: Go board, go stones and yacht dice sheet"

/datum/unit_test/foundation/go_board_and_yacht_dice/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for go board test.")
	var/obj/item/goboard/board = new(T)
	TEST_ASSERT(istype(board), "Go board did not create.")
	TEST_ASSERT("goboard" in icon_states(board.icon), "The small games icon file should contain the go board state.")
	TEST_ASSERT("stone_black" in icon_states(board.icon), "The small games icon file should contain the black stone state.")
	TEST_ASSERT("stone_white" in icon_states(board.icon), "The small games icon file should contain the white stone state.")

	TEST_ASSERT(board.place_stone(1, "black"), "Placing a black stone on the go board should succeed.")
	TEST_ASSERT_EQUAL(board.stones["1"], "black", "The placed stone should be recorded at its intersection.")
	TEST_ASSERT_EQUAL(board.remove_stone(1), "black", "Removing a stone should return its color.")
	TEST_ASSERT(!board.stones["1"], "Removed stones should be cleared from the board.")
	board.place_stone(2, "white")
	board.place_stone(3, "black")
	TEST_ASSERT_EQUAL(length(board.stones), 2, "The go board should track multiple placed stones.")

	var/obj/item/gostone/black/black_stone = new(T)
	var/obj/item/gostone/white/white_stone = new(T)
	TEST_ASSERT_EQUAL(black_stone.stone_color, "black", "Black stones should report the black color.")
	TEST_ASSERT_EQUAL(white_stone.stone_color, "white", "White stones should report the white color.")
	TEST_ASSERT_EQUAL(black_stone.icon_state, "stone_black", "Black stones should use the black stone sprite.")
	TEST_ASSERT_EQUAL(white_stone.icon_state, "stone_white", "White stones should use the white stone sprite.")

	var/obj/item/storage/box/gostones/box = new(T)
	TEST_ASSERT(locate(/obj/item/gostone/black) in box, "The go stone box should contain black stones.")
	TEST_ASSERT(locate(/obj/item/gostone/white) in box, "The go stone box should contain white stones.")

	var/obj/item/paper/yachtdice/sheet = new(T)
	TEST_ASSERT(istype(sheet), "Yacht dice sheet did not create.")
	TEST_ASSERT(length(sheet.info) > 0, "The yacht dice sheet should start with scorecard content.")
	TEST_ASSERT(sheet.fields > 0, "The yacht dice sheet should have writable score fields.")
	TEST_ASSERT(findtext(sheet.info, "Yacht"), "The yacht dice sheet should include a Yacht category.")

	qdel(sheet)
	qdel(box)
	qdel(black_stone)
	qdel(white_stone)
	qdel(board)
	pass("Go board, go stones and yacht dice sheet passed all checks.")
	return 1

/datum/unit_test/foundation/aquarium_fishkeeping
	name = "FOUNDATION: Aquarium and fishkeeping"

/datum/unit_test/foundation/aquarium_fishkeeping/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for aquarium test.")
	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	TEST_ASSERT(user, "Aquarium test human did not create.")

	var/obj/structure/aquarium/aquarium = new(T)
	TEST_ASSERT(istype(aquarium), "Aquarium did not create.")
	TEST_ASSERT("aquarium_base" in icon_states(aquarium.icon), "Aquarium icon file should contain the base state.")
	TEST_ASSERT("aquarium_glass" in icon_states(aquarium.icon), "Aquarium icon file should contain the glass state.")

	var/obj/item/fish/goldfish/fish = new(T)
	TEST_ASSERT(istype(fish), "Goldfish did not create.")
	TEST_ASSERT("goldfish" in icon_states(fish.icon), "Aquarium icon file should contain the goldfish state.")
	TEST_ASSERT_EQUAL(fish.required_fluid_type, AQUARIUM_FLUID_FRESHWATER, "Goldfish should require freshwater.")
	TEST_ASSERT_EQUAL(fish.stable_population, 3, "Goldfish should have a stable population of three.")
	TEST_ASSERT(aquarium.attackby(fish, user), "An aquarium should accept a fish.")
	TEST_ASSERT_EQUAL(fish.loc, aquarium, "An inserted fish should be stored in the aquarium.")
	TEST_ASSERT(fish.proper_environment(), "A goldfish should be comfortable in default aquarium conditions.")

	var/obj/item/fish_feed/feed = new(T)
	fish.last_feeding = 0
	TEST_ASSERT(aquarium.attackby(feed, user), "An aquarium should accept fish feed.")
	TEST_ASSERT(fish.last_feeding > 0, "Feeding an aquarium should update the fish feeding timestamp.")

	var/obj/item/fish/goldfish/second_fish = new(T)
	aquarium.attackby(second_fish, user)
	fish.last_feeding = world.time
	second_fish.last_feeding = world.time
	fish.last_breeding = world.time - fish.breeding_timeout - 1
	second_fish.last_breeding = world.time - second_fish.breeding_timeout - 1
	fish.health = initial(fish.health)
	second_fish.health = initial(second_fish.health)
	aquarium.allow_breeding = TRUE
	fish.try_to_reproduce()
	var/goldfish_count = 0
	for(var/obj/item/fish/goldfish/existing in aquarium.contents)
		goldfish_count++
	TEST_ASSERT(goldfish_count >= 3, "Breeding two goldfish in a breeding aquarium should create a new goldfish.")

	aquarium.fluid_type = AQUARIUM_FLUID_SALTWATER
	TEST_ASSERT(!fish.proper_environment(), "A goldfish should not tolerate saltwater.")
	fish.adjust_health(0)
	TEST_ASSERT_EQUAL(fish.status, FISH_DEAD, "A fish reduced to zero health should die.")
	aquarium.fluid_type = AQUARIUM_FLUID_FRESHWATER

	var/obj/item/fish/goldfish/cased_fish = new(T)
	var/obj/item/storage/fish_case/case = new(T)
	TEST_ASSERT(case.attackby(cased_fish, user), "A fish case should accept a fish.")
	TEST_ASSERT(case.contained_fish == cased_fish && cased_fish.in_stasis, "A fish inside a stasis case should be held in stasis.")
	TEST_ASSERT_EQUAL(cased_fish.loc, case, "A cased fish should be stored in the case.")
	case.attack_self(user)
	TEST_ASSERT(isnull(case.contained_fish) && !cased_fish.in_stasis, "Releasing a fish case should remove the fish from stasis.")
	TEST_ASSERT(cased_fish.loc != case, "Releasing a fish case should remove the fish from the case.")

	var/obj/item/storage/fish_case/random/freshwater/random_case = new(T)
	TEST_ASSERT(random_case.contained_fish, "A random freshwater fish case should contain a fish.")
	TEST_ASSERT(random_case.contained_fish.in_stasis, "A random fish case should hold its fish in stasis.")
	TEST_ASSERT(random_case.contained_fish.required_fluid_type == AQUARIUM_FLUID_FRESHWATER || random_case.contained_fish.required_fluid_type == AQUARIUM_FLUID_ANADROMOUS, "A freshwater fish case should contain a freshwater-compatible fish.")

	var/obj/item/aquarium_kit/kit = new(T)
	var/aquarium_count_before = 0
	for(var/obj/structure/aquarium/A in T)
		aquarium_count_before++
	kit.attack_self(user)
	var/aquarium_count_after = 0
	for(var/obj/structure/aquarium/A in T)
		aquarium_count_after++
	TEST_ASSERT_EQUAL(aquarium_count_after, aquarium_count_before + 1, "Using an aquarium kit should build a new aquarium.")
	TEST_ASSERT(QDELETED(kit), "Using an aquarium kit should consume it.")

	var/obj/item/book/fish_catalog/catalog = new(T)
	TEST_ASSERT(istype(catalog), "Fish catalog did not create.")

	qdel(catalog)
	qdel(random_case)
	qdel(case)
	qdel(cased_fish)
	qdel(feed)
	qdel(second_fish)
	qdel(fish)
	for(var/obj/structure/aquarium/A in T)
		qdel(A)
	QDEL_IN(user, 1)
	pass("Aquarium and fishkeeping passed all checks.")
	return 1

/datum/unit_test/foundation/clothing_booth
	name = "FOUNDATION: Clothing booth outfits and payment"

/datum/unit_test/foundation/clothing_booth/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for clothing booth test.")
	var/mob/living/carbon/human/user = new /mob/living/carbon/human(T)
	var/obj/machinery/clothingbooth/booth = new(T)
	TEST_ASSERT(istype(booth), "Clothing booth did not create.")
	TEST_ASSERT(length(booth.outfits) >= 7, "Clothing booth should populate its outfit catalogue.")
	var/datum/clothingbooth_outfit/security/security_outfit = null
	for(var/datum/clothingbooth_outfit/outfit in booth.outfits)
		if(istype(outfit, /datum/clothingbooth_outfit/security))
			security_outfit = outfit
			break
	TEST_ASSERT(security_outfit, "Clothing booth should include a security outfit.")

	var/obj/item/spacecash/bundle/c10/cash = new(T)
	cash.worth = 25
	TEST_ASSERT(booth.attackby(cash, user), "A clothing booth should accept cash.")
	TEST_ASSERT_EQUAL(booth.credits, 25, "Inserting cash should add its worth to the booth credits.")
	TEST_ASSERT(QDELETED(cash), "Inserted cash should be consumed.")

	booth.everything_is_free = FALSE
	booth.credits = 0
	TEST_ASSERT(booth.purchase_outfit(security_outfit, user) == FALSE, "A booth without enough credits should not dispense an outfit.")
	TEST_ASSERT_EQUAL(booth.credits, 0, "Failed purchases should not alter credits.")

	var/uniforms_before = 0
	for(var/obj/item/clothing/under/rank/security/uniform in T)
		uniforms_before++
	booth.credits = security_outfit.price
	TEST_ASSERT(booth.purchase_outfit(security_outfit, user), "A booth with enough credits should dispense an outfit.")
	TEST_ASSERT_EQUAL(booth.credits, 0, "A successful purchase should deduct the outfit price.")
	var/uniforms_after = 0
	for(var/obj/item/clothing/under/rank/security/uniform in T)
		uniforms_after++
	TEST_ASSERT_EQUAL(uniforms_after, uniforms_before + 1, "Purchasing an outfit should spawn its clothing items on the booth turf.")

	booth.emag_act(1, user)
	TEST_ASSERT(booth.everything_is_free, "Emagging a clothing booth should enable free dispensing.")
	booth.credits = 0
	TEST_ASSERT(booth.purchase_outfit(security_outfit, user), "A free-mode booth should dispense outfits without credits.")

	for(var/obj/item/clothing/under/rank/security/uniform in T)
		qdel(uniform)
	for(var/obj/item/clothing/gloves/thick/gloves in T)
		qdel(gloves)
	for(var/obj/item/clothing/shoes/black/shoes in T)
		qdel(shoes)
	qdel(booth)
	QDEL_IN(user, 1)
	pass("Clothing booth outfits and payment passed all checks.")
	return 1

/datum/unit_test/foundation/material_statues
	name = "FOUNDATION: Material and decorative statues"

/datum/unit_test/foundation/material_statues/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for material statue test.")
	var/obj/structure/statue/base_statue = new(T)
	TEST_ASSERT_EQUAL(base_statue.icon_state, "human_male", "The base statue should retain its map-compatible icon state.")
	qdel(base_statue)
	var/area/statue_area = get_area(T)
	var/beauty_before = statue_area.total_beauty

	var/obj/structure/statue/gold/hos/gold_statue = new(T)
	TEST_ASSERT(istype(gold_statue), "Gold marshal statue did not create.")
	TEST_ASSERT_EQUAL(gold_statue.icon_state, "hos", "Gold marshal statue should use its designated icon state.")
	TEST_ASSERT("hos" in icon_states(gold_statue.icon), "Statue icon file should contain the hos state.")
	TEST_ASSERT("nuke" in icon_states(gold_statue.icon), "Statue icon file should contain the nuke state.")
	TEST_ASSERT("marx" in icon_states(gold_statue.icon), "Statue icon file should contain the marx state.")
	TEST_ASSERT(statue_area.total_beauty >= beauty_before + gold_statue.impressiveness, "Statues should contribute area beauty through the beauty element.")

	var/obj/structure/statue/sandstone/venus/venus = new(T)
	TEST_ASSERT(istype(venus), "Large venus statue did not create.")
	TEST_ASSERT_EQUAL(venus.icon_state, "venus", "Venus statue should use the venus icon state.")
	TEST_ASSERT("venus" in icon_states('icons/obj/statuelarge.dmi'), "Large statue icon file should contain the venus state.")

	var/obj/structure/statue/elder_atmosian/elder = new(T)
	TEST_ASSERT(istype(elder), "Elder Atmosian statue did not create.")
	TEST_ASSERT_EQUAL(elder.impressiveness, 100, "Elder Atmosian statue should have a high impressiveness value.")

	qdel(elder)
	qdel(venus)
	qdel(gold_statue)
	pass("Material and decorative statues passed all checks.")
	return 1

/datum/unit_test/foundation/scp_containment_lighting_recovery
	name = "FOUNDATION: Contained SCPs do not trigger or strand breach lighting"

/datum/unit_test/foundation/scp_containment_lighting_recovery/start_test()
	if(!GLOB.zone_lighting_controllers || !length(GLOB.zone_lighting_controllers))
		init_zone_lighting_controllers()
	var/datum/zone_lighting_controller/C = get_zone_lighting_controller("testzone")
	TEST_ASSERT(C, "Test zone lighting controller should exist.")
	C.breach_mode = FALSE
	C.breach_phase = 1
	C.current_color = C.get_default_color()
	C.current_brightness = C.get_default_brightness()
	C.current_range = C.get_default_range()
	C.target_color = C.current_color
	C.target_brightness = C.current_brightness
	C.target_range = C.current_range
	trigger_zone_breach_lighting("testzone")
	TEST_ASSERT(C.breach_mode && C.target_color == "#8b0000", "Breach lighting should enter breach mode.")
	C.next_breach_check = 0
	C.Process()
	TEST_ASSERT(!C.breach_mode, "Breach lighting should restore when its zone has no active breach.")
	var/list/expected_profile = C.get_security_light_profile(scp_current_security_tag())
	TEST_ASSERT(C.target_color == expected_profile["color"], "Restored lighting should use the current security profile.")

	var/area/zone_area
	for(var/area/area_candidate in world)
		if(istype(area_candidate, /area/site53/uhcz/scp1507containment))
			zone_area = area_candidate
			break
	TEST_ASSERT(zone_area, "SCP-1507 containment area should exist on the map.")
	if(zone_area)
		var/turf/zone_turf
		for(var/turf/candidate_turf in zone_area.contents)
			if(!candidate_turf.density)
				zone_turf = candidate_turf
				break
		TEST_ASSERT(zone_turf, "SCP-1507 containment area should contain a floor turf.")
		if(zone_turf)
			var/mob/living/simple_animal/hostile/retaliate/scp1507/contained_scp = new(zone_turf)
			TEST_ASSERT(contained_scp.scp_containment_system, "Contained test SCP should have a containment system.")
			var/datum/scp_containment_system/CS = contained_scp.scp_containment_system
			TEST_ASSERT(CS.in_containment(), "SCP placed in its containment area should count as contained.")
			var/datum/zone_lighting_controller/hcz = get_zone_lighting_controller(SCP_ZONE_HCZ)
			hcz.breach_mode = FALSE
			CS.containment_integrity = 0
			CS.containment_state = CONTAINMENT_STATE_CRITICAL
			CS.progress_containment()
			TEST_ASSERT(CS.containment_state != CONTAINMENT_STATE_BREACHED, "A contained SCP should not enter the breached state from observation drain.")
			TEST_ASSERT(CS.containment_integrity > 0, "A contained SCP should begin recovering containment integrity.")
			TEST_ASSERT(!hcz.breach_mode, "A contained SCP should not trigger zone breach lighting.")
			TEST_ASSERT(!contained_scp.SCP.research || contained_scp.SCP.research.containment_status != SCP_BREACHED, "A contained SCP should not be marked breached in research records.")
			qdel(contained_scp)
	pass("Contained SCPs do not trigger or strand breach lighting.")
	return 1

/datum/unit_test/foundation/painting_gallery
	name = "FOUNDATION: Canvas painting, gallery frames, and persistent paintings"

/datum/unit_test/foundation/painting_gallery/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for painting test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.ckey = "utpainter"
	H.real_name = "Test Painter"
	H.name = "Test Painter"
	var/obj/item/paint_palette/palette = new /obj/item/paint_palette(T)
	H.put_in_active_hand(palette)
	TEST_ASSERT(H.get_active_hand() == palette, "Palette should be held in the active hand.")
	var/obj/item/canvas/canvas = new /obj/item/canvas(T)
	TEST_ASSERT_EQUAL(canvas.width, 11, "Default canvas should be 11x11.")
	TEST_ASSERT(canvas.painting_metadata && canvas.painting_metadata.title == "Untitled Artwork", "New canvas should start with default metadata.")
	var/datum/tgui/mock_ui = new(H, canvas, "Canvas")
	TEST_ASSERT(canvas.tgui_data(H)["paint_tool_color"] == palette.current_color, "Canvas data should report the held palette color.")
	TEST_ASSERT(canvas.tgui_act("paint", list("data" = list(list("x" = 1, "y" = 1))), mock_ui, GLOB.default_tgui_state), "Painting an intersection should succeed.")
	TEST_ASSERT_EQUAL(canvas.grid[1][1], palette.current_color, "Painting should write the tool color into the grid.")
	TEST_ASSERT_EQUAL(canvas.painting_metadata.medium, "Oil on canvas", "Palette painting should set the oil medium.")
	TEST_ASSERT(canvas.used, "Painting should mark the canvas as used.")
	TEST_ASSERT(canvas.tgui_act("select_color", list("selected_color" = "#ff0000"), mock_ui, GLOB.default_tgui_state), "Selecting a palette color should succeed.")
	TEST_ASSERT_EQUAL(palette.current_color, "#ff0000", "Palette color selection should update the tool color.")
	TEST_ASSERT(canvas.tgui_act("paint", list("data" = list(list("x" = 11, "y" = 11))), mock_ui, GLOB.default_tgui_state), "Painting a second intersection should succeed.")
	TEST_ASSERT_EQUAL(canvas.grid[11][11], "#ff0000", "Second stroke should use the selected color.")
	TEST_ASSERT(islist(canvas.tgui_data(H)["paint_tool_palette"]) && length(canvas.tgui_data(H)["paint_tool_palette"]) == length(palette.colors), "Canvas data should expose palette colors.")
	qdel(mock_ui)

	var/obj/structure/sign/painting/library/frame = new(T)
	var/obj/structure/sign/painting/library/loaded_frame = new(T)
	frame.persistence_id = "unittest_gallery"
	loaded_frame.persistence_id = "unittest_gallery"
	var/obj/item/canvas/saved_canvas = new(T)
	saved_canvas.finalized = TRUE
	saved_canvas.painting_metadata.title = "Unit Test Painting"
	saved_canvas.painting_metadata.creator_name = "Test Painter"
	saved_canvas.painting_metadata.creation_date = time2text(world.realtime)
	saved_canvas.painting_metadata.creation_round_id = game_id
	saved_canvas.grid[1][1] = "#102030"
	saved_canvas.grid[2][2] = "#405060"
	saved_canvas.used = TRUE
	saved_canvas.generate_proper_overlay()
	TEST_ASSERT(saved_canvas.icon_generated && saved_canvas.generated_icon, "Finalized canvas should generate an icon overlay.")
	TEST_ASSERT(frame.frame_canvas(H, saved_canvas), "Gallery frame should accept a finalized canvas.")
	TEST_ASSERT(frame.current_canvas == saved_canvas && saved_canvas.loc == frame, "Framed canvas should be stored in the frame.")
	frame.save_persistent()
	var/datum/painting/test_painting = saved_canvas.painting_metadata
	TEST_ASSERT(test_painting.md5, "Saved painting should have an md5 identifier.")
	TEST_ASSERT(test_painting in SSpersistent_paintings.paintings, "Saved painting should be tracked by the gallery subsystem.")
	var/png_path = "data/paintings/images/[test_painting.md5].png"
	TEST_ASSERT(fexists(png_path), "Saving a gallery painting should write its png file.")
	TEST_ASSERT(loaded_frame.load_persistent(), "Gallery frame should load a saved painting with matching persistence tag.")
	TEST_ASSERT(loaded_frame.current_canvas, "Loaded frame should contain a canvas.")
	if(loaded_frame.current_canvas)
		TEST_ASSERT(loaded_frame.current_canvas.painting_metadata.title == "Unit Test Painting", "Loaded painting should restore its title metadata.")
		TEST_ASSERT_EQUAL(loaded_frame.current_canvas.grid[1][1], saved_canvas.grid[1][1], "Loaded painting should restore its grid pixels.")
		TEST_ASSERT(loaded_frame.current_canvas.generated_icon, "Loaded canvas should have a generated icon.")
		qdel(loaded_frame.current_canvas)
	var/datum/paintings_manager/manager = new(H)
	var/list/admin_data = manager.tgui_data(H)
	TEST_ASSERT(islist(admin_data["paintings"]) && length(admin_data["paintings"]) >= 1, "Painting admin panel should expose saved paintings.")
	qdel(manager)

	var/test_md5 = test_painting.md5
	qdel(frame)
	qdel(loaded_frame)
	SSpersistent_paintings.paintings -= test_painting
	SSpersistent_paintings.deleted_paintings_md5s |= test_md5
	SSpersistent_paintings.save_to_file()
	SSpersistent_paintings.deleted_paintings_md5s -= test_md5
	SSpersistent_paintings.cache_paintings()
	if(fexists(png_path))
		fdel(file(png_path))
	if(fexists("data/paintings/images/temp_painting.png"))
		fdel(file("data/paintings/images/temp_painting.png"))
	qdel(saved_canvas)
	qdel(canvas)
	qdel(palette)
	QDEL_IN(H, 1)
	pass("Canvas painting, gallery frames, and persistent paintings work.")
	return 1

/datum/unit_test/foundation/restaurant_venue
	name = "FOUNDATION: Restaurant venue robots, seating, orders, and payment"

/datum/unit_test/foundation/restaurant_venue/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for restaurant test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.ckey = "utdiner"
	H.real_name = "Diner Tester"
	H.name = "Diner Tester"
	var/obj/machinery/restaurant_portal/restaurant/portal = new(T)
	TEST_ASSERT(portal.linked_venue && portal.linked_venue.restaurant_portal == portal, "Restaurant portal should link to the restaurant venue.")
	var/datum/venue/restaurant/venue = portal.linked_venue
	TEST_ASSERT(venue && length(venue.customer_types), "Restaurant venue should define customer types.")
	var/obj/item/holosign_creator/robot_seat/restaurant/placer = new(T)
	TEST_ASSERT(placer.holosign_type == /obj/structure/holosign/robot_seat/restaurant, "Restaurant seating placer should create restaurant seats.")
	var/obj/structure/holosign/robot_seat/restaurant/seat = new(T, placer)
	TEST_ASSERT(seat.linked_venue == venue, "Restaurant seat should link to the restaurant venue.")
	TEST_ASSERT(length(venue.linked_seats) == 1, "Restaurant seat should register with the venue.")
	venue.open()
	TEST_ASSERT(venue.open, "Venue should open.")
	var/mob/living/simple_animal/robot_customer/customer = venue.create_new_customer()
	TEST_ASSERT(customer, "Venue should create a robot customer.")
	TEST_ASSERT(customer.attending_venue == venue && customer.customer_info, "Customer should be bound to the venue and customer type.")
	TEST_ASSERT(customer.wanted_item, "Customer should place an order.")
	TEST_ASSERT(customer.my_seat == seat, "Customer should claim an available seat.")
	TEST_ASSERT(venue.linked_seats[seat] == customer, "Seat should be occupied by the customer.")
	TEST_ASSERT(customer.order_price > 0, "Customer order should have a price.")
	var/ordered_price = customer.order_price
	var/obj/item/pen/wrong_item = new(T)
	TEST_ASSERT(customer.attackby(wrong_item, H), "Customer should handle being offered a wrong item.")
	TEST_ASSERT(!QDELETED(wrong_item), "Wrong items should not be consumed.")
	TEST_ASSERT(venue.customers_served == 0, "Wrong items should not count as served.")
	qdel(wrong_item)
	var/obj/item/reagent_containers/food/snacks/ordered_food = new customer.wanted_item(T)
	TEST_ASSERT(ordered_food, "Ordered food should instantiate.")
	TEST_ASSERT(customer.attackby(ordered_food, H), "Customer should accept its ordered food.")
	TEST_ASSERT(QDELETED(ordered_food), "Ordered food should be consumed.")
	TEST_ASSERT(venue.customers_served == 1, "Fulfilling an order should increment customers served.")
	TEST_ASSERT(venue.total_income == ordered_price, "Fulfilling an order should add its price to venue income.")
	TEST_ASSERT(QDELETED(customer), "A served customer should leave.")
	TEST_ASSERT(venue.linked_seats[seat] == null, "Served customer should free its seat.")
	var/cash_found = 0
	for(var/obj/item/spacecash/bundle/payment in T)
		cash_found += payment.worth
		qdel(payment)
	TEST_ASSERT(cash_found == ordered_price, "Served order should pay out cash on the customer's turf.")
	var/mob/living/simple_animal/robot_customer/impatient = venue.create_new_customer()
	TEST_ASSERT(impatient, "Venue should create a second robot customer.")
	impatient.patience_deadline = world.time - 1
	impatient.Life()
	TEST_ASSERT(QDELETED(impatient), "An impatient customer should leave without an order.")
	TEST_ASSERT(venue.linked_seats[seat] == null, "Impatient customer should free its seat.")
	venue.close()
	TEST_ASSERT(!venue.open, "Venue should close.")
	qdel(seat)
	qdel(portal)
	qdel(placer)
	QDEL_IN(H, 1)
	pass("Restaurant venue robots, seating, orders, and payment work.")
	return 1

/datum/unit_test/foundation/chemicompiler
	name = "FOUNDATION: ChemiCompiler VM, reservoirs, transfer, heating, and isolation"

/datum/unit_test/foundation/chemicompiler/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for ChemiCompiler test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	H.ckey = "utcompiler"
	H.real_name = "Compiler Tester"
	H.name = "Compiler Tester"
	var/obj/item/device/chemicompiler/compiler = new(T)
	TEST_ASSERT(compiler.executor && compiler.executor.core, "Portable ChemiCompiler should initialize a VM.")
	var/datum/chemicompiler_executor/E = compiler.executor
	TEST_ASSERT_EQUAL(E.core.max_reservoir, 6, "Portable ChemiCompiler should expose six reservoirs.")
	TEST_ASSERT_EQUAL(length(E.get_ui_data()["reservoirs"]), 6, "Portable ChemiCompiler UI data should report six reservoirs.")
	var/obj/item/reagent_containers/glass/beaker/source = new(T)
	var/obj/item/reagent_containers/glass/beaker/dest = new(T)
	var/obj/item/reagent_containers/glass/beaker/iso_target = new(T)
	source.reagents.add_reagent(/datum/reagent/water, 30)
	H.put_in_active_hand(source)
	TEST_ASSERT(E.execute_ui_act("reservoir", list("index" = 0), H), "Clicking an empty reservoir should accept a held container.")
	TEST_ASSERT(E.reservoirs[1] == source && source.loc == compiler, "Source beaker should be stored in reservoir 1.")
	H.put_in_active_hand(dest)
	TEST_ASSERT(E.execute_ui_act("reservoir", list("index" = 1), H), "Clicking a second empty reservoir should accept a held container.")
	TEST_ASSERT(E.reservoirs[2] == dest && dest.loc == compiler, "Destination beaker should be stored in reservoir 2.")
	TEST_ASSERT(E.get_ui_data()["reservoirs"][1] == "30/60", "Reservoir status should show the source volume.")
	TEST_ASSERT(E.get_ui_data()["reservoirs"][2] == "0/60", "Reservoir status should show the destination volume.")
	var/transfer_prog = "+>++>++++++++++<<}>)>'@"
	TEST_ASSERT(!E.execute_ui_act("updateInputValue", list("value" = transfer_prog), H), "Updating input should not request a UI refresh.")
	TEST_ASSERT(E.execute_ui_act("save", list("index" = 0), H), "Saving a program to slot 1 should succeed.")
	TEST_ASSERT(islist(E.core.cbf[1]) && length(E.core.cbf[1]) > 0, "Saved slot should compile instructions.")
	TEST_ASSERT(E.execute_ui_act("run", list("index" = 0), H), "Running slot 1 should succeed.")
	TEST_ASSERT(E.core.running, "VM should be running after a run command.")
	var/guard = 0
	while(E.process_tick() && guard < 20)
		guard++
	TEST_ASSERT(!E.core.running, "VM should halt after finishing the program.")
	TEST_ASSERT_EQUAL(round(source.reagents.total_volume, 0.1), 20, "Transfer program should leave 20 units in the source.")
	TEST_ASSERT_EQUAL(round(dest.reagents.total_volume, 0.1), 10, "Transfer program should move 10 units into the target.")
	TEST_ASSERT_EQUAL(E.core.sx, 1, "VM should retain source register value.")
	TEST_ASSERT_EQUAL(E.core.tx, 2, "VM should retain target register value.")
	TEST_ASSERT_EQUAL(E.core.ax, 10, "VM should retain amount register value.")
	TEST_ASSERT(E.execute_ui_act("load", list("index" = 0), H), "Loading saved slot should succeed.")
	TEST_ASSERT_EQUAL(E.core.output, transfer_prog, "Loaded program text should match saved text.")
	var/pluses = ""
	for(var/i = 1 to 110)
		pluses += "+"
	var/heat_prog = "+}>)>" + pluses + "'$"
	E.execute_ui_act("updateInputValue", list("value" = heat_prog), H)
	E.execute_ui_act("save", list("index" = 1), H)
	TEST_ASSERT(E.execute_ui_act("run", list("index" = 1), H), "Running the heat program should succeed.")
	guard = 0
	while(E.process_tick() && guard < 40)
		guard++
	TEST_ASSERT(!E.core.running, "Heat program should finish over multiple heating ticks.")
	TEST_ASSERT(round(source.temperature - T0C, 0.1) == 110, "Heat program should bring the source beaker to 110C.")
	source.reagents.add_reagent(/datum/reagent/sugar, 5)
	H.put_in_active_hand(iso_target)
	TEST_ASSERT(E.execute_ui_act("reservoir", list("index" = 2), H), "Third reservoir should accept the isolation target beaker.")
	TEST_ASSERT(E.reservoirs[3] == iso_target, "Isolation target beaker should be stored in reservoir 3.")
	var/isolate_prog = "+>+++>+++++++>+<<<}>)>'>#"
	E.execute_ui_act("updateInputValue", list("value" = isolate_prog), H)
	E.execute_ui_act("save", list("index" = 2), H)
	TEST_ASSERT(E.execute_ui_act("run", list("index" = 2), H), "Running the isolate program should succeed.")
	guard = 0
	while(E.process_tick() && guard < 20)
		guard++
	TEST_ASSERT(!E.core.running, "Isolate program should halt.")
	TEST_ASSERT_EQUAL(round(source.reagents.get_reagent_amount(/datum/reagent/water), 0.1), 13, "Isolation should remove seven units of water from the source.")
	TEST_ASSERT_EQUAL(round(iso_target.reagents.get_reagent_amount(/datum/reagent/water), 0.1), 7, "Isolation should place seven units of water in the target.")
	TEST_ASSERT_EQUAL(round(iso_target.reagents.get_reagent_amount(/datum/reagent/sugar), 0.1), 0, "Isolation should not transfer the other reagent.")
	TEST_ASSERT_EQUAL(round(source.reagents.get_reagent_amount(/datum/reagent/sugar), 0.1), 5, "Isolation should leave the other reagent in the source.")
	E.execute_ui_act("updateInputValue", list("value" = "~"), H)
	E.execute_ui_act("save", list("index" = 5), H)
	TEST_ASSERT(E.core.buttons[6] == 0, "A program containing ~ should be protected from loading.")
	TEST_ASSERT(islist(E.core.cbf[6]), "A protected program should still be compiled for running.")
	qdel(compiler)
	qdel(source)
	qdel(dest)
	qdel(iso_target)
	QDEL_IN(H, 1)
	pass("ChemiCompiler VM, reservoirs, transfer, heating, and isolation work.")
	return 1

/datum/unit_test/foundation/reagent_precipitation_and_interdictor
	name = "FOUNDATION: Reagent precipitation controller and spatial interdictor"

/datum/unit_test/foundation/reagent_precipitation_and_interdictor/start_test()
	var/turf/outdoor = get_space_turf()
	TEST_ASSERT(outdoor, "No space turf available for precipitation test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(outdoor)
	H.ckey = "utprecip"
	H.real_name = "Rain Tester"
	H.name = "Rain Tester"
	var/datum/weather/chemical_rain/W = new /datum/weather/chemical_rain
	W.z = H.z
	W.precip_cooldown = 0
	W.precip_pool_depth = 50
	TEST_ASSERT(SSweather.get_weather_type("Chemical Rain") == /datum/weather/chemical_rain, "Chemical Rain should be selectable weather.")
	TEST_ASSERT(length(W.precip_reagents) == 1, "Chemical Rain should carry a reagent payload.")
	GLOB.active_interdictors = list()
	W.reagent_precipitation_tick(list(H))
	TEST_ASSERT(H.getFireLoss() > 0, "Acid precipitation should burn an unprotected mob.")
	TEST_ASSERT(H.getFireLoss() <= 20, "Acid precipitation should deal moderate touch damage per contact.")
	W.precipitation_contact_turf(outdoor)
	var/obj/effect/fluid/F = outdoor.return_fluid()
	TEST_ASSERT(F, "Reagent precipitation should pool fluid on outside turfs.")
	TEST_ASSERT(round(F.fluid_amount) > 0, "Pooled precipitation fluid should have depth.")
	TEST_ASSERT(W.precip_color, "Reagent precipitation should derive a particle/fluid color from its payload.")
	qdel(F)

	var/turf/adjacent = get_step(outdoor, EAST) || get_step(outdoor, NORTH) || get_step(outdoor, WEST) || get_step(outdoor, SOUTH)
	TEST_ASSERT(adjacent, "Could not find a turf adjacent to the test space turf.")
	var/mob/living/carbon/human/protected_mob = new /mob/living/carbon/human(adjacent)
	protected_mob.ckey = "utprecip2"
	protected_mob.real_name = "Shielded Tester"
	protected_mob.name = "Shielded Tester"
	var/obj/machinery/interdictor/interdictor = new(adjacent)
	TEST_ASSERT(interdictor.cell && interdictor.cell.maxcharge > 0, "Spatial interdictor should start with a capacitor.")
	interdictor.active = TRUE
	interdictor.interdict_range = 5
	GLOB.active_interdictors |= interdictor
	TEST_ASSERT(is_interdicted(adjacent, "weather"), "Active interdictor should cover turfs in range for weather.")
	TEST_ASSERT(is_interdicted(protected_mob, "electrical"), "Active interdictor should cover electrical phenomena in range.")
	TEST_ASSERT(!is_interdicted(protected_mob, "not_a_category"), "Interdictor should ignore categories outside its list.")
	interdictor.interdict_range = 0
	TEST_ASSERT(!is_interdicted(H, "weather"), "Interdictor range should gate coverage.")
	interdictor.interdict_range = 5
	TEST_ASSERT(is_interdicted(H, "weather"), "Interdictor should cover nearby turfs within range.")
	W.reagent_precipitation_tick(list(protected_mob))
	TEST_ASSERT(protected_mob.getFireLoss() == 0, "Interdictor should shield mobs from reagent precipitation.")
	var/obj/effect/fluid/protected_fluid = adjacent.return_fluid()
	TEST_ASSERT(!protected_fluid, "Interdictor should prevent precipitation pooling in its field.")
	interdictor.turn_off(FALSE)
	TEST_ASSERT(!interdictor.active && !(interdictor in GLOB.active_interdictors), "Turning off the interdictor should clear its active state.")
	TEST_ASSERT(!is_interdicted(adjacent, "weather"), "Inactive interdictor should not interdict.")
	qdel(interdictor)
	QDEL_IN(H, 1)
	QDEL_IN(protected_mob, 1)
	pass("Reagent precipitation controller and spatial interdictor work.")
	return 1

/datum/unit_test/foundation/vending_tilting_and_restocking
	name = "FOUNDATION: Vending tilting, crushing and restocking"

/datum/unit_test/foundation/vending_tilting_and_restocking/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for vending test.")
	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	var/obj/machinery/vending/vendor = new /obj/machinery/vending(T)
	TEST_ASSERT(vendor.tiltable && vendor.squish_damage == 75 && vendor.crit_chance == 15, "Vending machine should have tilting defaults.")
	TEST_ASSERT(!vendor.tilted, "Vending machine should start upright.")

	var/obj/item/pen/thing = new(T)
	TEST_ASSERT(!vendor.can_load_item(thing, H, FALSE), "Vending machine should reject unsupported items.")
	var/datum/stored_items/vending_products/record = new /datum/stored_items/vending_products(vendor, /obj/item/pen, "pen", 0)
	vendor.product_records |= record
	TEST_ASSERT(vendor.can_load_item(thing, H, FALSE), "Vending machine should accept stock items.")
	H.put_in_hands(thing)
	TEST_ASSERT(vendor.attempt_to_stock(thing, H), "Inserting a stock item should succeed.")
	TEST_ASSERT(thing.loc == vendor, "Stock item should be stored in the vending machine.")

	var/brute_before = H.getBruteLoss()
	var/crush_result = vendor.tilt(H)
	TEST_ASSERT(vendor.tilted && vendor.tilted_rotation, "Tilting the vending machine onto a mob should tip it over.")
	TEST_ASSERT(vendor.layer == ABOVE_HUMAN_LAYER, "Tilted vending machine should draw above humans.")
	TEST_ASSERT(crush_result & SUCCESSFULLY_CRUSHED_MOB, "Tilting onto a mob should report crushing the mob.")
	TEST_ASSERT(H.getBruteLoss() > brute_before, "Crushing should damage the mob.")

	vendor.untilt(H)
	TEST_ASSERT(!vendor.tilted && vendor.layer == initial(vendor.layer), "Righting should restore vendor orientation and layer.")
	TEST_ASSERT(vendor.apply_crit_crush(VENDOR_CRUSH_CRIT_PIN, H), "Pin crit should pin a living target under the vendor.")
	TEST_ASSERT(vendor.buckled_mob == H, "Pinned target should be buckled to the vendor.")
	vendor.untilt(H)
	TEST_ASSERT(!vendor.buckled_mob, "Righting the vendor should release pinned mobs.")

	var/turf_contents_before = length(T.contents)
	TEST_ASSERT(vendor.apply_crit_crush(VENDOR_CRUSH_CRIT_GLASSCANDY, H), "Glass candy crit should apply to a carbon target.")
	TEST_ASSERT(length(T.contents) > turf_contents_before, "Glass candy crit should spawn shards.")

	var/obj/structure/bed/chair/chair = new(T)
	TEST_ASSERT(!check_atom_crushable(chair), "Chairs should not be crushable.")
	qdel(chair)

	var/contents_before_freebie = length(T.contents)
	vendor.freebie(2)
	TEST_ASSERT(length(T.contents) > contents_before_freebie, "Freebie should dispense product items from stock.")

	qdel(vendor)
	QDEL_IN(H, 1)
	pass("Vending tilting, crushing and restocking work.")
	return 1

/datum/unit_test/foundation/request_manager_and_reta
	name = "FOUNDATION: Request manager and RETA temporary access"

/datum/unit_test/foundation/request_manager_and_reta/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for request/RETA test.")

	var/datum/request_manager/manager = new
	var/datum/request/first_request = manager.request_for_ckey("testuser", "Test User", REQUEST_PRAYER, "please help", null)
	TEST_ASSERT(first_request && first_request.id > 0, "Request manager should create a request with an id.")
	TEST_ASSERT(manager.requests_by_id["[first_request.id]"] == first_request, "Requests should be tracked by id.")
	TEST_ASSERT(first_request in manager.requests["testuser"], "Requests should be tracked by owner ckey.")
	var/request_id = first_request.id
	manager.remove_request(first_request)
	TEST_ASSERT(isnull(manager.requests_by_id["[request_id]"]), "Removing a request should clear its id lookup.")
	qdel(manager)

	TEST_ASSERT(reta_get_user_department_by_name("Engineering Director's Office") == "Engineering", "RETA should map engineering console departments.")
	TEST_ASSERT(reta_get_user_department_by_name("CDZ Medical Area") == "Medical", "RETA should map medical console departments.")
	TEST_ASSERT(reta_get_user_department_by_name("D-Class Primary Security Post") == "Security", "RETA should map security console departments.")
	TEST_ASSERT(isnull(reta_get_user_department_by_name("Unknown Department")), "Unrecognized department names should not map to a RETA department.")

	var/mob/living/carbon/human/H = new /mob/living/carbon/human(T)
	var/obj/item/card/id/plain = new(T)
	H.put_in_hands(plain)
	TEST_ASSERT(plain.grant_reta_access("Medical", 300), "RETA should grant temporary access to a card.")
	TEST_ASSERT(ACCESS_MEDICAL in plain.access, "RETA grant should add department access flags.")
	TEST_ASSERT(plain.has_reta_access(ACCESS_MEDICAL), "RETA card should report temporary access.")
	TEST_ASSERT(plain.has_reta_access_for_dept("Medical"), "RETA card should report temporary department access.")
	TEST_ASSERT(plain in GLOB.reta_active_cards, "Granted card should be tracked in active cards.")
	plain.clear_reta_access_for_dept("Medical")
	TEST_ASSERT(!(ACCESS_MEDICAL in plain.access), "Clearing RETA access should remove temporary flags.")
	TEST_ASSERT(!plain.has_any_reta_access(), "Cleared card should not report temporary access.")
	TEST_ASSERT(!(plain in GLOB.reta_active_cards), "Cleared card should be removed from active cards.")

	GLOB.reta_cooldown = list()
	reta_set_cooldown("Security", "Medical", 1 MINUTE)
	TEST_ASSERT(reta_on_cooldown("Security", "Medical"), "RETA cooldown should block repeated calls.")

	GLOB.reta_active_grants = list("Medical" = list("Security" = world.time + 1 MINUTE))
	var/obj/item/card/id/doctor/doctor_card = new(T)
	TEST_ASSERT(reta_get_id_dept_flags(doctor_card) & MED, "Medical job cards should resolve medical department flags.")
	TEST_ASSERT(doctor_card.has_reta_access(ACCESS_SECURITY), "Active RETA grants should apply to newly created department cards.")
	doctor_card.clear_reta_access()
	cleanup_expired_reta_grant("Medical", "Security")
	TEST_ASSERT(!GLOB.reta_active_grants["Medical"], "Cleanup should remove expired active grants.")
	GLOB.reta_cooldown = list()
	GLOB.reta_active_cards = list()

	qdel(plain)
	qdel(doctor_card)
	QDEL_IN(H, 1)
	pass("Request manager and RETA temporary access work.")
	return 1

/datum/unit_test/foundation/buildmode_extra_submodes
	name = "FOUNDATION: Extra build mode submodes and map export"

/datum/unit_test/foundation/buildmode_extra_submodes/start_test()
	var/turf/T = get_safe_turf()
	TEST_ASSERT(T, "No safe turf for buildmode test.")
	var/obj/item/pen/test_pen = new(T)
	test_pen.name = "test pen"

	var/list/modes = subtypesof(/datum/build_mode)
	TEST_ASSERT(/datum/build_mode/map_export in modes, "Map export build mode should exist.")
	TEST_ASSERT(/datum/build_mode/mapgen in modes, "Map generator build mode should exist.")
	TEST_ASSERT(/datum/build_mode/outfit in modes, "Outfit build mode should exist.")
	TEST_ASSERT(/datum/build_mode/tweakcomps in modes, "Component tweaker build mode should exist.")
	TEST_ASSERT(/datum/build_mode/smite in modes, "Smite build mode should exist.")

	var/map_text = write_map(T.x, T.y, T.z, T.x, T.y, T.z, ALL)
	var/area/export_area = get_area(T)
	var/area_type_string = export_area ? "[export_area.type]" : ""
	var/pen_type_string = "[test_pen.type]"
	TEST_ASSERT(length(map_text) > 0, "Map export writer should produce DMM text.")
	TEST_ASSERT(findtext(map_text, "[T.type]"), "Map export should include the exported turf type.")
	TEST_ASSERT(length(area_type_string) && findtext(map_text, area_type_string), "Map export should include the area type.")
	TEST_ASSERT(findtext(map_text, pen_type_string), "Map export should include objects when object saving is enabled.")
	var/no_obj_map = write_map(T.x, T.y, T.z, T.x, T.y, T.z, SAVE_TURFS|SAVE_AREAS)
	TEST_ASSERT(!findtext(no_obj_map, pen_type_string), "Map export should respect disabled object saving.")
	TEST_ASSERT(sanitize_map_export_filename("my/bad:name*") == "mybadname", "Map export filename sanitization should strip path and unsafe characters.")
	TEST_ASSERT(findtext(generate_map_metadata(test_pen), "name = \"test pen\""), "Map export metadata should include changed variables.")

	var/turf/T2 = get_step(T, EAST)
	if(T2)
		var/orig_T = T.type
		var/orig_T2 = T2.type
		var/datum/map_generator/cellular/G = new
		var/region = G.defineRegion(T, T2, 1)
		TEST_ASSERT(islist(region) && length(region) >= 2, "Map generator should define a region.")
		G.generate()
		TEST_ASSERT((T.type in G.type_map) && (T2.type in G.type_map), "Cellular generator should set terrain to its configured type map.")
		T.ChangeTurf(orig_T)
		T2.ChangeTurf(orig_T2)
		qdel(G)

	qdel(test_pen)
	pass("Extra build mode submodes and map export work.")
	return 1
