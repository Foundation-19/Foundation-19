/datum/disease
	//Flags
	var/visibility_flags = 0
	var/disease_flags = CURABLE|CAN_CARRY|CAN_RESIST
	var/spread_flags = DISEASE_SPREAD_AIRBORNE | DISEASE_SPREAD_CONTACT_FLUIDS | DISEASE_SPREAD_CONTACT_SKIN
	/// Pathogen class, see PATHOGEN_* defines. Drives drug, immune and transmission behavior.
	var/pathogen_class = PATHOGEN_VIRAL

	//Fluff
	var/form = "Virus"
	var/name = "No disease"
	var/desc = ""
	var/agent = "some microbes"
	var/spread_text = ""
	var/cure_text = ""

	//Stages
	var/stage = 1
	var/max_stages = 0
	var/stage_prob = 4

	//Other
	/// Typepaths of viable mobs
	var/list/viable_mobtypes = list()
	var/mob/living/carbon/affected_mob = null
	/// List of cures if the disease has the CURABLE flag, these are reagent ids
	var/list/cures = list()
	var/infectivity = 65
	var/cure_chance = 8
	/// If our host is only a carrier
	var/carrier = FALSE
	/// Does it skip species virus immunity check? Some things may be diseases and not viruses
	var/bypasses_immunity = FALSE
	var/permeability_mod = 1
	var/severity = DISEASE_SEVERITY_NONTHREAT
	var/list/required_organs = list()
	var/needs_all_cures = TRUE
	var/list/strain_data = list() //dna_spread special bullshit
	var/process_dead = FALSE //if this ticks while the host is dead
	var/copy_type = null //if this is null, copies will use the type of the instance being copied

	// Realism / epidemiological model. Load and phase drive progression, infectivity and cure.
	var/viral_load = 0
	var/max_viral_load = DISEASE_DEFAULT_MAX_LOAD
	var/infectious_threshold = DISEASE_DEFAULT_INFECTIOUS_THRESHOLD
	/// Load added per second at full replication (0 means use a derived default).
	var/replication_rate = 0
	/// Load cleared per second by a fully activated immune system (0 means derived default).
	var/clearance_rate = 0
	/// 0 to 1 adaptive immune activation over the course of infection.
	var/immune_response = 0
	/// Seconds for the adaptive immune response to fully activate.
	var/immune_ramp_time = 120
	var/phase = DISEASE_PHASE_INCUBATION
	/// Seconds since the host was infected.
	var/infection_age = 0
	var/incubation_period = 180
	var/prodromal_period = 90
	var/illness_duration = 720
	var/convalescence_period = 180
	var/convalescence_started = 0
	/// Load shed per second at peak replication (0 means derived default).
	var/shedding_rate = 0
	/// Delivered dose needed to reliably infect a susceptible host.
	var/infectious_dose = 10
	var/airborne_range = 2
	/// If FALSE the infection never self-resolves (e.g. prions).
	var/naturally_clears = TRUE
	/// World time (deciseconds) of the last load update.
	var/last_load_update = 0
	/// World time (deciseconds) of the next aerosol spread attempt.
	var/next_spread = 0
	/// Associative list: weak target ref -> world time it can next be infected by this instance.
	var/list/contact_cooldowns
	/// 0 to 0.85. Built up under sustained drug pressure, reduces drug clearance.
	var/drug_resistance = 0
	/// Seconds spent under a matching drug, drives drug_resistance.
	var/treatment_exposure = 0

/datum/disease/Destroy()
	. = ..()
	if(affected_mob)
		RemoveDisease()
	SSdisease.active_diseases.Remove(src)

//add this disease if the host does not already have too many
/datum/disease/proc/TryInfect(mob/living/target, make_copy = TRUE)
	Infect(target, make_copy)
	return TRUE

//add the disease with no checks
/datum/disease/proc/Infect(mob/living/target, make_copy = TRUE)
	var/datum/disease/D = make_copy ? Copy() : src
	LAZYADD(target.diseases, D)
	D.affected_mob = target
	SSdisease.active_diseases += D //Add it to the active diseases list, now that it's actually in a mob and being processed.

	D.last_load_update = world.time
	D.infection_age = 0
	D.immune_response = 0
	D.phase = DISEASE_PHASE_INCUBATION
	D.convalescence_started = 0
	D.viral_load = D.agent_replicates() ? D.infectious_threshold * 0.1 : D.max_viral_load
	D.contact_cooldowns = null
	D.next_spread = 0

	D.AfterAdd()

	BITSET(target.hud_updateflag, LIFE_HUD)
	BITSET(target.hud_updateflag, STATUS_HUD)

	//log_virus("[key_name(target)] was infected by virus: [src.AdminDetails()] at [loc_name(get_turf(target))]")

//Return a string for admin logging uses, should describe the disease in detail
/datum/disease/proc/AdminDetails()
	return "[src.name] : [src.type]"

///Proc to advance the disease and decide whether its symptoms should act this tick. Returns a boolean on whether to continue acting on the symptoms or not.
/datum/disease/proc/StageAct()
	if(!UpdateProgress())
		return FALSE
	return ShouldShowSymptoms()

/datum/disease/proc/UpdateStage(new_stage)
	new_stage = clamp(new_stage, 1, max(1, max_stages))
	if(new_stage == stage)
		return
	stage = new_stage

/datum/disease/proc/HasCure()
	if(!(disease_flags & CURABLE))
		return FALSE

	. = cures.len
	for(var/C_id in cures)
		if(!(C_id in affected_mob.chem_doses))
			.--
	if(!. || (needs_all_cures && . < cures.len))
		return FALSE

/datum/disease/proc/AntiViralEffect()
	return affected_mob.has_chem_effect(CE_ANTIVIRAL, round(50 / cure_chance))

/// Is the host receiving a drug that is effective against this pathogen class?
/datum/disease/proc/IsUnderTreatment()
	var/drug = cure_chem_effect()
	if(!drug)
		return FALSE
	if(drug == CE_ANTIVIRAL)
		return AntiViralEffect()
	return affected_mob.has_chem_effect(drug, 1)

// Pathogen class behavior hooks. Subclasses override these for non-viral agents.
/// Does the agent reproduce inside the host? Helminths do not, their load is a fixed burden.
/datum/disease/proc/agent_replicates()
	return TRUE

/// Can the adaptive immune system recognise and clear this agent?
/datum/disease/proc/immune_susceptible()
	return !bypasses_immunity

/// Which chemical effect clears this agent's load. Return null for agents with no drug therapy.
/datum/disease/proc/cure_chem_effect()
	return CE_ANTIVIRAL

/// Produces a toxin that damages the host while the agent is present.
/datum/disease/proc/produces_toxin()
	return FALSE

/// Only causes meaningful disease when the host is immunocompromised.
/datum/disease/proc/needs_immunosuppression()
	return FALSE

/// Progresses irreversibly to death and cannot be recovered from.
/datum/disease/proc/fatal_irreversible()
	return FALSE

/// 0 to 100. At 100 the agent survives standard decontamination (e.g. prions).
/datum/disease/proc/decontamination_resistance()
	return 0

/// Per-tick class specific effects. Called after the load update.
/datum/disease/proc/ApplyPathogenEffects(dt)
	return

/// Generic adaptive-immune clinical signs (malaise, feverishness) during active infection.
/// Agents the immune system cannot see (e.g. prions) produce none.
/datum/disease/proc/ApplySystemicResponse(dt)
	if(!immune_susceptible())
		return
	if(phase != DISEASE_PHASE_PRODROMAL && phase != DISEASE_PHASE_ILLNESS)
		return
	var/mob/living/carbon/human/H = affected_mob
	if(!istype(H) || H.stat == DEAD)
		return
	var/intensity = immune_response * get_load_fraction()
	if(intensity <= 0.3)
		return
	H.adjust_nutrition(-0.2 * intensity * dt)
	if(prob(2))
		to_chat(H, SPAN_WARNING(pick("You feel feverish and achy.", "A deep fatigue settles over you.", "Your muscles ache.", "You feel chilled and shaky.")))

/*
	Realism engine. Infection progresses through incubation, prodromal, illness and
	convalescence phases on real timers, while a pathogen load grows by replication and
	is cleared by the adaptive immune response, antivirals and cure reagents. Stage is
	derived from load so existing symptom datums continue to work unchanged.
*/
/datum/disease/proc/UpdateProgress()
	var/now = world.time
	var/dt = 0
	if(last_load_update)
		dt = (now - last_load_update) / 10
	last_load_update = now
	if(dt <= 0)
		return TRUE

	infection_age += dt
	UpdateImmuneResponse(dt)
	UpdateDrugResistance(dt)
	UpdateViralLoad(dt)
	ApplyPathogenEffects(dt)
	ApplySystemicResponse(dt)
	if(viral_load <= 1 && (HasCure() || IsUnderTreatment()))
		Cure()
		return FALSE
	if(!UpdatePhase())
		return FALSE
	if(QDELETED(src))
		return FALSE
	UpdateStageFromLoad()
	return TRUE

/datum/disease/proc/UpdateDrugResistance(dt)
	if(drug_resistance >= 0.85)
		return
	if(!IsUnderTreatment())
		treatment_exposure = max(0, treatment_exposure - dt)
		return
	treatment_exposure += dt
	if(treatment_exposure >= 30 && prob(dt * 0.25))
		drug_resistance = min(drug_resistance + 0.02, 0.85)

/datum/disease/proc/UpdateImmuneResponse(dt)
	if(!immune_susceptible())
		immune_response = min(immune_response + dt / max(1, immune_ramp_time * 4), 0.1)
		return
	immune_response = min(immune_response + dt / max(1, immune_ramp_time), 1)

/datum/disease/proc/UpdateViralLoad(dt)
	var/clearing = get_clearance_rate() * get_host_immunity() * immune_response
	if(phase == DISEASE_PHASE_CONVALESCENCE || phase == DISEASE_PHASE_RECOVERED)
		clearing = max_viral_load / max(1, get_convalescence_period())
		viral_load = max(0, viral_load - clearing * dt)
		return
	var/growth = 0
	if(agent_replicates())
		growth = get_replication_rate() * (1 - 0.2 * immune_response) * max(0, 1 - viral_load / max(1, max_viral_load))
		if(needs_immunosuppression())
			growth *= clamp(1.5 - get_host_immunity(), 0.3, 1.5)
	if(HasCure())
		clearing += max_viral_load / 10
	else
		var/drug = cure_chem_effect()
		if(drug)
			if(drug == CE_ANTIVIRAL)
				if(AntiViralEffect())
					clearing += (max_viral_load / 120) * (1 - drug_resistance)
			else if(affected_mob.has_chem_effect(drug, 1))
				clearing += (max_viral_load / 120) * (1 - drug_resistance)
	viral_load = clamp(viral_load + (growth - clearing) * dt, 0, max_viral_load)

/datum/disease/proc/UpdatePhase()
	var/incubation = get_incubation_period()
	var/prodromal = get_prodromal_period()
	var/illness = get_illness_duration()
	var/convalescence = get_convalescence_period()

	if(phase == DISEASE_PHASE_INCUBATION && infection_age >= incubation)
		phase = DISEASE_PHASE_PRODROMAL
	if(phase == DISEASE_PHASE_PRODROMAL && infection_age >= incubation + prodromal)
		phase = DISEASE_PHASE_ILLNESS
	if(phase == DISEASE_PHASE_ILLNESS && naturally_clears)
		if(infection_age >= incubation + prodromal + illness)
			phase = DISEASE_PHASE_CONVALESCENCE
			convalescence_started = infection_age
		else if(immune_response >= 0.6 && viral_load <= infectious_threshold * 0.1)
			phase = DISEASE_PHASE_CONVALESCENCE
			convalescence_started = infection_age
	if(phase == DISEASE_PHASE_CONVALESCENCE && infection_age - convalescence_started >= convalescence)
		phase = DISEASE_PHASE_RECOVERED
		Cure()
		return FALSE
	return TRUE

/datum/disease/proc/UpdateStageFromLoad()
	var/new_stage = 1
	switch(phase)
		if(DISEASE_PHASE_INCUBATION)
			new_stage = 1
		if(DISEASE_PHASE_PRODROMAL)
			new_stage = 2
		if(DISEASE_PHASE_ILLNESS)
			if(max_stages <= 2)
				new_stage = max(1, max_stages)
			else
				var/fraction = clamp(viral_load / max(1, max_viral_load), 0, 1)
				new_stage = clamp(2 + ceil(fraction * (max_stages - 2)), 3, max_stages)
		else
			new_stage = 1
	UpdateStage(new_stage)

/datum/disease/proc/ShouldShowSymptoms()
	if(carrier)
		return FALSE
	return phase == DISEASE_PHASE_PRODROMAL || phase == DISEASE_PHASE_ILLNESS

/datum/disease/proc/get_host_immunity()
	var/mob/living/carbon/C = affected_mob
	if(!istype(C))
		return 1
	return clamp(C.immunity / max(1, C.immunity_norm), 0, 1.5)

/datum/disease/proc/get_replication_rate()
	if(replication_rate > 0)
		return replication_rate
	return max_viral_load / max(60, get_incubation_period() + get_prodromal_period()) * 2

/datum/disease/proc/get_clearance_rate()
	if(clearance_rate > 0)
		return clearance_rate
	return max_viral_load / max(120, get_illness_duration())

/datum/disease/proc/get_shedding_rate()
	if(shedding_rate > 0)
		return shedding_rate
	return 15

/datum/disease/proc/get_incubation_period()
	return incubation_period * DISEASE_TIMESCALE

/datum/disease/proc/get_prodromal_period()
	return prodromal_period * DISEASE_TIMESCALE

/datum/disease/proc/get_illness_duration()
	return illness_duration * DISEASE_TIMESCALE

/datum/disease/proc/get_convalescence_period()
	return convalescence_period * DISEASE_TIMESCALE

/// Current pathogen load as a 0 to 1 fraction of its peak.
/datum/disease/proc/get_load_fraction()
	return clamp(viral_load / max(1, max_viral_load), 0, 1)

/datum/disease/proc/get_phase_name()
	switch(phase)
		if(DISEASE_PHASE_INCUBATION)
			return "Incubation"
		if(DISEASE_PHASE_PRODROMAL)
			return "Prodromal"
		if(DISEASE_PHASE_ILLNESS)
			return "Illness"
		if(DISEASE_PHASE_CONVALESCENCE)
			return "Convalescence"
		if(DISEASE_PHASE_RECOVERED)
			return "Recovered"
	return "Unknown"

/datum/disease/proc/get_treatment_text()
	switch(cure_chem_effect())
		if(CE_ANTIVIRAL)
			return "antivirals"
		if(CE_ANTIBIOTIC)
			return "antibiotics"
		if(CE_ANTIFUNGAL)
			return "antifungals"
		if(CE_ANTIPROTOZOAL)
			return "antiprotozoals"
		if(CE_ANTIPARASITE)
			return "anthelmintics"
	return "none known"

/// Fraction of peak load currently being shed, or 0 if not yet infectious.
/datum/disease/proc/get_infectious()
	if(viral_load < infectious_threshold)
		return 0
	return clamp(viral_load / max(1, max_viral_load), 0, 1)

/datum/disease/proc/get_shed_dose()
	return get_shedding_rate() * get_infectious()

/// Probability reduction from the target's respiratory protection against aerosols.
/datum/disease/proc/GetAirbornePPE(mob/living/C)
	if(!istype(C, /mob/living/carbon/human))
		return 1
	var/mob/living/carbon/human/H = C
	var/factor = 1
	if(H.wear_mask)
		if(H.wear_mask.item_flags & ITEM_FLAG_AIRTIGHT)
			factor *= 0.05
		else if(H.wear_mask.body_parts_covered & FACE)
			factor *= 0.4
	if(H.head && (H.head.item_flags & ITEM_FLAG_AIRTIGHT))
		factor *= 0.1
	return factor

/// Attempt to infect a susceptible target with a delivered dose, factoring in PPE.
/datum/disease/proc/TryContract(mob/living/target, dose = 0, ppe_factor = 1, make_copy = TRUE)
	if(ppe_factor <= 0 || !target)
		return FALSE
	if(!target.CanContractDisease(src))
		return FALSE
	var/chance = clamp((dose / max(1, infectious_dose)) * 100 * ppe_factor, 0, 100)
	if(!prob(chance))
		return FALSE
	var/datum/disease/D = make_copy ? Copy() : src
	D.Infect(target, FALSE)
	return TRUE

//Airborne spreading
/datum/disease/proc/Spread(force_range = 0)
	if(!affected_mob)
		return
	if(world.time < next_spread)
		return
	if(!(spread_flags & DISEASE_SPREAD_AIRBORNE) && !force_range)
		return
	var/dose = get_shed_dose()
	if(dose <= 0)
		return
	next_spread = world.time + (2 SECONDS)
	if(!affected_mob.CanSpreadAirborneDisease())
		return
	var/range = force_range ? force_range : airborne_range
	var/turf/T = get_turf(affected_mob)
	if(!T)
		return
	for(var/mob/living/carbon/C in view(range, affected_mob))
		if(C == affected_mob)
			continue
		var/ref = "\ref[C]"
		if(contact_cooldowns && contact_cooldowns[ref] > world.time)
			continue
		if(!DiseaseAirSpreadWalk(T, get_turf(C)))
			continue
		var/distance = max(0, get_dist(affected_mob, C))
		var/distance_factor = clamp(1 - 0.15 * distance, 0.4, 1)
		if(TryContract(C, dose * distance_factor, GetAirbornePPE(C)))
			if(!contact_cooldowns)
				contact_cooldowns = list()
			contact_cooldowns[ref] = world.time + (10 SECONDS)
	if(get_load_fraction() >= 0.3 && prob(10))
		contaminate_turf(T, src, get_shed_dose() * 0.5)

/proc/DiseaseAirSpreadWalk(turf/start, turf/end)
	if(!start || !end)
		return FALSE

	for(var/turf/T in getline(start, end)) // Should probably be replaced with something else
		if(T.density)
			return FALSE
		// Shitty check for fulltile windows
		for(var/obj/structure/window/W in T)
			if(W.is_fulltile())
				return FALSE
	return TRUE

/datum/disease/proc/Cure(add_resistance = TRUE)
	if(affected_mob)
		if(add_resistance && (disease_flags & CAN_RESIST))
			affected_mob.disease_resistances |= GetDiseaseID()
	qdel(src)

/datum/disease/proc/IsSame(datum/disease/D)
	if(istype(D, type))
		return TRUE
	return FALSE

/datum/disease/proc/Copy()
	//note that stage is not copied over - the copy starts over at stage 1
	var/static/list/copy_vars = list("name", "visibility_flags", "disease_flags", "spread_flags", "form",
									"desc", "agent", "spread_text", "cure_text", "max_stages", "stage_prob",
									"viable_mobtypes", "cures", "infectivity", "cure_chance",
									"bypasses_immunity", "permeability_mod", "severity", "required_organs",
									"needs_all_cures", "strain_data","process_dead", "viral_load",
									"replication_rate", "clearance_rate", "shedding_rate", "airborne_range")

	var/datum/disease/D = copy_type ? new copy_type() : new type()
	for(var/V in copy_vars)
		var/val = vars[V]
		if(islist(val))
			var/list/L = val
			val = L.Copy()
		D.vars[V] = val
	return D

/datum/disease/proc/AfterAdd()
	return

/datum/disease/proc/GetDiseaseID()
	return "[type]"

/datum/disease/proc/RemoveDisease()
	LAZYREMOVE(affected_mob.diseases, src)	//remove the datum from the list
	BITSET(affected_mob.hud_updateflag, LIFE_HUD)
	BITSET(affected_mob.hud_updateflag, STATUS_HUD)
	affected_mob = null

/**
 * Checks the given typepath against the list of viable mobtypes.
 *
 * Returns TRUE if the mob_type path is derived from of any entry in the viable_mobtypes list.
 * Returns FALSE otherwise.
 *
 * Arguments:
 * * mob_type - Type path to check against the viable_mobtypes list.
 */
/datum/disease/proc/IsViableMobtype(mob_type)
	for(var/viable_type in viable_mobtypes)
		if(ispath(mob_type, viable_type))
			return TRUE
	return FALSE

//Use this to compare severities
/proc/GetDiseaseSeverityValue(severity)
	switch(severity)
		if(DISEASE_SEVERITY_POSITIVE)
			return 1
		if(DISEASE_SEVERITY_NONTHREAT)
			return 2
		if(DISEASE_SEVERITY_MINOR)
			return 3
		if(DISEASE_SEVERITY_MEDIUM)
			return 4
		if(DISEASE_SEVERITY_HARMFUL)
			return 5
		if(DISEASE_SEVERITY_DANGEROUS)
			return 6
		if(DISEASE_SEVERITY_BIOHAZARD)
			return 7
