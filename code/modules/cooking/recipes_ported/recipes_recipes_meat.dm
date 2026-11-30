// Ported from Aurora.3

/datum/cooking_recipe/cutlet
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/rawcutlet
	)
	result = /obj/item/reagent_containers/food/snacks/cutlet

/datum/cooking_recipe/meatball
	appliance = SKILLET | SAUCEPAN | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/rawmeatball
	)
	result = /obj/item/reagent_containers/food/snacks/meatball

/datum/cooking_recipe/bacon
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/rawbacon
	)
	result = /obj/item/reagent_containers/food/snacks/bacon

/datum/cooking_recipe/bacon_oven
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/spreads
	)
	result = /obj/item/reagent_containers/food/snacks/bacon/oven
	result_quantity = 6

//Bacon

/datum/cooking_recipe/bacon_pan
	appliance = SKILLET
	items = list(
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/rawbacon,
		/obj/item/reagent_containers/food/snacks/spreads
	)
	result = /obj/item/reagent_containers/food/snacks/bacon/pan
	result_quantity = 6

/datum/cooking_recipe/meatsteak
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/meatsteak

/datum/cooking_recipe/syntisteak
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/meat/syntiflesh)
	result = /obj/item/reagent_containers/food/snacks/meatsteak

/datum/cooking_recipe/sausage
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	result = /obj/item/reagent_containers/food/snacks/sausage
	result_quantity = 2

/datum/cooking_recipe/hotdog
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/sausage
	)
	result = /obj/item/reagent_containers/food/snacks/hotdog

/datum/cooking_recipe/classichotdog
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/meat/corgi
	)
	result = /obj/item/reagent_containers/food/snacks/classichotdog

/datum/cooking_recipe/pepperoni
	appliance = SKILLET
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/spacespice = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sausage
	)
	result = /obj/item/reagent_containers/food/snacks/pepperoni
	result_quantity = 1

/datum/cooking_recipe/nugget
	appliance = FRYER
	reagents = list(/datum/reagent/nutriment/flour = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/nugget
	result_quantity = 4

/datum/cooking_recipe/donerkebab
	fruit = list("tomato" = 1, "cabbage" = 1)
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/spacespice = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/pita,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	result = /obj/item/reagent_containers/food/snacks/donerkebab

/datum/cooking_recipe/schnitzel
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/flour = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat
	)
	result = /obj/item/reagent_containers/food/snacks/schnitzel
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/cozmo_cubes
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/protein/egg = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish/cosmozoan,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/cozmo_cubes
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/steak_tartare
	fruit = list("onion" = 1)
	appliance = MIX
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1, /datum/reagent/nutriment/protein/egg = 3)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/steak_tartare
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/meatloaf
	appliance = OVEN
	fruit = list("onion" = 1)
	reagents = list(/datum/reagent/nutriment/protein/egg = 3, /datum/reagent/nutriment/ketchup = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/meatloaf
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/psitenders
	appliance = FRYER | SKILLET
	reagents = list(/datum/reagent/nutriment/flour = 5, /datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/raw_psiren_cutlet,
		/obj/item/reagent_containers/food/snacks/raw_psiren_cutlet,
		/obj/item/reagent_containers/food/snacks/raw_psiren_cutlet,
		/obj/item/reagent_containers/food/snacks/sauerkraut
	)
	result = /obj/item/reagent_containers/food/snacks/psitenders

/datum/cooking_recipe/psitenders/make_food(obj/container) // so people don't end up eating raw flour
	. = ..()
	var/list/results = .
	for(var/thing in results)
		var/obj/item/XMG = thing
		XMG.reagents.del_reagent(/datum/reagent/nutriment/flour)

/datum/cooking_recipe/psychoyaki
	appliance = SKILLET | GRILL
	reagents = list(/datum/reagent/nutriment/coating/batter = 5, /datum/reagent/nutriment/mayonnaise = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/raw_psiren_cutlet,
		/obj/item/reagent_containers/food/snacks/raw_psiren_cutlet,
		/obj/item/reagent_containers/food/snacks/raw_psiren_cutlet,
		/obj/item/reagent_containers/food/snacks/psiren_leather
	)
	result = /obj/item/reagent_containers/food/snacks/psychoyaki
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/psirensteak
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/psiren_body_meat)
	result = /obj/item/reagent_containers/food/snacks/psirensteak

/datum/cooking_recipe/cornucopia
	appliance = OVEN
	reagents = list(/datum/reagent/spacespice/pumpkinspice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/psiren_tentacle_meat,
		/obj/item/reagent_containers/food/snacks/risotto
	)
	result = /obj/item/reagent_containers/food/snacks/cornucopia
	result_quantity = 2

/datum/cooking_recipe/grilled_tentacle
	appliance = OVEN | GRILL
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/psiren_tentacle_meat
	)
	result = /obj/item/reagent_containers/food/snacks/grilled_tentacle
