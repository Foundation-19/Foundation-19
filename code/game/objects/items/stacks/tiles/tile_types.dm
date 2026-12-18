/* Diffrent misc types of tiles
 * Contains:
 *		Prototype
 *		Grass
 *		Wood
 *		Linoleum
 *		Carpet
 */

/obj/item/stack/tile
	name = "tile"
	singular_name = "tile"
	desc = "A non-descript floor tile."
	randpixel = 7
	w_class = ITEM_SIZE_NORMAL
	max_amount = 100
	icon = 'icons/obj/tiles.dmi'

	force = 1
	throwforce = 1
	throw_speed = 5
	throw_range = 20
	item_flags = 0
	obj_flags = 0
	var/list/tile_reskin_types

/*
 * Grass
 */
/obj/item/stack/tile/grass
	name = "grass tile"
	singular_name = "grass floor tile"
	desc = "A patch of grass like they often use on golf courses."
	icon_state = "tile_grass"
	origin_tech = list(TECH_BIO = 1)

/*
 * Wood
 */
/obj/item/stack/tile/wood
	name = "wood floor tile"
	singular_name = "wood floor tile"
	desc = "An easy to fit wooden floor tile."
	icon_state = "tile-wood"
	color = WOOD_COLOR_GENERIC
	matter = list(MATERIAL_WOOD = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood,
		/obj/item/stack/tile/wood/parquet,
		/obj/item/stack/tile/wood/tile,
		/obj/item/stack/tile/wood/large,
	)

/obj/item/stack/tile/wood/cyborg
	name = "wood floor tile synthesizer"
	desc = "A device that makes wood floor tiles."
	uses_charge = 1
	charge_costs = list(250)
	stacktype = /obj/item/stack/tile/wood
	build_type = /obj/item/stack/tile/wood

/obj/item/stack/tile/wood/mahogany
	name = "mahogany floor tile"
	singular_name = "mahogany floor tile"
	color = WOOD_COLOR_RICH
	matter = list(MATERIAL_MAHOGANY = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood/mahogany,
		/obj/item/stack/tile/wood/parquet/mahogany,
		/obj/item/stack/tile/wood/tile/mahogany,
		/obj/item/stack/tile/wood/large/mahogany,
	)

/obj/item/stack/tile/wood/maple
	name = "maple floor tile"
	singular_name = "maple floor tile"
	color = WOOD_COLOR_PALE
	matter = list(MATERIAL_MAPLE = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood/maple,
		/obj/item/stack/tile/wood/parquet/maple,
		/obj/item/stack/tile/wood/tile/maple,
		/obj/item/stack/tile/wood/large/maple,
	)

/obj/item/stack/tile/wood/ebony
	name = "ebony floor tile"
	singular_name = "ebony floor tile"
	color = WOOD_COLOR_BLACK
	matter = list(MATERIAL_EBONY = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood/ebony,
		/obj/item/stack/tile/wood/parquet/ebony,
		/obj/item/stack/tile/wood/tile/ebony,
		/obj/item/stack/tile/wood/large/ebony,
	)

/obj/item/stack/tile/wood/walnut
	name = "walnut floor tile"
	singular_name = "walnut floor tile"
	color = WOOD_COLOR_CHOCOLATE
	matter = list(MATERIAL_WALNUT = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood/walnut,
		/obj/item/stack/tile/wood/parquet/walnut,
		/obj/item/stack/tile/wood/tile/walnut,
		/obj/item/stack/tile/wood/large/walnut,
	)

/obj/item/stack/tile/wood/bamboo
	name = "bamboo floor tile"
	singular_name = "bamboo floor tile"
	color = WOOD_COLOR_PALE2
	matter = list(MATERIAL_BAMBOO = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood/bamboo,
		/obj/item/stack/tile/wood/parquet/bamboo,
		/obj/item/stack/tile/wood/tile/bamboo,
		/obj/item/stack/tile/wood/large/bamboo,
	)

/obj/item/stack/tile/wood/yew
	name = "yew floor tile"
	singular_name = "yew floor tile"
	color = WOOD_COLOR_YELLOW
	matter = list(MATERIAL_YEW = 450)
	tile_reskin_types = list(
		/obj/item/stack/tile/wood/yew,
		/obj/item/stack/tile/wood/parquet/yew,
		/obj/item/stack/tile/wood/tile/yew,
		/obj/item/stack/tile/wood/large/yew,
	)

/obj/item/stack/tile/wood/parquet
	name = "parquet wood floor tile"
	singular_name = "parquet wood floor tile"
	desc = "An easy to fit parquet wooden floor tile."
	icon_state = "tile-wood_parquet"
	color = WOOD_COLOR_GENERIC
	matter = list(MATERIAL_WOOD = 450)

/obj/item/stack/tile/wood/parquet/mahogany
	name = "mahogany parquet floor tile"
	singular_name = "mahogany parquet floor tile"
	color = WOOD_COLOR_RICH
	matter = list(MATERIAL_MAHOGANY = 450)

/obj/item/stack/tile/wood/parquet/maple
	name = "maple parquet floor tile"
	singular_name = "maple parquet floor tile"
	color = WOOD_COLOR_PALE
	matter = list(MATERIAL_MAPLE = 450)

/obj/item/stack/tile/wood/parquet/ebony
	name = "ebony parquet floor tile"
	singular_name = "ebony parquet floor tile"
	color = WOOD_COLOR_BLACK
	matter = list(MATERIAL_EBONY = 450)

/obj/item/stack/tile/wood/parquet/walnut
	name = "walnut parquet floor tile"
	singular_name = "walnut parquet floor tile"
	color = WOOD_COLOR_CHOCOLATE
	matter = list(MATERIAL_WALNUT = 450)

/obj/item/stack/tile/wood/parquet/bamboo
	name = "bamboo parquet floor tile"
	singular_name = "bamboo parquet floor tile"
	color = WOOD_COLOR_PALE2
	matter = list(MATERIAL_BAMBOO = 450)

/obj/item/stack/tile/wood/parquet/yew
	name = "yew parquet floor tile"
	singular_name = "yew parquet floor tile"
	color = WOOD_COLOR_YELLOW
	matter = list(MATERIAL_YEW = 450)

/obj/item/stack/tile/wood/tile
	name = "tiled wood floor tile"
	singular_name = "tiled wood floor tile"
	desc = "An easy to fit tiled wooden floor tile."
	icon_state = "tile-wood_tile"
	color = WOOD_COLOR_GENERIC
	matter = list(MATERIAL_WOOD = 450)

/obj/item/stack/tile/wood/tile/mahogany
	name = "mahogany tiled floor tile"
	singular_name = "mahogany tiled floor tile"
	color = WOOD_COLOR_RICH
	matter = list(MATERIAL_MAHOGANY = 450)

/obj/item/stack/tile/wood/tile/maple
	name = "maple tiled floor tile"
	singular_name = "maple tiled floor tile"
	color = WOOD_COLOR_PALE
	matter = list(MATERIAL_MAPLE = 450)

/obj/item/stack/tile/wood/tile/ebony
	name = "ebony tiled floor tile"
	singular_name = "ebony tiled floor tile"
	color = WOOD_COLOR_BLACK
	matter = list(MATERIAL_EBONY = 450)

/obj/item/stack/tile/wood/tile/walnut
	name = "walnut tiled floor tile"
	singular_name = "walnut tiled floor tile"
	color = WOOD_COLOR_CHOCOLATE
	matter = list(MATERIAL_WALNUT = 450)

/obj/item/stack/tile/wood/tile/bamboo
	name = "bamboo tiled floor tile"
	singular_name = "bamboo tiled floor tile"
	color = WOOD_COLOR_PALE2
	matter = list(MATERIAL_BAMBOO = 450)

/obj/item/stack/tile/wood/tile/yew
	name = "yew tiled floor tile"
	singular_name = "yew tiled floor tile"
	color = WOOD_COLOR_YELLOW
	matter = list(MATERIAL_YEW = 450)

/obj/item/stack/tile/wood/large
	name = "large wood floor tile"
	singular_name = "large wood floor tile"
	desc = "An easy to fit large wooden floor tile."
	icon_state = "tile-wood_large"
	color = WOOD_COLOR_GENERIC
	matter = list(MATERIAL_WOOD = 450)

/obj/item/stack/tile/wood/large/mahogany
	name = "mahogany large floor tile"
	singular_name = "mahogany large floor tile"
	color = WOOD_COLOR_RICH
	matter = list(MATERIAL_MAHOGANY = 450)

/obj/item/stack/tile/wood/large/maple
	name = "maple large floor tile"
	singular_name = "maple large floor tile"
	color = WOOD_COLOR_PALE
	matter = list(MATERIAL_MAPLE = 450)

/obj/item/stack/tile/wood/large/ebony
	name = "ebony large floor tile"
	singular_name = "ebony large floor tile"
	color = WOOD_COLOR_BLACK
	matter = list(MATERIAL_EBONY = 450)

/obj/item/stack/tile/wood/large/walnut
	name = "walnut large floor tile"
	singular_name = "walnut large floor tile"
	color = WOOD_COLOR_CHOCOLATE
	matter = list(MATERIAL_WALNUT = 450)

/obj/item/stack/tile/wood/large/bamboo
	name = "bamboo large floor tile"
	singular_name = "bamboo large floor tile"
	color = WOOD_COLOR_PALE2
	matter = list(MATERIAL_BAMBOO = 450)

/obj/item/stack/tile/wood/large/yew
	name = "yew large floor tile"
	singular_name = "yew large floor tile"
	color = WOOD_COLOR_YELLOW
	matter = list(MATERIAL_YEW = 450)

/obj/item/stack/tile/floor
	name = "floor tile"
	singular_name = "floor tile"
	desc = "The ground you walk on."
	icon_state = "tile"
	force = 6
	matter = list(MATERIAL_STEEL = 450)
	throwforce = 15
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	tile_reskin_types = list(
		/obj/item/stack/tile/floor,
		/obj/item/stack/tile/floor/edge,
		/obj/item/stack/tile/floor/half,
		/obj/item/stack/tile/floor/corner,
		/obj/item/stack/tile/floor/large,
		/obj/item/stack/tile/floor/small,
		/obj/item/stack/tile/floor/diagonal,
		/obj/item/stack/tile/floor/herringbone,
		/obj/item/stack/tile/floor/textured,
		/obj/item/stack/tile/floor/textured_edge,
		/obj/item/stack/tile/floor/textured_half,
		/obj/item/stack/tile/floor/textured_corner,
		/obj/item/stack/tile/floor/textured_large,
		/obj/item/stack/tile/floor/dark,
		/obj/item/stack/tile/floor/dark/smooth_edge,
		/obj/item/stack/tile/floor/dark/smooth_half,
		/obj/item/stack/tile/floor/dark/smooth_corner,
		/obj/item/stack/tile/floor/dark/smooth_large,
		/obj/item/stack/tile/floor/dark/small,
		/obj/item/stack/tile/floor/dark/diagonal,
		/obj/item/stack/tile/floor/dark/herringbone,
		/obj/item/stack/tile/floor/dark_side,
		/obj/item/stack/tile/floor/dark_corner,
		/obj/item/stack/tile/floor/checker,
		/obj/item/stack/tile/floor/dark/textured,
		/obj/item/stack/tile/floor/dark/textured_edge,
		/obj/item/stack/tile/floor/dark/textured_half,
		/obj/item/stack/tile/floor/dark/textured_corner,
		/obj/item/stack/tile/floor/dark/textured_large,
		/obj/item/stack/tile/floor/white,
		/obj/item/stack/tile/floor/white/smooth_edge,
		/obj/item/stack/tile/floor/white/smooth_half,
		/obj/item/stack/tile/floor/white/smooth_corner,
		/obj/item/stack/tile/floor/white/smooth_large,
		/obj/item/stack/tile/floor/white/small,
		/obj/item/stack/tile/floor/white/diagonal,
		/obj/item/stack/tile/floor/white/herringbone,
		/obj/item/stack/tile/floor/white_side,
		/obj/item/stack/tile/floor/white_corner,
		/obj/item/stack/tile/floor/cafeteria,
		/obj/item/stack/tile/floor/white/textured,
		/obj/item/stack/tile/floor/white/textured_edge,
		/obj/item/stack/tile/floor/white/textured_half,
		/obj/item/stack/tile/floor/white/textured_corner,
		/obj/item/stack/tile/floor/white/textured_large,
		/obj/item/stack/tile/floor/smooth,
		/obj/item/stack/tile/floor/smooth_edge,
		/obj/item/stack/tile/floor/smooth_half,
		/obj/item/stack/tile/floor/smooth_corner,
		/obj/item/stack/tile/floor/smooth_large,
		/obj/item/stack/tile/floor/terracotta,
		/obj/item/stack/tile/floor/terracotta/small,
		/obj/item/stack/tile/floor/terracotta/diagonal,
		/obj/item/stack/tile/floor/terracotta/herringbone,
		/obj/item/stack/tile/floor/kitchen,
		/obj/item/stack/tile/floor/kitchen/small,
		/obj/item/stack/tile/floor/kitchen/diagonal,
		/obj/item/stack/tile/floor/kitchen/herringbone,
		/obj/item/stack/tile/floor/linoleum,
	)

/obj/item/stack/tile/floor/fifty
	amount = 50

/obj/item/stack/tile/floor/edge
	name = "edge tile"
	singular_name = "edge floor tile"
	icon_state = "tile_edge"

/obj/item/stack/tile/floor/half
	name = "half tile"
	singular_name = "half floor tile"
	icon_state = "tile_half"

/obj/item/stack/tile/floor/corner
	name = "corner tile"
	singular_name = "corner floor tile"
	icon_state = "tile_corner"

/obj/item/stack/tile/floor/large
	name = "large tile"
	singular_name = "large floor tile"
	icon_state = "tile_large"

/obj/item/stack/tile/floor/textured
	name = "textured tile"
	singular_name = "textured floor tile"
	icon_state = "tile_textured"

/obj/item/stack/tile/floor/textured_edge
	name = "textured edge tile"
	singular_name = "edged textured floor tile"
	icon_state = "tile_textured_edge"

/obj/item/stack/tile/floor/textured_half
	name = "textured half tile"
	singular_name = "halved textured floor tile"
	icon_state = "tile_textured_half"

/obj/item/stack/tile/floor/textured_corner
	name = "textured corner tile"
	singular_name = "cornered textured floor tile"
	icon_state = "tile_textured_corner"

/obj/item/stack/tile/floor/textured_large
	name = "textured large tile"
	singular_name = "large textured floor tile"
	icon_state = "tile_textured_large"

/obj/item/stack/tile/floor/small
	name = "small tile"
	singular_name = "small floor tile"
	icon_state = "tile_small"

/obj/item/stack/tile/floor/diagonal
	name = "diagonal tile"
	singular_name = "diagonal floor tile"
	icon_state = "tile_diagonal"

/obj/item/stack/tile/floor/herringbone
	name = "herringbone tile"
	singular_name = "herringbone floor tile"
	icon_state = "tile_herringbone"

/obj/item/stack/tile/floor/dark
	name = "dark tile"
	singular_name = "dark floor tile"
	icon_state = "tile_dark"

/obj/item/stack/tile/floor/dark/fifty
	amount = 50

/obj/item/stack/tile/floor/dark/smooth_edge
	name = "dark edge tile"
	singular_name = "edged dark floor tile"
	icon_state = "tile_dark_edge"

/obj/item/stack/tile/floor/dark/smooth_half
	name = "dark half tile"
	singular_name = "halved dark floor tile"
	icon_state = "tile_dark_half"

/obj/item/stack/tile/floor/dark/smooth_corner
	name = "dark corner tile"
	singular_name = "cornered dark floor tile"
	icon_state = "tile_dark_corner"

/obj/item/stack/tile/floor/dark/smooth_large
	name = "dark large tile"
	singular_name = "large dark floor tile"
	icon_state = "tile_dark_large"

/obj/item/stack/tile/floor/dark_side
	name = "half dark tile"
	singular_name = "half dark floor tile"
	icon_state = "tile_darkside"

/obj/item/stack/tile/floor/dark_corner
	name = "quarter dark tile"
	singular_name = "quarter dark floor tile"
	icon_state = "tile_darkcorner"

/obj/item/stack/tile/floor/checker
	name = "checker tile"
	singular_name = "checker floor tile"
	icon_state = "tile_checker"

/obj/item/stack/tile/floor/dark/textured
	name = "dark textured tile"
	singular_name = "dark textured floor tile"
	icon_state = "tile_textured_dark"

/obj/item/stack/tile/floor/dark/textured_edge
	name = "dark textured edge tile"
	singular_name = "edged dark textured floor tile"
	icon_state = "tile_textured_dark_edge"

/obj/item/stack/tile/floor/dark/textured_half
	name = "dark textured half tile"
	singular_name = "halved dark textured floor tile"
	icon_state = "tile_textured_dark_half"

/obj/item/stack/tile/floor/dark/textured_corner
	name = "dark textured corner tile"
	singular_name = "cornered dark textured floor tile"
	icon_state = "tile_textured_dark_corner"

/obj/item/stack/tile/floor/dark/textured_large
	name = "dark textured large tile"
	singular_name = "large dark textured floor tile"
	icon_state = "tile_textured_dark_large"

/obj/item/stack/tile/floor/dark/small
	name = "dark small tile"
	singular_name = "dark small floor tile"
	icon_state = "tile_dark_small"

/obj/item/stack/tile/floor/dark/diagonal
	name = "dark diagonal tile"
	singular_name = "dark diagonal floor tile"
	icon_state = "tile_dark_diagonal"

/obj/item/stack/tile/floor/dark/herringbone
	name = "dark herringbone tile"
	singular_name = "dark herringbone floor tile"
	icon_state = "tile_dark_herringbone"

/obj/item/stack/tile/floor/white
	name = "white tile"
	singular_name = "white floor tile"
	icon_state = "tile_white"

/obj/item/stack/tile/floor/white/fifty
	amount = 50

/obj/item/stack/tile/floor/white/smooth_edge
	name = "white edge tile"
	singular_name = "edged white floor tile"
	icon_state = "tile_white_edge"

/obj/item/stack/tile/floor/white/smooth_half
	name = "white half tile"
	singular_name = "halved white floor tile"
	icon_state = "tile_white_half"

/obj/item/stack/tile/floor/white/smooth_corner
	name = "white corner tile"
	singular_name = "cornered white floor tile"
	icon_state = "tile_white_corner"

/obj/item/stack/tile/floor/white/smooth_large
	name = "white large tile"
	singular_name = "large white floor tile"
	icon_state = "tile_white_large"

/obj/item/stack/tile/floor/white_side
	name = "half white tile"
	singular_name = "half white floor tile"
	icon_state = "tile_whiteside"

/obj/item/stack/tile/floor/white_corner
	name = "quarter white tile"
	singular_name = "quarter white floor tile"
	icon_state = "tile_whitecorner"

/obj/item/stack/tile/floor/cafeteria
	name = "cafeteria tile"
	singular_name = "cafeteria floor tile"
	icon_state = "tile_cafeteria"

/obj/item/stack/tile/floor/white/textured
	name = "white textured tile"
	singular_name = "white textured floor tile"
	icon_state = "tile_textured_white"

/obj/item/stack/tile/floor/white/textured_edge
	name = "white textured edge tile"
	singular_name = "edged white textured floor tile"
	icon_state = "tile_textured_white_edge"

/obj/item/stack/tile/floor/white/textured_half
	name = "white textured half tile"
	singular_name = "halved white textured floor tile"
	icon_state = "tile_textured_white_half"

/obj/item/stack/tile/floor/white/textured_corner
	name = "white textured corner tile"
	singular_name = "cornered white textured floor tile"
	icon_state = "tile_textured_white_corner"

/obj/item/stack/tile/floor/white/textured_large
	name = "white textured large tile"
	singular_name = "large white textured floor tile"
	icon_state = "tile_textured_white_large"

/obj/item/stack/tile/floor/white/small
	name = "white small tile"
	singular_name = "white small floor tile"
	icon_state = "tile_white_small"

/obj/item/stack/tile/floor/white/diagonal
	name = "white diagonal tile"
	singular_name = "white diagonal floor tile"
	icon_state = "tile_white_diagonal"

/obj/item/stack/tile/floor/white/herringbone
	name = "white herringbone tile"
	singular_name = "white herringbone floor tile"
	icon_state = "tile_white_herringbone"

/obj/item/stack/tile/floor/smooth
	name = "smooth tile"
	singular_name = "smooth floor tile"
	icon_state = "tile_smooth"

/obj/item/stack/tile/floor/smooth_edge
	name = "smooth edge tile"
	singular_name = "smooth edge floor tile"
	icon_state = "tile_smooth_edge"

/obj/item/stack/tile/floor/smooth_half
	name = "smooth half tile"
	singular_name = "smooth half floor tile"
	icon_state = "tile_smooth_half"

/obj/item/stack/tile/floor/smooth_corner
	name = "smooth corner tile"
	singular_name = "smooth corner floor tile"
	icon_state = "tile_smooth_corner"

/obj/item/stack/tile/floor/smooth_large
	name = "smooth large tile"
	singular_name = "smooth large floor tile"
	icon_state = "tile_smooth_large"

/obj/item/stack/tile/floor/terracotta
	name = "terracotta tile"
	singular_name = "terracotta floor tile"
	icon_state = "tile_terracotta"

/obj/item/stack/tile/floor/terracotta/small
	name = "terracotta small tile"
	singular_name = "terracotta small floor tile"
	icon_state = "tile_terracotta_small"

/obj/item/stack/tile/floor/terracotta/diagonal
	name = "terracotta diagonal tile"
	singular_name = "terracotta diagonal floor tile"
	icon_state = "tile_terracotta_diagonal"

/obj/item/stack/tile/floor/terracotta/herringbone
	name = "terracotta herringbone tile"
	singular_name = "terracotta herringbone floor tile"
	icon_state = "tile_terracotta_herringbone"

/obj/item/stack/tile/floor/kitchen
	name = "kitchen tile"
	singular_name = "kitchen floor tile"
	icon_state = "tile_kitchen"

/obj/item/stack/tile/floor/kitchen/small
	name = "kitchen small tile"
	singular_name = "kitchen small floor tile"
	icon_state = "tile_kitchen_small"

/obj/item/stack/tile/floor/kitchen/diagonal
	name = "kitchen diagonal tile"
	singular_name = "kitchen diagonal floor tile"
	icon_state = "tile_kitchen_diagonal"

/obj/item/stack/tile/floor/kitchen/herringbone
	name = "kitchen herringbone tile"
	singular_name = "kitchen herringbone floor tile"
	icon_state = "tile_kitchen_herringbone"

/obj/item/stack/tile/floor/showroomfloor
	name = "showroom tile"
	singular_name = "showroom floor tile"
	icon_state = "tile_showroom"

/obj/item/stack/tile/floor/freezer
	name = "freezer tile"
	singular_name = "freezer floor tile"
	icon_state = "tile_freezer"

/obj/item/stack/tile/floor/freezer/edge
	name = "freezer edge tile"
	singular_name = "freezer edge floor tile"
	icon_state = "tile_freezer_edge"

/obj/item/stack/tile/floor/freezer/half
	name = "freezer half tile"
	singular_name = "freezer half floor tile"
	icon_state = "tile_freezer_half"

/obj/item/stack/tile/floor/freezer/corner
	name = "freezer corner tile"
	singular_name = "freezer corner floor tile"
	icon_state = "tile_freezer_corner"

/obj/item/stack/tile/floor/freezer/large
	name = "freezer large tile"
	singular_name = "freezer large floor tile"
	icon_state = "tile_freezer_large"

/obj/item/stack/tile/floor/linoleum
	name = "linoleum tile"
	singular_name = "linoleum floor tile"
	icon_state = "tile_linoleum"

/obj/item/stack/tile/floor/linoleum/fifty
	amount = 50

/obj/item/stack/tile/floor/cyborg
	name = "floor tile synthesizer"
	desc = "A device that makes floor tiles."
	gender = NEUTER
	matter = null
	uses_charge = 1
	charge_costs = list(250)
	stacktype = /obj/item/stack/tile/floor
	build_type = /obj/item/stack/tile/floor

/obj/item/stack/tile/stone
	name = "stone slabs"
	singular name = "stone slab"
	desc = "A smooth, flat slab of some kind of stone."
	icon_state = "tile_stone"

/*
 * Carpets
 */
/obj/item/stack/tile/carpet
	name = "carpet"
	singular_name = "carpet"
	desc = "A piece of carpet. Use while in your hand to change its color."
	icon_state = "tile_carpet"
	tile_reskin_types = list(
		/obj/item/stack/tile/carpet,
		/obj/item/stack/tile/carpet/brown,
		/obj/item/stack/tile/carpet/blue,
		/obj/item/stack/tile/carpet/magenta,
		/obj/item/stack/tile/carpet/purple,
		/obj/item/stack/tile/carpet/orange,
		/obj/item/stack/tile/carpet/green,
		/obj/item/stack/tile/carpet/red,
		/obj/item/stack/tile/carpet/black,
		/obj/item/stack/tile/carpet/royalblack,
		/obj/item/stack/tile/carpet/royalblue,
		/obj/item/stack/tile/carpet/cyan,
		/obj/item/stack/tile/carpet/grey,
	)

/*
 * Carpets
 */
/obj/item/stack/tile/carpet
	name = "carpet"
	singular_name = "carpet"
	desc = "A piece of carpet."
	icon_state = "tile_carpet"

/obj/item/stack/tile/carpet/brown
	name = "brown carpet"
	singular_name = "brown carpet"
	desc = "A piece of brown carpet."
	icon_state = "tile_carpet_brown"

/obj/item/stack/tile/carpet/brown/fifty
	amount = 50

/obj/item/stack/tile/carpet/blue
	name = "blue carpet"
	desc = "A piece of blue and gold carpet."
	singular_name = "blue carpet"
	icon_state = "tile_carpet_blue"

/obj/item/stack/tile/carpet/blue/fifty
	amount = 50

/obj/item/stack/tile/carpet/magenta
	name = "magenta carpet"
	desc = "A piece of magenta carpet."
	singular_name = "magenta carpet"
	icon_state = "tile_carpet_magenta"

/obj/item/stack/tile/carpet/magenta/fifty
	amount = 50

/obj/item/stack/tile/carpet/purple
	name = "purple carpet"
	desc = "A piece of purple carpet."
	singular_name = "purple carpet"
	icon_state = "tile_carpet_purple"

/obj/item/stack/tile/carpet/purple/fifty
	amount = 50

/obj/item/stack/tile/carpet/orange
	name = "orange carpet"
	desc = "A piece of orange carpet."
	singular_name = "orange carpet"
	icon_state = "tile_carpet_orange"

/obj/item/stack/tile/carpet/orange/fifty
	amount = 50

/obj/item/stack/tile/carpet/green
	name = "green carpet"
	desc = "A piece of green carpet."
	singular_name = "green carpet"
	icon_state = "tile_carpet_green"

/obj/item/stack/tile/carpet/green/fifty
	amount = 50

/obj/item/stack/tile/carpet/red
	name = "red carpet"
	desc = "A piece of red carpet."
	singular_name = "red carpet"
	icon_state = "tile_carpet_red"

/obj/item/stack/tile/carpet/red/fifty
	amount = 50

/obj/item/stack/tile/carpet/black
	name = "black carpet"
	desc = "A piece of black carpet."
	singular_name = "red carpet"
	icon_state = "tile_carpet_black"

/obj/item/stack/tile/carpet/black/fifty
	amount = 50

/obj/item/stack/tile/carpet/cyan
	name = "cyan carpet"
	desc = "A piece of cyan carpet."
	singular_name = "cyan carpet"
	icon_state = "tile_carpet_cyan"

/obj/item/stack/tile/carpet/cyan/fifty
	amount = 50

/obj/item/stack/tile/carpet/royalblack
	name = "royal black carpet"
	desc = "A piece of royal black carpet."
	singular_name = "royal black carpet"
	icon_state = "tile_carpet_royalblack"

/obj/item/stack/tile/carpet/royalblack/fifty
	amount = 50

/obj/item/stack/tile/carpet/royalblue
	name = "royal blue carpet"
	desc = "A piece of royal blue carpet."
	singular_name = "royal blue carpet"
	icon_state = "tile_carpet_royalblue"

/obj/item/stack/tile/carpet/royalblue/fifty
	amount = 50

/obj/item/stack/tile/carpet/grey
	name = "grey carpet"
	desc = "A piece of grey carpet."
	singular_name = "grey carpet"
	icon_state = "tile_carpet_grey"

/obj/item/stack/tile/carpet/grey/fifty
	amount = 50

/obj/item/stack/tile/carpet/stellar
	name = "stellar carpet"
	desc = "A piece of stellar carpet."
	singular_name = "stellar carpet"
	icon_state = "tile_carpet_stellar"

/obj/item/stack/tile/carpet/stellar/fifty
	amount = 50

/obj/item/stack/tile/carpet/executive
	name = "executive carpet"
	desc = "A piece of executive carpet."
	singular_name = "executive carpet"
	icon_state = "tile_carpet_executive"

/obj/item/stack/tile/carpet/executive/fifty
	amount = 50

/obj/item/stack/tile/carpet/bear
	name = "bear fur carpet"
	desc = "Bear fur stretched out into a carpet for you to walk on."
	singular_name = "bear fur carpet"
	icon_state = "tile_carpetbear"

/obj/item/stack/tile/carpet/polarbear
	name = "polar fur carpet"
	desc = "Polar bear fur stretched out into a carpet for you to walk on."
	singular_name = "polar fur carpet"
	icon_state = "tile_carpetpolarbear"

/obj/item/stack/tile/carpet/carp
	name = "carp scales carpet"
	desc = "Carpet made with carp scales. A carp carpet. Carp carp carp."
	singular_name = "carp scales carpet"
	icon_state = "tile_carpetcarp"

/obj/item/stack/tile/carpet/lizard
	name = "lizard scales carpet"
	desc = "Carpet made with lizard scales. Lizards were most likely harmed making this."
	singular_name = "lizard scales carpet"
	icon_state = "tile_carpetlizard"

/obj/item/stack/tile/pool
	name = "pool tiling"
	desc = "A set of tiles designed to build fluid pools."
	singular_name = "pool tile"
	icon_state = "tile_pool"
	matter = list(MATERIAL_STEEL = 450)
