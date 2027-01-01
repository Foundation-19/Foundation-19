/obj/effect/floor_decal/tile
	name = "tile decal"
	icon_state = "tile_corner"
	alpha = 110

/// Automatically generates all subtypes for a decal with the given path.
#define TILE_DECAL_SUBTYPE_HELPER(path)\
##path/opposingcorners {\
	icon_state = "tile_opposing_corners";\
}\
##path/half {\
	icon_state = "tile_half";\
}\
##path/half/contrasted {\
	icon_state = "tile_half_contrasted";\
}\
##path/anticorner {\
	icon_state = "tile_anticorner";\
}\
##path/anticorner/contrasted {\
	icon_state = "tile_anticorner_contrasted";\
}\
##path/fourcorners {\
	icon_state = "tile_fourcorners";\
}\
##path/full {\
	icon_state = "tile_full";\
}\
##path/diagonal_centre {\
	icon_state = "diagonal_centre";\
}\
##path/diagonal_edge {\
	icon_state = "diagonal_edge";\
}

/// White tiles
/obj/effect/floor_decal/tile/white
	name = "white tile decal"
	color = COLOR_WHITE

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/white)

/// Blue tiles
/obj/effect/floor_decal/tile/blue
	name = "blue tile decal"
	color = "#52B4E9"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/blue)

/// Dark blue tiles
/obj/effect/floor_decal/tile/dark_blue
	name = "dark blue tile decal"
	color = "#486091"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dark_blue)

/// Green tiles

/obj/effect/floor_decal/tile/green
	name = "green tile decal"
	color = "#9FED58"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/green)

/// Dark green tiles

/obj/effect/floor_decal/tile/dark_green
	name = "dark green tile decal"
	color = "#439C1E"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dark_green)

/// Yellow tiles

/obj/effect/floor_decal/tile/yellow
	name = "yellow tile decal"
	color = "#EFB341"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/yellow)

/// Sunflower Yellow tiles

/obj/effect/floor_decal/tile/sunflower_yellow
	name = "sunflower yellow tile decal"
	color = "#D8B100"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/sunflower_yellow)

/// Red tiles

/obj/effect/floor_decal/tile/red
	name = "red tile decal"
	color = "#DE3A3A"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/red)

/// Dark red tiles

/obj/effect/floor_decal/tile/dark_red
	name = "dark red tile decal"
	color = "#B11111"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dark_red)

/// Bar tiles

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/red)

/// Dark red tiles

/obj/effect/floor_decal/tile/dark_red
	name = "dark red tile decal"
	color = "#B11111"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dark_red)

/// Neon red tiles

/obj/effect/floor_decal/tile/neon_red
	name = "neon red tile decal"
	color = "#C40000"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/neon_red)

/// Blood red tiles

/obj/effect/floor_decal/tile/blood_red
	name = "blood red tile decal"
	color = "#640000"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/blood_red)

/// Bar tiles

/obj/effect/floor_decal/tile/bar
	name = "bar tile decal"
	color = "#791500"
	alpha = 130

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/bar)

/// Purple tiles

/obj/effect/floor_decal/tile/purple
	name = "purple tile decal"
	color = "#D381C9"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/purple)

/// Dark Purple tiles

/obj/effect/floor_decal/tile/dark_purple
	name = "dark purple tile decal"
	color = "#2B0F42"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dark_purple)

/// Brown tiles

/obj/effect/floor_decal/tile/brown
	name = "brown tile decal"
	color = "#A46106"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/brown)

/// Neutral tiles

/obj/effect/floor_decal/tile/neutral
	name = "neutral tile decal"
	color = "#D4D4D4"
	alpha = 50

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/neutral)

/// Dark tiles

/obj/effect/floor_decal/tile/dark
	name = "dark tile decal"
	color = "#0e0f0f"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dark)

/// Orange trimlines
/obj/effect/floor_decal/tile/orange
	name = "orange tile decal"
	color = "#E5511B"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/orange)

/// Dirty Orange trimlines
/obj/effect/floor_decal/tile/dirty_orange
	name = "dirty orange tile decal"
	color = "#973700"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/dirty_orange)

/// Cyan tiles

/obj/effect/floor_decal/tile/cyan
	name = "cyan tile decal"
	color = "#00BCBC"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/cyan)

/*
/// SCP-SPECIFIC TILE COLORS BEYOND THIS POINT.
*/

/// LCZ SCP tiles
/obj/effect/floor_decal/tile/lcz_tan
	name = "lcz tile decal"
	color = "#E0C276"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/lcz_tan)

/// EZ SCP tiles
/obj/effect/floor_decal/tile/ez_orange
	name = "ez tile decal"
	color = "#ce8245"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/ez_orange)

/// CDCZ SCP tiles
/obj/effect/floor_decal/tile/cdcz_orange
	name = "cdcz tile decal"
	color = "#ce620a"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/cdcz_orange)

/// ScD SCP tiles
/obj/effect/floor_decal/tile/science_blue
	name = "science tile decal"
	color = "#0545B5"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/science_blue)

/// MTF tiles

/obj/effect/floor_decal/tile/mtf
	name = "mtf blue tile decal"
	color = "#272B5B"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/mtf)

/// EID tiles

/obj/effect/floor_decal/tile/eid
	name = "external & internal affairs blue tile decal"
	color = "#4d7da5"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/eid)

/// Safe Green tiles

/obj/effect/floor_decal/tile/safe_green
	name = "safe green tile decal"
	color = COLOR_SAFE_GREEN

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/safe_green)

/// Euclid Yellow tiles

/obj/effect/floor_decal/tile/euclid_yellow
	name = "euclid yellow tile decal"
	color = COLOR_EUCLID_YELLOW

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/euclid_yellow)

/// Keter Red tiles

/obj/effect/floor_decal/tile/keter_red
	name = "keter red tile decal"
	color = COLOR_KETER_RED

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/keter_red)

/// Thaumiel SCP trimlines
/obj/effect/floor_decal/tile/thaumiel
	name = "thaumiel tile decal"
	color = "#2A3856"

TILE_DECAL_SUBTYPE_HELPER(/obj/effect/floor_decal/tile/thaumiel)

#undef TILE_DECAL_SUBTYPE_HELPER

/// Trimlines
/obj/effect/floor_decal/trimline
	alpha = 110
	icon_state = "trimline_box"

/// Automatically generates all trimlines for a decal with the given path.
#define TRIMLINE_SUBTYPE_HELPER(path)\
##path/line {\
	icon_state = "trimline";\
}\
##path/corner {\
	icon_state = "trimline_corner";\
}\
##path/end {\
	icon_state = "trimline_end";\
}\
##path/arrow_cw {\
	icon_state = "trimline_arrow_cw";\
}\
##path/arrow_ccw {\
	icon_state = "trimline_arrow_ccw";\
}\
##path/warning {\
	icon_state = "trimline_warn";\
}\
##path/mid_joiner {\
	icon_state = "trimline_mid";\
}\
##path/corner_long {\
	icon_state = "trimline_corner_long";\
}\
##path/corner_long_alt {\
	icon_state = "trimline_corner_long_alt";\
}\
##path/filled {\
	icon_state = "trimline_box_fill";\
}\
##path/filled/line {\
	icon_state = "trimline_fill";\
}\
##path/filled/corner {\
	icon_state = "trimline_corner_fill";\
}\
##path/filled/end {\
	icon_state = "trimline_end_fill";\
}\
##path/filled/arrow_cw {\
	icon_state = "trimline_arrow_cw_fill";\
}\
##path/filled/arrow_ccw {\
	icon_state = "trimline_arrow_ccw_fill";\
}\
##path/filled/warning {\
	icon_state = "trimline_warn_fill";\
}\
##path/filled/warning/corner {\
	icon_state = "trimline_corner_warn_fill";\
}\
##path/filled/mid_joiner {\
	icon_state = "trimline_mid_fill";\
}\
##path/filled/shrink_cw {\
	icon_state = "trimline_shrink_cw";\
}\
##path/filled/shrink_ccw {\
	icon_state = "trimline_shrink_ccw";\
}


/// White trimlines
/obj/effect/floor_decal/trimline/white
	color = COLOR_WHITE

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/white)

/// Red trimlines
/obj/effect/floor_decal/trimline/red
	color = "#DE3A3A"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/red)

/// Dark red trimlines
/obj/effect/floor_decal/trimline/dark_red
	color = "#B11111"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/dark_red)

/// Neon red trimlines
/obj/effect/floor_decal/trimline/neon_red
	color = "#C40000"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/neon_red)

/// Blood red trimlines
/obj/effect/floor_decal/trimline/blood_red
	color = "#640000"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/blood_red)

/// Green trimlines
/obj/effect/floor_decal/trimline/green
	color = "#9FED58"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/green)

/// Dark green Trimlines
/obj/effect/floor_decal/trimline/dark_green
	color = "#439C1E"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/dark_green)

/// Blue trimlines
/obj/effect/floor_decal/trimline/blue
	color = "#52B4E9"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/blue)

/// Dark blue trimlines
/obj/effect/floor_decal/trimline/dark_blue
	color = "#486091"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/dark_blue)

/// Yellow trimlines
/obj/effect/floor_decal/trimline/yellow
	color = "#EFB341"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/yellow)

/// Sunflower trimlines
/obj/effect/floor_decal/trimline/sunflower_yellow
	color = "#D8B100"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/sunflower_yellow)

/// Purple trimlines
/obj/effect/floor_decal/trimline/purple
	color = "#D381C9"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/purple)

/// Dark Purple trimlines
/obj/effect/floor_decal/trimline/dark_purple
	color = "#2B0F42"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/dark_purple)

/// Brown trimlines
/obj/effect/floor_decal/trimline/brown
	color = "#A46106"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/brown)

/// Neutral trimlines
/obj/effect/floor_decal/trimline/neutral
	color = "#D4D4D4"
	alpha = 50

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/neutral)

/// Orange trimlines
/obj/effect/floor_decal/trimline/orange
	color = "#E5511B"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/orange)

/// Dirty Orange trimlines
/obj/effect/floor_decal/trimline/dirty_orange
	color = "#973700"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/dirty_orange)

/// Cyan trimlines
/obj/effect/floor_decal/trimline/cyan
	color = "#00BCBC"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/cyan)

/*
/// SCP-SPECIFIC TILE COLORS BEYOND THIS POINT.
*/

/// LCZ SCP trimlines
/obj/effect/floor_decal/trimline/lcz_tan
	color = "#E0C276"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/lcz_tan)

/// EZ SCP trimlines
/obj/effect/floor_decal/trimline/ez_orange
	color = "#ce8245"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/ez_orange)

/// CDCZ SCP trimlines
/obj/effect/floor_decal/trimline/cdcz_orange
	color = "#ce620a"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/cdcz_orange)

/// ScD SCP trimlines
/obj/effect/floor_decal/trimline/science_blue
	color = "#0545B5"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/science_blue)

/// MTF trimlines
/obj/effect/floor_decal/trimline/mtf
	color = "#272B5B"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/mtf)

/// EID trimlines
/obj/effect/floor_decal/trimline/eid
	color = "#4d7da5"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/eid)

/// Safe SCP trimlines
/obj/effect/floor_decal/trimline/safe
	color = "#365034"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/safe)

/// Euclid SCP trimlines
/obj/effect/floor_decal/trimline/euclid
	color = "#635424"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/euclid)

/// Keter SCP trimlines
/obj/effect/floor_decal/trimline/keter
	color = "#65261E"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/keter)

/// Thaumiel SCP trimlines
/obj/effect/floor_decal/trimline/thaumiel
	color = "#2A3856"

TRIMLINE_SUBTYPE_HELPER(/obj/effect/floor_decal/trimline/keter_red)

#undef TRIMLINE_SUBTYPE_HELPER
