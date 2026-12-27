GLOBAL_DATUM_INIT(sound_player, /decl/sound_player, new)

/*
	A sound player/manager for looping 3D sound effects.

	Due to how the BYOND sound engine works a sound datum must be played on a specific channel for updates to work properly.
	If a channel is not assigned it will just result in a new sound effect playing, even if re-using the same datum instance.
	We also use the channel to play a null-sound on Stop(), just in case BYOND clients don't like having a large nuber, albeit stopped, looping sounds.

	As such there is a maximum limit of 1024 sound sources, with further limitations due to some channels already being potentially in use.
	However, multiple sources may share the same sound_id and there is a best-effort attempt to play the closest source where possible.
	The line above is currently a lie. Will probably just have to enforce moderately short sound ranges.
*/

/decl/sound_player
	var/list/taken_channels // taken_channels and source_id_uses can be merged into one but would then require a meta-object to store the different values I desire.
	var/list/sound_tokens_by_sound_id

/decl/sound_player/New()
	..()
	taken_channels = list()
	sound_tokens_by_sound_id = list()


//This can be called if either we're doing whole sound setup ourselves or it will be as part of from-file sound setup
/decl/sound_player/proc/PlaySoundDatum(atom/source, sound_id, sound/sound, range, prefer_mute)
	var/token_type = isnum(sound.environment) ? /datum/sound_token : /datum/sound_token/static_environment
	return new token_type(source, sound_id, sound, range, prefer_mute)

/decl/sound_player/proc/PlayLoopingSound(atom/source, sound_id, sound, volume, range, falloff = 1, echo, frequency, prefer_mute)
	var/sound/S = istype(sound, /sound) ? sound : new(sound)
	S.environment = 0 // Ensures a 3D effect even if x/y offset happens to be 0 the first time it's played
	S.volume  = volume
	S.falloff = falloff
	S.echo = echo
	S.frequency = frequency
	S.repeat = TRUE

	return PlaySoundDatum(source, sound_id, S, range, prefer_mute)

/decl/sound_player/proc/PrivStopSound(datum/sound_token/sound_token)
	var/channel = sound_token.sound.channel
	var/sound_id = sound_token.sound_id

	var/sound_tokens = sound_tokens_by_sound_id[sound_id]
	if(!(sound_token in sound_tokens))
		return
	sound_tokens -= sound_token
	if(length(sound_tokens))
		return

	GLOB.sound_channels.ReleaseChannel(channel)
	taken_channels -= sound_id
	sound_tokens_by_sound_id -= sound_id

/decl/sound_player/proc/PrivGetChannel(datum/sound_token/sound_token)
	var/sound_id = sound_token.sound_id

	. = taken_channels[sound_id] // Does this sound_id already have an assigned channel?
	if(!.) // If not, request a new one.
		. = GLOB.sound_channels.RequestChannel(sound_id)
		if(!.) // Oh no, still no channel. Abort
			return
		taken_channels[sound_id] = .

	var/sound_tokens = sound_tokens_by_sound_id[sound_id]
	if(!sound_tokens)
		sound_tokens = list()
		sound_tokens_by_sound_id[sound_id] = sound_tokens
	sound_tokens += sound_token

/*
	Outwardly this is a merely a toke/little helper that a user utilize to adjust sounds as desired (and possible).
	In reality this is where the heavy-lifting happens.
*/
/datum/sound_token
	var/atom/source    // Where the sound originates from
	var/list/listeners // Assoc: Atoms hearing this sound, and their sound datum
	var/range          // How many turfs away the sound will stop playing completely
	var/prefer_mute    // If sound should be muted instead of stopped when mob moves out of range. In the general case this should be avoided because listeners will remain tracked.
	var/sound/sound    // Sound datum, holds most sound relevant data
	var/sound_id       // The associated sound id, used for cleanup
	var/status = 0     // Paused, muted, running? Global for all listeners
	var/listener_status// Paused, muted, running? Specific for the given listener.
	var/const/SOUND_STOPPED = 0x8000

	var/datum/proximity_trigger/square/proxy_listener
	var/list/can_be_heard_from

/datum/sound_token/New(atom/source, sound_id, sound/sound, range = 4, prefer_mute = FALSE)
	..()
	if(!istype(source))
		CRASH("Invalid sound source: [log_info_line(source)]")
	if(!istype(sound))
		CRASH("Invalid sound: [log_info_line(sound)]")
	if(sound.repeat && !sound_id)
		CRASH("No sound id given")
	if(!PrivIsValidEnvironment(sound.environment))
		CRASH("Invalid sound environment: [log_info_line(sound.environment)]")

	src.prefer_mute = prefer_mute
	src.range       = range
	src.source      = source
	src.sound       = sound
	src.sound_id    = sound_id

	if(sound.repeat) // Non-looping sounds may not reserve a sound channel due to the risk of not hearing when someone forgets to stop the token
		var/channel = GLOB.sound_player.PrivGetChannel(src) //Attempt to find a channel
		if(!isnum(channel))
			CRASH("All available sound channels are in active use.")
		sound.channel = channel
	else
		sound.channel = 0

	listeners = list()
	listener_status = list()

	// the source may already have a token from an earlier lifetime of this
	// sound id; re-registration is intentional
	RegisterSignal(source, COMSIG_PARENT_QDELETING, TYPE_PROC_REF(/datum, qdel_self), TRUE)

	if(ismovable(source))
		proxy_listener = new(source, TYPE_PROC_REF(/datum/sound_token, PrivAddListener), TYPE_PROC_REF(/datum/sound_token, PrivLocateListeners), range, proc_owner = src)
		proxy_listener.register_turfs()

/datum/sound_token/Destroy()
	Stop()
	. = ..()

/datum/sound_token/proc/SetVolume(new_volume)
	new_volume = Clamp(new_volume, 0, 100)
	if(sound.volume == new_volume)
		return
	sound.volume = new_volume
	PrivUpdateListeners()

/datum/sound_token/proc/Mute()
	PrivUpdateStatus(status|SOUND_MUTE)

/datum/sound_token/proc/Unmute()
	PrivUpdateStatus(status & ~SOUND_MUTE)

/datum/sound_token/proc/Pause()
	PrivUpdateStatus(status|SOUND_PAUSED)

// Normally called Resume but I don't want to give people false hope about being unable to un-stop a sound
/datum/sound_token/proc/Unpause()
	PrivUpdateStatus(status & ~SOUND_PAUSED)

/datum/sound_token/proc/Stop()
	if(status & SOUND_STOPPED)
		return
	status |= SOUND_STOPPED

	var/sound/null_sound = new(channel = sound.channel)
	for(var/listener in listeners)
		PrivRemoveListener(listener, null_sound)
	listeners = null
	listener_status = null

	UnregisterSignal(source, COMSIG_PARENT_QDELETING)
	QDEL_NULL(proxy_listener)
	source = null

	GLOB.sound_player.PrivStopSound(src)

/datum/sound_token/proc/PrivLocateListeners(list/prior_turfs, list/current_turfs)
	if(status & SOUND_STOPPED)
		return

	can_be_heard_from = current_turfs
	var/current_listeners = all_hearers(source, range)
	var/former_listeners = listeners - current_listeners
	var/new_listeners = current_listeners - listeners

	for(var/listener in former_listeners)
		PrivRemoveListener(listener)

	for(var/listener in new_listeners)
		PrivAddListener(listener)

	for(var/listener in current_listeners)
		PrivUpdateListenerLoc(listener)

/datum/sound_token/proc/PrivUpdateStatus(new_status)
	// Once stopped, always stopped. Go ask the player to play the sound again.
	if(status & SOUND_STOPPED)
		return
	if(new_status == status)
		return
	status = new_status
	PrivUpdateListeners()

/datum/sound_token/proc/PrivAddListener(atom/listener)
	if(isvirtualmob(listener))
		var/mob/observer/virtual/v = listener
		if(!(v.abilities & VIRTUAL_ABILITY_HEAR))
			return
		listener = v.host
	if(!listener || isobserver(listener))
		return
	if(!ismob(listener))
		return
	var/mob/listener_mob = listener
	if(!listener_mob.client)
		return
	if(listener in listeners)
		return

	listeners += listener

	// a listener can leave range and come back; re-registration is expected
	RegisterSignal(listener, COMSIG_MOVED, TYPE_PROC_REF(/datum/sound_token, PrivUpdateListenerLoc), TRUE)
	RegisterSignal(listener, COMSIG_PARENT_QDELETING, TYPE_PROC_REF(/datum/sound_token, PrivRemoveListener), TRUE)

	PrivUpdateListenerLoc(listener, FALSE)

/datum/sound_token/proc/PrivRemoveListener(atom/listener, sound/null_sound)
	null_sound = null_sound || new(channel = sound.channel)
	sound_to(listener, null_sound)
	UnregisterSignal(listener, COMSIG_MOVED)
	UnregisterSignal(listener, COMSIG_PARENT_QDELETING)
	listeners -= listener

/datum/sound_token/proc/PrivUpdateListenerLoc(atom/listener, update_sound = TRUE)
	var/turf/source_turf = get_turf(source)
	var/turf/listener_turf = get_turf(listener)

	if(!source_turf || !listener_turf)
		return

	var/distance = get_dist(source_turf, listener_turf)
	if(!listener_turf || (distance > range) || !(listener_turf in can_be_heard_from))
		if(prefer_mute)
			listener_status[listener] |= SOUND_MUTE
		else
			PrivRemoveListener(listener)
			return
	else if(prefer_mute)
		listener_status[listener] &= ~SOUND_MUTE

	sound.x = source_turf.x - listener_turf.x
	sound.z = source_turf.y - listener_turf.y
	sound.y = 1
	// Far as I can tell from testing, sound priority just doesn't work.
	// Sounds happily steal channels from each other no matter what.
	sound.priority = Clamp(255 - distance, 0, 255)
	PrivUpdateListener(listener, update_sound)

/datum/sound_token/proc/PrivUpdateListeners()
	for(var/listener in listeners)
		PrivUpdateListener(listener)

/datum/sound_token/proc/PrivUpdateListener(listener, update_sound = TRUE)
	sound.environment = PrivGetEnvironment(listener)
	sound.status = status|listener_status[listener]
	if(update_sound)
		sound.status |= SOUND_UPDATE
	SEND_SIGNAL(source, COMSIG_OBJECT_SOUND_HEARD_LOOPING, listener, sound.file) //TODO fix our shitty handeling of sound.
	sound_to(listener, sound)

/datum/sound_token/proc/PrivGetEnvironment(listener)
	var/area/A = get_area(listener)
	return A && PrivIsValidEnvironment(A.sound_env) ? A.sound_env : sound.environment

/datum/sound_token/proc/PrivIsValidEnvironment(environment)
	if(islist(environment) && length(environment) != 23)
		return FALSE
	if(!isnum(environment) || environment < 0 || environment > 25)
		return FALSE
	return TRUE

/datum/sound_token/static_environment/PrivGetEnvironment()
	return sound.environment

/obj/sound_test
	var/sound = 'sounds/misc/TestLoop1.ogg'

/obj/sound_test/New()
	..()
	GLOB.sound_player.PlayLoopingSound(src, /obj/sound_test, sound, 50, 3)

// 3D sound helper adapted from tgstation (AGPLv3), backed by Foundation sound tokens.
/datum/threed_sound
	var/atom/parent
	var/sound/our_sound
	var/sound_path
	var/can_add_new_listeners = TRUE
	var/list/mob/listeners = list()
	var/volume = 50
	var/sound_range = 7
	var/sound_length = 5 SECONDS
	var/deletion_timer
	var/datum/sound_token/token

/datum/threed_sound/New(atom/new_parent, sound/new_sound, list/current_listeners, can_add_new_listeners = FALSE, volume = 50, sound_range = 7, sound_length = 5 SECONDS, channel, preference_volume, preference_signal, falloff_exponent = 1, falloff_distance = 7, pressure_affected = TRUE)
	if(!ismovable(new_parent) && !isturf(new_parent))
		stack_trace("[type] created on non-turf or non-movable: [new_parent ? "[new_parent] ([new_parent.type])" : "null"]")
		qdel(src)
		return
	parent = new_parent
	our_sound = istype(new_sound, /sound) ? new_sound : sound(new_sound)
	src.can_add_new_listeners = can_add_new_listeners
	src.volume = volume
	src.sound_range = sound_range
	src.sound_length = sound_length
	if(isnull(our_sound.environment) || !isnum(our_sound.environment) || our_sound.environment < 0)
		our_sound.environment = 0
	our_sound.volume = volume
	if(channel)
		our_sound.channel = channel
	if(current_listeners)
		for(var/mob/listener in current_listeners)
			if(istype(listener) && listener.client)
				listeners |= listener
	token = GLOB.sound_player.PlaySoundDatum(parent, "\ref[src]", our_sound, src.sound_range, FALSE)
	if(sound_length)
		deletion_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(qdel), src), sound_length, TIMER_STOPPABLE)

/datum/threed_sound/Destroy()
	if(deletion_timer)
		deltimer(deletion_timer)
		deletion_timer = null
	QDEL_NULL(token)
	parent = null
	our_sound = null
	listeners = null
	return ..()

/datum/threed_sound/proc/selfdelete()
	qdel(src)

/datum/threed_sound/proc/set_sound_range(new_range)
	sound_range = new_range
	if(token)
		token.range = new_range

/datum/threed_sound/proc/set_new_environment(new_env)
	if(!our_sound || our_sound.environment == new_env)
		return
	our_sound.environment = new_env
	if(token)
		token.PrivUpdateListeners()

/datum/threed_sound/proc/unlisten_all()
	if(token)
		token.Stop()
		token = null
	listeners = null

/datum/threed_sound/proc/update_all()
	if(token)
		token.PrivUpdateListeners()

/datum/threed_sound/proc/start_music()
	return

/datum/threed_sound/proc/get_active_listeners()
	return token ? token.listeners : list()
