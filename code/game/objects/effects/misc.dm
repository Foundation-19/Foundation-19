//The effect when you wrap a dead body in gift wrap
/obj/effect/spresent
	name = "strange present"
	desc = "It's a ... present?"
	icon = 'icons/obj/items.dmi'
	icon_state = "strangepresent"
	density = TRUE
	anchored = FALSE

/obj/effect/stop
	var/victim = null
	icon_state = "empty"
	name = "Geas"
	desc = "You can't resist."

//Paints the wall it spawns on, then dies
/obj/effect/paint
	name = "coat of paint"
	icon = 'icons/effects/effects.dmi'
	icon_state = "wall_paint_effect"
	layer = TURF_DETAIL_LAYER
	blend_mode = BLEND_MULTIPLY

/obj/effect/paint/Initialize()
	SHOULD_CALL_PARENT(FALSE)
	var/turf/simulated/wall/W = get_turf(src)
	if(istype(W))
		W.paint_color = color
		W.update_icon()
	var/obj/structure/wall_frame/WF = locate() in loc
	if(WF)
		WF.paint_color = color
		WF.update_icon()
	atom_flags |= ATOM_FLAG_INITIALIZED
	return INITIALIZE_HINT_QDEL

/obj/effect/paint/pink
	color = COLOR_PINK

/obj/effect/paint/sun
	color = COLOR_SUN

/obj/effect/paint/red
	color = COLOR_RED

/obj/effect/paint/silver
	color = COLOR_SILVER

/obj/effect/paint/black
	color = COLOR_DARK_GRAY

/obj/effect/paint/green
	color = COLOR_GREEN_GRAY

/obj/effect/paint/blue
	color = COLOR_NAVY_BLUE

/obj/effect/paint/ocean
	color =	COLOR_OCEAN

/obj/effect/paint/palegreengray
	color =	COLOR_PALE_GREEN_GRAY

/obj/effect/paint/brown
	color = COLOR_DARK_BROWN

//Stripes the wall it spawns on, then dies
/obj/effect/paint_stripe
	name = "stripe of paint"
	icon = 'icons/effects/effects.dmi'
	icon_state = "white"
	layer = TURF_DETAIL_LAYER
	blend_mode = BLEND_MULTIPLY

/obj/effect/paint_stripe/Initialize()
	SHOULD_CALL_PARENT(FALSE)
	var/turf/simulated/wall/W = get_turf(src)
	if(istype(W))
		W.stripe_color = color
		W.update_icon()
	var/obj/structure/wall_frame/WF = locate() in loc
	if(WF)
		WF.stripe_color = color
		WF.update_icon()
	atom_flags |= ATOM_FLAG_INITIALIZED
	return INITIALIZE_HINT_QDEL

/obj/effect/paint_stripe/green
	color = COLOR_GREEN_GRAY

/obj/effect/paint_stripe/red
	color = COLOR_RED_GRAY

/obj/effect/paint_stripe/paleblue
	color = COLOR_PALE_BLUE_GRAY

/obj/effect/paint_stripe/yellow
	color = COLOR_BROWN

/obj/effect/paint_stripe/blue
	color = COLOR_BLUE_GRAY

/obj/effect/paint_stripe/brown
	color = COLOR_DARK_BROWN

/obj/effect/paint_stripe/mauve
	color = COLOR_PALE_PURPLE_GRAY

/obj/effect/paint_stripe/white
	color = COLOR_SILVER

/obj/effect/paint_stripe/gunmetal
	color = COLOR_GUNMETAL

/obj/effect/gas_setup	//cryogenic
	icon = 'icons/mob/screen1.dmi'
	icon_state = "x3"
	var/tempurature = 70
	var/pressure = 20* ONE_ATMOSPHERE

/obj/effect/gas_setup/Initialize()
	SHOULD_CALL_PARENT(FALSE)
	atom_flags |= ATOM_FLAG_INITIALIZED
	var/obj/machinery/atmospherics/pipe/P = locate() in loc
	if(P && !P.air_temporary)
		P.air_temporary = new(P.volume, tempurature)
		var/datum/gas_mixture/G = P.air_temporary
		G.adjust_gas(GAS_OXYGEN,((pressure*P.volume)/(R_IDEAL_GAS_EQUATION*temperature)))
	return INITIALIZE_HINT_QDEL

// Map effects ported from Aurora.3 and adapted to Foundation-19.

/obj/effect/map_effect
	anchored = TRUE
	invisibility = 99
	icon = 'icons/effects/mapping_helpers.dmi'
	var/always_run = FALSE
	var/proximity_needed = 12
	var/ignore_ghosts = FALSE
	var/ignore_afk = TRUE
	var/retry_delay = 5 SECONDS
	var/next_attempt = 0

/obj/effect/map_effect/ex_act()
	return

/obj/effect/map_effect/singularity_pull()
	return

/obj/effect/map_effect/singularity_act()
	return

/obj/effect/map_effect/interval
	var/interval_lower_bound = 5 SECONDS
	var/interval_upper_bound = 5 SECONDS

/obj/effect/map_effect/interval/Initialize()
	. = ..()
	START_PROCESSING(SSprocessing, src)

/obj/effect/map_effect/interval/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/effect/map_effect/interval/proc/trigger()
	return

/obj/effect/map_effect/interval/Process()
	if(world.time < next_attempt)
		return
	if(!always_run && !check_for_player_proximity(src, proximity_needed, ignore_ghosts, ignore_afk))
		next_attempt = world.time + retry_delay
	else
		next_attempt = world.time + rand(interval_lower_bound, interval_upper_bound)
		trigger()

/proc/check_for_player_proximity(atom/proximity_to, radius = 12, ignore_ghosts = FALSE, ignore_afk = TRUE)
	if(!proximity_to)
		return FALSE
	for(var/thing in GLOB.player_list)
		var/mob/M = thing
		if(ignore_ghosts && isghost(M))
			continue
		if(ignore_afk && M.client && M.client.is_afk(5 MINUTES))
			continue
		if(M.z == proximity_to.z && get_dist(M, proximity_to) <= radius)
			return TRUE
	return FALSE

/obj/effect/map_effect/interval/screen_shaker
	name = "screen shaker"
	interval_lower_bound = 1 SECOND
	interval_upper_bound = 2 SECONDS
	var/shake_radius = 7
	var/shake_duration = 2
	var/shake_strength = 1

/obj/effect/map_effect/interval/screen_shaker/trigger()
	for(var/A in GLOB.player_list)
		var/mob/M = A
		if(M.z == src.z && get_dist(src, M) <= shake_radius)
			shake_camera(M, shake_duration, shake_strength)
	..()

/obj/effect/map_effect/randomized_destruction
	name = "randomized destruction"
	abstract_type = /obj/effect/map_effect/randomized_destruction
	var/max_turf_amount
	var/list/possible_severities = list(
		"1" = 1,
		"2" = 1,
		"3" = 1,
	)
	var/static/list/ignored_atoms = typecacheof(list(
		/obj/effect,
		/obj/machinery/computer,
		/obj/machinery/hologram,
		/obj/machinery/atmospherics/unary/tank,
		/obj/machinery/atmospherics/unary,
		/obj/machinery/embedded_controller,
		/obj/machinery/airlock_sensor,
		/obj/machinery/access_button,
		/obj/machinery/shipsensors,
		/obj/structure/fuel_port,
	))

/obj/effect/map_effect/randomized_destruction/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return .
	if(mapload)
		addtimer(CALLBACK(src, PROC_REF(start_destruction)), 90 SECONDS)
		return .
	start_destruction()
	return .

/obj/effect/map_effect/randomized_destruction/proc/start_destruction()
	var/list/turf_pool = get_area_turfs(get_area(src))
	var/list/picked_turfs = list()
	for(var/i in 0 to round(rand(max_turf_amount / 2, max_turf_amount)))
		if(!length(turf_pool))
			break
		picked_turfs += pick_n_take(turf_pool)
	var/chosen_severity
	for(var/turf/T in picked_turfs)
		chosen_severity = text2num(pickweight(possible_severities))
		for(var/atom/thing in T.contents)
			if(!thing.simulated || is_type_in_list(thing, ignored_atoms))
				continue
			thing.ex_act(chosen_severity)
		T.ex_act(chosen_severity)
	qdel(src)

/obj/effect/map_effect/randomized_destruction/mild
	abstract_type = /obj/effect/map_effect/randomized_destruction/mild
	possible_severities = list(
		"1" = 0,
		"2" = 1,
		"3" = 3,
	)

/obj/effect/map_effect/randomized_destruction/mild/low_range
	name = "randomized destruction, mild impact low range"
	max_turf_amount = 20

/obj/effect/map_effect/randomized_destruction/mild/high_range
	name = "randomized destruction, mild impact high range"
	max_turf_amount = 60

/obj/effect/map_effect/randomized_destruction/severe
	abstract_type = /obj/effect/map_effect/randomized_destruction/severe
	possible_severities = list(
		"1" = 2,
		"2" = 9,
		"3" = 9,
	)

/obj/effect/map_effect/randomized_destruction/severe/low_range
	name = "randomized destruction, severe impact low range"
	max_turf_amount = 20

/obj/effect/map_effect/randomized_destruction/severe/high_range
	name = "randomized destruction, severe impact high range"
	max_turf_amount = 60

/obj/effect/map_effect/perma_light
	name = "permanent light"
	light_max_bright = 1
	light_inner_range = 1
	light_outer_range = 3
	light_color = "#FFFFFF"
	var/uses_starlight_color = FALSE

/obj/effect/map_effect/perma_light/Initialize(mapload, ...)
	if(uses_starlight_color)
		if(SSskybox && SSskybox.background_color)
			light_color = SSskybox.background_color
	return ..()

/obj/effect/map_effect/perma_light/brighter
	name = "permanent light (bright)"
	light_max_bright = 1
	light_inner_range = 2
	light_outer_range = 5
	light_color = "#FFFFFF"

/obj/effect/map_effect/perma_light/concentrated
	name = "permanent light (concentrated)"
	light_max_bright = 1
	light_inner_range = 1
	light_outer_range = 2

/obj/effect/map_effect/perma_light/concentrated/halogen
	name = "permanent light (concentrated halogen)"
	light_color = "#FFF4E0"

/obj/effect/map_effect/perma_light/starlight
	name = "permanent starlight"
	uses_starlight_color = TRUE

/obj/effect/map_effect/perma_light/starlight/wide
	name = "permanent starlight (wide)"
	light_outer_range = 5

/obj/effect/map_effect/interval/sound_emitter
	name = "sound emitter"
	var/list/sounds_to_play = list(null)
	var/sound_volume = 50
	var/sound_frequency_variance = TRUE
	var/sound_extra_range = 0
	var/sound_fallout = 0
	var/sound_global = FALSE
	var/sound_frequency = null
	var/sound_pressure_affected = TRUE
	var/sound_ignore_walls = TRUE

/obj/effect/map_effect/interval/sound_emitter/trigger()
	var/sound_to_play = length(sounds_to_play) ? pick(sounds_to_play) : null
	if(sound_to_play)
		playsound(
			src,
			sound_to_play,
			sound_volume,
			sound_frequency_variance,
			sound_extra_range,
			sound_fallout,
			sound_global,
			sound_frequency,
			0,
			sound_ignore_walls,
			!sound_pressure_affected
		)
	..()

/obj/effect/map_effect/interval/sound_emitter/punching
	sounds_to_play = list(SFX_PUNCH)
	interval_lower_bound = 5
	interval_upper_bound = 1 SECOND

/obj/effect/map_effect/interval/sound_emitter/explosions
	sounds_to_play = list(SFX_EXPLOSION)
	interval_lower_bound = 5 SECONDS
	interval_upper_bound = 10 SECONDS

/obj/effect/map_effect/interval/sound_emitter/explosions/distant
	sounds_to_play = list('sound/effects/explosionfar.ogg')

/obj/effect/map_effect/interval/sound_emitter/gunfight
	sounds_to_play = list(
		'sound/weapons/gun/pistol/shot.ogg',
		'sound/weapons/gun/revolver/shot.ogg',
		'sound/weapons/gun/smg/shot.ogg',
		'sound/weapons/gun/rifle/shot.ogg',
		'sound/weapons/gun/shotgun/shot.ogg',
		'sound/weapons/laser.ogg',
		'sound/weapons/laser2.ogg',
		'sound/weapons/laser3.ogg'
	)
	interval_lower_bound = 5
	interval_upper_bound = 2 SECONDS

/obj/effect/map_effect/interval/sound_emitter/gunfight/ballistic
	sounds_to_play = list(
		'sound/weapons/gun/pistol/shot.ogg',
		'sound/weapons/gun/revolver/shot.ogg',
		'sound/weapons/gun/smg/shot.ogg',
		'sound/weapons/gun/rifle/shot.ogg',
		'sound/weapons/gun/shotgun/shot.ogg'
	)

/obj/effect/map_effect/interval/sound_emitter/gunfight/energy
	sounds_to_play = list(
		'sound/weapons/laser.ogg',
		'sound/weapons/laser2.ogg',
		'sound/weapons/laser3.ogg'
	)

/obj/effect/map_effect/interval/sound_emitter/bikehorns
	sounds_to_play = list('sound/items/bikehorn.ogg')
	interval_lower_bound = 5
	interval_upper_bound = 1 SECOND

/obj/effect/map_effect/interval/effect_emitter
	var/datum/effect/effect/system/effect_system = null
	var/effect_system_type = null
	var/effect_amount = 10
	var/effect_cardinals_only = FALSE
	var/effect_forced_dir = null

/obj/effect/map_effect/interval/effect_emitter/Initialize()
	if(effect_system_type)
		effect_system = new effect_system_type()
		effect_system.attach(src)
		configure_effects()
	return ..()

/obj/effect/map_effect/interval/effect_emitter/Destroy()
	QDEL_NULL(effect_system)
	return ..()

/obj/effect/map_effect/interval/effect_emitter/proc/configure_effects()
	if(!effect_system)
		return
	if(istype(effect_system, /datum/effect/effect/system/smoke_spread))
		var/datum/effect/effect/system/smoke_spread/S = effect_system
		S.set_up(effect_amount, effect_cardinals_only, src.loc, effect_forced_dir)
	else if(istype(effect_system, /datum/effect/effect/system/spark_spread))
		var/datum/effect/effect/system/spark_spread/S = effect_system
		S.set_up(effect_amount, effect_cardinals_only, src.loc)
	else
		effect_system.set_up(effect_amount, effect_cardinals_only, src.loc)

/obj/effect/map_effect/interval/effect_emitter/trigger()
	if(effect_system)
		configure_effects()
		effect_system.start()
	..()

/obj/effect/map_effect/interval/effect_emitter/smoke
	name = "smoke emitter"
	effect_system_type = /datum/effect/effect/system/smoke_spread
	interval_lower_bound = 1 SECOND
	interval_upper_bound = 1 SECOND
	effect_amount = 2

/obj/effect/map_effect/interval/effect_emitter/smoke/bad
	name = "bad smoke emitter"
	effect_system_type = /datum/effect/effect/system/smoke_spread/bad

/obj/effect/map_effect/interval/effect_emitter/sparks
	name = "spark emitter"
	effect_system_type = /datum/effect/effect/system/spark_spread
	interval_lower_bound = 3 SECONDS
	interval_upper_bound = 7 SECONDS

/obj/effect/map_effect/interval/effect_emitter/sparks/frequent
	effect_amount = 4
	interval_lower_bound = 1
	interval_upper_bound = 3 SECONDS

