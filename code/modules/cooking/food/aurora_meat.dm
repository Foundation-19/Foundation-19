// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\meat.dm

/obj/item/reagent_containers/food/snacks/bacon
	name = "bacon"
	desc = "A tasty meat slice. You don't see any pigs on this station, do you?"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "bacon"
	bitesize = 2
	center_of_mass = "x=16;y=16"
	filling_color = "#FC5647"
/obj/item/reagent_containers/food/snacks/bacon/oven
	name = "oven-cooked bacon"
	desc = "A tasty meat slice. You don't see any pigs on this station, do you?"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "bacon"
	bitesize = 2
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment/protein = 0.33, /datum/reagent/nutriment/triglyceride = 1)
	filling_color = "#FC5647"
/obj/item/reagent_containers/food/snacks/bacon/pan
	name = "pan-cooked bacon"
	desc = "A tasty meat slice. You don't see any pigs on this station, do you?"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "bacon"
	bitesize = 2
	filling_color = "#FC5647"
/obj/item/reagent_containers/food/snacks/cornucopia
	name = "cornucopia roast"
	desc = "'Cornucopia Roast' sure sounds better than 'Stuffed tentacle', doesn't it? Well, that's still what it is."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "cornucopia"
	filling_color = "#d8cdaa"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("risotto" = 5, "nutmeg" = 5, "crunchy seafood" = 3))

/obj/item/reagent_containers/food/snacks/cornucopia/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_cornucopia = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_cornucopia)
		if(-INFINITY to 50)
			icon_state = "cornucopia_half"
		if(51 to INFINITY)
			icon_state = "cornucopia"
/obj/item/reagent_containers/food/snacks/cozmo_cubes
	name = "cozmo cubes"
	desc = "A dish of Tau Ceti origin, most commonly found in Biesel, it is typically made of Cosmozoan meat coated in a breadcrumbs and egg yolk mixture, pan fried and sliced into cubes. It is usually served with a side of mayonnaise, spicy mayo, soy sauce, or garlic sauce for dipping. The fact Cosmozoans can't be farmed planetside makes this dish have a slightly upper-class reputation, although in cities with large spaceports it is a bit more common. In cheap restaurants or places where Cosmozoans aren't common, their meat is sometimes swapped for jellyfish or other similar fauna as a cheap substitute."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "cozmo_cubes"
	filling_color = "#0fda85"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/protein/seafood = 5, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("gelatinous meat" = 5), /datum/reagent/nutriment = list("crunchy coating" = 4))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/cozmo_cubes/update_icon()
	var/percent = round((reagents.total_volume / 10) * 100)
	switch(percent)
		if(0 to 29)
			icon_state = "cozmo_cubes_one"
		if(30 to 69)
			icon_state = "cozmo_cubes_half"
		if(70 to INFINITY)
			icon_state = "cozmo_cubes"
/obj/item/reagent_containers/food/snacks/donerkebab
	name = "doner kebab"
	desc = "A delicious sandwich-like food from ancient Earth. The meat is typically cooked on a vertical rotisserie."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "doner_kebab"
	filling_color = "#D45D6B"

	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("dough" = 4, "cabbage" = 2))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/grilled_tentacle
	name = "grilled tentacle"
	desc = "A real deal grilled tendril."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "grilled_tentacle"
	trash = /obj/item/trash/plate/steak
	filling_color = "#503413"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 2, /datum/reagent/nutriment/triglyceride = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("salted, crunchy seafood" = 5, "fizzy chicken" = 5))

/obj/item/reagent_containers/food/snacks/grilled_tentacle/update_icon()
	var/percent_grilled_tentacle = round((reagents.total_volume / 6) * 100)
	switch(percent_grilled_tentacle)
		if(0 to 50)
			icon_state = "grilled_tentacle_half"
		if(51 to INFINITY)
			icon_state = "grilled_tentacle"
/obj/item/reagent_containers/food/snacks/meat/hakhma
	name = "hakhma meat"
	desc = "A slab of purple bug-meat. Still tastes like chicken."
	icon_state = "hakhmeat"
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment/triglyceride = 4) // pork of the stars! insects do, in fact, get fat.
/obj/item/reagent_containers/food/snacks/meat/rat
	name = "rat meat"
	icon_state = "chickenbreast"
	desc = "You have reached the epitome of poorness: eating the station's vermin."
	food_reagents = list(/datum/reagent/nutriment/protein = 5, /datum/reagent/nutriment/triglyceride = 2)
	bitesize = 1.5
/obj/item/reagent_containers/food/snacks/meatloaf_slice
	name = "meatloaf slice"
	desc = "A slice of meatloaf. Very meaty, with some kind of zesty red glaze and added spices for extra flavor."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "meatloaf_slice"
	trash = /obj/item/trash/plate
	filling_color = "#68451c"
	bitesize = 2
/obj/item/reagent_containers/food/snacks/meatsteak/grilled
	name = "grilled steak"
	desc = "A piece of meat grilled to absolute perfection. Sssssssip. This is the life."
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment/triglyceride = 2, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1)
/obj/item/reagent_containers/food/snacks/meatsteak/grilled/spicy
	desc = "A piece of meat grilled to absolute perfection, spiced to tastebud specification. Sssssssip. This is the life."
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment/triglyceride = 2, /datum/reagent/sodiumchloride = 1, /datum/reagent/blackpepper = 1, /datum/reagent/spacespice = 2)
/obj/item/reagent_containers/food/snacks/nugget
	name = "chicken nugget"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "nugget_lump"
	bitesize = 3
	food_reagents = list(/datum/reagent/nutriment/protein = 4)
	filling_color = "#EDF291"

/obj/item/reagent_containers/food/snacks/nugget/Initialize()
	. = ..()
	var/shape = pick("lump", "star", "lizard", "corgi")
	desc = "A chicken nugget vaguely shaped like a [shape]."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "nugget_[shape]"
/obj/item/reagent_containers/food/snacks/pepperoni
	name = "pepperoni"
	desc = "A stick of pepperoni sausage."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "pepperoni"
	filling_color = "#DB0000"
	bitesize = 2

	food_reagents = list(/datum/reagent/nutriment/protein = 6)
/obj/item/reagent_containers/food/snacks/psirensteak
	name = "psiren steak"
	desc = "A yellowish steak made of psiren meat. It makes a noise like pop rocks candy as it sizzles, slowly dying down as it cools."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "psirensteak"
	trash = /obj/item/trash/plate/steak
	filling_color = "#c79f1a"
	center_of_mass = "x=16;y=13"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 2, /datum/reagent/nutriment/triglyceride = 2)

/obj/item/reagent_containers/food/snacks/psirensteak/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_psirensteak = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_psirensteak)
		if(-INFINITY to 50)
			icon_state = "psirensteak_half"
		if(51 to INFINITY)
			icon_state = "psirensteak"
/obj/item/reagent_containers/food/snacks/psitenders
	name = "psitenders"
	desc = "Cuts of psiren meat coated in a mix of spices, breaded, fried, and served on a bed of sauerkraut with a dipping sauce such as spicy mayo or soy sauce. Sauerkraut and Psiren meat make for a popular combination, for whatever reason."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "psitenders"
	trash = /obj/item/trash/plate
	filling_color = "#b18a37"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 5, /datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("crunchy coating" = 5, "sauerkraut" = 5), /datum/reagent/nutriment/protein/seafood = list("carbonated chicken" = 5, "spices" = 4))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/psitenders/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_psitenders = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_psitenders)
		if(-INFINITY to 40)
			icon_state = "psitenders_half"
		if(41 to INFINITY)
			icon_state = "psitenders"
/obj/item/reagent_containers/food/snacks/psychoyaki
	name = "psychoyaki"
	desc = "D E F I N I T E L Y   N O R M A L  F O O D ." //U N B L O C K S  Y O U R  T H I R D  E Y E  A N D  Y O U R  C O L O N.
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "psychoyaki"
	trash = /obj/item/trash/chipbasket
	filling_color = "#ee9471"
	center_of_mass = "x=17;y=9"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein/seafood = 4, /datum/reagent/mindbreaker_toxin = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("fried batter" = 4), /datum/reagent/nutriment/protein/seafood = list("the great and ever-yawning cosmos" = 5, "fizzy chicken" = 2))
/obj/item/reagent_containers/food/snacks/rawbacon
	name = "raw bacon"
	desc = "A very thin piece of raw meat, cut from beef."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "rawbacon"
	bitesize = 1
	center_of_mass = "x=16;y=16"
	filling_color = "#FF3826"
/obj/item/reagent_containers/food/snacks/schnitzel
	name = "schnitzel"
	desc = "Be it Viennese, Elyran or Visegardi, be it beef, pork or poultry, almost every known culture in the spur seems to love having a version of pan fried breaded meat with a funny name. What it's made of or served with, however, may vary drastically from culture to culture."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "schnitzel"
	filling_color = "#ca652a"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein = 5)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("meat" = 5), /datum/reagent/nutriment = list("crunchy breadcrumb coating" = 4))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/schnitzel/update_icon()
	var/percent = round((reagents.total_volume / 8) * 100)
	switch(percent)
		if(0 to 59)
			if(reagents.has_reagent(/datum/reagent/condiment/gravy))
				icon_state = "schnitzel_half_gravy"
			else
				icon_state = "schnitzel_half"
		if(60 to INFINITY)
			if(reagents.has_reagent(/datum/reagent/condiment/gravy))
				icon_state = "schnitzel_gravy"
			else
				icon_state = "schnitzel"
/obj/item/reagent_containers/food/snacks/sliceable/meatloaf
	name = "meatloaf"
	desc = "It's a loaf. Of meat. It's coated in a shiny red glaze."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "meatloaf"
	slice_path = /obj/item/reagent_containers/food/snacks/meatloaf_slice
	slices_num = 5
	filling_color = "#68451c"
	center_of_mass = "x=16;y=9"
	food_reagents = list(/datum/reagent/nutriment = 10, /datum/reagent/nutriment/protein = 15)
	food_reagent_data = list(/datum/reagent/nutriment = list("meat" = 5, "loaf" = 5, "tomatoes" = 3))
	bitesize = 2
	trash = /obj/item/trash/plate
/obj/item/reagent_containers/food/snacks/squidmeat
	name = "squid meat"
	desc = "Soylent squid is (not) people!"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "squidmeat"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 3)

/obj/item/reagent_containers/food/snacks/squidmeat/attackby(obj/item/attacking_item, mob/user)
	if(is_sharp(attacking_item) && (locate(/obj/structure/table) in loc))
		var/transfer_amt = FLOOR(reagents.total_volume/3, 1)
		for(var/i = 1 to 3)
			var/obj/item/reagent_containers/food/snacks/sashimi/sashimi = new(get_turf(src), "squid")
			reagents.trans_to(sashimi, transfer_amt)
		qdel(src)
/obj/item/reagent_containers/food/snacks/steak_tartare
	name = "steak tartare"
	desc = "Waiter! Is this a joke?! You just SLAPPED some raw beef onto a plate and sprinkled with condiments! Even the EGG isn't cooked! Are you trying to poison me?! No, don't give me that 'it's supposed to be like this' nonsense! Take this back and cook it until it stops mooing at me!"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "tartare"
	trash = /obj/item/trash/plate/steak
	filling_color = "#b34d3b"
	food_reagents = list(/datum/reagent/nutriment/protein = 8, /datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("raw beef" = 5, "egg yolk" = 4), /datum/reagent/nutriment = list("seasoning" = 5))
	center_of_mass = "x=16;y=13"
	bitesize = 2

/obj/item/reagent_containers/food/snacks/steak_tartare/update_icon()
	var/percent = round((reagents.total_volume / 9) * 100)
	switch(percent)
		if(0 to 49)
			icon_state = "tartare_half"
		if(50 to INFINITY)
			icon_state = "tartare"
/obj/item/reagent_containers/food/snacks/xenomeat/grilled
	name = "grilled xeno steak"
	desc = "A piece of grilled xeno meat. The process converts the dangerous acids within into tasty fats, even though the final look might be... upsetting."
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "xenosteak"

	trash = /obj/item/trash/plate/steak
	center_of_mass = "x=16;y=13"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment/triglyceride = 2, /datum/reagent/capsaicin = 2)

/obj/item/reagent_containers/food/snacks/xenomeat/grilled/update_icon()
	var/percent = round((reagents.total_volume / 10) * 100)
	switch(percent)
		if(0 to 10)
			icon_state = "xenosteak_10"
		if(11 to 25)
			icon_state = "xenosteak_25"
		if(26 to 40)
			icon_state = "xenosteak_40"
		if(41 to 60)
			icon_state = "xenosteak_60"
		if(61 to 75)
			icon_state = "xenosteak_75"
		if(76 to INFINITY)
			icon_state = "xenosteak"
