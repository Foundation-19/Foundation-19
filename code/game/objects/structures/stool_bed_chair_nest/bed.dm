/* Beds... get your mind out of the gutter, they're for sleeping!
 * Contains:
 * 		Beds
 *		Roller beds
 *		Pet beds
 *		Mattresses
 */

/*
 * Beds
 */
/obj/structure/bed
	name = "bed"
	desc = "This is used to lie in, sleep in or strap on."
	icon = 'icons/obj/furniture.dmi'
	icon_state = "bed"
	anchored = TRUE
	can_buckle = 1
	buckle_dir = SOUTH
	buckle_lying = 1
	var/material/padding_material
	var/padding_color
	var/base_icon = "bed"
	var/material_alteration = MATERIAL_ALTERATION_ALL
	var/buckling_sound = 'sounds/effects/buckle.ogg'
	/// If this bed can be taken apart with a wrench.
	var/can_deconstruct = TRUE
	/// If padding can be added to this bed.
	var/can_pad = TRUE

/obj/structure/bed/New(newloc, new_material = DEFAULT_FURNITURE_MATERIAL, new_padding_material)
	..(newloc)
	color = null
	material = SSmaterials.get_material_by_name(new_material)
	if(!istype(material))
		qdel(src)
		return
	if(new_padding_material)
		padding_material = SSmaterials.get_material_by_name(new_padding_material)
	update_icon()

/obj/structure/bed/examine(mob/user)
	. = ..()
	if(can_deconstruct)
		to_chat(user, SPAN_NOTICE("It's held together by a couple of bolts."))

/obj/structure/bed/buckle_feedback(mob/living/M, mob/user)
	if(M.restrained())
		return ..()
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] lies down on \the [src]."),\
			SPAN_NOTICE("You lie down on \the [src]."),\
			SPAN_NOTICE("You hear fabric rustling."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [user.name] lays \the [M.name] down on \the [src]."),\
			SPAN_NOTICE("\The [user.name] lays you down on \the [src]."),\
			SPAN_NOTICE("You hear fabric rustling."))

/obj/structure/bed/unbuckle_feedback(mob/living/M, mob/user)
	if(M.restrained())
		return ..()
	if(M == user)
		M.visible_message(\
			SPAN_NOTICE("\The [M.name] gets up from \the [src]."),\
			SPAN_NOTICE("You get up from \the [src]."),\
			SPAN_NOTICE("You hear fabric rustling."))
	else
		M.visible_message(\
			SPAN_NOTICE("\The [user.name] pulls \the [M.name] up from \the [src]."),\
			SPAN_NOTICE("\The [user.name] pulls you up from \the [src]."),\
			SPAN_NOTICE("You hear fabric rustling."))

/obj/structure/bed/get_material()
	return material

/obj/structure/bed/proc/get_padding_color()
	if(padding_color)
		return padding_color
	if(padding_material && (material_alteration & MATERIAL_ALTERATION_COLOR))
		return padding_material.icon_colour

/obj/structure/bed/on_update_icon()
	icon_state = ""
	cut_overlays()

	// Base icon.
	var/image/base = image('icons/obj/furniture.dmi', base_icon)
	if(material_alteration & MATERIAL_ALTERATION_COLOR)
		base.color = material.icon_colour
	add_overlay(base)

	// Padding overlay.
	if(padding_material)
		var/image/padding = image(icon, "[base_icon]_padding")
		var/padding_tint = get_padding_color()
		if(padding_tint)
			padding.color = padding_tint
		add_overlay(padding)

	// Strings.
	if(material_alteration & MATERIAL_ALTERATION_NAME)
		SetName(padding_material ? "[padding_material.adjective_name] [initial(name)]" : "[material.adjective_name] [initial(name)]") //this is not perfect but it will do for now.

	if(material_alteration & MATERIAL_ALTERATION_DESC)
		desc = initial(desc)
		desc += padding_material ? " It's made of [material.use_name] and covered with [padding_material.use_name]." : " It's made of [material.use_name]."

/obj/structure/bed/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return 1
	else
		return ..()

/obj/structure/bed/ex_act(severity)
	switch(severity)
		if(1.0)
			qdel(src)
			return
		if(2.0)
			if (prob(50))
				qdel(src)
				return
		if(3.0)
			if (prob(5))
				qdel(src)
				return

/obj/structure/bed/attackby(obj/item/W as obj, mob/user as mob)
	if(isWrench(W))
		if(!can_deconstruct)
			to_chat(user, "You cannot dismantle \the [src].")
			return
		playsound(src.loc, 'sounds/items/Ratchet.ogg', 50, 1)
		dismantle()
		qdel(src)
	else if(istype(W,/obj/item/stack))
		if(!can_pad)
			to_chat(user, "You cannot pad \the [src].")
			return
		if(padding_material)
			to_chat(user, "\The [src] is already padded.")
			return
		var/obj/item/stack/C = W
		if(C.get_amount() < 1) // How??
			qdel(C)
			return
		var/padding_type //This is awful but it needs to be like this until tiles are given a material var.
		if(istype(W,/obj/item/stack/tile/carpet))
			padding_type = MATERIAL_CARPET
		else if(istype(W,/obj/item/stack/material))
			var/obj/item/stack/material/M = W
			if(M.material && (M.material.flags & MATERIAL_PADDING))
				padding_type = "[M.material.name]"
		if(!padding_type)
			to_chat(user, "You cannot pad \the [src] with that.")
			return
		C.use(1)
		if(!istype(src.loc, /turf))
			src.forceMove(get_turf(src))
		to_chat(user, "You add padding to \the [src].")
		add_padding(padding_type)
		return

	else if(isWirecutter(W))
		if(!padding_material)
			to_chat(user, "\The [src] has no padding to remove.")
			return
		to_chat(user, "You remove the padding from \the [src].")
		playsound(src, 'sounds/items/Wirecutter.ogg', 100, 1)
		remove_padding()

	else if(istype(W, /obj/item/grab))
		var/obj/item/grab/G = W
		var/mob/living/affecting = G.affecting
		user.visible_message(SPAN_NOTICE("[user] attempts to buckle [affecting] into \the [src]!"))
		if(do_after(user, 3 SECONDS, src, bonus_percentage = 25))
			user_buckle_mob(affecting, user, TRUE) //we've already waited; this also releases the grab
	else
		..()

/obj/structure/bed/buckle_mob(mob/living/M)
	. = ..()
	if(. && buckling_sound)
		playsound(src, buckling_sound, 20)

/obj/structure/bed/Move()
	. = ..()
	if(buckled_mob)
		buckled_mob.glide_size = glide_size
		buckled_mob.forceMove(loc)

/obj/structure/bed/forceMove()
	. = ..()
	if(buckled_mob)
		if(isturf(src.loc))
			buckled_mob.forceMove(src.loc)
		else
			unbuckle_mob()

/obj/structure/bed/proc/remove_padding()
	if(padding_material)
		padding_material.place_sheet(get_turf(src))
		padding_material = null
	update_icon()

/obj/structure/bed/proc/add_padding(padding_type)
	padding_material = SSmaterials.get_material_by_name(padding_type)
	update_icon()

/obj/structure/bed/proc/dismantle()
	material.place_sheet(get_turf(src))
	if(padding_material)
		padding_material.place_sheet(get_turf(src))

/obj/structure/bed/psych
	name = "psychiatrist's couch"
	desc = "For prime comfort during psychiatric evaluations."
	icon_state = "psychbed"
	base_icon = "psychbed"

/obj/structure/bed/psych/New(newloc)
	..(newloc,MATERIAL_WALNUT, MATERIAL_LEATHER_GENERIC)

/obj/structure/bed/padded/New(newloc)
	..(newloc,MATERIAL_ALUMINIUM,MATERIAL_CLOTH)

/*
 * Roller beds
 */
/obj/structure/bed/roller
	name = "roller bed"
	desc = "A medical bed with wheels for moving patients, or for medbay racing tournaments."
	icon = 'icons/obj/rollerbed.dmi'
	icon_state = "down"
	anchored = FALSE
	buckle_pixel_shift = "x=0;y=0;z=6"
	var/item_form_type = /obj/item/roller	//The folded-up object path.
	var/obj/item/reagent_containers/beaker
	var/iv_attached = 0
	var/iv_stand = TRUE

/obj/structure/bed/roller/examine(mob/user)
	. = ..()
	if(anchored)
		to_chat(user, SPAN_NOTICE("The brakes are applied. Alt-click to release them."))
	else
		to_chat(user, SPAN_NOTICE("Alt-click to apply the brakes."))
	to_chat(user, SPAN_NOTICE("Drag it onto something while it is empty to fold it up."))

/obj/structure/bed/roller/AltClick(mob/user)
	if(!CanPhysicallyInteract(user))
		return ..()
	if(user == buckled_mob)
		to_chat(user, SPAN_WARNING("You can't reach the brakes while you're on \the [src]."))
		return TRUE
	anchored = !anchored
	to_chat(user, SPAN_NOTICE("You [anchored ? "apply" : "release"] the brakes on \the [src]."))
	return TRUE

/obj/structure/bed/roller/on_update_icon()
	cut_overlays()
	if(density)
		icon_state = "up"
	else
		icon_state = "down"
	if(beaker)
		var/image/iv = image(icon, "iv[iv_attached]")
		var/percentage = round((beaker.reagents.total_volume / beaker.volume) * 100, 25)
		var/image/filling = image(icon, "iv_filling[percentage]")
		filling.color = beaker.reagents.get_color()
		iv.add_overlay(filling)
		if(percentage < 25)
			iv.add_overlay(image(icon, "light_low"))
		if(density)
			iv.pixel_y = 6
		add_overlay(iv)

/obj/structure/bed/roller/attackby(obj/item/I, mob/user)
	if(isWrench(I) || istype(I, /obj/item/stack) || isWirecutter(I))
		return 1
	if(iv_stand && !beaker && istype(I, /obj/item/reagent_containers/ivbag))
		if(!user.unEquip(I, src))
			return
		to_chat(user, "You attach \the [I] to \the [src].")
		beaker = I
		queue_icon_update()
		return 1
	..()

/obj/structure/bed/roller/attack_hand(mob/living/user)
	if(beaker && !buckled_mob)
		remove_beaker(user)
	else
		..()

/obj/structure/bed/roller/proc/collapse()
	visible_message("[usr] collapses [src].")
	new item_form_type(get_turf(src))
	qdel(src)

/obj/structure/bed/roller/Destroy()
	STOP_PROCESSING(SSobj, src)
	// drop the IV bag so a live beaker isn't pinned by this deleting bed
	if(beaker)
		beaker.dropInto(get_turf(src))
		beaker = null
	return ..()

/obj/structure/bed/roller/post_buckle_mob(mob/living/M)
	. = ..()
	if(M == buckled_mob)
		set_density(1)
		queue_icon_update()
	else
		set_density(0)
		if(iv_attached)
			detach_iv(M, usr)
		queue_icon_update()

/obj/structure/bed/roller/Process()
	if(!iv_attached || !buckled_mob || !beaker)
		return PROCESS_KILL

	//SSObj fires twice as fast as SSMobs, so gotta slow down to not OD our victims.
	if(SSobj.times_fired % 2)
		return

	if(beaker.reagents.total_volume > 0)
		beaker.reagents.trans_to_mob(buckled_mob, beaker.amount_per_transfer_from_this, CHEM_BLOOD)
		queue_icon_update()

/obj/structure/bed/roller/proc/remove_beaker(mob/user)
	to_chat(user, "You detach \the [beaker] from \the [src].")
	iv_attached = FALSE
	beaker.dropInto(loc)
	beaker = null
	queue_icon_update()

/obj/structure/bed/roller/proc/attach_iv(mob/living/carbon/human/target, mob/user)
	if(!beaker)
		return
	if(do_IV_hookup(target, user, beaker))
		iv_attached = TRUE
		queue_icon_update()
		START_PROCESSING(SSobj,src)

/obj/structure/bed/roller/proc/detach_iv(mob/living/carbon/human/target, mob/user)
	visible_message("\The [target] is taken off the IV on \the [src].")
	iv_attached = FALSE
	queue_icon_update()
	STOP_PROCESSING(SSobj,src)

/obj/structure/bed/roller/MouseDrop(over_object, src_location, over_location)
	..()
	if(!CanMouseDrop(over_object))	return
	if(!(ishuman(usr) || isrobot(usr)))	return
	if(over_object == buckled_mob && beaker)
		if(iv_attached)
			detach_iv(buckled_mob, usr)
		else
			attach_iv(buckled_mob, usr)
		return
	if(over_object != usr && ishuman(over_object))
		if(user_buckle_mob(over_object, usr))
			attach_iv(buckled_mob, usr)
		return
	if(beaker)
		remove_beaker(usr)
		return
	if(buckled_mob)	return
	collapse()

/obj/item/roller
	name = "roller bed"
	desc = "A collapsed roller bed that can be carried around."
	icon = 'icons/obj/rollerbed.dmi'
	icon_state = "folded"
	item_state = "rbed"
	slot_flags = SLOT_BACK
	w_class = ITEM_SIZE_LARGE
	var/structure_form_type = /obj/structure/bed/roller	//The deployed form path.

/obj/item/roller/attack_self(mob/user)
	var/obj/structure/bed/roller/R = new structure_form_type(user.loc)
	R.add_fingerprint(user)
	qdel(src)

/obj/item/robot_rack/roller
	name = "roller bed rack"
	desc = "A rack for carrying collapsed roller beds. Can also be used for carrying ironing boards."
	icon = 'icons/obj/rollerbed.dmi'
	icon_state = "folded"
	object_type = /obj/item/roller
	interact_type = /obj/structure/bed/roller

/*
 * Pet beds
 */
/obj/structure/bed/dogbed
	name = "dog bed"
	desc = "A comfy-looking dog bed. You can even strap your pet in, in case the gravity turns off."
	icon_state = "dogbed"
	base_icon = "dogbed"
	anchored = FALSE
	material_alteration = 0
	can_pad = FALSE
	var/owned = FALSE

/obj/structure/bed/dogbed/New(newloc)
	..(newloc, MATERIAL_WALNUT)

/// Names an unclaimed, generic dog bed after its first occupant.
/obj/structure/bed/dogbed/proc/update_owner(mob/living/furball)
	if(owned || type != /obj/structure/bed/dogbed)
		return FALSE
	owned = TRUE
	SetName("[furball]'s bed")
	desc = "[furball]'s bed! Looks comfy."
	return TRUE

/obj/structure/bed/dogbed/buckle_mob(mob/living/M)
	. = ..()
	if(.)
		update_owner(M)

/*
 * Mattresses
 */
/obj/structure/bed/maint
	name = "dirty mattress"
	desc = "An old grubby mattress. You try not to think about what caused those stains."
	icon_state = "dirty_mattress"
	base_icon = "dirty_mattress"
	material_alteration = 0
	can_pad = FALSE

/obj/structure/bed/maint/New(newloc)
	..(newloc, MATERIAL_CLOTH)
