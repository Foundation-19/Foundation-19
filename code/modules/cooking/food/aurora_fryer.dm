// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\fryer.dm

/obj/item/reagent_containers/food/snacks/bowl/psiren_chips
	name = "psiren chips"
	desc = "Small, thin slices of Psiren skin deep fried and salted. Psiren skin responds very well to being fried, absorbing oil easily and becoming very crunchy in the process."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "psiren_chips"
	filling_color = "#1a778f"
	bitesize = 0.5
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("salted fish chips" = 5, "extreme crunchiness" = 5))
	trash = /obj/item/trash/bowl_small
/obj/item/reagent_containers/food/snacks/chickenkatsu
	name = "chicken katsu"
	desc = "A terran delicacy consisting of chicken fried in a light beer batter"
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "katsu"
	trash = /obj/item/trash/plate
	filling_color = "#E9ADFF"
	center_of_mass = "x=16;y=16"
	do_coating_prefix = 0
	bitesize = 1.5
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment/coating/beerbatter = 2, /datum/reagent/nutriment/triglyceride/oil = 1)

//Squiddle dee dee it's time to use that squid meat
/obj/item/reagent_containers/food/snacks/chilicheesefries
	name = "chili cheese fries"
	desc = "A mighty plate of fries, drowned in hot chili and cheese sauce. Because your arteries are overrated."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "chilicheesefries"
	trash = /obj/item/trash/plate
	filling_color = "#EDDD00"
	center_of_mass = "x=18;y=14"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/nutriment/protein = 2, /datum/reagent/capsaicin = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("fresh fries" = 4, "cheese" = 2, "chili peppers" = 2))
	bitesize = 4
/obj/item/reagent_containers/food/snacks/corn_dog
	name = "corn dog"
	desc = "A cornbread covered sausage deepfried in oil."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "corndog"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("corn batter" = 4))
	filling_color = "#FFF97D"
/obj/item/reagent_containers/food/snacks/falafelballs
	name = "falafel balls"
	desc = "A middle eastern dish also popular in Elyra, these crunchy fried chickpea balls are often served as a side to a dish of Hummus, in a Pita, or some sort of wrap."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "falafelballs"
	trash = /obj/item/trash/plate
	filling_color = "#74812c"
	food_reagents = list(/datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("fried chickpeas" = 3))
/obj/item/reagent_containers/food/snacks/fried_pickles
	name = "fried pickles"
	desc = "Add some crunching to your munching."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "fried_pickles"
	filling_color = "#cfda70"
	bitesize = 1
	trash = /obj/item/trash/bowl_small
	food_reagents = list(/datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("crunch" = 5))
/obj/item/reagent_containers/food/snacks/friedmushroom
	name = "fried mushroom"
	desc = "A tender, beer-battered plump helmet, fried to crispy perfection."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "friedmushroom"
	filling_color = "#EDDD00"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("fried mushroom" = 4))
	bitesize = 5
/obj/item/reagent_containers/food/snacks/fries_olympia
	name = "fries olympia"
	desc = "A simple Martian street food dish of crispy spiral-cut potatoes that are cut in two, deep fried, coated in paprika, and optionally covered in molten cheese. This is the non-cheesy version! It is sometimes called 'Chips Olympia', especially after 'Fries Olympia' became the punch line to a bunch of dark jokes about Violet Dawn."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "fries_olympia_no_cheese"
	filling_color = "#c0871d"
	bitesize = 3
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/triglyceride/oil = 1.2, /datum/reagent/capsaicin = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("crispy potato" = 5), /datum/reagent/capsaicin = list("paprika" = 5))
/obj/item/reagent_containers/food/snacks/fries_olympia_with_cheese
	name = "fries olympia with cheese"
	desc = "A simple Martian street food dish of crispy spiral-cut potatoes that are cut in two, deep fried, coated in paprika, and optionally covered in molten cheese. This is the cheesy version! It is sometimes called 'Chips Olympia', especially after 'Fries Olympia' became the punch line to a bunch of dark jokes about Violet Dawn."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "fries_olympia_cheesy"
	filling_color = "#c0871d"
	bitesize = 3
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/triglyceride/oil = 1.2, /datum/reagent/capsaicin = 2, /datum/reagent/nutriment/protein/cheese = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("crispy potato" = 5), /datum/reagent/capsaicin = list("paprika" = 5))
/obj/item/reagent_containers/food/snacks/funnelcake
	name = "funnel cake"
	desc = "Funnel cakes rule!"
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "funnelcake"
	filling_color = "#Ef1479"
	do_coating_prefix = 0
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment/coating/batter = 10, /datum/reagent/sugar = 5)
/obj/item/reagent_containers/food/snacks/jalapeno_poppers
	name = "jalapeno popper"
	desc = "A battered, deep-fried chili pepper"
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "popper"
	filling_color = "#00AA00"
	do_coating_prefix = 0

	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/coating/batter = 2, /datum/reagent/nutriment/triglyceride/oil = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("chili pepper" = 2))
	bitesize = 1
	coating = /datum/reagent/nutriment/coating/batter
/obj/item/reagent_containers/food/snacks/microchips
	name = "micro chips"
	desc = "Soft and rubbery. Should have fried them."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "microchips"
	trash = /obj/item/trash/plate
	filling_color = "#EDDD00"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("fresh fries" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/north60squid
	name = "north 60 squid"
	desc = "Xanan dish, Crunchy squid with a side of shrimp, swimming in a pool of garlic sauce. You'll often hear friendly arguments around Himavat City about which bar serves the best version of this."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "north60squid"
	trash = /obj/item/trash/north60squidempty
	filling_color = "#c79e77"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 4, /datum/reagent/nutriment = 1, /datum/reagent/nutriment/garlicsauce = 3)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("crunchy seafood" = 10), /datum/reagent/nutriment = list("apple" = 5, "lemon" = 5), /datum/reagent/nutriment/garlicsauce = list("garlic sauce" = 10))


/obj/item/reagent_containers/food/snacks/north60squid/update_icon()
	var/percent_north60squid = round((reagents.total_volume / 6) * 100)
	switch(percent_north60squid)
		if(0 to 70)
			icon_state = "north60squidhalf"
		if(71 to INFINITY)
			icon_state = "north60squid"
/obj/item/reagent_containers/food/snacks/pisanggoreng
	name = "pisang goreng"
	desc = "Crispy, starchy, sweet banana fritters. Popular street food in parts of Sol."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "pisanggoreng"
	trash = /obj/item/trash/plate
	filling_color = "#301301"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("fried bananas" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/poutine
	name = "poutine"
	desc = "Fries swimming in thick gravy and melty cheese. Oh, Canada! You really know what it's all aboot."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "poutine"
	trash = /obj/item/trash/plate
	filling_color = "#9c5e24"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein/cheese = 3, /datum/reagent/condiment/gravy = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("fresh fries" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/psiren_chip
	name = "psiren chip"
	desc = "A crunchy square of deep fried Psiren skin. Crunches in your mouth, not in your hand."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "psiren_chip"
	bitesize = 1
	filling_color = "#1a778f"
/obj/item/reagent_containers/food/snacks/risottoballs
	name = "risotto balls"
	desc = "Mushroom risotto that has been battered and deep fried. The best use of leftovers!"
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "risottoballs"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#edd7d7"
	center_of_mass = "x=15;y=9"
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1, /datum/reagent/nutriment/rice = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("spices" = 2, "mushroom" = 2))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/roefritters
	name = "roe fritters"
	desc = "Fried patties made from fish eggs."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "fritters"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/coating/batter = 5, /datum/reagent/nutriment/protein/seafood = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("brine" = 3, "fish" = 3))
	bitesize = 6
	trash = /obj/item/trash/plate

//Fishy Recipes
//==================
/obj/item/reagent_containers/food/snacks/sweet_and_sour
	name = "sweet and sour pork"
	desc = "A traditional ancient sol recipie with a few liberties taken with meat selection."
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "sweet_and_sour"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("sweet and sour" = 6))
	trash = /obj/item/trash/plate
	filling_color = "#FC5647"
