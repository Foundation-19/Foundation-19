/datum/vote/difficulty
	name = "difficulty"
	override_question = "Choose the difficulty for this shift. Higher difficulties cause more frequent and more dangerous anomalous events, and make containment harder to hold."
	default_choices = list(
		"Containment",
		"Standard",
		"Elevated",
		"Crisis",
	)

/datum/vote/difficulty/create_vote(mob/vote_creator)
	. = ..()
	var/player_count = length(GLOB.clients)
	if(player_count < 25)
		choices -= "Elevated"
	if(player_count < 30)
		choices -= "Crisis"
	return .

/datum/vote/difficulty/can_be_initiated(mob/by_who, forced = FALSE)
	. = ..()
	if(!.)
		return FALSE
	if(forced || (by_who && check_rights(R_ADMIN|R_MOD, FALSE, by_who)))
		return TRUE
	if(SSintensity_director && SSintensity_director.difficulty_vote_started)
		if(by_who)
			to_chat(by_who, SPAN_WARNING("The difficulty for this shift has already been set. Only admins can start another difficulty vote."))
		return FALSE
	if(GAME_STATE <= RUNLEVEL_SETUP)
		return TRUE
	if(SSintensity_director && SSintensity_director.round_start_time && world.time <= SSintensity_director.round_start_time + 1 MINUTE)
		return TRUE
	if(by_who)
		to_chat(by_who, SPAN_WARNING("The difficulty vote can only be called at the start of the round. Only admins can start one later in the round."))
	return FALSE

/datum/vote/difficulty/initiate_vote(initiator, duration)
	. = ..()
	if(SSintensity_director)
		SSintensity_director.difficulty_vote_started = TRUE

/datum/vote/difficulty/finalize_vote(winning_option)
	. = ..()
	var/policy_type
	switch(winning_option)
		if("Containment")
			policy_type = /datum/storyteller_policy/calm
		if("Standard")
			policy_type = /datum/storyteller_policy
		if("Elevated")
			policy_type = /datum/storyteller_policy/chaotic
		if("Crisis")
			policy_type = /datum/storyteller_policy/siege
	if(!policy_type || !SSintensity_director)
		return
	SSintensity_director.policy = new policy_type()
	SSintensity_director.enabled = TRUE
	if(SSfoundation_events)
		SSfoundation_events.apply_policy(SSintensity_director.policy)
	minor_announcement.Announce("The board directive has set the anomalous threat level to [winning_option] for this shift.", "Board Directive")
	log_and_message_staff("DIFFICULTY VOTE: intensity policy set to [winning_option] (breach x[SSintensity_director.policy.breach_chance_multiplier], drain x[SSintensity_director.policy.containment_drain_multiplier]).")
