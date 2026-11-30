// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\noodles.dm

/obj/item/reagent_containers/food/snacks/boiledspaghetti
	name = "boiled spaghetti"
	desc = "A plain dish of noodles, this sucks."
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "spaghettiboiled"
	trash = /obj/item/trash/plate
	filling_color = "#FCEE81"
	center_of_mass = "x=16;y=10"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("noodles" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/fettuccine_alfredo
	name = "fettuccine alfredo"
	desc = "Pasta lathered in a white, buttery parmesan cheese and cream sauce. Classic Italian!"
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "alfredo"
	trash = /obj/item/trash/plate
	filling_color = "#f8e8b1"
	center_of_mass = "x=16;y=10"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein/cheese = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 5, "garlic" = 3), /datum/reagent/nutriment/protein/cheese = list("creamy parmesan" = 5))

/obj/item/reagent_containers/food/snacks/fettuccine_alfredo/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_fettuccine_alfredo = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_fettuccine_alfredo)
		if(0 to 49)
			icon_state = "alfredo_half"
		if(50 to INFINITY)
			icon_state = "alfredo"
/obj/item/reagent_containers/food/snacks/lomein
	name = "lo mein"
	desc = "A popular Chinese noodle dish. Chopsticks optional."
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "lomein"
	trash = /obj/item/trash/plate
	filling_color = "#FCEE81"
	center_of_mass = "x=16;y=10"
	food_reagent_data = list(/datum/reagent/nutriment = list("rice" = 2, "mushroom" = 2, "cabbage" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/macandcheese
	name = "mac and cheese"
	desc = "Cheesy, simple, messy fun."
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "macandcheese"
	trash = /obj/item/trash/snack_bowl/macandcheese
	filling_color = "#F1C022"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein/cheese = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 5))
/obj/item/reagent_containers/food/snacks/macandcheese/bacon
	name = "bacon mac and cheese"
	icon_state = "baconmacandcheese"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein/cheese = 5, /datum/reagent/nutriment/protein = 3)
/obj/item/reagent_containers/food/snacks/meatballspaghetti
	name = "spaghetti and meatballs"
	desc = "Now thats a nic'e meatball!"
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "meatballspaghetti"
	trash = /obj/item/trash/plate
	filling_color = "#DE4545"
	center_of_mass = "x=16;y=10"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("noodles" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/ravioli
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "ravioli"
	trash = /obj/item/trash/plate
	filling_color = "#e9c880"
	center_of_mass = "x=16;y=10"
	food_reagents = list(/datum/reagent/nutriment = 6)
	bitesize = 2
/obj/item/reagent_containers/food/snacks/ravioli/cheese
	name = "cheese ravioli"
	desc = "Ravioli with ricotta filling and creamy tomato sauce."
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein/cheese = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 5, "tomato sauce" = 5), /datum/reagent/nutriment/protein/cheese = list("ricotta cheese" = 10))
/obj/item/reagent_containers/food/snacks/ravioli/meat
	name = "meat ravioli"
	icon_state = "raviolimeat"
	desc = "Ravioli with ground meat filling and creamy tomato sauce."
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 5, "tomato sauce" = 5), /datum/reagent/nutriment/protein = list ("ground meat" = 5))
/obj/item/reagent_containers/food/snacks/ravioli/nakarka
	name = "nakarka ravioli"
	icon_state = "ravioli_nakarka"
	desc = "Ravioli with Nakarka cheese filling in a sour cream and chives based sauce."
	food_reagents = list(/datum/reagent/nutriment = 10)
	food_reagent_data = list(/datum/reagent/nutriment = list("sharp tanginess" = 5, "pasta" = 4, "sour cream" = 4, "chives" = 3))
/obj/item/reagent_containers/food/snacks/spaghetti
	name = "spaghetti"
	desc = "A bundle of raw spaghetti."
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "spaghetti"
	filling_color = "#EDDD00"
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("noodles" = 2))
	bitesize = 1
/obj/item/reagent_containers/food/snacks/spaghettibolognese
	name = "spaghetti bolognese"
	desc = "If it's not from the bologna region of italy it's really just sparkling noodles."
	icon = 'icons/obj/cooking/food/noodles.dmi'
	icon_state = "bolognese"
	trash = /obj/item/trash/plate
	filling_color = "#a15b0a"
	center_of_mass = "x=16;y=10"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/drink/juice/tomato = 5, /datum/reagent/nutriment/protein = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("spaghetti" = 5, "seasoned vegetables" = 4), /datum/reagent/nutriment/protein= list ("ground beef" = 5))
	bitesize = 3
