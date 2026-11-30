// Ported from Aurora.3

/datum/cooking_recipe/icecreamsandwich
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/drink/ice = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	items = list(
		/obj/item/reagent_containers/food/snacks/icecream
	)
	result = /obj/item/reagent_containers/food/snacks/icecreamsandwich

/datum/cooking_recipe/banana_split
	fruit = list("banana" = 1)
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/drink/ice = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	items = list(
		/obj/item/reagent_containers/food/snacks/icecream
	)
	result = /obj/item/reagent_containers/food/snacks/banana_split

/datum/cooking_recipe/candiedapple
	fruit = list("apple" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/sugar = 5)
	result = /obj/item/reagent_containers/food/snacks/candiedapple

/datum/cooking_recipe/triolade
	appliance = SAUCEPAN
	items = list(
		/obj/item/reagent_containers/food/snacks/chocolatebar,
		/obj/item/reagent_containers/food/snacks/whitechocolate
	)
	reagents = list(/datum/reagent/nutriment/coco = 5 , /datum/reagent/drink/milk/cream = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify it
	result = /obj/item/reagent_containers/food/snacks/triolade

/datum/cooking_recipe/floatingisland
	fruit = list("cherries" = 1)
	reagents = list(/datum/reagent/nutriment/gelatin = 5, /datum/reagent/drink/ice = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	items = list(
		/obj/item/reagent_containers/food/snacks/pineapple_ring,
		/obj/item/reagent_containers/food/snacks/pineapple_ring
	)
	result = /obj/item/reagent_containers/food/snacks/floatingisland

/datum/cooking_recipe/chocolatecrepe
	appliance = SKILLET
	items = list(
	/obj/item/reagent_containers/food/snacks/plaincrepe
	)
	reagents = list(/datum/reagent/nutriment/choconutspread = 5)
	result = /obj/item/reagent_containers/food/snacks/crepe/chocolate

/datum/cooking_recipe/chocolatecrepe_fancy
	fruit = list("banana" = 1)
	items = list(
	/obj/item/reagent_containers/food/snacks/crepe/chocolate,
	/obj/item/reagent_containers/food/snacks/icecream
	)
	result = /obj/item/reagent_containers/food/snacks/crepe/chocolatefancy
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/whitechocolatecrepe
	appliance = SKILLET
	items = list(
	/obj/item/reagent_containers/food/snacks/plaincrepe,
	/obj/item/reagent_containers/food/snacks/whitechocolate
	)
	result = /obj/item/reagent_containers/food/snacks/crepe/whitechocolate

/datum/cooking_recipe/whitechocolatecrepe_fancy
	fruit = list("strawberries" = 1)
	items = list(
	/obj/item/reagent_containers/food/snacks/crepe/whitechocolate,
	/obj/item/reagent_containers/food/snacks/icecream
	)
	result = /obj/item/reagent_containers/food/snacks/crepe/whitechocolate_fancy
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/breakfastcrepe //yeah savory crepes are not exactly confections but... still kind of the best place for it.
	appliance = SKILLET
	items = list(
	/obj/item/reagent_containers/food/snacks/plaincrepe,
	/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagents = list(/datum/reagent/nutriment/protein/egg = 3)
	result = /obj/item/reagent_containers/food/snacks/crepe/breakfast

/datum/cooking_recipe/hamcheesecrepe
	appliance = SKILLET
	items = list(
	/obj/item/reagent_containers/food/snacks/plaincrepe,
	/obj/item/reagent_containers/food/snacks/cheesewedge,
	/obj/item/reagent_containers/food/snacks/cutlet
	)
	result = /obj/item/reagent_containers/food/snacks/crepe/hamcheese

/datum/cooking_recipe/custard
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5, /datum/reagent/nutriment/protein/egg = 3)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/custard

/datum/cooking_recipe/nakarka_mousse_berry
	appliance = SAUCEPAN
	fruit = list ("berries" = 1)
	reagents = list(/datum/reagent/drink/milk/nemiik = 5, /datum/reagent/drink/milk/cream = 5, /datum/reagent/sugar = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/nakarka_mousse

/datum/cooking_recipe/nakarka_mousse_cherry
	appliance = SAUCEPAN
	reagents = list(/datum/reagent/drink/milk/nemiik = 5, /datum/reagent/drink/milk/cream = 5, /datum/reagent/sugar = 5, /datum/reagent/nutriment/cherryjelly = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/nakarka_mousse/cherry

/datum/cooking_recipe/tiramisu
	appliance = MIX
	items = list(
		/obj/item/reagent_containers/food/snacks/foy,
		/obj/item/reagent_containers/food/snacks/foy,
		/obj/item/reagent_containers/food/snacks/foy,
		/obj/item/reagent_containers/food/snacks/foy,
		/obj/item/reagent_containers/food/snacks/foy,
		/obj/item/reagent_containers/food/snacks/foy
	)
	reagents = list(/datum/reagent/drink/coffee = 10, /datum/reagent/nutriment/coco = 5 , /datum/reagent/drink/milk/cream = 10, /datum/reagent/sugar = 10)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify it
	result = /obj/item/reagent_containers/food/snacks/sliceable/tiramisu_tray
