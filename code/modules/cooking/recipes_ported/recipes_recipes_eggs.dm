// Ported from Aurora.3

/datum/cooking_recipe/chocolateegg
	appliance = SAUCEPAN | POT | MICROWAVE // melt the chocolate
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/chocolatebar
	)
	result = /obj/item/reagent_containers/food/snacks/chocolateegg

/datum/cooking_recipe/friedegg
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/friedegg/overeasy
	)
	result = /obj/item/reagent_containers/food/snacks/friedegg

/datum/cooking_recipe/friedegg_easy
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/friedegg/overeasy

/datum/cooking_recipe/boiledegg
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	items = list(
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/boiledegg

/datum/cooking_recipe/bacon_and_eggs
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/bacon,
		/obj/item/reagent_containers/food/snacks/friedegg
	)
	result = /obj/item/reagent_containers/food/snacks/bacon_and_eggs

/datum/cooking_recipe/omelette
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/protein/egg = 6, /datum/reagent/drink/milk = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/omelette

/datum/cooking_recipe/omelette_veggie
	appliance = SKILLET
	fruit = list("onion" = 1) //if herbs ever get added to the game please add them to this recipe
	reagents = list(/datum/reagent/nutriment/protein/egg = 3, /datum/reagent/drink/milk = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/omelette/veggie

/datum/cooking_recipe/omelette_du_fromage
	appliance = SKILLET
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagents = list(/datum/reagent/nutriment/protein/egg = 6)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/omelette/fromage

/datum/cooking_recipe/poachedegg
	appliance = SKILLET | SAUCEPAN
	reagents = list(/datum/reagent/spacespice = 1, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Get that water outta here
	result = /obj/item/reagent_containers/food/snacks/poachedegg

/datum/cooking_recipe/chawanmushi
	appliance = SAUCEPAN
	fruit = list("mushroom" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/soysauce = 5, /datum/reagent/nutriment/protein/egg = 6)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/chawanmushi

/datum/cooking_recipe/shakshouka
	appliance = SKILLET
	fruit = list("tomato" = 2)
	reagent_mix = RECIPE_REAGENT_REPLACE //Get that water outta here
	reagents = list(/datum/reagent/spacespice = 2, /datum/reagent/blackpepper = 1, /datum/reagent/nutriment/protein/egg = 6)
	result = /obj/item/reagent_containers/food/snacks/shakshouka

/datum/cooking_recipe/eggs_benedict
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/protein/egg = 3, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit,
		/obj/item/reagent_containers/food/snacks/poachedegg,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/eggs_benedict

/datum/cooking_recipe/nakarka_omelette
	appliance = SKILLET
	items = list(
		/obj/item/reagent_containers/food/snacks/nakarka_wedge,
		/obj/item/reagent_containers/food/snacks/nakarka_wedge
	)
	reagents = list(/datum/reagent/nutriment/protein/egg = 6)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/nakarka_omelette
