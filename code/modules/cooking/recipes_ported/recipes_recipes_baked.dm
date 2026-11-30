// Ported from Aurora.3

/datum/cooking_recipe/loadedbakedpotato
	appliance = OVEN
	fruit = list("potato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cheesewedge)
	result = /obj/item/reagent_containers/food/snacks/loadedbakedpotato

/datum/cooking_recipe/ribplate //Putting this here for not seeing a roast section.
	appliance = OVEN
	reagents = list(/datum/reagent/nutriment/honey = 5, /datum/reagent/spacespice = 2, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/ribplate

/datum/cooking_recipe/eggplantparm
	appliance = OVEN
	fruit = list("eggplant" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
		)
	result = /obj/item/reagent_containers/food/snacks/eggplantparm

/datum/cooking_recipe/meat_pocket
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/meat_pocket
	result_quantity = 2

/datum/cooking_recipe/donkpocket
	appliance = OVEN | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/meatball
	)
	result = /obj/item/reagent_containers/food/snacks/donkpocket

/datum/cooking_recipe/donkpocket/make_food(obj/container as obj)
	. = ..(container)

/datum/cooking_recipe/plumphelmetbiscuit
	appliance = OVEN | MICROWAVE
	fruit = list("plumphelmet" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/flour = 5)
	result = /obj/item/reagent_containers/food/snacks/plumphelmetbiscuit

/datum/cooking_recipe/spacylibertyduff
	appliance = OVEN | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/ethanol/vodka = 5, /datum/reagent/psilocybin = 5)
	result = /obj/item/reagent_containers/food/snacks/spacylibertyduff

/datum/cooking_recipe/hotdiggitydonk
	appliance = OVEN | MICROWAVE | GRILL
	items = list(
		/obj/item/reagent_containers/food/snacks/donkpocket
	)
	result = /obj/item/reagent_containers/food/snacks/donkpocket

/datum/cooking_recipe/hotdiggitydonk/make_food(obj/container as obj)
	. = ..(container)

/datum/cooking_recipe/meat_lasagna_tray
	appliance = OVEN
	fruit = list("tomato" = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/meat_lasagna_tray
	reagent_mix = RECIPE_REAGENT_REPLACE //Replacing the ingredients and filling in a bit extra for simplicity's sake

/datum/cooking_recipe/veggie_lasagna_tray
	appliance = OVEN
	fruit = list("tomato" = 3, "eggplant" = 1, "onion" = 1, "mushroom" = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/veggie_lasagna_tray
	reagent_mix = RECIPE_REAGENT_REPLACE //Replacing the ingredients and filling in a bit extra for simplicity's sake

/datum/cooking_recipe/pigs_in_a_blanket
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/sausage,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/pig_in_a_blanket
	result_quantity = 3

/datum/cooking_recipe/baked_apple
	appliance = OVEN
	fruit = list("apple" = 1)
	reagents = list(/datum/reagent/sugar = 5, /datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/no_raisin
	)
	result = /obj/item/reagent_containers/food/snacks/baked_apple
	reagent_mix = RECIPE_REAGENT_REPLACE
