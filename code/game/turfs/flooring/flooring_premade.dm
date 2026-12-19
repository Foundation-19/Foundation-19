// simulated/floor is currently plating by default, but there really should be an explicit plating type.
/turf/simulated/floor/plating
	name = "plating"
	icon = 'icons/turf/flooring/plating.dmi'
	icon_state = "plating"
	layer = PLATING_LAYER

/turf/simulated/floor/bluegrid
	name = "mainframe floor"
	icon = 'icons/turf/flooring/circuit.dmi'
	icon_state = "bcircuit"
	initial_flooring = /decl/flooring/reinforced/circuit
	light_outer_range = 2
	light_max_bright = 1
	light_color = COLOR_BLUE

/turf/simulated/floor/bluegrid/airless
	initial_gas = null

/turf/simulated/floor/greengrid
	name = "mainframe floor"
	icon = 'icons/turf/flooring/circuit.dmi'
	icon_state = "gcircuit"
	initial_flooring = /decl/flooring/reinforced/circuit/green
	light_outer_range = 2
	light_max_bright = 1
	light_color = COLOR_GREEN

/turf/simulated/floor/blackgrid
	name = "mainframe floor"
	icon = 'icons/turf/flooring/circuit.dmi'
	icon_state = "rcircuit"
	initial_flooring = /decl/flooring/reinforced/circuit/red
	light_outer_range = 2
	light_max_bright = 1
	light_color = COLOR_RED

/turf/simulated/floor/greengrid/airless
	initial_gas = null

/turf/simulated/floor/wood
	name = "wooden floor"
	icon = 'icons/turf/flooring/wood.dmi'
	icon_state = "wood"
	color = WOOD_COLOR_GENERIC
	initial_flooring = /decl/flooring/wood

/turf/simulated/floor/wood/mahogany
	color = WOOD_COLOR_RICH
	initial_flooring = /decl/flooring/wood/mahogany

/turf/simulated/floor/wood/maple
	color = WOOD_COLOR_PALE
	initial_flooring = /decl/flooring/wood/maple

/turf/simulated/floor/wood/ebony
	color = WOOD_COLOR_BLACK
	initial_flooring = /decl/flooring/wood/ebony

/turf/simulated/floor/wood/walnut
	color = WOOD_COLOR_CHOCOLATE
	initial_flooring = /decl/flooring/wood/walnut

/turf/simulated/floor/wood/bamboo
	color = WOOD_COLOR_PALE2
	initial_flooring = /decl/flooring/wood/bamboo

/turf/simulated/floor/wood/yew
	color = WOOD_COLOR_YELLOW
	initial_flooring = /decl/flooring/wood/yew

/turf/simulated/floor/wood/parquet
	icon_state = "wood_parquet"
	color = WOOD_COLOR_GENERIC
	initial_flooring = /decl/flooring/wood/parquet

/turf/simulated/floor/wood/parquet/mahogany
	color = WOOD_COLOR_RICH
	initial_flooring = /decl/flooring/wood/parquet/mahogany

/turf/simulated/floor/wood/parquet/maple
	color = WOOD_COLOR_PALE
	initial_flooring = /decl/flooring/wood/parquet/maple

/turf/simulated/floor/wood/parquet/ebony
	color = WOOD_COLOR_BLACK
	initial_flooring = /decl/flooring/wood/parquet/ebony

/turf/simulated/floor/wood/parquet/walnut
	color = WOOD_COLOR_CHOCOLATE
	initial_flooring = /decl/flooring/wood/parquet/walnut

/turf/simulated/floor/wood/parquet/bamboo
	color = WOOD_COLOR_PALE2
	initial_flooring = /decl/flooring/wood/parquet/bamboo

/turf/simulated/floor/wood/parquet/yew
	color = WOOD_COLOR_YELLOW
	initial_flooring = /decl/flooring/wood/parquet/yew

/turf/simulated/floor/wood/tile
	icon_state = "wood_tile"
	color = WOOD_COLOR_GENERIC
	initial_flooring = /decl/flooring/wood/tile

/turf/simulated/floor/wood/tile/mahogany
	color = WOOD_COLOR_RICH
	initial_flooring = /decl/flooring/wood/tile/mahogany

/turf/simulated/floor/wood/tile/maple
	color = WOOD_COLOR_PALE
	initial_flooring = /decl/flooring/wood/tile/maple

/turf/simulated/floor/wood/tile/ebony
	color = WOOD_COLOR_BLACK
	initial_flooring = /decl/flooring/wood/tile/ebony

/turf/simulated/floor/wood/tile/walnut
	color = WOOD_COLOR_CHOCOLATE
	initial_flooring = /decl/flooring/wood/tile/walnut

/turf/simulated/floor/wood/tile/bamboo
	color = WOOD_COLOR_PALE2
	initial_flooring = /decl/flooring/wood/tile/bamboo

/turf/simulated/floor/wood/tile/yew
	color = WOOD_COLOR_YELLOW
	initial_flooring = /decl/flooring/wood/tile/yew

/turf/simulated/floor/wood/large
	icon_state = "wood_large"
	color = WOOD_COLOR_GENERIC
	initial_flooring = /decl/flooring/wood/large

/turf/simulated/floor/wood/large/mahogany
	color = WOOD_COLOR_RICH
	initial_flooring = /decl/flooring/wood/large/mahogany

/turf/simulated/floor/wood/large/maple
	color = WOOD_COLOR_PALE
	initial_flooring = /decl/flooring/wood/large/maple

/turf/simulated/floor/wood/large/ebony
	color = WOOD_COLOR_BLACK
	initial_flooring = /decl/flooring/wood/large/ebony

/turf/simulated/floor/wood/large/walnut
	color = WOOD_COLOR_CHOCOLATE
	initial_flooring = /decl/flooring/wood/large/walnut

/turf/simulated/floor/wood/large/bamboo
	color = WOOD_COLOR_PALE2
	initial_flooring = /decl/flooring/wood/large/bamboo

/turf/simulated/floor/wood/large/yew
	color = WOOD_COLOR_YELLOW
	initial_flooring = /decl/flooring/wood/large/yew

/turf/simulated/floor/grass
	name = "grass patch"
	icon = 'icons/turf/flooring/grass.dmi'
	icon_state = "grass0"
	initial_flooring = /decl/flooring/grass

/turf/simulated/floor/carpet
	name = "carpet"
	icon = 'icons/turf/flooring/carpet.dmi'
	icon_state = "carpet-255"
	initial_flooring = /decl/flooring/carpet

/turf/simulated/floor/carpet/brown
	name = "brown carpet"
	icon = 'icons/turf/flooring/carpet_brown.dmi'
	icon_state = "carpet_brown-255"
	initial_flooring = /decl/flooring/carpet/brown

/turf/simulated/floor/carpet/blue
	name = "blue carpet"
	icon = 'icons/turf/flooring/carpet_blue.dmi'
	icon_state = "carpet_blue-255"
	initial_flooring = /decl/flooring/carpet/blue

/turf/simulated/floor/carpet/magenta
	name = "magenta carpet"
	icon = 'icons/turf/flooring/carpet_magenta.dmi'
	icon_state = "carpet_magenta-255"
	initial_flooring = /decl/flooring/carpet/magenta

/turf/simulated/floor/carpet/purple
	name = "purple carpet"
	icon = 'icons/turf/flooring/carpet_purple.dmi'
	icon_state = "carpet_purple-255"
	initial_flooring = /decl/flooring/carpet/purple

/turf/simulated/floor/carpet/orange
	name = "orange carpet"
	icon = 'icons/turf/flooring/carpet_orange.dmi'
	icon_state = "carpet_orange-255"
	initial_flooring = /decl/flooring/carpet/orange

/turf/simulated/floor/carpet/green
	name = "green carpet"
	icon = 'icons/turf/flooring/carpet_green.dmi'
	icon_state = "carpet_green-255"
	initial_flooring = /decl/flooring/carpet/green

/turf/simulated/floor/carpet/red
	name = "red carpet"
	icon = 'icons/turf/flooring/carpet_red.dmi'
	icon_state = "carpet_red-255"
	initial_flooring = /decl/flooring/carpet/red

/turf/simulated/floor/carpet/cyan
	name = "cyan carpet"
	icon = 'icons/turf/flooring/carpet_cyan.dmi'
	icon_state = "carpet_cyan-255"
	initial_flooring = /decl/flooring/carpet/cyan

/turf/simulated/floor/carpet/royalblack
	name = "royal black carpet"
	icon = 'icons/turf/flooring/carpet_royalblack.dmi'
	icon_state = "carpet_royalblack-255"
	initial_flooring = /decl/flooring/carpet/royalblack

/turf/simulated/floor/carpet/royalblue
	name = "royal blue carpet"
	icon = 'icons/turf/flooring/carpet_royalblue.dmi'
	icon_state = "carpet_royalblue-255"
	initial_flooring = /decl/flooring/carpet/royalblue

/turf/simulated/floor/carpet/grey
	name = "grey carpet"
	icon = 'icons/turf/flooring/carpet_grey.dmi'
	icon_state = "carpet_grey-255"
	initial_flooring = /decl/flooring/carpet/grey

/turf/simulated/floor/carpet/stellar
	name = "stellar carpet"
	icon = 'icons/turf/flooring/carpet_stellar.dmi'
	icon_state = "stellar_carpet-255"
	initial_flooring = /decl/flooring/carpet/stellar

/turf/simulated/floor/carpet/executive
	name = "executive carpet"
	icon = 'icons/turf/flooring/carpet_executive.dmi'
	icon_state = "executive_carpet-255"
	initial_flooring = /decl/flooring/carpet/executive

/turf/simulated/floor/carpet/bear
	name = "bear fur carpet"
	icon = 'icons/turf/flooring/carpet_bear.dmi'
	icon_state = "carpet_bear-255"
	initial_flooring = /decl/flooring/carpet/bear

/turf/simulated/floor/carpet/polarbear
	name = "polar bear fur carpet"
	icon = 'icons/turf/flooring/carpet_bearpolar.dmi'
	icon_state = "carpet_bearpolar-255"
	initial_flooring = /decl/flooring/carpet/polarbear

/turf/simulated/floor/carpet/carp
	name = "carp scales carpet"
	icon = 'icons/turf/flooring/carpet_carp.dmi'
	icon_state = "carpet_carp-255"
	initial_flooring = /decl/flooring/carpet/carp

/turf/simulated/floor/carpet/lizard
	name = "lizard scales carpet"
	icon = 'icons/turf/flooring/carpet_lizard.dmi'
	icon_state = "carpet_lizard-255"
	initial_flooring = /decl/flooring/carpet/lizard

/turf/simulated/floor/reinforced
	name = "reinforced floor"
	icon = 'icons/turf/flooring/tiles.dmi'
	icon_state = "reinforced"
	initial_flooring = /decl/flooring/reinforced

/turf/simulated/floor/reinforced/airless
	initial_gas = null

/turf/simulated/floor/reinforced/airmix
	initial_gas = list(GAS_OXYGEN = MOLES_O2ATMOS, GAS_NITROGEN = MOLES_N2ATMOS)

/turf/simulated/floor/reinforced/nitrogen
	initial_gas = list(GAS_NITROGEN = ATMOSTANK_NITROGEN)

/turf/simulated/floor/reinforced/hydrogen
	initial_gas = list(GAS_HYDROGEN = ATMOSTANK_HYDROGEN)

/turf/simulated/floor/reinforced/oxygen
	initial_gas = list(GAS_OXYGEN = ATMOSTANK_OXYGEN)

/turf/simulated/floor/reinforced/phoron
	initial_gas = list(GAS_PHORON = ATMOSTANK_PHORON)

/turf/simulated/floor/reinforced/nitrogen/engine
	name = "engine floor"
	initial_gas = list(GAS_NITROGEN = MOLES_N2STANDARD)

/turf/simulated/floor/reinforced/phoron/fuel
	initial_gas = list(GAS_PHORON = ATMOSTANK_PHORON_FUEL)

/turf/simulated/floor/reinforced/hydrogen/fuel
	initial_gas = list(GAS_HYDROGEN = ATMOSTANK_HYDROGEN_FUEL)

/turf/simulated/floor/reinforced/carbon_dioxide
	initial_gas = list(GAS_CO2 = ATMOSTANK_CO2)

/turf/simulated/floor/reinforced/n20
	initial_gas = list(GAS_N2O = ATMOSTANK_NITROUSOXIDE)


/turf/simulated/floor/cult
	name = "engraved floor"
	icon = 'icons/turf/flooring/cult.dmi'
	icon_state = "cult"
	initial_flooring = /decl/flooring/reinforced/cult

/turf/simulated/floor/cult/cultify()
	return

//Tiled floor + sub-types

// STEEL FLOOR

/turf/simulated/floor/tiled
	name = "floor"
	icon = 'icons/turf/flooring/tiles.dmi'
	icon_state = "floor"
	initial_flooring = /decl/flooring/tiling

/turf/simulated/floor/tiled/edge
	icon_state = "floor_edge"
	initial_flooring = /decl/flooring/tiling/edge

/turf/simulated/floor/tiled/half
	icon_state = "floor_half"
	initial_flooring = /decl/flooring/tiling/half

/turf/simulated/floor/tiled/corner
	icon_state = "floor_corner"
	initial_flooring = /decl/flooring/tiling/corner

/turf/simulated/floor/tiled/large
	icon_state = "floor_large"
	initial_flooring = /decl/flooring/tiling/large

/turf/simulated/floor/tiled/textured
	icon_state = "textured"
	initial_flooring = /decl/flooring/tiling/textured

/turf/simulated/floor/tiled/textured_edge
	icon_state = "textured_edge"
	initial_flooring = /decl/flooring/tiling/textured_edge

/turf/simulated/floor/tiled/textured_half
	icon_state = "textured_half"
	initial_flooring = /decl/flooring/tiling/textured_half

/turf/simulated/floor/tiled/textured_corner
	icon_state = "textured_corner"
	initial_flooring = /decl/flooring/tiling/textured_corner

/turf/simulated/floor/tiled/textured_large
	icon_state = "textured_large"
	initial_flooring = /decl/flooring/tiling/textured_large

/turf/simulated/floor/tiled/small
	icon_state = "small"
	initial_flooring = /decl/flooring/tiling/small

/turf/simulated/floor/tiled/diagonal
	icon_state = "diagonal"
	initial_flooring = /decl/flooring/tiling/diagonal

/turf/simulated/floor/tiled/herringbone
	icon_state = "herringbone"
	initial_flooring = /decl/flooring/tiling/herringbone

/turf/simulated/floor/tiled/dark
	icon_state = "darkfull"
	initial_flooring = /decl/flooring/tiling/dark

/turf/simulated/floor/tiled/dark/smooth_edge
	icon_state = "dark_edge"
	initial_flooring = /decl/flooring/tiling/dark/smooth_edge

/turf/simulated/floor/tiled/dark/smooth_half
	icon_state = "dark_half"
	initial_flooring = /decl/flooring/tiling/dark/smooth_half

/turf/simulated/floor/tiled/dark/smooth_corner
	icon_state = "dark_corner"
	initial_flooring = /decl/flooring/tiling/dark/smooth_corner

/turf/simulated/floor/tiled/dark/smooth_large
	icon_state = "dark_large"
	initial_flooring = /decl/flooring/tiling/dark/smooth_large

/turf/simulated/floor/tiled/dark/side
	icon_state = "dark"
	initial_flooring = /decl/flooring/tiling/dark/side

/turf/simulated/floor/tiled/dark/corner
	icon_state = "darkcorner"
	initial_flooring = /decl/flooring/tiling/dark/corner

/turf/simulated/floor/tiled/checker
	icon_state = "checker"
	initial_flooring = /decl/flooring/tiling/checker

/turf/simulated/floor/tiled/dark/textured
	icon_state = "textured_dark"
	initial_flooring = /decl/flooring/tiling/dark/textured

/turf/simulated/floor/tiled/dark/textured_edge
	icon_state = "textured_dark_edge"
	initial_flooring = /decl/flooring/tiling/dark/textured_edge

/turf/simulated/floor/tiled/dark/textured_half
	icon_state = "textured_dark_half"
	initial_flooring = /decl/flooring/tiling/dark/textured_half

/turf/simulated/floor/tiled/dark/textured_corner
	icon_state = "textured_dark_corner"
	initial_flooring = /decl/flooring/tiling/dark/textured_corner

/turf/simulated/floor/tiled/dark/textured_large
	icon_state = "textured_dark_large"
	initial_flooring = /decl/flooring/tiling/dark/textured_large

/turf/simulated/floor/tiled/dark/small
	icon_state = "dark_small"
	initial_flooring = /decl/flooring/tiling/dark/small

/turf/simulated/floor/tiled/dark/diagonal
	icon_state = "dark_diagonal"
	initial_flooring = /decl/flooring/tiling/dark/diagonal

/turf/simulated/floor/tiled/dark/herringbone
	icon_state = "dark_herringbone"
	initial_flooring = /decl/flooring/tiling/dark/herringbone

/turf/simulated/floor/tiled/white
	icon_state = "white"
	initial_flooring = /decl/flooring/tiling/white

/turf/simulated/floor/tiled/white/smooth_edge
	icon_state = "white_edge"
	initial_flooring = /decl/flooring/tiling/white/smooth_edge

/turf/simulated/floor/tiled/white/smooth_half
	icon_state = "white_half"
	initial_flooring = /decl/flooring/tiling/white/smooth_half

/turf/simulated/floor/tiled/white/smooth_corner
	icon_state = "white_corner"
	initial_flooring = /decl/flooring/tiling/white/smooth_corner

/turf/simulated/floor/tiled/white/smooth_large
	icon_state = "white_large"
	initial_flooring = /decl/flooring/tiling/white/smooth_large

/turf/simulated/floor/tiled/white/side
	icon_state = "whitehall"
	initial_flooring = /decl/flooring/tiling/white/side

/turf/simulated/floor/tiled/white/corner
	icon_state = "whitecorner"
	initial_flooring = /decl/flooring/tiling/white/corner

/turf/simulated/floor/tiled/cafeteria
	icon_state = "cafeteria"
	initial_flooring = /decl/flooring/tiling/cafeteria

/turf/simulated/floor/tiled/white/textured
	icon_state = "textured_white"
	initial_flooring = /decl/flooring/tiling/white/textured

/turf/simulated/floor/tiled/white/textured_edge
	icon_state = "textured_white_edge"
	initial_flooring = /decl/flooring/tiling/white/textured_edge

/turf/simulated/floor/tiled/white/textured_half
	icon_state = "textured_white_half"
	initial_flooring = /decl/flooring/tiling/white/textured_half

/turf/simulated/floor/tiled/white/textured_corner
	icon_state = "textured_white_corner"
	initial_flooring = /decl/flooring/tiling/white/textured_corner

/turf/simulated/floor/tiled/white/textured_large
	icon_state = "textured_white_large"
	initial_flooring = /decl/flooring/tiling/white/textured_large

/turf/simulated/floor/tiled/white/small
	icon_state = "white_small"
	initial_flooring = /decl/flooring/tiling/white/small

/turf/simulated/floor/tiled/white/diagonal
	icon_state = "white_diagonal"
	initial_flooring = /decl/flooring/tiling/white/diagonal

/turf/simulated/floor/tiled/white/herringbone
	icon_state = "white_herringbone"
	initial_flooring = /decl/flooring/tiling/white/herringbone

/turf/simulated/floor/tiled/smooth
	icon_state = "smooth"
	initial_flooring = /decl/flooring/tiling/smooth

/turf/simulated/floor/tiled/smooth_edge
	icon_state = "smooth_edge"
	initial_flooring = /decl/flooring/tiling/smooth_edge

/turf/simulated/floor/tiled/smooth_half
	icon_state = "smooth_half"
	initial_flooring = /decl/flooring/tiling/smooth_half

/turf/simulated/floor/tiled/smooth_corner
	icon_state = "smooth_corner"
	initial_flooring = /decl/flooring/tiling/smooth_corner

/turf/simulated/floor/tiled/smooth_large
	icon_state = "smooth_large"
	initial_flooring = /decl/flooring/tiling/smooth_large

/turf/simulated/floor/tiled/terracotta
	icon_state = "terracotta"
	initial_flooring = /decl/flooring/tiling/terracotta

/turf/simulated/floor/tiled/terracotta/small
	icon_state = "terracotta_small"
	initial_flooring = /decl/flooring/tiling/terracotta/small

/turf/simulated/floor/tiled/terracotta/diagonal
	icon_state = "terracotta_diagonal"
	initial_flooring = /decl/flooring/tiling/terracotta/diagonal

/turf/simulated/floor/tiled/terracotta/herringbone
	icon_state = "terracotta_herringbone"
	initial_flooring = /decl/flooring/tiling/terracotta/herringbone

/turf/simulated/floor/tiled/kitchen
	icon_state = "kitchen"
	initial_flooring = /decl/flooring/tiling/kitchen

/turf/simulated/floor/tiled/kitchen/small
	icon_state = "kitchen_small"
	initial_flooring = /decl/flooring/tiling/kitchen/small

/turf/simulated/floor/tiled/kitchen/diagonal
	icon_state = "kitchen_diagonal"
	initial_flooring = /decl/flooring/tiling/kitchen/diagonal

/turf/simulated/floor/tiled/kitchen/herringbone
	icon_state = "kitchen_herringbone"
	initial_flooring = /decl/flooring/tiling/kitchen/herringbone

/turf/simulated/floor/tiled/showroomfloor
	icon_state = "showroomfloor"
	initial_flooring = /decl/flooring/tiling/showroomfloor

/turf/simulated/floor/tiled/freezer
	icon_state = "freezer"
	initial_flooring = /decl/flooring/tiling/freezer

/turf/simulated/floor/tiled/freezer/edge
	icon_state = "freezer_edge"
	initial_flooring = /decl/flooring/tiling/freezer/edge

/turf/simulated/floor/tiled/freezer/half
	icon_state = "freezer_half"
	initial_flooring = /decl/flooring/tiling/freezer/half

/turf/simulated/floor/tiled/freezer/corner
	icon_state = "freezer_corner"
	initial_flooring = /decl/flooring/tiling/freezer/corner

/turf/simulated/floor/tiled/freezer/large
	icon_state = "freezer_large"
	initial_flooring = /decl/flooring/tiling/freezer/large

/turf/simulated/floor/tiled/linoleum
	icon = 'icons/turf/flooring/linoleum.dmi'
	icon_state = "lino"
	initial_flooring = /decl/flooring/tiling/linoleum

// DESIGNED

/turf/simulated/floor/tiled/old_tile
	name = "floor"
	icon_state = "tile_full"
	initial_flooring = /decl/flooring/tiling/new_tile

/turf/simulated/floor/tiled/old_cargo
	name = "floor"
	icon_state = "cargo_one_full"
	initial_flooring = /decl/flooring/tiling/new_tile/cargo_one

/turf/simulated/floor/tiled/kafel_full
	name = "floor"
	icon_state = "kafel_full"
	initial_flooring = /decl/flooring/tiling/new_tile/kafel

/turf/simulated/floor/tiled/stone
	name = "stone floor"
	icon_state = "stone_floor"
	initial_flooring = /decl/flooring/tiling/stone

/turf/simulated/floor/tiled/skrell
	icon = 'icons/turf/skrellturf.dmi'
	icon_state = "skrellblack"
	initial_flooring = /decl/flooring/reinforced/shuttle/skrell

/turf/simulated/floor/tiled/skrell/white
	icon_state = "skrellwhite"
	initial_flooring = /decl/flooring/reinforced/shuttle/skrell/white

/turf/simulated/floor/tiled/skrell/red
	icon_state = "skrellred"
	initial_flooring = /decl/flooring/reinforced/shuttle/skrell/red

/turf/simulated/floor/tiled/skrell/blue
	icon_state = "skrellblue"
	initial_flooring = /decl/flooring/reinforced/shuttle/skrell/blue

/turf/simulated/floor/tiled/skrell/orange
	icon_state = "skrellorange"
	initial_flooring = /decl/flooring/reinforced/shuttle/skrell/orange

/turf/simulated/floor/tiled/skrell/green
	icon_state = "skrellgreen"
	initial_flooring = /decl/flooring/reinforced/shuttle/skrell/green

/turf/simulated/floor/lino
	name = "lino"
	icon = 'icons/turf/flooring/linoleum.dmi'
	icon_state = "lino"
	initial_flooring = /decl/flooring/linoleum

//ATMOS PREMADES
/turf/simulated/floor/reinforced/airless
	name = "vacuum floor"
	initial_gas = null
	temperature = TCMB

/turf/simulated/floor/airless
	name = "airless plating"
	initial_gas = null
	temperature = TCMB

/turf/simulated/floor/tiled/airless
	name = "airless floor"
	initial_gas = null
	temperature = TCMB

/turf/simulated/floor/bluegrid/airless
	name = "airless floor"
	initial_gas = null
	temperature = TCMB

/turf/simulated/floor/greengrid/airless
	name = "airless floor"
	initial_gas = null
	temperature = TCMB

/turf/simulated/floor/greengrid/nitrogen
	initial_gas = list(GAS_NITROGEN = MOLES_N2STANDARD)

// Placeholders
/turf/simulated/floor/airless/lava
	name = "lava"
	icon = 'icons/turf/flooring/lava.dmi'
	icon_state = "lava"

/turf/simulated/floor/ice
	name = "ice"
	icon = 'icons/turf/snow.dmi'
	icon_state = "ice"

/turf/simulated/floor/snow
	name = "snow"
	icon = 'icons/turf/snow.dmi'
	icon_state = "snow"

/turf/simulated/floor/snow/New()
	icon_state = pick("snow[rand(1,12)]","snow0")
	..()

/turf/simulated/floor/light
/turf/simulated/floor/airless/ceiling

/turf/simulated/floor/beach
	name = "beach"
	icon = 'icons/misc/beach.dmi'

/turf/simulated/floor/beach/sand
	name = "sand"
	icon_state = "sand"

/turf/simulated/floor/beach/sand/desert
	icon_state = "desert"
	has_resources = 1

/turf/simulated/floor/beach/sand/desert/New()
	icon_state = "desert[rand(0,5)]"
	..()

/turf/simulated/floor/beach/coastline
	name = "coastline"
	icon = 'icons/misc/beach2.dmi'
	icon_state = "sandwater"
	turf_flags = TURF_IS_WET

/turf/simulated/floor/beach/water
	name = "water"
	icon_state = "water"
	turf_flags = TURF_IS_WET

/turf/simulated/floor/beach/water/is_flooded(lying_mob, absolute)
	. = absolute ? ..() : lying_mob

/turf/simulated/floor/beach/water/update_dirt()
	return	// Water doesn't become dirty

/turf/simulated/floor/beach/water/ocean
	icon_state = "seadeep"

/turf/simulated/floor/beach/water/New()
	..()
	add_overlay(image("icon"='icons/misc/beach.dmi',"icon_state"="water5","layer"=MOB_LAYER+0.1))

/turf/simulated/floor/crystal
	name = "crystal floor"
	icon = 'icons/turf/flooring/crystal.dmi'
	icon_state = ""
	initial_flooring = /decl/flooring/crystal

/turf/simulated/floor/scales
	name = "scale floor"
	icon = 'icons/turf/flooring/flesh.dmi'
	icon_state = "scales0"
	initial_flooring = /decl/flooring/flesh

//Water go splish
/turf/simulated/floor/pool
	name = "pool floor"
	icon = 'icons/turf/flooring/pool.dmi'
	icon_state = "pool"
	initial_flooring = /decl/flooring/pool
