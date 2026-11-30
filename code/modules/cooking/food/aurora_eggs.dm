// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\eggs.dm

/obj/item/reagent_containers/food/snacks/bacon_and_eggs
	name = "bacon and eggs"
	desc = "A piece of bacon and two fried eggs."
	icon = 'icons/obj/cooking/food/egg.dmi'
	icon_state = "bacon_and_eggs"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment/protein = 3, /datum/reagent/nutriment/protein/egg = 1)
	filling_color = "#FC5647"
/obj/item/reagent_containers/food/snacks/eggs_benedict
	name = "eggs benedict"
	desc = "A dish consisting of poached eggs and sliced ham on half a toasted english muffin, then covered with hollandaise sauce. Usually served in pairs."
	icon = 'icons/obj/cooking/food/egg.dmi'
	icon_state = "benedict"
	food_reagents = list(/datum/reagent/nutriment/protein/egg = 6, /datum/reagent/nutriment/protein = 2, /datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment/protein/egg = list("rich, creamy eggs" = 10), /datum/reagent/nutriment = list("toasted bread" = 5, "ham" = 3))
	filling_color = "#ebcd49"
	bitesize = 3
/obj/item/reagent_containers/food/snacks/friedegg/overeasy
	name = "over-easy fried egg"
	desc = "A fried egg, with a touch of salt and pepper. The yolk looks a bit runny."
/obj/item/reagent_containers/food/snacks/nakarka_omelette
	name = "nakarka omelette"
	desc = "A green omelette. The Nakarka cheese gives it a unique sort of kick. This dish is believed to originally be from Tret."
	icon = 'icons/obj/cooking/food/egg.dmi'
	icon_state = "omelette_nakarka"
	trash = /obj/item/trash/plate
	filling_color = "#8fda18"
	center_of_mass = "x=16;y=13"
	bitesize = 1
	food_reagents = list(/datum/reagent/nutriment/protein/egg = 5, /datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("sharp tanginess" = 5))
/obj/item/reagent_containers/food/snacks/omelette/fromage
	name = "omelette du fromage"
	desc = "That's all you can say!"
	icon_state = "omelette"
	trash = /obj/item/trash/plate
	filling_color = "#FFF9A8"
	center_of_mass = "x=16;y=13"
	food_reagents = list(/datum/reagent/nutriment/protein/egg = 8)
	food_reagent_data = list(/datum/reagent/nutriment/protein/egg = list("cheesy egg" = 3))
/obj/item/reagent_containers/food/snacks/omelette/veggie
	name = "veggie omelette"
	desc = "An omelette full of herbs, green onions, and other stuff that's probably good for you. Start your day off right!"
	icon_state = "omelette_veggie"
	food_reagents = list(/datum/reagent/nutriment/protein/egg = 3, /datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("veggies" = 3))
/obj/item/reagent_containers/food/snacks/poachedegg
	name = "poached egg"
	desc = "A delicately poached egg with a runny yolk. Healthier than its fried counterpart."
	icon = 'icons/obj/cooking/food/egg.dmi'
	icon_state = "poachedegg"
	trash = /obj/item/trash/plate
	filling_color = "#FFDF78"
	center_of_mass = "x=16;y=14"
	food_reagents = list(/datum/reagent/nutriment = 1, /datum/reagent/blackpepper = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("egg" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/shakshouka
	name = "shakshouka"
	desc = "A spicy middle eastern tomato and egg dish that has gained vast popularity in Elyra."
	icon = 'icons/obj/cooking/food/egg.dmi'
	icon_state = "shakshouka"
	trash = /obj/item/trash/shakshouka
	food_reagents = list(/datum/reagent/nutriment/protein/egg = 3, /datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("zesty tomatoes" = 4))
	filling_color = "#BB2912"
