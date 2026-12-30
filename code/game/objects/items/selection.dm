/obj/item/selection
	name = "selection kit"
	abstract_type = /obj/item/selection
	/// Choices offered to the user, display name = type path to spawn
	var/list/selection_options

/obj/item/selection/attack_self(mob/living/user)
	var/response = tgui_input_list(user, "What do you take out of \the [src]?", capitalize(name), selection_options)
	// the prompt sleeps; the kit may have been used, dropped or taken meanwhile
	if(!response || QDELETED(src) || loc != user || user.incapacitated())
		return
	if(!user.unEquip(src))
		return
	var/picked_path = selection_options[response]
	var/obj/item/picked_item = new picked_path(get_turf(user))
	user.put_in_hands(picked_item)
	to_chat(user, SPAN_NOTICE("You take \the [picked_item] out of \the [src]."))
	qdel(src)
