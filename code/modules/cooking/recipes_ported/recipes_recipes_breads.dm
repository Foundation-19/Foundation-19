// Ported from Aurora.3

/datum/cooking_recipe/bun
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/bun

/datum/cooking_recipe/bunbun
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/bun
	)
	result = /obj/item/reagent_containers/food/snacks/bunbun

/datum/cooking_recipe/bread
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough
	)
	reagents = list(/datum/reagent/sodiumchloride = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/bread

/datum/cooking_recipe/tofubread
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/tofubread

/datum/cooking_recipe/creamcheesebread
	appliance = OVEN
	reagents = list(/datum/reagent/nutriment/protein/cream_cheese = 15)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/creamcheesebread

/datum/cooking_recipe/meatbread
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/meatbread

/datum/cooking_recipe/syntibread
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/meat/syntiflesh,
		/obj/item/reagent_containers/food/snacks/meat/syntiflesh,
		/obj/item/reagent_containers/food/snacks/meat/syntiflesh,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/meatbread

/datum/cooking_recipe/xenomeatbread
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/xenomeatbread

/datum/cooking_recipe/bananabread
	appliance = OVEN
	fruit = list("banana" = 1)
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 15)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/bananabread

/datum/cooking_recipe/baguette
	appliance = OVEN
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/baguette

/datum/cooking_recipe/croissant
	appliance = OVEN
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/water = 5, /datum/reagent/drink/milk = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	items = list(/obj/item/reagent_containers/food/snacks/dough)
	result = /obj/item/reagent_containers/food/snacks/croissant

/datum/cooking_recipe/honeybun
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/dough
	)
	reagents = list(/datum/reagent/nutriment/honey = 5)
	result = /obj/item/reagent_containers/food/snacks/honeybun

/datum/cooking_recipe/flatbread
	appliance = OVEN | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	)
	result = /obj/item/reagent_containers/food/snacks/flatbread

/datum/cooking_recipe/poppypretzel
	appliance = OVEN
	reagent_mix = RECIPE_REAGENT_REPLACE
	fruit = list("poppy" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/dough)
	result = /obj/item/reagent_containers/food/snacks/poppypretzel
	result_quantity = 2

/datum/cooking_recipe/bagel
	appliance = OVEN
	reagent_mix = RECIPE_REAGENT_REPLACE
	fruit = list("poppy" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/bagel

/datum/cooking_recipe/cracker
	appliance = OVEN
	reagents = list(/datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/cracker

/datum/cooking_recipe/stuffing
	appliance = OVEN | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/bread
	)
	result = /obj/item/reagent_containers/food/snacks/stuffing

/datum/cooking_recipe/stuffing_alt
	appliance = OVEN | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/stuffing

/datum/cooking_recipe/angry_bread
	appliance = OVEN
	fruit = list("carrot" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/flatbread,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/angry_bread

/datum/cooking_recipe/angry_bread/make_food(obj/container) // removing some reagents instead of using RECIPE_REAGENT_REPLACE so anything that's in the original meat you use is still in the final dish (namely whether or not the meat you use has polytrinic acid).
	. = ..()
	var/list/results = .
	for(var/thing in results)
		var/obj/item/xmg = thing
		xmg.reagents.del_reagent(/datum/reagent/drink/carrotjuice)
		xmg.reagents.del_reagent(/datum/reagent/nutriment/protein/cheese)

//================================
// Toasts and Toasted Sandwiches
//================================

/datum/cooking_recipe/toast // Needs to be here otherwise it fucking kills itself
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/triglyceride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/toast

/datum/cooking_recipe/twobread
	appliance = SKILLET | MIX
	reagents = list(/datum/reagent/ethanol/wine = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/twobread

/datum/cooking_recipe/slimetoast_alt
	appliance = MIX
	reagents = list(/datum/reagent/slime_jelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/toast
	)
	result = /obj/item/reagent_containers/food/snacks/jelliedtoast/slime

/datum/cooking_recipe/jelliedtoast_alt
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/toast
	)
	result = /obj/item/reagent_containers/food/snacks/jelliedtoast/cherry

/datum/cooking_recipe/pbtoast_alt
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/peanutbutter = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/toast
	)
	result = /obj/item/reagent_containers/food/snacks/pbtoast

/datum/cooking_recipe/cream_cheese_toast
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/protein/cream_cheese = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/toast
	)
	result = /obj/item/reagent_containers/food/snacks/cream_cheese_toast

/datum/cooking_recipe/cream_cheese_bagel
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/protein/cream_cheese = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/bagel
	)
	result = /obj/item/reagent_containers/food/snacks/bagel/cream_cheese

/datum/cooking_recipe/smoked_salmon_bagel
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/protein/cream_cheese = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/bagel,
		/obj/item/reagent_containers/food/snacks/fish/fishfillet
	)
	result = /obj/item/reagent_containers/food/snacks/bagel/smoked_salmon

/datum/cooking_recipe/salmon_bagel_alt
	appliance = MIX
	items = list(
		/obj/item/reagent_containers/food/snacks/bagel/cream_cheese,
		/obj/item/reagent_containers/food/snacks/fish/fishfillet
	)
	result = /obj/item/reagent_containers/food/snacks/bagel/smoked_salmon

/datum/cooking_recipe/ntella_bread
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/choconutspread = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/ntella_bread

/datum/cooking_recipe/slimetoast
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/slime_jelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/jelliedtoast/slime

/datum/cooking_recipe/jelliedtoast
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/jelliedtoast/cherry

/datum/cooking_recipe/pbtoast
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/nutriment/peanutbutter = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/pbtoast

/datum/cooking_recipe/egginthebasket
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/egginthebasket

/datum/cooking_recipe/garlicbread
	appliance = SKILLET | OVEN
	reagents = list(/datum/reagent/nutriment/garlicsauce = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spreads/butter,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	reagent_mix = RECIPE_REAGENT_REPLACE // Yeah that butter though
	result = /obj/item/reagent_containers/food/snacks/garlicbread

/datum/cooking_recipe/honeytoast
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/nutriment/honey = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/honeytoast

/datum/cooking_recipe/fairy_bread
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/sprinkles = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/fairy_bread

/datum/cooking_recipe/cheese_cracker
	items = list(
		/obj/item/reagent_containers/food/snacks/spreads,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagents = list(/datum/reagent/spacespice = 1)
	result = /obj/item/reagent_containers/food/snacks/cheese_cracker
	result_quantity = 4

/datum/cooking_recipe/sandwich
	items = list(
		/obj/item/reagent_containers/food/snacks/meatsteak,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sandwich

/datum/cooking_recipe/toastedsandwich
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/sandwich
	)
	result = /obj/item/reagent_containers/food/snacks/toastedsandwich

/datum/cooking_recipe/grilledcheese
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/grilledcheese

/datum/cooking_recipe/grilled_mac_and_cheese_sandwich
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/macandcheese
	)
	result = /obj/item/reagent_containers/food/snacks/grilled_mac_and_cheese

/datum/cooking_recipe/grilled_triple_cheese_crunch_sandwich
	appliance = SKILLET | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/nakarka_wedge,
		/obj/item/reagent_containers/food/snacks/cheesiehonkers
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/grilled_triple_cheese_crunch_sandwich

/datum/cooking_recipe/crab_leg_grilled_cheese_sandwich
	appliance = SKILLET
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/crabmeat
	)
	result = /obj/item/reagent_containers/food/snacks/crab_leg_grilled_cheese_sandwich

/datum/cooking_recipe/reubensandwich
	reagents = list(/datum/reagent/nutriment/mayonnaise = 5, /datum/reagent/nutriment/ketchup = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/toast,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/sauerkraut,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/toast
	)
	reagent_mix = RECIPE_REAGENT_MIN
	result = /obj/item/reagent_containers/food/snacks/reubensandwich

/datum/cooking_recipe/slimesandwich
	reagents = list(/datum/reagent/slime_jelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/jellysandwich/slime

/datum/cooking_recipe/cherrysandwich
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/jellysandwich/cherry

/datum/cooking_recipe/pbjsandwich
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5, /datum/reagent/nutriment/peanutbutter = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/pbjsandwich

/datum/cooking_recipe/blt
	fruit = list("tomato" = 1, "cabbage" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/bacon,
		/obj/item/reagent_containers/food/snacks/bacon
	)
	result = /obj/item/reagent_containers/food/snacks/blt

/datum/cooking_recipe/pita
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	)
	reagents = list(/datum/reagent/sugar = 5 , /datum/reagent/water = 5)
	result = /obj/item/reagent_containers/food/snacks/pita

/datum/cooking_recipe/falafel
	items = list(
	/obj/item/reagent_containers/food/snacks/falafelballs,
	/obj/item/reagent_containers/food/snacks/dip/hummus,
	/obj/item/reagent_containers/food/snacks/pita
	)
	fruit = list("tomato" = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/falafel

/datum/cooking_recipe/sabich
	appliance = FRYER
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	/obj/item/reagent_containers/food/snacks/dip/hummus,
	/obj/item/reagent_containers/food/snacks/boiledegg
	)
	fruit = list("eggplant" = 1)
	result = /obj/item/reagent_containers/food/snacks/pita/sabich
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/tunapita
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	/obj/item/reagent_containers/food/snacks/salad/tunasalad
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/tuna

/datum/cooking_recipe/chocolatepita
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	)
	reagents = list(/datum/reagent/nutriment/choconutspread = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/chocolate

/datum/cooking_recipe/hummuspita
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	/obj/item/reagent_containers/food/snacks/dip/hummus
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/hummus

/datum/cooking_recipe/falafel_alt
	items = list(
	/obj/item/reagent_containers/food/snacks/falafelballs,
	/obj/item/reagent_containers/food/snacks/pita/hummus
	)
	fruit = list("tomato" = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/falafel

/datum/cooking_recipe/peanut_butter_pita
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	)
	reagents = list(/datum/reagent/nutriment/peanutbutter = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/peanut_butter

/datum/cooking_recipe/omelette_pita //this recipe might get changed in the future
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	/obj/item/reagent_containers/food/snacks/omelette
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pita/omelette

/datum/cooking_recipe/schnitzel_pita
	items = list(
	/obj/item/reagent_containers/food/snacks/pita,
	/obj/item/reagent_containers/food/snacks/schnitzel
	)
	result = /obj/item/reagent_containers/food/snacks/pita/schnitzel

/datum/cooking_recipe/frenchtoast
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/honey = 5, /datum/reagent/drink/milk = 5, /datum/reagent/nutriment/protein/egg = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread
	)
	result = /obj/item/reagent_containers/food/snacks/french_toast
	reagent_mix = RECIPE_REAGENT_REPLACE
