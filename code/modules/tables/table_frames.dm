/* Table frames
 * Metal and wooden frames used to construct tables.
 */

/obj/structure/table_frame
	name = "table frame"
	desc = "Four metal legs with framing rods for a table. You could easily pass through this."
	icon = 'icons/obj/structures.dmi'
	icon_state = "table_frame"
	density = FALSE
	anchored = FALSE
	layer = TABLE_LAYER
	health_max = 100
	var/framestack = /obj/item/stack/material/rods
	var/framestackamount = 2

/obj/structure/table_frame/attackby(obj/item/I, mob/user, click_params)
	if(isWrench(I))
		to_chat(user, SPAN_NOTICE("You start disassembling [src]..."))
		playsound(src, 'sounds/items/Ratchet.ogg', 50, 1)
		if(do_after(user, 3 SECONDS, src))
			deconstruct()
		return TRUE

	if(!istype(I, /obj/item/stack/material))
		return ..()

	var/obj/item/stack/material/sheet_stack = I
	if(!sheet_stack.tableVariant)
		to_chat(user, SPAN_WARNING("That material cannot be used to build a table."))
		return TRUE
	if(sheet_stack.get_amount() < 1)
		to_chat(user, SPAN_WARNING("You need one sheet to do this!"))
		return TRUE
	if(locate(/obj/structure/table) in loc)
		to_chat(user, SPAN_WARNING("There's already a table built here!"))
		return TRUE

	to_chat(user, SPAN_NOTICE("You start adding [sheet_stack] to [src]..."))
	if(!do_after(user, 2 SECONDS, src) || (locate(/obj/structure/table) in loc))
		return TRUE
	var/table_type = sheet_stack.tableVariant
	var/material/table_material = sheet_stack.get_material()
	var/material/reinforcement_material = sheet_stack.reinf_material
	var/buildstack_type = sheet_stack.type
	if(!sheet_stack.use(1))
		return TRUE

	make_new_table(
		table_type,
		table_material,
		reinforcement_material,
		null,
		buildstack_type
	)
	return TRUE

/obj/structure/table_frame/proc/make_new_table(table_type, material/table_material, material/reinforcement_material, carpet_stack_type, buildstack_type)
	var/obj/structure/table/T = new table_type(loc)
	T.frame = type
	T.framestack = framestack
	T.framestackamount = framestackamount
	T.buildstackamount = 1
	if(table_material)
		T.material = table_material
	if(buildstack_type)
		T.buildstack = buildstack_type
	if(reinforcement_material)
		T.reinforced = reinforcement_material
	if(carpet_stack_type)
		T.carpet_stack = carpet_stack_type
	T.update_connections(1)
	T.update_icon()
	T.update_desc()
	T.update_material()
	qdel(src)

/obj/structure/table_frame/proc/deconstruct()
	if(framestack)
		new framestack(get_turf(src), framestackamount)
	qdel(src)

/obj/structure/table_frame/proc/narsie_act()
	new /obj/structure/table_frame/wood(loc)
	qdel(src)

/obj/structure/table_frame/wood
	name = "wooden table frame"
	desc = "Four wooden legs with wooden framing rods for a table. You could easily pass through this."
	icon_state = "wood_frame"
	framestack = /obj/item/stack/material/wood
	framestackamount = 2

/obj/structure/table_frame/wood/attackby(obj/item/I, mob/user, click_params)
	if(isWrench(I))
		return ..()

	var/table_type
	var/carpet_stack_type
	var/buildstack_type
	var/material/table_material
	var/obj/item/stack/stack = I

	if(istype(I, /obj/item/stack/material/wood))
		var/obj/item/stack/material/wood_planks = I
		if(!wood_planks.get_amount())
			to_chat(user, SPAN_WARNING("You need one plank to do this!"))
			return TRUE
		table_type = /obj/structure/table/wood
		table_material = wood_planks.get_material()
		buildstack_type = wood_planks.type
	else if(istype(I, /obj/item/stack/tile/carpet))
		if(!stack.get_amount())
			to_chat(user, SPAN_WARNING("You need one carpet tile to do this!"))
			return TRUE
		table_type = /obj/structure/table/wood/poker
		carpet_stack_type = stack.type
	else
		return ..()

	to_chat(user, SPAN_NOTICE("You start adding [stack] to [src]..."))
	if(!do_after(user, 2 SECONDS, src) || (locate(/obj/structure/table) in loc))
		return TRUE
	if(!stack.use(1))
		return TRUE

	make_new_table(table_type, table_material, null, carpet_stack_type, buildstack_type)
	return TRUE
