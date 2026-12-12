SUBSYSTEM_DEF(icon_update)
	name = "Icon Updates"
	wait = 1	// ticks
	flags = SS_TICKER
	priority = SS_PRIORITY_ICON_UPDATE
	init_order = SS_INIT_ICON_UPDATE

	// atoms waiting for update_icon(); used as a stack so the newest runs first~
	var/list/queue_refs = list()
	// args for the atom at the same index in queue_refs; null when it was queued without args~
	var/list/queue_args = list()

/datum/controller/subsystem/icon_update/stat_entry(msg)
	.=..("[msg] QU:[length(queue_refs)]")

/datum/controller/subsystem/icon_update/Initialize()
	fire(FALSE, TRUE)
	..()

/datum/controller/subsystem/icon_update/fire(resumed = FALSE, no_mc_tick = FALSE)
	if(!length(queue_refs))
		suspend()
		return

	while(length(queue_refs))
		// atoms on a map still loading aren't set up yet; StopLoadingMap() wakes us again~
		if(Master.map_loading)
			return

		var/index = length(queue_refs)
		var/atom/A = queue_refs[index]
		var/list/argv = index <= length(queue_args) ? queue_args[index] : null
		queue_refs.len = index - 1
		queue_args.len = min(length(queue_args), index - 1)

		A.icon_update_queued = FALSE
		// the atom was deleted while it waited; redrawing it would only runtime~
		if(QDELETED(A))
			continue

		if(islist(argv))
			A.update_icon(arglist(argv))
		else
			A.update_icon()

		if(no_mc_tick)
			CHECK_TICK
		else if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/icon_update/StartLoadingMap()
	suspend()

/datum/controller/subsystem/icon_update/StopLoadingMap()
	wake()

// TRUE while this atom waits in SSicon_update; stops it being queued twice~
/atom/var/icon_update_queued = FALSE

/atom/proc/queue_icon_update(...)
	// already waiting; the one queued redraw covers this call too~
	if(icon_update_queued)
		return
	icon_update_queued = TRUE
	var/list/queue_refs = SSicon_update.queue_refs
	queue_refs += src
	// keep both lists the same length even if a runtime left them out of step~
	SSicon_update.queue_args.len = length(queue_refs)
	SSicon_update.queue_args[length(queue_refs)] = length(args) ? args : null
	SSicon_update.wake()
