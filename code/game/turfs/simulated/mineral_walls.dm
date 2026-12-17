/turf/simulated/wall/mineral
	name = "mineral wall"
	desc = "This shouldn't exist"
	var/wall_material = DEFAULT_WALL_MATERIAL

/turf/simulated/wall/mineral/Initialize(mapload)
	. = ..(mapload, wall_material)
	SetName(initial(name))
	desc = initial(desc)

/turf/simulated/wall/mineral/gold
	name = "gold wall"
	desc = "A wall with gold plating. Swag!"
	wall_material = MATERIAL_GOLD
	explosion_block = 0
	color = "#dbdd4c"

/turf/simulated/wall/mineral/silver
	name = "silver wall"
	desc = "A wall with silver plating. Shiny!"
	wall_material = MATERIAL_SILVER
	color = "#e3f1f8"

/turf/simulated/wall/mineral/diamond
	name = "diamond wall"
	desc = "A wall with diamond plating. You monster."
	wall_material = MATERIAL_DIAMOND
	slicing_duration = 200
	explosion_block = 3
	color = "#71c8f7"

/turf/simulated/wall/mineral/sandstone
	name = "sandstone wall"
	desc = "A wall with sandstone plating. Rough."
	wall_material = MATERIAL_SANDSTONE
	icon = 'icons/turf/walls/stone_wall.dmi'
	explosion_block = 0
	color = "#B77D31"

/turf/simulated/wall/mineral/uranium
	name = "uranium wall"
	desc = "A wall with uranium plating. This is probably a bad idea."
	wall_material = MATERIAL_URANIUM
	color = "#30f71a"

/turf/simulated/wall/mineral/plasma
	name = "plasma wall"
	desc = "A wall with plasma plating. This is definitely a bad idea."
	wall_material = MATERIAL_PHORON
	color = "#e37108"

/turf/simulated/wall/mineral/wood
	name = "wooden wall"
	desc = "A wall with wooden plating. Stiff."
	wall_material = MATERIAL_WOOD
	icon = 'icons/turf/walls/wood_wall.dmi'
	explosion_block = 0
	color = "#5D341F"

/turf/simulated/wall/mineral/wood/attackby(obj/item/W, mob/user)
	if(is_sharp(W) && W.force)
		var/duration = (48 / W.force) * 2
		if(isHatchet(W) || istype(W, /obj/item/material/twohanded/fireaxe))
			duration /= 4
		if(do_after(user, duration * 10, src))
			dismantle_wall(FALSE, FALSE)
			return
	return ..()

/turf/simulated/wall/mineral/wood/nonmetal
	desc = "A solidly wooden wall. It's a bit weaker than a wall made with metal."

/turf/simulated/wall/mineral/iron
	name = "rough iron wall"
	desc = "A wall with rough iron plating."
	wall_material = MATERIAL_IRON
	icon = 'icons/turf/walls/stone_wall.dmi'
	color = "#57575c"

/turf/simulated/wall/mineral/iron/Initialize(mapload)
	. = ..()
	icon = 'icons/turf/walls/stone_wall.dmi'
	update_icon()

/turf/simulated/wall/mineral/abductor
	name = "alien wall"
	desc = "A wall with alien alloy plating."
	wall_material = MATERIAL_ALIENALLOY
	explosion_block = 3
	color = "#6041aa"

/turf/simulated/wall/mineral/titanium
	name = "wall"
	desc = "A light-weight titanium wall used in shuttles."
	wall_material = MATERIAL_TITANIUM
	explosion_block = 3
	color = "#b3c0c7"

/turf/simulated/wall/mineral/titanium/survival
	name = "pod wall"
	desc = "An easily-compressable wall used for temporary shelter."
	color = "#242424"
	paint_color = "#242424"
	stripe_color = "#824621"

/turf/simulated/wall/mineral/cult
	name = "runed metal wall"
	desc = "A cold metal wall engraved with indecipherable symbols. Studying them causes your head to pound."
	icon = 'icons/turf/walls/cult_wall.dmi'
	wall_material = MATERIAL_CULT
	color = "#3C3434"
