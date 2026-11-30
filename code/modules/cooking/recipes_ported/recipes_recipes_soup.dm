// Ported from Aurora.3

/datum/cooking_recipe/meatballsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("carrot" = 1, "potato" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/meatball)
	result = /obj/item/reagent_containers/food/snacks/soup/meatball

/datum/cooking_recipe/bloodsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/blood = 30)
	result = /obj/item/reagent_containers/food/snacks/soup/blood

/datum/cooking_recipe/slimesoup
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 10, /datum/reagent/slime_jelly = 5)
	items = list()
	result = /obj/item/reagent_containers/food/snacks/soup/slime

/datum/cooking_recipe/vegetablesoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("carrot" = 1, "potato" = 1, "corn" = 1, "eggplant" = 1)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/soup/vegetable

/datum/cooking_recipe/nettlesoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("nettle" = 1, "potato" = 1, )
	reagents = list(/datum/reagent/water = 10, /datum/reagent/nutriment/protein/egg = 3)
	result = /obj/item/reagent_containers/food/snacks/soup/nettle

/datum/cooking_recipe/mysterysoup
	appliance = POT | MICROWAVE
	reagents = list(/datum/reagent/water = 10, /datum/reagent/nutriment/protein/egg = 3)
	items = list(
		/obj/item/reagent_containers/food/snacks/badrecipe,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/soup/mystery

/datum/cooking_recipe/wishsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	reagents = list(/datum/reagent/water = 20)
	result= /obj/item/reagent_containers/food/snacks/soup/wish

/datum/cooking_recipe/onionsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("onion" = 1)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/soup/onion

/datum/cooking_recipe/tomatosoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("tomato" = 2)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/soup/tomato

/datum/cooking_recipe/spiralsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("bluespacetomato" = 1, "icechili" = 1 )
	reagents = list(/datum/reagent/water = 10, /datum/reagent/drink/milk/cream = 5)
	result = /obj/item/reagent_containers/food/snacks/soup/spiralsoup

/datum/cooking_recipe/misosoup
	appliance = POT | MICROWAVE
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/soydope,
		/obj/item/reagent_containers/food/snacks/soydope,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu
	)
	result = /obj/item/reagent_containers/food/snacks/soup/miso

/datum/cooking_recipe/mushroomsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("mushroom" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/drink/milk = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/soup/mushroom

/datum/cooking_recipe/beetsoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("whitebeet" = 1, "cabbage" = 1)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/soup/beet

/datum/cooking_recipe/krakensoup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("pumpkin" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/squidmeat)
	reagents = list(/datum/reagent/water = 10, /datum/reagent/spacespice = 2)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/soup/krakensoup

/datum/cooking_recipe/pumpkin_soup
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("pumpkin" = 1)
	reagents = list(/datum/reagent/water = 5, /datum/reagent/drink/milk/cream = 5)
	reagent_mix = RECIPE_REAGENT_REPLACE
	result = /obj/item/reagent_containers/food/snacks/soup/pumpkin

// Stews

/datum/cooking_recipe/stew
	appliance = POT
	fruit = list("potato" = 1, "tomato" = 1, "carrot" = 1, "eggplant" = 1, "mushroom" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/stew

/datum/cooking_recipe/bearstew
	appliance = POT
	fruit = list("potato" = 1, "tomato" = 1, "carrot" = 1, "eggplant" = 1, "mushroom" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/bearmeat)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/stew/bear

/datum/cooking_recipe/psiren_surprise
	appliance = POT
	fruit = list("onion" = 1, "tomato" = 1, "garlic" = 1)
	reagents = list(/datum/reagent/water = 10, /datum/reagent/spacespice = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/psiren_body_meat,
		/obj/item/reagent_containers/food/snacks/psiren_tentacle_meat
	)
	result = /obj/item/reagent_containers/food/snacks/stew/psiren_surprise

// Chili

/datum/cooking_recipe/bearchili
	appliance = SAUCEPAN | POT
	fruit = list("chili" = 1, "tomato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/bearmeat)
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
	result = /obj/item/reagent_containers/food/snacks/bearchili

/datum/cooking_recipe/hotchili
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("chili" = 1, "tomato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/hotchili

/datum/cooking_recipe/coldchili
	appliance = SAUCEPAN | POT | MICROWAVE
	fruit = list("icechili" = 1, "tomato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/coldchili

//oatmeal and porridges

/datum/cooking_recipe/oatmeal
	appliance = SAUCEPAN | POT
	fruit = list("wheat" = 2)
	reagents = list(/datum/reagent/water = 10, /datum/reagent/drink/milk = 10)
	result = /obj/item/reagent_containers/food/snacks/oatmeal
	reagent_mix = RECIPE_REAGENT_REPLACE //Simplify end product
