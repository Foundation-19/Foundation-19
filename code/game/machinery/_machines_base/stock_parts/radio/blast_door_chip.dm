// Blast door assembly chip: a radio transmitter preconfigured for blast doors.
// Set its ID with a multitool, then install it in a button (panel open). Pressing the button toggles every
// blast door and shutter with that ID, the same way mapped blast door buttons do.
/obj/item/stock_parts/radio/transmitter/basic/buildable/blast_door
	name = "blast door assembly chip"
	desc = "A small radio chip that makes a button control blast doors and shutters. Set its ID with a multitool, then install it in a button."
	icon = 'icons/obj/doors/door_assembly.dmi'
	icon_state = "door_electronics"
	color = COLOR_GRAY80
	frequency = BLAST_DOORS_FREQ
	multitool_extension = null // The ID is set directly with a multitool instead of through the generic radio menu.
	matter = list(MATERIAL_STEEL = 200, MATERIAL_GLASS = 100)

/obj/item/stock_parts/radio/transmitter/basic/buildable/blast_door/on_install(obj/machinery/machine)
	// Rebuilt on every install: sanitize_events() in the parent strips entries the host machine can't provide,
	// so a chip that was once put in some other machine would otherwise stay broken.
	transmit_on_change = list("toggle_door" = decls_repository.get_decl(/decl/public_access/public_variable/button_active))
	if(frequency != BLAST_DOORS_FREQ)
		set_frequency(BLAST_DOORS_FREQ, null)
	..()

/obj/item/stock_parts/radio/transmitter/basic/buildable/blast_door/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, "Its ID is [id_tag ? "\"[id_tag]\"" : "not set"].")

/obj/item/stock_parts/radio/transmitter/basic/buildable/blast_door/attackby(obj/item/W, mob/user)
	if(isMultitool(W))
		var/new_id = sanitizeSafe(input(user, "Enter the ID of the blast doors this chip should control.", name, id_tag) as null|text, MAX_NAME_LEN)
		if(!new_id || QDELETED(src) || user.incapacitated() || user.get_active_hand() != W)
			return TRUE
		if(get_dist(get_turf(src), get_turf(user)) > 1)
			return TRUE
		id_tag = new_id
		to_chat(user, SPAN_NOTICE("You set the ID of \the [src] to \"[id_tag]\"."))
		return TRUE
	return ..()
