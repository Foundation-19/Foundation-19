var/datum/controller/transfer_controller/transfer_controller

/datum/controller/transfer_controller
	var/timerbuffer = 0 //buffer for time check

/datum/controller/transfer_controller/New()
	timerbuffer = config.vote_autotransfer_initial
	// Highlander-style: only one live controller; the SSmisc init can run
	// twice across MC restarts and a stale global would fail GC.
	if(istype(transfer_controller) && transfer_controller != src)
		qdel(transfer_controller)
	transfer_controller = src
	START_PROCESSING(SSprocessing, src)

/datum/controller/transfer_controller/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	// clear the global before ..() so nothing holds the deleted datum
	if(transfer_controller == src)
		transfer_controller = null
	. = ..()

/datum/controller/transfer_controller/Process()
	if (time_till_transfer_vote() <= 0)
		SSvote.initiate_vote(/datum/vote/transfer, forced = 1)
		timerbuffer += config.vote_autotransfer_interval

/datum/controller/transfer_controller/proc/time_till_transfer_vote()
	return timerbuffer - (world.time - SSticker.round_start_time) - (1 MINUTE)
