// Ported from Aurora.3

/datum/cooking_recipe/mashedpotato
	appliance = POT | SAUCEPAN | MICROWAVE
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	fruit = list("potato" = 1)
	result = /obj/item/reagent_containers/food/snacks/mashedpotato

/datum/cooking_recipe/sauerkraut
	appliance = MIX
	fruit = list("cabbage" = 1)
	reagents = list(/datum/reagent/enzyme = 5)
	result = /obj/item/reagent_containers/food/snacks/sauerkraut
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/whitechocolate
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/vanilla = 2, /datum/reagent/drink/milk = 2, /datum/reagent/sugar = 2)
	result = /obj/item/reagent_containers/food/snacks/whitechocolate
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/whitechocolate/soy
	reagents = list(/datum/reagent/nutriment/vanilla = 2, /datum/reagent/drink/milk/soymilk = 2, /datum/reagent/sugar = 2)

/datum/cooking_recipe/plaincrepe
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/coating/batter = 5)
	result = /obj/item/reagent_containers/food/snacks/plaincrepe
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/dough //A vegan alternative to the eggs and flour method
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/flour = 10, /datum/reagent/water = 5)
	result = /obj/item/reagent_containers/food/snacks/dough
	reagent_mix = RECIPE_REAGENT_REPLACE
