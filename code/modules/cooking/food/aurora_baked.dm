// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\baked.dm

/obj/item/reagent_containers/food/snacks/baked_apple
	name = "baked apple"
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "baked_apple"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/glucose = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("apple" = 5, "raisins" = 5, "nuts" = 3, "cinnamon" = 3))
	filling_color = "#a04e1e"
/obj/item/reagent_containers/food/snacks/lasagna_meat_slice
	name = "meat lasagna"
	desc = "Not Adhomian food, yet... Very popular among Tajarans on Mondays for some reason."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "lasagna_meat"
	trash = /obj/item/trash/plate
	filling_color = "#e08b2a"
	bitesize = 2
	center_of_mass = "x=16;y=12"

/obj/item/reagent_containers/food/snacks/lasagna_meat_slice/update_icon()
	var/percent_lasagna_meat_slice = round((reagents.total_volume / 10) * 100)
	switch(percent_lasagna_meat_slice)
		if(0 to 50)
			icon_state = "lasagna_meat_half"
		if(51 to INFINITY)
			icon_state = "lasagna_meat"
/obj/item/reagent_containers/food/snacks/lasagna_veggie_slice
	name = "veggie lasagna"
	desc = "Layers of pasta, sauce, veggies and mushrooms carefully stacked on each other into an apartment block of deliciousness."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "lasagna_veg"
	trash = /obj/item/trash/plate
	filling_color = "#e08b2a"
	bitesize = 3
	center_of_mass = "x=16;y=12"

/obj/item/reagent_containers/food/snacks/lasagna_veggie_slice/update_icon()
	var/percent_lasagna_veggie_slice = round((reagents.total_volume / 10) * 100)
	switch(percent_lasagna_veggie_slice)
		if(0 to 50)
			icon_state = "lasagna_veg_half"
		if(51 to INFINITY)
			icon_state = "lasagna_veg"
/obj/item/reagent_containers/food/snacks/meat_pocket
	name = "meat pocket"
	desc = "Meat and cheese stuffed in a flatbread pocket, grilled to perfection."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "meat_pocket"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("flatbread" = 3))
	filling_color = "#BD8939"
/obj/item/reagent_containers/food/snacks/pig_in_a_blanket
	name = "pig in a blanket"
	desc = "A mini sausage wrapped in dough. Like a tiny hot dog but cuter. Oink oink zzz..."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "pig_blanket"
	food_reagents = list(/datum/reagent/nutriment = 1, /datum/reagent/nutriment/protein = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("baked dough" = 5), /datum/reagent/nutriment/protein = list("sausage" = 5))
	filling_color = "#a02d1e"
	bitesize = 3
/obj/item/reagent_containers/food/snacks/ribplate
	name = "plate of ribs"
	desc = "A half-rack of ribs, brushed with some sort of honey-glaze. Why are there no napkins on board?"
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "ribplate"
	trash = /obj/item/trash/plate
	filling_color = "#7A3D11"
	center_of_mass = "x=16;y=13"
	bitesize = 4
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment/triglyceride = 2, /datum/reagent/blackpepper = 1, /datum/reagent/nutriment/honey = 5)
/obj/item/reagent_containers/food/snacks/sliceable/meat_lasagna_tray
	name = "meat lasagna tray"
	desc = "Who doesn't love a hot, meaty, cheesy lasagna? Don't worry, there's enough in this tray for everyone! Assuming 'everyone' is 6 people and nobody wants seconds."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "lasagnatray_meat"
	slice_path = /obj/item/reagent_containers/food/snacks/lasagna_meat_slice
	slices_num = 6
	trash = /obj/item/trash/grease
	center_of_mass = "x=16;y=17"
	filling_color = "#e08b2a"
	food_reagents = list(/datum/reagent/nutriment = 24, /datum/reagent/nutriment/protein = 24, /datum/reagent/nutriment/protein/cheese = 12)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 4, "tomato" = 2))
	bitesize = 6
/obj/item/reagent_containers/food/snacks/sliceable/veggie_lasagna_tray
	name = "veggie lasagna tray"
	desc = "Cheesy, delicious, and vegetarian! Don't worry, there's enough in this tray for everyone! Assuming 'everyone' is 6 people and nobody wants seconds."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "lasagnatray_veg"
	slice_path = /obj/item/reagent_containers/food/snacks/lasagna_veggie_slice
	slices_num = 6
	trash = /obj/item/trash/grease
	center_of_mass = "x=16;y=17"
	filling_color = "#e08b2a"
	food_reagents = list(/datum/reagent/nutriment = 48, /datum/reagent/nutriment/protein/cheese = 12)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 4, "tomato" = 2, "mushrooms" = 2))
	bitesize = 6
