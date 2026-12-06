// ---------------------------------------------------------------------------
// SCP-939 blind-hunt support: a global per-mob noise system.
//
// Every living mob carries a transient noise level (0-10) that decays over
// time. 939 perceives by sound: a mob is "heard" when within range of its
// current noise and no opaque turf blocks the path. Silent mobs are ghosts
// to 939; loud ones are dinner.
//
// Hooked from:
//  - /mob/living/Move          (footsteps: running > walking > crawling)
//  - /mob/living/say           (speech is the loudest thing in the dark)
//  - combat feedback           (getting hit, firing weapons)
// ---------------------------------------------------------------------------

#define NOISE_DECAY_PER_TICK	1.5		// per 2s Life tick
#define NOISE_MAX				10

/mob/living
	/// Transient noise level 0-10, decays. Used by SCP-939 hearing.
	var/noise_level = 0
	/// One-shot tutorial hints for the blind-hunt mechanic.
	var/noise_hint_shown = FALSE

/// Adds noise, clamped. Verbs/combat call this.
/mob/living/proc/make_noise(amount)
	if(!isturf(loc))
		return
	noise_level = min(NOISE_MAX, noise_level + amount)
	// Teaching moment: the first loud thing a crewman does near a 939
	// hints that noise is dangerous. One-shot per mob.
	if(!noise_hint_shown && noise_level >= 5)
		for(var/mob/living/simple_animal/hostile/scp939/P in range(10, src))
			if(P.stat == DEAD)
				continue
			noise_hint_shown = TRUE
			to_chat(src, SPAN_WARNING("Something in the dark is listening. Loud sounds draw its attention..."))
			break

/// Can a blind listener at <listener_turf> hear us right now?
/// Range scales with noise; walls block. Returns the heard direction or null.
/mob/living/proc/is_heard_from(turf/listener_turf)
	if(!istype(listener_turf) || !isturf(loc) || noise_level <= 0)
		return null
	// Hearing radius: quiet footsteps ~4 tiles, speech ~14.
	var/hear_range = 2 + noise_level * 1.2
	if(get_dist(listener_turf, loc) > hear_range)
		return null
	// Walls block sound: LOS between listener and us must be clear of
	// opaque turfs/objects.
	var/list/line = get_line(listener_turf, src)
	for(var/i = 2 to length(line))
		var/turf/T = line[i]
		if(T.opacity)
			return null
		for(var/atom/A in T)
			if(A.opacity)
				return null
	return get_dir(listener_turf, loc)

/// Life-tick decay. Called from mob Life() chains.
/mob/living/proc/decay_noise()
	if(noise_level > 0)
		noise_level = max(0, noise_level - NOISE_DECAY_PER_TICK)

// --- noise sources ---------------------------------------------------------

// Footsteps: scale by movement intent (run/walk/creep) and crawling.
/mob/living/Move(a, b, flag)
	. = ..()
	if(. && isturf(loc))
		if(lying) // crawling: quiet
			make_noise(0.6)
		else
			var/moving_fast = (move_intent && (move_intent.flags & MOVE_INTENT_QUICK))
			make_noise(moving_fast ? 3.2 : 1.4)

// Speech: the loudest thing you can do. Whispers are quiet.
/mob/living/say(message, datum/language/speaking = null, verb="says", alt_name="", whispering)
	. = ..()
	if(.)
		make_noise(whispering ? 2.5 : 8)

// Getting hit makes you yelp.
/mob/living/apply_damage(damage = 0, damagetype = BRUTE, def_zone = null, damage_flags = 0, used_weapon = null, armor_pen, silent = FALSE)
	. = ..()
	if(. && damage >= 5)
		make_noise(4)

#undef NOISE_DECAY_PER_TICK
#undef NOISE_MAX
