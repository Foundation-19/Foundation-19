SUBSYSTEM_DEF(research_collaboration)
	name = "Research Collaboration"
	wait = 60 SECONDS

	var/list/zone_last_bonus = list()
	var/zone_bonus_cooldown = 5 MINUTES
	var/min_researchers = 2

/datum/controller/subsystem/research_collaboration/proc/has_science_access(obj/item/card/id/id_card)
	if(!id_card)
		return FALSE
	for(var/token in list(ACCESS_SCIENCE_LVL1, ACCESS_SCIENCE_LVL2, ACCESS_SCIENCE_LVL3, ACCESS_SCIENCE_LVL4, ACCESS_SCIENCE_LVL5))
		if(token in id_card.access)
			return TRUE
	return FALSE

/datum/controller/subsystem/research_collaboration/fire(resumed = 0)
	if(!GLOB.scp_research_director)
		return
	var/list/zones = list()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(QDELETED(H) || H.stat == DEAD || !H.client)
			continue
		if(!has_science_access(H.GetIdCard()))
			continue
		var/zone = scp_zone_of(get_area(H))
		if(!zone)
			continue
		if(!zones[zone])
			zones[zone] = list()
		zones[zone] += H
	for(var/zone in zones)
		var/list/people = zones[zone]
		if(length(people) < min_researchers)
			continue
		if(world.time < (zone_last_bonus[zone] || 0) + zone_bonus_cooldown)
			continue
		zone_last_bonus[zone] = world.time
		var/bonus = (length(people) - 1) * 2
		var/credited = GLOB.scp_research_director.award_pool_points(bonus, "collaboration:[zone]")
		for(var/mob/living/carbon/human/H in people)
			to_chat(H, SPAN_NOTICE("Collaboration bonus! [length(people)] researchers in [zone]. Site research +[credited]."))
