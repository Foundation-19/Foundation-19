GLOBAL_LIST_EMPTY(tile_reskin_lists)

/obj/item/stack/tile/Initialize(mapload)
	. = ..()
	if(tile_reskin_types)
		tile_reskin_types = tile_reskin_list(tile_reskin_types)

/obj/item/stack/tile/attack_self(mob/user)
	if(tile_reskin_types)
		return tile_reskin(user)
	return ..()

/obj/item/stack/tile/proc/tile_reskin_list(list/values)
	var/string_id = values.Join("-")
	. = GLOB.tile_reskin_lists[string_id]
	if(.)
		return

	for(var/path in values)
		var/obj/item/stack/tile/type_cast_path = path
		values[path] = image(icon = initial(type_cast_path.icon), icon_state = initial(type_cast_path.icon_state))

	GLOB.tile_reskin_lists[string_id] = values
	return values

/obj/item/stack/tile/proc/tile_reskin(mob/user)
	var/obj/item/stack/tile/choice = show_radial_menu(user, src, tile_reskin_types, radius = 48, require_near = TRUE)
	if(!choice || choice == type)
		return

	var/obj/item/stack/tile/new_tile = new choice(user.drop_location(), amount)
	qdel(src)
	if(!QDELETED(new_tile))
		user.put_in_hands(new_tile)
