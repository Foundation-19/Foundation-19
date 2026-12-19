/proc/get_multiz_overlay_turfs(atom/source)
	var/list/result = list()
	if(!source)
		return result
	var/turf/source_turf = get_turf(source)
	if(!source_turf)
		return result
	if(istype(source, /atom/movable))
		var/atom/movable/movable_source = source
		for(var/atom/movable/OO in movable_source.get_above_oo())
			var/turf/OT = get_turf(OO)
			if(OT)
				result |= OT
		return result
	var/turf/current = source_turf
	while(TRUE)
		var/turf/above = GetAbove(current)
		if(!TURF_IS_MIMICING(above))
			break
		result |= above
		current = above
	return result

/proc/can_hear_through_openspace(atom/listener, atom/origin, range = world.view)
	var/turf/listener_turf = get_turf(listener)
	var/turf/origin_turf = get_turf(origin)
	if(!listener_turf || !origin_turf || listener_turf.z == origin_turf.z || range <= 0)
		return FALSE
	if(origin_turf.z < listener_turf.z)
		for(var/turf/OT in get_multiz_overlay_turfs(origin))
			if(OT.z == listener_turf.z && get_dist(OT, listener_turf) <= range)
				return TRUE
	else
		for(var/turf/LT in get_multiz_overlay_turfs(listener))
			if(LT.z == origin_turf.z && get_dist(LT, origin_turf) <= range)
				return TRUE
	return FALSE

/proc/get_multiz_mobs_below(atom/source, range = world.view)
	var/turf/source_turf = get_turf(source)
	if(!source_turf)
		return list()
	var/list/result = list()
	for(var/mob/M in GLOB.player_list)
		if(!M || M == source || M.z >= source_turf.z)
			continue
		var/list/overs = M.get_above_oo()
		if(!length(overs))
			continue
		for(var/atom/movable/OO in overs)
			var/turf/OT = get_turf(OO)
			if(OT && OT.z == source_turf.z && get_dist(OT, source_turf) <= range)
				result += M
				break
	return result

/proc/get_multiz_hearers(atom/source, range = world.view)
	var/turf/source_turf = get_turf(source)
	if(!source_turf)
		return list()
	var/list/result = list()
	for(var/mob/M in GLOB.player_list)
		if(!M || M == source || !M.client)
			continue
		var/turf/MT = get_turf(M)
		if(!MT || MT.z == source_turf.z)
			continue
		if(M.can_hear(source_turf))
			result += M
	return result

/proc/broadcast_multiz_audible(atom/source, message, deaf_message, range = world.view, checkghosts = null, list/exclude_objs = null, list/exclude_mobs = null)
	if(!source)
		return
	var/list/seen = list()
	if(istype(source, /atom/movable))
		var/atom/movable/movable_source = source
		for(var/atom/movable/OO in movable_source.get_above_oo())
			var/turf/ST = get_turf(OO)
			if(!ST)
				continue
			var/list/mobs = list()
			var/list/objs = list()
			get_mobs_and_objs_in_view_fast(ST, range, mobs, objs, checkghosts)
			for(var/mob/M in mobs)
				if(M == source || (M in seen))
					continue
				if(exclude_mobs?.len && (M in exclude_mobs))
					continue
				if(get_dist(ST, get_turf(M)) > range)
					continue
				seen += M
				M.show_message(message, AUDIBLE_MESSAGE, deaf_message, VISIBLE_MESSAGE)
			for(var/obj/O in objs)
				if(exclude_objs?.len && (O in exclude_objs))
					continue
				O.show_message(message, AUDIBLE_MESSAGE, deaf_message, VISIBLE_MESSAGE)
	for(var/mob/M in get_multiz_mobs_below(source, range))
		if(M in seen)
			continue
		if(exclude_mobs?.len && (M in exclude_mobs))
			continue
		seen += M
		M.show_message(message, AUDIBLE_MESSAGE, deaf_message, VISIBLE_MESSAGE)
