/turf/simulated/wall
	/// Signature of everything that affects our overlays. Lets on_update_icon()
	/// skip the expensive cut/rebuild when a neighbour's smoothing touches us
	/// without actually changing our appearance.
	var/tmp/wall_icon_signature

/turf/simulated/wall/proc/update_material()
	if(reinf_material)
		construction_stage = 6
	else
		construction_stage = null
	if(!material)
		material = SSmaterials.get_material_by_name(DEFAULT_WALL_MATERIAL)
	material_color = material.wall_color || material.icon_colour
	if(material)
		explosion_resistance = material.explosion_resistance
	if(reinf_material && reinf_material.explosion_resistance > explosion_resistance)
		explosion_resistance = reinf_material.explosion_resistance

	if(reinf_material)
		icon = material.reinforced_wall_icon
		stripe_icon = material.reinforced_wall_stripe_icon
	else
		icon = material.wall_icon
		stripe_icon = material.wall_stripe_icon

	if(reinf_material)
		SetName("reinforced [material.display_name] [material.wall_name]")
		desc = "It seems to be a section of hull reinforced with [reinf_material.display_name] and plated with [material.display_name]."
	else
		SetName("[material.display_name] [material.wall_name]")
		desc = "It seems to be a section of hull plated with [material.display_name]."

	set_opacity(material.opacity >= 0.5)

	SSradiation.resistance_cache.Remove(src)
	update_connections(1)
	update_icon()
	calculate_damage_data()


/turf/simulated/wall/proc/set_material(material/newmaterial, material/newrmaterial)
	material = newmaterial
	reinf_material = newrmaterial
	update_material()

/turf/simulated/wall/on_update_icon()
	if(!material)
		return ..()

	if(density)
		icon_state = "[base_icon_state]-[wall_icon_junction]"
	else if("fwall_open" in icon_states(icon))
		icon_state = "fwall_open"

	if(!damage_overlays[1]) //list hasn't been populated; note that it is always of fixed length, so we must check for membership.
		generate_overlays()

	var/plating_color = manual_wall_color || paint_color || material_color || material.icon_colour
	var/stripe_tint = stripe_color || paint_color || material_color || material.icon_colour
	var/dmg_index = 0
	if(get_damage_value() != 0)
		dmg_index = round((get_damage_percentage() / 100) * damage_overlays.len) + 1
		if(dmg_index > damage_overlays.len)
			dmg_index = damage_overlays.len

	color = plating_color
	var/signature = "[icon]|[icon_state]|[plating_color]|[stripe_icon]|[stripe_tint]|[neighbor_stripe]|[construction_stage]|[density]|[dmg_index]"
	if(signature == wall_icon_signature)
		return ..()
	wall_icon_signature = signature

	var/list/cached_overlays = wall_overlays_cache[signature]
	if(!cached_overlays)
		cached_overlays = list()

		var/image/I
		if(stripe_icon)
			I = image(stripe_icon, "[base_icon_state]-[wall_icon_junction]")
			I.appearance_flags = RESET_COLOR
			I.color = stripe_tint
			cached_overlays += I

		if(neighbor_stripe)
			I = image('icons/turf/walls/neighbor_stripe.dmi', "stripe-[neighbor_stripe]")
			I.appearance_flags = RESET_COLOR
			I.color = stripe_tint
			cached_overlays += I

		if(reinf_material && construction_stage > 0 && construction_stage < 6)
			I = image('icons/turf/walls/decon_states.dmi', "[construction_stage]")
			I.appearance_flags = RESET_COLOR
			cached_overlays += I

		if(dmg_index)
			cached_overlays += damage_overlays[dmg_index]
		wall_overlays_cache[signature] = cached_overlays

	set_overlays(cached_overlays)
	return ..()

/turf/simulated/wall/proc/generate_overlays()
	var/alpha_inc = 256 / damage_overlays.len

	for(var/i = 1; i <= damage_overlays.len; i++)
		var/image/img = image(icon = 'icons/turf/walls.dmi', icon_state = "overlay_damage")
		img.blend_mode = BLEND_MULTIPLY
		img.alpha = (i * alpha_inc) - 1
		damage_overlays[i] = img


/turf/simulated/wall/proc/update_connections(propagate = 0)
	if(!material)
		return
	var/list/wall_dirs = list()
	var/list/wall_icon_dirs = list()
	var/list/other_dirs = list()
	var/list/stripe_dirs = list()

	for(var/turf/T as anything in RANGE_TURFS(src, 1))
		if(istype(T, /turf/simulated/wall))
			var/turf/simulated/wall/W = T
			switch(can_join_with(W))
				if(0)
					continue
				if(1)
					wall_dirs += get_dir(src, W)
					wall_icon_dirs += get_dir(src, W)
				if(2)
					wall_dirs += get_dir(src, W)
					wall_icon_dirs += get_dir(src, W)
					other_dirs += get_dir(src, W)
			if(propagate)
				W.update_connections()
				W.update_icon()

		var/success = FALSE
		var/visual_success = FALSE

		for(var/obj/O in T)
			for(var/b_type in blend_objects)
				if(istype(O, b_type))
					success = TRUE

					if(!istype(O, /obj/machinery/door/window))
						if(istype(O, /obj/machinery/door) \
							|| istype(O, /obj/structure/window/fulltile) \
							|| istype(O, /obj/structure/low_wall) \
							|| istype(O, /obj/structure/wall_frame))
							visual_success = TRUE

					break

			for(var/nb_type in noblend_objects)
				if(istype(O, nb_type))
					success = FALSE
					visual_success = FALSE
					break

		if(success)
			var/direction = get_dir(src, T)
			wall_dirs += direction

			if(direction in GLOB.cardinal)
				other_dirs += direction
				stripe_dirs += direction

			if(visual_success)
				wall_icon_dirs += direction

	wall_connections = dirs_to_corner_states(wall_dirs)
	other_connections = dirs_to_corner_states(other_dirs)

	var/new_junction = 0
	for(var/direction in list(NORTH, SOUTH, EAST, WEST))
		if(direction in wall_icon_dirs)
			new_junction |= direction

	if((new_junction & NORTH) && (new_junction & EAST) && (NORTHEAST in wall_icon_dirs))
		new_junction |= (1<<4)
	if((new_junction & SOUTH) && (new_junction & EAST) && (SOUTHEAST in wall_icon_dirs))
		new_junction |= (1<<5)
	if((new_junction & SOUTH) && (new_junction & WEST) && (SOUTHWEST in wall_icon_dirs))
		new_junction |= (1<<6)
	if((new_junction & NORTH) && (new_junction & WEST) && (NORTHWEST in wall_icon_dirs))
		new_junction |= (1<<7)

	wall_icon_junction = new_junction
	neighbor_stripe = 0
	for(var/direction in stripe_dirs)
		neighbor_stripe |= direction
	icon_state = "[base_icon_state]-[wall_icon_junction]"

/turf/simulated/wall/proc/can_join_with(turf/simulated/wall/W)
	if(material && W.material && material.icon_base == W.material.icon_base)
		if((reinf_material && W.reinf_material) || (!reinf_material && !W.reinf_material))
			return 1
		return 2
	for(var/wb_type in blend_turfs)
		if(istype(W, wb_type))
			return 2
	return 0
