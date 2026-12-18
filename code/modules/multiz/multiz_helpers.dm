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
				if(get_dist(source, M) > range)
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
