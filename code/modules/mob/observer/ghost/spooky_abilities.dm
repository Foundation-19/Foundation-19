/mob/observer/ghost
	var/list/spooky_cooldowns
	var/spooky_light_timer

/mob/observer/ghost/proc/spooky_ready(key)
	if(!spooky_cooldowns)
		spooky_cooldowns = list()
	if(spooky_cooldowns[key] && world.time < spooky_cooldowns[key])
		var/seconds_left = ceil((spooky_cooldowns[key] - world.time) / 10)
		to_chat(src, SPAN_WARNING("You gather your strength... [seconds_left] second\s remain."))
		return FALSE
	return TRUE

/mob/observer/ghost/proc/spooky_use(key, cooldown)
	if(!spooky_cooldowns)
		spooky_cooldowns = list()
	spooky_cooldowns[key] = world.time + cooldown

/mob/observer/ghost/proc/spooky_pick_target(hint, target_type)
	var/list/targets = list()
	for(var/atom/A in oview(5, src))
		if(islist(target_type))
			for(var/T in target_type)
				if(istype(A, T))
					targets += A
					break
		else if(istype(A, target_type))
			targets += A
	if(!length(targets))
		to_chat(src, SPAN_WARNING("There is no [hint] within sight."))
		return null
	return input(src, "Select [hint] within sight.", "Spooky") as null|anything in targets

/mob/observer/ghost/verb/spooky_flicker()
	set name = "Flicker"
	set desc = "Use your electromagnetic influence to disrupt a nearby light fixture."
	set category = "Ghostly"

	if(!spooky_ready("flicker"))
		return
	var/obj/machinery/light/fixture = spooky_pick_target("a light fixture", /obj/machinery/light)
	if(!istype(fixture))
		return
	fixture.flicker(30)
	spooky_use("flicker", 2 MINUTES)
	log_game("Ghost [key_name(src)] flickered \the [fixture] ([get_area(fixture)])")

/mob/observer/ghost/verb/spooky_snuff()
	set name = "Snuff Light"
	set desc = "Overload a nearby source of light, breaking its tube."
	set category = "Ghostly"

	if(!spooky_ready("snuff"))
		return
	var/obj/machinery/light/fixture = spooky_pick_target("a light fixture", /obj/machinery/light)
	if(!istype(fixture))
		return
	fixture.broken()
	spooky_use("snuff", 20 MINUTES)
	log_game("Ghost [key_name(src)] broke \the [fixture] ([get_area(fixture)])")

/mob/observer/ghost/verb/spooky_knock()
	set name = "Knock"
	set desc = "Create an audio phenomenon centered on a door or window."
	set category = "Ghostly"

	if(!spooky_ready("knock"))
		return
	var/atom/target = spooky_pick_target("a door or window", list(/obj/machinery/door, /obj/structure/window))
	if(!target)
		return
	if(istype(target, /obj/machinery/door))
		playsound(target, 'sounds/effects/bangtaper.ogg', 60, TRUE, 4)
		target.visible_message(SPAN_WARNING("You hear knocking from \the [target]..."))
	else
		playsound(target, 'sounds/effects/glassknock.ogg', 60, TRUE, 4)
		target.visible_message(SPAN_WARNING("You hear tapping on glass..."))
	spooky_use("knock", 2 MINUTES)
	log_game("Ghost [key_name(src)] knocked on \the [target] ([get_area(target)])")

/mob/observer/ghost/verb/spooky_chill()
	set name = "Chilling Presence"
	set desc = "Send a chill up somebody's spine."
	set category = "Ghostly"

	if(!spooky_ready("chill"))
		return
	var/mob/living/target = spooky_pick_target("a living soul", /mob/living)
	if(!istype(target) || target.stat == DEAD)
		to_chat(src, SPAN_WARNING("That one has no life force left."))
		return
	if(target.stat != CONSCIOUS)
		to_chat(src, SPAN_WARNING("I cannot influence those that are asleep."))
		return
	to_chat(target, SPAN_NOTICE("You feel a chill run up your spine."))
	target.emote("shiver")
	spooky_use("chill", 2 MINUTES)
	log_game("Ghost [key_name(src)] chilled [key_name(target)]")

/mob/observer/ghost/verb/spooky_whisper()
	set name = "Dream Whisper"
	set desc = "Influence the dreams of a sleeping creature with a few words."
	set category = "Ghostly"

	if(!spooky_ready("whisper"))
		return
	var/mob/living/target = spooky_pick_target("a sleeping soul", /mob/living)
	if(!istype(target))
		to_chat(src, SPAN_WARNING("There is nobody inside of there to listen."))
		return
	if(target.stat == DEAD)
		to_chat(src, SPAN_WARNING("That one has no life force left."))
		return
	if(target.stat == CONSCIOUS)
		to_chat(src, SPAN_WARNING("I cannot influence those that are awake."))
		return
	if(!target.client)
		to_chat(src, SPAN_WARNING("There is nobody inside of there to listen."))
		return
	var/message = input(src, "What do you want to say?", "Dream Whisper") as null|text
	if(!message)
		return
	message = sanitize(copytext(message, 1, 40))
	if(!message)
		return
	to_chat(target, SPAN_NOTICE("<i>... [message] ...</i>"))
	to_chat(src, SPAN_NOTICE("You whisper into [target]'s dreams."))
	spooky_use("whisper", 1 MINUTES)
	log_game("Ghost [key_name(src)] dream-whispered '[message]' to [key_name(target)]")

/mob/observer/ghost/verb/spooky_ghost_light()
	set name = "Ghastly Light"
	set desc = "Emit faint light for a short period of time."
	set category = "Ghostly"

	spooky_activate_ghost_light()

/mob/observer/ghost/proc/spooky_activate_ghost_light()
	if(!spooky_ready("ghost_light"))
		return FALSE
	if(spooky_light_timer)
		deltimer(spooky_light_timer)
	spooky_light_timer = addtimer(CALLBACK(src, PROC_REF(spooky_light_timeout)), 60 SECONDS, TIMER_STOPPABLE)
	set_light(0.8, 0.5, 5, 2, "#7bfc6a")
	spooky_use("ghost_light", 5 MINUTES)
	log_game("Ghost [key_name(src)] emitted ghastly light ([get_area(src)])")
	return TRUE

/mob/observer/ghost/proc/spooky_disable_light()
	if(spooky_light_timer)
		deltimer(spooky_light_timer)
		spooky_light_timer = null
	if(!QDELETED(src))
		set_light(0, 0, 0)

/mob/observer/ghost/proc/spooky_light_timeout()
	spooky_light_timer = null
	if(!QDELETED(src))
		set_light(0, 0, 0)

/mob/observer/ghost/verb/spooky_resonance()
	set name = "Resonance"
	set desc = "Vibrate a nearby glass object enough to cause integrity failure."
	set category = "Ghostly"

	if(!spooky_ready("resonance"))
		return
	var/atom/target = spooky_pick_target("a glass object", list(/obj/structure/window, /obj/structure/table/glass))
	if(!target)
		return
	spooky_resonance_target(target)

/mob/observer/ghost/proc/spooky_resonance_target(atom/target)
	if(!spooky_ready("resonance"))
		return FALSE
	var/area/target_area = get_area(target)
	if(istype(target, /obj/structure/window))
		var/obj/structure/window/W = target
		if(W.reinf_material)
			to_chat(src, SPAN_WARNING("I cannot shatter that, it is too strong."))
			return FALSE
		W.shatter()
	else if(istype(target, /obj/structure/table/glass))
		var/obj/structure/table/T = target
		T.visible_message(SPAN_WARNING("\The [T] shatters!"))
		T.break_to_parts()
	else
		return FALSE
	spooky_use("resonance", 30 MINUTES)
	log_game("Ghost [key_name(src)] shattered \the [target] ([target_area])")
	return TRUE
