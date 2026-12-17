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

#if defined(SIMPLE_MAPHELPERS)
/turf/simulated/wall/r_wall
	icon = 'icons/effects/simplified_wall_helpers.dmi'
	icon_state = "r_generic"
#endif
