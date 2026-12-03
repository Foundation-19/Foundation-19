var/decl/appearance_manager/appearance_manager = new()

/decl/appearance_manager
	var/list/appearances_
	var/list/appearance_handlers_

/decl/appearance_manager/New()
	..()
	appearances_ = list()
	appearance_handlers_ = list()
	for(var/entry in subtypesof(/decl/appearance_handler))
		appearance_handlers_[entry] += new entry()

/decl/appearance_manager/proc/get_appearance_handler(handler_type)
	return appearance_handlers_[handler_type]

/decl/appearance_manager/proc/add_appearance(mob/viewer, datum/appearance_data/ad)
	var/PriorityQueue/pq = appearances_[viewer]
	if(!pq)
		pq = new/PriorityQueue(GLOBAL_PROC_REF(cmp_appearance_data))
		appearances_[viewer] = pq
		RegisterSignal(viewer, COMSIG_MOB_LOGIN, TYPE_PROC_REF(/decl/appearance_manager, apply_appearance_images))
		RegisterSignal(viewer, COMSIG_PARENT_QDELETING, TYPE_PROC_REF(/decl/appearance_manager, remove_appearances))
	pq.Enqueue(ad)
	reset_appearance_images(viewer)

/decl/appearance_manager/proc/remove_appearance(mob/viewer, datum/appearance_data/ad, refresh_images)
	var/PriorityQueue/pq = appearances_[viewer]
	pq.Remove(ad)
	if(viewer.client)
		viewer.client.images -= ad.images
	if(!pq.Length())
		UnregisterSignal(viewer, COMSIG_MOB_LOGIN)
		UnregisterSignal(viewer, COMSIG_PARENT_QDELETING)
		appearances_ -= viewer

/decl/appearance_manager/proc/remove_appearances(mob/viewer)
	// Signal handler for COMSIG_PARENT_QDELETING. The runtime fired when a
	// dummy was deleted without ever having appearances registered (viewer
	// not a key in appearances_ -> pq null -> pq.L null -= viewer).
	var/PriorityQueue/pq = appearances_[viewer]
	if(!pq)
		return
	for(var/entry in pq.L)
		var/datum/appearance_data/ad = entry
		ad.RemoveViewer(viewer, FALSE)
	appearances_ -= viewer
	if(viewer && !QDELETED(viewer))
		UnregisterSignal(viewer, COMSIG_MOB_LOGIN)
		UnregisterSignal(viewer, COMSIG_PARENT_QDELETING)

/decl/appearance_manager/proc/reset_appearance_images(mob/viewer)
	clear_appearance_images(viewer)
	apply_appearance_images(viewer)

/decl/appearance_manager/proc/clear_appearance_images(mob/viewer)
	if(!viewer.client)
		return
	var/PriorityQueue/pq = appearances_[viewer]
	if(!pq)
		return
	for(var/entry in pq.L)
		var/datum/appearance_data/ad = entry
		viewer.client.images -= ad.images

/decl/appearance_manager/proc/apply_appearance_images(mob/viewer)
	if(!viewer.client)
		return
	var/PriorityQueue/pq = appearances_[viewer]
	if(!pq)
		return
	for(var/entry in pq.L)
		var/datum/appearance_data/ad = entry
		viewer.client.images |= ad.images
