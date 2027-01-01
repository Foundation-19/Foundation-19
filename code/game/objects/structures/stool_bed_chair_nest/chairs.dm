/obj/structure/chair
	name = "chair"
	desc = "You sit in this, either by will or force."
	icon = 'icons/obj/furniture.dmi'
	icon_state = "chair"
	buckle_dir = 0
	buckle_lying = 0
	can_buckle = TRUE
	buckle_movable = TRUE
	obj_flags = OBJ_FLAG_ROTATABLE
	health_max = 250
	var/buildstacktype = /obj/item/stack/material/iron
	var/buildstackamount = 1
	var/frame_icon_state
	var/item_chair = /obj/item/chair
	var/propelled = FALSE
	var/base_icon = "chair"
	var/material_alteration = MATERIAL_ALTERATION_NONE
	var/padding_color
	var/buckling_sound = 'sounds/effects/buckle.ogg'
	var/use_atom_color = FALSE

/obj/structure/chair/New(newloc, new_material = DEFAULT_FURNITURE_MATERIAL)
	..(newloc)
	material = SSmaterials.get_material_by_name(new_material)
	if(!istype(material))
		qdel(src)
		return
	if(prob(0.2))
		SetName("tactical [name]")
	update_icon()

/obj/structure/chair/get_material()
	return material

/obj/structure/chair/examine(mob/user)
	. = ..()
	. += SPAN_NOTICE("It's held together by a handful of bolts.")
	if(!buckled_mob && can_buckle)
		. += SPAN_NOTICE("While standing on \the [src], drag and drop yourself onto it to buckle in.")

/obj/structure/chair/buckle_feedback(mob/living/M, mob/user)
	if(M.restrained())
		return ..()
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] sits down on \the [src]."),\
			SPAN_NOTICE("You sit down on \the [src]."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [user.name] sits \the [M.name] down on \the [src]."),\
			SPAN_NOTICE("\The [user.name] sits you down on \the [src]."))

/obj/structure/chair/unbuckle_feedback(mob/living/M, mob/user)
	if(M.restrained())
		return ..()
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] stands up from \the [src]."),\
			SPAN_NOTICE("You stand up from \the [src]."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [user.name] stands \the [M.name] up from \the [src]."),\
			SPAN_NOTICE("\The [user.name] stands you up from \the [src]."))

/obj/structure/chair/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return TRUE
	return ..()

/obj/structure/chair/proc/dismantle()
	var/turf/drop_location = get_turf(src)
	if(buildstacktype)
		new buildstacktype(drop_location, buildstackamount)
	else if(material)
		material.place_sheet(drop_location)

/obj/structure/chair/attackby(obj/item/W, mob/user)
	if(isWrench(W))
		playsound(loc, 'sounds/items/Ratchet.ogg', 50, TRUE)
		dismantle()
		qdel(src)
		return

	if(istype(W, /obj/item/grab))
		var/obj/item/grab/G = W
		var/mob/living/affecting = G.affecting
		user.visible_message(SPAN_NOTICE("[user] attempts to buckle [affecting] into \the [src]!"))
		if(do_after(user, 3 SECONDS, src, bonus_percentage = 25))
			user_buckle_mob(affecting, user, TRUE) //we've already waited; this also releases the grab
		return

	if(istype(W, /obj/item/assembly/shock_kit))
		var/obj/item/assembly/shock_kit/SK = W
		attackby_shock_kit(SK, user)
		return

	..()

/obj/structure/chair/do_simple_ranged_interaction(mob/user)
	if(!buckled_mob && user)
		rotate(user)
	return TRUE

/obj/structure/chair/rotate(mob/user)
	if(!CanPhysicallyInteract(user))
		to_chat(user, SPAN_NOTICE("You can't interact with \the [src] right now!"))
		return

	setDir(turn(dir, 90))

/obj/structure/chair/buckle_mob(mob/living/M)
	. = ..()
	if(. && buckling_sound)
		playsound(src, buckling_sound, 20)

/obj/structure/chair/post_buckle_mob(mob/living/M)
	. = ..()
	update_icon()
	handle_layer()

/obj/structure/chair/Move()
	. = ..()
	if(.)
		update_buckled_occupant()

/obj/structure/chair/forceMove()
	. = ..()
	if(.)
		update_buckled_occupant()

/obj/structure/chair/proc/update_buckled_occupant()
	if(!buckled_mob)
		return

	if(isturf(loc))
		buckled_mob.glide_size = glide_size
		buckled_mob.forceMove(loc)
	else
		unbuckle_mob()

/obj/structure/chair/on_update_icon()
	icon_state = ""
	cut_overlays()

	var/show_above_occupant = (dir == NORTH && buckled_mob)
	var/frame_state = frame_icon_state ? frame_icon_state : base_icon
	var/frame_tint
	if(!use_atom_color)
		frame_tint = color

	if(!frame_tint && (material_alteration & MATERIAL_ALTERATION_COLOR))
		frame_tint = material.icon_colour

	if(!use_atom_color)
		color = null

	// Main frame sprite.
	var/image/frame_image = image(icon, frame_state)
	if(frame_tint)
		frame_image.color = frame_tint
	if(show_above_occupant)
		frame_image.plane = MOB_PLANE
		frame_image.layer = ABOVE_HUMAN_LAYER
	add_overlay(frame_image)

	// Independently colored padding.
	if(padding_color)
		var/image/padding_image = image(icon, "[base_icon]_padding")
		padding_image.color = padding_color
		if(show_above_occupant)
			padding_image.plane = MOB_PLANE
			padding_image.layer = ABOVE_HUMAN_LAYER
		add_overlay(padding_image)

	// Armrests.
	if(buckled_mob)
		var/image/armrest_image = image(icon, "[base_icon]_armrest")
		armrest_image.plane = MOB_PLANE
		armrest_image.layer = ABOVE_HUMAN_LAYER
		if(frame_tint)
			armrest_image.color = frame_tint
		add_overlay(armrest_image)

		if(padding_color)
			var/image/padding_armrest_image = image(icon, "[base_icon]_padding_armrest")
			padding_armrest_image.plane = MOB_PLANE
			padding_armrest_image.layer = ABOVE_HUMAN_LAYER
			padding_armrest_image.color = padding_color
			add_overlay(padding_armrest_image)

	if(material_alteration & MATERIAL_ALTERATION_NAME)
		SetName("[material.adjective_name] [initial(name)]")

	if(material_alteration & MATERIAL_ALTERATION_DESC)
		desc = initial(desc)
		desc += " It's made of [material.use_name]."

/obj/structure/chair/setDir(newdir)
	var/old_dir = dir
	..(newdir)
	handle_layer()
	if(buckled_mob && dir != old_dir)
		buckled_mob.setDir(newdir)
	update_icon()

/obj/structure/chair/proc/handle_layer()
	if(buckled_mob && dir == NORTH)
		plane = MOB_PLANE
		layer = ABOVE_HUMAN_LAYER
	else
		reset_plane_and_layer()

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
	C.padding_color = padding_color
	TransferComponents(C)
	user.put_in_hands(C)
	qdel(src)

/obj/structure/chair/proc/attackby_shock_kit(obj/item/assembly/shock_kit/SK, mob/user)
	if(!SK.status)
		to_chat(user, SPAN_NOTICE("\The [SK] is not ready to be attached!"))
		return

	if(!user.unEquip(SK))
		return

	var/obj/structure/chair/e_chair/E = new(loc, material.name)
	playsound(loc, 'sounds/items/Deconstruct.ogg', 50, TRUE)
	E.setDir(dir)
	E.part = SK
	SK.forceMove(E)
	SK.master = E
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

/obj/structure/chair/comfy
	name = "comfy chair"
	desc = "It looks comfy."
	icon_state = "comfychair"
	base_icon = "comfychair"
	color = rgb(255,255,255)
	health_max = 70
	buildstackamount = 2
	item_chair = null
	use_atom_color = TRUE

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

/obj/structure/chair/comfy/shuttle/buckle_feedback(mob/living/M, mob/user)
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] sits down on \the [src] and pulls the overhead restraint down."),\
			SPAN_NOTICE("You sit down on \the [src] and pull the overhead restraint down."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [user.name] sits \the [M.name] down on \the [src] and pulls the overhead restraint down."),\
			SPAN_NOTICE("\The [user.name] sits you down on \the [src] and pulls the overhead restraint down."))

/obj/structure/chair/comfy/shuttle/unbuckle_feedback(mob/living/M, mob/user)
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] flips the overhead restraint up and stands up from \the [src]."),\
			SPAN_NOTICE("You flip the overhead restraint up and stand up from \the [src]."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [user.name] flips the overhead restraint up and stands \the [M.name] up from \the [src]."),\
			SPAN_NOTICE("\The [user.name] flips the overhead restraint up and stands you up from \the [src]."))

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
	if(buckled_mob && buckled_mob.loc != loc)
		var/mob/living/occupant = buckled_mob
		if(propelled)
			for(var/mob/O in loc)
				if(O != occupant)
					Bump(O)
		else
			unbuckle_mob()

/obj/structure/chair/office/Bump(atom/A)
	..()
	if(!buckled_mob)
		return

	if(propelled)
		var/mob/living/occupant = unbuckle_mob()
		var/def_zone = ran_zone()
		var/blocked = 100 * occupant.get_blocked_ratio(def_zone, BRUTE, damage = 10)

		occupant.throw_at(A, 3, propelled)
		occupant.apply_effect(6, STUN, blocked)
		occupant.apply_effect(6, WEAKEN, blocked)
		occupant.adjust_stutter(6 SECONDS * ((100 - blocked) / 100))
		occupant.apply_damage(10, BRUTE, def_zone)
		playsound(loc, 'sounds/weapons/punch1.ogg', 50, TRUE, -1)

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
	buckle_pixel_shift = "x=0;y=0;z=4"
	buildstackamount = 1
	item_chair = /obj/item/chair/stool

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/chair/stool, 0)

/obj/structure/chair/stool/bar
	name = "bar stool"
	desc = "It has some unsavory stains on it..."
	icon_state = "bar"
	base_icon = "bar"
	item_chair = /obj/item/chair/stool/bar
	buckle_pixel_shift = "x=0;y=0;z=7"

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/chair/stool/bar, 0)

/obj/structure/chair/stool/bamboo
	name = "bamboo stool"
	desc = "A makeshift bamboo stool with a rustic look."
	icon_state = "bamboo_stool"
	base_icon = "bamboo_stool"
	buildstacktype = /obj/item/stack/material/wood/bamboo
	buildstackamount = 2
	item_chair = /obj/item/chair/stool/bamboo

/obj/structure/chair/stool/bamboo/New(newloc)
	..(newloc, MATERIAL_BAMBOO)

/obj/structure/chair/old
	name = "strange chair"
	desc = "You sit in this, either by will or force. It looks really uncomfortable."
	icon_state = "chairold"
	base_icon = "chairold"
	item_chair = null

/obj/structure/chair/wood
	name = "oak wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a bland oak wood."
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
	name = "mahogany wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a tastefully rich mahogany wood."
	color = WOOD_COLOR_RICH
	wood_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany

/obj/structure/chair/wood/maple
	name = "maple wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a tasteless pale maple wood."
	color = WOOD_COLOR_PALE
	wood_material = MATERIAL_MAPLE
	buildstacktype = /obj/item/stack/material/wood/maple

/obj/structure/chair/wood/ebony
	name = "ebony wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a rich dark ebony wood."
	color = WOOD_COLOR_BLACK
	wood_material = MATERIAL_EBONY
	buildstacktype = /obj/item/stack/material/wood/ebony

/obj/structure/chair/wood/walnut
	name = "walnut wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a dark walnut wood."
	color = WOOD_COLOR_CHOCOLATE
	wood_material = MATERIAL_WALNUT
	buildstacktype = /obj/item/stack/material/wood/walnut

/obj/structure/chair/wood/bamboo
	name = "bamboo wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a bright bamboo wood."
	color = WOOD_COLOR_PALE2
	wood_material = MATERIAL_BAMBOO
	buildstacktype = /obj/item/stack/material/wood/bamboo

/obj/structure/chair/wood/yew
	name = "yew wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a saturated yew wood."
	color = WOOD_COLOR_YELLOW
	wood_material = MATERIAL_YEW
	buildstacktype = /obj/item/stack/material/wood/yew

/obj/structure/chair/wood/wings
	icon_state = "wooden_chair_wings"
	base_icon = "wooden_chair_wings"
	item_chair = /obj/item/chair/wood/wings

/obj/structure/chair/wood/wings/mahogany
	name = "mahogany wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a tastefully rich mahogany wood."
	color = WOOD_COLOR_RICH
	wood_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany

/obj/structure/chair/wood/wings/maple
	name = "maple wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a tasteless pale maple wood."
	color = WOOD_COLOR_PALE
	wood_material = MATERIAL_MAPLE
	buildstacktype = /obj/item/stack/material/wood/maple

/obj/structure/chair/wood/wings/ebony
	name = "ebony wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a rich dark ebony wood."
	color = WOOD_COLOR_BLACK
	wood_material = MATERIAL_EBONY
	buildstacktype = /obj/item/stack/material/wood/ebony

/obj/structure/chair/wood/wings/walnut
	name = "walnut wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a dark walnut wood."
	color = WOOD_COLOR_CHOCOLATE
	wood_material = MATERIAL_WALNUT
	buildstacktype = /obj/item/stack/material/wood/walnut

/obj/structure/chair/wood/wings/bamboo
	name = "bamboo wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a bright bamboo wood."
	color = WOOD_COLOR_PALE2
	wood_material = MATERIAL_BAMBOO
	buildstacktype = /obj/item/stack/material/wood/bamboo

/obj/structure/chair/wood/wings/yew
	name = "yew wood chair"
	desc = "Old is never too old to not be in fashion, this one is made of a saturated yew wood."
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
	buckle_pixel_shift = "x=0;y=0;z=2"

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
	icon_state = "bar_toppled"
	origin_type = /obj/structure/chair/stool/bar

/obj/item/chair/stool/bamboo
	name = "bamboo stool"
	icon_state = "bamboo_stool"
	origin_type = /obj/structure/chair/stool/bamboo
	buildstacktype = /obj/item/stack/material/wood/bamboo
	buildstackamount = 2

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
