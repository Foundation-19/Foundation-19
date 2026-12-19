/proc/goi_rep_job_title(group)
	switch(group)
		if(FACTION_UIU)
			return "Unusual Incidents Unit Liaison"
		if(FACTION_MC_D)
			return "Marshall, Carter, and Dark Liaison"
		if(FACTION_GOLDBACKER_REINZ)
			return "Goldbaker-Reinz Liaison"
	return "Global Occult Coalition Representative"

/datum/goi_asset_deployment
	var/asset_id = ""
	var/name = "GOI Field Team"
	var/group = null
	var/datum/goi_asset/deployment/template = null
	var/weakref/sponsor_ref = null
	var/turf/spawn_turf = null
	var/started_at = 0
	var/expires_at = 0
	var/max_members = 3
	var/joining = TRUE
	var/ended = FALSE
	var/paid = FALSE
	var/list/joined_members = list()

/datum/goi_asset_deployment/New(datum/goi_asset/deployment/template_type, new_group, mob/living/carbon/human/sponsor)
	template = template_type
	group = new_group
	if(template)
		asset_id = template.id
		name = template.name
		max_members = max(1, template.max_members)
	sponsor_ref = sponsor ? weakref(sponsor) : null
	started_at = world.time
	var/join_window = template ? template.join_window : 2 MINUTES
	expires_at = started_at + join_window
	joined_members = list()

/datum/goi_asset_deployment/proc/find_spawn_turf(mob/living/carbon/human/sponsor)
	var/turf/base = sponsor ? get_turf(sponsor) : null
	if(!base)
		var/atom/landmark = locate("start*Global Occult Coalition Representative")
		base = get_turf(landmark)
	if(!base)
		return null
	if(!base.density && !istype(base, /turf/space))
		return base
	for(var/turf/T in range(2, base))
		if(!T.density && !istype(T, /turf/space))
			return T
	return base

/datum/goi_asset_deployment/proc/begin(datum/controller/subsystem/goi_operations/ss, mob/living/carbon/human/sponsor, force = FALSE)
	if(!ss || !template || ended)
		return FALSE
	if(!force && ss.has_active_deployment(group))
		return FALSE
	spawn_turf = find_spawn_turf(sponsor)
	if(!spawn_turf)
		return FALSE
	paid = !force
	ss.active_deployments += src
	var/area/A = get_area(spawn_turf)
	var/area_name = A ? A.name : "the site"
	if(template.announcement_text)
		priority_announcement.Announce("[template.announcement_text] Location: [area_name].", "[group] Field Deployment")
	log_game("GOI Operations: [group] deployment [asset_id] opened at [area_name] ([spawn_turf.x],[spawn_turf.y],[spawn_turf.z]).")
	ss.record_event(ss.get_state(group), "[name] deployment authorized.")
	notify_ghosts()
	ss.update_ui()
	return TRUE

/datum/goi_asset_deployment/proc/resolve_sponsor()
	if(!sponsor_ref)
		return null
	var/mob/living/carbon/human/S = sponsor_ref.resolve()
	return istype(S) ? S : null

/datum/goi_asset_deployment/proc/get_member_count()
	var/count = 0
	var/list/remaining = list()
	for(var/weakref/W in joined_members)
		var/mob/M = W.resolve()
		if(istype(M) && !QDELETED(M))
			count++
			remaining += W
	joined_members = remaining
	return count

/datum/goi_asset_deployment/proc/get_live_member_count()
	var/count = 0
	for(var/weakref/W in joined_members)
		var/mob/M = W.resolve()
		if(istype(M) && !QDELETED(M) && M.stat != DEAD)
			count++
	return count

/datum/goi_asset_deployment/proc/is_member(mob/M)
	if(!M)
		return FALSE
	for(var/weakref/W in joined_members)
		var/mob/other = W.resolve()
		if(other == M)
			return TRUE
	return FALSE

/datum/goi_asset_deployment/proc/should_close()
	return joining && world.time >= expires_at

/datum/goi_asset_deployment/proc/notify_ghosts()
	if(!spawn_turf)
		return
	var/job_title = goi_rep_job_title(group)
	for(var/mob/O in GLOB.player_list)
		if(!O.client)
			continue
		if(!isobserver(O) && !isnewplayer(O))
			continue
		if(!O.MayRespawn())
			continue
		if(jobban_isbanned(O, job_title))
			continue
		var/link = "<a href='byond://?src=\ref[src];join=1'>(Join)</a>"
		var/follow = isobserver(O) ? ghost_follow_link(spawn_turf, O) : ""
		var/area/area_ref = get_area(spawn_turf)
		var/location_text = area_ref ? area_ref.name : "the site"
		var/suffix = ""
		if(length(follow))
			suffix = " ([follow])"
		to_chat(O, SPAN_NOTICE("A [name] for [group] has been requested at [location_text]. [link][suffix]"))

/datum/goi_asset_deployment/Topic(href, href_list)
	if(..())
		return
	if(href_list["join"])
		if(!usr)
			return
		try_join(usr, TRUE)

/datum/goi_asset_deployment/proc/try_join(mob/candidate, feedback = TRUE)
	if(!candidate)
		return FALSE
	if(ended || !joining)
		if(feedback)
			to_chat(candidate, SPAN_WARNING("That deployment is no longer accepting personnel."))
		return FALSE
	if(world.time >= expires_at)
		close_joining("Join window expired.")
		if(feedback)
			to_chat(candidate, SPAN_WARNING("That deployment's join window has closed."))
		return FALSE
	if(get_member_count() >= max_members)
		close_joining("Team full.")
		if(feedback)
			to_chat(candidate, SPAN_WARNING("That team is already full."))
		return FALSE
	if(!isobserver(candidate) && !isnewplayer(candidate))
		if(feedback)
			to_chat(candidate, SPAN_WARNING("You need to be an observer or new player to join a GOI field team."))
		return FALSE
	if(!candidate.MayRespawn())
		if(feedback)
			to_chat(candidate, SPAN_WARNING("You cannot join a GOI field team right now."))
		return FALSE
	var/job_title = goi_rep_job_title(group)
	if(jobban_isbanned(candidate, job_title))
		if(feedback)
			to_chat(candidate, SPAN_WARNING("You are banned from this GOI role."))
		return FALSE
	if(!template || !spawn_turf)
		return FALSE
	var/is_leader = (get_member_count() == 0)
	var/outfit_path = is_leader ? template.leader_outfit : template.member_outfit
	var/id_path = is_leader ? template.leader_id_type : template.member_id_type
	var/role = is_leader ? template.leader_role : template.member_role
	if(!outfit_path || !id_path)
		return FALSE
	var/candidate_key = candidate.ckey
	if(!candidate_key)
		return FALSE
	var/mob/living/carbon/human/H = new(spawn_turf)
	H.ckey = candidate_key
	if(!H.mind)
		H.mind = new /datum/mind(candidate_key)
		H.mind.current = H
	var/decl/hierarchy/outfit/outfit = outfit_by_type(outfit_path)
	if(outfit)
		dressup_human(H, outfit, TRUE)
	H.add_language(LANGUAGE_ENGLISH)
	H.job = role
	if(H.mind)
		H.mind.assigned_role = role
		H.mind.role_alt_title = null
		H.mind.special_role = role
	var/obj/item/card/id/W = H.GetIdCard()
	if(W)
		W.assignment = role
		H.set_id_info(W)
	joined_members += weakref(H)
	var/sponsor_name = "your GOI representative"
	var/mob/living/carbon/human/sponsor_mob = resolve_sponsor()
	if(sponsor_mob)
		sponsor_name = sponsor_mob.real_name
	to_chat(H, SPAN_NOTICE("<b>You are a [role] of [group].</b>"))
	to_chat(H, SPAN_NOTICE(template.welcome_text))
	to_chat(H, SPAN_NOTICE("Report to [sponsor_name] and coordinate with your team. Follow the rules and adminhelp if unsure."))
	if(is_leader)
		to_chat(H, SPAN_NOTICE("You are the team leader. Up to [max_members - 1] more team members may join shortly."))
	playsound(H, 'sounds/machines/chime.ogg', 40, 1)
	log_game("GOI Operations: [key_name(H)] joined [group] deployment [asset_id] as [role].")
	if(SSgoi_operations)
		var/datum/goi_faction_state/S = SSgoi_operations.get_state(group)
		if(S)
			SSgoi_operations.record_event(S, "[role] joined [name] deployment.")
		SSgoi_operations.update_ui()
	if(get_member_count() >= max_members)
		close_joining("Team full.")
	return TRUE

/datum/goi_asset_deployment/proc/close_joining(reason = "Join window expired.")
	if(!joining)
		return
	joining = FALSE
	var/datum/controller/subsystem/goi_operations/ss = SSgoi_operations
	log_game("GOI Operations: [group] deployment [asset_id] closed joining ([reason]).")
	if(get_member_count() <= 0)
		if(paid && ss)
			var/datum/goi_faction_state/S = ss.get_state(group)
			if(S && template)
				ss.add_favour(group, template.cost, "deployment refund [asset_id]")
				ss.record_event(S, "[name] deployment expired with no personnel; favour refunded.")
		end_deployment(reason)

/datum/goi_asset_deployment/proc/end_deployment(reason = "Deployment ended.")
	if(ended)
		return
	joining = FALSE
	ended = TRUE
	var/datum/controller/subsystem/goi_operations/ss = SSgoi_operations
	if(ss)
		ss.active_deployments -= src
		ss.update_ui()
	log_game("GOI Operations: [group] deployment [asset_id] ended ([reason]).")
	joined_members.Cut()
