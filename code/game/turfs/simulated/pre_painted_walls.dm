/obj/item/wallpainter

/obj/item/wallpainter/attack_self(mob/user, modifiers)
	. = ..()
	var/wall_paint = alert(user, "Wallpaint", "Wallpaint", "Yes", "No") == "Yes"
	var/wall_trim = alert(user, "Walltrim", "Walltrim", "Yes", "No") == "Yes"

	var/_color = input(user, "Pick Color") as color
	for(var/turf/simulated/wall/W in view(user))
		if(wall_paint)
			W.paint_color = _color
		if(wall_trim)
			W.stripe_color = _color
		W.update_icon()

	for(var/obj/structure/low_wall/L in view(user))
		if(wall_paint)
			L.paint_color = _color
		if(wall_trim)
			L.stripe_color = _color
		L.update_icon()

	for(var/obj/structure/wall_frame/F in view(user))
		if(wall_paint)
			F.paint_color = _color
		if(wall_trim)
			F.stripe_color = _color
		F.update_icon()

/turf/simulated/wall/prepainted
	name = "Pre-Painted Wall"

/turf/simulated/wall/prepainted/Initialize(mapload)
	. = ..(mapload, MATERIAL_STEEL)

/turf/simulated/wall/r_wall/prepainted
	name = "Pre-Painted Reinforced Wall"

/turf/simulated/wall/prepainted/maints
	stripe_color = "#635c20"

/turf/simulated/wall/r_wall/prepainted/maints
	stripe_color = "#635c20"

/turf/simulated/wall/prepainted/lcz
	color = "#FFFFFF"
	paint_color = "#FFFFFF"
	stripe_color = "#E0C276"

/turf/simulated/wall/r_wall/prepainted/lcz
	color = "#FFFFFF"
	paint_color = "#FFFFFF"
	stripe_color = "#E0C276"

/turf/simulated/wall/prepainted/ez
	stripe_color = "#ce8245"

/turf/simulated/wall/r_wall/prepainted/ez
	stripe_color = "#ce8245"

/turf/simulated/wall/prepainted/cdcz
	color = "#838383"
	paint_color = "#838383"
	stripe_color = "#ce620a"

/turf/simulated/wall/r_wall/prepainted/cdcz
	color = "#838383"
	paint_color = "#838383"
	stripe_color = "#ce620a"
