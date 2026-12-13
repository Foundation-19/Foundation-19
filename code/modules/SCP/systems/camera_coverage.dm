/proc/get_covering_cameras(atom/target, max_range = 11)
	var/list/covering = list()
	var/turf/T = get_turf(target)
	if(!T)
		return covering
	for(var/obj/machinery/camera/C in range(max_range, T))
		if(!C.can_use())
			continue
		if(get_dist(C, T) > C.view_range)
			continue
		if(target in C.can_see())
			covering += C
	return covering

/proc/is_under_camera_coverage(atom/target, max_range = 11)
	var/turf/T = get_turf(target)
	if(!T)
		return FALSE
	for(var/obj/machinery/camera/C in range(max_range, T))
		if(!C.can_use())
			continue
		if(get_dist(C, T) > C.view_range)
			continue
		if(target in C.can_see())
			return TRUE
	return FALSE

SUBSYSTEM_DEF(camera_coverage)
	name = "Camera Coverage"
	flags = SS_BACKGROUND
	wait = 10 SECONDS

	var/report_cooldown = 90 SECONDS
	var/announce_cooldown = 20 SECONDS
	var/next_announce = 0
	var/list/last_report = list()

/datum/controller/subsystem/camera_coverage/fire()
	if(!SSticker || !SSticker.HasRoundStarted())
		return
	if(!length(GLOB.SCP_list))
		return
	if(world.time < next_announce)
		return
	for(var/atom/A in GLOB.SCP_list)
		if(QDELETED(A) || !ismob(A))
			continue
		var/mob/M = A
		if(M.stat == DEAD)
			continue
		var/datum/scp/scp_datum = A.SCP
		if(!scp_datum || !scp_datum.research)
			continue
		if(scp_datum.research.containment_status != SCP_BREACHED)
			continue
		var/desg = "[scp_datum.designation]"
		if(world.time < (last_report[desg] || 0) + report_cooldown)
			continue
		var/list/cams = get_covering_cameras(A)
		if(!length(cams))
			continue
		var/obj/machinery/camera/C = cams[1]
		var/area/cam_area = get_area(C)
		last_report[desg] = world.time
		next_announce = world.time + announce_cooldown
		priority_announcement.Announce("Camera feed [C.c_tag ? C.c_tag : "unknown"] has visual contact with SCP-[desg] near [cam_area ? cam_area.name : "the site"]. Security respond.", "Camera Network")
		return
