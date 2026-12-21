/*
* Unit tests for built-in BYOND procs, to ensure overrides have not affected functionality.
*/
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

/datum/unit_test/foundation/event_controller_polaris_batch
	name = "FOUNDATION: metric snapshot, ghost query, and Polaris event content"

/datum/unit_test/foundation/event_controller_polaris_batch/start_test()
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
		TEST_ASSERT(FE.find_event_by_id(id), "Expected Polaris event [id] to be registered.")
	var/datum/foundation_event/stowaway_pod/pod_event = FE.find_event_by_id("stowaway_pod")
	TEST_ASSERT(pod_event && pod_event.customizable, "Stowaway pod event should be customizable.")
	TEST_ASSERT(pod_event.set_custom_value("pod_count", 2), "Stowaway pod count should accept customization.")
	TEST_ASSERT(pod_event.pod_count == 2, "Stowaway pod count should update.")
	pod_event.set_custom_value("pod_count", 1)
	var/datum/ghost_query/stowaway/query = new()
	TEST_ASSERT(query.role_name == "Stowaway", "Ghost query stowaway subtype should exist.")
	pass("Metric snapshot, ghost query, and Polaris event content work.")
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
