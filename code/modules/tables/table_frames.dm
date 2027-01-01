/*
 * Table Frames
 * Contains:
 * 		Frames
 *		Wooden Frames
 */

/*
 * Normal Frames
 */

/obj/structure/table_frame
	name = "table frame"
	desc = "Four metal legs with four framing rods for a table. You could easily pass through this."
	icon = 'icons/obj/structures.dmi'
	icon_state = "table_frame"
	density = FALSE
	anchored = FALSE
	layer = TABLE_LAYER
	health_max = 100

	var/framestack = /obj/item/stack/material/rods
	var/framestackamount = 2

/obj/structure/table_frame/attackby(obj/item/W, mob/user)
	// Deconstruct the frame with a wrench.
	if(isWrench(W))
		to_chat(user, SPAN_NOTICE("You begin dismantling \the [src]."))
		playsound(loc, 'sounds/items/Ratchet.ogg', 50, TRUE)
		if(!do_after(user, 3 SECONDS, src) || QDELETED(src))
			return
		playsound(loc, 'sounds/items/Deconstruct.ogg', 50, TRUE)
		dismantle()
		return

	// Construct a table using a compatible stack.
	if(istype(W, /obj/item/stack))
		var/obj/item/stack/our_stack = W
		var/table_type = get_table_type(our_stack)
		if(!table_type)
			return ..()

		if(our_stack.get_amount() < 1)
			to_chat(user, SPAN_WARNING("You need more material to construct a table."))
			return

		to_chat(user, SPAN_NOTICE("You begin constructing a table."))
		if(!do_after(user, 2 SECONDS, src))
			return
		// The frame or stack may be gone by now.
		if(QDELETED(src) || QDELETED(our_stack) || our_stack.get_amount() < 1)
			return
		if(locate(/obj/structure/table) in loc)
			to_chat(user, SPAN_WARNING("There is already a table here."))
			return

		// The table reads the stack, so build it before the last sheet is used up.
		new table_type(loc, src, our_stack)
		our_stack.use(1)
		qdel(src)
		return

	return ..()

/// Gets the table type produced by the supplied stack.
/obj/structure/table_frame/proc/get_table_type(obj/item/stack/our_stack)
	if(!istype(our_stack, /obj/item/stack/material))
		return null

	var/obj/item/stack/material/material_stack = our_stack
	return material_stack.tableVariant

/obj/structure/table_frame/proc/dismantle()
	if(framestack)
		new framestack(get_turf(src), framestackamount)
	qdel(src)

/*
 * Wooden Frames
 */

/obj/structure/table_frame/wood
	name = "wooden table frame"
	desc = "Four wooden legs with four wooden framing rods for a wooden table. You could easily pass through this."
	icon_state = "wood_frame"
	framestack = /obj/item/stack/material/wood
	framestackamount = 2

/obj/structure/table_frame/wood/get_table_type(obj/item/stack/our_stack)
	if(istype(our_stack, /obj/item/stack/material/wood))
		return /obj/structure/table/wood
	if(istype(our_stack, /obj/item/stack/tile/carpet))
		return /obj/structure/table/wood/poker
	return null
