/obj/effect/floor_decal/reset
	name = "reset marker"

/obj/effect/floor_decal/reset/LateInitialize()
	SHOULD_CALL_PARENT(FALSE)
	var/turf/T = get_turf(src)
	T.remove_decals()
	T.update_icon()
	atom_flags |= ATOM_FLAG_INITIALIZED
	return INITIALIZE_HINT_QDEL

/obj/effect/floor_decal/carpet
	name = "brown carpet"
	icon = 'icons/turf/flooring/carpet.dmi'
	icon_state = "brown_edges"

/obj/effect/floor_decal/carpet/blue
	name = "blue carpet"
	icon_state = "blue1_edges"

/obj/effect/floor_decal/carpet/blue2
	name = "pale blue carpet"
	icon_state = "blue2_edges"

/obj/effect/floor_decal/carpet/purple
	name = "purple carpet"
	icon_state = "purple_edges"

/obj/effect/floor_decal/carpet/orange
	name = "orange carpet"
	icon_state = "orange_edges"

/obj/effect/floor_decal/carpet/green
	name = "green carpet"
	icon_state = "green_edges"

/obj/effect/floor_decal/carpet/red
	name = "red carpet"
	icon_state = "red_edges"

/obj/effect/floor_decal/carpet/corners
	name = "brown carpet"
	icon_state = "brown_corners"

/obj/effect/floor_decal/carpet/blue/corners
	name = "blue carpet"
	icon_state = "blue1_corners"

/obj/effect/floor_decal/carpet/blue2/corners
	name = "pale blue carpet"
	icon_state = "blue2_corners"

/obj/effect/floor_decal/carpet/purple/corners
	name = "purple carpet"
	icon_state = "purple_corners"

/obj/effect/floor_decal/carpet/orange/corners
	name = "orange carpet"
	icon_state = "orange_corners"

/obj/effect/floor_decal/carpet/green/corners
	name = "green carpet"
	icon_state = "green_corners"

/obj/effect/floor_decal/carpet/red/corners
	name = "red carpet"
	icon_state = "red_corners"

/obj/effect/floor_decal/corner
	icon_state = "corner_white"
	alpha = 229

/obj/effect/floor_decal/corner/black
	name = "black corner"
	color = "#333333"

/obj/effect/floor_decal/corner/black/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/black/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/black/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/black/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/black/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/black/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/black/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/black/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/black/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/black/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/blue
	name = "blue corner"
	color = COLOR_BLUE_GRAY

/obj/effect/floor_decal/corner/blue/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/blue/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/blue/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/blue/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/blue/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/blue/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/blue/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/blue/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/blue/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/blue/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/paleblue
	name = "pale blue corner"
	color = COLOR_PALE_BLUE_GRAY

/obj/effect/floor_decal/corner/paleblue/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/paleblue/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/paleblue/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/paleblue/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/paleblue/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/paleblue/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/paleblue/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/paleblue/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/paleblue/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/paleblue/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/green
	name = "green corner"
	color = COLOR_GREEN_GRAY

/obj/effect/floor_decal/corner/green/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/green/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/green/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/green/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/green/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/green/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/green/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/green/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/green/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/green/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/lime
	name = "lime corner"
	color = COLOR_PALE_GREEN_GRAY

/obj/effect/floor_decal/corner/lime/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/lime/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/lime/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/lime/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/lime/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/lime/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/lime/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/lime/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/lime/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/lime/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/yellow
	name = "yellow corner"
	color = COLOR_BROWN

/obj/effect/floor_decal/corner/yellow/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/yellow/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/yellow/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/yellow/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/yellow/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/yellow/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/yellow/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/yellow/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/yellow/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/yellow/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/beige
	name = "beige corner"
	color = COLOR_BEIGE

/obj/effect/floor_decal/corner/beige/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/beige/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/beige/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/beige/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/beige/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/beige/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/beige/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/beige/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/beige/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/beige/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/red
	name = "red corner"
	color = COLOR_RED_GRAY

/obj/effect/floor_decal/corner/red/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/red/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/red/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/red/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/red/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/red/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/red/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/red/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/red/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/red/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/keter
	name = "keter red corner"
	color = COLOR_KETER_RED

/obj/effect/floor_decal/corner/keter/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/keter/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/keter/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/keter/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/keter/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/keter/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/keter/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/keter/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/keter/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/keter/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/safe
	name = "safe green corner"
	color = COLOR_SAFE_GREEN

/obj/effect/floor_decal/corner/safe/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/safe/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/safe/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/safe/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/safe/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/safe/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/safe/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/safe/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/safe/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/safe/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/euclid
	name = "euclid yellow corner"
	color = COLOR_EUCLID_YELLOW

/obj/effect/floor_decal/corner/euclid/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/euclid/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/euclid/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/euclid/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/euclid/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/euclid/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/euclid/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/euclid/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/euclid/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/euclid/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/pink
	name = "pink corner"
	color = COLOR_PALE_RED_GRAY

/obj/effect/floor_decal/corner/pink/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/pink/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/pink/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/pink/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/pink/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/pink/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/pink/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/pink/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/pink/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/pink/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/purple
	name = "purple corner"
	color = COLOR_PURPLE_GRAY

/obj/effect/floor_decal/corner/purple/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/purple/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/purple/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/purple/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/purple/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/purple/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/purple/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/purple/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/purple/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/purple/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/mauve
	name = "mauve corner"
	color = COLOR_PALE_PURPLE_GRAY

/obj/effect/floor_decal/corner/mauve/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/mauve/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/mauve/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/mauve/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/mauve/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/mauve/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/mauve/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/mauve/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/mauve/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/mauve/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/orange
	name = "orange corner"
	color = COLOR_DARK_ORANGE

/obj/effect/floor_decal/corner/orange/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/orange/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/orange/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/orange/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/orange/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/orange/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/orange/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/orange/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/orange/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/orange/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/brown
	name = "brown corner"
	color = COLOR_DARK_BROWN

/obj/effect/floor_decal/corner/brown/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/brown/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/brown/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/brown/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/brown/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/brown/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/brown/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/brown/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/brown/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/brown/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/white
	name = "white corner"
	icon_state = "corner_white"

/obj/effect/floor_decal/corner/white/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/white/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/white/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/white/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/white/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/grey
	name = "grey corner"
	color = "#8d8c8c"

/obj/effect/floor_decal/corner/grey/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/grey/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/grey/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/white/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/grey/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/grey/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/white/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/white/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/white/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/white/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/grey/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/grey/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/grey/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/grey/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/grey/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/grey/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/grey/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/lightgrey
	name = "lightgrey corner"
	color = "#a8b2b6"

/obj/effect/floor_decal/corner/lightgrey/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/lightgrey/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/lightgrey/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/lightgrey/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/lightgrey/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/lightgrey/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/lightgrey/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/lightgrey/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/lightgrey/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/lightgrey/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/b_green
	name = "bottle green corner"
	color = COLOR_PALE_BTL_GREEN

/obj/effect/floor_decal/corner/b_green/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/b_green/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/b_green/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/b_green/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/b_green/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/b_green/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/b_green/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/b_green/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/b_green/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/b_green/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/corner/research
	name = "research corner"
	color = COLOR_RESEARCH

/obj/effect/floor_decal/corner/research/diagonal
	icon_state = "corner_white_diagonal"

/obj/effect/floor_decal/corner/research/three_quarters
	icon_state = "corner_white_three_quarters"

/obj/effect/floor_decal/corner/research/full
	icon_state = "corner_white_full"

/obj/effect/floor_decal/corner/research/border
	icon_state = "bordercolor"

/obj/effect/floor_decal/corner/research/half
	icon_state = "bordercolorhalf"

/obj/effect/floor_decal/corner/research/mono
	icon_state = "bordercolormonofull"

/obj/effect/floor_decal/corner/research/bordercorner
	icon_state = "bordercolorcorner"

/obj/effect/floor_decal/corner/research/bordercorner2
	icon_state = "bordercolorcorner2"

/obj/effect/floor_decal/corner/research/borderfull
	icon_state = "bordercolorfull"

/obj/effect/floor_decal/corner/research/bordercee
	icon_state = "bordercolorcee"

/obj/effect/floor_decal/spline/plain
	name = "spline - plain"
	icon_state = "spline_plain"
	alpha = 229

/obj/effect/floor_decal/spline/plain/black
	color = "#333333"

/obj/effect/floor_decal/spline/plain/blue
	color = COLOR_BLUE_GRAY

/obj/effect/floor_decal/spline/plain/paleblue
	color = COLOR_PALE_BLUE_GRAY

/obj/effect/floor_decal/spline/plain/green
	color = COLOR_GREEN_GRAY

/obj/effect/floor_decal/spline/plain/lime
	color = COLOR_PALE_GREEN_GRAY

/obj/effect/floor_decal/spline/plain/yellow
	color = COLOR_BROWN

/obj/effect/floor_decal/spline/plain/beige
	color = COLOR_BEIGE

/obj/effect/floor_decal/spline/plain/red
	color = COLOR_RED_GRAY

/obj/effect/floor_decal/spline/plain/pink
	color = COLOR_PALE_RED_GRAY

/obj/effect/floor_decal/spline/plain/purple
	color = COLOR_PURPLE_GRAY

/obj/effect/floor_decal/spline/plain/mauve
	color = COLOR_PALE_PURPLE_GRAY

/obj/effect/floor_decal/spline/plain/orange
	color = COLOR_DARK_ORANGE

/obj/effect/floor_decal/spline/plain/brown
	color = COLOR_DARK_BROWN

/obj/effect/floor_decal/spline/plain/white
	color = COLOR_WHITE

/obj/effect/floor_decal/spline/plain/grey
	color = "#8d8c8c"

/obj/effect/floor_decal/siding
	icon_state = "siding_plain"

/obj/effect/floor_decal/siding/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/white
	color = "#BCBCBC"

/obj/effect/floor_decal/siding/white/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/white/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/white/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/red
	color = "#DE3A3A"

/obj/effect/floor_decal/siding/red/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/red/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/red/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/dark_red
	color = "#B11111"

/obj/effect/floor_decal/siding/dark_red/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/dark_red/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/dark_red/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/green
	color = "#9FED58"

/obj/effect/floor_decal/siding/green/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/green/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/green/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/dark_green
	color = "#439C1E"

/obj/effect/floor_decal/siding/dark_green/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/dark_green/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/dark_green/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/blue
	color = "#52B4E9"

/obj/effect/floor_decal/siding/blue/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/blue/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/blue/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/dark_blue
	color = "#486091"

/obj/effect/floor_decal/siding/dark_blue/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/dark_blue/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/dark_blue/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/yellow
	color = "#EFB341"

/obj/effect/floor_decal/siding/yellow/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/yellow/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/yellow/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/purple
	color = "#D381C9"

/obj/effect/floor_decal/siding/purple/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/purple/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/purple/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/brown
	color = "#A46106"

/obj/effect/floor_decal/siding/brown/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/brown/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/brown/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/dark
	color = "#474747"

/obj/effect/floor_decal/siding/dark/corner
	icon_state = "siding_plain_corner"

/obj/effect/floor_decal/siding/dark/inner_corner
	icon_state = "siding_plain_corner_inner"

/obj/effect/floor_decal/siding/dark/end
	icon_state = "siding_plain_end"

/obj/effect/floor_decal/siding/wood
	icon_state = "siding_wood"
	color = WOOD_COLOR_GENERIC

/obj/effect/floor_decal/siding/wood/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/wood/mahogany
	color = WOOD_COLOR_RICH

/obj/effect/floor_decal/siding/wood/mahogany/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/mahogany/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/wood/maple
	color = WOOD_COLOR_PALE

/obj/effect/floor_decal/siding/wood/maple/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/maple/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/wood/ebony
	color = WOOD_COLOR_BLACK

/obj/effect/floor_decal/siding/wood/ebony/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/ebony/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/wood/walnut
	color = WOOD_COLOR_CHOCOLATE

/obj/effect/floor_decal/siding/wood/walnut/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/walnut/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/wood/bamboo
	color = WOOD_COLOR_PALE2

/obj/effect/floor_decal/siding/wood/bamboo/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/bamboo/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/wood/yew
	color = WOOD_COLOR_YELLOW

/obj/effect/floor_decal/siding/wood/yew/corner
	icon_state = "siding_wood_corner"

/obj/effect/floor_decal/siding/wood/yew/end
	icon_state = "siding_wood_end"

/obj/effect/floor_decal/siding/thinplating
	icon_state = "siding_thinplating"
	color = "#757476"

/obj/effect/floor_decal/siding/thinplating/corner
	icon_state = "siding_thinplating_corner"

/obj/effect/floor_decal/siding/thinplating/end
	icon_state = "siding_thinplating_end"

/obj/effect/floor_decal/siding/thinplating/light
	color = COLOR_WHITE

/obj/effect/floor_decal/siding/thinplating/light/corner
	icon_state = "siding_thinplating_corner"

/obj/effect/floor_decal/siding/thinplating/light/end
	icon_state = "siding_thinplating_end"

/obj/effect/floor_decal/siding/thinplating/dark
	icon_state = "siding_thinplating"
	color = "#3d3e44"

/obj/effect/floor_decal/siding/thinplating/dark/corner
	icon_state = "siding_thinplating_corner"

/obj/effect/floor_decal/siding/thinplating/dark/end
	icon_state = "siding_thinplating_end"

/obj/effect/floor_decal/siding/thinplating/terracotta
	icon_state = "siding_thinplating"
	color = "#b84221"

/obj/effect/floor_decal/siding/thinplating/terracotta/corner
	icon_state = "siding_thinplating_corner"

/obj/effect/floor_decal/siding/thinplating/terracotta/end
	icon_state = "siding_thinplating_end"

/obj/effect/floor_decal/siding/wideplating
	icon_state = "siding_wideplating"
	color = "#757476"

/obj/effect/floor_decal/siding/wideplating/corner
	icon_state = "siding_wideplating_corner"

/obj/effect/floor_decal/siding/wideplating/end
	icon_state = "siding_wideplating_end"

/obj/effect/floor_decal/siding/wideplating/light
	color = COLOR_WHITE

/obj/effect/floor_decal/siding/wideplating/light/corner
	icon_state = "siding_wideplating_corner"

/obj/effect/floor_decal/siding/wideplating/light/end
	icon_state = "siding_wideplating_end"

/obj/effect/floor_decal/siding/wideplating/dark
	icon_state = "siding_wideplating"
	color = "#3d3e44"

/obj/effect/floor_decal/siding/wideplating/dark/corner
	icon_state = "siding_wideplating_corner"

/obj/effect/floor_decal/siding/wideplating/dark/end
	icon_state = "siding_wideplating_end"

/obj/effect/floor_decal/siding/wideplating/terracotta
	icon_state = "siding_wideplating"
	color = "#b84221"

/obj/effect/floor_decal/siding/wideplating/terracotta/corner
	icon_state = "siding_wideplating_corner"

/obj/effect/floor_decal/siding/wideplating/terracotta/end
	icon_state = "siding_wideplating_end"

/obj/effect/floor_decal/spline/fancy
	name = "spline - fancy"
	icon_state = "spline_fancy"

/obj/effect/floor_decal/spline/fancy/black
	color = COLOR_GRAY

/obj/effect/floor_decal/spline/fancy/black/corner
	icon_state = "spline_fancy_corner"

/obj/effect/floor_decal/spline/fancy/wood
	name = "spline - wood"
	color = "#cb9e04"

/obj/effect/floor_decal/spline/fancy/wood/corner
	icon_state = "spline_fancy_corner"

/obj/effect/floor_decal/spline/fancy/wood/cee
	icon_state = "spline_fancy_cee"

/obj/effect/floor_decal/spline/fancy/wood/three_quarters
	icon_state = "spline_fancy_full"

/obj/effect/floor_decal/stripes/line
	icon_state = "warningline"

/obj/effect/floor_decal/stripes/end
	icon_state = "warn_end"

/obj/effect/floor_decal/stripes/corner
	icon_state = "warninglinecorner"

/obj/effect/floor_decal/stripes/box
	icon_state = "warn_box"

/obj/effect/floor_decal/stripes/full
	icon_state = "warn_full"

/obj/effect/floor_decal/stripes/white/line
	icon_state = "warningline_white"

/obj/effect/floor_decal/stripes/white/end
	icon_state = "warn_end_white"

/obj/effect/floor_decal/stripes/white/corner
	icon_state = "warninglinecorner_white"

/obj/effect/floor_decal/stripes/white/box
	icon_state = "warn_box_white"

/obj/effect/floor_decal/stripes/white/full
	icon_state = "warn_full_white"

/obj/effect/floor_decal/stripes/red/line
	icon_state = "warningline_red"

/obj/effect/floor_decal/stripes/red/end
	icon_state = "warn_end_red"

/obj/effect/floor_decal/stripes/red/corner
	icon_state = "warninglinecorner_red"

/obj/effect/floor_decal/stripes/red/box
	icon_state = "warn_box_red"

/obj/effect/floor_decal/stripes/red/full
	icon_state = "warn_full_red"

/obj/effect/floor_decal/delivery
	icon_state = "delivery"

/obj/effect/floor_decal/delivery/white
	icon_state = "delivery_white"

/obj/effect/floor_decal/delivery/red
	icon_state = "delivery_red"

/obj/effect/floor_decal/bot
	icon_state = "bot"

/obj/effect/floor_decal/bot/right
	icon_state = "bot_right"

/obj/effect/floor_decal/bot/left
	icon_state = "bot_left"

/obj/effect/floor_decal/bot_white
	icon_state = "bot_white"

/obj/effect/floor_decal/bot_white/right
	icon_state = "bot_right_white"

/obj/effect/floor_decal/bot_white/left
	icon_state = "bot_left_white"

/obj/effect/floor_decal/bot_red
	icon_state = "bot_red"

/obj/effect/floor_decal/bot_red/right
	icon_state = "bot_right_red"

/obj/effect/floor_decal/bot_red/left
	icon_state = "bot_left_red"

/obj/effect/floor_decal/loading_area
	icon_state = "loadingarea"

/obj/effect/floor_decal/loading_area/white
	icon_state = "loadingarea_white"

/obj/effect/floor_decal/loading_area/red
	icon_state = "loadingarea_red"

/obj/effect/floor_decal/caution
	icon_state = "caution"

/obj/effect/floor_decal/caution/white
	icon_state = "caution_white"

/obj/effect/floor_decal/caution/red
	icon_state = "caution_red"

/obj/effect/floor_decal/caution/stand_clear
	icon_state = "stand_clear"

/obj/effect/floor_decal/caution/stand_clear/white
	icon_state = "stand_clear_white"

/obj/effect/floor_decal/caution/stand_clear/red
	icon_state = "stand_clear_red"

/obj/effect/floor_decal/arrows
	icon_state = "arrows"

/obj/effect/floor_decal/arrows/white
	icon_state = "arrows_white"

/obj/effect/floor_decal/arrows/red
	icon_state = "arrows_red"

/obj/effect/floor_decal/box
	icon_state = "box"

/obj/effect/floor_decal/box/corners
	icon_state = "box_corners"

/obj/effect/floor_decal/box/white
	icon_state = "box_white"

/obj/effect/floor_decal/box/white/corners
	icon_state = "box_corners_white"

/obj/effect/floor_decal/box/red
	icon_state = "box_red"

/obj/effect/floor_decal/box/red/corners
	icon_state = "box_corners_red"

/obj/effect/floor_decal/plaque
	name = "plaque"
	icon_state = "plaque"

/obj/effect/floor_decal/asteroid
	name = "random asteroid rubble"
	icon_state = "asteroid0"

/obj/effect/floor_decal/beach
	name = "sandy border"
	icon = 'icons/misc/beach.dmi'
	icon_state = "beachborder"

/obj/effect/floor_decal/beach/corner
	icon_state = "beachbordercorner"

/obj/effect/floor_decal/asteroid/New()
	icon_state = "asteroid[rand(0,9)]"
	..()

/obj/effect/floor_decal/chapel
	name = "chapel"
	icon_state = "chapel"

/obj/effect/floor_decal/ss13/l1
	name = "L1"
	icon_state = "L1"

/obj/effect/floor_decal/ss13/l2
	name = "L2"
	icon_state = "L2"

/obj/effect/floor_decal/ss13/l3
	name = "L3"
	icon_state = "L3"

/obj/effect/floor_decal/ss13/l4
	name = "L4"
	icon_state = "L4"

/obj/effect/floor_decal/ss13/l5
	name = "L5"
	icon_state = "L5"

/obj/effect/floor_decal/ss13/l6
	name = "L6"
	icon_state = "L6"

/obj/effect/floor_decal/ss13/l7
	name = "L7"
	icon_state = "L7"

/obj/effect/floor_decal/ss13/l8
	name = "L8"
	icon_state = "L8"

/obj/effect/floor_decal/ss13/l9
	name = "L9"
	icon_state = "L9"

/obj/effect/floor_decal/ss13/l10
	name = "L10"
	icon_state = "L10"

/obj/effect/floor_decal/ss13/l11
	name = "L11"
	icon_state = "L11"

/obj/effect/floor_decal/ss13/l12
	name = "L12"
	icon_state = "L12"

/obj/effect/floor_decal/ss13/l13
	name = "L13"
	icon_state = "L13"

/obj/effect/floor_decal/ss13/l14
	name = "L14"
	icon_state = "L14"

/obj/effect/floor_decal/ss13/l15
	name = "L15"
	icon_state = "L15"

/obj/effect/floor_decal/ss13/l16
	name = "L16"
	icon_state = "L16"

/obj/effect/floor_decal/sign
	name = "floor sign"
	icon_state = "white_1"

/obj/effect/floor_decal/sign/two
	icon_state = "white_2"

/obj/effect/floor_decal/sign/a
	icon_state = "white_a"

/obj/effect/floor_decal/sign/b
	icon_state = "white_b"

/obj/effect/floor_decal/sign/c
	icon_state = "white_c"

/obj/effect/floor_decal/sign/d
	icon_state = "white_d"

/obj/effect/floor_decal/sign/ex
	icon_state = "white_ex"

/obj/effect/floor_decal/sign/m
	icon_state = "white_m"

/obj/effect/floor_decal/sign/cmo
	icon_state = "white_cmo"

/obj/effect/floor_decal/sign/v
	icon_state = "white_v"

/obj/effect/floor_decal/sign/p
	icon_state = "white_p"

/obj/effect/floor_decal/sign/or1
	icon_state = "white_or1"

/obj/effect/floor_decal/sign/or2
	icon_state = "white_or2"

/obj/effect/floor_decal/sign/tr
	icon_state = "white_tr"

/obj/effect/floor_decal/sign/pop
	icon_state = "white_pop"

/obj/effect/floor_decal/solarpanel
	icon_state = "solarpanel"

/obj/effect/floor_decal/snow
	icon = 'icons/turf/overlays.dmi'
	icon_state = "snowfloor"

/obj/effect/floor_decal/floordetail
	layer = TURF_DETAIL_LAYER
	color = COLOR_GUNMETAL
	icon_state = "manydot"
	appearance_flags = 0

/obj/effect/floor_decal/floordetail/New(newloc, newdir, newcolour)
	color = null //color is here just for map preview, if left it applies both our and tile colors.
	..()

/obj/effect/floor_decal/floordetail/tiled
	icon_state = "manydot_tiled"

/obj/effect/floor_decal/floordetail/pryhole
	icon_state = "pryhole"

/obj/effect/floor_decal/floordetail/edgedrain
	icon_state = "edge"

/obj/effect/floor_decal/floordetail/traction
	icon_state = "traction"

/obj/effect/floor_decal/ntlogo
	icon_state = "ntlogo"

/obj/effect/floor_decal/torchltdlogo
	alpha = 230
	icon = 'icons/turf/flooring/corp_floor.dmi'
	icon_state = "bottomleft"

//Techfloor

/obj/effect/floor_decal/corner_techfloor_gray
	name = "corner techfloorgray"
	icon_state = "corner_techfloor_gray"

/obj/effect/floor_decal/corner_techfloor_gray/diagonal
	name = "corner techfloorgray diagonal"
	icon_state = "corner_techfloor_gray_diagonal"

/obj/effect/floor_decal/corner_techfloor_gray/full
	name = "corner techfloorgray full"
	icon_state = "corner_techfloor_gray_full"

/obj/effect/floor_decal/corner_techfloor_grid
	name = "corner techfloorgrid"
	icon_state = "corner_techfloor_grid"

/obj/effect/floor_decal/corner_techfloor_grid/diagonal
	name = "corner techfloorgrid diagonal"
	icon_state = "corner_techfloor_grid_diagonal"

/obj/effect/floor_decal/corner_techfloor_grid/full
	name = "corner techfloorgrid full"
	icon_state = "corner_techfloor_grid_full"

/obj/effect/floor_decal/corner_steel_grid
	name = "corner steel_grid"
	icon_state = "steel_grid"

/obj/effect/floor_decal/corner_steel_grid/diagonal
	name = "corner tsteel_grid diagonal"
	icon_state = "steel_grid_diagonal"

/obj/effect/floor_decal/corner_steel_grid/full
	name = "corner steel_grid full"
	icon_state = "steel_grid_full"

/obj/effect/floor_decal/borderfloor
	name = "border floor"
	icon_state = "borderfloor_white"
	color = COLOR_GUNMETAL

/obj/effect/floor_decal/borderfloor/corner
	icon_state = "borderfloorcorner_white"

/obj/effect/floor_decal/borderfloor/corner2
	icon_state = "borderfloorcorner2_white"

/obj/effect/floor_decal/borderfloor/full
	icon_state = "borderfloorfull_white"

/obj/effect/floor_decal/borderfloor/cee
	icon_state = "borderfloorcee_white"

/obj/effect/floor_decal/borderfloorblack
	name = "border floor"
	icon_state = "borderfloor_white"
	color = COLOR_DARK_GRAY

/obj/effect/floor_decal/borderfloorblack/corner
	icon_state = "borderfloorcorner_white"

/obj/effect/floor_decal/borderfloorblack/corner2
	icon_state = "borderfloorcorner2_white"

/obj/effect/floor_decal/borderfloorblack/full
	icon_state = "borderfloorfull_white"

/obj/effect/floor_decal/borderfloorblack/cee
	icon_state = "borderfloorcee_white"

/obj/effect/floor_decal/borderfloorwhite
	name = "border floor"
	icon_state = "borderfloor_white"

/obj/effect/floor_decal/borderfloorwhite/corner
	icon_state = "borderfloorcorner_white"

/obj/effect/floor_decal/borderfloorwhite/corner2
	icon_state = "borderfloorcorner2_white"

/obj/effect/floor_decal/borderfloorwhite/full
	icon_state = "borderfloorfull_white"

/obj/effect/floor_decal/borderfloorwhite/cee
	icon_state = "borderfloorcee_white"

/obj/effect/floor_decal/steeldecal
	name = "steel decal"
	icon_state = "steel_decals1"
	color = COLOR_GUNMETAL

/obj/effect/floor_decal/steeldecal/steel_decals1
	icon_state = "steel_decals1"

/obj/effect/floor_decal/steeldecal/steel_decals2
	icon_state = "steel_decals2"

/obj/effect/floor_decal/steeldecal/steel_decals3
	icon_state = "steel_decals3"

/obj/effect/floor_decal/steeldecal/steel_decals4
	icon_state = "steel_decals4"

/obj/effect/floor_decal/steeldecal/steel_decals6
	icon_state = "steel_decals6"

/obj/effect/floor_decal/steeldecal/steel_decals7
	icon_state = "steel_decals7"

/obj/effect/floor_decal/steeldecal/steel_decals8
	icon_state = "steel_decals8"

/obj/effect/floor_decal/steeldecal/steel_decals9
	icon_state = "steel_decals9"

/obj/effect/floor_decal/steeldecal/steel_decals10
	icon_state = "steel_decals10"

/obj/effect/floor_decal/steeldecal/steel_decals_central1
	icon_state = "steel_decals_central1"

/obj/effect/floor_decal/steeldecal/steel_decals_central2
	icon_state = "steel_decals_central2"

/obj/effect/floor_decal/steeldecal/steel_decals_central3
	icon_state = "steel_decals_central3"

/obj/effect/floor_decal/steeldecal/steel_decals_central4
	icon_state = "steel_decals_central4"

/obj/effect/floor_decal/steeldecal/steel_decals_central5
	icon_state = "steel_decals_central5"

/obj/effect/floor_decal/steeldecal/steel_decals_central6
	icon_state = "steel_decals_central6"

/obj/effect/floor_decal/steeldecal/steel_decals_central7
	icon_state = "steel_decals_central7"

/obj/effect/floor_decal/techfloor
	name = "techfloor edges"
	icon_state = "techfloor_edges"

/obj/effect/floor_decal/techfloor/corner
	name = "techfloor corner"
	icon_state = "techfloor_corners"

/obj/effect/floor_decal/techfloor/orange
	name = "techfloor edges"
	icon_state = "techfloororange_edges"

/obj/effect/floor_decal/techfloor/orange/corner
	name = "techfloor corner"
	icon_state = "techfloororange_corners"

/obj/effect/floor_decal/techfloor/hole
	name = "hole left"
	icon_state = "techfloor_hole_left"

/obj/effect/floor_decal/techfloor/hole/right
	name = "hole right"
	icon_state = "techfloor_hole_right"

/obj/effect/floor_decal/stoneborder
	name = "stone border"
	icon_state = "stoneborder"

/obj/effect/floor_decal/stoneborder/corner
	icon_state = "stoneborder_c"
