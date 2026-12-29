//Commonly used
/turf/simulated/wall/r_wall
	name = "reinforced wall"
	desc = "A huge chunk of reinforced metal used to separate rooms."
	icon = 'icons/turf/walls/solid_wall_reinforced.dmi'
	icon_state = "wall-0"
	opacity = TRUE
	density = TRUE
	hardness = 10
	explosion_block = 6
	var/wall_plating_material = MATERIAL_PLASTEEL
	var/wall_reinforcement_material = MATERIAL_IRON

/turf/simulated/wall/r_wall/Initialize(mapload)
	. = ..(mapload, wall_plating_material, wall_reinforcement_material)
	SetName(initial(name))
	desc = initial(desc)

/turf/simulated/wall/r_wall/syndicate
	name = "hull"
	desc = "The armored hull of an ominous looking ship."
	icon = 'icons/turf/walls/metal_wall.dmi'
	explosion_block = 20
	color = "#3a313a"
	wall_plating_material = MATERIAL_OSMIUM_CARBIDE_PLASTEEL
	wall_reinforcement_material = MATERIAL_IRON
	rcd_deconstructible = FALSE

/turf/simulated/wall/r_wall/syndicate/Initialize(mapload)
	. = ..()
	icon = 'icons/turf/walls/metal_wall.dmi'
	update_icon()

/turf/simulated/wall/r_wall/syndicate/nodiagonal

/turf/simulated/wall/r_wall/syndicate/nosmooth

/turf/simulated/wall/r_wall/syndicate/overspace

/turf/simulated/wall/r_wall/indestructible
	name = "reinforced wall"
	desc = "An extremely durable wall that cannot be damaged or dismantled."
	wall_plating_material = MATERIAL_PLASTEEL
	manual_wall_color = "#57575c"

/turf/simulated/wall/r_wall/indestructible/Initialize(mapload)
	. = ..()
	color = manual_wall_color

/turf/simulated/wall/indestructible/Initialize(mapload, materialtype, rmaterialtype)
	. = ..(mapload, MATERIAL_STEEL)
	set_max_health(INFINITY)

/turf/simulated/wall/indestructible/can_damage_health(damage, damage_type)
	SHOULD_CALL_PARENT(FALSE)
	return FALSE

/turf/simulated/wall/indestructible/burn(temperature)
	return

/turf/simulated/wall/indestructible/can_melt()
	return FALSE

/turf/simulated/wall/indestructible/melt()
	return

/turf/simulated/wall/indestructible/thermitemelt(mob/user)
	return

/turf/simulated/wall/indestructible/handle_death_change(new_death_state)
	return

/turf/simulated/wall/indestructible/dismantle_wall(devastated, explode, no_product)
	return

/turf/simulated/wall/indestructible/ChangeTurf(newtype)
	if(newtype != type)
		return
	return ..()

/turf/simulated/wall/r_wall/indestructible/central
	manual_wall_color = "#57575c"
	stripe_color = "#486091"

/turf/simulated/wall/r_wall/indestructible/train
	name = "train hull"
	desc = "The heavily armored hull of a industrial civilian train with SCP Foundation emblems and branding."
	manual_wall_color = "#313133"
	color = "#313133"
	stripe_color = "#48914e"

#if defined(SIMPLE_MAPHELPERS)
/turf/simulated/wall/r_wall
	icon = 'icons/effects/simplified_wall_helpers.dmi'
	icon_state = "r_generic"
#endif
