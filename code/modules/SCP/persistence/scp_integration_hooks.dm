

var/list/scp_breach_cooldown = list()

/proc/hook_scp_breach(designation, atom/scp_atom)
	if(!designation)
		return FALSE

	if(scp_breach_cooldown[designation] && world.time < scp_breach_cooldown[designation])
		return FALSE

	// Don't double-fire if persistence already knows about this breach
	if(SSscp_persistence && SSscp_persistence.manager)
		var/datum/scp_instance/instance = SSscp_persistence.manager.get_instance(designation)
		if(instance && instance.containment_status == "breached")
			return FALSE

	scp_breach_cooldown[designation] = world.time + 5 MINUTES

	var/breach_zone = "unknown"
	if(scp_atom)
		var/area/A = get_area(scp_atom)
		breach_zone = A ? A.name : "unknown"

	log_game("SCP Breach: [designation] at [scp_atom ? get_area_name(scp_atom) : "unknown"]")
	if(SSfacility_morale)
		SSfacility_morale.add_morale_modifier("breach_[designation]", -8, "all", 5 MINUTES, 0)
	if(SSdepartment_reputation)
		SSdepartment_reputation.adjust_reputation("Security", -2, "containment_breach")

	// Breach aftermath record (repair/decon/debrief loop)
	if(SSbreach_aftermath)
		SSbreach_aftermath.on_breach(designation, breach_zone, scp_atom)

	// Persistence bookkeeping
	if(SSscp_persistence && SSscp_persistence.manager)
		var/datum/scp_instance/instance = SSscp_persistence.manager.get_instance(designation)
		if(!instance)
			instance = new /datum/scp_instance(designation, scp_atom)
			SSscp_persistence.manager.scp_instances[designation] = instance
		instance.containment_status = "breached"
		instance.containment_health = 0
		instance.last_breach = world.time
		instance.times_breached_total++
		instance.add_breach_record(breach_zone)
		SSscp_persistence.manager.active_breaches++
		SSscp_persistence.manager.global_containment_stability = max(0, SSscp_persistence.manager.global_containment_stability - 10)

	// Site-wide announcement -- Safe-class containment drift is routine
	// business for the Foundation, so those get logged, not sirened.
	// Keter/Euclid still announce site-wide; Safe appears in research
	// records and on monitors only.
	var/is_keter = FALSE
	var/is_safe = FALSE
	if(scp_atom && scp_atom.SCP)
		is_keter = (scp_atom.SCP.classification == SCP_KETER)
		is_safe = (scp_atom.SCP.classification == SCP_SAFE)
	if(!is_safe)
		priority_announcement.Announce(
			"Containment breach detected in [breach_zone]. SCP-[designation][is_keter ? " (Keter-class)" : ""] is no longer in its designated containment zone. All personnel are advised to exercise caution.",
			"SCP-[designation] Containment Breach Alert",
			'sounds/effects/siren.ogg'
		)

	// Codex: anyone nearby records the breach observation.
	if(scp_atom)
		for(var/mob/living/carbon/human/H in range(9, scp_atom))
			if(H.ckey)
				codex_on_breach(designation, H)

	// NOTE: security escalation is owned by SSscp_security (containment/security_integration.dm)
	// which reacts to the same COMSIG_CONTAINMENT_BREACH signal -- no duplicate escalation here.

	// SCP behaviour: a loose anomaly becomes agitated and actively hunts.
	if(istype(scp_atom, /mob/living))
		var/mob/living/scp_mob = scp_atom
		scp_mob.scp_set_agitated(2 MINUTES)

	return TRUE

/proc/hook_scp_recontained(designation, atom/scp_atom)
	if(!designation)
		return FALSE
	if(SSscp_persistence && SSscp_persistence.manager)
		var/datum/scp_instance/instance = SSscp_persistence.manager.get_instance(designation)
		if(instance)
			instance.mark_recontained()
			SSscp_persistence.manager.calculate_global_metrics()
			SSscp_persistence.manager.save_scp_data()
	log_game("SCP Recontained: [designation]")
	if(SSfacility_morale)
		SSfacility_morale.add_morale_modifier("recontained_[designation]", 10, "all", 3 MINUTES, 0)
	if(SSdepartment_reputation)
		SSdepartment_reputation.adjust_reputation("Security", 3, "recontainment")
		SSdepartment_reputation.adjust_reputation("Science", 2, "recontainment")
		SSdepartment_reputation.record_interaction("Security", "Science", "recontainment", TRUE)
	if(SSbreach_aftermath)
		SSbreach_aftermath.on_recontained(designation)
	priority_announcement.Announce(
		"SCP-[designation] has been successfully returned to containment. Site personnel stand down to standard alert posture.",
		"SCP-[designation] Recontainment Confirmed"
	)
	// SCP behaviour: calmed down and sent back toward its chamber.
	if(istype(scp_atom, /mob/living))
		var/mob/living/scp_mob = scp_atom
		scp_mob.scp_clear_agitation()
		if(scp_mob.ai_holder)
			scp_mob.ai_holder.go_home()
	return TRUE

/proc/hook_scp_interaction(designation, mob/actor, summary)
	if(!designation || !actor)
		return FALSE
	if(SSscp_persistence && SSscp_persistence.manager)
		var/datum/scp_instance/instance = SSscp_persistence.manager.get_instance(designation)
		if(instance)
			instance.add_interaction_record(actor.ckey || actor.name, summary)
	return TRUE

/proc/hook_scp_terminated(designation, atom/scp_atom)
	if(!designation)
		return FALSE
	if(SSscp_persistence && SSscp_persistence.manager)
		var/datum/scp_instance/instance = SSscp_persistence.manager.get_instance(designation)
		if(instance)
			instance.containment_status = "terminated"
			instance.current_state = "dead"
			SSscp_persistence.manager.calculate_global_metrics()
	log_game("SCP Terminated: [designation]")
	priority_announcement.Announce(
		"SCP-[designation] has been terminated. Site command has been notified for contingency review.",
		"SCP-[designation] Termination Report"
	)
	return TRUE
