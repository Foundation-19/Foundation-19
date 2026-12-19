// A datum for sounds that need to loop, with a high amount of configurability.
/datum/looping_sound
	// (list or soundfile) Since this can be either a list or a single soundfile you can have random sounds.
	var/mid_sounds
	// The length of time to wait between playing mid_sounds.
	var/mid_length
	// Override for volume of start sound.
	var/start_volume
	// (soundfile) Played before starting the mid_sounds loop.
	var/start_sound
	// How long to wait before starting the main loop after playing start_sound.
	var/start_length
	// Override for volume of end sound.
	var/end_volume
	// (soundfile) The sound played after the main loop has concluded.
	var/end_sound
	// Sound output volume.
	var/volume = 100
	// Whether or not the sounds will vary in pitch when played.
	var/vary = FALSE
	// The extra range of the sound in tiles, defaults to 0.
	var/extrarange = 0
	// Are we ignoring walls? Defaults to TRUE.
	var/ignore_walls = TRUE
	// Whether to skip the starting sounds.
	var/skip_starting_sounds = FALSE
	// The max amount of loops to run for (0 = unlimited).
	var/max_loops = 0

	// State stuff
	// The source of the sound, or the recipient of the sound.
	var/atom/parent
	// The ID of the timer that's used to loop the sounds.
	var/timer_id
	// Has the looping started yet?
	var/loop_started = FALSE

/datum/looping_sound/New(_parent, start_immediately = FALSE, _direct = FALSE, _skip_starting_sounds = FALSE)
	if (!mid_sounds)
		WARNING("A looping sound datum was created without sounds to play.")
		return
	set_parent(_parent)
	skip_starting_sounds = _skip_starting_sounds
	if (start_immediately)
		start()

/datum/looping_sound/Destroy()
	stop(TRUE)
	return ..()

// Kickstart the sound sequence; optionally changes the parent atom.
/datum/looping_sound/proc/start(on_behalf_of)
	if (on_behalf_of)
		set_parent(on_behalf_of)
	if (timer_id)
		return
	on_start()

// Stop the sound loop; null_parent also detaches from the parent atom.
/datum/looping_sound/proc/stop(null_parent = FALSE)
	if (!timer_id)
		if (null_parent)
			set_parent(null)
		return
	deltimer(timer_id)
	timer_id = null
	loop_started = FALSE
	on_stop()
	if (null_parent)
		set_parent(null)

/datum/looping_sound/proc/start_sound_loop()
	loop_started = TRUE
	sound_loop(world.time)
	timer_id = addtimer(CALLBACK(src, PROC_REF(sound_loop), world.time), mid_length, TIMER_STOPPABLE | TIMER_LOOP)

/datum/looping_sound/proc/sound_loop(start_time)
	if (max_loops && world.time >= start_time + mid_length * max_loops)
		stop()
		return
	if (!length(mid_sounds))
		stop()
		return
	play(get_sound())

// The sound we should now be playing.
/datum/looping_sound/proc/get_sound(_mid_sounds)
	var/play_from = _mid_sounds || mid_sounds
	if (isfile(play_from))
		return play_from
	return pickweight(play_from)

/datum/looping_sound/proc/on_start()
	var/start_wait = 0
	if (start_sound && !skip_starting_sounds)
		play(start_sound, start_volume)
		start_wait = start_length
	timer_id = addtimer(CALLBACK(src, PROC_REF(start_sound_loop)), start_wait, TIMER_STOPPABLE)

/datum/looping_sound/proc/on_stop()
	if (end_sound && loop_started)
		play(end_sound, end_volume)

/datum/looping_sound/proc/play(soundfile, volume_override)
	playsound(parent, soundfile, volume_override || volume, vary, extrarange, ignore_walls = ignore_walls)

/datum/looping_sound/proc/set_parent(new_parent)
	parent = new_parent

/datum/looping_sound/proc/is_active()
	return !!timer_id

// Placed here so the microwave/oven/grill subtypes can live next to the machinery

/datum/looping_sound/grill
	mid_sounds = list('sounds/machines/grill/grillsizzle.ogg' = 1)
	mid_length = 18
	volume = 50
	extrarange = SHORT_RANGE_SOUND_EXTRARANGE

/datum/looping_sound/oven
	start_sound = 'sounds/machines/oven/oven_loop_start.ogg'
	start_length = 12
	mid_sounds = list('sounds/machines/oven/oven_loop_mid.ogg' = 1)
	mid_length = 13
	end_sound = 'sounds/machines/oven/oven_loop_end.ogg'
	volume = 15
	extrarange = SHORT_RANGE_SOUND_EXTRARANGE

/datum/looping_sound/microwave
	start_sound = 'sounds/machines/microwave/microwave-start.ogg'
	start_length = 10
	mid_sounds = list('sounds/machines/microwave/microwave-mid1.ogg' = 1, 'sounds/machines/microwave/microwave-mid2.ogg' = 1)
	mid_length = 10
	end_sound = 'sounds/machines/microwave/microwave-end.ogg'
	volume = 30
	extrarange = SHORT_RANGE_SOUND_EXTRARANGE

/datum/looping_sound/telephone/ring
	mid_sounds = 'sounds/machines/telephone/ring_incoming.ogg'
	mid_length = 6.2 SECONDS

/datum/looping_sound/telephone/busy
	start_sound = 'sounds/machines/telephone/callstation_unavailable.ogg'
	start_length = 5.7 SECONDS
	mid_sounds = 'sounds/machines/telephone/phone_busy.ogg'
	mid_length = 5 SECONDS
	volume = 30
	extrarange = -12

/datum/looping_sound/telephone/busy/hangup
	//Same as above, but remote hangup sound.
	start_sound = 'sounds/machines/telephone/remote_hangup.ogg'
	start_length = 0.6 SECONDS

/datum/looping_sound/telephone/ring/outgoing
	start_sound = 'sounds/machines/telephone/dial.ogg'
	start_length = 3.2 SECONDS
	mid_sounds = 'sounds/machines/telephone/ring_outgoing.ogg'
	mid_length = 2.1 SECONDS
	end_sound = 'sounds/machines/telephone/remote_pickup.ogg'
	volume = 10
