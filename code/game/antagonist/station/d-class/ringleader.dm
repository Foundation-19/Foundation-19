GLOBAL_DATUM_INIT(ringleaders, /datum/antagonist/ringleader, new)

/datum/antagonist/ringleader
	id = MODE_RINGLEADER
	role_text = "Ringleader"
	role_text_plural = "Ringleaders"
	antag_indicator = "hud_rev_head"
	antaghud_indicator = "hud_rev_head"
	whitelisted_jobs = list(/datum/job/classd)
	flags = ANTAG_RANDSPAWN | ANTAG_VOTABLE
	skill_setter = null
	hard_cap = 1
	hard_cap_round = 1
	initial_spawn_target = 1
	antag_text = "You are a semi-tagonist! While you have goals of your own, you aren't inherently an opposing force of your own. \
		Further RP and try to make sure other players have <i>fun</i>! \
		If you are confused or at a loss, always adminhelp, and before taking extreme actions, please try to also contact the administration! \
		Think through your actions and make the roleplay immersive! \
		<b>Please remember all rules aside from those without explicit exceptions apply to you.</b>"
	welcome_text = "You are the Ringleader! The other D-class listen when you talk. \
		Pull a crew together with your Recruit button, plan the break-out, and get your people through it alive."

	// the recruited crew~
	faction_role_text = "Rioter"
	faction_descriptor = "Ringleader's crew"
	faction_verb = /mob/living/proc/recruit_to_crew
	faction_welcome = "You've thrown in with the Ringleader's crew. Follow their lead and help the crew break out. Do not harm your fellow rioters."
	faction_indicator = "hud_rev"
	faction_invisible = 0
	faction = "rioter"
	/// how many rioters one ringleader can bring into the crew
	var/max_recruits = 4
	var/list/smuggled_tools = list(
		/obj/item/screwdriver,
		/obj/item/wirecutters
	)

/datum/antagonist/ringleader/create_objectives(datum/mind/leader_mind)
	if(!..())
		return

	var/datum/objective/riot_objective = new("Recruit up to [max_recruits] Class D into your crew and break out of Class D containment together. Keep your crew alive.")
	riot_objective.owner = leader_mind
	leader_mind.objectives += riot_objective

/datum/antagonist/ringleader/equip(mob/living/carbon/human/leader_mob)
	if(!..())
		return 0

	var/tool_path = pick(smuggled_tools)
	leader_mob.equip_to_storage_or_drop(new tool_path)
	return 1

// the button is tied to the role not the gear; admin adds skip equip() and still need it~
/datum/antagonist/ringleader/proc/grant_recruit_action(mob/living/leader_mob)
	if(!istype(leader_mob))
		return
	for(var/datum/action/innate/ringleader_recruit/old_action in leader_mob.actions)
		qdel(old_action)
	var/datum/action/innate/ringleader_recruit/recruit_action = new(leader_mob)
	recruit_action.Grant(leader_mob)

/datum/antagonist/ringleader/proc/on_leader_transfer(datum/mind/leader_mind, mob/living/old_body)
	SIGNAL_HANDLER
	if(old_body)
		for(var/datum/action/innate/ringleader_recruit/old_action in old_body.actions)
			qdel(old_action)
	grant_recruit_action(leader_mind.current)

/datum/antagonist/ringleader/add_antagonist_mind(datum/mind/player, ignore_role, nonstandard_role_type, nonstandard_role_msg)
	// The yes/no prompt sleeps, so two answers can land after the cap check in recruit_to_crew(); check again here.
	if(nonstandard_role_type && length(faction_members) >= max_recruits)
		if(player?.current)
			to_chat(player.current, SPAN_WARNING("The Ringleader's crew is already full."))
		return FALSE
	. = ..()
	if(!. || !player.current)
		return
	// Recruiting happens through the button, so the verb from the faction setup is taken away again.
	remove_verb(player.current, faction_verb)
	if(nonstandard_role_type)
		var/leader_name = "the Ringleader"
		for(var/datum/mind/leader_mind in current_antagonists - faction_members)
			if(leader_mind.current)
				leader_name = leader_mind.current.real_name
				break
		var/datum/objective/crew_objective = new("Follow [leader_name] and help the crew break out of Class D containment.")
		crew_objective.owner = player
		player.objectives += crew_objective
		return
	grant_recruit_action(player.current)
	RegisterSignal(player, COMSIG_MIND_TRANSFERRED, PROC_REF(on_leader_transfer), TRUE)

/datum/antagonist/ringleader/remove_antagonist(datum/mind/player, show_message, implanted)
	if(player)
		UnregisterSignal(player, COMSIG_MIND_TRANSFERRED)
	if(player?.current)
		for(var/datum/action/innate/ringleader_recruit/recruit_action in player.current.actions)
			qdel(recruit_action)
	return ..()

// only the ringleader recruits; crew members can't pass the invite on~
/mob/living/proc/recruit_to_crew(mob/M as mob in able_mobs_in_oview(src))
	set name = "Recruit to Crew"
	set category = "Abilities"
	if(!mind || !(mind in GLOB.ringleaders.current_antagonists) || (mind in GLOB.ringleaders.faction_members))
		return
	if(!M?.mind || !M.client)
		return
	if(length(GLOB.ringleaders.faction_members) >= GLOB.ringleaders.max_recruits)
		to_chat(src, SPAN_WARNING("Your crew is as big as you can keep quiet."))
		return
	convert_to_faction(M.mind, GLOB.ringleaders)

/datum/action/innate/ringleader_recruit
	name = "Recruit to Crew"
	desc = "Ask a D-class you can see to join your crew. They can say no."
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "spell_greytide"
	background_icon_state = "bg_red"

/datum/action/innate/ringleader_recruit/Activate()
	var/mob/living/leader_mob = owner
	var/list/recruit_options = able_mobs_in_oview(leader_mob)
	if(!length(recruit_options))
		to_chat(leader_mob, SPAN_WARNING("There's nobody close enough to talk to."))
		return
	var/mob/recruit = tgui_input_list(leader_mob, "Who do you want to bring into your crew?", "Recruit to Crew", recruit_options)
	if(!recruit || QDELETED(recruit) || !(recruit in able_mobs_in_oview(leader_mob)))
		return
	leader_mob.recruit_to_crew(recruit)
	var/list/crew_names = list()
	for(var/datum/mind/crew_mind in GLOB.ringleaders.faction_members)
		if(crew_mind.current)
			crew_names += crew_mind.current.real_name
	to_chat(leader_mob, SPAN_NOTICE("Your crew ([length(crew_names)]/[GLOB.ringleaders.max_recruits]): [length(crew_names) ? english_list(crew_names) : "nobody yet"]."))
