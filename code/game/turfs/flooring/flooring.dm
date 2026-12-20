// State values:
// [icon_base]: initial base icon_state without edges or corners.
// if has_base_range is set, append 0-has_base_range ie.
//   [icon_base][has_base_range]
// [icon_base]_broken: damaged overlay.
// if has_damage_range is set, append 0-damage_range for state ie.
//   [icon_base]_broken[has_damage_range]
// [icon_base]_edges: directional overlays for edges.
// [icon_base]_corners: directional overlays for non-edge corners.

/decl/flooring
	var/name
	var/desc
	var/icon
	var/icon_base
	var/color
	var/footstep_type = /decl/footsteps/blank

	var/has_base_range
	var/has_damage_range
	var/has_burn_range
	var/damage_temperature
	var/apply_thermal_conductivity
	var/apply_heat_capacity

	var/build_type      // Unbuildable if not set. Must be /obj/item/stack.
	var/build_cost = 1  // Stack units.
	var/build_time = 0  // BYOND ticks.

	var/descriptor = "tiles"
	var/flags
	var/remove_timer
	var/can_paint
	var/can_engrave = TRUE

	//How we smooth with other flooring
	var/decal_layer = DECAL_LAYER
	var/floor_smooth = SMOOTH_ALL
	var/list/flooring_whitelist = list() //Smooth with nothing except the contents of this list
	var/list/flooring_blacklist = list() //Smooth with everything except the contents of this list

	//How we smooth with walls
	var/wall_smooth = SMOOTH_ALL
	//There are no lists for walls at this time

	//How we smooth with space and openspace tiles
	var/space_smooth = SMOOTH_ALL
	//There are no lists for spaces

	var/height = 0

	/// TG-style smoothing.
	var/smooth_bitmask = FALSE

/decl/flooring/proc/on_remove()
	return

/decl/flooring/proc/bitmask_linked(turf/T)
	if(!T)
		return FALSE
	if(T.is_wall())
		return wall_smooth == SMOOTH_ALL
	if(T.is_open())
		return space_smooth == SMOOTH_ALL
	if(istype(T, /turf/simulated/floor))
		var/turf/simulated/floor/F = T
		return F.flooring && F.flooring.type == type
	return FALSE

/decl/flooring/proc/get_smooth_bitmask(turf/origin)
	var/mask = 0
	for(var/step_dir in GLOB.cardinal)
		if(bitmask_linked(get_step(origin, step_dir)))
			mask |= step_dir
	if((mask & (NORTH|EAST)) == (NORTH|EAST) && bitmask_linked(get_step(origin, NORTHEAST)))
		mask |= SMOOTH_BITMASK_NE
	if((mask & (SOUTH|EAST)) == (SOUTH|EAST) && bitmask_linked(get_step(origin, SOUTHEAST)))
		mask |= SMOOTH_BITMASK_SE
	if((mask & (SOUTH|WEST)) == (SOUTH|WEST) && bitmask_linked(get_step(origin, SOUTHWEST)))
		mask |= SMOOTH_BITMASK_SW
	if((mask & (NORTH|WEST)) == (NORTH|WEST) && bitmask_linked(get_step(origin, NORTHWEST)))
		mask |= SMOOTH_BITMASK_NW
	return mask

/decl/flooring/grass
	name = "grass"
	desc = "Do they smoke grass out in space, Bowie? Or do they smoke AstroTurf?"
	icon = 'icons/turf/flooring/grass.dmi'
	icon_base = "grass"
	has_base_range = 3
	damage_temperature = T0C+80
	flags = TURF_HAS_EDGES | TURF_HAS_CORNERS | TURF_REMOVE_SHOVEL
	build_type = /obj/item/stack/tile/grass
	can_engrave = FALSE
	floor_smooth = SMOOTH_NONE
	wall_smooth = SMOOTH_ALL
	space_smooth = SMOOTH_NONE
	decal_layer = ABOVE_WIRE_LAYER

/decl/flooring/dirt
	name = "dirt"
	desc = "Extra dirty."
	icon = 'icons/turf/flooring/grass.dmi'
	icon_base = "dirt"
	has_base_range = 3
	damage_temperature = T0C+80
	can_engrave = FALSE

/decl/flooring/asteroid
	name = "coarse sand"
	desc = "Gritty and unpleasant."
	icon = 'icons/turf/flooring/asteroid.dmi'
	icon_base = "asteroid"
	flags = TURF_HAS_EDGES | TURF_REMOVE_SHOVEL
	build_type = null
	can_engrave = FALSE

/decl/flooring/carpet
	name = "carpet"
	desc = "Comfy and fancy carpeting."
	icon = 'icons/turf/flooring/carpet.dmi'
	icon_base = "carpet"
	build_type = /obj/item/stack/tile/carpet
	damage_temperature = T0C+200
	flags = TURF_REMOVE_CROWBAR | TURF_CAN_BURN
	smooth_bitmask = TRUE
	can_engrave = FALSE
	footstep_type = /decl/footsteps/carpet
	floor_smooth = SMOOTH_NONE
	wall_smooth = SMOOTH_NONE
	space_smooth = SMOOTH_NONE

/decl/flooring/carpet/brown
	name = "brown carpet"
	icon = 'icons/turf/flooring/carpet_brown.dmi'
	icon_base = "carpet_brown"
	build_type = /obj/item/stack/tile/carpet/brown

/decl/flooring/carpet/blue
	name = "blue carpet"
	icon = 'icons/turf/flooring/carpet_blue.dmi'
	icon_base = "carpet_blue"
	build_type = /obj/item/stack/tile/carpet/blue

/decl/flooring/carpet/magenta
	name = "magenta carpet"
	icon = 'icons/turf/flooring/carpet_magenta.dmi'
	icon_base = "carpet_magenta"
	build_type = /obj/item/stack/tile/carpet/magenta

/decl/flooring/carpet/purple
	name = "purple carpet"
	icon = 'icons/turf/flooring/carpet_purple.dmi'
	icon_base = "carpet_purple"
	build_type = /obj/item/stack/tile/carpet/purple

/decl/flooring/carpet/orange
	name = "orange carpet"
	icon = 'icons/turf/flooring/carpet_purple.dmi'
	icon_base = "carpet_purple"
	build_type = /obj/item/stack/tile/carpet/orange

/decl/flooring/carpet/green
	name = "green carpet"
	icon = 'icons/turf/flooring/carpet_green.dmi'
	icon_base = "carpet_green"
	build_type = /obj/item/stack/tile/carpet/green

/decl/flooring/carpet/red
	name = "red carpet"
	icon = 'icons/turf/flooring/carpet_red.dmi'
	icon_base = "carpet_red"
	build_type = /obj/item/stack/tile/carpet/red

/decl/flooring/carpet/black
	name = "black carpet"
	icon = 'icons/turf/flooring/carpet_black.dmi'
	icon_base = "carpet_black"
	build_type = /obj/item/stack/tile/carpet/black

/decl/flooring/carpet/cyan
	name = "cyan carpet"
	icon = 'icons/turf/flooring/carpet_cyan.dmi'
	icon_base = "carpet_cyan"
	build_type = /obj/item/stack/tile/carpet/cyan

/decl/flooring/carpet/royalblack
	name = "royal black carpet"
	icon = 'icons/turf/flooring/carpet_royalblack.dmi'
	icon_base = "carpet_royalblack"
	build_type = /obj/item/stack/tile/carpet/royalblack

/decl/flooring/carpet/royalblue
	name = "royal blue carpet"
	icon = 'icons/turf/flooring/carpet_royalblue.dmi'
	icon_base = "carpet_royalblue"
	build_type = /obj/item/stack/tile/carpet/royalblue

/decl/flooring/carpet/grey
	name = "grey carpet"
	icon = 'icons/turf/flooring/carpet_grey.dmi'
	icon_base = "carpet_grey"
	build_type = /obj/item/stack/tile/carpet/grey

/decl/flooring/carpet/stellar
	name = "stellar carpet"
	icon = 'icons/turf/flooring/carpet_stellar.dmi'
	icon_base = "stellar_carpet"
	build_type = /obj/item/stack/tile/carpet/stellar

/decl/flooring/carpet/executive
	name = "executive carpet"
	icon = 'icons/turf/flooring/carpet_executive.dmi'
	icon_base = "executive_carpet"
	build_type = /obj/item/stack/tile/carpet/executive

/decl/flooring/carpet/bear
	name = "bear fur carpet"
	desc = "Bear fur stretched out into a carpet for you to walk on."
	icon = 'icons/turf/flooring/carpet_bear.dmi'
	icon_base = "carpet_bear"
	build_type = /obj/item/stack/tile/carpet/bear

/decl/flooring/carpet/polarbear
	name = "polar bear fur carpet"
	desc = "Polar bear fur stretched out into a carpet for you to walk on."
	icon = 'icons/turf/flooring/carpet_bearpolar.dmi'
	icon_base = "carpet_bearpolar"
	build_type = /obj/item/stack/tile/carpet/polarbear

/decl/flooring/carpet/carp
	name = "carp scales carpet"
	desc = "Carpet made with carp scales. A carp carpet. Carp carp carp."
	icon = 'icons/turf/flooring/carpet_carp.dmi'
	icon_base = "carpet_carp"
	build_type = /obj/item/stack/tile/carpet/carp

/decl/flooring/carpet/lizard
	name = "lizard scales carpet"
	desc = "Carpet made with lizard scales. Lizards were most likely harmed making this."
	icon = 'icons/turf/flooring/carpet_lizard.dmi'
	icon_base = "carpet_lizard"
	build_type = /obj/item/stack/tile/carpet/lizard

/decl/flooring/linoleum
	name = "linoleum"
	desc = "It's like the 2090's all over again."
	icon = 'icons/turf/flooring/linoleum.dmi'
	icon_base = "lino"
	can_paint = 1
	build_type = /obj/item/stack/tile/floor/linoleum
	flags = TURF_REMOVE_SCREWDRIVER
	footstep_type = /decl/footsteps/tiles

/decl/flooring/tiling
	name = "floor"
	desc = "A solid, heavy set of flooring plates."
	icon = 'icons/turf/flooring/tiles.dmi'
	icon_base = "floor"
	has_damage_range = 4
	damage_temperature = T0C+1400
	flags = TURF_REMOVE_CROWBAR | TURF_CAN_BREAK | TURF_CAN_BURN
	build_type = /obj/item/stack/tile/floor
	can_paint = 1
	footstep_type = /decl/footsteps/tiles

/decl/flooring/tiling/edge
	icon_base = "floor_edge"
	build_type = /obj/item/stack/tile/floor/edge

/decl/flooring/tiling/half
	icon_base = "floor_half"
	build_type = /obj/item/stack/tile/floor/half

/decl/flooring/tiling/corner
	icon_base = "floor_corner"
	build_type = /obj/item/stack/tile/floor/corner

/decl/flooring/tiling/large
	icon_base = "floor_large"
	build_type = /obj/item/stack/tile/floor/large

/decl/flooring/tiling/textured
	icon_base = "textured"
	build_type = /obj/item/stack/tile/floor/textured

/decl/flooring/tiling/textured_edge
	icon_base = "textured_edge"
	build_type = /obj/item/stack/tile/floor/textured_edge

/decl/flooring/tiling/textured_half
	icon_base = "textured_half"
	build_type = /obj/item/stack/tile/floor/textured_half

/decl/flooring/tiling/textured_corner
	icon_base = "textured_corner"
	build_type = /obj/item/stack/tile/floor/textured_corner

/decl/flooring/tiling/textured_large
	icon_base = "textured_large"
	build_type = /obj/item/stack/tile/floor/textured_large

/decl/flooring/tiling/small
	icon_base = "small"
	build_type = /obj/item/stack/tile/floor/small

/decl/flooring/tiling/diagonal
	icon_base = "diagonal"
	build_type = /obj/item/stack/tile/floor/diagonal

/decl/flooring/tiling/herringbone
	icon_base = "herringbone"
	build_type = /obj/item/stack/tile/floor/herringbone

/decl/flooring/tiling/dark
	icon_base = "darkfull"
	build_type = /obj/item/stack/tile/floor/dark

/decl/flooring/tiling/dark/smooth_edge
	icon_base = "dark_edge"
	build_type = /obj/item/stack/tile/floor/dark/smooth_edge

/decl/flooring/tiling/dark/smooth_half
	icon_base = "dark_half"
	build_type = /obj/item/stack/tile/floor/dark/smooth_half

/decl/flooring/tiling/dark/smooth_corner
	icon_base = "dark_corner"
	build_type = /obj/item/stack/tile/floor/dark/smooth_corner

/decl/flooring/tiling/dark/smooth_large
	icon_base = "dark_large"
	build_type = /obj/item/stack/tile/floor/dark/smooth_large

/decl/flooring/tiling/dark/side
	icon_base = "dark"
	build_type = /obj/item/stack/tile/floor/dark_side

/decl/flooring/tiling/dark/corner
	icon_base = "darkcorner"
	build_type = /obj/item/stack/tile/floor/dark_corner

/decl/flooring/tiling/checker
	icon_base = "checker"
	build_type = /obj/item/stack/tile/floor/checker

/decl/flooring/tiling/dark/textured
	icon_base = "textured_dark"
	build_type = /obj/item/stack/tile/floor/dark/textured

/decl/flooring/tiling/dark/textured_edge
	icon_base = "textured_dark_edge"
	build_type = /obj/item/stack/tile/floor/dark/textured_edge

/decl/flooring/tiling/dark/textured_half
	icon_base = "textured_dark_half"
	build_type = /obj/item/stack/tile/floor/dark/textured_half

/decl/flooring/tiling/dark/textured_corner
	icon_base = "textured_dark_corner"
	build_type = /obj/item/stack/tile/floor/dark/textured_corner

/decl/flooring/tiling/dark/textured_large
	icon_base = "textured_dark_large"
	build_type = /obj/item/stack/tile/floor/dark/textured_large

/decl/flooring/tiling/dark/small
	icon_base = "dark_small"
	build_type = /obj/item/stack/tile/floor/dark/small

/decl/flooring/tiling/dark/diagonal
	icon_base = "dark_diagonal"
	build_type = /obj/item/stack/tile/floor/dark/diagonal

/decl/flooring/tiling/dark/herringbone
	icon_base = "dark_herringbone"
	build_type = /obj/item/stack/tile/floor/dark/herringbone

/decl/flooring/tiling/white
	icon_base = "white"
	build_type = /obj/item/stack/tile/floor/white

/decl/flooring/tiling/white/smooth_edge
	icon_base = "white_edge"
	build_type = /obj/item/stack/tile/floor/white/smooth_edge

/decl/flooring/tiling/white/smooth_half
	icon_base = "white_half"
	build_type = /obj/item/stack/tile/floor/white/smooth_half

/decl/flooring/tiling/white/smooth_corner
	icon_base = "white_corner"
	build_type = /obj/item/stack/tile/floor/white/smooth_corner

/decl/flooring/tiling/white/smooth_large
	icon_base = "white_large"
	build_type = /obj/item/stack/tile/floor/white/smooth_large

/decl/flooring/tiling/white/side
	icon_base = "whitehall"
	build_type = /obj/item/stack/tile/floor/white_side

/decl/flooring/tiling/white/corner
	icon_base = "whitecorner"
	build_type = /obj/item/stack/tile/floor/white_corner

/decl/flooring/tiling/cafeteria
	icon_base = "cafeteria"
	build_type = /obj/item/stack/tile/floor/cafeteria

/decl/flooring/tiling/white/textured
	icon_base = "textured_white"
	build_type = /obj/item/stack/tile/floor/white/textured

/decl/flooring/tiling/white/textured_edge
	icon_base = "textured_white_edge"
	build_type = /obj/item/stack/tile/floor/white/textured_edge

/decl/flooring/tiling/white/textured_half
	icon_base = "textured_white_half"
	build_type = /obj/item/stack/tile/floor/white/textured_half

/decl/flooring/tiling/white/textured_corner
	icon_base = "textured_white_corner"
	build_type = /obj/item/stack/tile/floor/white/textured_corner

/decl/flooring/tiling/white/textured_large
	icon_base = "textured_white_large"
	build_type = /obj/item/stack/tile/floor/white/textured_large

/decl/flooring/tiling/white/small
	icon_base = "white_small"
	build_type = /obj/item/stack/tile/floor/white/small

/decl/flooring/tiling/white/diagonal
	icon_base = "white_diagonal"
	build_type = /obj/item/stack/tile/floor/white/diagonal

/decl/flooring/tiling/white/herringbone
	icon_base = "white_herringbone"
	build_type = /obj/item/stack/tile/floor/white/herringbone

/decl/flooring/tiling/smooth
	icon_base = "smooth"
	build_type = /obj/item/stack/tile/floor/smooth

/decl/flooring/tiling/smooth_edge
	icon_base = "smooth_edge"
	build_type = /obj/item/stack/tile/floor/smooth_edge

/decl/flooring/tiling/smooth_half
	icon_base = "smooth_half"
	build_type = /obj/item/stack/tile/floor/smooth_half

/decl/flooring/tiling/smooth_corner
	icon_base = "smooth_corner"
	build_type = /obj/item/stack/tile/floor/smooth_corner

/decl/flooring/tiling/smooth_large
	icon_base = "smooth_large"
	build_type = /obj/item/stack/tile/floor/smooth_large

/decl/flooring/tiling/terracotta
	icon_base = "terracotta"
	build_type = /obj/item/stack/tile/floor/terracotta

/decl/flooring/tiling/terracotta/small
	icon_base = "terracotta_small"
	build_type = /obj/item/stack/tile/floor/terracotta/small

/decl/flooring/tiling/terracotta/diagonal
	icon_base = "terracotta_diagonal"
	build_type = /obj/item/stack/tile/floor/terracotta/diagonal

/decl/flooring/tiling/terracotta/herringbone
	icon_base = "terracotta_herringbone"
	build_type = /obj/item/stack/tile/floor/terracotta/herringbone

/decl/flooring/tiling/kitchen
	icon_base = "kitchen"
	build_type = /obj/item/stack/tile/floor/kitchen

/decl/flooring/tiling/kitchen/small
	icon_base = "kitchen_small"
	build_type = /obj/item/stack/tile/floor/kitchen/small

/decl/flooring/tiling/kitchen/diagonal
	icon_base = "kitchen_diagonal"
	build_type = /obj/item/stack/tile/floor/kitchen/diagonal

/decl/flooring/tiling/kitchen/herringbone
	icon_base = "kitchen_herringbone"
	build_type = /obj/item/stack/tile/floor/kitchen/herringbone

/decl/flooring/tiling/showroomfloor
	icon_base = "showroomfloor"
	build_type = /obj/item/stack/tile/floor/showroomfloor

/decl/flooring/tiling/freezer
	icon_base = "freezer"
	build_type = /obj/item/stack/tile/floor/freezer

/decl/flooring/tiling/freezer/edge
	icon_base = "freezer_edge"
	build_type = /obj/item/stack/tile/floor/freezer/edge

/decl/flooring/tiling/freezer/half
	icon_base = "freezer_half"
	build_type = /obj/item/stack/tile/floor/freezer/half

/decl/flooring/tiling/freezer/corner
	icon_base = "freezer_corner"
	build_type = /obj/item/stack/tile/floor/freezer/corner

/decl/flooring/tiling/freezer/large
	icon_base = "freezer_large"
	build_type = /obj/item/stack/tile/floor/freezer/large

/decl/flooring/tiling/linoleum
	icon = 'icons/turf/flooring/linoleum.dmi'
	icon_base = "lino"
	build_type = /obj/item/stack/tile/floor/linoleum

/decl/flooring/tiling/new_tile
	icon_base = "tile_full"
	color = null
	build_type = null

/decl/flooring/tiling/new_tile/cargo_one
	icon_base = "cargo_one_full"
	build_type = null

/decl/flooring/tiling/new_tile/kafel
	icon_base = "kafel_full"
	build_type = null

/decl/flooring/tiling/stone
	icon_base = "stone_floor"
	build_type = /obj/item/stack/tile/stone

/decl/flooring/wood
	name = "wooden floor"
	desc = "Polished wood planks."
	icon = 'icons/turf/flooring/wood.dmi'
	icon_base = "wood"
	has_damage_range = 6
	damage_temperature = T0C+200
	descriptor = "planks"
	build_type = /obj/item/stack/tile/wood
	flags = TURF_CAN_BREAK | TURF_IS_FRAGILE | TURF_REMOVE_SCREWDRIVER
	footstep_type = /decl/footsteps/wood
	color = WOOD_COLOR_GENERIC

/decl/flooring/wood/mahogany
	color = WOOD_COLOR_RICH
	build_type = /obj/item/stack/tile/wood/mahogany

/decl/flooring/wood/maple
	color = WOOD_COLOR_PALE
	build_type = /obj/item/stack/tile/wood/maple

/decl/flooring/wood/ebony
	color = WOOD_COLOR_BLACK
	build_type = /obj/item/stack/tile/wood/ebony

/decl/flooring/wood/walnut
	color = WOOD_COLOR_CHOCOLATE
	build_type = /obj/item/stack/tile/wood/walnut

/decl/flooring/wood/bamboo
	color = WOOD_COLOR_PALE2
	build_type = /obj/item/stack/tile/wood/bamboo

/decl/flooring/wood/yew
	color = WOOD_COLOR_YELLOW
	build_type = /obj/item/stack/tile/wood/yew

/decl/flooring/wood/parquet
	icon_base = "wood_parquet"
	build_type = /obj/item/stack/tile/wood/parquet

/decl/flooring/wood/parquet/mahogany
	color = WOOD_COLOR_RICH
	build_type = /obj/item/stack/tile/wood/parquet/mahogany

/decl/flooring/wood/parquet/maple
	color = WOOD_COLOR_PALE
	build_type = /obj/item/stack/tile/wood/parquet/maple

/decl/flooring/wood/parquet/ebony
	color = WOOD_COLOR_BLACK
	build_type = /obj/item/stack/tile/wood/parquet/ebony

/decl/flooring/wood/parquet/walnut
	color = WOOD_COLOR_CHOCOLATE
	build_type = /obj/item/stack/tile/wood/parquet/walnut

/decl/flooring/wood/parquet/bamboo
	color = WOOD_COLOR_PALE2
	build_type = /obj/item/stack/tile/wood/parquet/bamboo

/decl/flooring/wood/parquet/yew
	color = WOOD_COLOR_YELLOW
	build_type = /obj/item/stack/tile/wood/parquet/yew

/decl/flooring/wood/tile
	icon_base = "wood_tile"
	build_type = /obj/item/stack/tile/wood/tile

/decl/flooring/wood/tile/mahogany
	color = WOOD_COLOR_RICH
	build_type = /obj/item/stack/tile/wood/tile/mahogany

/decl/flooring/wood/tile/maple
	color = WOOD_COLOR_PALE
	build_type = /obj/item/stack/tile/wood/tile/maple

/decl/flooring/wood/tile/ebony
	color = WOOD_COLOR_BLACK
	build_type = /obj/item/stack/tile/wood/tile/ebony

/decl/flooring/wood/tile/walnut
	color = WOOD_COLOR_CHOCOLATE
	build_type = /obj/item/stack/tile/wood/tile/walnut

/decl/flooring/wood/tile/bamboo
	color = WOOD_COLOR_PALE2
	build_type = /obj/item/stack/tile/wood/tile/bamboo

/decl/flooring/wood/tile/yew
	color = WOOD_COLOR_YELLOW
	build_type = /obj/item/stack/tile/wood/tile/yew

/decl/flooring/wood/large
	icon_base = "wood_large"
	build_type = /obj/item/stack/tile/wood/large

/decl/flooring/wood/large/mahogany
	color = WOOD_COLOR_RICH
	build_type = /obj/item/stack/tile/wood/large/mahogany

/decl/flooring/wood/large/maple
	color = WOOD_COLOR_PALE
	build_type = /obj/item/stack/tile/wood/large/maple

/decl/flooring/wood/large/ebony
	color = WOOD_COLOR_BLACK
	build_type = /obj/item/stack/tile/wood/large/ebony

/decl/flooring/wood/large/walnut
	color = WOOD_COLOR_CHOCOLATE
	build_type = /obj/item/stack/tile/wood/large/walnut

/decl/flooring/wood/large/bamboo
	color = WOOD_COLOR_PALE2
	build_type = /obj/item/stack/tile/wood/large/bamboo

/decl/flooring/wood/large/yew
	color = WOOD_COLOR_YELLOW
	build_type = /obj/item/stack/tile/wood/large/yew

/decl/flooring/reinforced
	name = "reinforced floor"
	desc = "Heavily reinforced with steel plating."
	icon = 'icons/turf/flooring/tiles.dmi'
	icon_base = "reinforced"
	flags = TURF_REMOVE_WRENCH | TURF_ACID_IMMUNE
	build_type = /obj/item/stack/material/steel
	build_cost = 1
	build_time = 30
	apply_thermal_conductivity = 0.025
	apply_heat_capacity = 325000
	can_paint = 1
	footstep_type = /decl/footsteps/plating

/decl/flooring/reinforced/circuit
	name = "processing strata"
	icon = 'icons/turf/flooring/circuit.dmi'
	icon_base = "bcircuit"
	build_type = null
	flags = TURF_ACID_IMMUNE | TURF_CAN_BREAK | TURF_REMOVE_WRENCH
	can_paint = 1
	can_engrave = FALSE

/decl/flooring/reinforced/circuit/green
	icon_base = "gcircuit"

/decl/flooring/reinforced/circuit/red
	icon_base = "rcircuit"
	flags = TURF_ACID_IMMUNE
	can_paint = 0

/decl/flooring/reinforced/cult
	name = "engraved floor"
	desc = "Unsettling whispers waver from the surface..."
	icon = 'icons/turf/flooring/cult.dmi'
	icon_base = "cult"
	build_type = null
	has_damage_range = 6
	flags = TURF_ACID_IMMUNE | TURF_CAN_BREAK | TURF_REMOVE_WRENCH
	can_paint = null

/decl/flooring/reinforced/cult/on_remove()
	GLOB.cult.remove_cultiness(CULTINESS_PER_TURF)

/decl/flooring/reinforced/shuttle
	name = "floor"
	icon = 'icons/turf/shuttle.dmi'
	build_type = null
	flags = TURF_ACID_IMMUNE | TURF_CAN_BREAK | TURF_REMOVE_CROWBAR
	can_paint = 1
	can_engrave = FALSE

/decl/flooring/reinforced/shuttle/blue
	icon_base = "floor"

/decl/flooring/reinforced/shuttle/yellow
	icon_base = "floor2"

/decl/flooring/reinforced/shuttle/white
	icon_base = "floor3"

/decl/flooring/reinforced/shuttle/red
	icon_base = "floor4"

/decl/flooring/reinforced/shuttle/purple
	icon_base = "floor5"

/decl/flooring/reinforced/shuttle/darkred
	icon_base = "floor6"

/decl/flooring/reinforced/shuttle/black
	icon_base = "floor7"

/decl/flooring/reinforced/shuttle/skrell
	icon = 'icons/turf/skrellturf.dmi'
	icon_base = "skrellblack"

/decl/flooring/reinforced/shuttle/skrell/white
	icon_base = "skrellwhite"

/decl/flooring/reinforced/shuttle/skrell/red
	icon_base = "skrellred"

/decl/flooring/reinforced/shuttle/skrell/blue
	icon_base = "skrellblue"

/decl/flooring/reinforced/shuttle/skrell/orange
	icon_base = "skrellorange"

/decl/flooring/reinforced/shuttle/skrell/green
	icon_base = "skrellgreen"

/decl/flooring/crystal
	name = "crystal floor"
	icon = 'icons/turf/flooring/crystal.dmi'
	build_type = null
	flags = TURF_ACID_IMMUNE | TURF_CAN_BREAK | TURF_REMOVE_CROWBAR
	color = "#00ffe1"

/decl/flooring/flesh
	name = "flesh"
	icon = 'icons/turf/flooring/flesh.dmi'
	icon_base = "flesh"
	descriptor = "flesh"
	has_base_range = 3
	damage_temperature = T0C + 100
	build_type = null
	flags = TURF_ACID_IMMUNE | TURF_REMOVE_CROWBAR
	remove_timer = 60
	can_engrave = FALSE

/decl/flooring/flesh/infested
	name = "pulsating flesh"
	desc = "Disgusting flooring made out of flesh, bone, eyes, and various other human bits and pieces."
	color = "#94404e"

/decl/flooring/pool
	name = "pool floor"
	desc = "Sunken flooring designed to hold liquids."
	icon = 'icons/turf/flooring/pool.dmi'
	icon_base = "pool"
	build_type = /obj/item/stack/tile/pool
	flags = TURF_HAS_CORNERS | TURF_HAS_INNER_CORNERS | TURF_REMOVE_CROWBAR
	footstep_type = /decl/footsteps/tiles
	floor_smooth = SMOOTH_NONE
	wall_smooth = SMOOTH_NONE
	space_smooth = SMOOTH_NONE
	height = -FLUID_OVER_MOB_HEAD * 2
