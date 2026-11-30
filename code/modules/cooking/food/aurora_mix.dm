// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\mix.dm

/obj/item/reagent_containers/food/snacks/monkeykabob
	name = "meat-kabob"
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "kabob"
	desc = "Delicious meat, on a stick."
	trash = /obj/item/stack/material/rods
	filling_color = "#A85340"
	center_of_mass = "x=17;y=15"
	bitesize = 2

	food_reagents = list(/datum/reagent/nutriment/protein = 8)
/obj/item/reagent_containers/food/snacks/readerolls
	name = "readian lobster rolls"
	desc = "A mockery of a dish served in the old officer's messes of Anemonostrovilos. These rolls are made with whatever shellfish \
	is available, often pasted, with the inclusion of crunchy vegetables for texture. An exclusive, citrussy, Lunan vinaigrette is \
	meant to be drizzled on top... but we can substitute that too."
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "readerolls"
	trash = /obj/item/trash/board
	filling_color = "#9fd6a7"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("a strong shellfish paste" = 4, "corn" = 3, "citrussy vinaigrette" = 1))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/salad/aesirsalad
	name = "aesir salad"
	desc = "Probably too incredible for mortal men to fully enjoy."
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "aesirsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#468C00"

	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/drink/doctorsdelight = 8, /datum/reagent/medicine/tricordrazine = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("apples" = 3,"salad" = 5))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/salad/applesalad
	name = "apple salad"
	desc = "A proper salad, basic and simple, with little bits of carrot, tomato and apple intermingled. Vegan!"
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "herbsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#76B87F"
	center_of_mass = "x=17;y=11"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("salad" = 2, "tomato" = 2, "carrot" = 2, "apple" = 2))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/salad/caesar_salad
	name = "caesar salad"
	desc = "Lettuce, croutons, lemon juice, olive oil, egg yolks, anchovies, and so much flavoring! Truly a salad to rule an empire."
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "caesarsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#3b8d34"
	center_of_mass = "x=17;y=11"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("crunchy greens"  = 5), /datum/reagent/nutriment/protein = list("anchovies" = 5, "cheese" = 4))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/salad/citrus_delight
	name = "citrus delight"
	desc = "A fruit salad made of various citrus fruits. Probably very healthy for you! You know... If you ignore all the natural sugar in it."
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "citrusdelight"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#f3a126"
	center_of_mass = "x=17;y=11"
	food_reagents = list(/datum/reagent/nutriment = 7, /datum/reagent/drink/orangejuice = 3, /datum/reagent/drink/juice/lemon = 3, /datum/reagent/drink/juice/lime = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("tangy sourness"  = 5))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/salad/potato_salad
	name = "potato salad"
	desc = "Potatoes that have been saladed."
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "potatosalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#e6d89a"
	center_of_mass = "x=17;y=11"
	food_reagents = list(/datum/reagent/nutriment = 12, /datum/reagent/nutriment/protein/egg = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("potato"  = 5, "mayonnaise" = 5, "zest" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/salad/tunasalad
	name = "tuna salad"
	desc = "Tunalicious!"
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "tunasalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#e6d89a"
	center_of_mass = "x=17;y=11"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/protein/seafood = 3)
	food_reagent_data = list(/datum/reagent/nutriment/protein/seafood = list("tuna"  = 3), /datum/reagent/nutriment = list("mayo" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/salad/validsalad
	name = "valid salad"
	desc = "It's just a salad of questionable 'herbs' with meatballs and fried potato slices. Nothing suspicious about it."
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "validsalad"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#76B87F"
	center_of_mass = "x=17;y=11"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("potato" = 4, "herbs" = 4))
	bitesize = 3
