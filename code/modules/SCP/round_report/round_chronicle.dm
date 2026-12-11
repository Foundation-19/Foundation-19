/proc/_goi_relation_label(relation)
	if(relation <= -40)
		return "Hostile"
	if(relation < 0)
		return "Wary"
	if(relation == 0)
		return "Neutral"
	if(relation < 40)
		return "Cordial"
	return "Allied"

/proc/_intensity_tier_name(tier)
	switch(tier)
		if(1)
			return "Calm"
		if(2)
			return "Tension"
		if(3)
			return "Escalation"
		if(4)
			return "Crisis"
		if(5)
			return "Catastrophe"
	return "Calm"

/proc/gather_foundation_round_report()
	var/list/sections = list()

	var/tracked = 0
	var/contained = 0
	var/list/breached = list()
	var/breaches_round = 0
	var/top_designation = null
	var/top_level = -1
	if(GLOB.scp_research_tracker)
		breaches_round = GLOB.scp_research_tracker.total_breaches_this_round
		for(var/key in GLOB.scp_research_tracker.research_datums)
			var/datum/scp_research/research = GLOB.scp_research_tracker.research_datums[key]
			if(!research)
				continue
			tracked++
			if(research.containment_status == SCP_BREACHED)
				breached += "SCP-[research.designation]"
			else if(research.containment_status == SCP_CONTAINED)
				contained++
			if(research.research_level > top_level)
				top_level = research.research_level
				top_designation = research.designation

	var/most_breached_designation = null
	var/most_breached_count = 0
	var/busiest_designation = null
	var/busiest_count = 0
	var/top_tester = null
	var/top_tester_count = 0
	var/list/last_breach = null
	if(GLOB.scp_research_tracker)
		var/list/test_counts = list()
		var/list/tester_counts = list()
		for(var/key in GLOB.scp_research_tracker.research_datums)
			var/datum/scp_research/research_times = GLOB.scp_research_tracker.research_datums[key]
			if(research_times && research_times.times_breached > most_breached_count)
				most_breached_count = research_times.times_breached
				most_breached_designation = research_times.designation
		for(var/list/entry in GLOB.scp_research_tracker.test_log)
			if(!islist(entry))
				continue
			var/entry_desg = "[entry["designation"]]"
			var/entry_tester = "[entry["tester"]]"
			if(entry_desg && entry_desg != "null")
				test_counts[entry_desg] = (test_counts[entry_desg] || 0) + 1
			if(entry_tester && entry_tester != "null")
				tester_counts[entry_tester] = (tester_counts[entry_tester] || 0) + 1
		for(var/count_desg in test_counts)
			if(test_counts[count_desg] > busiest_count)
				busiest_count = test_counts[count_desg]
				busiest_designation = count_desg
		for(var/count_tester in tester_counts)
			if(tester_counts[count_tester] > top_tester_count)
				top_tester_count = tester_counts[count_tester]
				top_tester = count_tester
		if(length(GLOB.scp_research_tracker.breach_log))
			last_breach = GLOB.scp_research_tracker.breach_log[length(GLOB.scp_research_tracker.breach_log)]

	var/pool = 0
	var/earned = 0
	var/safety = 100
	var/nodes = 0
	var/achievements = 0
	if(GLOB.scp_research_director)
		pool = round(GLOB.scp_research_director.site_research_points, 1)
		earned = round(GLOB.scp_research_director.total_points_earned, 1)
		safety = GLOB.scp_research_director.safety_rating
		achievements = length(GLOB.scp_research_director.achievements)
		if(GLOB.scp_research_director.tech_tree)
			nodes = length(GLOB.scp_research_director.tech_tree.unlocked_nodes)

	var/stability = 100
	var/active_breaches = 0
	if(SSscp_persistence && SSscp_persistence.manager)
		stability = round(SSscp_persistence.manager.global_containment_stability)
		active_breaches = SSscp_persistence.manager.active_breaches

	var/morale_label = "Unknown"
	if(SSfacility_morale)
		morale_label = SSfacility_morale.get_morale_label()

	var/intensity_name = "Calm"
	var/intensity_score = 0
	var/policy_name = "Standard"
	if(SSintensity_director)
		intensity_name = _intensity_tier_name(SSintensity_director.intensity_tier)
		intensity_score = SSintensity_director.intensity_score
		if(SSintensity_director.policy)
			policy_name = SSintensity_director.policy.name

	var/list/hostile_gois = list()
	if(GLOB.goi_manager && length(GLOB.goi_manager.relations))
		for(var/group in GLOB.goi_manager.relations)
			if(GLOB.goi_manager.is_hostile(group))
				hostile_gois += group

	var/event_count = 0
	if(SSfoundation_events)
		var/list/seen_events = list()
		for(var/datum/foundation_event/event in SSfoundation_events.completed_events)
			if(!event || (event.name in seen_events))
				continue
			seen_events += event.name
		event_count = length(seen_events)

	var/dead_humans = 0
	for(var/mob/living/carbon/human/H in GLOB.human_mob_list)
		if(H.stat == DEAD)
			dead_humans++

	var/list/story = list()
	if(breaches_round == 0)
		story += "A quiet shift: no containment breaches were recorded."
	else if(breaches_round == 1)
		story += "Containment was tested: one breach was logged over the shift."
	else
		story += "Containment was tested: [breaches_round] breaches were logged over the shift."
	if(length(breached))
		story += "[length(breached)] anomalies remained loose at round end ([breached.Join(", ")])."
	else if(tracked)
		story += "Every tracked anomaly was secured by the end of the shift."
	if(top_designation)
		story += "Research attention centred on SCP-[top_designation], reaching [SCP_RESEARCH_TIER_NAME(top_level)]."
	if(morale_label != "Unknown")
		story += "Facility morale closed [lowertext(morale_label)]."
	if(length(hostile_gois))
		story += "[hostile_gois.Join(", ")] remained hostile to the Foundation."
	else
		story += "No Group of Interest was openly hostile."
	if(event_count)
		story += "[event_count] site events shaped the day."
	if(length(breached) >= 3 || stability < 40)
		story += "The site held, barely."
	else if(!length(breached))
		story += "A model shift; the site never wavered."
	else
		story += "The site held."
	sections += list(list("title" = "Round Summary", "lines" = list(story.Join(" "))))

	var/list/highlights = list()
	if(most_breached_count > 0)
		highlights += "Most-breached anomaly: SCP-[most_breached_designation] ([most_breached_count] time[most_breached_count == 1 ? "" : "s"])."
	if(busiest_designation)
		highlights += "Most-tested anomaly: SCP-[busiest_designation] ([busiest_count] test[busiest_count == 1 ? "" : "s"])."
	if(top_tester)
		highlights += "Most active researcher: [top_tester] ([top_tester_count] test[top_tester_count == 1 ? "" : "s"])."
	if(last_breach && islist(last_breach))
		highlights += "Most recent breach: SCP-[last_breach["designation"]] in [last_breach["area"]]."
	if(length(highlights))
		sections += list(list("title" = "Highlights", "lines" = highlights))

	sections += list(list("title" = "Research Division", "lines" = list(
		"Site research points: [pool]",
		"Total points earned: [earned]",
		"Safety rating: [safety]%",
		"Research nodes unlocked: [nodes]",
		"Achievements recorded: [achievements]",
	)))

	var/list/containment = list()
	containment += "Anomalies tracked: [tracked]"
	containment += "Contained at round end: [contained]"
	containment += "Containment breaches this round: [breaches_round]"
	if(length(breached))
		containment += "Loose at round end: [breached.Join(", ")]"
	else
		containment += "All tracked anomalies were contained at round end."
	sections += list(list("title" = "Containment", "lines" = containment))

	sections += list(list("title" = "Site Stability", "lines" = list(
		"Site containment stability: [stability]%",
		"Active breaches at round end: [active_breaches]",
	)))

	if(SSdepartment_reputation)
		var/list/reputation_lines = list()
		for(var/department in list("Command", "Science", "Security", "Medical", "Engineering", "Supply"))
			var/reputation = SSdepartment_reputation.get_reputation(department)
			if(isnull(reputation))
				continue
			reputation_lines += "[department]: [SSdepartment_reputation.get_reputation_label(reputation)]"
		if(length(reputation_lines))
			sections += list(list("title" = "Department Reputation", "lines" = reputation_lines))

	if(length(hostile_gois) || (GLOB.goi_manager && length(GLOB.goi_manager.relations)))
		var/list/goi_lines = list()
		for(var/group in GLOB.goi_manager.relations)
			var/relation = GLOB.goi_manager.get_relation(group)
			goi_lines += "[group]: [_goi_relation_label(relation)] ([relation])"
		sections += list(list("title" = "Groups of Interest", "lines" = goi_lines))

	if(event_count)
		var/list/event_lines = list()
		var/list/seen_names = list()
		for(var/datum/foundation_event/event in SSfoundation_events.completed_events)
			if(!event || (event.name in seen_names))
				continue
			seen_names += event.name
			event_lines += event.name
		sections += list(list("title" = "Site Events", "lines" = event_lines))

	sections += list(list("title" = "Intensity", "lines" = list(
		"Intensity: [intensity_name] ([intensity_score])",
		"Storyteller policy: [policy_name]",
	)))

	var/list/personnel = list()
	personnel += "Personnel present at round end: [length(GLOB.player_list)]"
	if(dead_humans)
		personnel += "Personnel casualties observed: [dead_humans]"
	sections += list(list("title" = "Personnel", "lines" = personnel))

	return sections

/proc/format_foundation_round_report_html(list/sections)
	var/html = "<div class='danger'>"
	for(var/list/section in sections)
		html += "<h2>[section["title"]]</h2><ul>"
		for(var/line in section["lines"])
			html += "<li>[line]</li>"
		html += "</ul>"
	html += "</div>"
	return html

/proc/write_foundation_chronicle(list/sections)
	var/list/entry = list(
		"time" = station_time_timestamp(),
		"world_time" = world.time,
		"mode" = (SSticker && SSticker.mode) ? SSticker.mode.name : "Unknown",
		"sections" = sections,
	)
	var/list/history = list()
	if(fexists("data/foundation_chronicle.json"))
		var/raw = file2text("data/foundation_chronicle.json")
		if(raw)
			try
				history = json_decode(raw)
			catch
				history = list()
	if(!islist(history))
		history = list()
	history += list(entry)
	if(length(history) > 200)
		history.Cut(1, length(history) - 199)
	var/chronicle_file = file("data/foundation_chronicle.json")
	chronicle_file << json_encode(history)
	log_game("Foundation Chronicle: round entry recorded ([SSticker && SSticker.mode ? SSticker.mode.name : "Unknown"]).")

/proc/write_foundation_chronicle_text(list/sections)
	var/list/text_lines = list()
	text_lines += "===== [station_time_timestamp()] | [SSticker && SSticker.mode ? SSticker.mode.name : "Unknown"] ====="
	for(var/list/section in sections)
		text_lines += section["title"]
		for(var/line in section["lines"])
			text_lines += "  - [line]"
	text_lines += ""
	var/chronicle_text = file("data/foundation_chronicle.txt")
	chronicle_text << text_lines.Join("\n")

/proc/broadcast_foundation_round_report()
	var/list/sections = gather_foundation_round_report()
	if(!length(sections))
		return
	to_world("<br><H1>Foundation Round Chronicle</H1>")
	to_world(format_foundation_round_report_html(sections))
	write_foundation_chronicle(sections)
	write_foundation_chronicle_text(sections)
