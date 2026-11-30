// F19 legacy stove recipes converted to /datum/cooking_recipe
// (originally code/modules/food/recipes_stove.dm - cooked on the old stove)

/datum/cooking_recipe/f19_stove_friedegg
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/friedegg

/datum/cooking_recipe/f19_stove_friedegg2
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/egg,
	)
	result = /obj/item/reagent_containers/food/snacks/friedegg

/datum/cooking_recipe/f19_stove_boiledegg
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/boiledegg

/datum/cooking_recipe/f19_stove_dionaroast
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("apple" = 1)
	reagents = list(/datum/reagent/acid/polytrinic = 5) //It dissolves the carapace. Still poisonous, though.
	items = list(/obj/item/holder/diona)
	result = /obj/item/reagent_containers/food/snacks/dionaroast

/datum/cooking_recipe/f19_stove_classichotdog
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/holder/corgi
	)
	result = /obj/item/reagent_containers/food/snacks/classichotdog

/datum/cooking_recipe/f19_stove_jellydonut
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/drink/juice/berry = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/donut/jelly

/datum/cooking_recipe/f19_stove_jellydonut/slime
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/slime_jelly = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/donut/slimejelly

/datum/cooking_recipe/f19_stove_jellydonut/cherry
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/donut/cherryjelly

/datum/cooking_recipe/f19_stove_donut
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/donut/normal

/datum/cooking_recipe/f19_stove_meatburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	result = /obj/item/reagent_containers/food/snacks/meatburger

/datum/cooking_recipe/f19_stove_brainburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/organ/internal/brain
	)
	result = /obj/item/reagent_containers/food/snacks/brainburger

/datum/cooking_recipe/f19_stove_roburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/robot_parts/head
	)
	result = /obj/item/reagent_containers/food/snacks/roburger

/datum/cooking_recipe/f19_stove_xenoburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/xenomeat
	)
	result = /obj/item/reagent_containers/food/snacks/xenoburger

/datum/cooking_recipe/f19_stove_fishburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/fishburger

/datum/cooking_recipe/f19_stove_tofuburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/tofu
	)
	result = /obj/item/reagent_containers/food/snacks/tofuburger

/datum/cooking_recipe/f19_stove_ghostburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/ectoplasm //where do you even find this stuff
	)
	result = /obj/item/reagent_containers/food/snacks/ghostburger

/datum/cooking_recipe/f19_stove_clownburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/clothing/mask/gas/clown_hat
	)
	result = /obj/item/reagent_containers/food/snacks/clownburger

/datum/cooking_recipe/f19_stove_mimeburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/clothing/head/beret
	)
	result = /obj/item/reagent_containers/food/snacks/mimeburger

/datum/cooking_recipe/f19_stove_bunbun
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/bun
	)
	result = /obj/item/reagent_containers/food/snacks/bunbun

/datum/cooking_recipe/f19_stove_hotdog
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/bun,
		/obj/item/reagent_containers/food/snacks/sausage
	)
	result = /obj/item/reagent_containers/food/snacks/hotdog

/datum/cooking_recipe/f19_stove_waffles
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter/cakebatter = 20)
	result = /obj/item/reagent_containers/food/snacks/waffles

/datum/cooking_recipe/f19_stove_pancakesblu
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter = 20)
	fruit = list("blueberries" = 2)
	result = /obj/item/reagent_containers/food/snacks/pancakesblu

/datum/cooking_recipe/f19_stove_pancakes
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter = 20)
	result = /obj/item/reagent_containers/food/snacks/pancakes

/datum/cooking_recipe/f19_stove_donkpocket
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/meatball
	)
	result = /obj/item/reagent_containers/food/snacks/donkpocket //SPECIAL

/datum/cooking_recipe/f19_stove_donkpocket/proc/warm_up(obj/item/reagent_containers/food/snacks/donkpocket/being_cooked)
	appliance = SKILLET | SAUCEPAN | POT
	being_cooked.heat()

/datum/cooking_recipe/f19_stove_donkpocket/make_food(obj/container as obj)
	appliance = SKILLET | SAUCEPAN | POT
	var/obj/item/reagent_containers/food/snacks/donkpocket/being_cooked = ..(container)
	warm_up(being_cooked)
	return being_cooked

/datum/cooking_recipe/f19_stove_donkpocket2
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/rawmeatball
	)
	result = /obj/item/reagent_containers/food/snacks/donkpocket //SPECIAL

/datum/cooking_recipe/f19_stove_donkpocket2/proc/warm_up(obj/item/reagent_containers/food/snacks/donkpocket/being_cooked)
	appliance = SKILLET | SAUCEPAN | POT
	being_cooked.heat()

/datum/cooking_recipe/f19_stove_donkpocket2/make_food(obj/container as obj)
	appliance = SKILLET | SAUCEPAN | POT
	var/obj/item/reagent_containers/food/snacks/donkpocket/being_cooked = ..(container)
	warm_up(being_cooked)
	return being_cooked

/datum/cooking_recipe/f19_stove_donkpocket/warm
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list() //This is necessary since this is a child object of the above recipe and we don't want donk pockets to need flour
	items = list(
		/obj/item/reagent_containers/food/snacks/donkpocket
	)
	result = /obj/item/reagent_containers/food/snacks/donkpocket //SPECIAL

/datum/cooking_recipe/f19_stove_donkpocket/warm/make_food(obj/container as obj)
	appliance = SKILLET | SAUCEPAN | POT
	var/obj/item/reagent_containers/food/snacks/donkpocket/being_cooked = locate() in container
	if(being_cooked && !being_cooked.warm)
		warm_up(being_cooked)
	return being_cooked

/datum/cooking_recipe/f19_stove_meatbread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/meatbread

/datum/cooking_recipe/f19_stove_xenomeatbread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/xenomeat,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/xenomeatbread

/datum/cooking_recipe/f19_stove_bananabread
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("banana" = 2)
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/bananabread

/datum/cooking_recipe/f19_stove_omelette
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/omelette

/datum/cooking_recipe/f19_stove_muffin
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter/cakebatter = 10)
	result = /obj/item/reagent_containers/food/snacks/muffin

/datum/cooking_recipe/f19_stove_eggplantparm
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("eggplant" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
		)
	result = /obj/item/reagent_containers/food/snacks/eggplantparm

/datum/cooking_recipe/f19_stove_soylenviridians
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("soybeans" = 1)
	reagents = list(/datum/reagent/nutriment/flour = 10)
	result = /obj/item/reagent_containers/food/snacks/soylenviridians

/datum/cooking_recipe/f19_stove_soylentgreen
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/flour = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/human,
		/obj/item/reagent_containers/food/snacks/meat/human
	)
	result = /obj/item/reagent_containers/food/snacks/soylentgreen

/datum/cooking_recipe/f19_stove_meatpie
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	result = /obj/item/reagent_containers/food/snacks/meatpie

/datum/cooking_recipe/f19_stove_tofupie
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/tofu,
	)
	result = /obj/item/reagent_containers/food/snacks/tofupie

/datum/cooking_recipe/f19_stove_xemeatpie
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/xenomeat,
	)
	result = /obj/item/reagent_containers/food/snacks/xemeatpie

/datum/cooking_recipe/f19_stove_bananapie
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("banana" = 1)
	reagents = list(/datum/reagent/sugar = 5)
	items = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough)
	result = /obj/item/reagent_containers/food/snacks/bananapie

/datum/cooking_recipe/f19_stove_cherrypie
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("cherries" = 1)
	reagents = list(/datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
	)
	result = /obj/item/reagent_containers/food/snacks/cherrypie

/datum/cooking_recipe/f19_stove_berryclafoutis
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("berries" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
	)
	result = /obj/item/reagent_containers/food/snacks/berryclafoutis

/datum/cooking_recipe/f19_stove_wingfangchu
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/soysauce = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/xenomeat,
	)
	result = /obj/item/reagent_containers/food/snacks/wingfangchu

/datum/cooking_recipe/f19_stove_chaosdonut
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/frostoil = 5, /datum/reagent/capsaicin = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/donut/chaos

/datum/cooking_recipe/f19_stove_meatkabob
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/stack/material/rods,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cutlet
	)
	result = /obj/item/reagent_containers/food/snacks/meatkabob

/datum/cooking_recipe/f19_stove_tofukabob
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/stack/material/rods,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
	)
	result = /obj/item/reagent_containers/food/snacks/tofukabob

/datum/cooking_recipe/f19_stove_tofubread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/tofubread

/datum/cooking_recipe/f19_stove_loadedbakedpotato
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("potato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cheesewedge)
	result = /obj/item/reagent_containers/food/snacks/loadedbakedpotato

/datum/cooking_recipe/f19_stove_cheesyfries
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/cheesyfries

/datum/cooking_recipe/f19_stove_cubancarp
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("chili" = 1)
	reagents = list(/datum/reagent/nutriment/batter = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/cubancarp

/datum/cooking_recipe/f19_stove_popcorn
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sodiumchloride = 5)
	fruit = list("corn" = 1)
	result = /obj/item/reagent_containers/food/snacks/popcorn

/datum/cooking_recipe/f19_stove_cookie
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter/cakebatter = 5, /datum/reagent/nutriment/coco = 5)

	result = /obj/item/reagent_containers/food/snacks/cookie

/datum/cooking_recipe/f19_stove_fortunecookie
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/paper,
	)
	result = /obj/item/reagent_containers/food/snacks/fortunecookie

/datum/cooking_recipe/f19_stove_fortunecookie/make_food(obj/container)
	appliance = SKILLET | SAUCEPAN | POT
	var/obj/item/paper/paper = locate() in container
	if (paper)
		paper.loc = null
	var/obj/item/reagent_containers/food/snacks/fortunecookie/being_cooked = ..(container)
	if (paper)
		paper.loc = being_cooked
		being_cooked.trash = paper
	return being_cooked

/datum/cooking_recipe/f19_stove_fortunecookie/check_items(obj/container)
	appliance = SKILLET | SAUCEPAN | POT
	. = ..()
	if (.)
		var/obj/item/paper/paper = locate() in container
		if (!paper?.info)
			return 0
	return .

/datum/cooking_recipe/f19_stove_plainsteak
	appliance = SKILLET | SAUCEPAN | POT
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/plainsteak

/datum/cooking_recipe/f19_stove_meatsteak
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cutlet)
	result = /obj/item/reagent_containers/food/snacks/meatsteak

/datum/cooking_recipe/f19_stove_loadedsteak
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/garlicsauce = 5)
	fruit = list("onion" = 1, "mushroom" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cutlet)
	result = /obj/item/reagent_containers/food/snacks/loadedsteak

/datum/cooking_recipe/f19_stove_syntisteak
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(/obj/item/reagent_containers/food/snacks/meat/syntiflesh)
	result = /obj/item/reagent_containers/food/snacks/meatsteak/synthetic

/datum/cooking_recipe/f19_stove_pizzamargherita
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizza/margherita

/datum/cooking_recipe/f19_stove_meatpizza
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizza/meatpizza

/datum/cooking_recipe/f19_stove_mushroompizza
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("mushroom" = 5, "tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizza/mushroompizza

/datum/cooking_recipe/f19_stove_vegetablepizza
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("eggplant" = 1, "carrot" = 1, "corn" = 1, "tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizza/vegetablepizza

/datum/cooking_recipe/f19_stove_spacylibertyduff
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10, /datum/reagent/ethanol/vodka = 5, /datum/reagent/psilocybin = 5)
	result = /obj/item/reagent_containers/food/snacks/spacylibertyduff

/datum/cooking_recipe/f19_stove_amanitajelly
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10, /datum/reagent/ethanol/vodka = 5, /datum/reagent/toxin/amatoxin = 5)
	result = /obj/item/reagent_containers/food/snacks/amanitajelly

/datum/cooking_recipe/f19_stove_amanitajelly/make_food(obj/container as obj)
	appliance = SKILLET | SAUCEPAN | POT
	var/obj/item/reagent_containers/food/snacks/amanitajelly/being_cooked = ..(container)
	being_cooked.reagents.del_reagent(/datum/reagent/toxin/amatoxin)
	return being_cooked

/datum/cooking_recipe/f19_stove_meatballsoup
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("carrot" = 1, "potato" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/meatball)
	result = /obj/item/reagent_containers/food/snacks/meatballsoup

/datum/cooking_recipe/f19_stove_vegetablesoup
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("carrot" = 1, "potato" = 1, "corn" = 1, "eggplant" = 1)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/vegetablesoup

/datum/cooking_recipe/f19_stove_nettlesoup
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("nettle" = 1, "potato" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/nettlesoup

/datum/cooking_recipe/f19_stove_wishsoup
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 20)
	result= /obj/item/reagent_containers/food/snacks/wishsoup

/datum/cooking_recipe/f19_stove_hotchili
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("chili" = 1, "tomato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cutlet)
	result = /obj/item/reagent_containers/food/snacks/hotchili

/datum/cooking_recipe/f19_stove_coldchili
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("icechili" = 1, "tomato" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cutlet)
	result = /obj/item/reagent_containers/food/snacks/coldchili

/datum/cooking_recipe/f19_stove_amanita_pie
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/toxin/amatoxin = 5)
	items = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough)
	result = /obj/item/reagent_containers/food/snacks/amanita_pie

/datum/cooking_recipe/f19_stove_plump_pie
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("plumphelmet" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough)
	result = /obj/item/reagent_containers/food/snacks/plump_pie

/datum/cooking_recipe/f19_stove_spellburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/meatburger,
		/obj/item/clothing/head/wizard,
	)
	result = /obj/item/reagent_containers/food/snacks/spellburger

/datum/cooking_recipe/f19_stove_bigbiteburger
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/meatburger,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/egg,
	)
	result = /obj/item/reagent_containers/food/snacks/bigbiteburger

/datum/cooking_recipe/f19_stove_enchiladas
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("chili" = 2, "corn" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/cutlet)
	result = /obj/item/reagent_containers/food/snacks/enchiladas

/datum/cooking_recipe/f19_stove_creamcheesebread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/creamcheesebread

/datum/cooking_recipe/f19_stove_monkeysdelight
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("banana" = 1)
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1, /datum/reagent/nutriment/flour = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/monkeycube
	)
	result = /obj/item/reagent_containers/food/snacks/monkeysdelight

/datum/cooking_recipe/f19_stove_baguette
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
	)
	result = /obj/item/reagent_containers/food/snacks/baguette

/datum/cooking_recipe/f19_stove_fishandchips
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/fries,
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/fishandchips

/datum/cooking_recipe/f19_stove_bread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/bread

/datum/cooking_recipe/f19_stove_sandwich
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/meatsteak,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/sandwich

/datum/cooking_recipe/f19_stove_toastedsandwich
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/sandwich
	)
	result = /obj/item/reagent_containers/food/snacks/toastedsandwich

/datum/cooking_recipe/f19_stove_grilledcheese
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/grilledcheese

/datum/cooking_recipe/f19_stove_tomatosoup
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("tomato" = 2)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/tomatosoup

/datum/cooking_recipe/f19_stove_rofflewaffles
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/psilocybin = 5, /datum/reagent/nutriment/batter/cakebatter = 20)
	result = /obj/item/reagent_containers/food/snacks/rofflewaffles

/datum/cooking_recipe/f19_stove_stew
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("potato" = 1, "tomato" = 1, "carrot" = 1, "eggplant" = 1, "mushroom" = 1)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/meat)
	result = /obj/item/reagent_containers/food/snacks/stew

/datum/cooking_recipe/f19_stove_slimetoast
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/slime_jelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/jelliedtoast/slime

/datum/cooking_recipe/f19_stove_jelliedtoast
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/jelliedtoast/cherry

/datum/cooking_recipe/f19_stove_milosoup
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/soydope,
		/obj/item/reagent_containers/food/snacks/soydope,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
	)
	result = /obj/item/reagent_containers/food/snacks/milosoup

/datum/cooking_recipe/f19_stove_stewedsoymeat
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("carrot" = 1, "tomato" = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/soydope,
		/obj/item/reagent_containers/food/snacks/soydope
	)
	result = /obj/item/reagent_containers/food/snacks/stewedsoymeat

/datum/cooking_recipe/f19_stove_boiledspagetti
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/spagetti,
	)
	result = /obj/item/reagent_containers/food/snacks/boiledspagetti

/datum/cooking_recipe/f19_stove_boiledrice
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10, /datum/reagent/nutriment/rice = 10)
	result = /obj/item/reagent_containers/food/snacks/boiledrice

/datum/cooking_recipe/f19_stove_chazuke
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/rice/chazuke = 10)
	result = /obj/item/reagent_containers/food/snacks/boiledrice/chazuke

/datum/cooking_recipe/f19_stove_katsucurry
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("apple" = 1, "carrot" = 1, "potato" = 1)
	reagents = list(/datum/reagent/water = 10, /datum/reagent/nutriment/rice = 10, /datum/reagent/nutriment/flour = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/meat/chicken
	)
	result = /obj/item/reagent_containers/food/snacks/katsucurry

/datum/cooking_recipe/f19_stove_ricepudding
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/nutriment/rice = 10)
	result = /obj/item/reagent_containers/food/snacks/ricepudding

/datum/cooking_recipe/f19_stove_pastatomato
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("tomato" = 2)
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/spagetti)
	result = /obj/item/reagent_containers/food/snacks/pastatomato

/datum/cooking_recipe/f19_stove_poppypretzel
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("poppy" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/dough)
	result = /obj/item/reagent_containers/food/snacks/poppypretzel

/datum/cooking_recipe/f19_stove_meatballspagetti
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/spagetti,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
	)
	result = /obj/item/reagent_containers/food/snacks/meatballspagetti

/datum/cooking_recipe/f19_stove_spesslaw
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/spagetti,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
		/obj/item/reagent_containers/food/snacks/meatball,
	)
	result = /obj/item/reagent_containers/food/snacks/spesslaw

/datum/cooking_recipe/f19_stove_nanopasta
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(/obj/item/reagent_containers/food/snacks/spagetti,
				/obj/item/stack/nanopaste)
	result = /obj/item/reagent_containers/food/snacks/nanopasta

/datum/cooking_recipe/f19_stove_superbiteburger
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("tomato" = 1)
	reagents = list(/datum/reagent/sodiumchloride = 5, /datum/reagent/blackpepper = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/bigbiteburger,
		/obj/item/reagent_containers/food/snacks/dough,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/boiledegg,
	)
	result = /obj/item/reagent_containers/food/snacks/superbiteburger

/datum/cooking_recipe/f19_stove_candiedapple
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("apple" = 1)
	reagents = list(/datum/reagent/water = 10, /datum/reagent/sugar = 5)
	result = /obj/item/reagent_containers/food/snacks/candiedapple

/datum/cooking_recipe/f19_stove_applepie
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("apple" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough)
	result = /obj/item/reagent_containers/food/snacks/applepie

/datum/cooking_recipe/f19_stove_slimeburger
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/slime_jelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/bun
	)
	result = /obj/item/reagent_containers/food/snacks/jellyburger/slime

/datum/cooking_recipe/f19_stove_jellyburger
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/bun
	)
	result = /obj/item/reagent_containers/food/snacks/jellyburger/cherry

/datum/cooking_recipe/f19_stove_twobread
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/ethanol/wine = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/twobread

/datum/cooking_recipe/f19_stove_threebread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/twobread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/threebread

/datum/cooking_recipe/f19_stove_slimesandwich
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/slime_jelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/jellysandwich/slime

/datum/cooking_recipe/f19_stove_cherrysandwich
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/cherryjelly = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/slice/bread,
		/obj/item/reagent_containers/food/snacks/slice/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/jellysandwich/cherry

/datum/cooking_recipe/f19_stove_bloodsoup
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/blood = 30)
	result = /obj/item/reagent_containers/food/snacks/bloodsoup

/datum/cooking_recipe/f19_stove_slimesoup
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10, /datum/reagent/slime_jelly = 5)
	items = list()
	result = /obj/item/reagent_containers/food/snacks/slimesoup

/datum/cooking_recipe/f19_stove_boiledslimeextract
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/slime_extract,
	)
	result = /obj/item/reagent_containers/food/snacks/boiledslimecore

/datum/cooking_recipe/f19_stove_chocolateegg
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/chocolatebar,
	)
	result = /obj/item/reagent_containers/food/snacks/chocolateegg

/datum/cooking_recipe/f19_stove_sausage
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/rawmeatball,
		/obj/item/reagent_containers/food/snacks/rawcutlet,
	)
	result = /obj/item/reagent_containers/food/snacks/sausage

/datum/cooking_recipe/f19_stove_fatsausage
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/blackpepper = 2)
	items = list(
		/obj/item/reagent_containers/food/snacks/rawmeatball,
		/obj/item/reagent_containers/food/snacks/rawcutlet,
	)
	result = /obj/item/reagent_containers/food/snacks/fatsausage

/datum/cooking_recipe/f19_stove_fishfingers
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/flour = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/fish
	)
	result = /obj/item/reagent_containers/food/snacks/fishfingers

/datum/cooking_recipe/f19_stove_mysterysoup
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/badrecipe,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_containers/food/snacks/mysterysoup

/datum/cooking_recipe/f19_stove_pumpkinpie
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("pumpkin" = 1)
	reagents = list(/datum/reagent/sugar = 5)
	items = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pumpkinpie

/datum/cooking_recipe/f19_stove_plumphelmetbiscuit
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("plumphelmet" = 1)
	reagents = list(/datum/reagent/nutriment/batter = 10)
	result = /obj/item/reagent_containers/food/snacks/plumphelmetbiscuit

/datum/cooking_recipe/f19_stove_plumphelmetbiscuitvegan
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("plumphelmet" = 1)
	reagents = list(/datum/reagent/nutriment/flour = 10, /datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/plumphelmetbiscuit

/datum/cooking_recipe/f19_stove_mushroomsoup
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("mushroom" = 1)
	reagents = list(/datum/reagent/drink/milk = 10)
	result = /obj/item/reagent_containers/food/snacks/mushroomsoup

/datum/cooking_recipe/f19_stove_chawanmushi
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("mushroom" = 1)
	reagents = list(/datum/reagent/water = 10, /datum/reagent/nutriment/soysauce = 5)
	items = list(
		/obj/item/reagent_containers/food/snacks/egg,
		/obj/item/reagent_containers/food/snacks/egg
	)
	result = /obj/item/reagent_containers/food/snacks/chawanmushi

/datum/cooking_recipe/f19_stove_beetsoup
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("whitebeet" = 1, "cabbage" = 1)
	reagents = list(/datum/reagent/water = 10)
	result = /obj/item/reagent_containers/food/snacks/beetsoup

/datum/cooking_recipe/f19_stove_appletart
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("goldapple" = 1)
	items = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough)
	result = /obj/item/reagent_containers/food/snacks/appletart

/datum/cooking_recipe/f19_stove_tossedsalad
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("cabbage" = 2, "tomato" = 1, "carrot" = 1, "apple" = 1)
	result = /obj/item/reagent_containers/food/snacks/tossedsalad

/datum/cooking_recipe/f19_stove_aesirsalad
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("goldapple" = 1, "ambrosiadeus" = 1)
	result = /obj/item/reagent_containers/food/snacks/aesirsalad

/datum/cooking_recipe/f19_stove_validsalad
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("potato" = 1, "ambrosia" = 3)
	items = list(/obj/item/reagent_containers/food/snacks/meatball)
	result = /obj/item/reagent_containers/food/snacks/validsalad

/datum/cooking_recipe/f19_stove_validsalad/make_food(obj/container as obj)
	appliance = SKILLET | SAUCEPAN | POT
	var/obj/item/reagent_containers/food/snacks/validsalad/being_cooked = ..(container)
	being_cooked.reagents.del_reagent(/datum/reagent/toxin)
	return being_cooked

/datum/cooking_recipe/f19_stove_cracker
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice
	)
	result = /obj/item/reagent_containers/food/snacks/cracker

/datum/cooking_recipe/f19_stove_stuffing
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/bread,
	)
	result = /obj/item/reagent_containers/food/snacks/stuffing

/datum/cooking_recipe/f19_stove_tofurkey
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/tofu,
		/obj/item/reagent_containers/food/snacks/stuffing,
	)
	result = /obj/item/reagent_containers/food/snacks/tofurkey

//////////////////////////////////////////
// bs12 food port stuff
//////////////////////////////////////////

/datum/cooking_recipe/f19_stove_taco
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/doughslice,
		/obj/item/reagent_containers/food/snacks/cutlet,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/taco

/datum/cooking_recipe/f19_stove_bun
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/dough
	)
	result = /obj/item/reagent_containers/food/snacks/bun

/datum/cooking_recipe/f19_stove_flatbread
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	)
	result = /obj/item/reagent_containers/food/snacks/flatbread

/datum/cooking_recipe/f19_stove_meatball
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/rawmeatball
	)
	result = /obj/item/reagent_containers/food/snacks/meatball

/datum/cooking_recipe/f19_stove_cutlet
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/rawcutlet
	)
	result = /obj/item/reagent_containers/food/snacks/cutlet

/datum/cooking_recipe/f19_stove_fries
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/rawsticks
	)
	result = /obj/item/reagent_containers/food/snacks/fries

/datum/cooking_recipe/f19_stove_onionrings
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("onion" = 1)
	reagents = list(/datum/reagent/nutriment/batter = 10)
	result = /obj/item/reagent_containers/food/snacks/onionrings

/datum/cooking_recipe/f19_stove_mint
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/sugar = 5, /datum/reagent/frostoil = 5)
	result = /obj/item/reagent_containers/food/snacks/mint

// Cakes.

/datum/cooking_recipe/f19_stove_cake
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter/cakebatter = 60)
	result = /obj/item/reagent_containers/food/snacks/sliceable/plaincake

/datum/cooking_recipe/f19_stove_cake/carrot
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("carrot" = 3)
	result = /obj/item/reagent_containers/food/snacks/sliceable/carrotcake

/datum/cooking_recipe/f19_stove_cake/cheese
	appliance = SKILLET | SAUCEPAN | POT
	items = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge,
		/obj/item/reagent_containers/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/cheesecake

/datum/cooking_recipe/f19_stove_cake/orange
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("orange" = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/orangecake

/datum/cooking_recipe/f19_stove_cake/lime
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("lime" = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/limecake

/datum/cooking_recipe/f19_stove_cake/lemon
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("lemon" = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/lemoncake

/datum/cooking_recipe/f19_stove_cake/chocolate
	appliance = SKILLET | SAUCEPAN | POT
	items = list(/obj/item/reagent_containers/food/snacks/chocolatebar)
	result = /obj/item/reagent_containers/food/snacks/sliceable/chocolatecake

/datum/cooking_recipe/f19_stove_cake/birthday
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/nutriment/batter/cakebatter = 60, /datum/reagent/nutriment/sprinkles = 10)
	result = /obj/item/reagent_containers/food/snacks/sliceable/birthdaycake

/datum/cooking_recipe/f19_stove_cake/apple
	appliance = SKILLET | SAUCEPAN | POT
	fruit = list("apple" = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/applecake

/datum/cooking_recipe/f19_stove_cake/brain
	appliance = SKILLET | SAUCEPAN | POT
	items = list(/obj/item/organ/internal/brain)
	result = /obj/item/reagent_containers/food/snacks/sliceable/braincake

/datum/cooking_recipe/f19_stove_cake/chocolatebar
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/drink/milk/chocolate = 10, /datum/reagent/nutriment/coco = 5, /datum/reagent/sugar = 5)
	result = /obj/item/reagent_containers/food/snacks/chocolatebar

/datum/cooking_recipe/f19_stove_boiledspiderleg
	appliance = SKILLET | SAUCEPAN | POT
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_containers/food/snacks/spider
	)
	result = /obj/item/reagent_containers/food/snacks/spider/cooked
