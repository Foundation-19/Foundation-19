

/proc/scp_systems_resolve_research(scp_text)
	if(!scp_text)
		return null
	var/des = "[scp_text]"
	des = replacetext(des, "SCP-", "")
	des = replacetext(des, "scp-", "")
	des = trim(des)
	if(!des || !GLOB.scp_research_tracker)
		return null
	return GLOB.scp_research_tracker.get_research(des)

// Awards [amount] research points. Order of preference:
// 1. research datum matching scp_text
// 2. most recently breached SCP's research datum
// Returns TRUE if points were awarded.
/proc/scp_systems_award_research(amount, source, scp_text)
	if(!GLOB.scp_research_tracker || amount <= 0)
		return FALSE
	var/datum/scp_research/research = scp_systems_resolve_research(scp_text)
	if(!research)
		var/datum/scp_research/best
		var/best_time = -1
		for(var/key in GLOB.scp_research_tracker.research_datums)
			var/datum/scp_research/R = GLOB.scp_research_tracker.research_datums[key]
			if(R.containment_status == SCP_BREACHED && R.last_breach_time > best_time)
				best_time = R.last_breach_time
				best = R
		if(!best)
			return FALSE
		research = best
	research.add_research_points(amount, source)
	return TRUE

// Security console access gate shared by the systems consoles.
// Returns the operating human, or null (with a denial message) on failure.
/proc/scp_systems_check_access(mob/living/carbon/human/H, required_access)
	if(!istype(H))
		return null
	if(!required_access)
		return H
	var/obj/item/card/id/id_card = H.GetIdCard()
	if(!id_card || !(required_access in id_card.access))
		to_chat(H, SPAN_WARNING("Access denied."))
		return null
	return H

// ---------------------------------------------------------------------------
// Ambient ATC radio chatter and supply-dock ATC conversations.
// Polaris busy_space content and Daedalus atc_conversation share one
// announcer-based pipeline on the global radio announcer.
// ---------------------------------------------------------------------------

SUBSYSTEM_DEF(atc_chatter)
	name = "ATC Chatter"
	wait = 1 MINUTE
	flags = SS_NO_TICK_CHECK
	runlevels = RUNLEVEL_GAME
	var/delay_min = 25 MINUTES
	var/delay_max = 40 MINUTES
	var/backoff_delay = 5 MINUTES
	var/next_message = 0
	var/squelched = FALSE
	var/force_chatter_type = null
	var/list/organizations

/datum/controller/subsystem/atc_chatter/Initialize()
	. = ..()
	next_message = world.time + rand(delay_min, delay_max)

/datum/controller/subsystem/atc_chatter/fire()
	if(world.time < next_message)
		return
	if(squelched)
		next_message = world.time + backoff_delay
		return
	next_message = world.time + rand(delay_min, delay_max)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/datum/controller/subsystem/atc_chatter, random_conversation))

/datum/controller/subsystem/atc_chatter/proc/msg(message, sender = null)
	if(!message)
		return
	var/atom/sender_name = sender ? sender : "[GLOB.using_map ? GLOB.using_map.station_short : "Site"] Traffic Control"
	if(GLOB.global_announcer)
		GLOB.global_announcer.autosay(message, sender_name)

/datum/controller/subsystem/atc_chatter/proc/toggle_squelch()
	if(squelched)
		squelched = FALSE
		msg("Resuming normal traffic routing around [station_name()].")
	else
		msg("Rerouting traffic away from [station_name()].")
		squelched = TRUE

/datum/controller/subsystem/atc_chatter/proc/reroute_traffic(yes = TRUE)
	if(yes)
		if(!squelched)
			msg("Rerouting traffic away from [station_name()].")
		squelched = TRUE
	else
		if(squelched)
			msg("Resuming normal traffic routing around [station_name()].")
		squelched = FALSE

/datum/controller/subsystem/atc_chatter/proc/shift_ending(evac = FALSE)
	var/dock = GLOB.using_map ? GLOB.using_map.dock_name : "the offsite dock"
	msg("Automated transport departing [station_name()] for [dock] on routine transfer route.", "Automated Transport")
	sleep(5 SECONDS)
	msg("Automated transport, cleared to complete routine transfer from [station_name()] to [dock].")

/datum/controller/subsystem/atc_chatter/proc/get_organizations()
	if(organizations)
		return organizations
	organizations = list(
		list("short_name" = "Marshall, Carter and Dark", "prefix" = "MCD", "ships" = list("Blackwood", "Ledger", "Auctioneer"), "missions" = list("freight", "collection", "artifact delivery", "courier"), "motto" = "We have what you want.", "legit" = 80, "annoying" = 30),
		list("short_name" = "Global Occult Coalition", "prefix" = "GOC", "ships" = list("Sword of Reason", "Vanguard", "Clear Skies"), "missions" = list("patrol", "defense", "asset protection", "crisis response"), "motto" = "Destroy the anomaly.", "legit" = 75, "annoying" = 20),
		list("short_name" = "Serpent's Hand", "prefix" = "SH", "ships" = list("Wanderer", "Wayfarer", "Open Hand"), "missions" = list("research", "exploration", "data recovery", "rescue"), "motto" = "", "legit" = 65, "annoying" = 10),
		list("short_name" = "Chaos Insurgency", "prefix" = "CI", "ships" = list("Serpent", "Red Right Hand", "Nightshade"), "missions" = list("salvage", "material recovery", "freight", "smuggling"), "motto" = "", "legit" = 40, "annoying" = 35),
		list("short_name" = "Unusual Incidents Unit", "prefix" = "UIU", "ships" = list("Badge 12", "Watchman", "Bureau"), "missions" = list("patrol", "SOS investigation", "escort", "diplomatic transport"), "motto" = "Federal law still applies.", "legit" = 85, "annoying" = 15),
		list("short_name" = "Anderson Robotics", "prefix" = "AR", "ships" = list("Peregrine", "Feather", "Merlin"), "missions" = list("freight", "data collection", "industrial resupply", "courier"), "motto" = "", "legit" = 70, "annoying" = 20),
		list("short_name" = "Prometheus Labs", "prefix" = "PL", "ships" = list("Hephaestus", "Lamp", "Experiment Nine"), "missions" = list("scientific", "research", "survey", "medical resupply"), "motto" = "Progress through knowledge.", "legit" = 80, "annoying" = 10),
		list("short_name" = "Foundation Logistics", "prefix" = "FND", "ships" = list("Bastion", "Meridian", "Courier"), "missions" = list("freight", "general transport", "materials delivery", "medical resupply"), "motto" = "", "legit" = 90, "annoying" = 5)
	)
	return organizations

/datum/controller/subsystem/atc_chatter/proc/build_conversation()
	var/list/orgs = get_organizations()
	var/list/source = pick(orgs)
	var/mission_text = pick(source["missions"])
	var/ship = pick(source["ships"])
	var/combined_name = "[source["prefix"]] [ship]"
	var/station_short_name = GLOB.using_map ? GLOB.using_map.station_short : "Site"
	var/dock = GLOB.using_map ? GLOB.using_map.dock_name : "offsite"
	var/alt_atc_names = list("[station_short_name] TraCon", "[station_short_name] Control", "[station_short_name] ATC", "[station_short_name] Airspace")
	var/wrong_atc_names = list("Regional Command", "Sector Traffic Control", "[station_short_name] Regional", "[dock]")
	var/request_verb = list("requesting", "calling for", "asking for")
	var/list/requests = list(
		"[station_short_name] transit clearance" = list("permission for transit granted", "permission for transit denied, contact regional on 953.5"),
		"planetary flight rules" = list("authorizing planetary flight rules", "denying planetary flight rules right now due to traffic"),
		"special flight rules" = list("authorizing special flight rules", "denying special flight rules, not allowed for your traffic class"),
		"current solar weather info" = list("sending you the relevant information via tightbeam", "cannot fulfill your request at the moment"),
		"current local weather info" = list("sending local weather info now", "local weather data unavailable, contact regional on 953.5"),
		"nearby traffic info" = list("sending you current traffic info", "no available info in your area"),
		"remote telemetry data" = list("sending telemetry now", "no uplink from your ship, recheck your uplink and ask again"),
		"refueling information" = list("sending refueling information now", "no fuel for your ship class in this sector"),
		"a current system time sync" = list("sending time sync ping to you now", "your ship isn't compatible with our time sync, set time manually"),
		"current system starcharts" = list("transmitting current starcharts", "your request is queued, overloaded right now"),
		"permission to engage FTL" = list("permission to engage FTL granted, good day", "permission denied, wait for current traffic to pass"),
		"permission to depart orbit" = list("permission to depart granted, good day", "permission denied, wait for current traffic to pass"),
		"permission to enter orbit" = list("good day, permission to enter granted", "permission denied, wait for current traffic to pass")
	)
	var/chatter_type = force_chatter_type ? force_chatter_type : pick(5; "normal", 2; "emerg", "wrong_freq")
	var/yes = prob(source["legit"])
	var/request = pick(requests)
	var/callname = pick(alt_atc_names)
	var/response = requests[request][yes ? 1 : 2]
	var/full_request
	var/full_response
	var/full_closure
	switch(chatter_type)
		if("wrong_freq")
			callname = pick(wrong_atc_names)
			full_request = "[callname], this is [source["short_name"]] [mission_text], [pick(request_verb)] [request]."
			full_response = "[combined_name], this is [station_short_name] TraCon, wrong frequency. Switch to [rand(700, 999)].[rand(1, 9)]."
			full_closure = "[station_short_name] TraCon, understood, apologies."
		if("emerg")
			var/problem = pick("hull breaches on multiple decks", "unknown life forms on board", "a drive about to go critical", "lost attitude control", "asteroids impacting the hull", "an engine on fire", "a total loss of engine power", "a drive core instability", "hostile boarders", "instrument failure and zero visibility", "a containment failure in the hold", "a malfunctioning core intelligence")
			full_request = "This is [combined_name] declaring an emergency! We have [problem]!"
			full_response = "[combined_name], this is [station_short_name] TraCon, copy. Switch to emergency responder channel [rand(700, 999)].[rand(1, 9)]."
			full_closure = pick("[station_short_name] TraCon, okay, switching now!", "Roger, [station_short_name] TraCon!", "Switching!", "...")
		else
			full_request = "[callname], this is [source["short_name"]] [mission_text], [pick(request_verb)] [request]."
			full_response = "[combined_name], this is [station_short_name] TraCon, [response]."
			full_closure = "[station_short_name] TraCon, [yes ? "thank you" : "understood"], good day."
			if(source["motto"] && prob(source["annoying"]) && yes)
				full_closure += " " + source["motto"]
	return list(
		list("sender" = ship, "message" = full_request),
		list("sender" = null, "message" = full_response),
		list("sender" = ship, "message" = full_closure)
	)

/datum/controller/subsystem/atc_chatter/proc/random_conversation()
	var/list/lines = build_conversation()
	for(var/i = 1 to length(lines))
		var/list/line = lines[i]
		msg(line["message"], line["sender"])
		if(i < length(lines))
			sleep(5 SECONDS)

// Supply-dock ATC conversations adapted from Daedalus ATC conversation.
GLOBAL_LIST_INIT(atc_ship_names, list("Endeavour", "Intrepid", "Resolute", "Vanguard", "Harbinger", "Meridian", "Bastion", "Wayfarer", "Auctioneer"))

/datum/atc_conversation
	var/pilot_name = "Captain"
	var/atc_name
	var/vessel_name
	var/vessel_prefix
	/// Z levels to transmit the radio message to.
	var/list/levels
	/// Cache of ship name to prefix for consistency across a round.
	var/static/list/prefix_cache = list()

/datum/atc_conversation/New()
	atc_name = capitalize(station_name())
	if(GLOB.using_map && length(GLOB.using_map.station_levels))
		levels = list(GLOB.using_map.station_levels[1])
	generate_vessel_name()

/datum/atc_conversation/proc/generate_vessel_name()
	vessel_name = pick(GLOB.atc_ship_names)
	if(prefix_cache[vessel_name])
		vessel_prefix = prefix_cache[vessel_name]
		return
	vessel_prefix = pick("HUF", "FSC", "GOC", "FND")
	prefix_cache[vessel_name] = vessel_prefix

/datum/atc_conversation/proc/vessel_talk(message)
	transmit_speech("[vessel_prefix] [vessel_name]", message)

/datum/atc_conversation/proc/atc_talk(message)
	transmit_speech("[atc_name] ATC", message)

/datum/atc_conversation/proc/transmit_speech(speaker_name, message)
	if(GLOB.global_announcer)
		GLOB.global_announcer.autosay(message, speaker_name, "Supply")

/// The chatter loop. Blocking proc; call with INVOKE_ASYNC.
/datum/atc_conversation/proc/chatter()
	vessel_talk("[atc_name] Tower, [vessel_name], VFR, [round(rand(5000, 15000), 100)] to dock, requesting docking codes.")
	if(prob(10))
		var/squawk_num = rand(10000, 99990)
		atc_talk("[vessel_name], [atc_name], squawk [squawk_num] and ident.")
		sleep(rand(3 SECONDS, 7 SECONDS))
		vessel_talk("Squawk [squawk_num], [vessel_name].")
	sleep(rand(5 SECONDS, 9 SECONDS))
	atc_talk("[vessel_name], [atc_name], acknowledged, stand by.")
	sleep(rand(4 SECONDS, 8 SECONDS))
	vessel_talk("Copy.")
	var/heading = "[rand(1, 360)], [rand(1, 360)]"
	sleep(rand(2 SECONDS, 9 SECONDS))
	atc_talk("[vessel_name], [atc_name], docking codes transmitted, you are clear to land, fly heading [heading].")
	sleep(rand(9 SECONDS, 15 SECONDS))
	vessel_talk("[atc_name], [vessel_name], wilco, initiating approach, fly heading [heading].")
	if(prob(30))
		sleep(rand(4 SECONDS, 8 SECONDS))
		atc_talk("[vessel_name], [atc_name], make short approach.")
		sleep(rand(3 SECONDS, 6 SECONDS))
		vessel_talk("[atc_name], [vessel_name], acknowledged, making short approach.")
	else
		sleep(rand(10 SECONDS, 20 SECONDS))
	vessel_talk("[atc_name], [vessel_name], touch down achieved.")

/client/proc/toggle_atc_squelch()
	set name = "Toggle ATC Squelch"
	set category = "Admin"
	set desc = "Squelch or resume ambient ATC radio chatter."
	if(!check_rights(R_ADMIN))
		return
	if(!SSatc_chatter)
		return
	SSatc_chatter.toggle_squelch()
	to_chat(src, SPAN_NOTICE("ATC chatter [SSatc_chatter.squelched ? "squelched" : "resumed"]."))
	message_admins("[key_name_admin(src)] toggled ATC chatter squelch [SSatc_chatter.squelched ? "on" : "off"].")
