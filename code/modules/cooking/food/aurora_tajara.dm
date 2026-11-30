// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\cultural\tajara.dm

/obj/item/reagent_containers/food/snacks/chip/miniavah
/obj/item/reagent_containers/food/snacks/chip/miniavah/On_Consume(mob/M as mob)
	if(reagents && reagents.total_volume)
		icon_state = bitten_state
	. = ..()

	name = "mini-avah"
	desc = "A miniature avah, a traditional Adhomian treat. This one is filled with meat, and is the perfect size for dipping."
	icon = 'icons/obj/cooking/food/cultural/tajara.dmi'
	icon_state = "avah_full"
	bitten_state = "avah_half"
	bitesize = 3
/obj/item/reagent_containers/food/snacks/chip/miniavah/cheese
	name = "cheese mini-avah"
	desc = "A miniature avah filled with meat. This one has cheese on it."
	icon = 'icons/obj/cooking/food/cultural/tajara.dmi'
	icon_state = "avah_full_queso"
	bitten_state = "avah_half_queso"
	bitesize = 2
	filling_color = "#FFF454"
/obj/item/reagent_containers/food/snacks/chip/miniavah/guac
	name = "guac mini-avah"
	desc = "A miniature avah filled with meat. This one has guac on it."
	icon = 'icons/obj/cooking/food/cultural/tajara.dmi'
	icon_state = "avah_full_guac"
	bitten_state = "avah_half_guac"
	bitesize = 2
	filling_color = "#35961D"
/obj/item/reagent_containers/food/snacks/chip/miniavah/hummus
	name = "hummus mini-avah"
	desc = "A miniature avah filled with meat. This one has hummus on it."
	icon = 'icons/obj/cooking/food/cultural/tajara.dmi'
	icon_state = "avah_full_hummus"
	bitten_state = "avah_half_hummus"
	bitesize = 2
	filling_color = "#cca628"
/obj/item/reagent_containers/food/snacks/chip/miniavah/salsa
	name = "salsa mini-avah"
	desc = "A miniature avah filled with meat. This one has salsa on it."
	icon = 'icons/obj/cooking/food/cultural/tajara.dmi'
	icon_state = "avah_full_salsa"
	bitten_state = "avah_half_salsa"
	bitesize = 2
	filling_color = "#FF4D36"
