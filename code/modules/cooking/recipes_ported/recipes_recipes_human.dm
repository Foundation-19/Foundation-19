// Ported from Aurora.3

/datum/cooking_recipe/redcurry
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/drink/milk/cream = 5, /datum/reagent/spacespice = 2, /datum/reagent/nutriment/rice = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/redcurry

/datum/cooking_recipe/greencurry
	appliance = SKILLET | MICROWAVE
	reagents = list(/datum/reagent/drink/milk/cream = 5, /datum/reagent/spacespice = 2, /datum/reagent/nutriment/rice = 5)
	fruit = list("chili" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/greencurry

/datum/cooking_recipe/friedrice
	appliance = SKILLET | SAUCEPAN | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/rice = 10, /datum/reagent/nutriment/soysauce = 5)
	fruit = list("carrot" = 1, "cabbage" = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/friedrice

/datum/cooking_recipe/risotto
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/ethanol/wine = 5, /datum/reagent/nutriment/rice = 10, /datum/reagent/spacespice = 1)
	fruit = list("mushroom" = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE //Get that rice and wine outta here
	result = /obj/item/reagent_containers/food/snacks/risotto

/datum/cooking_recipe/boiledrice
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/rice = 10)
	result = /obj/item/reagent_containers/food/snacks/boiledrice

/datum/cooking_recipe/ricepudding
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/nutriment/rice = 10)
	result = /obj/item/reagent_containers/food/snacks/ricepudding

/datum/cooking_recipe/bibimbap
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("carrot" = 1, "cabbage" = 1, "mushroom" = 1)
	reagents = list(/datum/reagent/nutriment/rice = 5, /datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/bibimbap

/datum/cooking_recipe/stewedsoymeat
	appliance = SAUCEPAN | MICROWAVE
	fruit = list("carrot" = 1, "tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/soydope,
		/obj/item/reagent_containers/food/snacks/soydope
	)
	result = /obj/item/reagent_containers/food/snacks/stewedsoymeat

/datum/cooking_recipe/tofurkey
	appliance = OVEN
	items = list(
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/stuffing
	)
	result = /obj/item/reagent_containers/food/snacks/tofurkey

/datum/cooking_recipe/roast_chicken
	appliance = OVEN
	fruit = list("potato" = 2)
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken,
		/obj/item/reagent_containers/food/snacks/meat/chicken,
		/obj/item/reagent_containers/food/snacks/meat/chicken,
		/obj/item/reagent_containers/food/snacks/meat/chicken,
		/obj/item/reagent_containers/food/snacks/stuffing
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/sliceable/roast_chicken

/datum/cooking_recipe/meatbun
	appliance = SAUCEPAN | POT
	reagents = list(/datum/reagent/spacespice = 1, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/rawcutlet
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Water used up in cooking
	result = /obj/item/reagent_containers/food/snacks/meatbun

/datum/cooking_recipe/custardbun
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/spacespice = 1, /datum/reagent/water = 5, /datum/reagent/nutriment/protein/egg = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Water, egg used up in cooking
	result = /obj/item/reagent_containers/food/snacks/custardbun

/datum/cooking_recipe/chickenmomo
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/spacespice = 2, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/meat/chicken
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/chickenmomo

/datum/cooking_recipe/veggiemomo
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/spacespice = 2, /datum/reagent/water = 5)
	fruit = list("carrot" = 1, "cabbage" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Get that water outta here
	result = /obj/item/reagent_containers/food/snacks/veggiemomo

/datum/cooking_recipe/porkbowl
	appliance = SAUCEPAN | MICROWAVE
	reagents = list(/datum/reagent/water = 5, /datum/reagent/nutriment/rice = 10)
	reagent_mix = RECIPE_REAGENT_REPLACE
	items = list(
		/obj/item/reagent_containers/food/snacks/bacon
	)
	result = /obj/item/reagent_containers/food/snacks/porkbowl

/datum/cooking_recipe/crab_legs
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 10, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/crabmeat,
		/obj/item/reagent_containers/food/snacks/spreads
		)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/crab_legs

/datum/cooking_recipe/hash_browns
	appliance = GRILL | SKILLET
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/rawsticks
	)
	result = /obj/item/reagent_containers/food/snacks/hash_browns

/datum/cooking_recipe/alfajores
	appliance = OVEN
	reagents = list(/datum/reagent/sugar = 15, /datum/reagent/nutriment/flour = 10, /datum/reagent/drink/milk = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/spreads/butter
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/bowl/alfajores

/datum/cooking_recipe/biscuits_and_gravy
	appliance = SAUCEPAN
	reagents = list(/datum/reagent/condiment/gravy = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit,
		/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit,
		/obj/item/reagent_containers/food/snacks/sausage
	)
	result = /obj/item/reagent_containers/food/snacks/biscuits_and_gravy
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/mozzarella_sticks
	appliance = FRYER
	reagents = list(/datum/reagent/nutriment/flour = 5, /datum/reagent/nutriment/protein/egg = 3, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/bowl/mozzarella_sticks

/datum/cooking_recipe/mozzarella_sticks_alt
	appliance = FRYER
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	coating = /datum/reagent/nutriment/coating/batter
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/bowl/mozzarella_sticks

/datum/cooking_recipe/jambalaya
	appliance = SKILLET
	fruit = list("tomato" = 1)
	reagents = list(/datum/reagent/spacespice = 3, /datum/reagent/nutriment/rice = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken,
		/obj/item/reagent_containers/food/snacks/fish/raw_shrimp,
		/obj/item/reagent_containers/food/snacks/sausage
	)
	result = /obj/item/reagent_containers/food/snacks/jambalaya
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/churros
	appliance = FRYER
	reagents = list(/datum/reagent/nutriment/coating/batter = 5, /datum/reagent/sugar = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/chipplate/churros

// Konyang

/datum/cooking_recipe/sweet_chili_chicken
	appliance = SAUCEPAN | POT
	fruit = list("lime" = 1)
	reagents = list(/datum/reagent/nutriment/soysauce = 5,  /datum/reagent/nutriment/sweet_chili= 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken,
		/obj/item/reagent_containers/food/snacks/boiledrice,
	)
	result = /obj/item/reagent_containers/food/snacks/sweet_chili_chicken
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/eggrolls_vegetable
	appliance = FRYER
	fruit = list("cabbage" = 1, "carrot" = 1)
	reagents = list(/datum/reagent/nutriment/flour = 5,  /datum/reagent/nutriment/protein/egg = 3)
	result = /obj/item/reagent_containers/food/snacks/bowl/eggrolls_vegetable
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/eggrolls_vegetable_vegan
	appliance = FRYER
	fruit = list("cabbage" = 1, "carrot" = 1)
	reagents = list(/datum/reagent/nutriment/flour = 5,  /datum/reagent/water = 5)
	result = /obj/item/reagent_containers/food/snacks/bowl/eggrolls_vegetable
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/eggrolls_meat
	appliance = FRYER
	fruit = list("cabbage" = 1)
	reagents = list(/datum/reagent/nutriment/flour = 5,  /datum/reagent/nutriment/protein/egg = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/cutlet,
	)
	result = /obj/item/reagent_containers/food/snacks/bowl/eggrolls_meat
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/eggrolls_meat_alt
	appliance = FRYER
	fruit = list("cabbage" = 1)
	reagents = list(/datum/reagent/nutriment/flour = 5, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/cutlet,
	)
	result = /obj/item/reagent_containers/food/snacks/bowl/eggrolls_meat
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

/datum/cooking_recipe/takoyaki //If Ginger ever gets added to the game please add it as an ingredient here
	appliance = SKILLET | GRILL
	reagents = list(/datum/reagent/nutriment/coating/batter = 5, /datum/reagent/nutriment/mayonnaise = 5, /datum/reagent/spacespice = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/squidmeat
	)
	result = /obj/item/reagent_containers/food/snacks/takoyaki
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product

// Mictlani

/datum/cooking_recipe/elotes
	appliance = OVEN | GRILL
	reagents = list(/datum/reagent/nutriment/mayonnaise = 5, /datum/reagent/spacespice = 2)
	fruit = list("corn" = 2, "lime" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/elotes

// Dominia

/datum/cooking_recipe/moroz_flatbread
	appliance = OVEN
	fruit = list ("tomato" = 1)
	reagents = list(/datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	)
	result = /obj/item/reagent_containers/food/snacks/moroz_flatbread

/datum/cooking_recipe/brudet
	appliance = SAUCEPAN | POT
	fruit = list ("tomato" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/fish)
	result = /obj/item/reagent_containers/food/snacks/soup/brudet

/datum/cooking_recipe/imperial_pot
	appliance = POT
	fruit = list("potato" = 2, "lemon" = 2, "garlic" = 1, "onion" = 1)
	reagents = list(/datum/reagent/water = 15, /datum/reagent/nutriment/rice = 30)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish,
		/obj/item/reagent_containers/food/snacks/fish,
		/obj/item/reagent_containers/food/snacks/fish/mollusc,
		/obj/item/reagent_containers/food/snacks/fish/mollusc
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/imperial_pot

/datum/cooking_recipe/jadrica
	appliance = OVEN
	fruit = list("carrot" = 2, "garlic" = 1)
	reagents = list(/datum/reagent/enzyme = 5, /datum/reagent/ethanol/wine = 5, /datum/reagent/spacespice = 1, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/bacon,
		/obj/item/reagent_containers/food/snacks/bacon
	)
	result = /obj/item/reagent_containers/food/snacks/jadrica
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/imperial_scallops
	appliance = SAUCEPAN | POT
	fruit = list("lemon" = 1, "garlic" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/sodiumchloride = 2, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish/mollusc,
		/obj/item/reagent_containers/food/snacks/fish/mollusc,
		/obj/item/reagent_containers/food/snacks/spreads/butter
	)
	result = /obj/item/reagent_containers/food/snacks/imperial_scallops
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace

/datum/cooking_recipe/voidsman_stew
	appliance = SKILLET
	fruit = list("onion" = 1, "garlic" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/spacespice = 2, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/voidsman_stew
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace

/datum/cooking_recipe/carian_strogonoff
	appliance = SKILLET
	fruit = list("mushroom" = 2, "onion" = 1, "garlic" = 1)
	reagents = list(/datum/reagent/drink/milk/cream = 10)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace
	result = /obj/item/reagent_containers/food/snacks/carian_stroganoff

// New Hai Phong

/datum/cooking_recipe/chetroinuoc
	appliance = SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/vanilla = 5, /datum/reagent/nutriment/rice = 10)
	fruit = list("soybeans" = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/chetroinuoc

// Europan Food

/datum/cooking_recipe/deepdive
	fruit = list ("seaweed" = 1)
	reagents = list(/datum/reagent/nutriment/protein/cream_cheese = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/deepdive

// Biesel

/datum/cooking_recipe/bluemoon
	appliance = SAUCEPAN
	fruit = list ("blue raspberry" = 1)
	reagents = list(/datum/reagent/drink/milk/cream = 5)
	items = list(/obj/item/reagent_containers/food/snacks/whitechocolate)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/bluemoon

//Eridani

/datum/cooking_recipe/puffpuffs
	appliance = SKILLET
	reagents = list(/datum/reagent/nutriment/flour = 10, /datum/reagent/water = 5, /datum/reagent/spacespice = 2, /datum/reagent/sodiumchloride = 1)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/bowl/puffpuffs

/datum/cooking_recipe/fufu
	appliance = SAUCEPAN | POT
	fruit = list("banana" = 2)
	reagents = list(/datum/reagent/water = 5)
	result = /obj/item/reagent_containers/food/snacks/bowl/fufus
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/dodo_ikire
	appliance = SKILLET | SAUCEPAN
	fruit = list("banana" = 2, "chili" = 1)
	reagents = list(/datum/reagent/sodiumchloride = 1)
	result = /obj/item/reagent_containers/food/snacks/dodo_ikire
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/crimson_lime
	appliance = SAUCEPAN
	fruit = list("lime" = 1, "chili" = 1)
	reagents = list(/datum/reagent/nutriment/coco = 5, /datum/reagent/drink/milk = 5)
	result = /obj/item/reagent_containers/food/snacks/crimson_lime
	reagent_mix = RECIPE_REAGENT_REPLACE

//Silversun

/datum/cooking_recipe/clams_casino
	appliance = SKILLET
	fruit = list ("bellpepper" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish/mollusc,
		/obj/item/reagent_containers/food/snacks/fish/mollusc,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/bacon
	)
	result = /obj/item/reagent_containers/food/snacks/bowl/clams_casino
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace

/datum/cooking_recipe/lady_lulaine
	appliance = MIX
	fruit = list ("blueberries" = 1 , "berries" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/muffin,
		/obj/item/reagent_containers/food/snacks/muffin
	)
	reagents = list(/datum/reagent/nutriment/protein/egg = 6, /datum/reagent/drink/ice = 5, /datum/reagent/drink/milk/cream = 5, /datum/reagent/sugar = 10)
	result = /obj/item/reagent_containers/food/snacks/sliceable/lady_lulaine
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace

/datum/cooking_recipe/pazillo
	appliance = OVEN
	fruit = list ("tomato" = 1 , "chickpeas" = 1, "onion" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	)
	result = /obj/item/reagent_containers/food/snacks/pazillo
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace so it's not full of juice

//Luna

/datum/cooking_recipe/traumwurst
	appliance = SKILLET | SAUCEPAN
	reagents = list(/datum/reagent/drink/milk/cream = 5)
	fruit = list("eggplant" = 1, "plumphelmet" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sausage,
		/obj/item/reagent_containers/food/snacks/sausage
		)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify and replace
	result = /obj/item/reagent_containers/food/snacks/traumwurst

// Xanu Prime

/datum/cooking_recipe/steakxanu
	appliance = SKILLET
	reagents = list(/datum/reagent/blackpepper = 2, /datum/reagent/spacespice = 2, /datum/reagent/drink/milk/cream = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat
	)
	result = /obj/item/reagent_containers/food/snacks/steakxanu
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/bunkerbuster
	appliance = MIX
	reagents = list(/datum/reagent/spacespice = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/friedegg/overeasy,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/flatbread
	)
	result = /obj/item/reagent_containers/food/snacks/bunkerbuster
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/crozets
	appliance = SAUCEPAN | POT
	reagents = list(/datum/reagent/blackpepper = 2, /datum/reagent/spacespice = 2)
	fruit = list("tomato" = 1, "chili" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/spaghetti,
		/obj/item/reagent_containers/food/snacks/spreads/lard,
		/obj/item/reagent_containers/food/snacks/fish/fishfillet
	)
	result = /obj/item/reagent_containers/food/snacks/crozets
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/seafoodplatter
	appliance = MIX
	reagents = list(/datum/reagent/blackpepper = 2, /datum/reagent/spacespice = 2, /datum/reagent/ethanol/beer = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish/fishfillet,
			/obj/item/reagent_containers/food/snacks/fish/mollusc,
		/obj/item/reagent_containers/food/snacks/crabmeat

	)
	result = /obj/item/reagent_containers/food/snacks/seafoodplatter
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/xanuvindaloo
	appliance = SAUCEPAN | POT
	fruit = list("tomato" = 1, "chili" = 1)
	reagents = list(/datum/reagent/blackpepper = 2, /datum/reagent/spacespice = 2, /datum/reagent/drink/milk/cream = 5, /datum/reagent/nutriment/vanilla = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken
	)
	result = /obj/item/reagent_containers/food/snacks/xanuvindaloo
	reagent_mix = RECIPE_REAGENT_REPLACE

// Himeo

/datum/cooking_recipe/minerpie
	appliance = SKILLET
	reagents = list(/datum/reagent/blackpepper = 2, /datum/reagent/spacespice = 2, /datum/reagent/drink/milk/cream = 5)
	fruit = list("onion" = 1, "plumphelmet" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/minerpie
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/hakhmaparm
	appliance = SKILLET
	fruit = list("tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/hakhma,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/bun,
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/hakhmaparm

/datum/cooking_recipe/steelworkersandwich
	appliance = SKILLET
	fruit = list("cabbage" = 1, "tomato" = 1)
	reagents = list(/datum/reagent/blackpepper = 2, /datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/meatsteak,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/fries
	)
	result = /obj/item/reagent_containers/food/snacks/steelworkersandwich
	reagent_mix = RECIPE_REAGENT_REPLACE

//Gadpathur

/datum/cooking_recipe/paneer_gadpathur
	appliance = SAUCEPAN | POT
	result = /obj/item/reagent_containers/food/snacks/paneer_gadpathur
	fruit = list ("tomato" = 1, "chili" = 1)
	reagents = list(/datum/reagent/drink/milk/cream = 5, /datum/reagent/nutriment/rice = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/paneer_gadpathur

//Galatea

/datum/cooking_recipe/baked_golden_apple
	appliance = OVEN
	fruit = list("goldapple" = 1)
	reagents = list(/datum/reagent/sugar = 5, /datum/reagent/drink/milk/cream = 5, /datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/no_raisin
	)
	result = /obj/item/reagent_containers/food/snacks/baked_golden_apple
	reagent_mix = RECIPE_REAGENT_REPLACE

/datum/cooking_recipe/fire_loaf
	appliance = OVEN
	fruit = list ("onion" = 1, "chili" = 3)
	reagents = list(/datum/reagent/medicine/kelotane = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/fire_loaf

//Sankt Frederick

/datum/cooking_recipe/bierock
	appliance = OVEN
	fruit = list ("cabbage" = 1, "onion" = 1)
	reagents = list(/datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/dough
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/bierock

/datum/cooking_recipe/belinas
	appliance = MIX
	reagents = list(/datum/reagent/nutriment/protein/cream_cheese = 15)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish,
		/obj/item/reagent_containers/food/snacks/fish,
		/obj/item/reagent_containers/food/snacks/pancakes
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/bowl/belinas

//Venus

/datum/cooking_recipe/elata
	appliance = MIX
	reagents = list(/datum/reagent/drink/juice/berry = 5, /datum/reagent/drink/ice = 5, /datum/reagent/drink/milk/cream = 5, /datum/reagent/nutriment/vanilla = 5, /datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/whitechocolate
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/elata

/datum/cooking_recipe/filet_cabaret
	appliance = SKILLET
	fruit = list ("garlic" = 1)
	reagents = list(/datum/reagent/ethanol/wine/assunzione = 5, /datum/reagent/drink/milk/cream = 5, /datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/rawcutlet,
		/obj/item/reagent_containers/food/snacks/spreads/butter
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/filet_cabaret

/datum/cooking_recipe/embassy_strips
	appliance = SKILLET
	fruit = list ("lemon" = 1, "soybeans" = 1, "dyn leaf" = 1)
	reagents = list(/datum/reagent/enzyme = 5, /datum/reagent/nutriment/mayonnaise = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/embassy_strips

/datum/cooking_recipe/blitz_shake
	appliance = MIX
	reagents = list(/datum/reagent/drink/shake_strawberry = 30, /datum/reagent/nutriment/sprinkles = 3, /datum/reagent/drink/milk/cream = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/candy,
		/obj/item/reagent_containers/food/snacks/donut
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/blitz_shake


	//Assunzione

/datum/cooking_recipe/stafylia_gyro
	appliance = MIX
	fruit = list ("grapes" = 1, "cabbage" = 1, "tomato" = 1)
	reagents = list(/datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/pita
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/stafylia_gyro
