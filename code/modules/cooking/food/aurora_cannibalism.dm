// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\cannibalism.dm

/obj/item/reagent_containers/food/snacks/human/kabob
	name = "-kabob"
	icon = 'icons/obj/cooking/food/mix.dmi'
	icon_state = "kabob"
	desc = "A human meat, on a stick."
	trash = /obj/item/stack/material/rods
	filling_color = "#A85340"
	center_of_mass = "x=17;y=15"
	bitesize = 2

	food_reagents = list(/datum/reagent/nutriment/protein = 8)
