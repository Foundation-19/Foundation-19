
/* SmartFridge.  Much todo
*/
/obj/machinery/smartfridge
	name = "\improper SmartFridge"
	icon = 'icons/obj/vending.dmi'
	icon_state = "fridge_sci"
	layer = BELOW_OBJ_LAYER
	density = TRUE
	anchored = TRUE
	idle_power_usage = 5
	active_power_usage = 100
	atom_flags = ATOM_FLAG_NO_TEMP_CHANGE | ATOM_FLAG_NO_REACT
	obj_flags = OBJ_FLAG_ANCHORABLE | OBJ_FLAG_ROTATABLE
	var/global/max_n_of_items = 999 // Sorry but the BYOND infinite loop detector doesn't look things over 1000.
	var/icon_base = "fridge_sci"
	var/icon_contents = "chem"
	var/list/item_records = list()
	var/datum/stored_items/currently_vending = null	//What we're putting out of the machine.
	var/seconds_electrified = 0;
	var/shoot_inventory = 0
	var/locked = 0
	var/scan_id = 1
	var/is_secure = 0

/obj/machinery/smartfridge/secure
	is_secure = 1

/obj/machinery/smartfridge/New()
	..()
	if(is_secure)
		wires = new/datum/wires/smartfridge/secure(src)
	else
		wires = new/datum/wires/smartfridge(src)
	update_icon()

/obj/machinery/smartfridge/Destroy()
	for(var/datum/stored_items/S in item_records)
		qdel(S)
	item_records = null
	return ..()

/obj/machinery/smartfridge/get_req_access()
	if(!scan_id)
		return list()
	return ..()

/obj/machinery/smartfridge/proc/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/reagent_containers/food/snacks/grown/) || istype(O,/obj/item/seeds/))
		return 1
	return 0

/obj/machinery/smartfridge/seeds
	name = "\improper MegaSeed Servitor"
	desc = "When you need seeds fast!"

/obj/machinery/smartfridge/seeds/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/seeds/))
		return 1
	return 0

/obj/machinery/smartfridge/secure/extract
	name = "\improper Slime Extract Storage"
	desc = "A refrigerated storage unit for slime extracts."
	icon_contents = "slime"
	req_access = list(ACCESS_RESEARCH)

/obj/machinery/smartfridge/secure/extract/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/slime_extract))
		return 1
	return 0

/obj/machinery/smartfridge/secure/medbay
	name = "\improper Refrigerated Medicine Storage"
	desc = "A refrigerated storage unit for storing medicine and chemicals."
	icon_contents = "chem"
	req_access = list(list(ACCESS_MEDICAL,ACCESS_CHEMISTRY))

/obj/machinery/smartfridge/secure/medbay/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/reagent_containers/glass/))
		return 1
	if(istype(O,/obj/item/storage/pill_bottle/))
		return 1
	if(istype(O,/obj/item/reagent_containers/pill/))
		return 1
	return 0

/obj/machinery/smartfridge/secure/virology
	name = "\improper Refrigerated Virus Storage"
	desc = "A refrigerated storage unit for storing viral material."
	req_access = list(ACCESS_VIROLOGY)
	icon_contents = "chem"

/obj/machinery/smartfridge/secure/virology/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/reagent_containers/glass/beaker/vial/))
		return 1
	return 0

/obj/machinery/smartfridge/chemistry
	name = "\improper Smart Chemical Storage"
	desc = "A refrigerated storage unit for medicine and chemical storage."
	icon_contents = "chem"

/obj/machinery/smartfridge/chemistry/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/storage/pill_bottle) || istype(O,/obj/item/reagent_containers))
		return 1
	return 0

/obj/machinery/smartfridge/chemistry/virology
	name = "\improper Smart Virus Storage"
	desc = "A refrigerated storage unit for volatile sample storage."


/obj/machinery/smartfridge/drinks
	name = "\improper Drink Showcase"
	desc = "A refrigerated storage unit for tasty tasty alcohol."
	icon_state = "fridge_dark"
	icon_base = "fridge_dark"
	icon_contents = "drink"

/obj/machinery/smartfridge/drinks/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/reagent_containers/glass) || istype(O,/obj/item/reagent_containers/food/drinks) || istype(O,/obj/item/reagent_containers/food/condiment))
		return 1

/obj/machinery/smartfridge/foods
	name = "\improper Hot Foods Display"
	desc = "A heated storage unit for piping hot meals."
	icon_state = "fridge_food"
	icon_state = "fridge_food"
	icon_contents = "food"

/obj/machinery/smartfridge/foods/accept_check(obj/item/O as obj)
	if(istype(O,/obj/item/reagent_containers/food/snacks) || istype(O,/obj/item/material/kitchen/utensil))
		return 1

/obj/machinery/smartfridge/drying_rack
	name = "drying rack"
	desc = "A machine for drying plants."
	icon_state = "drying_rack"

/obj/machinery/smartfridge/drying_rack/accept_check(obj/item/O as obj)
	if(istype(O, /obj/item/reagent_containers/food/snacks/))
		var/obj/item/reagent_containers/food/snacks/S = O
		return S.dried_type
	else if(istype(O, /obj/item/stack/material))
		var/obj/item/stack/material/mat = O
		var/material/skin/skin_mat = mat.material
		return istype(skin_mat)
	return 0

/obj/machinery/smartfridge/drying_rack/Process()
	..()
	if(inoperable())
		return
	if(contents.len)
		dry()
		update_icon()

/obj/machinery/smartfridge/drying_rack/on_update_icon()
	cut_overlays()
	if(inoperable())
		if(contents.len)
			icon_state = "drying_rack-plant-off"
		else
			icon_state = "drying_rack-off"
	else
		icon_state = "drying_rack"
	if(contents.len)
		icon_state = "drying_rack-plant"
		if(!inoperable())
			icon_state = "drying_rack-close"

/obj/machinery/smartfridge/drying_rack/proc/dry()
	for(var/datum/stored_items/I in item_records)
		for(var/thing in I.instances)
			var/remove_thing = FALSE
			if(istype(thing, /obj/item/reagent_containers/food/snacks))
				var/obj/item/reagent_containers/food/snacks/S = thing
				if(S.dry || !I.get_specific_product(get_turf(src), S))
					continue
				if(S.dried_type == S.type)
					S.dry = 1
					S.SetName("dried [S.name]")
					S.color = "#a38463"
					stock_item(S)
					I.instances -= thing
					I.amount--
				else
					var/D = S.dried_type
					new D(get_turf(src))
					remove_thing = TRUE

			else if(istype(thing, /obj/item/stack/material))
				var/obj/item/stack/material/skin = thing
				if(!istype(skin.material, /material/skin))
					continue
				var/material/skin/skin_mat = skin.material
				if(!skin_mat.tans_to)
					continue
				var/material/leather_mat = SSmaterials.get_material_by_name(skin_mat.tans_to)
				stock_item(new leather_mat.stack_type(get_turf(src), skin.amount, skin_mat.tans_to))
				remove_thing = TRUE

			if(remove_thing)
				I.instances -= thing
				I.amount--
				qdel(thing)
				return


/obj/machinery/smartfridge/Process()
	if(stat & (BROKEN|NOPOWER))
		return
	if(src.seconds_electrified > 0)
		src.seconds_electrified--
	if(src.shoot_inventory && prob(2))
		src.throw_item()

/obj/machinery/smartfridge/on_update_icon()
	cut_overlays()
	if(stat & (BROKEN|NOPOWER))
		icon_state = "[icon_base]-off"
	else
		icon_state = icon_base

	if(is_secure)
		add_overlay(image(icon, "[icon_base]-sidepanel"))

	if(panel_open)
		add_overlay(image(icon, "[icon_base]-panel"))

	var/image/I
	var/is_off = ""
	if(inoperable())
		is_off = "-off"

	// Fridge contents
	switch(contents.len)
		if(0)
			I = image(icon, "empty[is_off]")
		if(1 to 2)
			I = image(icon, "[icon_contents]-1[is_off]")
		if(3 to 5)
			I = image(icon, "[icon_contents]-2[is_off]")
		if(6 to 8)
			I = image(icon, "[icon_contents]-3[is_off]")
		else
			I = image(icon, "[icon_contents]-4[is_off]")
	add_overlay(I)

	// Fridge top
	I = image(icon, "[icon_base]-top")
	I.pixel_z = 32
	I.layer = ABOVE_WINDOW_LAYER
	add_overlay(I)

/*******************
*   Item Adding
********************/

/obj/machinery/smartfridge/attackby(obj/item/O as obj, mob/user as mob)
	if(isScrewdriver(O))
		panel_open = !panel_open
		user.visible_message("[user] [panel_open ? "opens" : "closes"] the maintenance panel of \the [src].", "You [panel_open ? "open" : "close"] the maintenance panel of \the [src].")
		update_icon()
		SStgui.update_uis(src)
		return

	if(isMultitool(O) || isWirecutter(O))
		if(panel_open)
			attack_hand(user)
		return

	if(stat & NOPOWER)
		to_chat(user, SPAN_NOTICE("\The [src] is unpowered and useless."))
		return

	if(accept_check(O))
		if(!user.unEquip(O))
			return
		stock_item(O)
		user.visible_message(SPAN_NOTICE("\The [user] has added \the [O] to \the [src]."), SPAN_NOTICE("You add \the [O] to \the [src]."))
		update_icon()

	else if(istype(O, /obj/item/storage))
		var/obj/item/storage/bag/P = O
		var/plants_loaded = 0
		for(var/obj/G in P.contents)
			if(accept_check(G) && P.remove_from_storage(G, src, 1))
				plants_loaded++
				stock_item(G)
		P.finish_bulk_removal()

		if(plants_loaded)
			user.visible_message(SPAN_NOTICE("\The [user] loads \the [src] with the contents of \the [P]."), SPAN_NOTICE("You load \the [src] with the contents of \the [P]."))
			if(P.contents.len > 0)
				to_chat(user, SPAN_NOTICE("Some items were refused."))

	else if ((obj_flags & OBJ_FLAG_ANCHORABLE) && isWrench(O))
		wrench_floor_bolts(user)
		power_change()

	else
		to_chat(user, SPAN_NOTICE("\The [src] smartly refuses [O]."))
	return 1

/obj/machinery/smartfridge/secure/emag_act(remaining_charges, mob/user)
	if(!emagged)
		emagged = TRUE
		locked = -1
		req_access.Cut()
		to_chat(user, "You short out the product lock on [src].")
		return 1

/obj/machinery/smartfridge/proc/stock_item(obj/item/O)
	for(var/datum/stored_items/I in item_records)
		if(istype(O, I.item_path) && O.name == I.item_name)
			stock(I, O)
			return

	var/datum/stored_items/I = new/datum/stored_items(src, O.type, O.name)
	dd_insertObjectList(item_records, I)
	stock(I, O)

/obj/machinery/smartfridge/proc/stock(datum/stored_items/I, obj/item/O)
	I.add_product(O)
	SStgui.update_uis(src)

/obj/machinery/smartfridge/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/smartfridge/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SmartFridge", name)
		ui.open()

/obj/machinery/smartfridge/tgui_data(mob/user)
	var/list/data = list()
	data["contents"] = null
	data["electrified"] = seconds_electrified > 0
	data["shoot_inventory"] = shoot_inventory
	data["locked"] = locked
	data["secure"] = is_secure

	var/list/items = list()
	for(var/i = 1 to length(item_records))
		var/datum/stored_items/I = item_records[i]
		var/count = I.get_amount()
		if(count > 0)
			items.Add(list(list("display_name" = capitalize(I.item_name), "vend" = i, "quantity" = count)))

	if(items.len > 0)
		data["contents"] = items
	return data

/obj/machinery/smartfridge/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	switch(action)
		if("vend")
			var/index = text2num(params["vend"])
			var/amount = text2num(params["amount"])
			if(!is_valid_index(index, item_records))
				return
			var/datum/stored_items/I = item_records[index]
			var/count = I.get_amount()
			if(count > 0)
				if((count - amount) < 0)
					amount = count
				for(var/i = 1 to amount)
					I.get_product(get_turf(src))
				update_icon()
			return TRUE

/obj/machinery/smartfridge/proc/throw_item()
	var/obj/throw_item = null
	var/mob/living/target = locate() in view(7,src)
	if(!target)
		return 0

	for(var/datum/stored_items/I in src.item_records)
		throw_item = I.get_product(loc)
		if (!throw_item)
			continue
		break

	if(!throw_item)
		return 0
	spawn(0)
		throw_item.throw_at(target,16,3)
	visible_message(
		SPAN_WARNING("[src] launches [throw_item.name] at [target.name]!"),
		exclude_mobs = list(target)
	)
	target.show_message(SPAN_WARNING("[src] launches [throw_item.name] at you!"), VISIBLE_MESSAGE)
	update_icon()
	return 1

/************************
*   Secure SmartFridges
*************************/

/obj/machinery/smartfridge/secure/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(!allowed(usr) && !emagged && locked != -1 && action == "vend" && scan_id)
		to_chat(usr, SPAN_WARNING("Access denied."))
		return
	return ..()

// ---------------------------------------------------------------------------
// Restaurant venue system
// ---------------------------------------------------------------------------

GLOBAL_LIST_EMPTY(restaurant_venues)

/proc/get_restaurant_venue(venue_type)
	if(!GLOB.restaurant_venues)
		GLOB.restaurant_venues = list()
	if(!GLOB.restaurant_venues[venue_type])
		GLOB.restaurant_venues[venue_type] = new venue_type()
	return GLOB.restaurant_venues[venue_type]

/datum/restaurant_customer_type
	///Display name prefix fragments used to build the robot's name.
	var/list/name_prefixes = list("Tourist")
	///Robot body icon state.
	var/base_icon_state = "amerifat"
	///Clothing overlay icon state.
	var/list/clothing_sets = list("amerifat_clothes")
	///Weighted list of food type paths this customer may order.
	var/list/orderable = list()
	///How long the customer waits before leaving unhappy.
	var/total_patience = 10 MINUTES
	///Flat payment handed over for a fulfilled order.
	var/order_price = 15
	///Reaction lines.
	var/list/greeting_lines = list("Hello! I'd like to order.")
	var/list/found_seat_lines = list("I found a seat.")
	var/list/cant_find_seat_lines = list("I couldn't find a seat...")
	var/list/leave_mad_lines = list("Forget it, I'm leaving!")
	var/list/leave_happy_lines = list("Thank you for the meal!")
	var/list/wait_for_food_lines = list("Where is my food?")

/datum/restaurant_customer_type/american
	name_prefixes = list("Gary", "Chad", "Brenda", "Dale")
	base_icon_state = "amerifat"
	clothing_sets = list("amerifat_clothes")
	orderable = list(
		/obj/item/reagent_containers/food/snacks/burger = 25,
		/obj/item/reagent_containers/food/snacks/burger/cheese = 15,
		/obj/item/reagent_containers/food/snacks/burger/bacon = 10,
		/obj/item/reagent_containers/food/snacks/burger/superbite = 2,
		/obj/item/reagent_containers/food/snacks/fries = 10,
		/obj/item/reagent_containers/food/snacks/cheesyfries = 6,
		/obj/item/reagent_containers/food/snacks/hotdog = 8,
		/obj/item/reagent_containers/food/snacks/donkpocket = 5,
	)
	found_seat_lines = list("I hope there's a seat that supports my weight.", "I just love the culture here.")
	cant_find_seat_lines = list("I'm so tired from standing...", "I'm not going to tip if I don't get a seat.")
	leave_mad_lines = list("NO TIP FOR YOU. GOODBYE!", "I will speak to your manager!")
	leave_happy_lines = list("An extra tip for you, my friend.", "Thanks for the great food!")
	order_price = 20

/datum/restaurant_customer_type/italian
	name_prefixes = list("Marco", "Luigi", "Gina", "Rosa")
	base_icon_state = "italian"
	clothing_sets = list("italian_pison", "italian_godfather")
	orderable = list(
		/obj/item/reagent_containers/food/snacks/spaghetti = 20,
		/obj/item/reagent_containers/food/snacks/spaghettibolognese = 10,
		/obj/item/reagent_containers/food/snacks/eggplantparm = 6,
		/obj/item/reagent_containers/food/snacks/omelette = 5,
		/obj/item/reagent_containers/food/snacks/soup/vegetable = 4,
		/obj/item/reagent_containers/food/snacks/cheesyfries = 3,
	)
	found_seat_lines = list("What a wonderful place to sit.", "I hope they serve it like-a my momma used to make it.")
	cant_find_seat_lines = list("Mamma mia! I just want a seat!")
	leave_mad_lines = list("What-a horrendous establishment!")
	leave_happy_lines = list("That's amore!", "Just like momma used to make it!")
	order_price = 22

/datum/restaurant_customer_type/french
	name_prefixes = list("Pierre", "Claude", "Colette", "Marcel")
	base_icon_state = "french"
	clothing_sets = list("french_fit")
	orderable = list(
		/obj/item/reagent_containers/food/snacks/omelette = 15,
		/obj/item/reagent_containers/food/snacks/soup/onion = 6,
		/obj/item/reagent_containers/food/snacks/fries = 6,
		/obj/item/reagent_containers/food/snacks/cheesyfries = 4,
		/obj/item/reagent_containers/food/snacks/hotdog = 3,
	)
	found_seat_lines = list("Hon hon hon.", "It's not the Eiffel tower but it will do.")
	cant_find_seat_lines = list("What a filthy lobby!")
	leave_mad_lines = list("Sacre bleu!", "Merde! This place is terrible!")
	leave_happy_lines = list("Hon hon hon.", "A good effort.")
	order_price = 24

/datum/restaurant_customer_type/japanese
	name_prefixes = list("Kenji", "Yuki", "Akira", "Hana")
	base_icon_state = "japanese"
	clothing_sets = list("japanese_animes")
	orderable = list(
		/obj/item/reagent_containers/food/snacks/boiledrice = 15,
		/obj/item/reagent_containers/food/snacks/katsucurry = 10,
		/obj/item/reagent_containers/food/snacks/chawanmushi = 7,
		/obj/item/reagent_containers/food/snacks/soup/miso = 7,
		/obj/item/reagent_containers/food/snacks/tofukabob = 5,
		/obj/item/reagent_containers/food/snacks/ricepudding = 3,
	)
	found_seat_lines = list("Konnichiwa!", "I hope there's a seat under the cherry tree.")
	cant_find_seat_lines = list("I want to sit down already, senpai!")
	leave_mad_lines = list("I-It's not like I ever wanted your food! B-baka...", "I can't believe you did this!")
	leave_happy_lines = list("Itadakimasu!", "Gochisousama desu!")
	order_price = 22

/datum/restaurant_customer_type/mexican
	name_prefixes = list("Carlos", "Lupe", "Mateo", "Sofia")
	base_icon_state = "mexican"
	clothing_sets = list("mexican_poncho")
	orderable = list(
		/obj/item/reagent_containers/food/snacks/taco = 15,
		/obj/item/reagent_containers/food/snacks/enchiladas = 10,
		/obj/item/reagent_containers/food/snacks/burrito = 8,
		/obj/item/reagent_containers/food/snacks/burrito_cheese = 6,
		/obj/item/reagent_containers/food/snacks/burrito_spicy = 4,
		/obj/item/reagent_containers/food/snacks/burrito_vegan = 3,
	)
	found_seat_lines = list("Ay, this place looks good!", "I could go for a seat.")
	cant_find_seat_lines = list("Where am I supposed to sit?")
	leave_mad_lines = list("Ay, que mal!", "I'm leaving!")
	leave_happy_lines = list("Muy bien!", "Gracias!")
	order_price = 20

/datum/restaurant_customer_type/british
	name_prefixes = list("Nigel", "Rupert", "Hugh", "Millicent")
	base_icon_state = "british"
	clothing_sets = list("british_gentleman", "british_bobby")
	orderable = list(
		/obj/item/reagent_containers/food/snacks/fishandchips = 12,
		/obj/item/reagent_containers/food/snacks/soup/onion = 8,
		/obj/item/reagent_containers/food/snacks/soup/meatball = 6,
		/obj/item/reagent_containers/food/snacks/fries = 6,
		/obj/item/reagent_containers/food/snacks/cheesyfries = 4,
		/obj/item/reagent_containers/food/snacks/eggplantparm = 3,
	)
	found_seat_lines = list("I say, what a fine establishment.", "Time for some great British cuisine.")
	cant_find_seat_lines = list("A true Briton does not stand, except while queuing!")
	leave_mad_lines = list("I say good day to you, sir. Good day!", "This place is a bigger disgrace than France!")
	leave_happy_lines = list("That was bloody delicious!", "Jolly good!")
	order_price = 24

/datum/restaurant_customer_type/malfunction
	name_prefixes = list("ERR", "NULL", "DEFECT")
	base_icon_state = "defect"
	clothing_sets = list("defect_wires", "defect_bad_takes")
	orderable = list(
		/obj/item/pen/crayon/red = 3,
		/obj/item/pen/crayon/orange = 2,
		/obj/item/pen/crayon/yellow = 2,
		/obj/item/pen/crayon/green = 2,
		/obj/item/pen/crayon/blue = 2,
		/obj/item/reagent_containers/food/snacks/popcorn = 4,
	)
	found_seat_lines = list("I found a seat. Probably.")
	cant_find_seat_lines = list("Runtime error: seat not found.")
	leave_mad_lines = list("IF YOU GUYS STILL HAD HARM INTENT I WOULD'VE HIT YOU!")
	leave_happy_lines = list("No! I don't wanna go downstream! It's so nice here!")
	order_price = 30

/datum/venue
	var/name = "unnamed venue"
	var/venue_type = "restaurant"
	var/max_guests = 6
	var/list/customer_types = list()
	var/open = FALSE
	var/obj/machinery/restaurant_portal/restaurant_portal
	var/list/current_visitors = list()
	var/next_visit = 0
	var/min_time_between_visitor = 60 SECONDS
	var/max_time_between_visitor = 90 SECONDS
	var/req_access = ACCESS_KITCHEN
	var/customers_served = 0
	var/total_income = 0
	var/list/mob_blacklist = list()
	var/list/linked_seats = list()

/datum/venue/Process()
	if(!open)
		return PROCESS_KILL
	if(world.time < next_visit)
		return
	next_visit = world.time + rand(min_time_between_visitor, max_time_between_visitor)
	if(current_visitors.len >= max_guests)
		return
	if(length(linked_seats) && current_visitors.len > length(linked_seats))
		return
	create_new_customer()

/datum/venue/proc/create_new_customer()
	if(!restaurant_portal || QDELETED(restaurant_portal) || !length(customer_types))
		return null
	var/customer_type = pickweight(customer_types)
	if(!customer_type)
		return null
	var/datum/restaurant_customer_type/info = new customer_type()
	var/mob/living/simple_animal/robot_customer/new_customer = new /mob/living/simple_animal/robot_customer(get_turf(restaurant_portal))
	new_customer.setup_customer(src, info)
	current_visitors += new_customer
	return new_customer

/datum/venue/proc/order_food(mob/living/simple_animal/robot_customer/customer_pawn)
	if(!customer_pawn || !customer_pawn.customer_info || !length(customer_pawn.customer_info.orderable))
		return null
	var/order = pickweight(customer_pawn.customer_info.orderable)
	customer_pawn.wanted_item = order
	customer_pawn.order_price = customer_pawn.customer_info.order_price
	return order

/datum/venue/proc/order_food_line(order)
	if(!order)
		return "whatever is on the menu"
	var/obj/item/object_to_order = order
	return "I'll take \a [initial(object_to_order.name)]"

/datum/venue/proc/is_correct_order(atom/movable/object_used, wanted_item)
	if(!object_used || !wanted_item)
		return FALSE
	return object_used.type == wanted_item

/datum/venue/proc/on_get_order(mob/living/simple_animal/robot_customer/customer_pawn, obj/item/order_item)
	customers_served += 1
	total_income += customer_pawn.order_price
	var/obj/item/spacecash/bundle/payment = new(get_turf(customer_pawn))
	payment.worth = customer_pawn.order_price
	payment.update_icon()
	playsound(get_turf(customer_pawn), 'sounds/items/eatfood.ogg', rand(10, 50), TRUE)
	to_chat(customer_pawn, "You push [order_item] into your mouth-shaped hole!")
	qdel(order_item)

/datum/venue/proc/toggle_open()
	if(open)
		close()
	else
		open()

/datum/venue/proc/open()
	open = TRUE
	if(restaurant_portal)
		restaurant_portal.update_icon()
	next_visit = world.time + 4 SECONDS
	START_PROCESSING(SSprocessing, src)

/datum/venue/proc/close()
	open = FALSE
	if(restaurant_portal)
		restaurant_portal.update_icon()
	STOP_PROCESSING(SSprocessing, src)
	for(var/mob/living/simple_animal/robot_customer/visitor in current_visitors.Copy())
		visitor.leave_venue()

/datum/venue/restaurant
	name = "restaurant"
	venue_type = "restaurant"
	req_access = ACCESS_KITCHEN
	min_time_between_visitor = 80 SECONDS
	max_time_between_visitor = 100 SECONDS
	customer_types = list(
		/datum/restaurant_customer_type/american = 50,
		/datum/restaurant_customer_type/italian = 30,
		/datum/restaurant_customer_type/french = 30,
		/datum/restaurant_customer_type/mexican = 30,
		/datum/restaurant_customer_type/japanese = 30,
		/datum/restaurant_customer_type/british = 25,
		/datum/restaurant_customer_type/malfunction = 1,
	)

/obj/machinery/restaurant_portal
	name = "restaurant portal"
	desc = "A robot-only gate into the wonders of Station cuisine!"
	icon = 'icons/obj/machines/restaurant_portal.dmi'
	icon_state = "portal"
	anchored = TRUE
	density = FALSE
	layer = BELOW_OBJ_LAYER
	use_power = POWER_USE_OFF
	var/datum/venue/linked_venue = /datum/venue/restaurant
	var/weakref/turned_on_portal

/obj/machinery/restaurant_portal/Initialize()
	. = ..()
	linked_venue = get_restaurant_venue(linked_venue)
	if(linked_venue)
		if(linked_venue.restaurant_portal && linked_venue.restaurant_portal != src && !QDELETED(linked_venue.restaurant_portal))
			linked_venue.restaurant_portal.linked_venue = null
		linked_venue.restaurant_portal = src
	update_icon()

/obj/machinery/restaurant_portal/Destroy()
	turned_on_portal = null
	if(linked_venue && linked_venue.restaurant_portal == src)
		if(linked_venue.open)
			linked_venue.close()
		linked_venue.restaurant_portal = null
	linked_venue = null
	return ..()

/obj/machinery/restaurant_portal/on_update_icon()
	cut_overlays()
	if(!linked_venue || !linked_venue.open)
		add_overlay(image(icon, "portal_door"))

/obj/machinery/restaurant_portal/attack_hand(mob/living/user)
	if(!linked_venue)
		return ..()
	var/obj/item/card/id/used_id = user.GetIdCard()
	if(!used_id)
		return ..()
	if(!(linked_venue.req_access in used_id.GetAccess()))
		to_chat(user, SPAN_WARNING("This card lacks the access to change this venue's status."))
		return TRUE
	linked_venue.toggle_open()
	update_icon()
	return TRUE

/obj/machinery/restaurant_portal/restaurant
	linked_venue = /datum/venue/restaurant

/mob/living/simple_animal/robot_customer
	name = "space-tourist bot"
	desc = "A robotic tourist, here to sample the local cuisine."
	icon = 'icons/mob/tourists.dmi'
	icon_state = "amerifat"
	icon_living = "amerifat"
	health = 150
	maxHealth = 150
	gender = NEUTER
	universal_speak = TRUE
	minbodytemp = 0
	maxbodytemp = 1000
	unsuitable_atmos_damage = 0
	min_gas = list()
	var/datum/venue/attending_venue
	var/datum/restaurant_customer_type/customer_info
	var/wanted_item = null
	var/order_price = 0
	var/clothes_set = "amerifat_clothes"
	var/patience_deadline = 0
	var/leaving = FALSE
	var/eating = FALSE
	var/obj/structure/holosign/robot_seat/my_seat
	var/said_cant_find_seat = FALSE
	var/next_wait_line = 0

/mob/living/simple_animal/robot_customer/Destroy()
	if(my_seat && attending_venue && attending_venue.linked_seats[my_seat] == src)
		attending_venue.linked_seats[my_seat] = null
	if(attending_venue)
		attending_venue.current_visitors -= src
	attending_venue = null
	customer_info = null
	my_seat = null
	return ..()

/mob/living/simple_animal/robot_customer/proc/setup_customer(datum/venue/venue, datum/restaurant_customer_type/info)
	attending_venue = venue
	customer_info = info
	clothes_set = pick(info.clothing_sets)
	icon_living = info.base_icon_state
	icon_state = info.base_icon_state
	if(length(info.name_prefixes))
		name = "[pick(info.name_prefixes)]-bot"
	color = rgb(rand(80, 255), rand(80, 255), rand(80, 255))
	update_icon()
	patience_deadline = world.time + info.total_patience
	try_find_seat()
	order_food()

/mob/living/simple_animal/robot_customer/proc/order_food()
	if(!attending_venue)
		return
	var/ordered = attending_venue.order_food(src)
	if(!ordered)
		return
	if(customer_info && length(customer_info.greeting_lines))
		say(pick(customer_info.greeting_lines))
	say(attending_venue.order_food_line(ordered))

/mob/living/simple_animal/robot_customer/proc/try_find_seat()
	if(my_seat)
		return TRUE
	if(!attending_venue || QDELETED(attending_venue.restaurant_portal))
		return FALSE
	for(var/obj/structure/holosign/robot_seat/possible_seat in range(7, src))
		if(QDELETED(possible_seat) || possible_seat.linked_venue != attending_venue)
			continue
		if(attending_venue.linked_seats[possible_seat])
			continue
		var/turf/seat_turf = get_turf(possible_seat)
		if(!seat_turf || seat_turf.density)
			continue
		my_seat = possible_seat
		attending_venue.linked_seats[possible_seat] = src
		forceMove(seat_turf)
		setDir(possible_seat.dir)
		if(customer_info && length(customer_info.found_seat_lines))
			say(pick(customer_info.found_seat_lines))
		return TRUE
	if(!said_cant_find_seat && customer_info && length(customer_info.cant_find_seat_lines))
		say(pick(customer_info.cant_find_seat_lines))
		said_cant_find_seat = TRUE
	return FALSE

/mob/living/simple_animal/robot_customer/Life()
	. = ..()
	if(!. || stat == DEAD || leaving || eating)
		return
	if(world.time >= patience_deadline)
		if(customer_info && length(customer_info.leave_mad_lines))
			say(pick(customer_info.leave_mad_lines))
		leave_venue()
		return
	if(!my_seat)
		try_find_seat()
	if(customer_info && length(customer_info.wait_for_food_lines) && world.time >= next_wait_line)
		next_wait_line = world.time + rand(30, 60) SECONDS
		if(prob(35))
			say(pick(customer_info.wait_for_food_lines))

/mob/living/simple_animal/robot_customer/on_update_icon()
	cut_overlays()
	var/features_state = "[icon_state]_features"
	if(features_state in icon_states(icon))
		var/mutable_appearance/features = mutable_appearance(icon, features_state)
		features.appearance_flags = RESET_COLOR
		add_overlay(features)
	if(clothes_set && (clothes_set in icon_states(icon)))
		var/mutable_appearance/clothes = mutable_appearance(icon, clothes_set)
		clothes.appearance_flags = RESET_COLOR
		add_overlay(clothes)

/mob/living/simple_animal/robot_customer/examine(mob/user)
	. = ..()
	if(wanted_item && attending_venue)
		to_chat(user, SPAN_NOTICE("Their order was: \"[attending_venue.order_food_line(wanted_item)].\""))

/mob/living/simple_animal/robot_customer/attackby(obj/item/I, mob/user, params)
	if(!I || !attending_venue)
		return ..()
	if(wanted_item && attending_venue.is_correct_order(I, wanted_item))
		to_chat(user, SPAN_NOTICE("You hand [I] to [src]."))
		eating = TRUE
		attending_venue.on_get_order(src, I)
		wanted_item = null
		if(customer_info && length(customer_info.leave_happy_lines))
			say(pick(customer_info.leave_happy_lines))
		leave_venue()
		return TRUE
	if(istype(I, /obj/item/reagent_containers/food/snacks) || istype(I, /obj/item/pen))
		to_chat(user, SPAN_WARNING("[src] refuses [I]; that's not what it ordered."))
		return TRUE
	return ..()

/mob/living/simple_animal/robot_customer/proc/leave_venue()
	if(leaving)
		return
	leaving = TRUE
	if(my_seat && attending_venue && attending_venue.linked_seats[my_seat] == src)
		attending_venue.linked_seats[my_seat] = null
	my_seat = null
	if(attending_venue)
		attending_venue.current_visitors -= src
	qdel(src)

/obj/item/holosign_creator/robot_seat
	name = "seating indicator placer"
	desc = "Use this to place seats for your restaurant guests!"
	creation_time = 1 SECONDS
	holosign_type = /obj/structure/holosign/robot_seat

/obj/item/holosign_creator/robot_seat/restaurant
	name = "restaurant seating indicator placer"
	holosign_type = /obj/structure/holosign/robot_seat/restaurant

/obj/structure/holosign/robot_seat
	name = "restaurant seating"
	desc = "Used to indicate a place to sit for a robot tourist. I'd better be careful."
	icon = 'icons/obj/machines/restaurant_portal.dmi'
	icon_state = "eating_zone"
	var/datum/venue/linked_venue = /datum/venue/restaurant

/obj/structure/holosign/robot_seat/Initialize(maploading, source_projector)
	. = ..()
	linked_venue = get_restaurant_venue(linked_venue)
	if(linked_venue)
		linked_venue.linked_seats[src] = null
		for(var/mob/living/simple_animal/robot_customer/visitor in linked_venue.current_visitors)
			if(!visitor.my_seat)
				visitor.try_find_seat()

/obj/structure/holosign/robot_seat/Destroy()
	if(linked_venue)
		var/mob/living/simple_animal/robot_customer/occupant = linked_venue.linked_seats[src]
		if(occupant && !QDELETED(occupant) && occupant.my_seat == src)
			occupant.my_seat = null
		linked_venue.linked_seats -= src
	return ..()

/obj/structure/holosign/robot_seat/attack_hand(mob/living/user)
	return TRUE

/obj/structure/holosign/robot_seat/attackby(obj/item/W, mob/living/user, params)
	if(projector && istype(W, projector.type))
		return ..()
	return TRUE

/obj/structure/holosign/robot_seat/restaurant
	name = "restaurant seating"
	linked_venue = /datum/venue/restaurant
