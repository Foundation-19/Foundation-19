/obj/effect/zone_divider
	name = "zone divider"
	icon = 'icons/mob/screen1.dmi'
	icon_state = "x3"
	invisibility = INVISIBILITY_MAXIMUM
	anchored = TRUE
	density = FALSE
	opacity = FALSE
	atmos_canpass = CANPASS_PROC

/obj/effect/zone_divider/Initialize()
	. = ..()
	var/turf/T = get_turf(src)
	if(T && SSair)
		SSair.mark_for_update(T)
		for(var/d in GLOB.cardinalz)
			var/turf/O = get_step(T, d)
			if(O)
				SSair.mark_for_update(O)

/obj/effect/zone_divider/c_airblock(turf/other)
	return ZONE_BLOCKED
