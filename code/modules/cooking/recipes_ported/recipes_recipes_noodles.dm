// Ported from Aurora.3

/datum/cooking_recipe/boiledspaghetti
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti
	)
	result = /obj/item/reagent_containers/food/snacks/boiledspaghetti

/datum/cooking_recipe/pastatomato
	appliance = SAUCEPAN | POT
	fruit = list("tomato" = 2)
	reagents = list(/datum/reagent/water = 5)
	items = list(/obj/item/reagent_containers/food/snacks/spaghetti)
	result = /obj/item/reagent_containers/food/snacks/pastatomato

/datum/cooking_recipe/pastatomatoboiled
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("tomato" = 2)
	items = list(/obj/item/reagent_containers/food/snacks/boiledspaghetti)
	result = /obj/item/reagent_containers/food/snacks/pastatomato

/datum/cooking_recipe/meatballspaghetti
	appliance = SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball
	)
	result = /obj/item/reagent_containers/food/snacks/meatballspaghetti

/datum/cooking_recipe/meatballspaghettiboiled
	appliance = SAUCEPAN | POT | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball
	)
	result = /obj/item/reagent_containers/food/snacks/meatballspaghetti

/datum/cooking_recipe/spesslaw
	appliance = SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball
	)
	result = /obj/item/reagent_containers/food/snacks/spesslaw

/datum/cooking_recipe/spesslawboiled
	appliance = SAUCEPAN | POT | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball
	)
	result = /obj/item/reagent_containers/food/snacks/spesslaw

/datum/cooking_recipe/lomein
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/soysauce = 5)
	fruit = list("carrot" = 1, "cabbage" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/lomein

/datum/cooking_recipe/macandcheese
	appliance = SAUCEPAN | POT
	reagents = list (/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/macandcheese

/datum/cooking_recipe/macandcheeseboiled
	appliance = SAUCEPAN | POT | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/macandcheese

/datum/cooking_recipe/macandcheesebacon
	appliance = SAUCEPAN | POT
	reagents = list (/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/bacon
	)
	result = /obj/item/reagent_containers/food/snacks/macandcheese/bacon

/datum/cooking_recipe/macandcheesebaconboiled
	appliance = SAUCEPAN | POT | MICROWAVE
	items = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/bacon
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/macandcheese/bacon

/datum/cooking_recipe/spaghettibolognese
	appliance = SAUCEPAN | POT
	fruit = list("garlic" = 1, "onion" = 1, "tomato" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/protein = 6)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/spaghettibolognese

/datum/cooking_recipe/raviolicheese
	appliance = SAUCEPAN | POT
	fruit = list("tomato" = 1)
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/ravioli/cheese

/datum/cooking_recipe/raviolimeat
	appliance = SAUCEPAN | POT
	fruit = list("tomato" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/protein = 6)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/ravioli/meat

/datum/cooking_recipe/ravioli_nakarka
	appliance = SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 5, /datum/reagent/drink/milk/cream = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/nakarka_wedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/ravioli/nakarka

/datum/cooking_recipe/fettuccine_alfredo
	appliance = SAUCEPAN | POT
	fruit = list("garlic" = 1)
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti,
		/obj/item/reagent_containers/food/snacks/spreads/butter,
		/obj/item/reagent_containers/food/snacks/cheesewedge
		)
	result = /obj/item/reagent_containers/food/snacks/fettuccine_alfredo
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/fettuccine_alfredoboiled
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("garlic" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/boiledspaghetti,
		/obj/item/reagent_containers/food/snacks/spreads/butter,
		/obj/item/reagent_containers/food/snacks/cheesewedge
		)
	result = /obj/item/reagent_containers/food/snacks/fettuccine_alfredo
	reagent_mix = RECIPE_REAGENT_REPLACE
