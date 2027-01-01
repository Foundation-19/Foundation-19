/obj/effect/mapping_helpers
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = ""
	var/late = FALSE

/obj/effect/mapping_helpers/Initialize(mapload)
	. = ..()
	return late ? INITIALIZE_HINT_LATELOAD : INITIALIZE_HINT_QDEL

/obj/effect/mapping_helpers/broken_floor
	name = "broken floor"
	icon = 'icons/turf/damage.dmi'
	icon_state = "damaged1"
	late = TRUE

/obj/effect/mapping_helpers/broken_floor/LateInitialize()
	var/turf/simulated/floor/floor = get_turf(src)
	if(!floor)
		log_error("[src] at [AREACOORD(src)] failed to find a simulated floor.")
		qdel(src)
		return
	floor.break_tile()
	qdel(src)

/obj/effect/mapping_helpers/burnt_floor
	name = "burnt floor"
	icon = 'icons/turf/damage.dmi'
	icon_state = "floorscorched1"
	late = TRUE

/obj/effect/mapping_helpers/burnt_floor/LateInitialize()
	var/turf/simulated/floor/floor = get_turf(src)
	if(!floor)
		log_error("[src] at [AREACOORD(src)] failed to find a simulated floor.")
		qdel(src)
		return
	floor.burn_tile()
	qdel(src)

/obj/effect/mapping_helpers/damaged_window
	name = "randomly damaged window helper"
	icon = 'icons/obj/window.dmi'
	icon_state = "window"
	color = "#ff6666"
	late = TRUE

/obj/effect/mapping_helpers/damaged_window/LateInitialize()
	var/obj/structure/window/window = locate(/obj/structure/window) in loc
	if(!window)
		log_error("[src] at [AREACOORD(src)] failed to find a window.")
		qdel(src)
		return

	var/max_health = window.get_max_health()
	var/max_damage = min(round(max_health * 0.5), window.get_current_health() - 1)
	if(max_damage < 1)
		log_error("[src] at [AREACOORD(src)] found a window too damaged to safely damage further.")
		qdel(src)
		return

	var/min_damage = min(round(max_health * 0.25), max_damage)
	window.damage_health(rand(min_damage, max_damage), BRUTE)
	qdel(src)
