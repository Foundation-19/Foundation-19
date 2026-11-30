// TEMPORARY type aliases so existing maps keep compiling while the kitchen is
// migrated to the Aurora-style appliance paths. Each old type maps onto its
// replacement; map edits should replace these one for one.
// TODO: delete this file once site53.dmm no longer references old cooker paths.
/obj/machinery/cooker
	name = "cooker"
	icon = 'icons/obj/cooking/cooking_machines.dmi'
	density = TRUE
	anchored = TRUE

/obj/machinery/cooker/grill
	name = "grill"
	desc = "Backyard grilling, IN SPACE."
	icon_state = "grill_off"

/obj/machinery/cooker/fryer
	name = "deep fryer"
	desc = "Deep fried <i>everything</i>."
	icon_state = "fryer_off"

/obj/machinery/cooker/cereal
	name = "cereal maker"
	desc = "Now with Dann O's available!"
	icon_state = "cereal_off"

/obj/machinery/cooker/candy
	name = "candy machine"
	desc = "Get yer candied cheese wheels here!"
	icon_state = "mixer_off"

/obj/machinery/cooker/oven
	name = "oven"
	desc = "Cookies are ready, dear."
	icon_state = "ovenopen"

/obj/machinery/microwave
	name = "microwave"
	desc = "A possibly occult device capable of perfectly preparing many types of food."
	icon = 'icons/obj/cooking/cooking_machines.dmi'
	icon_state = "mw"
	density = TRUE
	anchored = TRUE

/obj/machinery/stove
	name = "stove"
	desc = "Don't touch it!"
	icon = 'icons/obj/cooking/cooking_machines.dmi'
	icon_state = "stove"
	density = TRUE
	anchored = TRUE

/obj/machinery/stove/hotplate
	name = "hot plate"
	icon_state = "stove"
