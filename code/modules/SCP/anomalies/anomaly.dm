/obj/effect/anomaly
	name = "anomaly"
	desc = "An unstable, localized disruption of local reality."
	icon = 'icons/effects/effects.dmi'
	icon_state = "static"
	anchored = TRUE
	density = FALSE

	var/pulse_interval = 5 SECONDS
	var/lifetime = 2 MINUTES
	var/radius = 4
	var/stable = FALSE
	var/spawn_time
	var/pulse_timer
	var/detonate_timer

/obj/effect/anomaly/New()
	. = ..()
	spawn_time = world.time
	pulse_timer = addtimer(CALLBACK(src, PROC_REF(pulse)), pulse_interval, TIMER_LOOP | TIMER_STOPPABLE)
	detonate_timer = addtimer(CALLBACK(src, PROC_REF(detonate)), lifetime, TIMER_STOPPABLE)
	announce_spawn()

/obj/effect/anomaly/Destroy()
	if(pulse_timer)
		deltimer(pulse_timer)
		pulse_timer = null
	if(detonate_timer)
		deltimer(detonate_timer)
		detonate_timer = null
	return ..()

/obj/effect/anomaly/proc/announce_spawn()
	priority_announcement.Announce("Anomalous activity detected near [get_area(src)]. Containment teams respond.", "Anomaly Alert")

/obj/effect/anomaly/proc/pulse()
	if(QDELETED(src) || stable)
		return
	anomalyEffect()

/obj/effect/anomaly/proc/anomalyEffect()
	return

/obj/effect/anomaly/proc/detonate()
	if(stable || QDELETED(src))
		return
	visible_message(SPAN_DANGER("[src] destabilizes catastrophically!"))
	detonation_effect()
	qdel(src)

/obj/effect/anomaly/proc/detonation_effect()
	return

/obj/effect/anomaly/proc/neutralize(mob/user)
	if(stable)
		return
	stable = TRUE
	if(pulse_timer)
		deltimer(pulse_timer)
		pulse_timer = null
	if(detonate_timer)
		deltimer(detonate_timer)
		detonate_timer = null
	visible_message(SPAN_NOTICE("[src] stabilizes, its energies dispersing harmlessly."))
	if(user)
		to_chat(user, SPAN_NOTICE("You neutralize [src]."))
	qdel(src)

/obj/effect/anomaly/examine(mob/user)
	. = ..()
	var/remaining = max(0, round((spawn_time + lifetime - world.time) / 10))
	to_chat(user, SPAN_WARNING("It is unstable and will detonate in approximately [remaining] seconds unless neutralized."))

/obj/effect/anomaly/grav
	name = "gravitational anomaly"
	desc = "A localized gravitational distortion dragging its surroundings inward."

/obj/effect/anomaly/grav/anomalyEffect()
	for(var/atom/movable/M in range(radius, src))
		if(M == src || M.anchored)
			continue
		if(ismob(M))
			var/mob/living/L = M
			if(L.stat == DEAD)
				continue
		step_towards(M, src)

/obj/effect/anomaly/grav/detonation_effect()
	explosion(get_turf(src), 0, 1, 2, 3)

/obj/item/anomaly_neutralizer
	name = "anomaly neutralizer"
	desc = "A handheld field-stabiliser used to safely collapse a localized anomaly."
	icon = 'icons/obj/device.dmi'
	icon_state = "health"
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	var/cooldown = 0
	var/cooldown_time = 20 SECONDS

/obj/item/anomaly_neutralizer/afterattack(atom/target, mob/living/user, proximity)
	if(!istype(target, /obj/effect/anomaly))
		return ..()
	if(cooldown > world.time)
		to_chat(user, SPAN_WARNING("[src] is recharging."))
		return
	cooldown = world.time + cooldown_time
	flick("[icon_state]-scan", src)
	var/obj/effect/anomaly/A = target
	user.visible_message(SPAN_NOTICE("[user] aims [src] at [A]."), SPAN_NOTICE("You engage [src] on [A]."))
	addtimer(CALLBACK(A, TYPE_PROC_REF(/obj/effect/anomaly, neutralize), user), 5 SECONDS)
	return ..()
