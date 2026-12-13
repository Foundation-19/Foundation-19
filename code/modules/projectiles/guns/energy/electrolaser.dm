/*
 * Electrolasers
 *
 * Not a laser and not a projectile. The gun pumps a jet of conductive fluid at the target and puts a high voltage across it.
 * Current only flows while the jet is one unbroken column from the nozzle to the target: a broken stream is just a wet floor.
 *
 * - Hold the trigger (autofire) to keep spraying. A single click gives a short burst.
 * - What is in the tank decides how well it conducts (pure water barely does, salt water is fine, electrolytic gel is best)
 *   and how far the jet holds together before breaking into droplets.
 * - Shock power drops off down the length of the stream as fluid resistance adds up.
 * - Windows, grilles, doors and solid objects stop the jet; tables, railings and low cover are sprayed over.
 * - Walking into your own lingering spray closes the circuit through your body like a point-blank hit.
 *
 * Fluid comes from, in order: a hose-connected backpack, a clip-in canister, or a reservoir built into the gun.
 */

#define ELECTROLASER_CONDUCTIVITY 1
#define ELECTROLASER_COHESION 2
#define ELECTROLASER_FOREIGN 3

/// Returns list(conductivity, cohesion, foreign) for a reagent mixture. Conductivity and cohesion are 0..1; foreign is the volume of reagents that aren't electrolytes.
/proc/electrolaser_fluid_profile(datum/reagents/fluid)
	. = list(0, 0, 0)
	if(!fluid || fluid.total_volume <= 0)
		return

	var/carrier = 0	// aqueous volume able to dissolve salts
	var/salt = 0
	var/conduct = 0
	var/cohesion = 0
	var/foreign = 0
	for(var/datum/reagent/R in fluid.reagent_list)
		var/amount = R.volume
		if(istype(R, /datum/reagent/electrolyte_gel))
			conduct += amount
			cohesion += amount
			carrier += amount
		else if(istype(R, /datum/reagent/blood))
			conduct += amount * 0.55
			cohesion += amount * 0.35
			carrier += amount
		else if(istype(R, /datum/reagent/drink))
			conduct += amount * 0.2
			carrier += amount
		else if(istype(R, /datum/reagent/water))
			conduct += amount * 0.18
			carrier += amount
		else if(istype(R, /datum/reagent/ethanol))
			conduct += amount * 0.03
			carrier += amount * 0.5
		else if(istype(R, /datum/reagent/sodiumchloride) || istype(R, /datum/reagent/toxin/potassium_chloride))
			salt += amount
		else if(istype(R, /datum/reagent/glycerol) || istype(R, /datum/reagent/slime_jelly))
			cohesion += amount * 0.8
		else
			foreign += amount

	if(salt && carrier)
		conduct += carrier * 0.65 * min((salt / carrier) / 0.1, 1)

	.[ELECTROLASER_CONDUCTIVITY] = Clamp(conduct / fluid.total_volume, 0, 1)
	.[ELECTROLASER_COHESION] = Clamp(cohesion / fluid.total_volume, 0, 1)
	.[ELECTROLASER_FOREIGN] = foreign

/// Prints the conductivity gauge reading if the examiner has basic weapons or chemistry training.
/proc/electrolaser_describe_conductivity(mob/user, datum/reagents/fluid)
	if(!fluid?.total_volume || (!user.skill_check(SKILL_WEAPONS, SKILL_BASIC) && !user.skill_check(SKILL_CHEMISTRY, SKILL_BASIC)))
		return
	var/list/profile = electrolaser_fluid_profile(fluid)
	var/rating = "nonexistent"
	switch(profile[ELECTROLASER_CONDUCTIVITY])
		if(0.85 to INFINITY)
			rating = "excellent"
		if(0.5 to 0.85)
			rating = "good"
		if(0.25 to 0.5)
			rating = "poor"
		if(0.04 to 0.25)
			rating = "very poor"
	to_chat(user, "Its conductivity gauge reads <b>[rating]</b>.")

/// Fills any atom holding reagents from an adjacent reagent dispenser tank, for holders that are not reagent_containers and so lack standard_dispenser_refill().
/proc/refill_holder_from_dispenser(atom/holder, obj/structure/reagent_dispensers/tank, mob/user, delay = 1 SECOND, atom/source)
	if(!holder)
		to_chat(user, SPAN_WARNING("\The [source] lacks a fluid container."))
		return
	if(!tank.reagents?.total_volume)
		to_chat(user, SPAN_NOTICE("\The [tank] is empty."))
		return
	if(!holder.reagents.get_free_space())
		to_chat(user, SPAN_NOTICE("\The [holder] is full."))
		return
	if(ismob(user) && !istype(user, /mob/living/exosuit) && !do_after(user, delay, tank))
		return
	if(QDELETED(holder) || QDELETED(tank) || !tank.reagents?.total_volume)
		return
	var/moved = tank.reagents.trans_to_obj(holder, holder.reagents.get_free_space())
	holder.add_fingerprint(user)
	source?.add_fingerprint(user)
	tank.add_fingerprint(user)
	to_chat(user, SPAN_NOTICE("You fill \the [holder] with [moved] unit\s from \the [tank]."))
	playsound(holder, 'sounds/effects/refill.ogg', 45, 1, -6)

/// Turfs a jet from start through aim crosses, continuing past aim in the same direction up to range tiles.
/proc/electrolaser_stream_path(turf/start, turf/aim, range)
	. = list()
	var/dx = aim.x - start.x
	var/dy = aim.y - start.y
	if(!dx && !dy)
		return
	var/turf/from = start
	var/turf/next_stop = aim
	while(length(.) < range && next_stop)
		var/list/leg = getline(from, next_stop)
		leg -= from
		. += leg
		from = next_stop
		next_stop = locate(Clamp(next_stop.x + dx, 1, world.maxx), Clamp(next_stop.y + dy, 1, world.maxy), start.z)
		if(next_stop == from)
			break
	var/list/path = .
	if(length(path) > range)
		path.Cut(range + 1)

/// Whether the jet is stopped moving from one turf into an adjacent turf. Low cover (tables, railings, low walls) is sprayed over.
/proc/electrolaser_stream_blocked(turf/from, turf/into)
	if(!from || !into)
		return TRUE
	var/travel = get_dir(from, into)
	if(travel & (travel - 1))
		var/turf/via_v = get_step(from, travel & (NORTH|SOUTH))
		var/turf/via_h = get_step(from, travel & (EAST|WEST))
		return (electrolaser_stream_blocked(from, via_v) || electrolaser_stream_blocked(via_v, into)) && \
			(electrolaser_stream_blocked(from, via_h) || electrolaser_stream_blocked(via_h, into))
	if(into.density)
		return TRUE
	var/static/obj/pass_probe
	if(!pass_probe)
		pass_probe = new
		pass_probe.pass_flags = PASS_FLAG_TABLE
	for(var/obj/O in from)
		if(O.density && (O.atom_flags & ATOM_FLAG_CHECKS_BORDER) && !O.CanFluidPass(travel))
			return TRUE
	for(var/obj/O in into)
		if(O.density && !O.CanPass(pass_probe, from, 1, 0))
			return TRUE
	return FALSE

/*
 * Visuals & suspended droplets
 *
 * Intact stream cells keep alpha = 0 while flying spray puffs draw the jet; once detached or past cohesive range,
 * they become visible hanging droplets (alpha = 225) until expires_at is reached and the gun prunes them.
 */
/obj/effect/electrolaser_gel
	name = "gel spray"
	desc = "A jet of fluid."
	icon = 'icons/effects/electrolaser.dmi'
	icon_state = "droplets"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	simulated = FALSE
	alpha = 225
	layer = ABOVE_HUMAN_LAYER
	var/expires_at = 0

/obj/effect/temp_visual/electrolaser_puff
	name = "spray"
	icon = 'icons/effects/electrolaser.dmi'
	icon_state = "spray"
	alpha = 0

/obj/effect/temp_visual/electrolaser_puff/Initialize(mapload, turf/end, puff_color, start_delay = 0)
	var/travel_x = (end.x - x) * world.icon_size
	var/travel_y = (end.y - y) * world.icon_size
	var/travel_time = max(1, round(get_dist(src, end) * 0.4, 1))
	duration = start_delay + travel_time + 3
	. = ..(mapload, get_cardinal_dir(src, end))
	color = puff_color
	var/jx = rand(-3, 3)
	var/jy = rand(-3, 3)
	pixel_x = round(travel_x / 8) + jx
	pixel_y = round(travel_y / 8) + jy
	animate(src, alpha = 0, time = start_delay)
	animate(alpha = 230, time = 0)
	animate(pixel_x = travel_x + jx, pixel_y = travel_y + jy, time = travel_time)
	animate(alpha = 0, time = 2)

/// Cosmetic spark flash without sound spam or air heating.
/obj/effect/temp_visual/electrolaser_spark
	name = "sparks"
	icon_state = "sparks"
	duration = 4

/obj/effect/temp_visual/electrolaser_spark/Initialize(mapload, setDir)
	. = ..()
	pixel_x = rand(-10, 10)
	pixel_y = rand(-10, 10)
	animate(src, alpha = 0, time = duration)

/*
 * Electrolaser carbine
 */
/obj/item/gun/energy/taser/carbine
	name = "electrolaser carbine"
	desc = " A electrolyte-drive fluidic blaster, designed by XXX, it fires two jets of electrified fluid over a distance to shock the target upon impact, \
	can cause severe pain or discomfort if the fluid is applied to exposed skin for an extended period."
	icon = 'icons/obj/guns/taser_carbine.dmi'
	icon_state = "tasercarbine"
	wielded_item_state = "tasercarbine-wielded"
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BELT|SLOT_BACK
	one_hand_penalty = 3
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_POWER = 3)
	force = 8
	firemodes = list()
	autofire_enabled = TRUE
	fire_sound = 'sounds/effects/spray3.ogg'
	fire_sound_text = "hiss of spraying fluid"
	max_shots = 75
	charge_cost = 4
	projectile_type = /obj/item/projectile/beam/stun	// Not fired; kept for gun comparison checks (e.g. SCP-914).
	combustion = 0
	codex_special_info = "Automatic; holding the trigger down releases spray until the tank is empty. While it is capable of accepting any conductive fluid, performance might be degraded. \
	Generally, it is adviseable to stand still when firing to prevent the gel from breaking up or splashing over the user. Note: backpack fluid containers may be used to extend the capacity of hand sprayers."

	var/canister_type = /obj/item/reagent_containers/glass/electrolyte_canister/full
	var/obj/item/reagent_containers/glass/electrolyte_canister/canister
	var/allow_canister = TRUE
	var/obj/item/electrolyte_pack/pack
	var/allow_pack = TRUE
	var/reservoir_volume = 0

	var/stream_range = 4
	var/spray_overshoot = 3
	var/flow_speed = 2
	var/stream_delay = 2
	var/volume_per_tick = 1
	var/stream_agony = 4
	/// Share of stream_agony delivered one tile out, dropping by falloff_per_tile each tile after, never below min_falloff
	var/close_falloff = 0.85
	var/falloff_per_tile = 0.03
	var/min_falloff = 0.4
	/// Shocks weaker than these do nothing
	var/min_stream_agony = 0.5
	var/min_stray_agony = 0.3
	/// Chance the jet breaks into droplets on the first tile past its cohesive length, rising each tile after
	var/break_chance = 35
	var/break_chance_per_tile = 20
	var/spark_chance = 45
	var/stray_shock_chance = 30
	var/stray_agony = 1
	var/knockback_threshold = 2
	var/knockback_cooldown = 1 SECOND
	var/splash_every = 5
	/// With anything but electrolytes in the tank, this share of each splash leaks onto the firer as well
	var/leak_fraction = 0.5
	var/min_burst_ticks = 3
	var/gel_hang_time = 6

	var/tmp/streaming = FALSE
	var/tmp/trigger_held = FALSE
	var/tmp/burst_ticks_left = 0
	var/tmp/stream_timer
	var/tmp/stream_reach = 0
	var/tmp/atom/stream_target
	var/tmp/mob/living/stream_firer
	var/tmp/list/gel_cells
	var/tmp/last_energized = -INFINITY
	var/tmp/last_conductivity = 0
	var/tmp/list/shocked_this_burst
	var/tmp/list/sprayed_this_burst
	var/tmp/list/next_shock_message
	var/tmp/list/next_knockback
	var/tmp/spray_sound_tick = 0
	var/tmp/splash_tick = 0

/obj/item/gun/energy/taser/carbine/Initialize()
	. = ..()
	if(reservoir_volume)
		create_reagents(reservoir_volume)
		reagents.add_reagent(/datum/reagent/electrolyte_gel, reservoir_volume)
	if(allow_canister && canister_type)
		canister = new canister_type(src)

/obj/item/gun/energy/taser/carbine/Destroy()
	stop_stream()
	disconnect_pack()
	QDEL_NULL(canister)
	for(var/T in gel_cells)
		var/obj/effect/electrolaser_gel/G = gel_cells[T]
		if(!QDELETED(G))
			qdel(G)
	gel_cells = null
	next_shock_message = null
	next_knockback = null
	return ..()

/obj/item/gun/energy/taser/carbine/dropped(mob/living/user)
	stop_stream()
	return ..()

/obj/item/gun/energy/taser/carbine/consume_next_projectile()
	return null

/*
 * Fluid supply & power
 */
/obj/item/gun/energy/taser/carbine/proc/get_fluid_holder()
	if(pack)
		var/turf/here = get_turf(src)
		var/turf/there = get_turf(pack)
		if(!QDELETED(pack) && here && there && get_dist(here, there) <= 1)
			return pack
		disconnect_pack(yanked = TRUE)
	return canister || (reagents ? src : null)

/obj/item/gun/energy/taser/carbine/proc/connect_pack(obj/item/electrolyte_pack/new_pack, mob/user)
	if(!allow_pack)
		if(user)
			to_chat(user, SPAN_WARNING("\The [src] has no hose fitting."))
		return FALSE
	if(pack == new_pack || get_dist(get_turf(src), get_turf(new_pack)) > 1)
		return FALSE
	disconnect_pack()
	new_pack.gun?.disconnect_pack()
	if(canister)
		var/obj/item/popped = canister
		canister = null
		popped.dropInto(get_turf(src))
		if(user)
			user.put_in_hands(popped)
			to_chat(user, SPAN_NOTICE("\The [popped] pops out of \the [src] as the hose locks in."))
	pack = new_pack
	new_pack.gun = src
	if(user)
		add_fingerprint(user)
		new_pack.add_fingerprint(user)
	if(user)
		user.visible_message(SPAN_NOTICE("\The [user] plugs \the [new_pack]'s hose into \the [src]."), SPAN_NOTICE("You plug \the [new_pack]'s hose into \the [src]."), range = 3)
	playsound(src, 'sounds/machines/click.ogg', 30, 1)
	return TRUE

/obj/item/gun/energy/taser/carbine/proc/disconnect_pack(mob/user, yanked = FALSE)
	if(!pack)
		return
	var/obj/item/electrolyte_pack/old_pack = pack
	pack = null
	if(!QDELETED(old_pack) && old_pack.gun == src)
		old_pack.gun = null
	if(yanked)
		visible_message(SPAN_WARNING("The hose pops out of \the [src]!"), range = 3)
		playsound(src, 'sounds/machines/hiss.ogg', 30, 1)
	else if(user)
		user.visible_message(SPAN_NOTICE("\The [user] unplugs the hose from \the [src]."), SPAN_NOTICE("You unplug the hose from \the [src]."), range = 3)
		playsound(src, 'sounds/machines/click.ogg', 30, 1)

/obj/item/gun/energy/taser/carbine/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/electrolyte_pack))
		connect_pack(W, user)
		return TRUE
	if(istype(W, /obj/item/reagent_containers/glass/electrolyte_canister) && allow_canister)
		if(pack)
			to_chat(user, SPAN_WARNING("Unplug the hose from \the [src] first."))
			return TRUE
		if(canister)
			to_chat(user, SPAN_WARNING("\The [src] already has \a [canister] fitted."))
			return TRUE
		if(!user.unEquip(W, src))
			return TRUE
		add_fingerprint(user)
		W.add_fingerprint(user)
		W.atom_flags |= ATOM_FLAG_OPEN_CONTAINER
		canister = W
		user.visible_message(SPAN_NOTICE("\The [user] clicks \a [W] into \the [src]."), SPAN_NOTICE("You click \the [W] into \the [src]."), range = 3)
		playsound(src, 'sounds/machines/click.ogg', 30, 1)
		return TRUE
	if(istype(W, /obj/item/reagent_containers) && W.is_open_container())
		var/obj/item/reagent_containers/C = W
		var/atom/holder = get_fluid_holder()
		if(!holder)
			to_chat(user, SPAN_WARNING("\The [src] lacks a fluid storage canister."))
		else if(!C.reagents?.total_volume)
			to_chat(user, SPAN_NOTICE("\The [C] is empty."))
		else if(!holder.reagents.get_free_space())
			to_chat(user, SPAN_NOTICE("\The [holder] is full."))
		else
			var/moved = C.reagents.trans_to_obj(holder, C.amount_per_transfer_from_this)
			add_fingerprint(user)
			holder.add_fingerprint(user)
			C.add_fingerprint(user)
			to_chat(user, SPAN_NOTICE("You pour [moved] unit\s into \the [holder]."))
			playsound(src, 'sounds/effects/pour.ogg', 25, 1)
		return TRUE
	return ..()

/obj/item/gun/energy/taser/carbine/attack_self(mob/user)
	stop_stream()
	if(pack)
		disconnect_pack(user)
		return
	if(canister)
		var/obj/item/C = canister
		canister = null
		C.dropInto(get_turf(src))
		user.put_in_hands(C)
		user.visible_message(SPAN_NOTICE("\The [user] pops \the [C] out of \the [src]."), SPAN_NOTICE("You pop \the [C] out of \the [src]."), range = 3)
		playsound(src, 'sounds/machines/click.ogg', 30, 1)
		return
	describe_fluid(user)

/obj/item/gun/energy/taser/carbine/afterattack(atom/A, mob/living/user, adjacent, params)
	if(adjacent && istype(A, /obj/structure/reagent_dispensers))
		stop_stream()
		refill_holder_from_dispenser(get_fluid_holder(), A, user, 1 SECOND, src)
		return
	return ..()

/obj/item/gun/energy/taser/carbine/describe_charge(mob/user)
	to_chat(user, power_supply ? "The battery is at [round(power_supply.percent())]%." : "The battery is missing.")

/obj/item/gun/energy/taser/carbine/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		describe_fluid(user)

/obj/item/gun/energy/taser/carbine/proc/describe_fluid(mob/user)
	var/atom/holder = get_fluid_holder()
	if(pack)
		to_chat(user, "A hose runs to \the [pack].")
	if(!holder)
		to_chat(user, SPAN_WARNING("It has no canister fitted."))
		return
	var/label = holder == src ? "reservoir" : holder.name
	if(!holder.reagents.total_volume)
		to_chat(user, "\The [label] is empty.")
		return
	to_chat(user, "\The [label] holds [round(holder.reagents.total_volume)]/[holder.reagents.maximum_volume] unit\s.")
	electrolaser_describe_conductivity(user, holder.reagents)

/obj/item/gun/energy/taser/carbine/get_hardpoint_maptext()
	var/atom/holder = get_fluid_holder()
	return holder ? "[round(holder.reagents.total_volume)]/[holder.reagents.maximum_volume]u" : "NO TANK"

/obj/item/gun/energy/taser/carbine/get_hardpoint_status_value()
	var/atom/holder = get_fluid_holder()
	return holder ? holder.reagents.total_volume / holder.reagents.maximum_volume : 0

/obj/item/gun/energy/taser/carbine/proc/draw_power(amount, check_only = FALSE)
	var/obj/item/cell/external = use_external_power ? get_external_power_supply() : null
	if(external && (check_only ? external.check_charge(amount) : external.checked_use(amount)))
		return TRUE
	if(power_supply && (check_only ? power_supply.check_charge(amount) : power_supply.checked_use(amount)))
		if(!check_only)
			update_icon()
		return TRUE
	return FALSE

/*
 * Streaming & shocking
 */
/obj/item/gun/energy/taser/carbine/set_autofire(atom/fire_at, mob/living/fire_by)
	if(!istype(fire_at) || !istype(fire_by) || fire_by.get_active_hand() != src)
		clear_autofire()
		return FALSE
	// Allow spraying adjacent floor turfs and non-help-intent mobs, without misfiring when clicking doors, consoles, tanks, yourself, or teammates on help intent
	if(!streaming && fire_by.Adjacent(fire_at) && (fire_at == fire_by || isobj(fire_at) || (isliving(fire_at) && fire_by.a_intent == I_HELP && !fire_by.aiming?.active)))
		return FALSE
	start_stream(fire_at, fire_by, TRUE)
	return streaming

/obj/item/gun/energy/taser/carbine/clear_autofire()
	..()
	trigger_held = FALSE

/obj/item/gun/energy/taser/carbine/Fire(atom/target, mob/living/user, clickparams, pointblank = 0, reflex = 0, set_click_cooldown = TRUE)
	if(!user || !target || target.z != user.z)
		return
	add_fingerprint(user)
	if(!streaming && istype(target, /obj/structure/reagent_dispensers) && user.Adjacent(target))
		refill_holder_from_dispenser(get_fluid_holder(), target, user, 1 SECOND, src)
		return
	start_stream(target, user, FALSE)

/obj/item/gun/energy/taser/carbine/proc/start_stream(atom/target, mob/living/firer, held)
	if(streaming)
		if(firer == stream_firer && istype(target) && target.z == firer.z)
			stream_target = target
			if(held)
				trigger_held = TRUE
			else
				burst_ticks_left = max(burst_ticks_left, min_burst_ticks)
		return
	if(!istype(target) || !istype(firer) || !can_pull_trigger(firer))
		return
	var/atom/holder = get_fluid_holder()
	if(!holder?.reagents.total_volume)
		handle_click_empty(firer)
		return

	streaming = TRUE
	trigger_held = held
	burst_ticks_left = min_burst_ticks
	stream_target = target
	stream_firer = firer
	stream_reach = 0
	spray_sound_tick = 0
	last_safety_check = world.time
	RegisterSignal(firer, COMSIG_MOVED, PROC_REF(on_firer_moved))
	stream_timer = addtimer(CALLBACK(src, PROC_REF(stream_tick)), stream_delay, TIMER_STOPPABLE | TIMER_LOOP)
	handle_post_fire(firer, target)	// fire message, recoil and breaking rig cloaks, once per burst
	stream_tick()

/obj/item/gun/energy/taser/carbine/proc/stop_stream()
	if(stream_timer)
		deltimer(stream_timer)
		stream_timer = null
	if(stream_firer)
		UnregisterSignal(stream_firer, COMSIG_MOVED)
	streaming = FALSE
	trigger_held = FALSE
	burst_ticks_left = 0
	stream_target = null
	stream_firer = null
	stream_reach = 0
	shocked_this_burst = null
	sprayed_this_burst = null
	prune_cells(null, TRUE)

/obj/item/gun/energy/taser/carbine/proc/on_firer_moved(atom/movable/mover, atom/old_loc, atom/new_loc)
	SIGNAL_HANDLER
	if(get_turf(old_loc) == get_turf(new_loc))
		return
	prune_cells(null, TRUE)
	stream_reach = min(stream_reach, flow_speed)
	addtimer(CALLBACK(src, PROC_REF(check_backsplash)), 1)

/obj/item/gun/energy/taser/carbine/proc/prune_cells(list/keep, detach_unkept = TRUE)
	for(var/T in gel_cells)
		var/obj/effect/electrolaser_gel/G = gel_cells[T]
		if(QDELETED(G))
			gel_cells -= T
		else if(world.time >= G.expires_at)
			gel_cells -= T
			qdel(G)
		else if(detach_unkept && !keep?[T])
			G.alpha = 225
	if(!length(gel_cells))
		gel_cells = null
	else if(!streaming && !QDESTROYING(src))
		addtimer(CALLBACK(src, PROC_REF(prune_cells), null, FALSE), gel_hang_time, TIMER_UNIQUE | TIMER_OVERRIDE)

/obj/item/gun/energy/taser/carbine/proc/stream_tick()
	if(!streaming)
		return
	var/still_equipped = trigger_held ? (stream_firer?.get_active_hand() == src && stream_firer.client) : \
		(stream_firer?.get_active_hand() == src || stream_firer?.get_inactive_hand() == src || \
		(istype(loc, /obj/item/mech_equipment) && loc.loc == stream_firer) || (istype(stream_firer, /mob/living/exosuit) && loc == stream_firer) || \
		(istype(loc, /obj/item/rig_module) && get_turf(src) == get_turf(stream_firer)))
	if(QDELETED(stream_firer) || QDELETED(stream_target) || stream_firer.incapacitated() || stream_firer.stat || !still_equipped || \
		get_dist(stream_firer, stream_target) > world.view + 2 || (!trigger_held && burst_ticks_left <= 0))
		stop_stream()
		return
	burst_ticks_left--

	var/turf/start = get_turf(stream_firer)
	var/turf/aim = get_turf(stream_target)
	var/is_mech = istype(stream_firer, /mob/living/exosuit)
	if(!start || !aim || aim.z != start.z || aim == start || (is_mech && !(get_dir(start, aim) & stream_firer.dir)))
		prune_cells(null, TRUE)
		return
	if(!is_mech)
		stream_firer.setDir(get_dir(start, aim))

	var/atom/holder = get_fluid_holder()
	var/datum/reagents/fluid = holder?.reagents
	if(!fluid || fluid.total_volume < volume_per_tick * 0.5)
		handle_click_empty(stream_firer)
		stop_stream()
		return

	var/list/profile = electrolaser_fluid_profile(fluid)
	var/conductivity = profile[ELECTROLASER_CONDUCTIVITY]
	var/cohesion = profile[ELECTROLASER_COHESION]
	last_conductivity = conductivity
	var/fluid_color = fluid.get_color()

	var/max_reach = stream_range + spray_overshoot
	stream_reach = min(max_reach, stream_reach + flow_speed)
	var/intact_length = min(stream_range, round(2 + cohesion * (stream_range - 1)))

	var/list/path = electrolaser_stream_path(start, aim, max_reach)
	var/list/fed = list()
	var/turf/prev = start
	var/turf/splash_turf = start
	var/mob/living/struck
	var/struck_length = 0
	var/struck_at = 0
	var/broken = FALSE

	LAZYINITLIST(gel_cells)
	for(var/i in 1 to min(stream_reach, length(path)))
		var/turf/T = path[i]
		if(electrolaser_stream_blocked(prev, T))
			break
		if(!broken && (i > stream_range || (i > intact_length && prob(break_chance + break_chance_per_tile * (i - intact_length)))))
			broken = TRUE

		var/obj/effect/electrolaser_gel/cell = gel_cells[T]
		if(QDELETED(cell))
			cell = new(T)
			gel_cells[T] = cell
		cell.color = fluid_color
		cell.alpha = broken ? 225 : 0
		cell.expires_at = world.time + gel_hang_time
		fed[T] = TRUE
		splash_turf = T

		for(var/mob/living/L in T)
			if(L == stream_firer || L.invisibility > SEE_INVISIBLE_LIVING)
				continue
			if(!L.lying || T == aim)
				struck = L
				if(!L.lying)
					break
		if(struck)
			struck_length = broken ? 0 : i
			struck_at = i
			break
		prev = T

	prune_cells(fed, TRUE)

	if(++splash_tick >= splash_every)
		splash_tick = 0
		spray_out(fluid, struck || splash_turf, profile[ELECTROLASER_FOREIGN] > 0)
	if(splash_turf != start)
		new /obj/effect/temp_visual/electrolaser_puff(start, splash_turf, fluid_color, 0)
		new /obj/effect/temp_visual/electrolaser_puff(start, splash_turf, fluid_color, 1)

	if(spray_sound_tick-- <= 0)
		spray_sound_tick = 3
		playsound(stream_firer, fire_sound, 25, 1, -3)
		show_sound_effect(start, stream_firer, SFX_ICON_SMALL)

	if(draw_power(charge_cost, TRUE))
		last_energized = world.time
		if(struck && struck_length && draw_power(charge_cost))
			shock_mob(struck, conductivity, struck_length, FALSE)
		else if(struck && struck_at > stream_range && prob(stray_shock_chance))
			shock_mob(struck, conductivity, 0, FALSE)
	check_backsplash()

/// Puts one splash of the tank's contents on what the jet reached. Anything that isn't an electrolyte gets logged and also leaks back onto the firer.
/obj/item/gun/energy/taser/carbine/proc/spray_out(datum/reagents/fluid, atom/hit, has_foreign)
	var/amount = volume_per_tick * splash_every
	if(has_foreign || fluid.should_admin_log())
		var/hit_ref = "\ref[hit]"
		LAZYINITLIST(sprayed_this_burst)
		if(!(hit_ref in sprayed_this_burst))
			sprayed_this_burst += hit_ref
			var/contained = fluid.get_reagents()
			if(ismob(hit))
				admin_attack_log(stream_firer, hit, "Sprayed with \a [src] containing [contained]", "Was sprayed by \a [src] containing [contained]", "sprayed with \a [src] containing [contained]")
			else
				admin_attacker_log(stream_firer, "Sprayed \a [src] containing [contained] at [hit] ([hit.x],[hit.y],[hit.z])")
	if(has_foreign)
		// The pump seals are only made for electrolytes. Anything else seeps out around the grip onto whoever is holding it.
		var/atom/leak_onto = istype(stream_firer, /mob/living/exosuit) ? get_turf(stream_firer) : stream_firer
		fluid.splash(leak_onto, amount * leak_fraction)
	fluid.splash(hit, amount)

/// Loose gel on the firer's own tile closes the circuit from the nozzle straight through them.
/obj/item/gun/energy/taser/carbine/proc/check_backsplash()
	if(!streaming || !stream_firer || istype(stream_firer, /mob/living/exosuit) || world.time > last_energized + stream_delay * 2)
		return
	var/obj/effect/electrolaser_gel/G = LAZYACCESS(gel_cells, get_turf(stream_firer))
	if(!QDELETED(G) && G.alpha && draw_power(charge_cost))
		shock_mob(stream_firer, last_conductivity, 1, TRUE)

/// Shocks victim through an intact column of given tile length, or delivers a faint stray droplet sting when length == 0.
/obj/item/gun/energy/taser/carbine/proc/shock_mob(mob/living/victim, conductivity, length, backsplash = FALSE)
	if(istype(victim, /mob/living/exosuit))
		return
	var/stray = !length
	// A longer column of fluid is a bigger resistor
	var/agony = conductivity * (stray ? stray_agony : stream_agony * max(min_falloff, close_falloff - falloff_per_tile * (length - 1)))
	if(agony < (stray ? min_stray_agony : min_stream_agony))
		return

	var/zone = (!backsplash && stream_firer?.zone_sel) ? stream_firer.zone_sel.selecting : BP_CHEST
	var/siemens = 1
	if(ishuman(victim))
		var/mob/living/carbon/human/H = victim
		if(!backsplash && shield_blocks(H))
			return
		var/obj/item/organ/external/affected = H.get_organ(check_zone(zone))
		siemens = affected ? H.get_siemens_coefficient_organ(affected) : 0
	if(siemens <= 0)
		return
	// Melee armor keeps the gel off the skin and insulation keeps current out. Only whichever stops more counts, not both.
	// Armor is weighed against about a second of spraying, not one small tick, since the armor system blocks small hits almost completely.
	// stun_effect_act() applies the insulation itself, so scale by what is left over after it.
	var/blocked = Clamp(victim.get_blocked_ratio(zone, BRUTE, 0, 0, stream_agony * (10 / stream_delay)), 0, 1)
	agony *= min(1 - blocked, siemens) / siemens
	var/felt = agony * siemens
	if(felt < (stray ? min_stray_agony : min_stream_agony) * 0.6)
		return

	var/victim_ref = "\ref[victim]"
	if(stray)
		victim.stun_effect_act(0, agony, zone, src)
		if(world.time >= LAZYACCESS(next_shock_message, victim_ref))
			LAZYSET(next_shock_message, victim_ref, world.time + 5 SECONDS)
			to_chat(victim, SPAN_WARNING("A faintly stinging fluid hits you!"))
		return

	if(felt >= knockback_threshold && !victim.anchored && !victim.buckled && !victim.lying && world.time >= LAZYACCESS(next_knockback, victim_ref))
		var/push_dir = backsplash ? turn(victim.dir, 180) : get_dir(stream_firer, victim)
		var/turf/landing = push_dir && get_step(victim, push_dir)
		// Never shove someone off a ledge or out into space
		if(landing && !isopenspace(landing) && !isspaceturf(landing))
			LAZYSET(next_knockback, victim_ref, world.time + knockback_cooldown)
			var/facing = victim.dir
			step(victim, push_dir)
			victim.setDir(facing)

	victim.stun_effect_act(0, agony, zone, src)

	if(prob(spark_chance))
		var/turf/spark_turf = get_turf(victim)
		new /obj/effect/temp_visual/electrolaser_spark(spark_turf)
		new /obj/effect/temp_visual/electrolaser_spark(spark_turf)
		playsound(spark_turf, SFX_SPARK, 35, 1, -2)
	else if(prob(50))
		playsound(victim, 'sounds/weapons/taser2.ogg', 35, 1, -2)

	LAZYINITLIST(shocked_this_burst)
	if(!(victim_ref in shocked_this_burst))
		shocked_this_burst += victim_ref
		admin_attack_log(stream_firer, victim, "Shocked with \a [src]", "Was shocked by \a [src]", "shocked with \a [src]")
		if(!backsplash)
			victim.ai_holder?.react_to_attack(stream_firer)

/// A shield held up toward the nozzle catches the spray.
/obj/item/gun/energy/taser/carbine/proc/shield_blocks(mob/living/carbon/human/H)
	if(H.incapacitated())
		return FALSE
	for(var/obj/item/shield/S in list(H.l_hand, H.r_hand))
		if(istype(S, /obj/item/shield/energy))
			var/obj/item/shield/energy/E = S
			if(!E.active)
				continue
		if(check_shield_arc(H, reverse_direction(H.dir), null, stream_firer))
			return TRUE
	return FALSE

/*
 * Clip-in canister & backpack tank
 */
/obj/item/reagent_containers/glass/electrolyte_canister
	name = "electrolyte canister"
	desc = "A polymer container designed to clip to a Mk 44 electrolyte gun."
	icon = 'icons/obj/tools.dmi'
	icon_state = "tank_normal"
	volume = 60
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = "5;10;20;30;60"
	matter = list(MATERIAL_PLASTIC = 500)

/obj/item/reagent_containers/glass/electrolyte_canister/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		electrolaser_describe_conductivity(user, reagents)

/obj/item/reagent_containers/glass/electrolyte_canister/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/reagent_containers))
		add_fingerprint(user)
	return ..()

/obj/item/reagent_containers/glass/electrolyte_canister/throw_impact(atom/hit_atom)
	return

/obj/item/reagent_containers/glass/electrolyte_canister/full/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/electrolyte_gel, volume)

/obj/item/electrolyte_pack
	name = "electrolyte pack"
	desc = "A large fluid container, meant to hold gels, or fluids, for the Mk 44 electrolyte gun, fitted with a hose and a internal, motion-charged internal pump, designed for maximum pain compliance."
	icon = 'icons/obj/storage.dmi'
	icon_state = "welderpack"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	atom_flags = ATOM_FLAG_OPEN_CONTAINER
	matter = list(MATERIAL_STEEL = 4000, MATERIAL_PLASTIC = 4000)
	var/volume = 700
	var/start_full = FALSE
	var/obj/item/gun/energy/taser/carbine/gun

/obj/item/electrolyte_pack/full
	start_full = TRUE

/obj/item/electrolyte_pack/Initialize()
	. = ..()
	create_reagents(volume)
	if(start_full)
		reagents.add_reagent(/datum/reagent/electrolyte_gel, volume)

/obj/item/electrolyte_pack/Destroy()
	gun?.disconnect_pack(yanked = TRUE)
	return ..()

/obj/item/electrolyte_pack/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/gun/energy/taser/carbine))
		var/obj/item/gun/energy/taser/carbine/T = W
		if(T.pack == src)
			T.disconnect_pack(user)
		else
			T.connect_pack(src, user)
		return TRUE
	if(istype(W, /obj/item/reagent_containers))
		add_fingerprint(user)
	return ..()

/obj/item/electrolyte_pack/afterattack(atom/target, mob/user, proximity)
	if(proximity && istype(target, /obj/structure/reagent_dispensers))
		refill_holder_from_dispenser(src, target, user, 2 SECONDS, src)
		return
	return ..()

/obj/item/electrolyte_pack/examine(mob/user, distance)
	. = ..()
	if(distance > 2)
		return
	to_chat(user, "It holds [round(reagents.total_volume)]/[reagents.maximum_volume] unit\s.")
	electrolaser_describe_conductivity(user, reagents)
	gun?.get_fluid_holder()	// refreshes hose connection if out of reach
	if(gun)
		to_chat(user, "Its hose is plugged into \the [gun].")

/obj/item/electrolyte_pack/verb/drain_pack()
	set name = "Drain Electrolyte Pack"
	set category = "Object"
	set src in usr

	if(usr.incapacitated() || !reagents.total_volume)
		return
	if(alert(usr, "Dump the whole pack out on the floor?", "Drain Pack", "Yes", "No") != "Yes")
		return
	if(!usr.incapacitated() && (src in usr) && isturf(usr.loc))
		if(reagents.should_admin_log())
			admin_attacker_log(usr, "Drained \a [src] containing [reagents.get_reagents()] onto the floor ([usr.x],[usr.y],[usr.z])")
		reagents.splash(usr.loc, reagents.total_volume)
		to_chat(usr, SPAN_NOTICE("You open the drain cock and empty \the [src] onto the floor."))

#undef ELECTROLASER_CONDUCTIVITY
#undef ELECTROLASER_COHESION
#undef ELECTROLASER_FOREIGN
