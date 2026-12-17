/obj/structure/rack
	name = "rack"
	desc = "Different from the Middle Ages version."
	icon = 'icons/obj/objects.dmi'
	icon_state = "rack"
	layer = TABLE_LAYER
	density = TRUE
	anchored = TRUE
	throwpass = TRUE
	health_max = 20

/obj/structure/rack/New()
	if(istext(material))
		material = SSmaterials.get_material_by_name(material)
	..()

/obj/structure/rack/examine(mob/user)
	. = ..()
	. += SPAN_NOTICE("It's held together by a couple of <b>bolts</b>.")

/obj/structure/rack/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(..())
		return TRUE
	if(istype(mover) && mover.checkpass(PASS_FLAG_TABLE))
		return TRUE

/obj/structure/rack/MouseDrop_T(atom/movable/dropped, mob/user)
	if(!istype(dropped, /obj/item) || user.get_active_hand() != dropped)
		return
	if(!user.unEquip(dropped, loc))
		return
	if(dropped.loc != loc)
		step(dropped, get_dir(dropped, src))

/obj/structure/rack/attackby(obj/item/W, mob/user, click_params)
	var/list/modifiers = params2list(click_params)
	if(isWrench(W) && LAZYACCESS(modifiers, RIGHT_CLICK))
		playsound(src, 'sounds/items/Ratchet.ogg', 50, 1)
		dismantle()
		return TRUE
	if(user.a_intent != I_HURT && user.unEquip(W, loc))
		return TRUE
	return ..()

/obj/structure/rack/attack_hand(mob/living/user)
	. = ..()
	if(. || user.a_intent != I_HURT || user.lying)
		return
	user.do_attack_animation(src)
	user.visible_message(SPAN_DANGER("[user] kicks [src]."))
	damage_health(rand(4, 8), BRUTE, FALSE, 1)

/obj/structure/rack/proc/dismantle()
	set_density(FALSE)
	var/obj/item/rack_parts/parts = new(loc)
	transfer_fingerprints_to(parts)
	qdel(src)

/obj/structure/rack/proc/deconstruct(disassembled = TRUE)
	set_density(FALSE)
	var/obj/item/rack_parts/parts = new(loc)
	transfer_fingerprints_to(parts)
	qdel(src)

/obj/structure/rack/shelf
	name = "shelf"
	desc = "A shelf, for storing things on. Convenient!"
	icon_state = "shelf"

/obj/structure/rack/gunrack
	name = "gun rack"
	desc = "A gun rack for storing guns."
	icon_state = "gunrack"

/obj/item/rack_parts
	name = "rack parts"
	desc = "Parts of a rack."
	icon = 'icons/obj/items.dmi'
	icon_state = "rack_parts"
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	var/building = FALSE

/obj/item/rack_parts/attackby(obj/item/W, mob/user)
	if(isWrench(W))
		new /obj/item/stack/material/iron(user.loc)
		qdel(src)
		return TRUE
	return ..()

/obj/item/rack_parts/attack_self(mob/user)
	if(building)
		return
	building = TRUE
	to_chat(user, SPAN_NOTICE("You start constructing a rack..."))
	if(do_after(user, 5 SECONDS, src))
		if(!user.unEquip(src))
			building = FALSE
			return
		var/obj/structure/rack/R = new(user.loc)
		user.visible_message(SPAN_NOTICE("[user] assembles \a [R]."), SPAN_NOTICE("You assemble \a [R]."))
		R.add_fingerprint(user)
		qdel(src)
	building = FALSE
