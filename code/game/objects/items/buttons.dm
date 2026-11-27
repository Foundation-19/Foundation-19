// Lightswitch Hull

/obj/item/frame/light_switch
	name = "light switch frame"
	desc = "Used for building a light switch."
	icon = 'icons/obj/power.dmi'
	icon_state = "light-p"
	obj_flags = OBJ_FLAG_CONDUCTIBLE

/obj/item/frame/light_switch/windowtint
	name = "window tint switch frame"
	desc = "Used for building a window tint switch."
	icon = 'icons/obj/power.dmi'
	icon_state = "light-p"
	obj_flags = OBJ_FLAG_CONDUCTIBLE

GLOBAL_LIST_INIT(possible_switch_offsets, list(
		"North" = list(
			"Middle Lower" = list(0,25),
			"Offset Lower" = list(7,25),
			"Middle Upper" = list(0,32),
			"Offset Upper" = list(7,32)),
		"East" = list(
			"Middle Lower" = list(25,0),
			"Offset Lower" = list(25,7),
			"Middle Upper" = list(32,0),
			"Offset Upper" = list(32,7)),
		"South" = list(
			"Middle Lower" = list(0,-25),
			"Offset Lower" = list(7,-25),
			"Middle Upper" = list(0,-32),
			"Offset Upper" = list(7,-32)),
		"West" = list(
			"Middle Lower" = list(-25,0),
			"Offset Lower" = list(-25,7),
			"Middle Upper" = list(-32,0),
			"Offset Upper" = list(-32,7))))


/obj/item/frame/light_switch/proc/position_with_direction(obj/item/frame/light_switch/S as obj, mob/user as mob)
	for(var/i = 5; i >= 0; i -= 1)
		var/direction_choice = input(user, "In which direction?", "Select direction.") as null|anything in GLOB.possible_switch_offsets
		if(!direction_choice || user.incapacitated() || !user.Adjacent(src))
			return 0

		var/list/position_options = GLOB.possible_switch_offsets[direction_choice]

		var/position_choice = input(user, "Which position?", "Select Position") as null|anything in position_options
		if(!position_choice || user.incapacitated() || !user.Adjacent(src))
			return 0

		var/list/position_data = position_options[position_choice]
		S.pixel_x = position_data[1]
		S.pixel_y = position_data[2]

		var/confirm = alert(user, "Is this what you want? Chances Remaining: [i]", "Confirmation", "Yes", "No")
		if(confirm == "Yes")
			break
	return 1

/obj/item/frame/light_switch/attackby(obj/item/tool as obj, mob/user as mob)	//construction
	if(isWrench(tool))
		new /obj/item/stack/material/steel( get_turf(src.loc), 1 )
		qdel(src)
	else if(isScrewdriver(tool) && isturf(user.loc))
		var/obj/machinery/light_switch/S = new (user.loc)
		if(position_with_direction(S, user))
			to_chat(user, "You fasten \the [S] with your [tool].")
			qdel(src)
		else
			qdel(S)
	else ..()

/obj/item/frame/light_switch/windowtint/attackby(obj/item/tool as obj, mob/user as mob)
	if(isWrench(tool))
		new /obj/item/stack/material/steel( get_turf(src.loc), 1 )
		qdel(src)
	else if(isScrewdriver(tool) && isturf(user.loc))
		var/obj/machinery/button/windowtint/S = new(user.loc)
		if(position_with_direction(S, user))
			to_chat(user, "You fasten \the [S] with your [tool].")
			qdel(src)
		else
			qdel(S)
	else ..()

// Button frame. Mounts on a wall (through the wall's frame handling) or on a table.
/obj/item/frame/button
	name = "button frame"
	desc = "Used for building a button. Use it on a wall or a table to mount it, then add components."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "blastctrl"
	w_class = ITEM_SIZE_SMALL
	build_machine_type = /obj/machinery/button/blast_door
	refund_amt = 1
	var/datum/build_preview/preview

/obj/item/frame/button/resolve_attackby(atom/A, mob/user, click_params)
	if(istype(A, /obj/structure/table))
		try_build_on_table(A, user)
		return TRUE
	return ..()

/obj/item/frame/button/try_build(turf/on_wall)
	var/mob/user = usr
	if(!istype(user) || get_dist(on_wall, user) > 1)
		return
	if(!can_mount_on_wall(on_wall, user))
		return
	var/turf/T = get_turf(user)
	var/obj/machinery/button/button = build_button(T, user)
	if(!button)
		return
	button.pixel_x = (on_wall.x - T.x) * 24
	button.pixel_y = (on_wall.y - T.y) * 24
	to_chat(user, SPAN_NOTICE("You mount \the [button] on \the [on_wall]."))

// Wall buttons go on the holder's own tile (or from_turf, for previews), shifted towards the wall.
/obj/item/frame/button/proc/can_mount_on_wall(turf/on_wall, mob/user, silent = FALSE, turf/from_turf)
	var/turf/T = from_turf || get_turf(user)
	var/wall_dir = get_dir(T, on_wall)
	if(!(wall_dir in GLOB.cardinal))
		if(!silent)
			to_chat(user, SPAN_WARNING("You need to stand right next to the wall to mount \the [src]."))
		return FALSE
	if(!istype(T, /turf/simulated/floor))
		if(!silent)
			to_chat(user, SPAN_WARNING("\The [src] cannot be placed on this spot."))
		return FALSE
	if(gotwallitem(T, GLOB.reverse_dir[wall_dir]))
		if(!silent)
			to_chat(user, SPAN_WARNING("There's already an item on this wall!"))
		return FALSE
	var/new_pixel_x = (on_wall.x - T.x) * 24
	var/new_pixel_y = (on_wall.y - T.y) * 24
	for(var/obj/machinery/button/other in T)
		if(other.pixel_x == new_pixel_x && other.pixel_y == new_pixel_y)
			if(!silent)
				to_chat(user, SPAN_WARNING("There's already a button there!"))
			return FALSE
	return TRUE

/obj/item/frame/button/proc/can_mount_on_table(obj/structure/table/table, mob/user, silent = FALSE)
	var/turf/T = get_turf(table)
	if(!T)
		return FALSE
	if(locate(/obj/machinery/button) in T)
		if(!silent)
			to_chat(user, SPAN_WARNING("There's already a button on \the [table]."))
		return FALSE
	return TRUE

/obj/item/frame/button/proc/try_build_on_table(obj/structure/table/table, mob/user)
	if(get_dist(get_turf(user), get_turf(table)) > 1 || !can_mount_on_table(table, user))
		return
	var/obj/machinery/button/button = build_button(get_turf(table), user)
	if(!button)
		return
	button.pixel_y = 4
	to_chat(user, SPAN_NOTICE("You mount \the [button] on \the [table]."))

/obj/item/frame/button/Initialize()
	. = ..()
	preview = new(src)

/obj/item/frame/button/Destroy()
	QDEL_NULL(preview)
	return ..()

/obj/item/frame/button/equipped(mob/user, slot)
	. = ..()
	if(slot == slot_l_hand || slot == slot_r_hand)
		preview?.attach(user)
	else
		preview?.detach()

/obj/item/frame/button/dropped(mob/user)
	. = ..()
	preview?.detach()

/obj/item/frame/button/on_active_hand(mob/M)
	. = ..()
	preview?.attach(M)

// Shows the button, see-through, where it would go: on the wall or table under the holder's mouse.
// A wall button is shown on the wall's side facing the holder, which is where they would stand to mount it.
/obj/item/frame/button/get_build_preview(mob/user, turf/target)
	var/obj/machinery/button/button_type = build_machine_type
	var/image/I
	if(istype(target, /turf/simulated/wall))
		var/turf/user_turf = get_turf(user)
		var/dx = user_turf.x - target.x
		var/dy = user_turf.y - target.y
		if(!dx && !dy)
			return
		var/side = (abs(dx) >= abs(dy)) ? (dx > 0 ? EAST : WEST) : (dy > 0 ? NORTH : SOUTH)
		var/turf/stand = get_step(target, side)
		if(!stand)
			return
		I = make_build_preview(initial(button_type.icon), initial(button_type.icon_state), stand, can_mount_on_wall(target, user, TRUE, stand), preview_layer = ABOVE_OBJ_LAYER)
		I.pixel_x = (target.x - stand.x) * 24
		I.pixel_y = (target.y - stand.y) * 24
		return I
	var/obj/structure/table/table = locate() in target
	if(table)
		I = make_build_preview(initial(button_type.icon), initial(button_type.icon_state), target, can_mount_on_table(table, user, TRUE), preview_layer = ABOVE_OBJ_LAYER)
		I.pixel_y = 4
		return I

/obj/item/frame/button/proc/build_button(turf/T, mob/user)
	if(QDELETED(src) || !user.unEquip(src, T))
		return
	var/obj/machinery/button/button = new build_machine_type(T, 0, FALSE)
	button.strip_for_construction()
	button.update_icon()
	button.add_fingerprint(user)
	qdel(src)
	return button
