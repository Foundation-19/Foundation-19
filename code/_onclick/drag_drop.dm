/*
	MouseDrop:

	Called on the atom you're dragging.  In a lot of circumstances we want to use the
	recieving object instead, so that's the default action.  This allows you to drag
	almost anything into a trash can.
*/

/atom/proc/CanMouseDrop(atom/over, mob/user = usr, incapacitation_flags)
	if(!user || !over)
		return FALSE
	if(user.incapacitated(incapacitation_flags))
		return FALSE
	if(!src.Adjacent(user) || !over.Adjacent(user))
		return FALSE // should stop you from dragging through windows
	return TRUE

/atom/MouseDrop(atom/over)
	if(!usr || !over) return
	if(!Adjacent(usr) || !over.Adjacent(usr)) return // should stop you from dragging through windows

	spawn(0)
		over.MouseDrop_T(src,usr)
	return

// Receive a mouse drop
/atom/proc/MouseDrop_T(atom/dropping, mob/user)
	return

// caught here and not in MouseDrop(); clothing, guns and others override that one without calling the parent
/client/MouseDrop(atom/source, atom/over, src_location, over_location, src_control, over_control, params)
	if(isitem(source) && (isturf(over) || istype(over, /obj/structure/table)))
		var/obj/item/dragged_item = source
		if(dragged_item.drag_to_spot(over, mob, params))
			return
	return ..()

// slides an item that lies within reach to the exact spot under the cursor. TRUE if it got there
/obj/item/proc/drag_to_spot(atom/surface, mob/user, click_params)
	var/turf/destination = get_turf(surface)
	if(!isliving(user) || !isturf(loc) || anchored || throwing || !user.canClick() || !CanPhysicallyInteract(user))
		return FALSE
	if(!user.can_pull_size || user.can_pull_size < w_class || (pulledby && pulledby != user))
		return FALSE
	if(!surface.Adjacent(user) || !surface.Adjacent(src))
		return FALSE

	var/list/click_data = params2list(click_params)
	var/cursor_x = text2num(click_data["icon-x"])
	var/cursor_y = text2num(click_data["icon-y"])
	if(!cursor_x || !cursor_y)
		return FALSE

	var/obj/structure/table/table = surface
	if(istype(table))
		if(table.flipped == 1 || (table.can_plate && !table.material))
			return FALSE
		if(loc != destination)
			forceMove(destination) // Move() would bump into the table
	else if(destination.density || (loc != destination && !Move(destination)))
		return FALSE

	add_fingerprint(user)
	user.setClickCooldown(CLICK_CD_QUICK)
	if(istype(table, /obj/structure/table/rack))
		table.auto_align(src, click_params) // racks stack what's on them
		return TRUE

	var/list/center = center_of_mass ? cached_key_number_decode(center_of_mass) : list("x" = 16, "y" = 16)
	var/new_pixel_x = clamp(cursor_x, 1, world.icon_size) - center["x"]
	var/new_pixel_y = clamp(cursor_y, 1, world.icon_size) - center["y"]
	animate(src, pixel_x = new_pixel_x, pixel_y = new_pixel_y, pixel_z = 0, time = 0.3 SECONDS, easing = SINE_EASING)
	return TRUE
