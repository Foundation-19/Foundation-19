//generic procs copied from obj/effect/alien
/obj/effect/spider
	name = "web"
	desc = "It's stringy and sticky."
	icon = 'icons/effects/effects.dmi'
	anchored = TRUE
	density = FALSE
	var/health = 15

//similar to weeds, but only barfed out by nurses manually
/obj/effect/spider/ex_act(severity)
	switch(severity)
		if(1.0)
			qdel(src)
		if(2.0)
			if (prob(50))
				qdel(src)
		if(3.0)
			if (prob(5))
				qdel(src)
	return

//allows spiderlings to be killed with hands, harm intent on
/obj/effect/spider/spiderling/attack_hand(mob/living/carbon/human/user)
	user.setClickCooldown(CLICK_CD_ATTACK)
	if(user.a_intent == I_HURT)
		user.visible_message(SPAN_WARNING("\The [user] attacks \the [src]."), SPAN_WARNING("You attack \the [src]."))
		disturbed()
		health -= 1
		healthcheck()
	return

/obj/effect/spider/attackby(obj/item/W, mob/user)
	user.setClickCooldown(CLICK_CD_ATTACK)

	if(W.attack_verb.len)
		user.visible_message(SPAN_WARNING("\The [src] have been [pick(W.attack_verb)] with \the [W] by [user]."), SPAN_WARNING("You attack \the [src] with \the [W]."))
	else
		user.visible_message(SPAN_WARNING("\The [src] have been attacked with \the [W] by [user]."), SPAN_WARNING("You attack \the [src] with \the [W]."))

	var/damage = W.force / 4.0

	if(W.edge)
		damage += 5

	if(isWelder(W))
		var/obj/item/weldingtool/WT = W

		if(WT.remove_fuel(0, user))
			damage = 15
			playsound(loc, 'sounds/items/Welder.ogg', 100, 1)

	health -= damage
	healthcheck()

/obj/effect/spider/bullet_act(obj/item/projectile/Proj)
	..()
	health -= Proj.get_structure_damage()
	healthcheck()

/obj/effect/spider/proc/healthcheck()
	if(health <= 0)
		qdel(src)

/obj/effect/spider/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(exposed_temperature > 300 + T0C)
		health -= 5
		healthcheck()

/obj/effect/spider/stickyweb
	icon_state = "stickyweb1"

/obj/effect/spider/stickyweb/Initialize()
	. = ..()
	if(prob(50))
		icon_state = "stickyweb2"

/obj/effect/spider/stickyweb/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1
	if(istype(mover, /mob/living/simple_animal/hostile/giant_spider))
		return 1
	else if(istype(mover, /mob/living))
		if(prob(50))
			to_chat(mover, SPAN_WARNING("You get stuck in \the [src] for a moment."))
			return 0
	else if(istype(mover, /obj/item/projectile))
		return prob(30)
	return 1

/obj/effect/spider/eggcluster
	name = "egg cluster"
	desc = "They seem to pulse slightly with an inner life."
	icon_state = "eggs"
	var/amount_grown = 0

/obj/effect/spider/eggcluster/Initialize(mapload, atom/parent)
	. = ..()
	get_light_and_color(parent)
	pixel_x = rand(3,-3)
	pixel_y = rand(3,-3)
	START_PROCESSING(SSobj, src)

/obj/effect/spider/eggcluster/Destroy()
	STOP_PROCESSING(SSobj, src)
	if(istype(loc, /obj/item/organ/external))
		var/obj/item/organ/external/O = loc
		O.implants -= src
	. = ..()

/obj/effect/spider/eggcluster/Process()
	if(prob(70))
		amount_grown += rand(0,2)
	if(amount_grown >= 100)
		var/num = rand(3,9)
		var/obj/item/organ/external/O = null
		if(istype(loc, /obj/item/organ/external))
			O = loc

		for(var/i=0, i<num, i++)
			var/spiderling = new /obj/effect/spider/spiderling(loc, src)
			if(O)
				O.implants += spiderling
		qdel(src)


/obj/effect/spider/spiderling/growing
	growth_chance = 100

/obj/effect/spider/spiderling
	name = "spiderling"
	desc = "It never stays still for long."
	icon_state = "guard"
	anchored = FALSE
	layer = BELOW_OBJ_LAYER
	health = 3
	var/mob/living/simple_animal/hostile/giant_spider/greater_form
	var/last_itch = 0
	var/amount_grown = -1
	var/obj/machinery/atmospherics/unary/vent_pump/entry_vent
	var/travelling_in_vent = 0
	var/dormant = FALSE    // If dormant, does not add the spiderling to the process list unless it's also growing
	var/growth_chance = 50 // % chance of beginning growth, and eventually become a beautiful death machine
	var/shift_range = 6
	var/castes = list(/mob/living/simple_animal/hostile/giant_spider = 4,
						/mob/living/simple_animal/hostile/giant_spider/guard = 3,
						/mob/living/simple_animal/hostile/giant_spider/nurse = 3,
						/mob/living/simple_animal/hostile/giant_spider/spitter = 3,
						/mob/living/simple_animal/hostile/giant_spider/hunter = 1,
						/mob/living/simple_animal/hostile/giant_spider/phorogenic = 0.5,
						/mob/living/simple_animal/hostile/giant_spider/frost = 0.5,
						/mob/living/simple_animal/hostile/giant_spider/pepper = 1.5,
						/mob/living/simple_animal/hostile/giant_spider/lurker = 0.5,
						/mob/living/simple_animal/hostile/giant_spider/thermic = 2)

						//^UPDATE THIS WHENEVER ADDING NEW SPODERS^\\

/obj/effect/spider/spiderling/Initialize(mapload, atom/parent)
	greater_form = pickweight(castes)
	icon_state = initial(greater_form.icon_state)
	pixel_x = rand(-shift_range, shift_range)
	pixel_y = rand(-shift_range, shift_range)

	if(prob(growth_chance))
		amount_grown = 1
		dormant = FALSE

	if(dormant)
		RegisterSignal(src, COMSIG_MOVED, TYPE_PROC_REF(/obj/effect/spider/spiderling, disturbed))
	else
		START_PROCESSING(SSobj, src)

	get_light_and_color(parent)
	. = ..()

/obj/effect/spider/spiderling/mundane
	growth_chance = 0 // Just a simple, non-mutant spider

/obj/effect/spider/spiderling/mundane/dormant
	dormant = TRUE    // It lies in wait, hoping you will walk face first into its web

/obj/effect/spider/spiderling/Destroy()
	if(dormant)
		UnregisterSignal(src, COMSIG_MOVED)
	STOP_PROCESSING(SSobj, src)
	walk(src, 0) // Because we might have called walk_to, we must stop the walk loop or BYOND keeps an internal reference to us forever.
	. = ..()

/obj/effect/spider/spiderling/attackby(obj/item/W, mob/user)
	..()
	if(health > 0)
		disturbed()

/obj/effect/spider/spiderling/Crossed(mob/living/L)
	if(dormant && istype(L) && L.mob_size > MOB_TINY)
		disturbed()

/obj/effect/spider/spiderling/proc/disturbed()
	if(!dormant)
		return
	dormant = FALSE

	UnregisterSignal(src, COMSIG_MOVED)
	START_PROCESSING(SSobj, src)

/obj/effect/spider/spiderling/Bump(atom/user)
	if(istype(user, /obj/structure/table))
		forceMove(user.loc)
	else
		..()

/obj/effect/spider/spiderling/proc/die()
	visible_message(SPAN_ALERT("[src] dies!"))
	new /obj/effect/decal/cleanable/spiderling_remains(loc)
	qdel(src)

/obj/effect/spider/spiderling/healthcheck()
	if(health <= 0)
		die()

/obj/effect/spider/spiderling/proc/check_vent(obj/machinery/atmospherics/unary/vent_pump/exit_vent)
	if(QDELETED(exit_vent) || exit_vent.welded) // If it's qdeleted we probably were too, but in that case we won't be making this call due to timer cleanup.
		forceMove(get_turf(entry_vent))
		entry_vent = null
		return TRUE

/obj/effect/spider/spiderling/proc/start_vent_moving(obj/machinery/atmospherics/unary/vent_pump/exit_vent, travel_time)
	if(check_vent(exit_vent))
		return
	if(prob(50))
		src.visible_message(SPAN_NOTICE("You hear something squeezing through the ventilation ducts."),2)
	forceMove(exit_vent)
	addtimer(CALLBACK(src, PROC_REF(end_vent_moving), exit_vent), travel_time)

/obj/effect/spider/spiderling/proc/end_vent_moving(obj/machinery/atmospherics/unary/vent_pump/exit_vent)
	if(check_vent(exit_vent))
		return
	forceMove(get_turf(exit_vent))
	travelling_in_vent = FALSE
	entry_vent = null

/obj/effect/spider/spiderling/Process()

	if(loc)
		var/datum/gas_mixture/environment = loc.return_air()
		if(environment && environment.gas[GAS_METHYL_BROMIDE] > 0)
			die()
			return

	if(travelling_in_vent)
		if(istype(src.loc, /turf))
			travelling_in_vent = 0
			entry_vent = null
	else if(entry_vent)
		if(get_dist(src, entry_vent) <= 1)
			if(entry_vent.network && entry_vent.network.normal_members.len)
				var/list/vents = list()
				for(var/obj/machinery/atmospherics/unary/vent_pump/temp_vent in entry_vent.network.normal_members)
					vents.Add(temp_vent)
				if(!vents.len)
					entry_vent = null
					return
				var/obj/machinery/atmospherics/unary/vent_pump/exit_vent = pick(vents)

				forceMove(entry_vent)
				var/travel_time = round(get_dist(loc, exit_vent.loc) / 2)
				addtimer(CALLBACK(src, PROC_REF(start_vent_moving), exit_vent, travel_time), travel_time + rand(20,60))
				travelling_in_vent = TRUE
				return
			else
				entry_vent = null
	//=================

	if(isturf(loc))
		if(prob(25))
			var/list/nearby = trange(5, src) - loc
			if(nearby.len)
				var/target_atom = pick(nearby)
				walk_to(src, target_atom, 5)
				if(prob(10))
					src.visible_message(SPAN_NOTICE("\The [src] skitters[pick(" away"," around","")]."))
					// Reduces the risk of spiderlings hanging out at the extreme ranges of the shift range.
					var/min_x = pixel_x <= -shift_range ? 0 : -2
					var/max_x = pixel_x >=  shift_range ? 0 :  2
					var/min_y = pixel_y <= -shift_range ? 0 : -2
					var/max_y = pixel_y >=  shift_range ? 0 :  2

					pixel_x = Clamp(pixel_x + rand(min_x, max_x), -shift_range, shift_range)
					pixel_y = Clamp(pixel_y + rand(min_y, max_y), -shift_range, shift_range)
		else if(prob(5))
			//vent crawl!
			for(var/obj/machinery/atmospherics/unary/vent_pump/v in view(7,src))
				if(!v.welded)
					entry_vent = v
					walk_to(src, entry_vent, 5)
					break

		if(amount_grown >= 100)
			new greater_form(src.loc, src)
			qdel(src)
	else if(isorgan(loc))
		if(!amount_grown) amount_grown = 1
		var/obj/item/organ/external/O = loc
		if(!O.owner || O.owner.stat == DEAD || amount_grown > 80)
			amount_grown = 20 //reset amount_grown so that people have some time to react to spiderlings before they grow big
			O.implants -= src
			forceMove(O.owner ? O.owner.loc : O.loc)
			visible_message(
				SPAN_WARNING("\A [src] emerges from inside [O.owner ? "[O.owner]'s [O.name]" : "\the [O]"]!"),
				exclude_mobs = list(O.owner)
			)
			O.owner?.show_message(SPAN_WARNING("\A [src] emerges from inside your [O.name]!"), VISIBLE_MESSAGE)
			if(O.owner)
				O.owner.apply_damage(5, BRUTE, O.organ_tag)
				O.owner.apply_damage(3, TOX, O.organ_tag)
		else if(prob(1))
			O.owner.apply_damage(1, TOX, O.organ_tag)
			if(world.time > last_itch + 30 SECONDS)
				last_itch = world.time
				to_chat(O.owner, SPAN_NOTICE("Your [O.name] itches..."))
	else if(prob(1))
		src.visible_message(SPAN_NOTICE("\The [src] skitters."))

	if(amount_grown > 0)
		amount_grown += rand(0,2)

/obj/effect/decal/cleanable/spiderling_remains
	name = "spiderling remains"
	desc = "Green squishy mess."
	icon = 'icons/effects/effects.dmi'
	icon_state = "greenshatter"
	anchored = TRUE
	layer = BLOOD_LAYER

/obj/effect/spider/cocoon
	name = "cocoon"
	desc = "Something wrapped in silky spider web."
	icon_state = "cocoon1"
	health = 60

/obj/effect/spider/cocoon/Initialize()
	. = ..()
	icon_state = pick("cocoon1","cocoon2","cocoon3")

/obj/effect/spider/cocoon/Destroy()
	src.visible_message(SPAN_WARNING("\The [src] splits open."))
	for(var/atom/movable/A in contents)
		A.dropInto(loc)
	return ..()
