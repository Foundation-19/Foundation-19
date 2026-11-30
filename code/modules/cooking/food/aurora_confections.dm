// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\confections.dm

/obj/item/reagent_containers/food/snacks/banana_split
	name = "banana split"
	desc = "A dessert made with icecream and a banana."
	icon_state = "banana_split"
	icon = 'icons/obj/cooking/food/confections.dmi'
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/drink/juice/banana = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("icecream" = 2))
	bitesize = 2
	trash = /obj/item/trash/snack_bowl
	filling_color = "#F7F786"
/obj/item/reagent_containers/food/snacks/creme_brulee
	name = "creme brulee"
	desc = "You know what would makes a nice, sweet dessert better? A BLOWTORCH!"
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "brulee"
	trash = /obj/item/trash/custard_bowl
	filling_color = "#e9c35b"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein/egg = 1, /datum/reagent/nutriment/glucose = 2, /datum/reagent/nutriment/caramel = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("custard" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/crepe
	name = "crepe"
	desc = "A very thin pancake."
	trash = /obj/item/trash/plate
	icon = 'icons/obj/cooking/food/confections.dmi'
	filling_color = "#d4b28b"
	bitesize = 2
/obj/item/reagent_containers/food/snacks/crepe/breakfast
	name = "savory breakfast crepe"
	desc = "Cheddar cheese, eggs, crepe."
	icon_state = "savorycrepe"
	filling_color = "#ffe367"
	food_reagents = list(/datum/reagent/nutriment = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("egg" = 6, "cheese" = 7, "chives" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/crepe/chocolate
	name = "chocolate crepe"
	desc = "A very thin pancake with some NTella spread in it."
	icon_state = "chocolatecrepe"
	filling_color = "#3d2313"
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/choconutspread = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("dough" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/crepe/chocolatefancy
	name = "fancy chocolate crepe"
	desc = "chocolate crepes, ice cream, blueberries and banana slices. separately they're all cheap snacks from a 10 year old's birthday party snack table. But together they somehow make a really fancy looking dessert."
	icon_state = "chocolatecrepe_fancy"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/choconutspread = 4)
	food_reagent_data = list(/datum/reagent/nutriment/choconutspread = list("hazelnutty chocolate" = 10), /datum/reagent/nutriment = list("banana" = 4, "ice cream" = 4, "dough" = 3))
	filling_color = "#3d2313"
	bitesize = 2
/obj/item/reagent_containers/food/snacks/crepe/hamcheese
	name = "ham and cheese crepe"
	desc = "For people who look at desserts and think 'this would be better if we took out all the sweet things and replaced them with meat'."
	icon_state = "hamcheesecrepe"
	filling_color = "#e7aac7"
	food_reagents = list(/datum/reagent/nutriment = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("chives" = 2))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/crepe/whitechocolate
	name = "white chocolate crepe"
	desc = "A very thin pancake with some white chocolate in it."
	icon_state = "whitechocolatecrepe"
	filling_color = "#fffcd3"
	food_reagents = list(/datum/reagent/nutriment = 2, /datum/reagent/nutriment/choconutspread = 4, /datum/reagent/sugar = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("dough" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/crepe/whitechocolate_fancy
	name = "fancy white chocolate crepe"
	desc = "White chocolate, strawberries and ice cream! Yum yum!"
	icon_state = "whitechocolatecrepe_fancy"
	filling_color = "#fffcd3"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/sugar = 4, /datum/reagent/nutriment/vanilla = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("white chocolate" = 8, "strawberry" = 5, "dough" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/custard
	name = "custard"
	desc = "A lovely dessert that can also be used to make other, much less lazy desserts."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "custard"
	trash = /obj/item/trash/custard_bowl
	filling_color = "#ebedc2"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein/egg = 2, /datum/reagent/nutriment/glucose = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("custard" = 5))
	bitesize = 2

//Custard + blowtorch = creme brulee
/obj/item/reagent_containers/food/snacks/custard/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/weldingtool))
		var/obj/item/weldingtool/welder = attacking_item
		if(welder.isOn())
			new /obj/item/reagent_containers/food/snacks/creme_brulee(loc)
			to_chat(user, "You apply the flame to the sugary custard, caramelizing it.")
			playsound(get_turf(src), 'sounds/items/flare.ogg', 100, 1)
			qdel(src)
			return
	. = ..()
/obj/item/reagent_containers/food/snacks/floatingisland
	name = "floating island"
	desc = "Fresh pineapple floats. So to show their ingredients are fresh, many establishments started serving this dessert on a pineapple slice floating in light cherry syrup. It's customary to give it a spin as you serve it to show it's really floating. The dish itself is really just pineapple sorbet and cherry jello, but it's still so FANCY."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "floatingisland"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#ffeb94"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/gelatin = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("pineapple sorbet" = 5, "cherry jello" = 5))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/floatingisland/update_icon()
	var/percent_floatingisland = round((reagents.total_volume / 8) * 100)
	switch(percent_floatingisland)
		if(0 to 40)
			icon_state = "floatingislandbitten"
		if(0 to 98)
			icon_state= "floatingislandstopped"
		if(99 to INFINITY)
			icon_state = "floatingisland"

//pralines
/obj/item/reagent_containers/food/snacks/icecreamsandwich
	name = "ice cream sandwich"
	desc = "Portable ice cream in its own packaging."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "icecreamsandwich"
	filling_color = "#343834"
	center_of_mass = "x=15;y=4"
	food_reagents = list(/datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("ice cream" = 4))
/obj/item/reagent_containers/food/snacks/nakarka_mousse
	name = "nakarka mousse"
	desc = "A fluffy green mousse made out of Ne'miik. It is a recent, still uncommon dessert that has started sprouting up in cafes and restaurants wherever Vaurca and Humans coexist."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "nakarkamousse"
	trash = /obj/item/trash/bluemoon
	filling_color = "#5dd159"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/glucose = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("sweet tanginess" = 5, "berries" = 3))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/nakarka_mousse/update_icon()
	var/percent_nakarkamousse = round((reagents.total_volume / 6) * 100)
	switch(percent_nakarkamousse)
		if(0 to 50)
			icon_state = "nakarkamousse_half"
		if(51 to INFINITY)
			icon_state = "nakarkamousse"
/obj/item/reagent_containers/food/snacks/nakarka_mousse/cherry
	food_reagent_data = list(/datum/reagent/nutriment = list("sweet tanginess" = 5, "cherries" = 3))
/obj/item/reagent_containers/food/snacks/sliceable/tiramisu_tray
	name = "tiramisu tray"
	desc = "A sweet and creamy dessert, easily divisable into lovely slices of Tiramisu to share with those around you... Unless..."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "tiramisu_tray"
	trash = /obj/item/trash/snack_bowl
	slice_path = /obj/item/reagent_containers/food/snacks/tiramisu_slice
	slices_num = 4
	filling_color = "#927155"
	food_reagents = list(/datum/reagent/nutriment = 16, /datum/reagent/nutriment/glucose = 8, /datum/reagent/drink/coffee = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("sweet cream" = 5, "coffee cake" = 4), /datum/reagent/nutriment/glucose = list("cocoa" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/tiramisu_slice
	name = "tiramisu"
	desc = "A chilled dessert made of coffee-dipped biscuits, a thick helping of sweet mascarpone and cocoa powder. Traditionally it is made with ladyfingers, although in Xanu they are often substituted for cocoa biscuits. 'Tirami su' in Italian roughly translates to 'cheer me up'."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "tiramisu"
	trash = /obj/item/trash/plate
	filling_color = "#927155"
/obj/item/reagent_containers/food/snacks/triolade
	name = "triolade mousse"
	desc = "Fluffy white, milk, and dark chocolate stacked upon each other in inviting layers."
	icon = 'icons/obj/cooking/food/confections.dmi'
	icon_state = "triolade"
	filling_color = "#ad724f"
	food_reagents = list(/datum/reagent/nutriment = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("milk chocolate" = 6, "white chocolate" = 6, "dark chocolate" = 6))
	trash = /obj/item/trash/triolade
	bitesize = 2
