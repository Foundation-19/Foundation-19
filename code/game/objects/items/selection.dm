/obj/item/selection
	name = "selection kit"
	abstract_type = /obj/item/selection
	/// Choices offered to the user, display name = type path to spawn
	var/list/selection_options

/obj/item/selection/attack_self(mob/living/user)
	var/list/options = get_options(user)
	if(!length(options))
		return
	var/list/choices = list()
	for(var/option in options)
		choices[option] = get_option_image(options[option])
	var/response = show_radial_menu(user, src, choices, require_near = TRUE)
	// the menu sleeps; the kit may have been used, dropped, taken or locked meanwhile
	if(!response || QDELETED(src) || loc != user || user.incapacitated() || !(response in get_options(user)))
		return
	if(!user.unEquip(src))
		return
	var/picked_path = selection_options[response]
	var/obj/item/picked_item = new picked_path(get_turf(user))
	on_pick(picked_item)
	user.put_in_hands(picked_item)
	to_chat(user, SPAN_NOTICE("You take \the [picked_item] out of \the [src]."))
	qdel(src)

/obj/item/selection/proc/on_pick(obj/item/picked_item)
	return

/obj/item/selection/proc/get_options(mob/user)
	return selection_options

/obj/item/selection/proc/get_option_image(obj/item/option_path)
	return image(initial(option_path.icon), initial(option_path.icon_state))
