// Ported from Aurora.3

/datum/cooking_recipe/fries
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/rawsticks
	)
	result = /obj/item/reagent_containers/food/snacks/fries

/datum/cooking_recipe/cheesyfries
	appliance = SKILLET | MIX | MICROWAVE // You can reheat it or mix it cold, like some sort of monster.
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/cheesyfries

/datum/cooking_recipe/chilicheesefries
	appliance = SKILLET | SAUCEPAN | MIX | MICROWAVE // you can reheat it if you'd like
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/hotchili
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/chilicheesefries

/datum/cooking_recipe/jpoppers
	appliance = FRYER
	fruit = list("chili" = 1)
	coating = /datum/reagent/nutriment/coating/batter
	result = /obj/item/reagent_containers/food/snacks/jalapeno_poppers

/datum/cooking_recipe/risottoballs
	appliance = FRYER
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/risotto)
	coating = /datum/reagent/nutriment/coating/batter
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/risottoballs

/datum/cooking_recipe/friedmushroom
	appliance = FRYER
	fruit = list("plumphelmet" = 1)
	coating = /datum/reagent/nutriment/coating/beerbatter
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/friedmushroom

/datum/cooking_recipe/katsu
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken
	)
	result = /obj/item/reagent_containers/food/snacks/chickenkatsu
	coating = /datum/reagent/nutriment/coating/beerbatter

/datum/cooking_recipe/onionrings
	appliance = FRYER
	fruit = list("onion" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/onionrings

/datum/cooking_recipe/sweet_and_sour
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/bacon,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	reagents = list(/datum/reagent/nutriment/soysauce = 5, /datum/reagent/nutriment/coating/batter = 10)
	result = /obj/item/reagent_containers/food/snacks/sweet_and_sour

/datum/cooking_recipe/wingfangchu
	appliance = FRYER
	reagents = list(/datum/reagent/nutriment/soysauce = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/xenomeat
	)
	result = /obj/item/reagent_containers/food/snacks/wingfangchu

/datum/cooking_recipe/roefritters
	appliance = FRYER
	reagents = list(/datum/reagent/nutriment/coating/batter = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish/roe
	)
	result = /obj/item/reagent_containers/food/snacks/roefritters

/datum/cooking_recipe/fries_olympia_cheesy
	appliance = FRYER
	reagents = list(/datum/reagent/spacespice = 3)
	fruit = list("potato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //So we don't end up with a ton of potato juice
	result = /obj/item/reagent_containers/food/snacks/fries_olympia_with_cheese

/datum/cooking_recipe/fries_olympia_no_cheese
	appliance = FRYER
	reagents = list(/datum/reagent/spacespice = 3)
	fruit = list("potato" = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE //So we don't end up with a ton of potato juice
	result = /obj/item/reagent_containers/food/snacks/fries_olympia

/datum/cooking_recipe/fried_pickles
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/sliced_pickle
	)
	result = /obj/item/reagent_containers/food/snacks/fried_pickles

/datum/cooking_recipe/poutine
	appliance = MIX
	reagents = list(/datum/reagent/condiment/gravy = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/poutine

//Fishy Recipes
//==================

/datum/cooking_recipe/fishandchips
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/fishandchips

/datum/cooking_recipe/fishandchips
	appliance = SKILLET
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/fishandchips

/datum/cooking_recipe/cubancarp
	appliance = FRYER
	fruit = list("chili" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/cubancarp

/datum/cooking_recipe/fishfingers
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/fish
	)
	coating = /datum/reagent/nutriment/coating/batter
	result = /obj/item/reagent_containers/food/snacks/fishfingers

/datum/cooking_recipe/psiren_chips
	appliance = FRYER
	reagents = list(/datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/psiren_leather
	)
	result = /obj/item/reagent_containers/food/snacks/bowl/psiren_chips

//Sweet Recipes.
//==================

/datum/cooking_recipe/jellydonut
	appliance = FRYER
	reagents = list(/datum/reagent/drink/juice/berry = 10, /datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/donut/jelly
	result_quantity = 2

/datum/cooking_recipe/jellydonut/slime
	reagents = list(/datum/reagent/slime_jelly = 10, /datum/reagent/sugar = 10)
	result = /obj/item/reagent_containers/food/snacks/donut/slimejelly

/datum/cooking_recipe/jellydonut/cherry
	reagents = list(/datum/reagent/nutriment/cherryjelly = 10, /datum/reagent/sugar = 10)
	result = /obj/item/reagent_containers/food/snacks/donut/cherryjelly

/datum/cooking_recipe/donut
	appliance = FRYER
	reagents = list(/datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/donut/normal
	result_quantity = 2

/datum/cooking_recipe/pisanggoreng
	appliance = FRYER
	fruit = list("banana" = 2)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/pisanggoreng
	coating = /datum/reagent/nutriment/coating/batter

/datum/cooking_recipe/funnelcake
	appliance = FRYER
	reagents = list(/datum/reagent/sugar = 5, /datum/reagent/nutriment/coating/batter = 10)
	result = /obj/item/reagent_containers/food/snacks/funnelcake

/datum/cooking_recipe/corn_dog
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/sausage
	)
	coating = /datum/reagent/nutriment/coating/batter
	result = /obj/item/reagent_containers/food/snacks/corn_dog

/datum/cooking_recipe/north60squid
	appliance = FRYER
	items = list(/obj/item/reagent_containers/food/snacks/squidmeat = 1,
		/obj/item/reagent_containers/food/snacks/fish/raw_shrimp = 1
	)
	reagents = list(/datum/reagent/drink/juice/lemon = 5 , /datum/reagent/drink/juice/apple = 5, /datum/reagent/nutriment/garlicsauce = 10)
	coating = /datum/reagent/nutriment/coating/beerbatter
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/north60squid

/datum/cooking_recipe/pop_shrimp
	appliance = FRYER
	reagents = list(/datum/reagent/spacespice = 2)
	coating = /datum/reagent/nutriment/coating/batter
	items = list(
		/obj/item/reagent_containers/food/snacks/fish/raw_shrimp,
		/obj/item/reagent_containers/food/snacks/fish/raw_shrimp
	)
	result = /obj/item/reagent_containers/food/snacks/bowl/pop_shrimp_bowl
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
