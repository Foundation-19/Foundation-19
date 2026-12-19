/obj/structure/chair
	parent_type = /obj/structure/bed
	name = "chair"
	desc = "You sit in this, either by will or force."
	icon_state = "chair"
	base_icon = "chair"
	buckle_dir = 0
	buckle_lying = 0 //force people to sit up in chairs when buckled
	obj_flags = OBJ_FLAG_ROTATABLE
	health_max = 250
	var/buildstacktype = /obj/item/stack/material/iron
	var/buildstackamount = 1
	var/item_chair = /obj/item/chair
	var/propelled = 0 // Check for fire-extinguisher-driven chairs
	var/frame_icon_state
	buckle_movable = TRUE

/obj/structure/chair/do_simple_ranged_interaction(mob/user)
	if(!buckled_mob && user)
		rotate(user)
	return TRUE

/obj/structure/chair/examine(mob/user)
	. = ..()
	. += SPAN_NOTICE("It's held together by a handful of bolts.")

/obj/structure/chair/dismantle()
	var/turf/drop_location = get_turf(src)
	if(buildstacktype)
		new buildstacktype(drop_location, buildstackamount)
	else if(material)
		material.place_sheet(drop_location)
	if(padding_material)
		padding_material.place_sheet(drop_location)

/obj/structure/chair/attackby(obj/item/W as obj, mob/user as mob)
	..()
	if(!padding_material && istype(W, /obj/item/assembly/shock_kit))
		var/obj/item/assembly/shock_kit/SK = W
		if(!SK.status)
			to_chat(user, SPAN_NOTICE("\The [SK] is not ready to be attached!"))
			return
		if(!user.unEquip(SK))
			return
		var/obj/structure/chair/e_chair/E = new (src.loc, material.name)
		playsound(src.loc, 'sounds/items/Deconstruct.ogg', 50, 1)
		E.setDir(dir)
		E.part = SK
		SK.forceMove(E)
		SK.master = E
		qdel(src)

/obj/structure/chair/post_buckle_mob(mob/living/M)
	. = ..(M)
	update_icon()
	handle_layer()

/obj/structure/chair/on_update_icon()
	icon_state = ""
	cut_overlays()
	var/show_above_occupant = buckled_mob && buckled_mob.dir == NORTH
	var/cache_key = "[base_icon]-[material.name]-chair-[show_above_occupant]"
	var/padding_tint = get_padding_color()
	if(isnull(stool_cache[cache_key]))
		var/image/I = image('icons/obj/furniture.dmi', base_icon)
		var/image/I = image(icon, frame_icon_state || base_icon)
		if(material_alteration & MATERIAL_ALTERATION_COLOR)
			I.color = material.icon_colour
		if(show_above_occupant)
			I.layer = ABOVE_HUMAN_LAYER
		stool_cache[cache_key] = I
	add_overlay(stool_cache[cache_key])

	if(padding_material)
		var/padding_cache_key = "[base_icon]-padding-[padding_material.name]-[padding_tint]-chair-[show_above_occupant]"
	if(padding_material || padding_color)
		var/padding_cache_key = "[base_icon]-padding-[padding_material?.name]-[padding_tint]-chair-[show_above_occupant]"
		if(isnull(stool_cache[padding_cache_key]))
			var/image/I = image(icon, "[base_icon]_padding")
			if(padding_tint)
				I.color = padding_tint
			if(show_above_occupant)
				I.layer = ABOVE_HUMAN_LAYER
			stool_cache[padding_cache_key] = I
		add_overlay(stool_cache[padding_cache_key])

	if(buckled_mob)
		var/armrest_cache_key = "[base_icon]-armrest-[material.name]"
		if(isnull(stool_cache[armrest_cache_key]))
			var/image/I = image(icon, "[base_icon]_armrest")
			I.layer = ABOVE_HUMAN_LAYER
			if(material_alteration & MATERIAL_ALTERATION_COLOR)
				I.color = material.icon_colour
			stool_cache[armrest_cache_key] = I
		add_overlay(stool_cache[armrest_cache_key])
		if(padding_material)
			cache_key = "[base_icon]-padding-armrest-[padding_material.name]-[padding_tint]"
			if(isnull(stool_cache[cache_key]))
				var/image/I = image(icon, "[base_icon]_padding_armrest")
				I.layer = ABOVE_HUMAN_LAYER
				if(padding_tint)
					I.color = padding_tint
				stool_cache[cache_key] = I
			add_overlay(stool_cache[cache_key])

	if(material_alteration & MATERIAL_ALTERATION_NAME)
		SetName(padding_material ? "[padding_material.adjective_name] [initial(name)]" : "[material.adjective_name] [initial(name)]")
	if(material_alteration & MATERIAL_ALTERATION_DESC)
		desc = initial(desc)
		desc += padding_material ? " It's made of [material.use_name] and covered with [padding_material.use_name]." : " It's made of [material.use_name]."

/obj/structure/chair/rotate(mob/user)
	if(!CanPhysicallyInteract(user))
		to_chat(user, SPAN_NOTICE("You can't interact with \the [src] right now!"))
		return

	setDir(turn(dir, 90))
	update_icon()

/obj/structure/chair/setDir(newdir)
	..(newdir)
	handle_rotation(newdir)

/obj/structure/chair/proc/handle_rotation(direction)
	handle_layer()
	if(buckled_mob)
		buckled_mob.setDir(direction)

/obj/structure/chair/proc/handle_layer()
	if(buckled_mob && dir == NORTH)
		layer = ABOVE_HUMAN_LAYER
	else
		layer = OBJ_LAYER

/obj/structure/chair/MouseDrop(over_object, src_location, over_location)
	var/mob/user = usr
	if(over_object != user || !CanMouseDrop(over_object, user) || !item_chair || buckled_mob)
		return
	user.visible_message(SPAN_NOTICE("[user] grabs \the [src.name]."), SPAN_NOTICE("You grab \the [src.name]."))
	var/obj/item/chair/C = new item_chair(loc)
	C.origin_type = type
	C.chair_material = material
	C.buildstacktype = buildstacktype
	C.buildstackamount = buildstackamount
	C.padding_material = padding_material
	C.padding_color = padding_color
	TransferComponents(C)
	user.put_in_hands(C)
	qdel(src)

/obj/structure/chair/padded
	name = "comfy chair"
	icon_state = "chair_padded"
	base_icon = "chair_padded"
	padding_color = rgb(255,255,255)

/obj/structure/chair/padded/brown
	padding_color = "#462f1c"

/obj/structure/chair/padded/beige
	padding_color = "#f0eec6"

/obj/structure/chair/padded/teal
	padding_color = "#75d6d6"

/obj/structure/chair/padded/black
	padding_color = "#3d3c38"

/obj/structure/chair/padded/lime
	padding_color = "#c1f868"

// Leaving this in for the sake of compilation.
/obj/structure/chair/comfy
	name = "comfy chair"
	desc = "It looks comfy."
	icon_state = "comfychair"
	base_icon = "comfychair"
	color = rgb(255,255,255)
	health_max = 70
	buildstackamount = 2
	item_chair = null

/obj/structure/chair/comfy/brown
	color = "#462f1c"

/obj/structure/chair/comfy/beige
	color = "#f0eec6"

/obj/structure/chair/comfy/teal
	color = "#75d6d6"

/obj/structure/chair/comfy/black
	color = "#3d3c38"

/obj/structure/chair/comfy/lime
	color = "#c1f868"

/obj/structure/chair/comfy/shuttle
	name = "shuttle seat"
	desc = "A comfortable, secure seat. It has a more sturdy looking buckling system, for smoother flights."
	icon_state = "shuttle_chair"
	buildstacktype = /obj/item/stack/material/titanium

/obj/structure/chair/comfy/shuttle/tactical
	name = "tactical chair"

/obj/structure/chair/comfy/carp
	name = "carpskin chair"
	desc = "A luxurious chair covered in shimmering purple scales."
	icon_state = "carp_chair"
	base_icon = "carp_chair"
	buildstacktype = null

/obj/structure/chair/office
	name = "swivel chair"
	desc = "The most joyful type of chair, always best paired with a fire extinguisher when your boss isn't looking! Wheee!"
	icon_state = "officechair_dark"
	base_icon = "officechair_dark"
	anchored = FALSE
	buildstackamount = 5
	item_chair = null

/obj/structure/chair/office/Move()
	. = ..()
	if(buckled_mob)
		var/mob/living/occupant = buckled_mob
		if (occupant && (src.loc != occupant.loc))
			if (propelled)
				for (var/mob/O in src.loc)
					if (O != occupant)
						Bump(O)
			else
				unbuckle_mob()

/obj/structure/chair/office/Bump(atom/A)
	..()
	if(!buckled_mob)	return

	if(propelled)
		var/mob/living/occupant = unbuckle_mob()

		var/def_zone = ran_zone()
		var/blocked = 100 * occupant.get_blocked_ratio(def_zone, BRUTE, damage = 10)
		occupant.throw_at(A, 3, propelled)
		occupant.apply_effect(6, STUN, blocked)
		occupant.apply_effect(6, WEAKEN, blocked)
		occupant.adjust_stutter(6 SECONDS * ((100 - blocked) / 100))
		occupant.apply_damage(10, BRUTE, def_zone)
		playsound(src.loc, 'sounds/weapons/punch1.ogg', 50, 1, -1)
		if(istype(A, /mob/living))
			var/mob/living/victim = A
			def_zone = ran_zone()
			blocked = 100 * victim.get_blocked_ratio(def_zone, BRUTE, damage = 10)
			victim.apply_effect(6, STUN, blocked)
			victim.apply_effect(6, WEAKEN, blocked)
			victim.adjust_stutter(6 SECONDS * ((100 - blocked) / 100))
			victim.apply_damage(10, BRUTE, def_zone)
		occupant.visible_message(SPAN_DANGER("[occupant] crashed into \the [A]!"))

/obj/structure/chair/office/tactical
	name = "tactical swivel chair"

/obj/structure/chair/office/light
	icon_state = "officechair_white"
	base_icon = "officechair_white"

/obj/structure/chair/office/stationary
	desc = "The most joyful type of chair, nerfed down to only the spinning, as it's bolted down to the floor.."
	anchored = TRUE
	icon_state = "stationary_officechair_dark"
	base_icon = "stationary_officechair_dark"

/obj/structure/chair/office/stationary/light
	icon_state = "stationary_officechair_white"
	base_icon = "stationary_officechair_white"

/obj/structure/chair/office/comfy
	name = "comfy swivel chair"
	desc = "The most joyful type of chair, always best paired with a fire extinguisher when your boss isn't looking! Wheee! This one is extra comfy!"
	icon_state = "comfy_officechair_dark"
	base_icon = "comfy_officechair_dark"
	buildstackamount = 6

/obj/structure/chair/office/comfy/stationary
	desc = "The most joyful type of chair, nerfed down to only the spinning, as it's bolted down to the floor.."
	anchored = TRUE
	icon_state = "comfy_stationary_officechair_dark"
	base_icon = "comfy_stationary_officechair_dark"

/obj/structure/chair/office/comfy/light
	icon_state = "comfy_officechair_white"
	base_icon = "comfy_officechair_white"

/obj/structure/chair/office/comfy/light/stationary
	desc = "The most joyful type of chair, nerfed down to only the spinning, as it's bolted down to the floor.."
	anchored = TRUE
	icon_state = "comfy_stationary_officechair_white"
	base_icon = "comfy_stationary_officechair_white"

/obj/structure/chair/stool
	name = "stool"
	desc = "Apply butt."
	icon_state = "stool"
	base_icon = "stool"
	can_buckle = FALSE
	buildstackamount = 1
	item_chair = /obj/item/chair/stool

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/chair/stool, 0)

/obj/structure/chair/stool/bar
	name = "bar stool"
	desc = "It has some unsavory stains on it..."
	icon_state = "bar"
	base_icon = "bar"
	item_chair = /obj/item/chair/stool/bar

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/chair/stool/bar, 0)

/obj/structure/chair/wood
	name = "wooden chair"
	desc = "Old is never too old to not be in fashion."
	icon_state = "wooden_chair"
	base_icon = "wooden_chair"
	color = WOOD_COLOR_GENERIC
	buildstacktype = /obj/item/stack/material/wood
	buildstackamount = 3
	item_chair = /obj/item/chair/wood
	buckle_movable = FALSE
	material_alteration = MATERIAL_ALTERATION_COLOR
	var/wood_material = MATERIAL_WOOD

/obj/structure/chair/wood/New(newloc)
	..(newloc, wood_material)

/obj/structure/chair/wood/mahogany
	color = WOOD_COLOR_RICH
	wood_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany

/obj/structure/chair/wood/maple
	color = WOOD_COLOR_PALE
	wood_material = MATERIAL_MAPLE
	buildstacktype = /obj/item/stack/material/wood/maple

/obj/structure/chair/wood/ebony
	color = WOOD_COLOR_BLACK
	wood_material = MATERIAL_EBONY
	buildstacktype = /obj/item/stack/material/wood/ebony

/obj/structure/chair/wood/walnut
	color = WOOD_COLOR_CHOCOLATE
	wood_material = MATERIAL_WALNUT
	buildstacktype = /obj/item/stack/material/wood/walnut

/obj/structure/chair/wood/bamboo
	color = WOOD_COLOR_PALE2
	wood_material = MATERIAL_BAMBOO
	buildstacktype = /obj/item/stack/material/wood/bamboo

/obj/structure/chair/wood/yew
	color = WOOD_COLOR_YELLOW
	wood_material = MATERIAL_YEW
	buildstacktype = /obj/item/stack/material/wood/yew

/obj/structure/chair/wood/wings
	icon_state = "wooden_chair_wings"
	base_icon = "wooden_chair_wings"
	item_chair = /obj/item/chair/wood/wings

/obj/structure/chair/wood/wings/mahogany
	color = WOOD_COLOR_RICH
	wood_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany

/obj/structure/chair/wood/wings/maple
	color = WOOD_COLOR_PALE
	wood_material = MATERIAL_MAPLE
	buildstacktype = /obj/item/stack/material/wood/maple

/obj/structure/chair/wood/wings/ebony
	color = WOOD_COLOR_BLACK
	wood_material = MATERIAL_EBONY
	buildstacktype = /obj/item/stack/material/wood/ebony

/obj/structure/chair/wood/wings/walnut
	color = WOOD_COLOR_CHOCOLATE
	wood_material = MATERIAL_WALNUT
	buildstacktype = /obj/item/stack/material/wood/walnut

/obj/structure/chair/wood/wings/bamboo
	color = WOOD_COLOR_PALE2
	wood_material = MATERIAL_BAMBOO
	buildstacktype = /obj/item/stack/material/wood/bamboo

/obj/structure/chair/wood/wings/yew
	color = WOOD_COLOR_YELLOW
	wood_material = MATERIAL_YEW
	buildstacktype = /obj/item/stack/material/wood/yew

/obj/structure/chair/plastic
	name = "folding plastic chair"
	desc = "No matter how much you squirm, it'll still be uncomfortable."
	icon_state = "plastic_chair"
	base_icon = "plastic_chair"
	health_max = 50
	buildstacktype = /obj/item/stack/material/plastic
	buildstackamount = 2
	item_chair = /obj/item/chair/plastic

/obj/structure/chair/plastic/post_buckle_mob(mob/living/M)
	if(M == buckled_mob)
		M.pixel_y += 2
	else
		M.pixel_y -= 2
	..()

/obj/structure/chair/musical
	name = "musical chair"
	desc = "You listen to this. Either by will or by force."
	icon_state = "chair"
	base_icon = "chair"
	item_chair = /obj/item/chair/musical

/obj/item/chair
	name = "chair"
	desc = "A portable chair used to defend yourself in a bar fight."
	icon = 'icons/obj/furniture.dmi'
	icon_state = "chair_toppled"
	w_class = ITEM_SIZE_HUGE
	force = 8
	throwforce = 10
	throw_range = 3
	var/break_chance = 5
	var/origin_type = /obj/structure/chair
	var/buildstacktype = /obj/item/stack/material/iron
	var/buildstackamount = 1
	var/material/chair_material
	var/material/padding_material
	var/padding_color

/obj/item/chair/attack_self(mob/user)
	plant(user)

/obj/item/chair/proc/plant(mob/user)
	var/turf/placement = get_turf(loc)
	if(!placement)
		return
	for(var/obj/A in placement)
		if(istype(A, /obj/structure/chair) || A.density)
			to_chat(user, SPAN_WARNING("There is already something in the way."))
			return
	user.visible_message(SPAN_NOTICE("[user] unfolds \the [src]."), SPAN_NOTICE("You unfold \the [src]."))
	var/obj/structure/chair/C = new origin_type(placement)
	if(chair_material)
		C.material = chair_material
	C.buildstacktype = buildstacktype
	C.buildstackamount = buildstackamount
	C.padding_material = padding_material
	C.padding_color = padding_color
	C.update_icon()
	C.setDir(user.dir)
	TransferComponents(C)
	qdel(src)

/obj/item/chair/afterattack(atom/target, mob/living/user, proximity)
	. = ..()
	if(!proximity || !prob(break_chance))
		return
	user.visible_message(SPAN_DANGER("[user] smashes \the [src] to pieces against \the [target]!"))
	smash(user)

/obj/item/chair/proc/smash(mob/living/user)
	var/turf/drop_location = get_turf(loc)
	var/remaining_mats = buildstackamount - 1
	if(buildstacktype && remaining_mats > 0)
		for(var/i = 1 to remaining_mats)
			new buildstacktype(drop_location)
	else if(chair_material)
		chair_material.place_sheet(drop_location)
	qdel(src)

/obj/item/chair/stool
	name = "stool"
	icon_state = "stool_toppled"
	origin_type = /obj/structure/chair/stool
	break_chance = 0

/obj/item/chair/stool/bar
	name = "bar stool"
	icon_state = "bar_stool_toppled"
	origin_type = /obj/structure/chair/stool/bar

/obj/item/chair/wood
	name = "wooden chair"
	icon_state = "wooden_chair_toppled"
	origin_type = /obj/structure/chair/wood
	buildstacktype = /obj/item/stack/material/wood
	buildstackamount = 3
	break_chance = 50

/obj/item/chair/wood/wings
	icon_state = "wooden_chair_wings_toppled"
	origin_type = /obj/structure/chair/wood/wings

/obj/item/chair/plastic
	name = "folding plastic chair"
	icon_state = "folded_chair"
	origin_type = /obj/structure/chair/plastic
	buildstacktype = /obj/item/stack/material/plastic
	buildstackamount = 2
	break_chance = 25

/obj/item/chair/musical
	name = "musical chair"
	desc = "A musical chair you can pick up and place wherever you like."
	origin_type = /obj/structure/chair/musical
	icon_state = "musical_chair"
	origin_type = /obj/structure/chair/plastic
	buildstacktype = /obj/item/stack/material/plastic
