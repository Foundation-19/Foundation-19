//Commonly used
/turf/simulated/wall/r_wall
	icon = 'icons/turf/walls/solid_wall_reinforced.dmi'
	explosion_block = 4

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

/turf/simulated/wall/titanium
	explosion_block = 2

/turf/simulated/wall/titanium/Initialize(mapload)
	. = ..(mapload, MATERIAL_TITANIUM)

/turf/simulated/wall/r_titanium/Initialize(mapload)
	. = ..(mapload, MATERIAL_TITANIUM, MATERIAL_TITANIUM)

/turf/simulated/wall/ocp_wall
	explosion_block = 2

/turf/simulated/wall/ocp_wall/Initialize(mapload)
	. = ..(mapload, MATERIAL_OSMIUM_CARBIDE_PLASTEEL, MATERIAL_OSMIUM_CARBIDE_PLASTEEL)

//Material walls

/turf/simulated/wall/r_wall/rglass_wall/Initialize(mapload)
	. = ..(mapload, MATERIAL_GLASS, MATERIAL_STEEL)

/turf/simulated/wall/r_wall/indestructible/Initialize(mapload)
	. = ..()
	color = manual_wall_color

/turf/simulated/wall/indestructible/Initialize(mapload, materialtype, rmaterialtype)
	. = ..(mapload, MATERIAL_STEEL)
	set_max_health(INFINITY)

/turf/simulated/wall/wood

/turf/simulated/wall/wood/Initialize(mapload)
	. = ..(mapload, MATERIAL_WOOD)

/turf/simulated/wall/mahogany

/turf/simulated/wall/mahogany/Initialize(mapload)
	. = ..(mapload, MATERIAL_MAHOGANY)

/turf/simulated/wall/maple

/turf/simulated/wall/maple/Initialize(mapload)
	. = ..(mapload, MATERIAL_MAPLE)

/turf/simulated/wall/ebony

/turf/simulated/wall/ebony/Initialize(mapload)
	. = ..(mapload, MATERIAL_EBONY)

/turf/simulated/wall/walnut

/turf/simulated/wall/walnut/Initialize(mapload)
	. = ..(mapload, MATERIAL_WALNUT)

/turf/simulated/wall/ironphoron/Initialize(mapload)
	. = ..(mapload, MATERIAL_IRON,MATERIAL_PHORON)

/turf/simulated/wall/indestructible/handle_death_change(new_death_state)
	return

/turf/simulated/wall/indestructible/dismantle_wall(devastated, explode, no_product)
	return

/turf/simulated/wall/growth/Initialize(mapload)
	. = ..(mapload, MATERIAL_GROWTH)

/turf/simulated/wall/concrete/Initialize(mapload)
	. = ..(mapload, MATERIAL_CONCRETE)

//Alien metal walls
/turf/simulated/wall/alium
	floor_type = /turf/simulated/floor/fixed/alium

/turf/simulated/wall/alium/Initialize(mapload)
	. = ..(mapload, MATERIAL_ALIENALLOY)

//Cult wall
/turf/simulated/wall/cult

/turf/simulated/wall/cult/Initialize(mapload, reinforce = 0)
	. = ..(mapload, MATERIAL_CULT, reinforce ? MATERIAL_REINFORCED_CULT : null)

/turf/simulated/wall/cult/reinf/Initialize(mapload)
	. = ..(mapload, TRUE)

/turf/simulated/wall/cult/dismantle_wall()
	GLOB.cult.remove_cultiness(CULTINESS_PER_TURF)
	..()

