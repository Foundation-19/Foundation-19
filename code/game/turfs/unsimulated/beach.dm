/turf/unsimulated/beach
	name = "Beach"
	icon = 'icons/misc/beach.dmi'

/turf/unsimulated/beach/is_floor()
	return TRUE

/turf/unsimulated/beach/sand
	name = "Sand"
	icon_state = "sand"

/turf/unsimulated/beach/coastline
	name = "Coastline"
	icon = 'icons/misc/beach2.dmi'
	icon_state = "sandwater"

/turf/unsimulated/beach/water
	name = "Water"
	icon_state = "water"
	turf_flags = TURF_DISALLOW_BLOB | TURF_IS_WET
	var/datum/fishing_water/fishing
	var/fishing_is_pool = FALSE

/turf/unsimulated/beach/water/New()
	..()
	add_overlay(image("icon"='icons/misc/beach.dmi',"icon_state"="water2","layer"=MOB_LAYER+0.1))

/turf/unsimulated/beach/water/attackby(obj/item/P, mob/user, params)
	if(istype(P, /obj/item/material/fishing_rod))
		if(!fishing)
			fishing = new /datum/fishing_water(fishing_is_pool)
		return fishing.cast(src, P, user)
	return ..()

/turf/unsimulated/beach/water/ex_act(severity)
	if(fishing)
		fishing.ex_act(severity, src)
	return ..()
