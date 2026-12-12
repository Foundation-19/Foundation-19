/*
 * Electrolasers
 *
 * Not a laser and not a projectile. The gun pumps a jet of conductive fluid at the target and puts a high voltage across it.
 * Current only flows while the jet is one unbroken column from the nozzle to the target: a broken stream is just a wet floor.
 *
 * - Hold the trigger (autofire) to keep spraying. A single click gives a short burst.
 * - The jet is a row of gel cells, one per tile. Cells still joined to the nozzle draw as a liquid stream, loose ones as droplets.
 * - What is in the tank decides how well it conducts (pure water barely does, salt water is fine, electrolytic gel is best)
 *   and how far the jet holds together before it breaks into droplets.
 * - Windows, grilles, doors and solid objects stop the jet. A standing body stops it too, and that is who gets shocked.
 * - Walking into your own spray is a bad idea: loose gel on the tile you're standing on still touches the nozzle and shocks you.
 *
 * Fluid comes from, in order: a hose-connected backpack, a clip-in canister, or a reservoir built into the gun.
 */

#define ELECTROLASER_CONDUCTIVITY 1
#define ELECTROLASER_COHESION 2

/// Works out how well a fluid mix carries current and how well its jet holds together, both 0 to 1.
/proc/electrolaser_fluid_profile(datum/reagents/fluid)
	. = list(0, 0)
	if(!fluid || fluid.total_volume <= 0)
		return

	var/carrier = 0		// water-based volume that can dissolve salts
	var/salt = 0
	var/conduct = 0
	var/cohesion = 0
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
		else if(istype(R, /datum/reagent/water))
			conduct += amount * 0.08	// clean water is a poor conductor; it's the stuff dissolved in it that does the work
			carrier += amount
		else if(istype(R, /datum/reagent/drink))
			conduct += amount * 0.2		// juices and sodas carry a few ions
			carrier += amount
		else if(istype(R, /datum/reagent/ethanol))
			conduct += amount * 0.03
			carrier += amount * 0.5
		else if(istype(R, /datum/reagent/sodiumchloride) || istype(R, /datum/reagent/toxin/potassium_chloride))
			salt += amount
		else if(istype(R, /datum/reagent/glycerol) || istype(R, /datum/reagent/slime_jelly))
			cohesion += amount * 0.8
		// Anything else (oils, fuels, solvents) carries no current and just dilutes the mix

	// Salt dissolved in water makes saline. Around one part salt to ten parts water is as good as it gets.
	if(salt && carrier)
		conduct += carrier * 0.65 * min((salt / carrier) / 0.1, 1)

	.[ELECTROLASER_CONDUCTIVITY] = Clamp(conduct / fluid.total_volume, 0, 1)
	.[ELECTROLASER_COHESION] = Clamp(cohesion / fluid.total_volume, 0, 1)

/proc/electrolaser_conductivity_word(conductivity)
	switch(conductivity)
		if(0.85 to INFINITY)
			return "excellent"
		if(0.5 to 0.85)
			return "good"
		if(0.25 to 0.5)
			return "poor"
		if(0.04 to 0.25)
			return "very poor"
	return "nonexistent"

/// The tiles a jet from start would cross on its way to aim, carried on past it in the same direction up to range tiles. Doesn't include start.
/// The line is always drawn through aim itself, so whatever was clicked is on the path even when the jet carries on beyond it.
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
		// carry on past the aim point by the same step again
		from = next_stop
		next_stop = locate(Clamp(next_stop.x + dx, 1, world.maxx), Clamp(next_stop.y + dy, 1, world.maxy), start.z)
		if(next_stop == from)
			break
	var/list/path = .
	if(length(path) > range)
		path.Cut(range + 1)

/// Whether the jet splatters against something going from one tile into the next. Tables and the like are sprayed over.
/proc/electrolaser_stream_blocked(turf/from, turf/into)
	if(!into || into.density)
		return TRUE
	if(LinkBlocked(from, into))	// directional windows, windoors, closed doors
		return TRUE
	for(var/obj/O in into)
		if(!O.density)
			continue
		if(istype(O, /obj/structure/window))
			var/obj/structure/window/W = O
			if(W.is_fulltile())
				return TRUE
			continue
		if(istype(O, /obj/structure/grille))
			return TRUE	// the mesh shreds the jet
		if(istype(O, /obj/structure/table) || (O.atom_flags & ATOM_FLAG_CHECKS_BORDER))
			continue
		return TRUE
	return FALSE

/// Who on this tile the jet runs into. Anyone standing stops it; someone lying down only if they're what was aimed at.
/proc/electrolaser_stream_victim(turf/T, atom/firer, turf/aim)
	var/mob/living/lying_hit
	for(var/mob/living/L in T)
		if(L == firer || L.invisibility > SEE_INVISIBLE_LIVING)
			continue
		if(!L.lying)
			return L
		if(T == aim)
			lying_hit = L
	return lying_hit

/*
 * One tile's worth of jet. Joined-up cells are invisible (the flying puffs below are what you see); loose ones show as drops hanging in the air.
 */
/obj/effect/electrolaser_gel
	name = "gel spray"
	desc = "A jet of conductive fluid."
	icon = 'icons/effects/electrolaser.dmi'
	icon_state = "droplets"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	alpha = 225
	layer = ABOVE_HUMAN_LAYER
	/// The gun this came out of
	var/obj/item/gun/energy/taser/carbine/gun
	/// Still part of the unbroken jet from the nozzle. Loose droplets don't carry current.
	var/attached = FALSE
	/// How long gel hangs in the air after the gun stops feeding this tile
	var/lifetime = 6
	/// When it falls out of the air, unless it's fed again before then
	var/expires_at = 0
	var/expire_timer

/obj/effect/electrolaser_gel/Initialize(mapload, obj/item/gun/energy/taser/carbine/source)
	. = ..()
	gun = source

/obj/effect/electrolaser_gel/Destroy()
	if(expire_timer)
		deltimer(expire_timer)
		expire_timer = null
	if(gun)
		gun.forget_gel_cell(src)
		gun = null
	return ..()

/// Fed fresh fluid this tick
/obj/effect/electrolaser_gel/proc/refresh(new_color, connected)
	color = new_color
	if(connected)
		attached = TRUE
		icon_state = "none"
	else
		set_attached(FALSE)
	// Pushing the deadline back is just a number; the one timer we have notices when it fires
	expires_at = world.time + lifetime
	if(!expire_timer)
		expire_timer = addtimer(CALLBACK(src, PROC_REF(expire)), lifetime, TIMER_STOPPABLE)

/obj/effect/electrolaser_gel/proc/set_attached(connected)
	attached = connected
	if(!attached)
		icon_state = "droplets"

/obj/effect/electrolaser_gel/proc/expire()
	expire_timer = null
	if(world.time < expires_at)	// fed again since the timer was set
		expire_timer = addtimer(CALLBACK(src, PROC_REF(expire)), expires_at - world.time, TIMER_STOPPABLE)
		return
	qdel(src)

/*
 * What you actually see: puffs of spray, like a spray bottle's but much faster, flying from the nozzle to where the jet ends.
 * Purely visual; the gel cells do all the work.
 */
/obj/effect/electrolaser_puff
	name = "spray"
	icon = 'icons/effects/electrolaser.dmi'
	icon_state = "spray"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	alpha = 0
	layer = ABOVE_HUMAN_LAYER

/// travel_x/travel_y: pixel distance to the end of the jet. travel_time: how long the flight takes. start_delay: launch a little later.
/obj/effect/electrolaser_puff/Initialize(mapload, puff_color, puff_dir, travel_x, travel_y, travel_time, start_delay)
	. = ..()
	color = puff_color
	setDir(puff_dir)
	var/jitter_x = rand(-3, 3)
	var/jitter_y = rand(-3, 3)
	pixel_x = round(travel_x / 8) + jitter_x	// leaves from just in front of the nozzle
	pixel_y = round(travel_y / 8) + jitter_y
	animate(src, alpha = 0, time = start_delay)
	animate(alpha = 230, time = 0)
	animate(pixel_x = travel_x + jitter_x, pixel_y = travel_y + jitter_y, time = travel_time)
	animate(alpha = 0, time = 2)
	QDEL_IN(src, start_delay + travel_time + 3)

/// A quick, harmless flash of sparks where the current arcs into someone. Unlike /obj/effect/sparks it makes no sound of its own and doesn't heat the air.
/obj/effect/electrolaser_spark
	name = "sparks"
	icon = 'icons/effects/effects.dmi'
	icon_state = "sparks"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	layer = ABOVE_HUMAN_LAYER

/obj/effect/electrolaser_spark/Initialize()
	. = ..()
	pixel_x = rand(-10, 10)
	pixel_y = rand(-10, 10)
	animate(src, alpha = 0, time = 4)
	QDEL_IN(src, 4)

/*
 * The guns
 */
/obj/item/gun/energy/taser/carbine
	name = "electrolaser carbine"
	desc = "The NT Mk44 NL is a two-handed stream stunner. It sprays a twin jet of conductive gel and drives a pulsed current down it, so anyone the jet touches gets an agonising jolt. \
	It only works while the jet is unbroken, so stay close and keep the trigger held. Takes a clip-in electrolyte canister, or a hose from an electrolyte pack."
	icon = 'icons/obj/guns/taser_carbine.dmi'
	icon_state = "tasercarbine"
	wielded_item_state = "tasercarbine-wielded"
	w_class = ITEM_SIZE_LARGE
	slot_flags = SLOT_BELT|SLOT_BACK
	one_hand_penalty = 3
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_POWER = 3)
	force = 8
	firemodes = list()	// the pistol's stun/shock beam modes don't apply to a sprayer
	fire_sound = 'sounds/effects/spray3.ogg'
	fire_sound_text = "hiss of spraying fluid"
	max_shots = 75
	charge_cost = 4
	projectile_type = /obj/item/projectile/beam/stun	// Not fired. Kept so things that compare guns by their projectile still have something to read.
	combustion = 0
	codex_special_info = "Hold the trigger down to keep spraying; a single click only gives a short burst. The jet needs a moment to reach full length and breaks up if you move. \
	The shock only lands while the jet is unbroken from the nozzle to the target, which is never further than four tiles; beyond that the fluid flies on as loose spray that only gets people wet. Electrolytic gel conducts best and holds together the furthest; salt water (about one part table salt to ten parts water) is serviceable; plain water barely conducts. \
	A solid shock makes the target stagger back a step, at most once a second. Windows, grilles and doors stop the jet. Armor keeps the gel off whatever it covers (energy armor best, hard vests and plates nearly as well), and insulated clothing helps on top. Don't walk forward into your own spray: loose gel on your own tile closes the circuit through your body and shocks you as hard as a point-blank hit.<br><br>\
	Use the gun in hand to pop out its canister or unplug the pack hose. Pour fluid straight into the gun, or click a water or fuel tank next to you to fill it."

	/// Canister type the gun starts with, if it takes canisters
	var/canister_type = /obj/item/reagent_containers/glass/electrolyte_canister/full
	var/obj/item/reagent_containers/glass/electrolyte_canister/canister
	var/allow_canister = TRUE
	/// Hose-connected backpack tank
	var/obj/item/electrolyte_pack/pack
	var/allow_pack = TRUE
	/// Size of a tank built into the gun itself, for guns that can't take canisters
	var/reservoir_volume = 0

	/// Furthest the jet ever reaches, in tiles
	var/stream_range = 4
	/// Past stream_range the jet comes apart but keeps flying: this many more tiles of loose spray that wets what it lands on and carries no current
	var/spray_overshoot = 3
	/// How many tiles further the front of the jet gets each tick
	var/flow_speed = 2
	/// Time between pump ticks
	var/stream_delay = 2
	/// Fluid used each tick
	var/volume_per_tick = 1
	/// Pain per tick through a perfect conductor at point blank
	var/stream_agony = 4
	/// Percent chance per shock of a shower of sparks off the victim
	var/spark_chance = 45
	/// Chance per tick that loose spray landing on someone past the shock range still carries a little charge
	var/stray_shock_chance = 30
	/// Pain from that stray charge, through a perfect conductor
	var/stray_agony = 1
	/// How much hard melee or bullet armor counts towards keeping the gel off, against energy armor
	var/physical_armor_weight = 0.6
	/// Shocks weaker than this (after insulation) don't knock anyone back
	var/knockback_threshold = 2
	/// How often one person can be jolted back a tile
	var/knockback_cooldown = 1 SECOND
	/// Fluid is spent and splashed in one lump every this many ticks
	var/splash_every = 5
	/// Ticks a single trigger pull sprays for
	var/min_burst_ticks = 3

	var/tmp/streaming = FALSE
	var/tmp/trigger_held = FALSE
	var/tmp/burst_ticks_left = 0
	var/tmp/stream_timer
	var/tmp/stream_reach = 0
	var/tmp/atom/stream_target
	/// What the jet comes out of: the person holding the gun, or the exosuit it's mounted on
	var/tmp/mob/living/stream_firer
	/// turf = cell, for every bit of our jet still in the air
	var/tmp/list/gel_cells
	var/tmp/last_energized = -INFINITY
	var/tmp/last_conductivity = 0
	var/tmp/list/shocked_this_burst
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
		if(G)
			G.gun = null
	gel_cells = null
	return ..()

/obj/item/gun/energy/taser/carbine/consume_next_projectile()
	return null

/*
 * Fluid supply
 */

/// Whatever the gun is drawing fluid from right now
/obj/item/gun/energy/taser/carbine/proc/get_fluid_holder()
	if(pack)
		if(hose_in_reach())
			return pack
		disconnect_pack(null, TRUE)
	if(canister)
		return canister
	if(reagents)
		return src
	return null

/obj/item/gun/energy/taser/carbine/proc/hose_in_reach()
	if(QDELETED(pack))
		pack = null
		return FALSE
	var/turf/here = get_turf(src)
	var/turf/there = get_turf(pack)
	return here && there && get_dist(here, there) <= 1

/obj/item/gun/energy/taser/carbine/proc/connect_pack(obj/item/electrolyte_pack/new_pack, mob/user)
	if(!allow_pack)
		if(user)
			to_chat(user, SPAN_WARNING("\The [src] has no hose fitting."))
		return FALSE
	if(pack == new_pack)
		return FALSE
	if(get_dist(get_turf(src), get_turf(new_pack)) > 1)
		return FALSE
	if(pack)
		disconnect_pack()
	if(new_pack.gun)
		new_pack.gun.disconnect_pack()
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

/// Pour from a container into whatever the gun is drawing from
/obj/item/gun/energy/taser/carbine/proc/pour_in(obj/item/reagent_containers/from, mob/user)
	var/atom/holder = get_fluid_holder()
	if(!holder)
		to_chat(user, SPAN_WARNING("\The [src] has nothing to hold fluid. Fit a canister or a pack hose first."))
		return
	if(!from.reagents?.total_volume)
		to_chat(user, SPAN_NOTICE("\The [from] is empty."))
		return
	if(!holder.reagents.get_free_space())
		to_chat(user, SPAN_NOTICE("\The [holder] is full."))
		return
	var/moved = from.reagents.trans_to_obj(holder, from.amount_per_transfer_from_this)
	to_chat(user, SPAN_NOTICE("You pour [moved] unit\s into \the [holder]."))
	playsound(src, 'sounds/effects/pour.ogg', 25, 1)

/obj/item/gun/energy/taser/carbine/proc/is_refill_source(atom/A)
	return istype(A, /obj/structure/reagent_dispensers)

/// Fill up from a tank. The user waits a moment while it glugs in.
/obj/item/gun/energy/taser/carbine/proc/refill_from(obj/structure/reagent_dispensers/tank, mob/user)
	var/atom/holder = get_fluid_holder()
	if(!holder)
		to_chat(user, SPAN_WARNING("\The [src] has nothing to hold fluid. Fit a canister or a pack hose first."))
		return
	if(!tank.reagents?.total_volume)
		to_chat(user, SPAN_NOTICE("\The [tank] is empty."))
		return
	if(!holder.reagents.get_free_space())
		to_chat(user, SPAN_NOTICE("\The [holder] is already full."))
		return
	if(ismob(user) && !do_after(user, 1 SECOND, tank))
		return
	var/moved = tank.reagents.trans_to_obj(holder, holder.reagents.get_free_space())
	to_chat(user, SPAN_NOTICE("You fill \the [holder] with [moved] unit\s from \the [tank]."))
	playsound(src, 'sounds/effects/refill.ogg', 40, 1, -6)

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
		canister = W
		user.visible_message(SPAN_NOTICE("\The [user] clicks \a [W] into \the [src]."), SPAN_NOTICE("You click \the [W] into \the [src]."), range = 3)
		playsound(src, 'sounds/machines/click.ogg', 30, 1)
		return TRUE
	if(istype(W, /obj/item/reagent_containers) && W.is_open_container())
		pour_in(W, user)
		return TRUE
	return ..()

/obj/item/gun/energy/taser/carbine/attack_self(mob/user)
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
	if(adjacent && is_refill_source(A))
		stop_stream()
		refill_from(A, user)
		return
	return ..()

/obj/item/gun/energy/taser/carbine/describe_charge(mob/user)
	if(!power_supply)
		to_chat(user, "Its battery is missing.")
		return
	to_chat(user, "Its battery is at [round(power_supply.percent())]%.")

/obj/item/gun/energy/taser/carbine/examine(mob/user, distance)
	. = ..()
	if(distance <= 2)
		describe_fluid(user)

/obj/item/gun/energy/taser/carbine/proc/describe_fluid(mob/user)
	if(pack)
		to_chat(user, "A hose runs to \the [pack].")
	var/atom/holder = get_fluid_holder()
	if(!holder)
		to_chat(user, SPAN_WARNING("It has no canister fitted."))
		return
	if(!holder.reagents.total_volume)
		to_chat(user, "\The [holder == src ? "reservoir" : holder.name] is empty.")
		return
	to_chat(user, "\The [holder == src ? "reservoir" : holder.name] holds [round(holder.reagents.total_volume)]/[holder.reagents.maximum_volume] unit\s.")
	if(user.skill_check(SKILL_WEAPONS, SKILL_BASIC) || user.skill_check(SKILL_CHEMISTRY, SKILL_BASIC))
		var/list/profile = electrolaser_fluid_profile(holder.reagents)
		to_chat(user, "Its conductivity gauge reads <b>[electrolaser_conductivity_word(profile[ELECTROLASER_CONDUCTIVITY])]</b>.")

/obj/item/gun/energy/taser/carbine/get_hardpoint_maptext()
	var/atom/holder = get_fluid_holder()
	return holder ? "[round(holder.reagents.total_volume)]/[holder.reagents.maximum_volume]u" : "NO TANK"

/obj/item/gun/energy/taser/carbine/get_hardpoint_status_value()
	var/atom/holder = get_fluid_holder()
	return holder ? holder.reagents.total_volume / holder.reagents.maximum_volume : 0

/*
 * Power
 */

/obj/item/gun/energy/taser/carbine/get_external_power_supply()
	. = ..()
	if(!. && istype(loc, /mob/living/exosuit))	// exosuits briefly hold their mounted guns while firing them
		return loc.get_cell()

/obj/item/gun/energy/taser/carbine/proc/has_power(amount)
	if(use_external_power)
		var/obj/item/cell/external = get_external_power_supply()
		if(external?.check_charge(amount))
			return TRUE
	return power_supply?.check_charge(amount)

/obj/item/gun/energy/taser/carbine/proc/draw_power(amount)
	if(use_external_power)
		var/obj/item/cell/external = get_external_power_supply()
		if(external?.checked_use(amount))
			return TRUE
	if(power_supply?.checked_use(amount))
		update_icon()
		return TRUE
	return FALSE

/*
 * Pulling the trigger
 */

// Held mouse button: start spraying, or swing the jet onto whatever the mouse is over now
/obj/item/gun/energy/taser/carbine/set_autofire(atom/fire_at, mob/fire_by)
	if(!istype(fire_at) || !istype(fire_by) || fire_by.get_active_hand() != src)
		clear_autofire()
		return FALSE
	if(streaming)
		set_stream_target(fire_at, fire_by)
		trigger_held = TRUE
		return TRUE
	if(fire_by.Adjacent(fire_at) && is_refill_source(fire_at))
		return FALSE	// they're filling up, not spraying the tank
	start_stream(fire_at, fire_by, TRUE)
	return TRUE

/obj/item/gun/energy/taser/carbine/clear_autofire()
	..()
	release_trigger()

// A click, or something else pulling the trigger once. Exosuits fire their mounted gun this way, over and over as the pilot drags the mouse.
/obj/item/gun/energy/taser/carbine/Fire(atom/target, mob/living/user, clickparams, pointblank=0, reflex=0, set_click_cooldown=TRUE, automatic=FALSE)
	if(!user || !target || target.z != user.z)
		return
	add_fingerprint(user)
	// Hardsuit- and exosuit-mounted guns can't be handed a beaker, so pointing them at a tank right next to you fills them up
	if(!streaming && is_refill_source(target) && user.Adjacent(target))
		refill_from(target, user)
		return
	if(streaming)
		if(stream_firer == user)
			set_stream_target(target, user)
			burst_ticks_left = max(burst_ticks_left, min_burst_ticks)
		return
	start_stream(target, user, FALSE)

// Exosuits only fire on drag when this says yes
/obj/item/gun/energy/taser/carbine/can_autofire()
	return TRUE

/obj/item/gun/energy/taser/carbine/proc/can_start_stream(mob/living/user)
	if(!istype(user))
		return FALSE
	if(!istype(user, /mob/living/exosuit) && !special_check(user))
		return FALSE
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		return FALSE
	if(!waterproof && submerged())
		return FALSE
	if(safety())
		if(user.a_intent == I_HURT && !user.skill_fail_prob(SKILL_WEAPONS, 100, SKILL_EXPERIENCED, 0.5)) //reflex un-safeying
			toggle_safety(user)
		else
			handle_click_safety(user)
			return FALSE
	return TRUE

/obj/item/gun/energy/taser/carbine/proc/start_stream(atom/target, mob/living/firer, held)
	if(streaming)
		set_stream_target(target, firer)
		if(held)
			trigger_held = TRUE
		return
	if(!istype(target) || !can_start_stream(firer))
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
	stream_tick()

/obj/item/gun/energy/taser/carbine/proc/set_stream_target(atom/target, mob/living/firer)
	if(streaming && firer == stream_firer && istype(target) && target.z == firer.z)
		stream_target = target

/// Trigger let go. The pump still finishes a short minimum burst.
/obj/item/gun/energy/taser/carbine/proc/release_trigger()
	trigger_held = FALSE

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
	detach_all_cells()

/obj/item/gun/energy/taser/carbine/proc/stream_still_valid()
	if(QDELETED(stream_firer) || QDELETED(stream_target))
		return FALSE
	if(stream_firer.incapacitated() || stream_firer.stat)
		return FALSE
	if(trigger_held)
		if(stream_firer.get_active_hand() != src || !stream_firer.client)
			return FALSE
	else if(get_turf(src) != get_turf(stream_firer))	// mounted on a rig, a robot or an exosuit: just has to still be on them
		return FALSE
	return get_dist(stream_firer, stream_target) <= world.view + 2

/// Moving swings the nozzle away from the jet: everything already in the air comes loose and the jet has to build up again.
/obj/item/gun/energy/taser/carbine/proc/on_firer_moved(atom/movable/mover, atom/old_loc, atom/new_loc)
	if(get_turf(old_loc) == get_turf(new_loc))
		return
	detach_all_cells()
	stream_reach = min(stream_reach, flow_speed)
	// A tick later, so any stagger back happens after this step has finished
	addtimer(CALLBACK(src, PROC_REF(check_backsplash)), 1)

/obj/item/gun/energy/taser/carbine/proc/stream_tick()
	if(!streaming)
		return
	if(!stream_still_valid() || (!trigger_held && burst_ticks_left <= 0))
		stop_stream()
		return
	burst_ticks_left--

	var/turf/start = get_turf(stream_firer)
	var/turf/aim = get_turf(stream_target)
	if(!start || !aim || aim.z != start.z || aim == start)
		detach_all_cells()
		return
	// Exosuits can only spray what's in front of them, the same as any other click
	if(istype(stream_firer, /mob/living/exosuit) && !(get_dir(start, aim) & stream_firer.dir))
		detach_all_cells()
		return
	if(!istype(stream_firer, /mob/living/exosuit))
		stream_firer.setDir(get_dir(start, aim))

	var/atom/holder = get_fluid_holder()
	var/datum/reagents/fluid = holder?.reagents
	if(!fluid || fluid.total_volume < volume_per_tick * 0.5)
		detach_all_cells()
		handle_click_empty(stream_firer)
		stop_stream()
		return

	var/list/profile = electrolaser_fluid_profile(fluid)
	var/conductivity = profile[ELECTROLASER_CONDUCTIVITY]
	var/cohesion = profile[ELECTROLASER_COHESION]
	last_conductivity = conductivity
	var/fluid_color = fluid.get_color()

	// The front of the jet travels out a couple of tiles a tick. Thin fluids break into droplets sooner than thick gel does.
	var/max_reach = stream_range + spray_overshoot
	stream_reach = min(max_reach, stream_reach + flow_speed)
	var/intact_length = min(stream_range, round(2 + cohesion * (stream_range - 1)))

	var/list/path = electrolaser_stream_path(start, aim, max_reach)
	// Spray puffs face the way the jet is going
	var/jet_dir = abs(aim.x - start.x) >= abs(aim.y - start.y) ? (aim.x > start.x ? EAST : WEST) : (aim.y > start.y ? NORTH : SOUTH)
	var/list/fed = list()
	var/turf/prev = start
	var/turf/splash_turf = start
	var/mob/living/struck
	var/struck_length = 0
	var/struck_at = 0
	var/broken = FALSE
	for(var/i in 1 to min(stream_reach, length(path)))
		var/turf/T = path[i]
		if(electrolaser_stream_blocked(prev, T))
			break
		if(!broken && (i > stream_range || (i > intact_length && prob(35 + 20 * (i - intact_length)))))
			broken = TRUE
		var/obj/effect/electrolaser_gel/cell = gel_cell_at(T)
		cell.refresh(fluid_color, !broken)
		fed += cell
		splash_turf = T
		struck = electrolaser_stream_victim(T, stream_firer, aim)
		if(struck)
			struck_length = broken ? 0 : i
			struck_at = i
			break
		prev = T

	// Whatever we didn't feed this tick has come loose from the nozzle
	for(var/T in gel_cells)
		var/obj/effect/electrolaser_gel/G = gel_cells[T]
		if(G && !(G in fed))
			G.set_attached(FALSE)

	// The fluid lands about once a second in one go rather than a dribble every tick: same amount, far less reagent churn
	if(++splash_tick >= splash_every)
		splash_tick = 0
		fluid.splash(struck || splash_turf, volume_per_tick * splash_every)
	launch_puffs(start, splash_turf, fluid_color, jet_dir)

	if(spray_sound_tick-- <= 0)
		spray_sound_tick = 3
		playsound(stream_firer, fire_sound, 25, 1, -3)
		show_sound_effect(start, stream_firer, SFX_ICON_SMALL)

	if(has_power(charge_cost))
		last_energized = world.time
		// Current only flows if the jet is joined up all the way to them
		if(struck && struck_length && draw_power(charge_cost))
			shock_mob(struck, conductivity, struck_length, FALSE)
		// Loose spray past the shock range sometimes still has a little charge on it
		else if(struck && struck_at > stream_range && prob(stray_shock_chance))
			stray_shock(struck, conductivity)
	check_backsplash()

/// Two puffs a tick, the second a moment behind the first, so the spray looks steady rather than pulsing
/obj/item/gun/energy/taser/carbine/proc/launch_puffs(turf/start, turf/end, puff_color, puff_dir)
	if(!end || end == start)
		return
	var/travel_x = (end.x - start.x) * world.icon_size
	var/travel_y = (end.y - start.y) * world.icon_size
	var/travel_time = max(1, round(get_dist(start, end) * 0.4, 1))	// a bit under half a tick per tile
	new /obj/effect/electrolaser_puff(start, puff_color, puff_dir, travel_x, travel_y, travel_time, 0)
	new /obj/effect/electrolaser_puff(start, puff_color, puff_dir, travel_x, travel_y, travel_time, 1)

/obj/item/gun/energy/taser/carbine/proc/gel_cell_at(turf/T)
	LAZYINITLIST(gel_cells)
	var/obj/effect/electrolaser_gel/cell = gel_cells[T]
	if(QDELETED(cell))
		cell = new /obj/effect/electrolaser_gel(T, src)
		gel_cells[T] = cell
	return cell

/obj/item/gun/energy/taser/carbine/proc/forget_gel_cell(obj/effect/electrolaser_gel/cell)
	if(!gel_cells)
		return
	var/turf/T = get_turf(cell)
	if(T && gel_cells[T] == cell)
		gel_cells -= T

/obj/item/gun/energy/taser/carbine/proc/detach_all_cells()
	for(var/T in gel_cells)
		var/obj/effect/electrolaser_gel/G = gel_cells[T]
		if(G)
			G.set_attached(FALSE)

/// Loose gel on the firer's own tile is close enough to still be touching the nozzle, so it closes the circuit through them.
/obj/item/gun/energy/taser/carbine/proc/check_backsplash()
	if(!streaming || !stream_firer || istype(stream_firer, /mob/living/exosuit))
		return
	if(world.time > last_energized + stream_delay * 2)
		return
	var/turf/T = get_turf(stream_firer)
	var/obj/effect/electrolaser_gel/G = LAZYACCESS(gel_cells, T)
	if(QDELETED(G) || G.attached)
		return
	if(!draw_power(charge_cost))
		return
	shock_mob(stream_firer, last_conductivity, 1, TRUE)

/obj/item/gun/energy/taser/carbine/proc/shock_mob(mob/living/victim, conductivity, length, backsplash)
	if(istype(victim, /mob/living/exosuit))
		return	// sealed, insulated chassis
	// A longer column of fluid is a bigger resistor
	// Point blank is a little gentler than the full rating; it eases off further out as the fluid column gets longer
	var/agony = stream_agony * conductivity * max(0.4, 0.85 - 0.03 * (length - 1))
	if(agony < 0.5)
		return

	var/zone = BP_CHEST
	// Backsplash: you're standing in the gel with the nozzle in your hand, so it runs hand to chest
	if(!backsplash && stream_firer?.zone_sel)
		zone = stream_firer.zone_sel.selecting
	agony *= armor_let_through(victim, zone)
	if(agony < 0.3)
		return
	// Stagger first: the pain can knock them flat, and nobody lying down gets pushed
	var/staggered = jolt_back(victim, agony, zone, backsplash)
	victim.stun_effect_act(0, agony, zone, src)

	// Current arcing where the gel meets skin and clothing
	// Cosmetic sparks: the stock spark effect plays a full-volume sound per spark and heats the air on every step, which is far too much a few times a second
	if(prob(spark_chance))
		var/turf/spark_turf = get_turf(victim)
		for(var/i in 1 to 2)
			new /obj/effect/electrolaser_spark(spark_turf)
		playsound(spark_turf, SFX_SPARK, 35, 1, -2)
	else if(prob(50))
		playsound(victim, 'sounds/weapons/taser2.ogg', 35, 1, -2)

	LAZYINITLIST(next_shock_message)
	if(world.time >= next_shock_message[victim])
		next_shock_message[victim] = world.time + 3 SECONDS
		if(backsplash)
			victim.visible_message(
				SPAN_DANGER("\The [victim] jerks as \the [src]'s current arcs back through the gel they walked into[staggered ? " and they stumble backwards" : ""]!"),
				SPAN_DANGER("You've walked into your own spray! The current slams back through your body[staggered ? " and throws you back" : ""]!")
			)
		else
			victim.visible_message(
				SPAN_DANGER("\The [victim] convulses as current crackles down \the [src]'s gel stream into them[staggered ? ", staggering backwards" : ""]!"),
				SPAN_DANGER("The gel stream sticks to you and current tears through your body[staggered ? ", driving you back a step" : ""]!")
			)

	LAZYINITLIST(shocked_this_burst)
	if(!(victim in shocked_this_burst))
		shocked_this_burst += victim
		admin_attack_log(stream_firer, victim, "Shocked with \a [src]", "Was shocked by \a [src]", "shocked with \a [src]")

/// How much of a shock gets past the victim's armor on that zone. Anything over the skin that keeps the gel off it helps:
/// energy armor fully, and hard melee or bullet protection (vests, plates) at a bit over half, since gel still runs round the edges.
/// The best of the three counts. Insulated clothing is handled separately, by stun_effect_act.
/// Armor is weighed against about a second of spraying rather than one tick, since any armor at all would block a single small tick almost completely.
/obj/item/gun/energy/taser/carbine/proc/armor_let_through(mob/living/victim, zone)
	var/sample = stream_agony * (10 / stream_delay)
	var/energy = victim.get_blocked_ratio(zone, BURN, 0, 0, sample)
	var/melee = victim.get_blocked_ratio(zone, BRUTE, 0, 0, sample)
	var/bullet = victim.get_blocked_ratio(zone, BRUTE, DAM_BULLET, 0, sample)
	var/blocked = max(energy, physical_armor_weight * max(melee, bullet))
	return 1 - Clamp(blocked, 0, 1)

/// A faint sting from charged droplets past the jet's range. No stagger, no sparks.
/obj/item/gun/energy/taser/carbine/proc/stray_shock(mob/living/victim, conductivity)
	if(istype(victim, /mob/living/exosuit))
		return
	var/agony = stray_agony * conductivity
	if(agony < 0.3)
		return
	var/zone = stream_firer?.zone_sel ? stream_firer.zone_sel.selecting : BP_CHEST
	agony *= armor_let_through(victim, zone)
	if(agony < 0.2)
		return
	victim.stun_effect_act(0, agony, zone, src)
	LAZYINITLIST(next_shock_message)
	if(world.time >= next_shock_message[victim])
		next_shock_message[victim] = world.time + 5 SECONDS
		to_chat(victim, SPAN_WARNING("The spray stings, faintly charged."))

/// The current locks up the victim's muscles and they stagger a step back, away from the jet. Once a second at most, so they aren't skated across the room. Returns TRUE if they moved.
/obj/item/gun/energy/taser/carbine/proc/jolt_back(mob/living/victim, agony, zone, backsplash)
	if(victim.anchored || victim.buckled || victim.lying)
		return
	if(world.time < LAZYACCESS(next_knockback, victim))
		return
	// Insulation that stops the pain stops the jolt too
	var/felt = agony
	if(ishuman(victim))
		var/mob/living/carbon/human/H = victim
		var/obj/item/organ/external/affected = H.get_organ(check_zone(zone))
		if(!affected)
			return
		felt *= H.get_siemens_coefficient_organ(affected)
	if(felt < knockback_threshold)
		return
	LAZYSET(next_knockback, victim, world.time + knockback_cooldown)
	// Shot: pushed away from the gun. Backsplash: thrown back off the gel they walked into.
	var/push_dir = backsplash ? turn(victim.dir, 180) : get_dir(stream_firer, victim)
	if(!push_dir)
		return FALSE
	var/facing = victim.dir
	. = step(victim, push_dir)
	victim.setDir(facing)	// stumbling backwards, not turning to walk away

/*
 * Clip-in canister
 */
/obj/item/reagent_containers/glass/electrolyte_canister
	name = "electrolyte canister"
	desc = "A squat, screw-capped polymer canister that clips into the grip of an electrolaser carbine. Electrolytic gel works best; salt water will do in a pinch."
	icon = 'icons/obj/tools.dmi'
	icon_state = "tank_normal"
	volume = 60
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = "5;10;20;30;60"
	matter = list(MATERIAL_PLASTIC = 500)

/obj/item/reagent_containers/glass/electrolyte_canister/examine(mob/user, distance)
	. = ..()
	if(distance <= 2 && reagents?.total_volume && (user.skill_check(SKILL_WEAPONS, SKILL_BASIC) || user.skill_check(SKILL_CHEMISTRY, SKILL_BASIC)))
		var/list/profile = electrolaser_fluid_profile(reagents)
		to_chat(user, "Its conductivity gauge reads <b>[electrolaser_conductivity_word(profile[ELECTROLASER_CONDUCTIVITY])]</b>.")

// Plastic: it bounces instead of shattering
/obj/item/reagent_containers/glass/electrolyte_canister/throw_impact(atom/hit_atom)
	return

/obj/item/reagent_containers/glass/electrolyte_canister/full/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/electrolyte_gel, volume)

/*
 * Backpack tank
 */
/obj/item/electrolyte_pack
	name = "electrolyte pack"
	desc = "A backpack reservoir of electrolytic gel with a reinforced feed hose. Plug an electrolaser carbine into it to feed the gun from the pack instead of its own canister."
	icon = 'icons/obj/storage.dmi'
	icon_state = "welderpack"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_HUGE
	atom_flags = ATOM_FLAG_OPEN_CONTAINER
	matter = list(MATERIAL_STEEL = 4000, MATERIAL_PLASTIC = 4000)
	var/volume = 600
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
	if(gun)
		gun.disconnect_pack(null, TRUE)
	return ..()

/obj/item/electrolyte_pack/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/gun/energy/taser/carbine))
		var/obj/item/gun/energy/taser/carbine/T = W
		if(T.pack == src)
			T.disconnect_pack(user)
		else
			T.connect_pack(src, user)
		return TRUE
	return ..()

/obj/item/electrolyte_pack/afterattack(atom/target, mob/user, proximity)
	if(!proximity || !istype(target, /obj/structure/reagent_dispensers))
		return ..()
	if(!target.reagents?.total_volume)
		to_chat(user, SPAN_NOTICE("\The [target] is empty."))
		return
	if(!reagents.get_free_space())
		to_chat(user, SPAN_NOTICE("\The [src] is already full."))
		return
	if(!do_after(user, 2 SECONDS, target))
		return
	var/moved = target.reagents.trans_to_obj(src, reagents.get_free_space())
	to_chat(user, SPAN_NOTICE("You fill \the [src] with [moved] unit\s from \the [target]."))
	playsound(src, 'sounds/effects/refill.ogg', 50, 1, -6)

/obj/item/electrolyte_pack/examine(mob/user, distance)
	. = ..()
	if(distance > 2)
		return
	to_chat(user, "It holds [round(reagents.total_volume)]/[reagents.maximum_volume] unit\s.")
	if(reagents.total_volume && (user.skill_check(SKILL_WEAPONS, SKILL_BASIC) || user.skill_check(SKILL_CHEMISTRY, SKILL_BASIC)))
		var/list/profile = electrolaser_fluid_profile(reagents)
		to_chat(user, "Its conductivity gauge reads <b>[electrolaser_conductivity_word(profile[ELECTROLASER_CONDUCTIVITY])]</b>.")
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
	if(!isturf(usr.loc))
		return
	reagents.splash(usr.loc, reagents.total_volume)
	to_chat(usr, SPAN_NOTICE("You open the drain cock and empty \the [src] onto the floor."))

#undef ELECTROLASER_CONDUCTIVITY
#undef ELECTROLASER_COHESION
