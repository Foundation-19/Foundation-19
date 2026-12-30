/*
 *
 *  Emergency medicine tests: IV lines and catheters, ambu bags, tourniquets, local anaesthetic, body scans and tank gauges.
 *
 */

/datum/unit_test/emergency_medicine
	name = "MEDICAL: Emergency medicine template"
	template = /datum/unit_test/emergency_medicine
	/// What went wrong so far; the test passes if this stays empty.
	var/list/problems = list()
	/// Everything the test made, deleted once it's over.
	var/list/spawned = list()

/datum/unit_test/emergency_medicine/start_test()
	run_checks(get_safe_turf())

	QDEL_LIST(spawned)
	if(length(problems))
		fail(jointext(problems, "; "))
	else
		pass("Everything behaves as expected.")
	return 1

/datum/unit_test/emergency_medicine/proc/run_checks(turf/test_turf)
	return

/datum/unit_test/emergency_medicine/proc/check(condition, problem)
	if(!condition)
		problems += problem

/datum/unit_test/emergency_medicine/proc/spawn_patient(turf/test_turf)
	var/mob/living/carbon/human/patient = new(test_turf, SPECIES_HUMAN)
	spawned += patient
	return patient

/datum/unit_test/emergency_medicine/iv_lines
	name = "MEDICAL: IV lines and catheters connect, detach and rip out"

/datum/unit_test/emergency_medicine/iv_lines/run_checks(turf/test_turf)
	var/mob/living/carbon/human/patient = spawn_patient(test_turf)
	var/obj/item/organ/external/arm = patient.get_organ(BP_R_ARM)
	var/obj/structure/iv_drip/stand = new(test_turf)
	spawned += stand

	// the older the catheter, the smaller the wound
	var/list/wound_by_age = list("0" = 12, "[6 MINUTES]" = 8, "[16 MINUTES]" = 4)
	for(var/age in wound_by_age)
		var/obj/item/iv_catheter/catheter = new
		catheter.place_in(arm)
		catheter.connect_iv(stand)
		check(arm.catheter == catheter && stand.catheter == catheter, "the stand did not connect")

		catheter.inserted_at = world.time - text2num(age)
		var/old_damage = arm.brute_dam
		catheter.pull_iv()
		check(QDELETED(catheter), "an untaped catheter stayed in after its line was pulled")
		check(!arm.catheter && !stand.catheter, "a ripped out catheter is still referenced")
		check(round(arm.brute_dam - old_damage) == wound_by_age[age], "a catheter aged [age] did [arm.brute_dam - old_damage] damage instead of [wound_by_age[age]]")

	var/obj/item/iv_catheter/taped_catheter = new
	taped_catheter.place_in(arm)
	taped_catheter.taped = TRUE
	taped_catheter.connect_iv(stand)
	taped_catheter.pull_iv()
	check(arm.catheter == taped_catheter && !taped_catheter.iv_source && !stand.catheter, "a taped catheter should only lose its line")

	taped_catheter.connect_iv(stand)
	qdel(stand)
	check(arm.catheter == taped_catheter && !taped_catheter.iv_source, "deleting the stand should leave a clean catheter behind")

	arm.robotize()
	check(!arm.catheter && QDELETED(taped_catheter), "a robotic arm kept its catheter")

	var/obj/item/organ/external/other_arm = patient.get_organ(BP_L_ARM)
	var/obj/item/iv_catheter/lost_catheter = new
	lost_catheter.place_in(other_arm)
	other_arm.droplimb(TRUE, DROPLIMB_EDGE, silent = TRUE)
	check(QDELETED(lost_catheter), "a severed arm kept its catheter")

/datum/unit_test/emergency_medicine/ambu_bag
	name = "MEDICAL: Ambu bags need compressions and stay within their limits"

/datum/unit_test/emergency_medicine/ambu_bag/run_checks(turf/test_turf)
	var/mob/living/carbon/human/patient = spawn_patient(test_turf)
	var/obj/item/organ/internal/heart/heart = patient.internal_organs_by_name[BP_HEART]
	var/obj/item/bag_valve_mask/bag = new(test_turf)
	bag.tank = new /obj/item/tank/emergency/oxygen(bag)
	spawned += bag

	for(var/box_type in list(/obj/item/storage/box/survival, /obj/item/storage/box, /obj/item/storage/firstaid/empty))
		var/obj/item/storage/box = new box_type(test_turf)
		spawned += box
		var/obj/item/tank/kit_tank = locate() in box
		if(kit_tank) // emergency kits start full; the bag goes in once it carries their tank
			kit_tank.forceMove(test_turf)
			spawned += kit_tank
		check(box.can_be_inserted(bag, null, TRUE), "an ambu bag does not fit in \the [box]")

	heart.pulse = PULSE_NONE
	var/moles_before = bag.tank.air_contents.total_moles
	check(bag.give_breath(patient), "a full oxygen tank did not give a good breath")
	check(bag.tank.air_contents.total_moles < moles_before, "the breath did not come out of the tank")
	check(patient.get_blood_oxygenation() <= BLOOD_VOLUME_SURVIVE, "an ambu bag alone works on a stopped heart")

	heart.external_pump = list(world.time, 0.6)
	var/bagged_oxygenation = patient.get_blood_oxygenation()
	check(bagged_oxygenation > BLOOD_VOLUME_SURVIVE && bagged_oxygenation <= BLOOD_VOLUME_BAD, "compressions and an ambu bag give [bagged_oxygenation]% oxygenation")

	heart.external_pump = list(world.time, 5)
	check(patient.get_blood_oxygenation() <= BLOOD_VOLUME_BAD, "an ambu bag goes over its cap")

	var/obj/item/organ/internal/lungs/lungs = patient.internal_organs_by_name[patient.species.breathing_organ]
	lungs.last_bag_breath = null
	check(patient.get_blood_oxygenation() <= BLOOD_VOLUME_SURVIVE, "compressions alone go over the arrest cap")

	var/mob/living/carbon/human/medic = spawn_patient(test_turf)
	for(var/skill_level in list(SKILL_MIN, SKILL_TRAINED))
		medic.skillset.skill_list = list(SKILL_MEDICAL = skill_level)
		var/leaks = 0
		for(var/squeeze in 1 to 40)
			if(!bag.give_breath(patient, medic))
				leaks++
		check((leaks > 0) == (skill_level < SKILL_TRAINED), "[leaks] of 40 squeezes leaked at skill level [skill_level]")

	bag.tank.air_contents.remove_ratio(1)
	check(!isnull(bag.give_breath(patient)), "an empty tank causes a runtime")

/datum/unit_test/emergency_medicine/tourniquets
	name = "MEDICAL: Tourniquets cover the limb below them and come off cleanly"

/datum/unit_test/emergency_medicine/tourniquets/run_checks(turf/test_turf)
	var/mob/living/carbon/human/patient = spawn_patient(test_turf)
	var/obj/item/organ/external/leg = patient.get_organ(BP_R_LEG)
	var/obj/item/organ/external/foot = patient.get_organ(BP_R_FOOT)
	var/old_delay = leg.movement_delay(4)

	var/obj/item/tourniquet/tourniquet = new(leg)
	spawned += tourniquet
	var/mob/living/carbon/human/medic = spawn_patient(test_turf)
	medic.skillset.skill_list = list(SKILL_MEDICAL = SKILL_MIN)
	tourniquet.put_on(leg, medic)
	var/loose_mult = tourniquet.bleed_mult
	tourniquet.take_off()
	medic.skillset.skill_list = list(SKILL_MEDICAL = SKILL_BASIC)
	tourniquet.put_on(leg, medic)
	check(loose_mult > tourniquet.bleed_mult && tourniquet.bleed_mult < 1, "an untrained tourniquet stops as much bleeding as a trained one")
	check(leg.is_under_tourniquet() && foot.is_under_tourniquet(), "the leg or its foot is not covered")
	check(leg.movement_delay(4) > old_delay, "a tourniquet on a leg does not slow it")

	leg.tourniquet.take_off()
	check(!leg.tourniquet && !foot.is_under_tourniquet(), "the leg is still covered after taking it off")
	check(tourniquet.loc == test_turf, "the tourniquet did not drop on the floor")

/datum/unit_test/emergency_medicine/treatment_limits
	name = "MEDICAL: Skills and arms decide who can treat whom"

/datum/unit_test/emergency_medicine/treatment_limits/run_checks(turf/test_turf)
	var/mob/living/carbon/human/patient = spawn_patient(test_turf)
	var/mob/living/carbon/human/medic = spawn_patient(test_turf)
	medic.skillset.skill_list = list(SKILL_MEDICAL = SKILL_MIN)
	check(!medic.can_treat(patient, SKILL_BASIC), "someone untrained can do what takes training")
	check(medic.can_treat(patient, SKILL_MIN), "someone untrained can't do what anyone can")

	medic.skillset.skill_list = list(SKILL_MEDICAL = SKILL_BASIC)
	check(medic.can_treat(patient, SKILL_BASIC, both_hands = TRUE), "a healthy medic can't treat someone")
	check(!medic.can_treat(medic, SKILL_BASIC, medic.hand ? BP_L_ARM : BP_R_ARM), "a medic can reach the arm they're working with")
	check(medic.can_treat(medic, SKILL_BASIC, medic.hand ? BP_R_ARM : BP_L_ARM), "a medic can't treat their own other arm")

	var/obj/item/organ/external/other_arm = medic.get_organ(medic.hand ? BP_R_ARM : BP_L_ARM)
	other_arm.status |= ORGAN_BROKEN
	check(medic.can_treat(patient, SKILL_BASIC), "a broken arm stops the healthy one from working")
	check(!medic.can_treat(patient, SKILL_BASIC, both_hands = TRUE), "a medic can use both hands with a broken arm")

/datum/unit_test/emergency_medicine/local_anaesthetic
	name = "MEDICAL: Lidocaine numbs one limb for ten minutes at most"

/datum/unit_test/emergency_medicine/local_anaesthetic/run_checks(turf/test_turf)
	var/mob/living/carbon/human/patient = spawn_patient(test_turf)
	var/obj/item/organ/external/leg = patient.get_organ(BP_R_LEG)
	leg.add_pain(30)
	var/old_pain = patient.getHalLoss()

	leg.numb(5 MINUTES)
	check(leg.is_numb() && !leg.get_pain(), "a numbed limb still hurts")
	check(patient.getHalLoss() < old_pain, "numbing did not lower the patient's total pain")

	leg.numb(1 HOUR)
	check(leg.numb_until <= world.time + 10 MINUTES, "a limb can be numbed for more than ten minutes at once")

	leg.numb_until = 0
	leg.numbness_ends()
	check(leg.get_pain() && patient.getHalLoss() == old_pain, "the pain did not come back afterwards")

/datum/unit_test/emergency_medicine/body_scan
	name = "MEDICAL: Body scans list organs, parasites and conditions in a steady order"

/datum/unit_test/emergency_medicine/body_scan/run_checks(turf/test_turf)
	var/mob/living/carbon/human/patient = spawn_patient(test_turf)
	patient.infest_with_parasite(/obj/item/organ/internal/parasite/heartworm, patient.get_organ(BP_CHEST))
	patient.set_drowsiness(30 SECONDS)

	var/list/scan = patient.get_raw_medical_data(TRUE)
	check(length(scan["parasites"]) == 1, "the parasite is not listed")
	check("drowsiness" in scan["conditions"], "drowsiness is not listed")
	check("drowsiness" in get_medical_alerts(scan), "drowsiness is not announced")
	for(var/list/organ in scan["internal_organs"])
		check(organ["name"] != "bundle of heart flukes", "the parasite is still listed as an organ")

	var/list/organ_names = list()
	for(var/obj/item/organ/internal/organ in patient.internal_organs)
		if(!istype(organ, /obj/item/organ/internal/parasite))
			organ_names += organ.name
	check(length(organ_names) >= length(patient.species.has_organ), "the patient is missing organs")
	check(length(scan["internal_organs"]) == length(organ_names), "[length(organ_names)] organs but [length(scan["internal_organs"])] in the scan")

	for(var/skill_level in SKILL_MIN to SKILL_MAX)
		var/report = display_medical_data(scan, skill_level)
		check(report == display_medical_data(scan, skill_level), "the report changes between refreshes at skill level [skill_level]")
		for(var/organ_name in organ_names)
			check(findtext(report, ">[organ_name]<"), "the [organ_name] is not in the report at skill level [skill_level]")
	check(findtext(display_medical_data(scan, SKILL_TRAINED), "Bundle of heart flukes"), "the report does not show the parasite")
	check(!holds_datums(scan), "the scan holds on to live objects")

// a stored scan with a mob or organ in it would keep that from being deleted
/datum/unit_test/emergency_medicine/body_scan/proc/holds_datums(list/data)
	for(var/key in data)
		if(isdatum(key))
			return TRUE
		var/value = istext(key) ? data[key] : key
		if(isdatum(value) || (islist(value) && holds_datums(value)))
			return TRUE
	return FALSE

/datum/unit_test/emergency_medicine/tank_gauge
	name = "MEDICAL: Tank gauges show pressure and how full the tank is"

/datum/unit_test/emergency_medicine/tank_gauge/run_checks(turf/test_turf)
	for(var/tank_type in list(/obj/item/tank/oxygen, /obj/item/tank/emergency/oxygen, /obj/item/tank/anesthetic))
		var/obj/item/tank/tank = new tank_type(test_turf)
		spawned += tank
		check(findtext(tank.get_gauge_text(), "100% full"), "a new [tank.name] reads [tank.get_gauge_text()]")

		tank.air_contents.remove_ratio(0.5)
		check(findtext(tank.get_gauge_text(), "50% full"), "a half used [tank.name] reads [tank.get_gauge_text()]")

		tank.air_contents.remove_ratio(1)
		check(findtext(tank.get_gauge_text(), "empty"), "a used up [tank.name] reads [tank.get_gauge_text()]")
