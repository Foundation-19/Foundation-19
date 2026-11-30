// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\soup.dm

/obj/item/reagent_containers/food/snacks/bearchili
	name = "bear chili"
	desc = "A dark, hearty chili. Can you bear the heat?"
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "bearchili"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#702708"
	center_of_mass = "x=15;y=9"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein = 3, /datum/reagent/capsaicin = 3, /datum/reagent/drink/juice/tomato = 2, /datum/reagent/medicine/stimulant/hyperzine = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("chili peppers" = 3))
	bitesize = 5

//oatmeal and porridges
/obj/item/reagent_containers/food/snacks/oatmeal
	name = "oatmeal"
	desc = "A dish for only the craziest thrillseekers."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "oatmeal"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#caaf7c"
	center_of_mass = "x=15;y=9"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("oatmeal" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/soup
	name = "water soup"
	desc = "Water. And it tastes...fuck all."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "wishsoup"
	food_reagent_data = list(/datum/reagent/nutriment = list("soup" = 5))
	trash = /obj/item/trash/snack_bowl
	center_of_mass = "x=16;y=8"
	bitesize = 5
/obj/item/reagent_containers/food/snacks/soup/beet
	name = "borscht"
	desc = "A hearty beet soup that's hard to spell."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "beetsoup"
	filling_color = "#FAC9FF"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("tomato" = 4, "beet" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/soup/blood
	name = "tomato soup"
	desc = "Smells like copper."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "tomatosoup"
	filling_color = "#FF0000"

	food_reagents = list(/datum/reagent/nutriment/protein = 2, /datum/reagent/blood = 10, /datum/reagent/water = 5)
/obj/item/reagent_containers/food/snacks/soup/krakensoup
	name = "kraken soup"
	desc = "A zesty Biesellite seafood dish made of squid, pumpkin, paprika and red vegetables. Always a little uncomfortable to eat if there's Skrell around."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "krakensoup"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#bb4021"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 6, /datum/reagent/nutriment = 2, /datum/reagent/water = 5)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("calamari" = 5, "paprika" = 3), /datum/reagent/nutriment = list("pumpkin" = 3))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/soup/meatball
	name = "meatball soup"
	desc = "You've got balls kid, BALLS!"
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "meatballsoup"
	filling_color = "#785210"

	food_reagents = list(/datum/reagent/nutriment/protein = 8, /datum/reagent/water = 5)
/obj/item/reagent_containers/food/snacks/soup/miso
	name = "miso soup"
	desc = "Miso paste, dashi, and tofu."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "miso_soup"
	filling_color = "#774f0f"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/water = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("savory soy broth" = 8))
	bitesize = 4
/obj/item/reagent_containers/food/snacks/soup/mushroom
	name = "chantrelle soup"
	desc = "A delicious and hearty mushroom soup."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "mushroomsoup"
	filling_color = "#E386BF"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("mushroom" = 8, "milk" = 2))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/soup/mystery
	name = "mystery soup"
	desc = "The mystery is, why aren't you eating it?"
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "mysterysoup"
	filling_color = "#F082FF"
	food_reagents = list(/datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("backwash" = 1))

/obj/item/reagent_containers/food/snacks/soup/mystery/Initialize()
	. = ..()
	switch(rand(1,10))
		if(1)
			reagents.add_reagent(/datum/reagent/nutriment, 6)
			reagents.add_reagent(/datum/reagent/capsaicin, 3)
			reagents.add_reagent(/datum/reagent/drink/juice/tomato, 2)
		if(2)
			reagents.add_reagent(/datum/reagent/nutriment, 6)
			reagents.add_reagent(/datum/reagent/frostoil, 3)
			reagents.add_reagent(/datum/reagent/drink/juice/tomato, 2)
		if(3)
			reagents.add_reagent(/datum/reagent/nutriment, 5)
			reagents.add_reagent(/datum/reagent/water, 5)
			reagents.add_reagent(/datum/reagent/medicine/tricordrazine, 5)
		if(4)
			reagents.add_reagent(/datum/reagent/nutriment, 5)
			reagents.add_reagent(/datum/reagent/water, 10)
		if(5)
			reagents.add_reagent(/datum/reagent/nutriment, 2)
			reagents.add_reagent(/datum/reagent/drink/juice/banana, 10)
		if(6)
			reagents.add_reagent(/datum/reagent/nutriment, 6)
			reagents.add_reagent(/datum/reagent/blood, 10)
		if(7)
			reagents.add_reagent(/datum/reagent/slime_jelly, 10)
			reagents.add_reagent(/datum/reagent/water, 10)
		if(8)
			reagents.add_reagent(/datum/reagent/carbon, 10)
			reagents.add_reagent(/datum/reagent/toxin, 10)
		if(9)
			reagents.add_reagent(/datum/reagent/nutriment, 5)
			reagents.add_reagent(/datum/reagent/drink/juice/tomato, 10)
		if(10)
			reagents.add_reagent(/datum/reagent/nutriment, 6)
			reagents.add_reagent(/datum/reagent/drink/juice/tomato, 5)
/obj/item/reagent_containers/food/snacks/soup/nettle
	name = "nettle soup"
	desc = "To think, the botanist would've beat you to death with one of these."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "nettlesoup"
	filling_color = "#AFC4B5"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/water = 5, /datum/reagent/medicine/tricordrazine = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("salad" = 4, "egg" = 2, "potato" = 2))
/obj/item/reagent_containers/food/snacks/soup/onion
	name = "onion soup"
	desc = "A soup with layers."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "onionsoup"
	filling_color = "#E0C367"

	food_reagents = list(/datum/reagent/nutriment = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("onion" = 2, "soup" = 2))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/soup/pumpkin
	name = "pumpkin soup"
	desc = "Creamy pumpkin soup to have on a cold autumn day. Or whenever, really! I'm not your parole officer."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "pumpkinsoup"
	filling_color = "#f89500"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/water = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("creamy pumpkin" = 5))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/soup/pumpkin/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_pumpkinsoup = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_pumpkinsoup)
		if(0 to 49)
			icon_state = "pumpkinsoup_half"
		if(50 to INFINITY)
			icon_state = "pumpkinsoup"

// Stew
/obj/item/reagent_containers/food/snacks/soup/slime
	name = "slime soup"
	desc = "If no water is available, you may substitute tears."
	filling_color = "#C4DBA0"

	food_reagents = list(/datum/reagent/slime_jelly = 5, /datum/reagent/water = 10)
/obj/item/reagent_containers/food/snacks/soup/spiralsoup
	name = "spiral soup"
	desc = "Considered an extremely high end meal, usually served in only a select few of the finest dining establishments of Xanu and Biesel with specially trained chefs - Because if prepared or consumed wrong it could be dangerous. Eat carefully." //basically, either eat it slowly, or remove the dangerous ingredients from the soup, otherwise - suffer the consequences of teleportation or brainfreeze!
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "spiral_soup"
	filling_color = "#008cff"
	bitesize = 3
	food_reagent_data = list(/datum/reagent/nutriment = list("pan-dimensional flavors" = 4, "elation" = 2))
/obj/item/reagent_containers/food/snacks/soup/tomato
	name = "tomato soup"
	desc = "Drinking this feels like being a vampire! A tomato vampire..."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "tomatosoup"
	filling_color = "#D92929"
	bitesize = 3
	food_reagents = list(/datum/reagent/drink/juice/tomato = 10, /datum/reagent/nutriment = 5)
/obj/item/reagent_containers/food/snacks/soup/vegetable
	name = "vegetable soup"
	icon_state = "vegetablesoup"
	filling_color = "#AFC4B5"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/water = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("carrot" = 2, "corn" = 2, "eggplant" = 2, "potato" = 2))
/obj/item/reagent_containers/food/snacks/soup/wish
	name = "wish soup"
	desc = "I wish this was soup."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "wishsoup"
	filling_color = "#D1F4FF"
	food_reagents = list(/datum/reagent/water = 10)

/obj/item/reagent_containers/food/snacks/soup/wish/Initialize()
	. = ..()
	if(prob(25))
		src.desc = "A wish come true!"
		reagents.add_reagent(/datum/reagent/nutriment, 8, list("something good" = 8))
/obj/item/reagent_containers/food/snacks/stew/bear
	name = "bear stew"
	desc = "A thick, dark stew of bear meat and vegetables."
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "bearstew"
	food_reagent_data = list(/datum/reagent/nutriment = list("mushroom" = 2, "potato" = 2, "carrot" = 2))
	bitesize = 6

/obj/item/reagent_containers/food/snacks/stew/psiren_surprise
	name = "psiren surprise"
	desc = "What's in this thing? Oh, haha, don't worry about it. What? Moving? Don't be silly! That's because it's still bubbling! This is just a nice, hearty stew, and what's important is that there's enough here for multiple people! Or, uh, one person from mining, I guess. (Psst! Hey, quit moving in there! Don't make me use the ladle again!)"
	icon = 'icons/obj/cooking/food/soup.dmi'
	icon_state = "psiren_surprise"
	trash = /obj/item/trash/stew
	filling_color = "#68391a"
	bitesize = 4
	food_reagents = list(/datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("vegetables" = 5, "fishy undertones" = 3))

// Chilli
