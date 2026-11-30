////////////////////////////////////////////////////////////////////////////////
/// Food.
////////////////////////////////////////////////////////////////////////////////
/obj/item/reagent_containers/food
	randpixel = 6
	atom_flags = ATOM_FLAG_OPEN_CONTAINER
	possible_transfer_amounts = null
	volume = 50 //Sets the default container amount for all food items.
	var/filling_color = "#ffffff" //Used by sandwiches.
	var/trash = null

	/// An associative list of reagent types associated to the volume to add.
	var/list/food_reagents

	/// Aurora cooking port: associative list of reagent types associated to their
	/// initial data (taste maps). Reagents listed here but not in food_reagents get
	/// added with amount = sum of their data values.
	var/list/food_reagent_data

/obj/item/reagent_containers/food/Initialize()
	. = ..()
	if (reagents)
		for (var/V in food_reagents)
			reagents.add_reagent(V, food_reagents[V], food_reagent_data ? food_reagent_data[V] : null)
		for (var/V in food_reagent_data)
			if (reagents.get_reagent(V))
				continue
			var/list/rdata = food_reagent_data[V]
			var/amt = 0
			for (var/k in rdata)
				amt += rdata[k]
			reagents.add_reagent(V, amt, rdata)

/obj/item/reagent_containers/food/on_color_transfer_reagent_change()
	for(var/datum/reagent/R in reagents.reagent_list)
		if (!R.color_foods)
			continue
		color = R.color //Possible todo: Mixing of food-coloring reagents for final result?
