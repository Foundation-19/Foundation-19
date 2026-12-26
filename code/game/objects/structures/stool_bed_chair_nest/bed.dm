/* Beds... get your mind out of the gutter, they're for sleeping!
 * Contains:
 * 		Beds
 *		Roller beds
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
	var/base_icon = "bed"
	var/material_alteration = MATERIAL_ALTERATION_ALL
	var/buckling_sound = 'sounds/effects/buckle.ogg'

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

/obj/structure/bed/get_material()
	return material

// Reuse the cache/code from stools, todo maybe unify.
/obj/structure/bed/on_update_icon()
	// Prep icon.
	icon_state = ""
	cut_overlays()
	// Base icon.
	var/cache_key = "[base_icon]-[material.name]"
	if(isnull(stool_cache[cache_key]))
		var/image/I = image('icons/obj/furniture.dmi', base_icon)
		if(material_alteration & MATERIAL_ALTERATION_COLOR)
			I.color = material.icon_colour
		stool_cache[cache_key] = I
	add_overlay(stool_cache[cache_key])
	// Padding overlay.
	if(padding_material)
		var/padding_cache_key = "[base_icon]-padding-[padding_material.name]"
		if(isnull(stool_cache[padding_cache_key]))
			var/image/I =  image(icon, "[base_icon]_padding")
			if(material_alteration & MATERIAL_ALTERATION_COLOR)
				I.color = padding_material.icon_colour
			stool_cache[padding_cache_key] = I
		add_overlay(stool_cache[padding_cache_key])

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
		playsound(src.loc, 'sounds/items/Ratchet.ogg', 50, 1)
		dismantle()
		qdel(src)
	else if(istype(W,/obj/item/stack))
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
			user_buckle_mob(affecting, user) // lets go of them by itself
	else
		..()

/obj/structure/bed/buckle_mob(mob/living/M)
	if(istype(M) && M.SCP)
		return FALSE
	. = ..()
	if(. && buckling_sound)
		playsound(src, buckling_sound, 20)

/obj/structure/bed/user_buckle_mob(mob/living/M, mob/user)
	if(istype(M) && M.SCP)
		if(user)
			to_chat(user, SPAN_WARNING("\The [M] cannot be buckled to \the [src]."))
		return FALSE
	return ..()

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
	icon = 'icons/obj/rollerbed.dmi'
	icon_state = "down"
	anchored = FALSE
	buckle_pixel_shift = "x=0;y=0;z=6"
	var/item_form_type = /obj/item/roller	//The folded-up object path.
	var/obj/item/reagent_containers/beaker
	/// What the IV line is plugged into; null while nobody is hooked up.
	var/obj/item/iv_catheter/catheter
	var/iv_stand = TRUE

/obj/structure/bed/roller/on_update_icon()
	cut_overlays()
	if(density)
		icon_state = "up"
	else
		icon_state = "down"
	if(beaker)
		var/image/iv = image(icon, "iv[catheter ? 1 : 0]")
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
		var/obj/item/reagent_containers/ivbag/bag = I
		if(!catheter && bag.catheter && bag.catheter.get_patient() == buckled_mob) // hanging up a bag that's already running keeps it running
			var/obj/item/iv_catheter/running = bag.catheter
			running.disconnect_iv()
			running.connect_iv(src)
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
	catheter?.disconnect_iv()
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
		catheter?.detach_iv(usr)
		queue_icon_update()

/obj/structure/bed/roller/Process()
	var/mob/living/carbon/human/patient = catheter?.get_patient()
	if(!patient || !beaker)
		return PROCESS_KILL
	if(!Adjacent(patient))
		catheter.pull_iv()
		return PROCESS_KILL

	//SSObj fires twice as fast as SSMobs, so gotta slow down to not OD our victims.
	if(SSobj.times_fired % 2)
		return

	if(beaker.reagents.total_volume > 0)
		beaker.reagents.trans_to_mob(patient, beaker.amount_per_transfer_from_this, CHEM_BLOOD)
		queue_icon_update()

/obj/structure/bed/roller/proc/remove_beaker(mob/user)
	to_chat(user, "You detach \the [beaker] from \the [src].")
	catheter?.detach_iv(user)
	beaker.dropInto(loc)
	beaker = null
	queue_icon_update()

/obj/structure/bed/roller/proc/attach_iv(mob/living/carbon/human/target, mob/user)
	if(!beaker)
		return
	hook_up_iv(target, user)

/obj/structure/bed/roller/can_connect_iv(mob/living/carbon/human/target)
	return ..() && !catheter && beaker && buckled_mob == target

/obj/structure/bed/roller/on_iv_connected(obj/item/iv_catheter/new_catheter)
	catheter = new_catheter
	queue_icon_update()
	START_PROCESSING(SSobj, src)

/obj/structure/bed/roller/on_iv_disconnected(obj/item/iv_catheter/old_catheter)
	catheter = null
	STOP_PROCESSING(SSobj, src)
	if(!QDELETED(src))
		queue_icon_update()

/obj/structure/bed/roller/MouseDrop(over_object, src_location, over_location)
	..()
	if(!CanMouseDrop(over_object))	return
	if(!(ishuman(usr) || isrobot(usr)))	return
	if(over_object == buckled_mob && beaker)
		if(catheter)
			catheter.detach_iv(usr)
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
	deploy(user, user.loc)

/obj/item/roller/proc/deploy(mob/user, atom/location)
	var/obj/structure/bed/roller/R = new structure_form_type(location)
	R.add_fingerprint(user)
	qdel(src)
	return R

/obj/item/roller/attack(mob/living/M, mob/living/user, target_zone, animate = TRUE)
	if(M == user || user.a_intent == I_HURT)
		return ..()
	if(!can_load_patient(M, user))
		return TRUE
	user.visible_message(SPAN_NOTICE("\The [user] starts unfolding \the [src] under \the [M]."), SPAN_NOTICE("You start unfolding \the [src] under \the [M]."))
	// the patient can be dragged off, stand up or be buckled meanwhile; check it all again
	if(!do_after(user, 2 SECONDS, M, DO_DEFAULT | DO_SHOW_TARGET) || QDELETED(src) || !can_load_patient(M, user))
		return TRUE
	var/obj/structure/bed/roller/R = deploy(user, M.loc)
	R.user_buckle_mob(M, user)
	return TRUE

/obj/item/roller/proc/can_load_patient(mob/living/M, mob/living/user)
	if(!isturf(M.loc) || !user.Adjacent(M))
		return FALSE
	if(!M.lying)
		to_chat(user, SPAN_WARNING("\The [M] has to be lying down first."))
		return FALSE
	if(M.buckled)
		to_chat(user, SPAN_WARNING("\The [M] is already buckled to \the [M.buckled]."))
		return FALSE
	for(var/obj/item/grab/G in M.grabbed_by)
		if(G.assailant != user)
			to_chat(user, SPAN_WARNING("\The [M] is being grabbed and cannot be buckled."))
			return FALSE
	if(!M.can_be_buckled || length(M.pinned))
		to_chat(user, SPAN_WARNING("\The [M] cannot be buckled."))
		return FALSE
	return TRUE

/obj/item/robot_rack/roller
	name = "roller bed rack"
	desc = "A rack for carrying collapsed roller beds. Can also be used for carrying ironing boards."
	icon = 'icons/obj/rollerbed.dmi'
	icon_state = "folded"
	object_type = /obj/item/roller
	interact_type = /obj/structure/bed/roller
/*
 * Mattresses
 */
/obj/structure/mattress
	name = "mattress"
	icon = 'icons/obj/furniture.dmi'
	icon_state = "mattress"
	desc = "A bare mattress. It doesn't look very comfortable."
	anchored = FALSE

/obj/structure/mattress/dirty
	name = "dirty mattress"
	icon_state = "dirty_mattress"
	desc = "A dirty, smelly mattress covered in body fluids. You wouldn't want to touch this."
