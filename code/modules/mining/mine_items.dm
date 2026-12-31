/**********************Miner Lockers**************************/

/obj/structure/closet/secure_closet/miner
	name = "miner's equipment"
	closet_appearance = /decl/closet_appearance/secure_closet/mining
	req_access = list(ACCESS_MINING)

/obj/structure/closet/secure_closet/miner/WillContain()
	return list(
		new /datum/atom_creator/weighted(list(
				/obj/item/storage/backpack/industrial,
				/obj/item/storage/backpack/satchel/eng
			)),
		/obj/item/device/radio/headset/headset_cargo,
		/obj/item/clothing/under/rank/miner,
		/obj/item/clothing/gloves/thick,
		/obj/item/clothing/shoes/black,
		/obj/item/device/scanner/gas,
		/obj/item/storage/ore,
		/obj/item/device/flashlight/lantern,
		/obj/item/shovel,
		/obj/item/pickaxe,
		/obj/item/clothing/glasses/meson
	)

/**********'pickaxes' but theyre drills actually***************/

/obj/item/pickaxe
	name = "mining drill"
	desc = "The most basic of mining drills, for short excavations and small mineral extractions."
	icon = 'icons/obj/tools.dmi'
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT
	force = 15.0
	throwforce = 4.0
	icon_state = "drill"
	item_state = "jackhammer"
	w_class = ITEM_SIZE_HUGE
	matter = list(MATERIAL_STEEL = 3750)
	var/digspeed = 4 SECONDS //moving the delay to an item var so R&D can make improved picks. --NEO
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)
	attack_verb = list("hit", "pierced", "sliced", "attacked")
	var/drill_sound = 'sounds/weapons/Genhit.ogg'
	var/drill_verb = "drilling"

	var/excavation_amount = 200
	var/build_from_parts = FALSE
	var/hardware_color

/obj/item/pickaxe/Initialize()
	if(build_from_parts)
		icon_state = "pick_hardware"
		color = hardware_color
		add_overlay(overlay_image(icon, "pick_handle", flags=RESET_COLOR))
	. = ..()

/obj/item/pickaxe/hammer
	name = "sledgehammer"
	desc = "A mining hammer made of reinforced metal. You feel like smashing your boss in the face with this."
	icon = 'icons/obj/weapons/melee_physical.dmi'

/obj/item/pickaxe/drill
	name = "advanced mining drill" // Can dig sand as well!
	icon_state = "handdrill"
	item_state = "jackhammer"
	digspeed = 3 SECONDS
	origin_tech = list(TECH_MATERIAL = 2, TECH_POWER = 3, TECH_ENGINEERING = 2)
	desc = "Yours is the drill that will pierce through the rock walls."
	drill_verb = "drilling"

/obj/item/pickaxe/jackhammer
	name = "sonic jackhammer"
	icon_state = "jackhammer"
	item_state = "jackhammer"
	digspeed = 20 //faster than drill, but cannot dig
	origin_tech = list(TECH_MATERIAL = 3, TECH_POWER = 2, TECH_ENGINEERING = 2)
	desc = "Cracks rocks with sonic blasts, perfect for killing cave lizards."
	drill_verb = "hammering"

/obj/item/pickaxe/diamonddrill //When people ask about the badass leader of the mining tools, they are talking about ME!
	name = "diamond mining drill"
	icon_state = "diamonddrill"
	item_state = "jackhammer"
	digspeed = 0.5 SECONDS //Digs through walls, girders, and can dig up sand
	origin_tech = list(TECH_MATERIAL = 6, TECH_POWER = 4, TECH_ENGINEERING = 5)
	desc = "Yours is the drill that will pierce the heavens!"
	drill_verb = "drilling"

/obj/item/pickaxe/borgdrill
	name = "cyborg mining drill"
	icon_state = "diamonddrill"
	item_state = "jackhammer"
	digspeed = 1.5 SECONDS
	desc = ""
	drill_verb = "drilling"

//****************************actual pickaxes***********************
/obj/item/pickaxe/silver
	name = "silver pickaxe"
	desc = "This makes no metallurgic sense."
	icon_state = "pick_preview"
	item_state = "pickaxe"
	digspeed = 3 SECONDS
	origin_tech = list(TECH_MATERIAL = 3)
	drill_verb = "picking"
	sharp = TRUE
	build_from_parts = TRUE
	hardware_color = COLOR_SILVER

/obj/item/pickaxe/gold
	name = "golden pickaxe"
	desc = "This makes no metallurgic sense."
	icon_state = "pick_preview"
	item_state = "pickaxe"
	digspeed = 2 SECONDS
	origin_tech = list(TECH_MATERIAL = 4)
	drill_verb = "picking"
	sharp = TRUE
	build_from_parts = TRUE
	hardware_color = COLOR_GOLD

/obj/item/pickaxe/diamond
	name = "diamond pickaxe"
	desc = "A pickaxe with a diamond pick head."
	icon_state = "pick_preview"
	item_state = "pickaxe"
	digspeed = 1 SECOND
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 4)
	drill_verb = "picking"
	sharp = TRUE
	build_from_parts = TRUE
	hardware_color = COLOR_DIAMOND

/obj/item/pickaxe/makeshift
	name = "improvised pickaxe"
	desc = "Anything is a pickaxe if you try hard enough."
	icon_state = "pick_makeshift"
	item_state = null
	build_from_parts = FALSE
	digspeed = 8 SECONDS
	drill_verb = "chipping"
/*****************************Shovel********************************/

/obj/item/shovel
	name = "shovel"
	desc = "A large tool for digging and moving dirt."
	icon = 'icons/obj/tools.dmi'
	icon_state = "shovel"
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT
	force = 8.0
	throwforce = 4.0
	item_state = "shovel"
	w_class = ITEM_SIZE_HUGE
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)
	matter = list(MATERIAL_STEEL = 50)
	attack_verb = list("bashed", "bludgeoned", "thrashed", "whacked")
	edge = TRUE

/obj/item/shovel/spade
	name = "spade"
	desc = "A small tool for digging and moving dirt."
	icon_state = "spade"
	item_state = "spade"
	force = 5.0
	throwforce = 7.0
	w_class = ITEM_SIZE_SMALL

/obj/item/shovel/makeshift
	name = "improvised shovel"
	desc = "A spoon is basically a tiny shovel."
	icon_state = "shovel_makeshift"
	item_state = null
	force = 3.0
	w_class = ITEM_SIZE_NORMAL

// Flags.
/obj/item/stack/flag
	name = "beacon"
	desc = "Some deployable high-visibilty beacons."
	singular_name = "beacon"
	icon_state = "folded"
	amount = 10
	max_amount = 10
	icon = 'icons/obj/marking_beacon.dmi'

	var/upright = 0
	var/fringe = null

/obj/item/stack/flag/red
	light_color = COLOR_RED

/obj/item/stack/flag/yellow
	light_color = COLOR_YELLOW

/obj/item/stack/flag/green
	light_color = COLOR_LIME

/obj/item/stack/flag/blue
	light_color = COLOR_BLUE

/obj/item/stack/flag/teal
	light_color = COLOR_TEAL

/obj/item/stack/flag/Initialize()
	. = ..()
	update_icon()

/obj/item/stack/flag/attackby(obj/item/W, mob/user)
	if(upright)
		attack_hand(user)
		return
	return ..()

/obj/item/stack/flag/attack_hand(mob/user)
	if(upright)
		knock_down()
		user.visible_message("\The [user] knocks down \the [singular_name].", "You knock down \the [singular_name].")
		return
	return ..()

/obj/item/stack/flag/attack_self(mob/user)
	var/turf/T = get_turf(src)

	if(isspaceturf(T) || istype(T, /turf/simulated/open))
		to_chat(user, SPAN_WARNING("There's no solid surface to plant \the [singular_name] on."))
		return

	for(var/obj/item/stack/flag/F in T)
		if(F.upright)
			to_chat(user, SPAN_WARNING("\The [F] is already planted here."))
			return

	if(use(1)) // Don't skip use() checks even if you only need one! Stacks with the amount of 0 are possible, e.g. on synthetics!
		var/obj/item/stack/flag/newflag = new src.type(T, 1)
		newflag.set_up()
		if(istype(T, /turf/simulated/floor/asteroid) || istype(T, /turf/simulated/floor/exoplanet))
			user.visible_message(
				"\The [user] plants \the [newflag.singular_name] firmly in the ground.",
				"You plant \the [newflag.singular_name] firmly in the ground."
			)
		else
			user.visible_message(
				"\The [user] attaches \the [newflag.singular_name] firmly to the ground.",
				"You attach \the [newflag.singular_name] firmly to the ground."
			)

/obj/item/stack/flag/proc/set_up()
	upright = 1
	anchored = TRUE
	update_icon()

/obj/item/stack/flag/on_update_icon()
	cut_overlays()
	if(upright)
		pixel_x = 0
		pixel_y = 0
		icon_state = "base"
		var/image/addon = image(icon = icon, icon_state = "glowbit")
		addon.color = light_color
		addon.layer = ABOVE_LIGHTING_LAYER
		addon.plane = EFFECTS_ABOVE_LIGHTING_PLANE
		add_overlay(addon)
		set_light(0.5, 0.5, 3)
	else
		pixel_x = rand(-randpixel, randpixel)
		pixel_y = rand(-randpixel, randpixel)
		icon_state = "folded"
		var/image/addon = image(icon = icon, icon_state = "basebit")
		addon.color = light_color
		add_overlay(addon)
		set_light(0)

/obj/item/stack/flag/proc/knock_down()
	upright = 0
	anchored = FALSE
	update_icon()


/obj/item/mining_scanner
	name = "deep scan device"
	desc = "A complex device used to locate ore deep underground."
	icon = 'icons/obj/device.dmi'
	icon_state = "ore"
	item_state = "electronic"
	origin_tech = list(TECH_MAGNET = 1, TECH_ENGINEERING = 1)
	matter = list(MATERIAL_STEEL = 150)
	w_class = ITEM_SIZE_SMALL
	var/scan_time = 2 SECONDS
	var/range = 2
	var/exact = FALSE

/obj/item/mining_scanner/attack_self(mob/user)
	to_chat(user, SPAN_NOTICE("You begin sweeping \the [src] about, scanning for metal deposits."))
	playsound(src, 'sounds/items/goggles_charge.ogg', 50, 1, -6)
	if(!do_after(user, scan_time))
		return
	ScanTurf(get_turf(user), user)

/obj/item/mining_scanner/proc/ScanTurf(atom/target, mob/user)
	var/list/metals = list(
		"surface minerals" = 0,
		"industrial metals" = 0,
		"precious metals" = 0,
		"precious gems" = 0,
		"nuclear fuel" = 0,
		"exotic matter" = 0,
		"anomalous matter" = 0
		)

	var/turf/Turf = get_turf(target)
	if(!Turf)
		return

	for(var/turf/simulated/mineral/T in range(range, Turf))
		if(!T.mineral)
			continue
		var/ore_type
		switch(T.mineral.name)
			if(MATERIAL_SAND, MATERIAL_GRAPHITE, MATERIAL_QUARTZ, MATERIAL_ROCK_SALT)
				ore_type = "surface minerals"
			if(MATERIAL_HEMATITE, MATERIAL_COPPER, MATERIAL_BAUXITE, MATERIAL_SPODUMENE, MATERIAL_PYRITE, MATERIAL_CINNABAR, MATERIAL_PHOSPHORITE, MATERIAL_POTASH)
				ore_type = "industrial metals"
			if(MATERIAL_GOLD, MATERIAL_SILVER, MATERIAL_RUTILE, MATERIAL_PLATINUM, MATERIAL_OSMIUM)
				ore_type = "precious metals"
			if(MATERIAL_DIAMOND)
				ore_type = "precious gems"
			if(MATERIAL_PITCHBLENDE)
				ore_type = "nuclear fuel"
			if(MATERIAL_PHORON, MATERIAL_HYDROGEN)
				ore_type = "exotic matter"
		if(ore_type)
			metals[ore_type] += T.mineral.ore_result_amount ? T.mineral.ore_result_amount : 1

	var/message = SPAN_NOTICE("The scanner beeps and displays a readout.")
	for(var/ore_type in metals)
		var/result = "no sign"
		if(!exact)
			switch(metals[ore_type])
				if(1 to 25)
					result = "trace amounts"
				if(26 to 75)
					result = "significant amounts"
				if(76 to INFINITY)
					result = "huge quantities"
		else
			result = "[metals[ore_type]]"
		message += "<br>[SPAN_NOTICE("- [result] of [ore_type].")]"
	to_chat(user, message)

/obj/item/mining_scanner/advanced
	name = "advanced ore detector"
	desc = "An advanced device used to locate ore deep underground."
	description_info = "This scanner has variable range; use the Set Scanner Range verb, or alt-click the device. Drills dig in 5x5."
	origin_tech = list(TECH_MAGNET = 4, TECH_ENGINEERING = 4)
	matter = list(MATERIAL_STEEL = 150)
	scan_time = 0.5 SECONDS
	exact = TRUE

/obj/item/mining_scanner/advanced/AltClick(mob/user)
	change_size()

/obj/item/mining_scanner/advanced/verb/change_size()
	set name = "Set Scanner Range"
	set category = "Object"
	var/custom_range = input(usr, "Scanner Range", "Pick a range to scan.") as null|anything in list(0,1,2,3,4,5,6,7)
	if(!isnull(custom_range))
		range = custom_range
		to_chat(usr, SPAN_NOTICE("Scanner will now look up to [range] tile(s) away."))


GLOBAL_LIST_EMPTY(total_extraction_beacons)

/obj/item/extraction_pack
	name = "Fulton extraction pack"
	desc = "A balloon that can be used to extract equipment or personnel to a Fulton Recovery Beacon. Anything not bolted down can be moved. Link the pack to a beacon by using the pack in hand."
	icon = 'icons/obj/fulton.dmi'
	icon_state = "extraction_pack"
	w_class = ITEM_SIZE_NORMAL
	var/obj/structure/extraction_point/beacon
	var/list/beacon_networks = list("station")
	var/uses_left = 3
	var/can_use_indoors = FALSE
	var/safe_for_living_creatures = TRUE

/obj/item/extraction_pack/examine(mob/user, distance, infix, suffix)
	. = ..()
	. += SPAN_NOTICE("It has [uses_left] use\s remaining.")

/obj/item/extraction_pack/attack_self(mob/user)
	var/list/possible_beacons = list()
	for(var/B in GLOB.total_extraction_beacons)
		var/obj/structure/extraction_point/EP = B
		if(EP.beacon_network in beacon_networks)
			possible_beacons += EP

	if(!possible_beacons.len)
		to_chat(user, SPAN_WARNING("There are no extraction beacons in existence!"))
		return

	var/obj/structure/extraction_point/A = input(user, "Select a beacon to connect to", "Balloon Extraction Pack", beacon) as null|anything in possible_beacons
	if(!A)
		return
	beacon = A
	to_chat(user, SPAN_NOTICE("You link the extraction pack to the beacon system."))

/obj/item/extraction_pack/afterattack(atom/movable/A, mob/living/carbon/human/user, flag, params)
	if(!beacon)
		to_chat(user, SPAN_WARNING("[src] is not linked to a beacon, and cannot be used."))
		return
	if(!can_use_indoors)
		var/turf/T = get_turf(A)
		if(T && !T.is_outside())
			to_chat(user, SPAN_WARNING("[src] can only be used on things that are outdoors!"))
			return
	if(!flag)
		return
	if(!istype(A))
		return
	if(!safe_for_living_creatures && check_for_living_mobs(A))
		to_chat(user, SPAN_WARNING("[src] is not safe for use with living creatures, they wouldn't survive the trip back!"))
		return
	if(!isturf(A.loc))
		return
	if(A.anchored)
		return
	to_chat(user, SPAN_NOTICE("You start attaching the pack to [A]..."))
	if(!do_after(user, 5 SECONDS, target = A))
		return
	to_chat(user, SPAN_NOTICE("You attach the pack to [A] and activate it."))
	uses_left--
	if(isliving(A))
		var/mob/living/M = A
		M.AdjustStunned(20)
		if(M.buckled)
			M.buckled.unbuckle_mob()
	else
		A.anchored = TRUE
		A.density = FALSE
	var/obj/effect/extraction_holder/holder_obj = new(A.loc)
	holder_obj.appearance = A.appearance
	A.forceMove(holder_obj)
	var/mutable_appearance/balloon2 = mutable_appearance('icons/obj/fulton_balloon.dmi', "fulton_expand")
	balloon2.pixel_y = 10
	balloon2.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	holder_obj.add_overlay(balloon2)
	sleep(4)
	var/mutable_appearance/balloon = mutable_appearance('icons/obj/fulton_balloon.dmi', "fulton_balloon")
	balloon.pixel_y = 10
	balloon.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	holder_obj.cut_overlay(balloon2)
	holder_obj.add_overlay(balloon)
	playsound(holder_obj, 'sounds/effects/weightdrop.ogg', 50, 1, -3)
	animate(holder_obj, pixel_z = 10, time = 20)
	sleep(20)
	animate(holder_obj, pixel_z = 15, time = 10)
	sleep(10)
	animate(holder_obj, pixel_z = 10, time = 10)
	sleep(10)
	animate(holder_obj, pixel_z = 15, time = 10)
	sleep(10)
	animate(holder_obj, pixel_z = 10, time = 10)
	sleep(10)
	playsound(holder_obj, 'sounds/effects/escape_pod_launch.ogg', 50, 1, -3)
	animate(holder_obj, pixel_z = 1000, time = 30)
	if(ishuman(A))
		var/mob/living/carbon/human/L = A
		L.AdjustStunned(20)
	sleep(30)
	var/list/flooring_near_beacon = list()
	if(beacon)
		for(var/turf/simulated/floor/floor in orange(1, beacon))
			flooring_near_beacon += floor
	var/turf/drop_turf = length(flooring_near_beacon) ? pick(flooring_near_beacon) : get_turf(beacon)
	if(!drop_turf)
		drop_turf = get_turf(holder_obj)
	holder_obj.forceMove(drop_turf)
	animate(holder_obj, pixel_z = 10, time = 50)
	sleep(50)
	animate(holder_obj, pixel_z = 15, time = 10)
	sleep(10)
	animate(holder_obj, pixel_z = 10, time = 10)
	sleep(10)
	var/mutable_appearance/balloon3 = mutable_appearance('icons/obj/fulton_balloon.dmi', "fulton_retract")
	balloon3.pixel_y = 10
	balloon3.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
	holder_obj.cut_overlay(balloon)
	holder_obj.add_overlay(balloon3)
	sleep(4)
	holder_obj.cut_overlay(balloon3)
	A.anchored = FALSE
	A.density = initial(A.density)
	animate(holder_obj, pixel_z = 0, time = 5)
	sleep(5)
	A.forceMove(holder_obj.loc)
	qdel(holder_obj)
	if(uses_left <= 0)
		qdel(src)

/obj/item/fulton_core
	name = "extraction beacon signaller"
	desc = "Emits a signal which Fulton recovery devices can lock onto. Activate in hand to create a beacon."
	icon = 'icons/obj/stock_parts.dmi'
	icon_state = "subspace_amplifier"

/obj/item/fulton_core/attack_self(mob/user)
	var/turf/T = get_turf(user)
	var/outdoors = T && T.is_outside()
	if(!outdoors)
		to_chat(user, SPAN_WARNING("You cannot place a recovery beacon indoors."))
		return
	if(do_after(user, 1.5 SECONDS, target = user) && !QDELETED(src) && outdoors)
		new /obj/structure/extraction_point(get_turf(user))
		qdel(src)

/obj/structure/extraction_point
	name = "Fulton recovery beacon"
	desc = "A beacon for the Fulton recovery system. Activate a pack in your hand to link it to a beacon."
	icon = 'icons/obj/fulton.dmi'
	icon_state = "extraction_point"
	anchored = TRUE
	density = FALSE
	var/beacon_network = "station"

/obj/structure/extraction_point/Initialize()
	. = ..()
	name += " ([rand(100,999)])"
	GLOB.total_extraction_beacons += src

/obj/structure/extraction_point/Destroy()
	GLOB.total_extraction_beacons -= src
	return ..()

/obj/effect/extraction_holder
	name = "extraction holder"
	desc = "you shouldn't see this"

/obj/item/extraction_pack/proc/check_for_living_mobs(atom/A)
	if(isliving(A))
		var/mob/living/L = A
		if(L.stat != DEAD)
			return TRUE
	for(var/thing in A.GetAllContents())
		if(isliving(thing))
			var/mob/living/L = thing
			if(L.stat != DEAD)
				return TRUE
	return FALSE

/obj/effect/extraction_holder/singularity_pull()
	return


/**********************Mining Equipment Voucher**********************/

/obj/item/mining_voucher
	name = "mining voucher"
	desc = "A token to redeem a piece of equipment. Use it on a mining equipment vendor."
	icon = 'icons/obj/card.dmi'
	icon_state = "data_3"
	w_class = ITEM_SIZE_TINY

/**********************Mining Point Card**********************/

/obj/item/card/mining_point_card
	name = "mining point card"
	desc = "A small card preloaded with mining points. Swipe your ID card over it to transfer the points, then discard."
	icon = 'icons/obj/card.dmi'
	icon_state = "data_1"
	var/mine_points = 500
	var/survey_points = 0

/obj/item/card/mining_point_card/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/card/id))
		var/obj/item/card/id/C = I
		if(mine_points)
			C.mining_points += mine_points
			to_chat(user, SPAN_NOTICE("You transfer [mine_points] excavation points to \the [C]."))
			mine_points = 0
		else
			to_chat(user, SPAN_NOTICE("There are no excavation points left on \the [src]."))
		if(survey_points)
			C.survey_points += survey_points
			to_chat(user, SPAN_NOTICE("You transfer [survey_points] survey points to \the [C]."))
			survey_points = 0
		else
			to_chat(user, SPAN_NOTICE("There are no survey points left on \the [src]."))
	return ..()

/obj/item/card/mining_point_card/examine(mob/user, distance, infix, suffix)
	. = ..()
	. += "There are [mine_points] excavation points on the card."
	. += "There are [survey_points] survey points on the card."

/obj/item/card/mining_point_card/survey
	mine_points = 0
	survey_points = 50


/**********************Mining Equipment Vendor**************************/

/datum/data/mining_equipment
	var/equipment_name = "generic"
	var/equipment_path = null
	var/cost = 0

/datum/data/mining_equipment/New(name, path, cost)
	src.equipment_name = name
	src.equipment_path = path
	src.cost = cost

/obj/machinery/mineral/equipment_vendor
	name = "mining equipment vendor"
	desc = "An equipment vendor for miners, points collected at an ore processor can be spent here."
	icon = 'icons/obj/vending.dmi'
	icon_state = "adh-tool"
	density = TRUE
	anchored = TRUE
	var/icon_deny = "adh-tool-deny"
	var/icon_vend = "adh-tool-vend"
	var/obj/item/card/id/inserted_id
	var/point_label = "mining points"
	var/vendor_title = "Mining Equipment Vendor"
	var/vendor_window = "miningvendor"
	var/list/prize_list = list(
		new /datum/data/mining_equipment("Ore Satchel", /obj/item/storage/ore, 50),
		new /datum/data/mining_equipment("Mining Drill", /obj/item/pickaxe, 100),
		new /datum/data/mining_equipment("Advanced Mining Drill", /obj/item/pickaxe/drill, 300),
		new /datum/data/mining_equipment("Silver Pickaxe", /obj/item/pickaxe/silver, 600),
		new /datum/data/mining_equipment("Golden Pickaxe", /obj/item/pickaxe/gold, 900),
		new /datum/data/mining_equipment("Diamond Pickaxe", /obj/item/pickaxe/diamond, 1500),
		new /datum/data/mining_equipment("Shovel", /obj/item/shovel, 50),
		new /datum/data/mining_equipment("Gas Scanner", /obj/item/device/scanner/gas, 150),
		new /datum/data/mining_equipment("Lantern", /obj/item/device/flashlight/lantern, 100),
		new /datum/data/mining_equipment("Meson Glasses", /obj/item/clothing/glasses/meson, 200),
		new /datum/data/mining_equipment("Mining Jumpsuit", /obj/item/clothing/under/rank/miner, 100),
		new /datum/data/mining_equipment("Thick Gloves", /obj/item/clothing/gloves/thick, 100),
		new /datum/data/mining_equipment("Mining Void Suit", /obj/item/clothing/suit/space/void/mining, 800),
		new /datum/data/mining_equipment("Mining Void Helmet", /obj/item/clothing/head/helmet/space/void/mining, 400),
		new /datum/data/mining_equipment("Deep Scan Device", /obj/item/mining_scanner, 250),
		new /datum/data/mining_equipment("Advanced Ore Detector", /obj/item/mining_scanner/advanced, 800),
		new /datum/data/mining_equipment("Kinetic Analyzer", /obj/item/kinetic_analyzer, 150),
		new /datum/data/mining_equipment("Class E Kinetic Accelerator", /obj/item/gun/custom_ka/frame01/prebuilt, 300),
		new /datum/data/mining_equipment("Class D Kinetic Accelerator", /obj/item/gun/custom_ka/frame02/prebuilt, 500),
		new /datum/data/mining_equipment("Class C Kinetic Accelerator", /obj/item/gun/custom_ka/frame03/prebuilt, 800),
		new /datum/data/mining_equipment("Class B Kinetic Accelerator", /obj/item/gun/custom_ka/frame04/prebuilt, 1200),
		new /datum/data/mining_equipment("Class A Kinetic Accelerator", /obj/item/gun/custom_ka/frame05/prebuilt, 2000),
		new /datum/data/mining_equipment("Fulton Extraction Pack", /obj/item/extraction_pack, 120),
		new /datum/data/mining_equipment("Fulton Recovery Beacon", /obj/item/fulton_core, 500),
		new /datum/data/mining_equipment("Point Transfer Card", /obj/item/card/mining_point_card, 500),
		new /datum/data/mining_equipment("Nanopaste Tube", /obj/item/stack/nanopaste, 1000),
		new /datum/data/mining_equipment("Smoke Bomb", /obj/item/grenade/smokebomb, 100),
		new /datum/data/mining_equipment("Stimulant Injector", /obj/item/reagent_containers/hypospray/autoinjector/stimpack, 300),
		new /datum/data/mining_equipment("Anti-rad Injector", /obj/item/reagent_containers/hypospray/autoinjector/antirad, 300),
		new /datum/data/mining_equipment("Measuring Tape", /obj/item/device/measuring_tape, 125),
		new /datum/data/mining_equipment("Standard Tablet", /obj/item/modular_computer/tablet/preset/custom_loadout/standard, 500),
		new /datum/data/mining_equipment("Advanced Tablet", /obj/item/modular_computer/tablet/preset/custom_loadout/advanced, 1000),
		new /datum/data/mining_equipment("Industrial Hardsuit", /obj/item/rig/industrial, 5000),
		new /datum/data/mining_equipment("Hardsuit Drill", /obj/item/rig_module/device/drill, 2500),
		new /datum/data/mining_equipment("Hardsuit Ore Scanner", /obj/item/rig_module/device/orescanner, 500),
		new /datum/data/mining_equipment("Hardsuit Plasma Cutter", /obj/item/rig_module/mounted/plasmacutter, 800),
		new /datum/data/mining_equipment("Hardsuit Maneuvering Jets", /obj/item/rig_module/maneuvering_jets, 600),
		new /datum/data/mining_equipment("Hardsuit AI Storage", /obj/item/rig_module/ai_container, 1200),
		new /datum/data/mining_equipment("Hardsuit Meson Optics", /obj/item/rig_module/vision/meson, 400)
	)

/obj/machinery/mineral/equipment_vendor/proc/get_points(obj/item/card/id/id)
	return id.mining_points

/obj/machinery/mineral/equipment_vendor/proc/spend_points(obj/item/card/id/id, amount)
	id.mining_points -= amount

/obj/machinery/mineral/equipment_vendor/interface_interact(mob/user)
	interact(user)
	return TRUE

/obj/machinery/mineral/equipment_vendor/interact(mob/user)
	if(!user)
		return
	var/dat = "<div class='statusDisplay'>"
	if(istype(inserted_id))
		dat += "You have [get_points(inserted_id)] [point_label] collected. <A href='?src=\ref[src];choice=eject'>Eject ID.</A><br>"
	else
		dat += "No ID inserted. <A href='?src=\ref[src];choice=insert'>Insert ID.</A><br>"
	dat += "</div>"
	dat += "<br><b>Equipment point cost list:</b><BR><table border='0' width='100%'>"
	for(var/datum/data/mining_equipment/prize in prize_list)
		dat += "<tr><td>[prize.equipment_name]</td><td>[prize.cost]</td><td><A href='?src=\ref[src];purchase=\ref[prize]'>Purchase</A></td></tr>"
	dat += "</table>"
	var/datum/browser/popup = new(user, vendor_window, vendor_title, 400, 600, src)
	popup.set_content(dat)
	popup.open()
	add_fingerprint(user)

/obj/machinery/mineral/equipment_vendor/Topic(href, href_list)
	if((. = ..()))
		return
	usr.set_machine(src)
	add_fingerprint(usr)

	if(href_list["choice"])
		if(istype(inserted_id))
			if(href_list["choice"] == "eject")
				to_chat(usr, SPAN_NOTICE("You eject the ID from [src]'s card slot."))
				if(ishuman(usr) || isrobot(usr))
					usr.put_in_hands(inserted_id)
				else
					inserted_id.forceMove(get_turf(src))
				inserted_id = null
		else if(href_list["choice"] == "insert")
			var/obj/item/card/id/I = usr.get_active_hand()
			if(istype(I) && !inserted_id && usr.unEquip(I))
				I.forceMove(src)
				inserted_id = I
				to_chat(usr, SPAN_NOTICE("You insert the ID into [src]'s card slot."))
			else
				to_chat(usr, SPAN_WARNING("No valid ID."))
				flick(icon_deny, src)

	if(href_list["purchase"])
		if(istype(inserted_id))
			var/datum/data/mining_equipment/prize = locate(href_list["purchase"])
			if(!prize || !(prize in prize_list))
				to_chat(usr, SPAN_WARNING("Error: Invalid choice!"))
				flick(icon_deny, src)
				return TRUE
			if(prize.cost > get_points(inserted_id))
				to_chat(usr, SPAN_WARNING("Error: Insufficient points for [prize.equipment_name]!"))
				flick(icon_deny, src)
			else
				spend_points(inserted_id, prize.cost)
				to_chat(usr, SPAN_NOTICE("[src] clanks to life briefly before vending [prize.equipment_name]!"))
				new prize.equipment_path(drop_location())
				flick(icon_vend, src)
		else
			to_chat(usr, SPAN_WARNING("Error: Please insert a valid ID!"))
			flick(icon_deny, src)

	if(istype(usr))
		interact(usr)
	return TRUE

/obj/machinery/mineral/equipment_vendor/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/mining_voucher))
		RedeemVoucher(I, user)
		return TRUE
	if(istype(I, /obj/item/card/id))
		if(!inserted_id && user.unEquip(I))
			I.forceMove(src)
			inserted_id = I
			to_chat(user, SPAN_NOTICE("You insert the ID into [src]'s card slot."))
			interact(user)
		return TRUE
	return ..()

/obj/machinery/mineral/equipment_vendor/proc/RedeemVoucher(obj/item/mining_voucher/voucher, mob/redeemer)
	var/selection = input(redeemer, "Pick your equipment", "Mining Voucher Redemption") as null|anything in list("Mining Drill", "Advanced Mining Drill", "Silver Pickaxe", "Deep Scan Device", "Advanced Ore Detector", "Fulton Extraction Pack")
	if(!selection || !Adjacent(redeemer) || voucher.loc != redeemer)
		return
	switch(selection)
		if("Mining Drill")
			new /obj/item/pickaxe(drop_location())
		if("Advanced Mining Drill")
			new /obj/item/pickaxe/drill(drop_location())
		if("Silver Pickaxe")
			new /obj/item/pickaxe/silver(drop_location())
		if("Deep Scan Device")
			new /obj/item/mining_scanner(drop_location())
		if("Advanced Ore Detector")
			new /obj/item/mining_scanner/advanced(drop_location())
		if("Fulton Extraction Pack")
			new /obj/item/extraction_pack(drop_location())
	qdel(voucher)

/obj/machinery/mineral/equipment_vendor/proc/new_prize(name, path, cost)
	if(!cost)
		cost = 100
	if(!path)
		path = /obj/item/pickaxe
	if(!name)
		name = "Generic Entry"
	prize_list += new /datum/data/mining_equipment(name, path, cost)

/obj/machinery/mineral/equipment_vendor/Destroy()
	if(inserted_id)
		inserted_id.forceMove(get_turf(src))
		inserted_id = null
	return ..()


/obj/machinery/mineral/equipment_vendor/survey
	name = "exploration equipment vendor"
	desc = "An equipment vendor for explorers; points collected with a survey scanner can be spent here."
	point_label = "survey points"
	vendor_title = "Survey Equipment Vendor"
	vendor_window = "surveyvendor"
	prize_list = list(
		new /datum/data/mining_equipment("Marker Beacons", /obj/item/stack/flag/yellow, 10),
		new /datum/data/mining_equipment("Whiskey", /obj/item/reagent_containers/food/drinks/bottle/whiskey, 120),
		new /datum/data/mining_equipment("Deep Scan Device", /obj/item/mining_scanner, 100),
		new /datum/data/mining_equipment("Advanced Ore Detector", /obj/item/mining_scanner/advanced, 300),
		new /datum/data/mining_equipment("Fulton Recovery Beacon", /obj/item/fulton_core, 100),
		new /datum/data/mining_equipment("Fulton Extraction Pack", /obj/item/extraction_pack, 50),
		new /datum/data/mining_equipment("Survey Point Card", /obj/item/card/mining_point_card/survey, 50),
		new /datum/data/mining_equipment("Shovel", /obj/item/shovel, 20),
		new /datum/data/mining_equipment("Lantern", /obj/item/device/flashlight/lantern, 30),
		new /datum/data/mining_equipment("Gas Scanner", /obj/item/device/scanner/gas, 50),
		new /datum/data/mining_equipment("Meson Glasses", /obj/item/clothing/glasses/meson, 75),
		new /datum/data/mining_equipment("Standard Tablet", /obj/item/modular_computer/tablet/preset/custom_loadout/standard, 100),
		new /datum/data/mining_equipment("Advanced Tablet", /obj/item/modular_computer/tablet/preset/custom_loadout/advanced, 300),
		new /datum/data/mining_equipment("Stimulant Injector", /obj/item/reagent_containers/hypospray/autoinjector/stimpack, 30),
		new /datum/data/mining_equipment("Anti-rad Injector", /obj/item/reagent_containers/hypospray/autoinjector/antirad, 30),
		new /datum/data/mining_equipment("Measuring Tape", /obj/item/device/measuring_tape, 25)
	)

/obj/machinery/mineral/equipment_vendor/survey/get_points(obj/item/card/id/id)
	return id.survey_points

/obj/machinery/mineral/equipment_vendor/survey/spend_points(obj/item/card/id/id, amount)
	id.survey_points -= amount

/obj/item/lazarus_injector
	name = "lazarus injector"
	desc = "An injector with a cocktail of nanomachines and chemicals, this device can seemingly raise animals from the dead, making them become friendly to the user. Unfortunately, the process is useless on higher forms of life and incredibly costly, so these were hidden in storage until an executive thought they'd be great motivation for some of their employees."
	icon = 'icons/obj/syringe.dmi'
	icon_state = "hypo"
	item_state = "hypo"
	throwforce = 0
	w_class = ITEM_SIZE_SMALL
	throw_range = 5
	/// Can this still be used?
	var/loaded = TRUE
	/// Injector malfunctioning?
	var/malfunctioning = FALSE

/obj/item/lazarus_injector/attack(mob/living/M, mob/living/user, target_zone, animate = TRUE)
	if(!loaded || !isanimal(M))
		return ..()
	var/mob/living/simple_animal/target_animal = M
	if(target_animal.stat != DEAD)
		to_chat(user, SPAN_INFO("\The [src] is only effective on the dead."))
		return TRUE
	if(ishostile(target_animal))
		var/mob/living/simple_animal/hostile/target_hostile = target_animal
		if(malfunctioning)
			target_hostile.faction = "lazarus_[REF(user)]"
			target_hostile.attack_same = TRUE
			target_hostile.friends += user
			log_game("[key_name(user)] has revived hostile mob [key_name(target_animal)] with a malfunctioning lazarus injector")
		else
			target_hostile.faction = MOB_FACTION_NEUTRAL
			target_hostile.attack_same = FALSE
	else
		target_animal.faction = MOB_FACTION_NEUTRAL
	target_animal.revive()
	loaded = FALSE
	user.visible_message(
		SPAN_NOTICE("[user] injects \the [target_animal] with \the [src], reviving it."),
		SPAN_NOTICE("You inject \the [target_animal] with \the [src], reviving it.")
	)
	playsound(src, 'sounds/effects/refill.ogg', 50, TRUE)
	return TRUE

/obj/item/lazarus_injector/emp_act(severity)
	..()
	if(!malfunctioning)
		malfunctioning = TRUE

/obj/item/lazarus_injector/examine(mob/user, distance)
	. = ..()
	if(!loaded)
		to_chat(user, SPAN_INFO("\The [src] is empty."))
	if(malfunctioning)
		to_chat(user, SPAN_INFO("The display on \the [src] seems to be flickering."))

/**********************Modular Kinetic Accelerators**************************/

/obj/item/gun/custom_ka
	name = null
	desc = "A kinetic accelerator assembly."
	icon = 'icons/obj/kinetic_accelerators.dmi'
	icon_state = ""
	item_state = "kineticgun"
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	slot_flags = SLOT_BELT
	matter = list(MATERIAL_STEEL = 2000)
	w_class = ITEM_SIZE_NORMAL
	origin_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2)
	has_safety = FALSE
	has_unique_gun_action = TRUE
	fire_sound_text = "kinetic blast"
	burst = 1
	fire_delay = 0
	burst_delay = 2
	move_delay = 1
	fire_sound = 'sounds/weapons/kinetic_accel.ogg'
	accuracy = 0
	scoped_accuracy = null
	burst_accuracy = list(0)
	dispersion = list(0)
	sel_mode = 1
	firemodes = list()

	var/official_name
	var/custom_name
	var/require_wield = FALSE
	var/build_name = ""
	var/obj/item/custom_ka_upgrade/cells/installed_cell
	var/obj/item/custom_ka_upgrade/barrels/installed_barrel
	var/obj/item/custom_ka_upgrade/upgrade_chips/installed_upgrade_chip

	var/damage_increase = 0
	var/firedelay_increase = 0
	var/range_increase = 0
	var/recoil_increase = 0
	var/cost_increase = 0
	var/cell_increase = 0
	var/capacity_increase = 0
	var/mod_limit_increase = 0
	var/aoe_increase = 0
	var/current_highest_mod = 0

	var/is_emagged = FALSE
	var/is_emped = FALSE
	var/can_disassemble_cell = TRUE
	var/can_disassemble_barrel = TRUE

/obj/item/gun/custom_ka/examine(mob/user)
	. = ..()
	if(installed_upgrade_chip)
		to_chat(user, "It is equipped with \the [installed_barrel], \the [installed_cell], and \the [installed_upgrade_chip].")
	else if(installed_barrel)
		to_chat(user, "It is equipped with \the [installed_barrel] and \the [installed_cell]. It has space for an upgrade chip.")
	else if(installed_cell)
		to_chat(user, "It is equipped with \the [installed_cell]. The assembly lacks a barrel installation.")
	if(installed_barrel)
		if(custom_name)
			to_chat(user, "[custom_name] is written crudely in pen across the side, covering up the official designation.")
		else
			to_chat(user, "The official designation \"[official_name]\" is etched neatly on the side.")
	if(installed_cell)
		to_chat(user, "It has <b>[get_ammo()]</b> shots remaining.")
	return .

/obj/item/gun/custom_ka/get_ammo()
	if(!installed_cell || !installed_cell.stored_charge)
		return 0
	return round(installed_cell.stored_charge / cost_increase)

/obj/item/gun/custom_ka/emag_act(remaining_charges, mob/user, emag_source)
	if(user)
		to_chat(user, SPAN_WARNING("You override the safeties on \the [src]..."))
	is_emagged = TRUE
	return 1

/obj/item/gun/custom_ka/emp_act(severity)
	. = ..()
	is_emped = TRUE
	return TRUE

/obj/item/gun/custom_ka/unique_action(mob/user)
	if(!(user.can_wield_item(src) && is_held_twohanded(user)))
		to_chat(user, SPAN_WARNING("You must be holding \the [src] with two hands to do this!"))
		return
	if(installed_cell)
		installed_cell.attack_self(user)
	if(installed_barrel)
		installed_barrel.attack_self(user)
	if(installed_upgrade_chip)
		installed_upgrade_chip.attack_self(user)

/obj/item/gun/custom_ka/attack_self(mob/user)
	unique_action(user)

/obj/item/gun/custom_ka/Fire(atom/target, mob/living/user, clickparams, pointblank = 0, reflex = 0, set_click_cooldown = TRUE, automatic = FALSE)
	if(!user)
		return ..()
	if(require_wield && !(user.can_wield_item(src) && is_held_twohanded(user)))
		to_chat(user, SPAN_WARNING("\The [src] is too heavy to fire with one hand!"))
		return
	if(!check_fire_conditions(user))
		return
	return ..()

/obj/item/gun/custom_ka/proc/check_fire_conditions(mob/living/user)
	var/warning_message
	var/disaster

	if((is_emped && prob(10)) || prob(1))
		var/list/warning_messages = list(
			"ERROR CODE: ERROR CODE",
			"ERROR CODE: PLEASE REPORT THIS",
			"ERROR CODE: OH GOD HELP",
			"ERROR CODE: 404 NOT FOUND",
			"ERROR CODE: KEYBOARD NOT FOUND, PRESS F11 TO CONTINUE",
			"ERROR CODE: CLICK OKAY TO CONTINUE",
			"ERROR CODE: AN ERROR HAS OCCURED TRYING TO DISPLAY AN ERROR CODE",
			"ERROR CODE: NO ERROR CODE FOUND",
			"ERROR CODE: LOADING.."
		)
		if(is_emped)
			warning_message = pick(warning_messages)
			sparks(3, 0, src.loc)
	else if(!installed_cell || !installed_barrel)
		if(!is_emagged || (is_emped && prob(5)))
			warning_message = "ERROR CODE: 0"
		else
			disaster = "spark"
	else if(damage_increase <= 0)
		if(!is_emagged || (is_emped && prob(5)))
			warning_message = "ERROR CODE: 100"
		else
			disaster = "overheat"
	else if(range_increase < 2)
		if(!is_emagged || (is_emped && prob(5)))
			warning_message = "ERROR CODE: 101"
		else
			disaster = "explode"
	else if(cost_increase > cell_increase)
		if(!is_emagged || (is_emped && prob(5)))
			warning_message = "ERROR CODE: 102"
		else
			disaster = "overheat"
	else if(capacity_increase < 0)
		if(!is_emagged || (is_emped && prob(5)))
			warning_message = "ERROR CODE: 201"
		else
			disaster = "overheat"
	else if(mod_limit_increase < current_highest_mod)
		if(is_emagged || (is_emped && prob(5)))
			warning_message = "ERROR CODE: 202"
		else
			disaster = "overheat"

	if(warning_message)
		to_chat(user, "<b>[src]</b> flashes, \"[warning_message].\"")
		playsound(src, 'sounds/machines/buzz-two.ogg', 50, 0)
		handle_click_empty(user)
		user.setClickCooldown(CLICK_CD_QUICK * 4)
		return FALSE

	switch(disaster)
		if("spark")
			to_chat(user, SPAN_DANGER("\The [src] sparks!"))
			sparks(3, 0, src.loc)
		if("overheat")
			to_chat(user, SPAN_DANGER("\The [src] turns red hot!"))
			user.IgniteMob()
		if("explode")
			to_chat(user, SPAN_DANGER("\The [src] violently explodes!"))
			explosion(get_turf(src), 0, 1, 2, 4)
			qdel(src)

	return !QDELETED(src)

/obj/item/gun/custom_ka/consume_next_projectile()
	if(!installed_cell || !installed_barrel || installed_cell.stored_charge < cost_increase)
		return null

	installed_cell.stored_charge -= cost_increase

	installed_cell.on_fire(src)
	if(installed_upgrade_chip)
		installed_upgrade_chip.on_fire(src)
	installed_barrel.on_fire(src)

	var/turf/T = get_turf(src)
	if(T)
		var/pressure = 0
		var/datum/gas_mixture/environment = T.return_air()
		if(environment)
			pressure = environment.return_pressure()
		if(ispath(installed_barrel.projectile_type, /obj/item/projectile/kinetic))
			var/obj/item/projectile/kinetic/shot_projectile = new installed_barrel.projectile_type(T)
			if(pressure > ONE_ATMOSPHERE * 0.4)
				shot_projectile.base_damage = 5
			else
				shot_projectile.base_damage = damage_increase
			shot_projectile.mineral_damage = damage_increase
			shot_projectile.range = range_increase
			shot_projectile.aoe = max(1, aoe_increase)
			return shot_projectile
		if(ispath(installed_barrel.projectile_type, /obj/item/projectile/beam))
			var/obj/item/projectile/beam/shot_projectile = new installed_barrel.projectile_type(T)
			shot_projectile.damage = damage_increase
			shot_projectile.range = range_increase
			return shot_projectile
	return null

/obj/item/gun/custom_ka/Initialize()
	. = ..()
	START_PROCESSING(SSprocessing, src)
	if(installed_cell)
		installed_cell = new installed_cell(src)
	if(installed_barrel)
		installed_barrel = new installed_barrel(src)
	if(installed_upgrade_chip)
		installed_upgrade_chip = new installed_upgrade_chip(src)
	update_stats()
	update_icon()

/obj/item/gun/custom_ka/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	QDEL_NULL(installed_cell)
	QDEL_NULL(installed_barrel)
	QDEL_NULL(installed_upgrade_chip)
	return ..()

/obj/item/gun/custom_ka/Process()
	if(installed_cell)
		installed_cell.on_update(src)
	if(installed_barrel)
		installed_barrel.on_update(src)
	if(installed_upgrade_chip)
		installed_upgrade_chip.on_update(src)

/obj/item/gun/custom_ka/on_update_icon()
	cut_overlays()
	var/mob/living/M = loc
	if(istype(M) && wielded_item_state)
		if(M.can_wield_item(src) && is_held_twohanded(M))
			item_state_slots[slot_l_hand_str] = wielded_item_state
			item_state_slots[slot_r_hand_str] = wielded_item_state
		else
			item_state_slots[slot_l_hand_str] = initial(item_state)
			item_state_slots[slot_r_hand_str] = initial(item_state)

	var/list/name_list = list("", "", "", "")
	name_list[3] = build_name

	if(installed_upgrade_chip)
		add_overlay(installed_upgrade_chip.icon_state)
		name_list[4] = installed_upgrade_chip.build_name

	if(installed_cell)
		add_overlay(installed_cell.icon_state)
		name_list[1] = installed_cell.build_name

	if(installed_barrel)
		add_overlay(installed_barrel.icon_state)
		name_list[2] = installed_barrel.build_name

	official_name = sanitize(jointext(name_list, " "))

	if(installed_barrel)
		if(custom_name)
			name = custom_name
		else
			name = "custom kinetic accelerator"
	else
		name = initial(name)
	update_held_icon()
	update_gun_actions()

/obj/item/gun/custom_ka/proc/update_stats()
	damage_increase = initial(damage_increase)
	firedelay_increase = initial(firedelay_increase)
	range_increase = initial(range_increase)
	recoil_increase = initial(recoil_increase)
	cost_increase = initial(cost_increase)
	cell_increase = initial(cell_increase)
	capacity_increase = initial(capacity_increase)
	mod_limit_increase = initial(mod_limit_increase)
	aoe_increase = initial(aoe_increase)
	fire_sound = initial(fire_sound)
	current_highest_mod = 0

	if(installed_cell)
		damage_increase += installed_cell.damage_increase
		firedelay_increase += installed_cell.firedelay_increase
		range_increase += installed_cell.range_increase
		recoil_increase += installed_cell.recoil_increase
		cost_increase += installed_cell.cost_increase
		cell_increase += installed_cell.cell_increase
		capacity_increase += installed_cell.capacity_increase
		mod_limit_increase += installed_cell.mod_limit_increase
		aoe_increase += installed_cell.aoe_increase
		current_highest_mod = max(-installed_cell.capacity_increase, current_highest_mod)

	if(installed_barrel)
		fire_sound = installed_barrel.fire_sound
		damage_increase += installed_barrel.damage_increase
		firedelay_increase += installed_barrel.firedelay_increase
		range_increase += installed_barrel.range_increase
		recoil_increase += installed_barrel.recoil_increase
		cost_increase += installed_barrel.cost_increase
		cell_increase += installed_barrel.cell_increase
		capacity_increase += installed_barrel.capacity_increase
		mod_limit_increase += installed_barrel.mod_limit_increase
		aoe_increase += installed_barrel.aoe_increase
		current_highest_mod = max(-installed_barrel.capacity_increase, current_highest_mod)

	if(installed_upgrade_chip)
		damage_increase += installed_upgrade_chip.damage_increase
		firedelay_increase += installed_upgrade_chip.firedelay_increase
		range_increase += installed_upgrade_chip.range_increase
		recoil_increase += installed_upgrade_chip.recoil_increase
		cost_increase += installed_upgrade_chip.cost_increase
		cell_increase += installed_upgrade_chip.cell_increase
		capacity_increase += installed_upgrade_chip.capacity_increase
		mod_limit_increase += installed_upgrade_chip.mod_limit_increase
		aoe_increase += installed_upgrade_chip.aoe_increase
		current_highest_mod = max(-installed_upgrade_chip.capacity_increase, current_highest_mod)

	cell_increase = max(cell_increase, 0)
	cost_increase = max(cost_increase, 1)
	recoil_increase = max(recoil_increase, 1)
	firedelay_increase = max(firedelay_increase, 0.125 SECONDS)

	aoe_increase += round(damage_increase / 30)
	aoe_increase = max(1, aoe_increase)

	fire_delay = firedelay_increase
	accuracy = round(recoil_increase * 0.25)

/obj/item/gun/custom_ka/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/pen))
		var/new_name = sanitize(tgui_input_text(user, "Enter a custom name for your [name]", "Set Name"))
		if(!new_name)
			return TRUE
		custom_name = new_name
		to_chat(user, "You label \the [name] as \"[custom_name]\"")
		update_icon()
		return TRUE
	if(isWrench(attacking_item))
		if(installed_upgrade_chip)
			playsound(src, 'sounds/items/Ratchet.ogg', 50, 1)
			to_chat(user, "You remove \the [installed_upgrade_chip].")
			installed_upgrade_chip.forceMove(user.loc)
			installed_upgrade_chip = null
			update_stats()
			update_icon()
		else if(installed_barrel && can_disassemble_barrel)
			playsound(src, 'sounds/items/Ratchet.ogg', 50, 1)
			to_chat(user, "You remove \the [installed_barrel].")
			installed_barrel.forceMove(user.loc)
			installed_barrel = null
			update_stats()
			update_icon()
		else if(installed_cell && can_disassemble_cell)
			playsound(src, 'sounds/items/Ratchet.ogg', 50, 1)
			to_chat(user, "You remove \the [installed_cell].")
			installed_cell.forceMove(user.loc)
			installed_cell = null
			update_stats()
			update_icon()
		else if(ammo_display)
			return ..(attacking_item, user, params)
		else
			to_chat(user, "There is nothing to remove from \the [src].")
		return TRUE
	if(istype(attacking_item, /obj/item/custom_ka_upgrade/cells))
		if(installed_cell)
			to_chat(user, "There is already \an [installed_cell] installed.")
		else
			var/obj/item/custom_ka_upgrade/cells/tempvar = attacking_item
			user.remove_from_mob(tempvar)
			tempvar.forceMove(src)
			installed_cell = tempvar
			update_stats()
			update_icon()
			playsound(src, 'sounds/items/Wirecutter.ogg', 50, 0)
		return TRUE
	if(istype(attacking_item, /obj/item/custom_ka_upgrade/barrels))
		if(!installed_cell)
			to_chat(user, "You must install a power cell before installing \the [attacking_item].")
		else if(installed_barrel)
			to_chat(user, "There is already \an [installed_barrel] installed.")
		else
			var/obj/item/custom_ka_upgrade/barrels/tempvar = attacking_item
			user.remove_from_mob(tempvar)
			tempvar.forceMove(src)
			installed_barrel = tempvar
			update_stats()
			update_icon()
			playsound(src, 'sounds/items/Wirecutter.ogg', 50, 0)
		return TRUE
	if(istype(attacking_item, /obj/item/custom_ka_upgrade/upgrade_chips))
		if(!installed_cell || !installed_barrel)
			to_chat(user, "A barrel and a cell need to be installed before you install \the [attacking_item].")
		else if(installed_upgrade_chip)
			to_chat(user, "There is already \an [installed_upgrade_chip] installed.")
		else if(installed_cell.disallow_chip)
			to_chat(user, "\The [installed_cell] prevents you from installing \the [attacking_item]!")
		else if(installed_barrel.disallow_chip)
			to_chat(user, "\The [installed_barrel] prevents you from installing \the [attacking_item]!")
		else
			var/obj/item/custom_ka_upgrade/upgrade_chips/tempvar = attacking_item
			user.remove_from_mob(tempvar)
			tempvar.forceMove(src)
			installed_upgrade_chip = tempvar
			update_stats()
			update_icon()
			playsound(src, 'sounds/items/Wirecutter.ogg', 50, 0)
		return TRUE
	if(istype(installed_cell, /obj/item/custom_ka_upgrade/cells/loader))
		if(installed_cell.attackby(attacking_item, user))
			return TRUE
	return ..()

/obj/item/custom_ka_upgrade
	name = null
	icon = 'icons/obj/kinetic_accelerators.dmi'
	icon_state = ""
	var/build_name = ""
	var/damage_increase = 0
	var/firedelay_increase = 0
	var/range_increase = 0
	var/recoil_increase = 0
	var/cost_increase = 0
	var/cell_increase = 0
	var/capacity_increase = 0
	var/mod_limit_increase = 0
	var/aoe_increase = 0
	var/disallow_chip = FALSE

/obj/item/custom_ka_upgrade/proc/on_update(obj/item/gun/custom_ka/the_gun)
	return

/obj/item/custom_ka_upgrade/proc/on_fire(obj/item/gun/custom_ka/the_gun)
	return

/obj/item/custom_ka_upgrade/cells
	name = null
	origin_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_MAGNET = 2, TECH_POWER = 2)
	var/last_pump = 0
	var/stored_charge = 0
	var/pump_restore = 0
	var/pump_delay = 0
	var/is_pumping = FALSE

/obj/item/custom_ka_upgrade/cells/attack_self(mob/user)
	if(is_pumping)
		return
	if(pump_restore)
		is_pumping = TRUE
		if(stored_charge >= cell_increase)
			to_chat(user, SPAN_WARNING("The pump on \the [src] refuses to move."))
		else
			if(!pump_delay || do_after(user, pump_delay, do_flags = (DO_SHOW_USER | DO_USER_CAN_MOVE | DO_USER_CAN_TURN)))
				if(last_pump < world.time)
					if(isturf(src.loc))
						to_chat(user, SPAN_NOTICE("You pump \the [src]."))
					else
						to_chat(user, SPAN_NOTICE("You pump \the [src.loc]."))
					last_pump = world.time + 100
				stored_charge = min(stored_charge + pump_restore, cell_increase)
				playsound(src, 'sounds/weapons/kinetic_reload.ogg', 50, FALSE)
		is_pumping = FALSE
		user.setClickCooldown(CLICK_CD_QUICK)

/obj/item/custom_ka_upgrade/cells/proc/get_external_cell(obj/item/gun/custom_ka/the_gun)
	var/atom/holder = the_gun.loc
	if(!holder)
		return null
	if(istype(holder, /mob/living/exosuit))
		var/mob/living/exosuit/exosuit = holder
		return exosuit.get_cell(FALSE, ME_ANY_POWER)
	return holder.get_cell()

/obj/item/custom_ka_upgrade/cells/cell01
	name = "pump recharging KA cell"
	build_name = "pump-recharging"
	desc = "A very basic power cell and pump action combo that stores 4 charges. Low capacity however it has slightly increased range."
	icon_state = "cell01"
	firedelay_increase = 0.25 SECONDS
	range_increase = 2
	recoil_increase = -3
	cell_increase = 4
	capacity_increase = -1
	mod_limit_increase = 0
	pump_restore = 1
	pump_delay = 0.4 SECONDS
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 1, TECH_POWER = 1)

/obj/item/custom_ka_upgrade/cells/cell02
	name = "advanced pump recharging KA cell"
	build_name = "pump-recharging"
	desc = "A somewhat more advanced, standard issue pump and cell assembly that stores charges up to a capacity of 12. Can fire and pump quite quickly."
	icon_state = "cell02"
	firedelay_increase = 0.1 SECONDS
	recoil_increase = 1
	cell_increase = 12
	capacity_increase = -2
	mod_limit_increase = 0
	pump_restore = 1
	pump_delay = 0.3 SECONDS
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 1, TECH_MAGNET = 1, TECH_POWER = 3)

/obj/item/custom_ka_upgrade/cells/cell03
	name = "kinetic charging KA cell"
	build_name = "kinetic"
	desc = "A complex pump and cell assembly that uses the kinetic energy of an initial pump to significantly charge the cell. Deals increased damage at the cost of reduced firerate."
	icon_state = "cell03"
	damage_increase = 10
	firedelay_increase = 0.5 SECONDS
	cost_increase = -1
	cell_increase = 40
	capacity_increase = -3
	mod_limit_increase = 0
	pump_restore = 40
	pump_delay = 1 SECONDS
	origin_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_MAGNET = 2, TECH_POWER = 3)

/obj/item/custom_ka_upgrade/cells/cell04
	name = "uranium charging KA cell"
	build_name = "recharging"
	desc = "A pumpless cell assembly that contains a miniaturized nuclear reactor housed safely inside the assembly. Recharges the cell shortly over time, however deals slightly reduced damage."
	icon_state = "cell04"
	firedelay_increase = 0.1 SECONDS
	damage_increase = -5
	recoil_increase = 0
	cost_increase = 0
	cell_increase = 60
	capacity_increase = -4
	mod_limit_increase = 0
	pump_restore = 0
	pump_delay = 0
	origin_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_MAGNET = 3, TECH_POWER = 5)

/obj/item/custom_ka_upgrade/cells/cell04/on_update(obj/item/gun/custom_ka/the_gun)
	stored_charge = min(stored_charge + 3, cell_increase)

/obj/item/custom_ka_upgrade/cells/cell05
	name = "recoil reloader KA cell"
	build_name = "recoil-reloading"
	desc = "A very experimental and well designed cell and pump assembly that converts some of the kinetic energy from the weapon's recoil into usable energy. Only works if the recoil is high enough. Contains a basic top-mounted pump just in case, however it blocks the chip slot."
	icon_state = "cell05"
	firedelay_increase = 0.4 SECONDS
	damage_increase = 0
	recoil_increase = -5
	cost_increase = -3
	cell_increase = 80
	capacity_increase = -5
	mod_limit_increase = 0
	pump_restore = 5
	pump_delay = 0.5 SECONDS
	origin_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 5, TECH_PHORON = 5)
	disallow_chip = TRUE

/obj/item/custom_ka_upgrade/cells/cell05/on_fire(obj/item/gun/custom_ka/the_gun)
	if(the_gun.recoil_increase > 0)
		stored_charge = min(stored_charge + min(the_gun.recoil_increase * 2, the_gun.cost_increase * 0.5), cell_increase)

/obj/item/custom_ka_upgrade/cells/cyborg
	name = "cyborg KA cell"
	build_name = "battery powered"
	desc = "A pumpless cell assembly that leaches power from the cyborg's internal battery."
	icon_state = "cell_cyborg"
	damage_increase = 0
	recoil_increase = 0
	cost_increase = 0
	cell_increase = 20
	capacity_increase = 0
	mod_limit_increase = 0
	firedelay_increase = 0.25 SECONDS
	pump_restore = 0
	pump_delay = 0
	origin_tech = list()

/obj/item/custom_ka_upgrade/cells/cyborg/on_update(obj/item/gun/custom_ka/the_gun)
	var/charge_to_give = cell_increase - stored_charge
	if(charge_to_give <= 0)
		return
	var/obj/item/cell/external = get_external_cell(the_gun)
	if(istype(external) && external.use(charge_to_give * 5))
		stored_charge += charge_to_give

/obj/item/custom_ka_upgrade/cells/exosuit
	name = "exosuit KA cell"
	build_name = "battery powered"
	desc = "A pumpless cell assembly that leaches power from the exosuit's power core."
	icon_state = "cell_cyborg"
	damage_increase = 0
	recoil_increase = 0
	cost_increase = 0
	cell_increase = 150
	capacity_increase = 0
	mod_limit_increase = 0
	firedelay_increase = 0.1 SECONDS
	pump_restore = 0
	pump_delay = 0
	origin_tech = list()

/obj/item/custom_ka_upgrade/cells/exosuit/on_update(obj/item/gun/custom_ka/the_gun)
	var/charge_to_give = cell_increase - stored_charge
	if(charge_to_give <= 0)
		return
	var/obj/item/cell/external = get_external_cell(the_gun)
	if(istype(external) && external.use(charge_to_give * 5))
		stored_charge += charge_to_give

/obj/item/custom_ka_upgrade/cells/illegal
	name = "pump action KA cell"
	build_name = "pump-action"
	desc = "A clusterfuck of circuitry and battery parts all snuggly fit inside a solid, static plastisteel frame. A single pump is enough to fully charge any set-up."
	icon_state = "cell_illegal"
	firedelay_increase = 0
	recoil_increase = 0
	cost_increase = -100
	stored_charge = 5
	cell_increase = 5
	capacity_increase = 0
	mod_limit_increase = 0
	pump_restore = 30
	pump_delay = 0.3 SECONDS
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_MAGNET = 3, TECH_POWER = 3, TECH_ESOTERIC = 4)

/obj/item/custom_ka_upgrade/cells/inertia_charging
	name = "inertial charging KA cell"
	build_name = "inertial recharging"
	desc = "A curious cell and pump combo that automatically charges based on how much charge is already present in the cell."
	icon_state = "cell_burst"
	firedelay_increase = 0.1 SECONDS
	damage_increase = 0
	recoil_increase = 0
	cost_increase = 0
	cell_increase = 30
	capacity_increase = -4
	mod_limit_increase = 0
	pump_restore = 3
	pump_delay = 0.3 SECONDS
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_MAGNET = 4, TECH_POWER = 6)

/obj/item/custom_ka_upgrade/cells/inertia_charging/on_update(obj/item/gun/custom_ka/the_gun)
	stored_charge = min(stored_charge + round(stored_charge * 0.2), cell_increase)

/obj/item/custom_ka_upgrade/cells/loader
	name = "phoron loading KA cell"
	build_name = "phoron loading"
	desc = "A bottom feeding mount that accepts sheets of phoron, and processes them into useable energy. Wildly inefficient and expensive to maintain, however the charge lasts a while and the damage boost makes it worth it."
	icon_state = "cell_phoronloader"
	damage_increase = 10
	recoil_increase = 2
	cell_increase = 250
	capacity_increase = -5
	pump_restore = 0
	pump_delay = 0
	origin_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 6, TECH_PHORON = 5)
	var/type_to_take = MATERIAL_PHORON
	var/charge_per_sheet = 100

/obj/item/custom_ka_upgrade/cells/loader/attackby(obj/item/attacking_item, mob/user, params)
	var/obj/item/stack/material/the_sheet = attacking_item
	if(istype(the_sheet) && the_sheet.default_type == type_to_take)
		if(stored_charge + charge_per_sheet > cell_increase)
			to_chat(user, SPAN_NOTICE("You can't put any more \the [attacking_item] into \the [src]."))
			return TRUE
		if(!the_sheet.use(1))
			return TRUE
		stored_charge += charge_per_sheet
		user.visible_message(
			SPAN_NOTICE("\The [user] inserts a sheet of [attacking_item] into \the [src]."),
			SPAN_NOTICE("You insert a sheet of [attacking_item] into \the [src]."),
			SPAN_NOTICE("You hear mechanical whirring."))
		return TRUE
	return FALSE

/obj/item/custom_ka_upgrade/cells/loader/uranium
	name = "uranium loading KA cell"
	build_name = "uranium loading"
	desc = "A bottom feeding mount that accepts sheets of uranium, and processes them into useable energy. Wildly inefficient and expensive to maintain, however the charge lasts a while."
	icon_state = "cell_uraniumloader"
	cell_increase = 300
	capacity_increase = -5
	firedelay_increase = 0.5 SECONDS
	pump_restore = 0
	pump_delay = 0
	origin_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 6)
	type_to_take = MATERIAL_URANIUM
	charge_per_sheet = 75

/obj/item/custom_ka_upgrade/cells/loader/hydrogen
	name = "hydrogen loading KA cell"
	build_name = "hydrogen loading"
	desc = "A bottom feeding mount that accepts sheets of metallic hydrogen, and processes them into useable energy. Wildly inefficient and expensive to maintain."
	icon_state = "cell_hydrogenloader"
	cell_increase = 100
	capacity_increase = -4
	pump_restore = 0
	pump_delay = 0
	origin_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 5, TECH_MAGNET = 4, TECH_POWER = 4)
	type_to_take = MATERIAL_HYDROGEN
	charge_per_sheet = 90

/obj/item/custom_ka_upgrade/barrels
	name = null
	origin_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2, TECH_MAGNET = 2)
	var/fire_sound = 'sounds/weapons/kinetic_accel.ogg'
	var/projectile_type = /obj/item/projectile/kinetic

/obj/item/custom_ka_upgrade/barrels/barrel01
	name = "standard core KA power converter"
	build_name = "'Standard'"
	desc = "A very standard kinetic accelerator energy converter and barrel assembly. Has poor range and firerate, but gets the job done."
	icon_state = "barrel01"
	damage_increase = 15
	firedelay_increase = 1 SECONDS
	range_increase = 3
	recoil_increase = 2
	cost_increase = 1
	cell_increase = 0
	capacity_increase = -1
	fire_sound = 'sounds/weapons/kinetic_accel.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 1, TECH_PHORON = 2)

/obj/item/custom_ka_upgrade/barrels/barrel02
	name = "professional core KA power converter"
	build_name = "'Professional'"
	desc = "A more advanced kinetic accelerator energy converter and barrel assembly intended for professional miners out on the rock."
	icon_state = "barrel02"
	damage_increase = 15
	firedelay_increase = 0.5 SECONDS
	range_increase = 4
	recoil_increase = 3
	cost_increase = 1
	cell_increase = 0
	capacity_increase = -2
	fire_sound = 'sounds/weapons/kinetic_accel.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 3, TECH_PHORON = 2)

/obj/item/custom_ka_upgrade/barrels/barrel03
	name = "meteor core KA power converter"
	build_name = "'Meteor'"
	desc = "A very robust kinetic accelerator energy converter used by professional mining contractors intended for the use in mining soft metals such as gold on asteroids."
	icon_state = "barrel03"
	damage_increase = 20
	firedelay_increase = 0.75 SECONDS
	range_increase = 5
	recoil_increase = 4
	cost_increase = 2
	cell_increase = 0
	capacity_increase = -3
	fire_sound = 'sounds/weapons/resonator_fire.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_MAGNET = 3, TECH_PHORON = 3)

/obj/item/custom_ka_upgrade/barrels/barrel04
	name = "planet core KA power converter"
	build_name = "'Planet'"
	desc = "An incredibly powerful and efficient kinetic accelerator energy converter intended for the use in atmospheric areas such as planets and gas giants."
	icon_state = "barrel04"
	damage_increase = 25
	firedelay_increase = 1 SECONDS
	range_increase = 6
	recoil_increase = 6
	cost_increase = 5
	cell_increase = 0
	capacity_increase = -4
	fire_sound = 'sounds/weapons/pulse.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 3, TECH_MAGNET = 5, TECH_PHORON = 4)

/obj/item/custom_ka_upgrade/barrels/barrel05
	name = "experimental core KA power converter"
	build_name = "'Experimental'"
	desc = "A very experimental kinetic accelerator energy converter. Not much is known about this thing, other than it kicks like a mule and stings like an e-sword."
	icon_state = "barrel05"
	damage_increase = 30
	firedelay_increase = 2 SECONDS
	range_increase = 7
	recoil_increase = 10
	cost_increase = 10
	cell_increase = 0
	capacity_increase = -5
	fire_sound = 'sounds/weapons/resonator_blast.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_MAGNET = 6, TECH_PHORON = 5)

/obj/item/custom_ka_upgrade/barrels/illegal
	name = "laser KA power converter"
	build_name = "'Laser'"
	desc = "A laser crystal ripped from a laser rifle and repurposed for kinetic accelerator assemblies."
	icon_state = "barrel_laser"
	damage_increase = 15
	firedelay_increase = 1.5 SECONDS
	range_increase = 64
	recoil_increase = 0
	cost_increase = 10
	cell_increase = 0
	capacity_increase = 0
	fire_sound = 'sounds/weapons/lasercannonfire.ogg'
	projectile_type = /obj/item/projectile/beam/midlaser
	origin_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 4, TECH_MAGNET = 4, TECH_COMBAT = 5, TECH_ESOTERIC = 5)

/obj/item/custom_ka_upgrade/barrels/barrel02_alt
	name = "rapid core KA power converter"
	build_name = "'rapid Professional'"
	desc = "A more advanced kinetic accelerator energy converter and barrel assembly intended for professional miners out on the rock. This one seems to fire significantly quicker at the cost of reduced aoe capabilities, damage, and increased cost."
	icon_state = "barrel02_alt"
	damage_increase = 10
	firedelay_increase = 0.1 SECONDS
	range_increase = 6
	recoil_increase = 3
	cost_increase = 2
	cell_increase = 0
	capacity_increase = -2
	aoe_increase = -100
	fire_sound = 'sounds/weapons/kinetic_accel.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 3, TECH_PHORON = 2)

/obj/item/custom_ka_upgrade/barrels/phoron
	name = "phoron core KA power converter"
	build_name = "'Phoron'"
	desc = "A highly experimental kinetic accelerator barrel equipped with phoron focusing crystals and a massive magnetic discharger that's big enough to block the upgrade chip slot. Use with caution."
	icon_state = "barrel_phoron"
	damage_increase = 50
	firedelay_increase = 2 SECONDS
	range_increase = 5
	recoil_increase = 20
	cost_increase = 50
	cell_increase = 0
	capacity_increase = -5
	fire_sound = 'sounds/weapons/marauder.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_MAGNET = 6, TECH_PHORON = 6)
	disallow_chip = TRUE

/obj/item/custom_ka_upgrade/barrels/supermatter
	name = "supermatter core KA power converter"
	build_name = "'Supermatter'"
	desc = "What have you done?"
	icon_state = "barrel_supermatter"
	damage_increase = 150
	firedelay_increase = 4 SECONDS
	range_increase = 20
	recoil_increase = 50
	cost_increase = 200
	cell_increase = 0
	capacity_increase = -5
	fire_sound = 'sounds/weapons/pulse2.ogg'
	projectile_type = /obj/item/projectile/kinetic
	origin_tech = list(TECH_MATERIAL = 8, TECH_ENGINEERING = 8, TECH_MAGNET = 8, TECH_ESOTERIC = 8)
	disallow_chip = TRUE

/obj/item/custom_ka_upgrade/upgrade_chips
	name = null
	origin_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)

/obj/item/custom_ka_upgrade/upgrade_chips/damage
	name = "upgrade chip - damage increase"
	desc = "Increases damage and recoil, reduces accuracy."
	icon_state = "upgrade_chip"
	damage_increase = 15
	recoil_increase = 3
	firedelay_increase = 1.5 SECONDS
	cost_increase = 3

/obj/item/custom_ka_upgrade/upgrade_chips/firerate
	name = "upgrade chip - firedelay increase"
	desc = "Increases the rate of fire, reduces damage."
	icon_state = "upgrade_chip"
	damage_increase = -5
	firedelay_increase = -0.5 SECONDS

/obj/item/custom_ka_upgrade/upgrade_chips/effeciency
	name = "upgrade chip - efficiency increase"
	desc = "Reduces the cost of shots by 1, reduces damage."
	icon_state = "upgrade_chip"
	damage_increase = -5
	cost_increase = -1

/obj/item/custom_ka_upgrade/upgrade_chips/recoil
	name = "upgrade chip - recoil reduction"
	desc = "Reduces recoil, increases accuracy, reduces rate of fire."
	icon_state = "upgrade_chip"
	recoil_increase = -5
	firedelay_increase = 0.25 SECONDS

/obj/item/custom_ka_upgrade/upgrade_chips/focusing
	name = "upgrade chip - focusing"
	desc = "Increases damage and accuracy, however reduces the range and explosion size, if any."
	icon_state = "upgrade_chip"
	damage_increase = 10
	recoil_increase = -4
	range_increase = -2
	aoe_increase = -100

/obj/item/custom_ka_upgrade/upgrade_chips/capacity
	name = "upgrade chip - capacity increase"
	desc = "Increases the maximum capacity of the assembly at the cost of more power drain per shot."
	icon_state = "upgrade_chip"
	cost_increase = 3
	capacity_increase = 5
	mod_limit_increase = 1

/obj/item/custom_ka_upgrade/upgrade_chips/explosive
	name = "upgrade chip - aoe explosion MKI"
	desc = "Kinetic blasts explode in an increased AoE radius at significantly increased power drain per shot."
	icon_state = "upgrade_chip"
	cost_increase = 5
	aoe_increase = 2

/obj/item/custom_ka_upgrade/upgrade_chips/explosive/exosuit
	name = "upgrade chip - aoe explosion EXO"
	desc = "Kinetic blasts explode in a massively increased AoE radius at significantly increased power drain per shot, leveraging the exosuit's internal power core to sustain itself."
	icon_state = "upgrade_chip"
	cost_increase = 10
	aoe_increase = 2
	range_increase = 3

/obj/item/custom_ka_upgrade/upgrade_chips/illegal
	name = "illegal custom KA upgrade chip"
	desc = "Overrides safety settings for a custom kinetic accelerator. What's the worst that could happen?"
	icon_state = "upgrade_chip_illegal"
	firedelay_increase = -0.5 SECONDS
	recoil_increase = 4
	cost_increase = 1
	range_increase = 4
	capacity_increase = 100
	mod_limit_increase = 5
	origin_tech = list(TECH_POWER = 6, TECH_MAGNET = 6, TECH_DATA = 6, TECH_ESOTERIC = 4)

/obj/item/gun/custom_ka/frame01
	name = "compact kinetic accelerator frame"
	build_name = "compact"
	icon_state = "frame01"
	item_state = "compact"
	wielded_item_state = "compact-wielded"
	desc = "A very minimal kinetic accelerator frame that holds cheap and inexpensive parts."
	w_class = ITEM_SIZE_NORMAL
	capacity_increase = 3
	mod_limit_increase = 2
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)

/obj/item/gun/custom_ka/frame02
	name = "light kinetic accelerator frame"
	build_name = "light"
	icon_state = "frame02"
	item_state = "light"
	wielded_item_state = "light-wielded"
	desc = "A lightweight kinetic accelerator frame that holds standard issue parts."
	w_class = ITEM_SIZE_NORMAL
	recoil_increase = -1
	capacity_increase = 5
	mod_limit_increase = 3
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 3)

/obj/item/gun/custom_ka/frame03
	name = "medium kinetic accelerator frame"
	build_name = "medium"
	icon_state = "frame03"
	item_state = "medium"
	wielded_item_state = "medium-wielded"
	desc = "A more durable and robust kinetic accelerator frame that allows the installation of advanced parts."
	w_class = ITEM_SIZE_LARGE
	recoil_increase = -2
	capacity_increase = 7
	mod_limit_increase = 4
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3)

/obj/item/gun/custom_ka/frame04
	name = "heavy kinetic accelerator frame"
	build_name = "heavy"
	icon_state = "frame04"
	item_state = "heavy"
	wielded_item_state = "heavy-wielded"
	desc = "A very high-tech kinetic accelerator frame that is compatible with the more experimental kinetic accelerator parts. Requires two hands to fire."
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -5
	capacity_increase = 9
	mod_limit_increase = 5
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 5)
	require_wield = TRUE

/obj/item/gun/custom_ka/frame05
	name = "tactical kinetic accelerator frame"
	build_name = "tactical"
	icon_state = "frame05"
	item_state = "tactical"
	wielded_item_state = "tactical-wielded"
	desc = "An incredibly robust and experimental kinetic accelerator frame that has the ability to hold top of the line kinetic accelerator parts and chips. Requires two hands to fire."
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -6
	capacity_increase = 10
	mod_limit_increase = 5
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	require_wield = TRUE

/obj/item/gun/custom_ka/cyborg
	name = "cyborg kinetic accelerator"
	build_name = "cyborg compatible"
	icon_state = "frame_cyborg"
	desc = "A kinetic accelerator frame meant for cyborgs. Uses a cyborg's internal charge as power."
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -10
	capacity_increase = 100
	mod_limit_increase = 100
	origin_tech = list()
	can_disassemble_cell = FALSE
	installed_cell = /obj/item/custom_ka_upgrade/cells/cyborg
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel02
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/damage

/obj/item/gun/custom_ka/exosuit
	name = "exosuit kinetic accelerator"
	build_name = "exosuit compatible"
	icon_state = "frame_cyborg"
	desc = "A kinetic accelerator frame meant for exosuits. Uses an exosuit's internal charge as power."
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -10
	capacity_increase = 100
	mod_limit_increase = 100
	origin_tech = list()
	can_disassemble_cell = FALSE
	installed_cell = /obj/item/custom_ka_upgrade/cells/exosuit
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel04
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/focusing

/obj/item/gun/custom_ka/exosuit/heavy
	name = "exosuit heavy kinetic accelerator"
	build_name = "exosuit compatible"
	icon_state = "frame_cyborg"
	desc = "A heavy kinetic accelerator frame meant for exosuits. Uses an exosuit's internal charge as power."
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel04
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/explosive/exosuit

/obj/item/gun/custom_ka/frameA
	name = "vented kinetic accelerator frame"
	build_name = "vented"
	icon_state = "frameA"
	item_state = "compact"
	wielded_item_state = "compact-wielded"
	desc = "A very specialized kinetic accelerator frame that can hold moderately powerful parts, however it contains special heat sink technology that allows the weapon to fire faster."
	w_class = ITEM_SIZE_NORMAL
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3)
	damage_increase = 0
	firedelay_increase = -0.125 SECONDS
	range_increase = 1
	recoil_increase = -2
	cost_increase = 0
	capacity_increase = 7
	mod_limit_increase = 4
	aoe_increase = 0

/obj/item/gun/custom_ka/frameB
	name = "ultra heavy kinetic accelerator frame"
	build_name = "ultra heavy"
	icon_state = "frameB"
	item_state = "ultra"
	wielded_item_state = "ultra-wielded"
	desc = "A massive kinetic accelerator frame intended for miners who don't mind carrying the extra weight. Its size and built in power core allows for a significant power and range increase. Requires two hands to fire."
	w_class = ITEM_SIZE_HUGE
	damage_increase = 10
	range_increase = 3
	recoil_increase = -5
	capacity_increase = 100
	mod_limit_increase = 100
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	require_wield = TRUE
	slot_flags = 0

/obj/item/gun/custom_ka/frameB/handle_post_fire(mob/user, atom/target, pointblank = 0, reflex = 0)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(H.mob_size < MOB_MEDIUM)
		var/hand_zone = BP_R_HAND
		if(H.l_hand == src)
			hand_zone = BP_L_HAND
		H.visible_message(SPAN_WARNING("\The [src] goes flying out of \the [H]'s hand!"), SPAN_WARNING("\The [src] flies out of your hand!"))
		H.drop_from_inventory(src)
		src.throw_at(get_edge_target_turf(src, reverse_direction(H.dir)), 3, 3)
		H.apply_damage(30, BRUTE, hand_zone)
		H.Weaken(3)

/obj/item/gun/custom_ka/frameC
	name = "specialized kinetic accelerator frame"
	build_name = "specialized"
	icon_state = "frameC"
	item_state = "heavy"
	wielded_item_state = "heavy-wielded"
	desc = "An advanced kinetic accelerator frame built around a lightweight alloy that boasts increased recoil reduction."
	w_class = ITEM_SIZE_LARGE
	recoil_increase = -10
	capacity_increase = 9
	mod_limit_increase = 5
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 5)

/obj/item/gun/custom_ka/frameD
	name = "burst fire kinetic accelerator frame"
	build_name = "burst-fire"
	icon_state = "frameD"
	item_state = "heavy"
	wielded_item_state = "heavy-wielded"
	desc = "A disgustingly bulky kinetic accelerator frame that supports a 3 round burstfire. You just can't seem to hold it right. Requires two hands to fire and pump."
	firedelay_increase = (2 * 3)
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -3
	capacity_increase = 10
	mod_limit_increase = 5
	burst = 3
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	require_wield = TRUE

/obj/item/gun/custom_ka/frameE
	name = "large kinetic accelerator frame"
	build_name = "large"
	icon_state = "frameE"
	item_state = "tactical"
	wielded_item_state = "tactical-wielded"
	desc = "An incredibly large kinetic accelerator frame that's meant to absorb a ton of recoil per shot while carrying large additions. Requires two hands to fire."
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -20
	capacity_increase = 100
	mod_limit_increase = 100
	origin_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	require_wield = TRUE

/obj/item/gun/custom_ka/frameF
	name = "long kinetic accelerator frame"
	build_name = "long"
	icon_state = "frameF"
	item_state = "tactical"
	wielded_item_state = "tactical-wielded"
	desc = "A lightweight long kinetic accelerator frame with increased stability and range support, at the cost of reduced firerate. Requires two hands to fire."
	w_class = ITEM_SIZE_HUGE
	recoil_increase = -8
	range_increase = 5
	capacity_increase = 7
	mod_limit_increase = 4
	origin_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3)
	require_wield = TRUE

/obj/item/gun/custom_ka/frame01/prebuilt
	name = "class E kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell01
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel01
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/focusing

/obj/item/gun/custom_ka/frame02/prebuilt
	name = "class D kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell02
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel02
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/firerate

/obj/item/gun/custom_ka/frame03/prebuilt
	name = "class C kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell03
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel03
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/focusing

/obj/item/gun/custom_ka/frame03/prebuilt/shaft_miner
	name = "class C-M kinetic accelerator"
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/damage

/obj/item/gun/custom_ka/frame04/prebuilt
	name = "class B kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell04
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel04
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/effeciency

/obj/item/gun/custom_ka/frame04/illegal
	name = "illegal kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/illegal
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/illegal

/obj/item/gun/custom_ka/frame05/prebuilt
	name = "class A kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell05
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel05
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/damage

/obj/item/gun/custom_ka/frame01/illegal
	name = "illegal kinetic accelerator"
	installed_cell = /obj/item/custom_ka_upgrade/cells/illegal
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/illegal
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/illegal

/obj/item/gun/custom_ka/frameA/prebuilt
	installed_cell = /obj/item/custom_ka_upgrade/cells/inertia_charging
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel02_alt

/obj/item/gun/custom_ka/frameB/prebuilt
	installed_cell = /obj/item/custom_ka_upgrade/cells/loader
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/phoron

/obj/item/gun/custom_ka/frameC/prebuilt
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell03
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel03

/obj/item/gun/custom_ka/frameD/prebuilt
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell03
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel04

/obj/item/gun/custom_ka/frameE/prebuilt
	installed_cell = /obj/item/custom_ka_upgrade/cells/loader/uranium
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/supermatter

/obj/item/gun/custom_ka/frameF/prebuilt01
	installed_cell = /obj/item/custom_ka_upgrade/cells/cell04
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel02
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/damage

/obj/item/gun/custom_ka/frameF/prebuilt02
	installed_cell = /obj/item/custom_ka_upgrade/cells/loader/hydrogen
	installed_barrel = /obj/item/custom_ka_upgrade/barrels/barrel04
	installed_upgrade_chip = /obj/item/custom_ka_upgrade/upgrade_chips/capacity

/obj/item/kinetic_analyzer
	name = "kinetic analyzer"
	desc = "Analyzes the kinetic accelerator and prints useful information on its statistics."
	icon = 'icons/obj/kinetic_analyzer.dmi'
	icon_state = "kinetic_analyzer"

/obj/item/kinetic_analyzer/afterattack(atom/target, mob/living/user, proximity, params)
	if(!user || !target)
		return ..()
	var/mob/target_mob = ismob(target) && target != user ? target : null // null unless it is another mob~
	user.visible_message(
		SPAN_WARNING("\The [user] scans \the [target] with \the [src]."),
		SPAN_INFO("You scan \the [target] with \the [src]."),
		exclude_mobs = list(target_mob)
	)
	target_mob?.show_message(SPAN_WARNING("\The [user] scans you with \the [src]."), VISIBLE_MESSAGE)
	flick("kinetic_analyzer_scan", src)
	if(istype(target, /obj/item/gun/custom_ka))
		playsound(src, 'sounds/machines/ping.ogg', 10, 1)
		var/obj/item/gun/custom_ka/ka = target
		var/total_message = "<b>Kinetic Accelerator Stats:</b><br>"
		total_message += "Damage Rating: [ka.damage_increase * 0.1]MJ<br>"
		total_message += "Energy Rating: [ka.cost_increase]MJ<br>"
		total_message += "Cell Rating: [ka.cell_increase]MJ<br>"
		total_message += "Fire Delay: [ka.firedelay_increase]<br>"
		total_message += "Range: [ka.range_increase]<br>"
		total_message += "Recoil Rating: [ka.recoil_increase]kJ<br>"
		total_message += "<b>Software Stats:</b><br>"
		total_message += "Software Version: [ka.mod_limit_increase].[ka.mod_limit_increase * 32 % 10].[ka.mod_limit_increase * 64 % 324]<br>"
		total_message += "Available Power Flow: [ka.capacity_increase * 10]kW<br>"
		to_chat(user, SPAN_INFO("[total_message]"))
	else
		to_chat(user, SPAN_INFO("Nothing happens."))
	user.setClickCooldown(CLICK_CD_QUICK)
	return TRUE
