// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\processed.dm

/obj/item/reagent_containers/food/snacks/cookiesnack
	name = "miniature cookie"
	desc = "These are a lot smaller than you've imagined. They don't even deserve to be dunked in milk."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "cookie_mini"
	slot_flags = SLOT_EARS
	filling_color = "#DBC94F"

	food_reagents = list(/datum/reagent/nutriment = 0.5)
	food_reagent_data = list(/datum/reagent/nutriment =  list("sweetness" = 1, "stale cookie" = 2, "childhood disappointment" = 1))
	bitesize = 1
/obj/item/reagent_containers/food/snacks/foy
	name = "foy biscuit"
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "cookie_foy"
	desc = "Tea's favorite cookie."
	food_reagents = list(/datum/reagent/nutriment = 0.5)
	food_reagent_data = list(/datum/reagent/nutriment = list("light cocoa" = 2))
	bitesize = 1

//Dominia Snacks?!
//By the Goddess, pass the Algae chips I'm on a killstreak in Reign of Steel
/obj/item/reagent_containers/food/snacks/hv_dinner
	name = "\improper quick-e-meals HV dinner"
	desc = "These used to be called TV dinners for the longest time even after the invention of holovision. They finally rebranded them a few years ago. The instructions read: 'Heat package in microwave for 2 minutes before opening.' It's still cold."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "hv_dinner_box"
	trash = /obj/item/trash/microwave_package
	filling_color = "#805532"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein = 3, /datum/reagent/drink/ice = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("regret" = 5), /datum/reagent/nutriment/protein = list("poor life choices" = 5))
/obj/item/reagent_containers/food/snacks/hv_dinner_prepared
	name = "\improper quick-e-meals HV dinner"
	desc = "Some kind of meat, a thing of mashed potatoes, and some peas with small chunks of carrot mixed in, everything you need to convince yourself that this is a balanced meal and you're definitely a functional adult."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "hv_dinner"
	trash = /obj/item/trash/microwave_package
	filling_color = "#805532"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("mashed potatoes" = 5, "peas" = 5), /datum/reagent/nutriment/protein = list("some kind of protein" = 6))

/obj/item/reagent_containers/food/snacks/hv_dinner_prepared/update_icon()
	var/percent_hvdinner = round((reagents.total_volume / 7) * 100)
	switch(percent_hvdinner)
		if(0 to 49)
			icon_state = "hv_dinner_half"
		else
			icon_state = "hv_dinner"
/obj/item/reagent_containers/food/snacks/instant_mac
	name = "mac and cheeze"
	desc = "Is it a typo? Is it just a cool way to brand your product? Is it a legal distinction from anything that can be legally referred to as cheese in Tau Ceti? You decide! It seems someone already prepared this one."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "mac_pack_open"
	filling_color = "#E8C31E"
	trash = /obj/item/trash/mac_cheeze
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein/cheese = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 5), /datum/reagent/nutriment/protein/cheese = list("cheezy flavoring" = 5))
/obj/item/reagent_containers/food/snacks/instant_mac_fiery
	name = "fiery hot mac and cheeze"
	desc = "Oh wow, that is red. That is very, very red. Is it supposed to be this neon shade red? Everything about this screams that you shouldn't eat it... You're absolutely going to eat it, aren't you?"
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "mac_fiery_open"
	filling_color = "#e40000"
	trash = /obj/item/trash/mac_fiery
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/capsaicin = 2, /datum/reagent/nutriment/protein/cheese = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("pasta" = 5), /datum/reagent/nutriment/protein/cheese = list("delicious pain" = 5))
/obj/item/reagent_containers/food/snacks/meatsnack
	name = "mo'gunz meat pie"
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "meatsnack"
	item_state = "chips"
	desc = "Made from stok meat, packed into a crispy crust."
	trash = /obj/item/trash/meatsnack
	filling_color = "#631212"
	bitesize = 5
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/protein = 12, /datum/reagent/sodiumchloride = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("pie crust" = 2))
/obj/item/reagent_containers/food/snacks/packaged_microwave_fiery_mac_and_cheeze
	name = "microwave fiery hot mac and cheeze"
	desc = "The fire adorning the package invites you to get ready for delicious pain. It hasn't been prepared yet, though."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "mac_fiery"
	trash = /obj/item/trash/mac_fiery
	filling_color = "#e40000"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/capsaicin = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("uncooked pasta" = 5, "mouth pain powder" = 5))

/obj/item/reagent_containers/food/snacks/packaged_microwave_fiery_mac_and_cheeze/update_icon()
	var/percent_mac_fiery = round((reagents.total_volume / 7) * 100)
	switch(percent_mac_fiery)
		if(0 to 95)
			icon_state = "mac_fiery_open"
		if(96 to INFINITY)
			icon_state = "mac_fiery"
/obj/item/reagent_containers/food/snacks/packaged_microwave_mac_and_cheeze
	name = "microwave mac and cheeze"
	desc = "Is it a typo? Is it just a cool way to brand your product? Is it a legal distinction from anything that can be legally referred to as cheese in Tau Ceti? You decide! Instructions: Add 5u. of water and heat up for 2 minutes in the microwave. This hasn't been prepared yet."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "mac_pack"
	trash = /obj/item/trash/mac_cheeze
	filling_color = "#E8C31E"
	food_reagents = list(/datum/reagent/nutriment = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("uncooked pasta" = 5, "dry cheeze powder" = 5))

/obj/item/reagent_containers/food/snacks/packaged_microwave_mac_and_cheeze/update_icon()
	var/percent_mac_cheeze = round((reagents.total_volume / 5) * 100)
	switch(percent_mac_cheeze)
		if(0 to 90)
			icon_state = "mac_pack_open"
		else
			icon_state = "mac_pack"
/obj/item/reagent_containers/food/snacks/popcorn/caramel
	name = "caramel popcorn"
	desc = "Salty and sweet, gets stuck in your teeth while also ruining them! Yum!"
	icon_state = "popcorn_caramel"
	bitesize = 0.4
	food_reagent_data = list(/datum/reagent/nutriment = list("caramel" = 3, "popcorn" = 3))
/obj/item/reagent_containers/food/snacks/popcorn/cheese
	name = "cheese popcorn"
	desc = "For the absolutely cheesiest movies."
	icon_state = "popcorn_cheese"
	bitesize = 0.4
	food_reagent_data = list(/datum/reagent/nutriment = list("cheese" = 3, "popcorn" = 3))
/obj/item/reagent_containers/food/snacks/popcorn/chocolate
	name = "chocolate popcorn"
	desc = "Cocoacorn, if you will."
	icon_state = "popcorn_chocolate"
	bitesize = 0.4
	food_reagent_data = list(/datum/reagent/nutriment = list("chocolate" = 3, "popcorn" = 3))
/obj/item/reagent_containers/food/snacks/quick_curry
	name = "\improper quick-e-meals mild curry"
	desc = "A microwave curry dish boasting a mixture of rice and curry with a spiciness rating of 'mild'. The instructions recommend heating it up for 2 minutes without removing it from the packaging."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "curry_box"
	trash = /obj/item/trash/microwave_package
	filling_color = "#ad6a32"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/drink/ice = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("frozen solid rice" = 10, "regrets" = 8))
/obj/item/reagent_containers/food/snacks/quick_curry_prepared
	name = "\improper quick-e-meals mild curry"
	desc = "A fair amount of rice with sitting in a disposable container with a small bit of brown sauce sitting next to it, separated. There's mysterious chunks floating around in the sauce, but it's okay. According to the picture on the box, they're supposed to be there."
	icon = 'icons/obj/cooking/food/processed.dmi'
	icon_state = "curry"
	trash = /obj/item/trash/microwave_package
	filling_color = "#ad6a32"
	food_reagents = list(/datum/reagent/nutriment = 7)
	food_reagent_data = list(/datum/reagent/nutriment = list("rice" = 5, "mild curry sauce" = 5, "probably potatoes" = 3))

/obj/item/reagent_containers/food/snacks/quick_curry_prepared/update_icon()
	var/percent_curry = round((reagents.total_volume / 7) * 100)
	switch(percent_curry)
		if(0 to 50)
			icon_state = "curry_half"
		else
			icon_state = "curry"
