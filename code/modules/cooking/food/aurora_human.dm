// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\cultural\human.dm

/obj/item/reagent_containers/food/snacks/alfajor
	name = "alfajor"
	desc = "A plump south american sandwich cookie made out of two crumbly vanilla cookies, dulche de leche filling, and a coating of coconut shavings."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "alfajor"
	filling_color = "#dab166"

//Silversun
/obj/item/reagent_containers/food/snacks/baked_golden_apple
	name = "baked golden apple"
	desc = "Shiny and glamorous, this genetically modified golden apple is stuffed with raisins, nuts, brown sugar, cinnamon, and topped with whipped cream. It is a shining star of Galatean cuisine and of hoity toity rich people around the spur. Contains real gold! Don't eat the cinnamon sticks they're there as a garnish."
	icon = 'icons/obj/cooking/food/baked.dmi'
	icon_state = "baked_gold_apple"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/gold = 5, /datum/reagent/nutriment/glucose = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("fancyness" = 5, "apple" = 5, "raisins" = 3, "nuts" = 3))
	filling_color = "#ffba25"
/obj/item/reagent_containers/food/snacks/belina
	name = "belina"
	desc = "A mini pancake with cream cheese, salmon and a garnish."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "belina"
	filling_color = "#c98151"

//Venus
/obj/item/reagent_containers/food/snacks/bibimbap
	name = "bibimbap bowl"
	desc = "A traditional Korean meal of meat and mixed vegetables. It's served on a bed of rice, and topped with a fried egg."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "bibimbap"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#4f2100"
	center_of_mass = "x=15;y=9"
	food_reagent_data = list(/datum/reagent/nutriment = list("rice" = 2, "mushroom" = 2, "carrot" = 2))
	bitesize = 4
/obj/item/reagent_containers/food/snacks/bierock
	name = "bierock"
	desc = "A bun filled with meat, cabbage and seasoning. It originates in Eastern Europe but has also become an iconic food for the Solarian world of Sankt Frederick, where this dish is made either traditionally or with fish instead of meat."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "bierock"
	bitesize = 2
	filling_color = "#7e5527"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("bun" = 5, "cabbage" =5), /datum/reagent/nutriment/protein = list("seasoned meat" = 5))

/obj/item/reagent_containers/food/snacks/bierock/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_bierock = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_bierock)
		if(0 to 49)
			icon_state = "bierock_half"
		if(50 to INFINITY)
			icon_state = "bierock"
/obj/item/reagent_containers/food/snacks/biscuits_and_gravy
	name = "biscuits and gravy"
	desc = "Plump biscuits in a thick, rich sausage gravy. A meal traditionally popular in the southern United States, and it's not hard to see why."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "gravybiscuits"
	trash = /obj/item/trash/plate

	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 3, /datum/reagent/condiment/gravy =3)
	food_reagent_data = list(/datum/reagent/nutriment = list("flaky biscuits" = 10), /datum/reagent/nutriment/protein = list("sausage gravy" = 5))
	bitesize = 3
	filling_color = "#bb8432"

/obj/item/reagent_containers/food/snacks/biscuits_and_gravy/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_biscuits_and_gravy = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_biscuits_and_gravy)
		if(0 to 49)
			icon_state = "gravybiscuits_half"
		if(50 to INFINITY)
			icon_state = "gravybiscuits"
/obj/item/reagent_containers/food/snacks/blitz_shake //Yes, it's a food, not a drink.
	name = "blitz shake"
	desc = "Specifically created to look good on social media and blind innocent passerbys, this trendy Cytherian milkshake has an entire candystore toppled on top of it. Whipped cream, sprinkles, marshmallows, candy... Hell, there's an entire freaking donut on this thing! Calling this a drink would be very generous, calling it diabetic shock might be a bit more accurate."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "blitz"
	item_state = "blitz"
	bitesize = 2
	trash = /obj/item/trash/plate
	filling_color = "#ff00ea"
	food_reagents = list(/datum/reagent/drink/shake_strawberry = 3, /datum/reagent/nutriment/sprinkles = 3, /datum/reagent/nutriment/glucose = 3, /datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment/sprinkles = list("unicorns" = 5), /datum/reagent/nutriment/glucose = list("rainbows" = 5), /datum/reagent/nutriment = list("your doctor crying" = 5))

// Assunzione
/obj/item/reagent_containers/food/snacks/bluemoon
	name = "blue moon"
	desc = "This way of serving a white chocolate-raspberry mousse was originally made popular in Mendell's Vega De Rosa district in the 24th century and has since gained popularity around Tau Ceti."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "bluemoon"
	trash = /obj/item/trash/bluemoon
	filling_color = "#4377E2"
	food_reagents = list(/datum/reagent/nutriment/ = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("blue raspberry" = 5, "white chocolate" = 3))


// Eridani
/obj/item/reagent_containers/food/snacks/bowl
	name = "a bowl of item"
	desc = "If you're seeing this, something has gone wrong D:"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "puffpuffbowl"
	trash = /obj/item/trash/snack_bowl
	var/vendingobject = /obj/item/reagent_containers/food/snacks/puffpuff
	///This is the item itself that the bowl dispenses, as an obj. I have it set to puff puffs by default but if you reuse this code for a different food - change accordingly.
	food_reagent_data = list(/datum/reagent/nutriment = list("fried dough" = 10, "ginger" = 4))
	bitesize = 4
	food_reagents = list(/datum/reagent/nutriment = 24)
	var/unitname = "contained_food" ///this is the NAME of the item the bowl dispenses, as it would show up in a sentence.

/obj/item/reagent_containers/food/snacks/bowl/attack_hand(mob/user as mob)
	var/obj/item/reagent_containers/food/snacks/returningitem = new vendingobject(loc)
	returningitem.reagents.clear_reagents()
	reagents.trans_to(returningitem, bitesize)
	returningitem.bitesize = bitesize/2
	user.put_in_hands(returningitem)
	if (reagents && reagents.total_volume)
		to_chat(user, "You take a [unitname] from the plate.")
	else
		to_chat(user, "You take the last [unitname] from the plate.")
		var/obj/waste = new trash(loc)
		if (loc == user)
			user.put_in_hands(waste)
		qdel(src)
/obj/item/reagent_containers/food/snacks/bowl/alfajores
	name = "alfajores"
	desc = "A plate of delicious vanilla sandwich cookies filled with dulche de leche and covered in coconut shavings. A sweet South American treat!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "alfajores_full"
	filling_color = "#c48c4c"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment = 12)
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("dulce de leche" = 5, "vanilla cookie" = 5, "coconut" = 2))

/obj/item/reagent_containers/food/snacks/bowl/alfajores/update_icon()
	switch(reagents.total_volume)
		if(1 to 3)
			icon_state = "alfajores_one"
		if(4 to 6)
			icon_state = "alfajores_half"
		if(7 to INFINITY)
			icon_state = "alfajores_full"
/obj/item/reagent_containers/food/snacks/bowl/belinas
	name = "belinas"
	desc = "Tiny little mini-pancakes with cream cheese and salmon. This dish originates in eastern Europe and has been popularized in the solarian world Sankt Frederick, especially in large gatherings and events."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "belinas_full"
	filling_color = "#c98151"
	trash = /obj/item/trash/plate
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein/cream_cheese = 8, /datum/reagent/nutriment/protein/seafood = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("pancake" = 4), /datum/reagent/nutriment/protein/cream_cheese = list("cream cheese" =5), /datum/reagent/nutriment/protein/seafood = list("salmon" = 5))

/obj/item/reagent_containers/food/snacks/bowl/belinas/update_icon()
	switch(reagents.total_volume)
		if(1 to 3)
			icon_state = "belinas_few"
		if(4 to 8)
			icon_state = "belinas_half"
		if(9 to INFINITY)
			icon_state = "belinas_full"
/obj/item/reagent_containers/food/snacks/bowl/clams_casino
	name = "silversun clams casino"
	desc = "A true silversun classic, clams on the halfshell with breadcrumbs, bacon, and bell peppers. Somehow landing right in the middle ring between average joe finger food and upper class fanciness."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "clamscasino"
	trash = /obj/item/trash/plate
	bitesize = 2
	filling_color = "#a5683f"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood/mollusc = 6, /datum/reagent/nutriment/protein = 2, /datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood/mollusc = list("buttery clams" = 15), /datum/reagent/nutriment/protein = list ("bacon" = 15), /datum/reagent/nutriment = list("breadcrumbs" = 10, "bell peppers" = 10))

/obj/item/reagent_containers/food/snacks/bowl/clams_casino/update_icon()
	switch(reagents.total_volume)
		if(1 to 3)
			icon_state = "clamscasino_half"
		if(4 to INFINITY)
			icon_state = "clamscasino"
/obj/item/reagent_containers/food/snacks/bowl/eggrolls_meat
	name = "meat eggrolls"
	desc = "Fried, crispy eggrolls full of meat, traditionally either pork or chicken, although other kinds exist around the spur. Contrary to popular belief, eggrolls are frequently made without any eggs, using rice paper or wheat based wraps instead."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "eggrolls_meat_full"
	filling_color = "#613e16"
	trash = /obj/item/trash/plate
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment/protein = 3, /datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("meat" = 5), /datum/reagent/nutriment = list("crunchy coating" = 5, "ginger" = 3))

/obj/item/reagent_containers/food/snacks/bowl/eggrolls_meat/update_icon()
	switch(reagents.total_volume)
		if(1 to 2)
			icon_state = "eggrolls_meat_one"
		if(3 to INFINITY)
			icon_state = "eggrolls_meat_full"
/obj/item/reagent_containers/food/snacks/bowl/eggrolls_vegetable
	name = "vegetable eggrolls"
	desc = "Fried, crispy eggrolls full of carrots, cabbage and ginger. Contrary to popular belief, eggrolls are frequently made without any eggs, using rice paper or wheat based wraps instead."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "eggrolls_veg_full"
	filling_color = "#b19445"
	trash = /obj/item/trash/plate
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("vegetables" = 5, "crunchy coating" = 5, "ginger" = 3))

/obj/item/reagent_containers/food/snacks/bowl/eggrolls_vegetable/update_icon()
	switch(reagents.total_volume)
		if(1 to 2)
			icon_state = "eggrolls_veg_one"
		if(3 to INFINITY)
			icon_state = "eggrolls_veg_full"
/obj/item/reagent_containers/food/snacks/bowl/fufus
	name = "fufu dumplings"
	desc = "These Eridanian dumplings are made from plantains, and while dense, they are not typically supposed to be served on their own, but rather as a side dish for various Eridanian soups."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "fufubowl"
	filling_color = "#eee0b1"
	bitesize = 3
	food_reagents = list(/datum/reagent/nutriment = 9)
	food_reagent_data = list(/datum/reagent/nutriment = list("plantains" = 10))

/obj/item/reagent_containers/food/snacks/bowl/fufus/update_icon()
	switch(reagents.total_volume)
		if(1 to 4)
			icon_state = "fufufew"
		if(5 to INFINITY)
			icon_state = "fufubowl"
/obj/item/reagent_containers/food/snacks/bowl/mozzarella_sticks
	name = "mozzarella sticks"
	desc = "Fried sticks of molten mozzarrella cheese hidden in a deep fried breaded coating. "
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "mozzarella_sticks"
	filling_color = "#fabe17"
	trash = /obj/item/trash/plate
	bitesize = 1
	food_reagents = list(/datum/reagent/nutriment/protein/cheese = 4, /datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment/protein/cheese = list("molten cheese" = 5), /datum/reagent/nutriment = list("crunchy coating" = 5))

/obj/item/reagent_containers/food/snacks/bowl/mozzarella_sticks/update_icon()
	switch(reagents.total_volume)
		if(1 to 3)
			icon_state = "mozzarella_sticks_half"
		if(4 to INFINITY)
			icon_state = "mozzarella_sticks"
/obj/item/reagent_containers/food/snacks/bowl/pop_shrimp_bowl
	name = "bowl of pop shrimp" //Popcorn shrimp were invented in the 70's (after the timeline divergence date) so I figured I'd call them something similar but different in this universe.
	desc = "A bowl of fried shrimp so small and crunchy you can just pop them right in your mouth!"
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "popshrimp_full"
	filling_color = "#be7017"
	trash = /obj/item/trash/snack_bowl
	bitesize = 1
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 5, /datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("crunchy fried shrimp" = 5), /datum/reagent/nutriment = list("seasoning" = 5))

/obj/item/reagent_containers/food/snacks/bowl/pop_shrimp_bowl/update_icon()
	switch(reagents.total_volume)
		if(1 to 3)
			icon_state = "popshrimp_half"
		if(4 to INFINITY)
			icon_state = "popshrimp_full"
/obj/item/reagent_containers/food/snacks/bowl/puffpuffs
	name = "puff-puff bowl"
	desc = "A bowl of puffy dough balls. Much like donut balls except pan fried, chewier, and often served savory, not just sweet. It originates in Nigeria, but this is the Eridani variant, which is made with ginger instead of pepper."
	bitesize = 4
	food_reagents = list(/datum/reagent/nutriment/ = 24)
	filling_color = "#bb8a41"

/obj/item/reagent_containers/food/snacks/bowl/puffpuffs/update_icon()
	switch(reagents.total_volume)
		if(1 to 8)
			icon_state = "puffpuffbowlfew"
		if(9 to INFINITY)
			icon_state = "puffpuffbowl"
/obj/item/reagent_containers/food/snacks/bunkerbuster
	name = "bunker buster sandwich"
	desc = "A renowned All-Xanu street food, the bunker buster is an open-faced egg sandwich with mustard, garam masala, mayo, and shredded cheese, served over naan bread. Born of necessity, it earned its name from the workers responsible for rebuilding Xanu Prime after the Interstellar War, who often bunked together in the underground complexes of Kshatragarh."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "bunkerbuster"
	filling_color = "#dacb47"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein/egg = 2, /datum/reagent/spacespice = 2)
	bitesize = 3
	food_reagent_data = list(/datum/reagent/nutriment = list("dijon mustard" = 2, "cheese" = 2, "fluffy bread" = 2))
/obj/item/reagent_containers/food/snacks/carian_stroganoff
	name = "carian stroganoff"
	desc = "Meaty mushrooms drenched in a creamy sauce. Caria has a variety of mushroom dishes, but the rich flavours of Carian stroganoff made it popular when brought to Moroz and to the rest of the Spur."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "carian_stroganoff"
	trash = /obj/item/trash/wooden_platter
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("creamy sauce" = 2, "savory spices" = 2), /datum/reagent/nutriment = list("fried mushrooms" = 4))
	bitesize = 3
	filling_color = "#986E55"

//New Hai Phong
/obj/item/reagent_containers/food/snacks/chetroinuoc
	name = "che troi nuoc"
	desc = "Traditional solarian dessert from New Hai Phong, these triangular sweet rice dumplings are filled with beans."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "chetroinuoc3"
	trash = /obj/item/trash/leaf
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/rice = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("sweet rice" = 4, "beans" = 2))
	bitesize = 2
	filling_color = "#bb9b9b"

/obj/item/reagent_containers/food/snacks/chetroinuoc/update_icon()
	var/percent_chetroinuoc = round((reagents.total_volume / 12) * 100)
	switch(percent_chetroinuoc)
		if(0 to 33)
			icon_state = "chetroinuoc1"
		if(34 to 66)
			icon_state = "chetroinuoc2"
		if(67 to INFINITY)
			icon_state = "chetroinuoc3"

// Europa
/obj/item/reagent_containers/food/snacks/chickenmomo
	name = "chicken momo"
	desc = "A plate of spiced and steamed chicken dumplings. The style originates from south Asia."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "momo"
	trash = /obj/item/trash/snacktray
	filling_color = "#edd7d7"
	center_of_mass = "x=15;y=9"
	food_reagents = list(/datum/reagent/nutriment = 9, /datum/reagent/nutriment/protein = 6, /datum/reagent/spacespice = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("buns" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/chipplate/churros
	name = "churros"
	desc = "Sweet, deep fried batter coated in powdered sugar. While this beloved dish originated in Europe, it became popular in cultures all around Earth long before Humanity took to the stars, and as such - today it can be found in many different cultures all across the spur. Despite this, it is sometimes attributed to Mictlani cuisine for whatever reason."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "churros"
	filling_color = "#a77339"
	trash = /obj/item/trash/chipbasket
	bitesize = 3
	food_reagents = list(/datum/reagent/nutriment = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("fried pastry dough" = 5, "cinnamon sugar" = 4))

/obj/item/reagent_containers/food/snacks/chipplate/churros/update_icon()
	switch(reagents.total_volume)
		if(1 to 3)
			icon_state = "churros_half"
		if(4 to INFINITY)
			icon_state = "churros"

/obj/item/reagent_containers/food/snacks/chipplate/churros/attack_hand(mob/user)
	SHOULD_CALL_PARENT(FALSE)
	var/obj/item/reagent_containers/food/snacks/returningitem = new vendingobject(loc)
	returningitem.reagents.clear_reagents()
	reagents.trans_to(returningitem, bitesize)
	user.put_in_hands(returningitem)
	if (reagents && reagents.total_volume)
		to_chat(user, "You take \a [unitname] from the plate.")
	else
		to_chat(user, "You take the last [unitname] from the plate.")
		var/obj/waste = new trash(loc)
		if (loc == user)
			user.put_in_hands(waste)
		qdel(src)
/obj/item/reagent_containers/food/snacks/churro
	name = "churro"
	desc = "A classic sweet fried batter stick found anywhere from carnival booths to higher end restaurants."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "churro"
	filling_color = "#a77339"
	center_of_mass = "x=15;y=9"
	bitesize = 1

/obj/item/reagent_containers/food/snacks/churro/on_reagent_change()
	if(reagents.has_reagent(/datum/reagent/condiment/syrup_chocolate))
		if(bitecount>=1)
			icon_state = "churro_bitten"
		else
			name = "chocolate dipped churro"
			desc = "The sweets just keep getting sweeter!"
			icon_state = "churro_chocolate"

	else if(reagents.has_reagent(/datum/reagent/condiment/syrup_caramel))
		if(bitecount>=1)
			icon_state = "churro_bitten"
		else
			name = "caramel dipped churro"
			desc = "A classic snack with a classic dip."
			icon_state = "churro_caramel"
	else if(bitecount>=1)
		icon_state = "churro_bitten"
/obj/item/reagent_containers/food/snacks/clam_casino
	name = "clam casino"
	desc = "Buttery, crunchy, fancy without being hoity toity, nothing says nouveau riche like clams casino"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "clam_casino"
	filling_color = "#c98151"
/obj/item/reagent_containers/food/snacks/crab_legs
	name = "steamed crab legs"
	desc = "Crab legs steamed and buttered to perfection. One day when the boss gets hungry..."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "crablegs"

	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/protein/seafood = 6, /datum/reagent/sodiumchloride = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("savory butter" = 2))
	bitesize = 2
	trash = /obj/item/trash/plate
	filling_color = "#FFA8E5"
/obj/item/reagent_containers/food/snacks/crabmeat
	name = "crab legs"
	desc = "... Coffee? Is that you?"
	icon = 'icons/obj/cooking/food/meat.dmi'
	icon_state = "crabmeat"
	bitesize = 1

	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 2)
/obj/item/reagent_containers/food/snacks/crimson_lime
	name = "crimson lime"
	desc = "Possibly named after the presidential crimson house of Suwong, the Konyanger city this dessert originates from, or possibly named after the hint of chili that's mixed into this dessert. Crimson fruit are typically various jungle or citrus fruits coated in dark chili chocolate. It typically favors fruit that is less aggressively sweet so the opposite flavors can play off of each other without overpowering one another."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "crimson_lime"
	filling_color = "#2d460d"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment/ = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("lime" = 5, "chocolate" = 5, "chili" = 2))
/obj/item/reagent_containers/food/snacks/crozets
	name = "naya khyber crozets"
	desc = "The official dish of the Xanan city of Foy-Nijlen, this is typically a sort of buckwheat pasta served in a spicy tomato-basil sauce alongside the city's usual seafoods, like penguin or shellfish. Tradition dictates this to be served in a stoneware bowl, but it is often an accepted casualty of interstellar travel."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "crozets"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein/seafood = 2, /datum/reagent/spacespice = 2, )
	food_reagent_data = list(/datum/reagent/nutriment = list("buckwheat pasta" = 3, "spicy tomato bisque" = 3))
/obj/item/reagent_containers/food/snacks/custardbun
	name = "custard bun"
	desc = "A soft, fluffy flour bun also known as baozi. This one is filled with an egg custard."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "meatbun"
	filling_color = "#ebedc2"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein/egg = 2, /datum/reagent/nutriment/protein = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("buns" = 2, "spices" = 2))
	bitesize = 6
/obj/item/reagent_containers/food/snacks/deepdive
	name = "deep dive"
	desc = "A traditional savory stacked layer dish from Europa, made of fish pastes, cream cheese, seaweed on top, and occasionaly some sauce, served in a transparent deep dish."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "deepdive"
	trash = /obj/item/trash/deepdive
	filling_color = "#006666"
	food_reagents = list(/datum/reagent/nutriment/ = 3, /datum/reagent/nutriment/protein/seafood = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("nori" = 3, "cream cheese" = 2))

// Biesel
/obj/item/reagent_containers/food/snacks/dodo_ikire
	name = "dodo ikire"
	desc = "Originally a Nigerian dish, dodo ikire is traditionally made of over-ripe plantains fried in palm oil with crushed chili, sometimes with onion or ginger for additional flavoring. an Eridanian favorite!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "dodo"
	filling_color = "#331d13"
	food_reagents = list(/datum/reagent/nutriment/ = 5, /datum/reagent/capsaicin = 2)
	bitesize = 2
	trash = /obj/item/trash/plate
	food_reagent_data = list(/datum/reagent/nutriment = list("plantains" = 5, "chili" = 3, "zest" = 2))

/obj/item/reagent_containers/food/snacks/dodo_ikire/update_icon()
	var/percent_dodo = round((reagents.total_volume / 7) * 100)
	switch(percent_dodo)
		if(0 to 49)
			icon_state = "dodo_half"
		if(50 to INFINITY)
			icon_state = "dodo"
/obj/item/reagent_containers/food/snacks/eggroll_meat
	name = "meat eggroll"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	desc = "A crunchy eggroll full of meat and ginger."
	icon_state = "eggroll_meat"
	filling_color = "#613e16"
/obj/item/reagent_containers/food/snacks/eggroll_vegetable
	name = "vegetable eggroll"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	desc = "A crunchy eggroll full of crispy veggies."
	icon_state = "eggroll_veg"
	filling_color = "#b19445"
/obj/item/reagent_containers/food/snacks/elata
	name = "elata"
	desc = "An overwhelmingly sweet and photogenic Cytherean dessert with a berry flavored shell, a thick, creamy interior and a dulce de leche core. Too sweet for some, absolute decedance for those who can handle it."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "elata"
	filling_color = "#d872be"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment/ = 3, /datum/reagent/nutriment/glucose = 2, /datum/reagent/drink/milk/cream = 3, /datum/reagent/drink/ice = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("dulche de leche" = 5, "sweet cream" = 4, "wafer" = 3, "pink attitude" = 3))

/obj/item/reagent_containers/food/snacks/elata/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_elata = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_elata)
		if(0 to 90)
			icon_state = "elata_half"
		if(91 to INFINITY)
			icon_state = "elata"
/obj/item/reagent_containers/food/snacks/elotes
	name = "elotes"
	desc = "Grilled mexican sweet corn with chili powder, mayonnaise, cheese, sour cream, and seasonings."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "elotes"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("corn" = 5, "zesty seasoning" = 3, "lime" = 3), /datum/reagent/nutriment/protein = list("cheese" = 5))
	bitesize = 2
	filling_color = "#d8ab18"

// Dominia
/obj/item/reagent_containers/food/snacks/embassy_strips
	name = "embassy strips"
	desc = "A fairly fancy Cytherian dish with clear inspiration in Asian and Konyanger cuisine, it offers strips of fish in vinigrette sauce, soy jelly cubes with dyn coating, ginger and mayonnaise."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "embassy"
	bitesize = 2
	filling_color = "#f0eaca"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 5, /datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("lemony seasoned fish" = 5), /datum/reagent/nutriment = list("soy jelly" = 5, "mayonnaise" = 5, "mint" = 4))

/obj/item/reagent_containers/food/snacks/embassy_strips/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_embassy = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_embassy)
		if(0 to 50)
			icon_state = "embassy_half"
		if(51 to INFINITY)
			icon_state = "embassy"
/obj/item/reagent_containers/food/snacks/filet_cabaret
	name = "filet cabaret"
	desc = "A fancy Cytherian dish of braised, slow cooked, buttery prime tenderloin soaked in red wine and herbs. Just like the true 5-star dish it is, it is fancy, it is delicious, and it is so abhorrently tiny there's no way you'll feel like you ate anything. If you have to ask how much it costs, you can't afford it."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "filet_cabaret"
	bitesize = 2
	filling_color = "#61391e"
	food_reagents = list(/datum/reagent/nutriment/protein = 1, /datum/reagent/nutriment = 1, /datum/reagent/ethanol/wine/assunzione = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("fanciness" =5), /datum/reagent/nutriment/protein = list("juicy meat" = 5, "herbs" = 5))
/obj/item/reagent_containers/food/snacks/fire_loaf
	name = "fire loaf"
	desc = "A very spicy Galatean dish, traditionally made with synthmeat marinated in a special kelotane-infused mixture to give the dish it's strong color and help balance out the spicyness of the dish, as well as the chili peppers it is served with. Most cultures would just use dairy products to balance out a dish's spicyness. But most cultures aren't Galatea." //Does Kelotane even affect spicyness? Probably not. But it's good marketing.
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "fireloaf"
	trash = /obj/item/trash/plate
	bitesize = 2
	filling_color = "#8f2106"
	food_reagents = list(/datum/reagent/nutriment/protein = 5, /datum/reagent/medicine/kelotane = 3, /datum/reagent/capsaicin = 5)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("spicy meat" = 5, "chili" = 4, "onion" = 3, "unusual flavoring" = 3))

/obj/item/reagent_containers/food/snacks/fire_loaf/update_icon()
	var/expected_initial_reagent_volume
	for(var/k in src.food_reagents)
		expected_initial_reagent_volume += food_reagents[k]
	var/percent_fire_loaf = round((reagents.total_volume / expected_initial_reagent_volume) * 100)
	switch(percent_fire_loaf)
		if(0 to 49)
			icon_state = "fireloaf_half"
		if(50 to INFINITY)
			icon_state = "fireloaf"

//Sankt Frederick
/obj/item/reagent_containers/food/snacks/friedrice
	name = "fried rice"
	desc = "A less-boring dish of less-boring rice!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "friedrice"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#FFFBDB"
	center_of_mass = "x=17;y=11"
	food_reagent_data = list(/datum/reagent/nutriment = list("soy" = 2,))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/fufu
	name = "fufu dumpling"
	desc = "A big plantain dumpling meant to be dipped or eaten alongside soup."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "fufuone"
	bitesize = 2
	filling_color = "#eee0b1"
/obj/item/reagent_containers/food/snacks/greencurry
	name = "green curry"
	desc = "A bowl of creamy green curry with tofu, hot peppers and rice. This one looks spicy!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "greencurry"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#58b76c"
	center_of_mass = "x=16;y=8"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/nutriment/protein/tofu = 5, /datum/reagent/spacespice = 2, /datum/reagent/capsaicin = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("rice" = 2, "curry" = 4, "tofu" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/hakhmaparm
	name = "hakhma parm hero"
	desc = "A fried hakhma cutlet, served on a toasted hoagie roll with cheese and tomato sauce. The unofficial sandwich of Horner Station."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "parmsandwich"
	filling_color = "#d47d2b"
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 4)
	bitesize = 3
	food_reagent_data = list(/datum/reagent/nutriment = list("cheese" = 3, "tomato sauce" = 3), /datum/reagent/nutriment/protein = list("chicken" = 4))
/obj/item/reagent_containers/food/snacks/hash_browns
	name = "hash browns"
	desc = "diner-style, thinly-sliced, fried potatoes. so greasy they might as well be singing about cars."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "hashbrowns"

	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/triglyceride/oil/corn = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("crunchy potatoes" = 10))
	bitesize = 2
	filling_color = "#bb8432"
/obj/item/reagent_containers/food/snacks/imperial_pot
	name = "imperial pot"
	desc = "A massive wooden pot of morozian seafood and rice, traditionally served in dominian feasts and festivals. It is a communal dish shared among friends, family and neighbors. Grab a bowl, you're not finishing this one by yourself."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "imperialpotfull"
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list ("seafood" = 10), /datum/reagent/nutriment = list("rice" = 10, "potatoes" = 8, "vegetables" = 6))
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 20, /datum/reagent/nutriment/rice = 20, /datum/reagent/nutriment = 20, /datum/reagent/drink/juice/lemon = 20, /datum/reagent/spacespice = 5, /datum/reagent/medicine/dylovene = 5)
	filling_color = "#d4b756"
	center_of_mass = "x=16;y=10"
	bitesize = 3
	trash = /obj/item/trash/imperial_pot_empty

/obj/item/reagent_containers/food/snacks/imperial_pot/update_icon()
	var/percent_chetroinuoc = round((reagents.total_volume / 10) * 100)
	switch(percent_chetroinuoc)
		if(0 to 1)
			icon_state = "imperialpotempty"
		if(2 to INFINITY)
			icon_state = "imperialpotfull"
/obj/item/reagent_containers/food/snacks/imperial_scallops
	name = "imperial scallops"
	desc = "Saltwater boiled dominian scallops. While originally this dish was served with just a few herbs, newer iterations add an abundance of flavor to show the dish and the Dominian culture's lavishness."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "imperialscallops"
	trash = /obj/item/trash/plate
	bitesize = 2
	filling_color = "#dbb06f"
	food_reagents = list(/datum/reagent/nutriment/protein/seafood/mollusc = 6, /datum/reagent/nutriment = 2, /datum/reagent/water = 5, /datum/reagent/sodiumchloride = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood/mollusc = list("pillowy scallops" = 10, "salt" = 5), /datum/reagent/nutriment = list("butter" = 10))
/obj/item/reagent_containers/food/snacks/jadrica
	name = "jadrica"
	desc = "A high-end dominian dish from Novi Jadran made of slow cooked braised beef, cloves, carrots and bacon. It is a very complex and difficult dish to make properly - A task usually only succeeded by the most skilled, high-end chefs. In a time crunch, enzymes can be used to speed along the slow cooking process."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "jadrica"
	trash = /obj/item/trash/wooden_platter
	food_reagents = list(/datum/reagent/nutriment/protein = 8, /datum/reagent/nutriment = 4, /datum/reagent/nutriment/triglyceride = 4, /datum/reagent/spacespice = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("braised beef" = 10, "bacon" = 10), /datum/reagent/nutriment = list("cloves" = 5, "vinegar" = 5))
	bitesize = 3
	filling_color = "#49251b"
/obj/item/reagent_containers/food/snacks/jambalaya
	name = "jambalaya"
	desc = "A Creole/Cajun-American dish popularized in Louisiana with origins in Africa and Asia. It is a flavorful mixture of seafood, meats, rice, spices and vegetables. A real celebration of all that is food."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "jambalaya"
	trash = /obj/item/trash/shakshouka
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment = 6)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("chicken" = 5, "shrimp" = 5, "sausage" = 4), /datum/reagent/nutriment = list("rice" = 5, "rich spicy flavors" = 5))
	filling_color = "#c06917"

/obj/item/reagent_containers/food/snacks/jambalaya/update_icon()
	var/percent_jambalaya = round((reagents.total_volume / 12) * 100)
	switch(percent_jambalaya)
		if(0 to 50)
			icon_state = "jambalaya_half"
		else
			icon_state = "jambalaya"
/obj/item/reagent_containers/food/snacks/lady_lulaine_slice
	name = "lady lulaine slice"
	desc = "A Silversun classic, this dessert is somewhere between a frozen custard, ice cream cake, and berry pie. It is often photographed next to a cocktail with a sunset or a sunrise behind it."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "ladylulaine_slice"
	filling_color = "#dbddff"
	trash = /obj/item/trash/plate
/obj/item/reagent_containers/food/snacks/meatbun
	name = "meat bun"
	desc = "A soft, fluffy flour bun also known as baozi. This one is filled with a spiced meat filling."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "meatbun"
	filling_color = "#edd7d7"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("buns" = 2, "spices" = 2))
	bitesize = 5
/obj/item/reagent_containers/food/snacks/minerpie
	name = "miner's pie"
	desc = "A Himean traditional recipe, consisting mainly of mushrooms, meat, and gravy, served inside a crisp pastry crust. Could feed you for a thousand years."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "minerpie"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 4)
	bitesize = 3
	food_reagent_data = list(/datum/reagent/nutriment = list("savory gravy" = 2, "vegetables" = 2, "pastry" = 2))
/obj/item/reagent_containers/food/snacks/moroz_flatbread
	name = "morozian flatbread"
	desc = "One of the fundamental dishes of the Dominian Empire, also known as Imperial flatbread."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "moroz_flatbread"
	bitesize = 2
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 10)
	food_reagent_data = list(/datum/reagent/nutriment = list("bread" = 3))
	filling_color = "#B89F61"
/obj/item/reagent_containers/food/snacks/mozzarella_stick
	name = "mozzarella stick"
	desc = "A cheese stick by any other name would taste as savory."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "mozzarella_stick"
	filling_color = "#fabe17"
/obj/item/reagent_containers/food/snacks/paneer_gadpathur //Made to commemorate the most amazing dish from a place that closed down, RIP Captain Curry!
	name = "paneer gadpathur"
	desc = "A moderately spicy Gadpathurian curry made with large cubes of Paneer cheese, rice, sour cream, lentil daal and spicy sauces. Unlike Indian Paneer cheese, Gadpathurian Paneer is chewy, having an almost chicken-like texture. Traditionally the dish was made with a local plant called agnadi gola, but as it was rendered nearly extinct in the devestation from the interstellar war, the dish is now more commonly made with a mixture of hot peppers, tomato sauce and turmeric."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "paneer"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#d47d2b"
	food_reagents = list(/datum/reagent/nutriment = 10)
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("paneer cheese" = 5, "rice" = 5, "spices" = 5, "sour cream" = 3))

/obj/item/reagent_containers/food/snacks/paneer_gadpathur/update_icon()
	var/percent_lasagna_meat_slice = round((reagents.total_volume / 10) * 100)
	switch(percent_lasagna_meat_slice)
		if(0 to 69)
			icon_state = "paneer_half"
		if(70 to INFINITY)
			icon_state = "paneer"

//Galatea
/obj/item/reagent_containers/food/snacks/pazillo
	name = "pazillo"
	desc = "A simple handheld pastry that originates from Assunzione, this is a calzone filled with a mixture of ground chickpeas, onions and tomatoes mixed together. It is sometimes served with olive oil, artichoke spread, or garlic sauce, but can also be eaten on it's own. It's tradtionally considered street food, but can occasionally be found in proper restaurants."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "pazillo"
	filling_color = "#5c802e"
	food_reagents = list(/datum/reagent/nutriment/ = 8)
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("dough" = 5, "chickpeas" = 3, "onion" = 3, "tomato" = 3))


/obj/item/reagent_containers/food/snacks/pazillo/update_icon()
	var/percent_pazillo = round((reagents.total_volume / 8) * 100)
	switch(percent_pazillo)
		if(0 to 50)
			icon_state = "pazillo_small"
		if(51 to 95)
			icon_state = "pazillo_bitten"
		if(96 to INFINITY)
			icon_state = "pazillo"

//Luna
/obj/item/reagent_containers/food/snacks/pop_shrimp
	name = "pop shrimp"
	desc = "A handful of crunchy, fried shrampies!"
	icon = 'icons/obj/cooking/food/fryer.dmi'
	icon_state = "popshrimp"
	bitesize = 10
	filling_color = "#be7017"
/obj/item/reagent_containers/food/snacks/porkbowl
	name = "pork bowl"
	desc = "A bowl of fried rice with cuts of meat."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "porkbowl"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#FFFBDB"
	bitesize = 2

	food_reagents = list(/datum/reagent/nutriment/rice = 6, /datum/reagent/nutriment/protein = 4)
/obj/item/reagent_containers/food/snacks/puffpuff
	name = "puff-puff"
	desc = "A nice, puffy, puff-puff. Mmmm, fried dough. You can feel your arteries clogging already!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "puffpuff"
	bitesize = 2
	filling_color = "#bb8a41"
/obj/item/reagent_containers/food/snacks/redcurry
	name = "red curry"
	desc = "A bowl of creamy red curry with meat and rice. This one looks savory."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "redcurry"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#f73333"
	center_of_mass = "x=16;y=8"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/nutriment/protein = 7, /datum/reagent/spacespice = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("rice" = 4, "curry" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/risotto
	name = "risotto"
	desc = "A creamy, savory rice dish from southern Europe, typically cooked slowly with wine and broth. This one has bits of mushroom."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "risotto"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#edd7d7"
	center_of_mass = "x=15;y=9"
	food_reagents = list(/datum/reagent/nutriment = 9, /datum/reagent/nutriment/protein = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("rich" = 2, "spices" = 2, "mushroom" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/roast_chicken_slice
	name = "roast chicken slice"
	desc = "A slice of juicy roasted chicken with potatoes. Get ready to loosen your belt!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "roast_chicken_slice"
	trash = /obj/item/trash/plate
	filling_color = "#9b5e2c"
/obj/item/reagent_containers/food/snacks/seafoodplatter
	name = "north sixty sea platter"
	desc = "While it lacks a traditional 'recipe', the North Sixty Sea Platter is a Xanan seafood platter focused on fresh, local seafood- fried, grilled, stewed, or raw- caught north of sixty degrees latitude. While there is no ocean on the Horizon, a faithful recreation of the famous side sauce can help adhere a few, more alien ingredients."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "seafoodplatter"
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/protein/seafood = 4, /datum/reagent/nutriment/protein/seafood/mollusc = 4)
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("malted vinegar" = 1, "creamy garlic sauce" = 1))
/obj/item/reagent_containers/food/snacks/sliceable/lady_lulaine
	name = "lady lulaine"
	desc = "This rich and creamy berry-coated dessert was invented in a small coastal town on Silversun. It's very tricky to get it stable enough to not collapse under it's own weight. What are you waiting for? Slice it up!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "ladylulaine"
	slice_path = /obj/item/reagent_containers/food/snacks/lady_lulaine_slice
	trash = /obj/item/trash/plate
	slices_num = 5
	filling_color = "#dbddff"
	food_reagents = list(/datum/reagent/nutriment = 15, /datum/reagent/drink/juice/berry = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("custard" = 10, "blueberries" = 10, "tangy berries" = 5))
/obj/item/reagent_containers/food/snacks/sliceable/roast_chicken
	name = "roast chicken"
	desc = "Roasted and stuffed chicken surrounded by potatoes, all ready for the carving! Dibs on the drumsticks!"
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "roast_chicken"
	slice_path = /obj/item/reagent_containers/food/snacks/roast_chicken_slice
	slices_num = 6
	trash = /obj/item/trash/plate //Yes, this isn't the "trash" kind of plate. It's a big dish, so it's served on a large serving plate.
	filling_color = "#9b5e2c"
	food_reagents = list(/datum/reagent/nutriment/protein = 24, /datum/reagent/nutriment = 12, /datum/reagent/soporific = 3)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("chicken" = 6), /datum/reagent/nutriment = list("potatoes" = 5, "stuffing" = 5))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/soup/brudet
	name = "morozian brudet"
	desc = "The most popular dish from the Dominian Empire, this stew is a staple of Imperial cuisine."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "brudet"
	food_reagent_data = list(/datum/reagent/nutriment = list("hot stew" = 3, "spices" = 1, "vegetables" = 1, "fish" = 2))
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/water = 5)
/obj/item/reagent_containers/food/snacks/stafylia_gyro
	name = "stafylia gyro"
	desc = "The authentic Assunzione fast food, accept no substitutes. Sliced meat traditionally cooked on a vertical rotisserie, and served in a pita with a salad and most importantly, a sweet jam made from much regarded Assunzione grape."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "stafylia_gyro"
	food_reagents = list(/datum/reagent/nutriment/protein = 6, /datum/reagent/nutriment = 4, /datum/reagent/nutriment/triglyceride = 2, /datum/reagent/spacespice = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("jam" = 5, "salad" =5), /datum/reagent/nutriment/protein = list("seasoned meat" = 5))
	bitesize = 3
	filling_color = "#695753"
/obj/item/reagent_containers/food/snacks/steakxanu
	name = "steak xanu"
	desc = "The official dish of the city of Nouvelle-Rochelle, capital of the All-Xanu Republic. A piece of steak, marinated in a warm broth mixture before being pan-fried in ghee and spices and topped with a rich cream sauce."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "steakxanu"
	filling_color = "#dacb47"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein = 4, /datum/reagent/spacespice = 2)
	bitesize = 3
	food_reagent_data = list(/datum/reagent/nutriment = list("creamy sauce" = 2, "savory spices" = 2), /datum/reagent/nutriment/protein = list("tender steak" = 6))
/obj/item/reagent_containers/food/snacks/steelworkersandwich
	name = "steelworker's sandwich"
	desc = "Popular in the foundries of Rautakaivos Kaupunki, this is a helping of grilled meat buried under coleslaw, french fries, deli mustard, and pickled tomatoes, typically served on a mushroom roll."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "steelworkersandwich"
	filling_color = "#d47d2b"
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 4)
	bitesize = 3
	food_reagent_data = list(/datum/reagent/nutriment = list("mustard" = 2, "french fries" = 2, "coleslaw" = 2))

//Gadpathur
/obj/item/reagent_containers/food/snacks/sweet_chili_chicken
	name = "sweet chili chicken"
	desc = "Konyanger style chicken bursting with flavor served over a bed of rice, covered in sesame and green onions with a healthy helping of sweet chili sauce. A little bit spicy, a little bit sweet, a little bit connected to it's roots in Asia, and a little bit modern. In other words - Very Konyang."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "sweetchilichicken"
	filling_color = "#C97F02"
	trash = /obj/item/trash/bowl_small
	food_reagents = list(/datum/reagent/nutriment/protein = 4, /datum/reagent/nutriment = 1, /datum/reagent/nutriment/rice = 3, /datum/reagent/capsaicin = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("rice" = 4), /datum/reagent/nutriment/protein = list("sweet and spicy chicken" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/takoyaki
	name = "takoyaki"
	desc = "It's notoriously impossible to get good, authentic Takoyaki in space. While batter, green onions and mayonnaise are reasonably accessible - good squid meat or pickled ginger are a bit more difficult. Not to mention, fried Bonito fish shavings, Takoyaki sauce, or the special round pans used to make Takoyaki in the firstplace are all downright impossible unless you're in an area with a very large Japanese or Konyanger population. As such - if you get Takoyaki anywhere else, be cautious and expect substitutions."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "takoyaki"
	filling_color = "#C97F02"
	trash = /obj/item/trash/chipbasket
	food_reagents = list(/datum/reagent/nutriment/protein/seafood = 5, /datum/reagent/nutriment = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("fried batter" = 4), /datum/reagent/nutriment/protein/seafood = list("gooey squid" = 5, "umami" = 4))
	bitesize = 2

// Mictlani
/obj/item/reagent_containers/food/snacks/traumwurst
	name = "traumwurst"
	desc = "Hearty pork sausages slathered with creamy eggplant sauce and served with a side of fried mushrooms, Traumwurst is served in many fine dining experiences across Luna, and one of very few dishes that can really be called Lunarian in origin. It was originally called Weltraumwurst (Space Sausage), but it was soon shortened to Traumwurst (Dream Sausage)."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "traumwurst"
	trash = /obj/item/trash/plate
	food_reagents = list(/datum/reagent/nutriment/protein = 7, /datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("pork" = 5), /datum/reagent/nutriment = list("eggplant sauce" = 5, "fried mushrooms" = 4))
	bitesize = 3
	filling_color = "#daad84"

/obj/item/reagent_containers/food/snacks/traumwurst/update_icon()
	var/percent_traumwurst = round((reagents.total_volume / 10) * 100)
	switch(percent_traumwurst)
		if(0 to 49)
			icon_state = "traumwurst_half"
		if(50 to INFINITY)
			icon_state = "traumwurst"

// Xanu Prime
/obj/item/reagent_containers/food/snacks/veggiemomo
	name = "veggie momo"
	desc = "A plate of spiced and steamed vegetable dumplings. The style originates from south Asia."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "momo"
	trash = /obj/item/trash/snacktray
	filling_color = "#edd7d7"
	center_of_mass = "x=15;y=9"
	food_reagent_data = list(/datum/reagent/nutriment = list("buns" = 2, "cabbage" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/voidsman_stew
	name = "voidsman's stew"
	desc = "Fried fish balls in a light sauce. This dish predates the Imperial liberation of Sun Reach, being originally known as a 'freebooter stew'. The name was changed by the Viceroy's orders to honor those who died fighting the pirate lords."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "voidsman_stew"
	trash = /obj/item/trash/wooden_platter
	food_reagents = list(/datum/reagent/nutriment/protein = 8, /datum/reagent/nutriment = 4, /datum/reagent/nutriment/triglyceride = 4, /datum/reagent/spacespice = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("hot stew" = 3, "spices" = 1, "vegetables" = 1, "fish" = 2))
	bitesize = 3
	filling_color = "#4D2009"
/obj/item/reagent_containers/food/snacks/xanuvindaloo
	name = "paaskraan vindaloo"
	desc = "Traditionally made with the meat of the Paaskraan, a waterfowl native to Xanu Prime, this version uses chicken, instead. Unlike a typical vindaloo, paaskraani vindaloo only adds the meat at the end, after pan-frying it to a crunchy crisp in a sweet vanilla sauce. Served over rice, this is the official dish of Paastad."
	icon = 'icons/obj/cooking/food/cultural/human.dmi'
	icon_state = "xanuvindaloo"
	bitesize = 2
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein = 4, /datum/reagent/spacespice = 2, )
	food_reagent_data = list(/datum/reagent/nutriment = list("vanilla" = 2, "fresh herbs" = 2), /datum/reagent/nutriment/protein = list("sweet-and-savory chicken" = 4))

// Himeo
