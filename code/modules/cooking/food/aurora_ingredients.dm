// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\ingredients.dm

/obj/item/reagent_containers/food/snacks/mashedpotato
	name = "mashed potato"
	desc = "Pillowy mounds of mashed potato."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "mashedpotato"
	trash = /obj/item/trash/plate
	filling_color = "#EDDD00"
	center_of_mass = "x=16;y=11"

	food_reagents = list(/datum/reagent/nutriment = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("mashed potatoes" = 4))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/mashedpotato/on_reagent_change()
	if(reagents.has_reagent(/datum/reagent/condiment/gravy))
		name = "mashed potato and gravy"
		desc = "Pillowy mounds of mashed potato covered in thick gravy."
		icon_state = "mashedpotatogravy"
/obj/item/reagent_containers/food/snacks/nakarka_wedge
	name = "nakarka cheese wedge"
	desc = "Zzztop calling it Nakarka cheezzze. You zzzound ridicoulouzzz. Nakarka meanzzz cheezzze. You are literally calling it cheezzze cheezzze."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "nakarka_wedge"
	filling_color = "#7be717"
	bitesize = 2
	center_of_mass = "x=16;y=10"
/obj/item/reagent_containers/food/snacks/pineapple_ring
	name = "pineapple ring"
	desc = "What the hell is this?"
	icon = 'icons/obj/cooking/food/hydroponics_misc.dmi'
	icon_state = "pineapple_ring"
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/drink/juice/pineapple = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("sweetness" = 2))
	filling_color = "#FFF97D"
/obj/item/reagent_containers/food/snacks/plaincrepe
	name = "plain crepe"
	desc = "A very thin type of pancake, typically used to wrap sweet things for desserts or, more controversially, savory things."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "plaincrepe"
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("dough" = 2))
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 1)
	filling_color = "#caa178"
/obj/item/reagent_containers/food/snacks/sauerkraut
	name = "sauerkraut"
	desc = "Finely cut and fermented cabbage. A light pickled delight!"
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "sauerkraut"
	filling_color = "#EBE699"
	food_reagents = list(/datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("pickled lettuce" = 4))
	bitesize = 2
	trash = /obj/item/trash/plate
/obj/item/reagent_containers/food/snacks/sliced_pickle
	name = "bowl of sliced pickles"
	desc = "A little green side dish, or just something to mindlessly snack on."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "pickle_sliced"
	trash = /obj/item/trash/bowl_small
/obj/item/reagent_containers/food/snacks/spreads
	name = "nutri-spread"
	desc = "A stick of plant-based nutriments in a semi-solid form. I can't believe it's not margarine!"
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "marge"
	bitesize = 2
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 20)
	food_reagent_data = list(/datum/reagent/nutriment = list("margarine" = 1))
	filling_color = "#FFFBB8"
/obj/item/reagent_containers/food/snacks/spreads/butter
	name = "butter"
	desc = "A stick of pure butterfat made from milk products."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "butter"
	bitesize = 2
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment/triglyceride = 20, /datum/reagent/sodiumchloride = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("butter" = 1))
/obj/item/reagent_containers/food/snacks/spreads/lard
	name = "lard"
	desc = "A stick of animal fat."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "lard"
	bitesize = 2
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment/triglyceride = 5)
/obj/item/reagent_containers/food/snacks/whitechocolate
	name = "white chocolate bar"
	desc = "Claimed by some to not really be chocolate. Most don't care."
	icon = 'icons/obj/cooking/food/ingredients.dmi'
	icon_state = "whitechocolate"
	filling_color = "#E3E3C7"

	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("white chocolate" = 5))
	bitesize = 2
