// Port of Aurora.3's candy machine and cereal maker - mixer subtypes.
/obj/machinery/appliance/mixer/cereal
	name = "cereal maker"
	desc = "Now with Dann O's available!"
	icon_state = "cereal_off"
	cook_type = "cerealized"
	on_icon = "cereal_on"
	off_icon = "cereal_off"

	output_options = list(
		"Cereal" = /obj/item/reagent_containers/food/snacks/variable/cereal
	)

/obj/machinery/appliance/mixer/cereal/combination_cook(var/datum/cooking_item/CI)

	var/list/images = list()
	var/num = 0
	for (var/obj/item/I in CI.container)
		if (istype(I, /obj/item/reagent_containers/food/snacks/variable/cereal))
			//Images of cereal boxes on cereal boxes is dumb
			continue

		var/image/food_image = image(I.icon, I.icon_state)
		food_image.color = I.color
		food_image.add_overlay(I.overlays)
		food_image.transform *= 0.7 - (num * 0.05)
		food_image.pixel_x = rand(-2,2)
		food_image.pixel_y = rand(-3,5)

		if (!images[I.icon_state])
			images[I.icon_state] = food_image
			num++

		if (num > 3)
			continue

	var/obj/item/reagent_containers/food/snacks/result = ..()

	result.color = result.filling_color
	for (var/i in images)
		result.add_overlay(images[i])

/obj/machinery/appliance/mixer/candy
	name = "candy machine"
	desc = "Get yer candied cheese wheels here!"
	icon_state = "mixer_off"
	off_icon = "mixer_off"
	on_icon = "mixer_on"
	cook_type = "candied"
	cooking_coeff = 1.0

	output_options = list(
		"Jawbreaker" = /obj/item/reagent_containers/food/snacks/variable/jawbreaker,
		"Candy Bar" = /obj/item/reagent_containers/food/snacks/variable/candybar,
		"Sucker" = /obj/item/reagent_containers/food/snacks/variable/sucker,
		"Jelly" = /obj/item/reagent_containers/food/snacks/variable/jelly
	)

/obj/machinery/appliance/mixer/candy/change_product_appearance(var/obj/item/reagent_containers/food/snacks/product)
	food_color = get_random_colour(1)
	. = ..()
