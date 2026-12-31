#define BOTTLE_SPRITES list("bottle-1", "bottle-2", "bottle-3", "bottle-4") //list of available bottle sprites
#define MAX_PILL_SPRITE 25 //max icon state of the pill sprites

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

#define CHEMMASTER_OPTIONS_BASE "BASE"
#define CHEMMASTER_OPTIONS_CONDIMENTS "CONDIMENTS"
#define CHEMMASTER_SWITCH_SPRITE_PILL "PILL"
#define CHEMMASTER_SWITCH_SPRITE_BOTTLE "BOTTLE"

/obj/machinery/chem_master
	name = "\improper ChemMaster 3000"
	desc = "This large machine uses a complex filtration system to split, merge, condense, or bottle up any kind of chemical, for all your medicinal* needs."
	density = TRUE
	anchored = TRUE
	icon = 'icons/obj/chemical.dmi'
	icon_state = "mixer0"
	layer = BELOW_OBJ_LAYER
	idle_power_usage = 20
	clicksound = SFX_MACHINE_BUTTON
	clickvol = 20
	core_skill = SKILL_CHEMISTRY
	var/obj/item/reagent_containers/beaker = null
	var/obj/item/storage/pill_bottle/loaded_pill_bottle = null

	var/to_beaker = FALSE // If TRUE, reagents will move from buffer -> beaker. If FALSE, reagents will be destroyed when moved from the buffer.
	var/useramount = 30 // Last used amount
	var/pillamount = 10
	var/max_pill_count = 20

	var/bottle_dosage = 60
	var/pill_dosage = 30

	var/bottlesprite = "bottle-1" //yes, strings
	var/pillsprite = "1"
	var/sloppy = TRUE // Whether reagents will not be fully purified (sloppy = TRUE) or there will be reagent loss (sloppy = FALSE) on reagent transfer.
	var/production_options = CHEMMASTER_OPTIONS_BASE // Determines what the machine can make from its buffer. A condimaster can't make pills, and so on
	var/reagent_limit = 120
	var/datum/reagent/analyzed_reagent = null // Datum housing the reagent we're currently trying to fetch data about
	var/switching_sprite = null // If equal to one of the above defines, will show a separate window for switching pill/bottle sprites.

/obj/machinery/chem_master/New()
	create_reagents(reagent_limit)
	..()

/obj/machinery/chem_master/ex_act(severity)
	switch(severity)
		if(1.0)
			qdel(src)
			return
		if(2.0)
			if (prob(50))
				qdel(src)
				return

/obj/machinery/chem_master/attackby(obj/item/B as obj, mob/user as mob)

	if(istype(B, /obj/item/reagent_containers/glass))

		if(beaker)
			to_chat(user, "A beaker is already loaded into the machine.")
			return
		if(!user.unEquip(B, src))
			return
		beaker = B
		to_chat(user, "You add the beaker to the machine!")
		icon_state = "mixer1"
		atom_flags |= ATOM_FLAG_OPEN_CONTAINER

	else if(istype(B, /obj/item/storage/pill_bottle))

		if(loaded_pill_bottle)
			to_chat(user, "A pill bottle is already loaded into the machine.")
			return
		if(!user.unEquip(B, src))
			return
		loaded_pill_bottle = B
		to_chat(user, "You add the pill bottle into the dispenser slot!")

/obj/machinery/chem_master/proc/eject_beaker(mob/user)
	if(!beaker)
		return
	var/obj/item/reagent_containers/B = beaker
	user.put_in_hands(B)
	beaker = null
	reagents.clear_reagents()
	icon_state = "mixer0"
	atom_flags &= ~ATOM_FLAG_OPEN_CONTAINER

/obj/machinery/chem_master/proc/get_remaining_volume()
	return Clamp(reagent_limit - reagents.total_volume, 0, reagent_limit)

/obj/machinery/chem_master/get_click_hints(mob/user)
	. = ..()
	if(beaker)
		LAZYSET(., SCREENTIP_CONTEXT_ALT_LMB, "Eject the beaker")

/obj/machinery/chem_master/AltClick(mob/user)
	if(CanDefaultInteract(user))
		eject_beaker(user)
	else
		..()

/obj/machinery/chem_master/proc/fetch_contaminants(mob/user, datum/reagents/reagents, datum/reagent/main_reagent)
	. = list()
	for(var/datum/reagent/reagent in reagents.reagent_list)
		if(reagent == main_reagent)
			continue
		if(prob(user.skill_fail_chance(core_skill, 100)))
			. += reagent

/obj/machinery/chem_master/proc/get_chem_info(datum/reagent/reagent, heading = "Chemical Analysis", detailed_blood = 1)
	if(!beaker || !reagent)
		return
	. = list()
	. += "<TITLE>[name]</TITLE>"
	. += "<h2>[heading] - [reagent.name]</h2>"
	if(detailed_blood && istype(reagent, /datum/reagent/blood))
		var/datum/reagent/blood/B = reagent
		. += "<br><b>Species of Origin:</b> [B.data["species"]]<br><b>Blood Type:</b> [B.data["blood_type"]]<br><b>DNA Hash:</b> [B.data["blood_DNA"]]"
	else
		. += "<br>[reagent.description]"
	. = JOINTEXT(.)

/obj/machinery/chem_master/proc/create_bottle(mob/user)
	var/bottle_name = reagents.total_volume ? reagents.get_master_reagent_name() : "glass"
	var/name = sanitizeSafe(input(usr, "Name:", "Name your bottle!", bottle_name) as null|text, MAX_NAME_LEN)
	if (!name)
		return
	var/obj/item/reagent_containers/glass/bottle/P = new/obj/item/reagent_containers/glass/bottle(loc)
	P.SetName("[name] bottle")
	P.icon_state = bottlesprite
	reagents.trans_to_obj(P, bottle_dosage)
	P.update_icon()

/// seals the buffer into one or more glass ampules; each takes up to an ampule's volume~
/obj/machinery/chem_master/proc/create_ampules(mob/user, multiple, datum/tgui_state/state)
	if(production_options != CHEMMASTER_OPTIONS_BASE) // the button is hidden on a condimaster; refuse a hand-made request too~
		return
	if(!reagents.total_volume)
		to_chat(user, SPAN_WARNING("\The [src] doesn't have any reagents to seal into an ampule."))
		return
	var/count = 1
	if(multiple)
		count = tgui_input_number(user, "Select the number of ampules to make.", "Max [max_pill_count]", pillamount, max_pill_count, 1)
		if(!count)
			return
	var/obj/item/reagent_containers/glass/ampule/ampule_type = /obj/item/reagent_containers/glass/ampule
	var/ampule_volume = initial(ampule_type.volume)
	var/amount_per_ampule = min(reagents.total_volume / count, ampule_volume)
	if(amount_per_ampule < 1)
		return
	var/ampule_name = tgui_input_text(user, "Name:", "Name your ampule!", "[reagents.get_master_reagent_name()] ([round(amount_per_ampule, 0.1)]u)", MAX_NAME_LEN)
	if(!ampule_name)
		return
	// the prompts sleep; the buffer may be drained or the user gone by now~
	if(!reagents.total_volume || tgui_status(user, state) != UI_INTERACTIVE)
		return
	amount_per_ampule = min(reagents.total_volume / count, ampule_volume)
	for(var/i in 1 to count)
		var/obj/item/reagent_containers/glass/ampule/ampule = new ampule_type(loc)
		ampule.SetName("[ampule_name] ampule")
		reagents.trans_to_obj(ampule, amount_per_ampule)
		ampule.update_icon()

/obj/machinery/chem_master/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/chem_master/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemMaster", name, 575, 600)
		ui.open()

/obj/machinery/chem_master/tgui_data(mob/user)
	var/data = list()
	if (analyzed_reagent)
		data["analyzedReagent"] = "\ref[analyzed_reagent]"
		data["analyzedName"] = analyzed_reagent.name
		data["analyzedDesc"] = analyzed_reagent.description
		if(istype(analyzed_reagent, /datum/reagent/blood))
			var/datum/reagent/blood/B = analyzed_reagent
			data["analyzedBloodSpecies"] = B.data["species"]
			data["analyzedBloodType"] = B.data["blood_type"]
			data["analyzedBloodDNA"] = B.data["blood_DNA"]
			data["analyzedIsBlood"] = 1

	data["loadedContainer"] = beaker ? 1 : 0

	if (loaded_pill_bottle)
		data["loadedPillBottle"] = 1
		data["pillBottleCount"] = loaded_pill_bottle.contents.len
		data["pillBottleMax"] = loaded_pill_bottle.max_storage_space

	data["isSloppy"] = sloppy
	data["isTransferringToBeaker"] = to_beaker
	data["productionOptions"] = production_options

	data["containerChemicals"] = list()
	if (beaker && beaker.reagents && beaker.reagents.reagent_list)
		for (var/datum/reagent/R in beaker.reagents.reagent_list)
			var/reagent_data = list()
			reagent_data["name"] = R.name
			reagent_data["desc"] = R.description
			reagent_data["volume"] = R.volume
			reagent_data["ref"] = "\ref[R]"
			data["containerChemicals"] += list(reagent_data)

	data["bufferChemicals"] = list()
	if (reagents && reagents.reagent_list)
		for (var/datum/reagent/R in reagents.reagent_list)
			var/reagent_data = list()
			reagent_data["name"] = R.name
			reagent_data["desc"] = R.description
			reagent_data["volume"] = R.volume
			reagent_data["ref"] = "\ref[R]"
			data["bufferChemicals"] += list(reagent_data)

	data["pillDosage"] = pill_dosage
	data["bottleDosage"] = bottle_dosage
	data["pillSprite"] = pillsprite
	data["bottleSprite"] = bottlesprite
	data["switchingSprite"] = switching_sprite

	data["maxPillSprite"] = MAX_PILL_SPRITE
	data["bottleSprites"] = BOTTLE_SPRITES

	return data

/obj/machinery/chem_master/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	var/mob/user = usr

	if(action == "ejectp")
		if(loaded_pill_bottle)
			loaded_pill_bottle.dropInto(loc)
			loaded_pill_bottle = null
		return TRUE

	if(beaker)
		var/datum/reagents/R = beaker.reagents

		if(action == "analyze")
			var/datum/reagent/reagent = locate(params["analyze"]) in R.reagent_list
			if (!reagent)
				reagent = locate(params["analyze"]) in reagents.reagent_list
			if (reagent)
				analyzed_reagent = reagent
			return TRUE

		else if (action == "add")
			if(params["amount"])
				var/datum/reagent/their_reagent = locate(params["add"]) in R.reagent_list
				if(their_reagent)
					var/mult = 1
					var/amount = Clamp((text2num(params["amount"])), 0, get_remaining_volume())
					if(sloppy)
						var/contaminants = fetch_contaminants(user, R, their_reagent)
						for(var/datum/reagent/reagent in contaminants)
							R.trans_type_to(src, reagent.type, round(rand()*amount/5, 0.1))
					else
						mult -= 0.4 * (SKILL_MAX - user.get_skill_value(core_skill))/(SKILL_MAX-SKILL_MIN)
					R.trans_type_to(src, their_reagent.type, amount, mult)
			return TRUE

		else if (action == "addcustom")
			var/datum/reagent/their_reagent = locate(params["addcustom"]) in R.reagent_list
			if(their_reagent)
				useramount = input("Select the amount of reagents to transfer.", 30, useramount) as null|num
				if(useramount)
					useramount = Clamp(useramount, 0, 200)
					tgui_act("add", list("amount" = "[useramount]", "add" = params["addcustom"]), ui, state)
			return TRUE

		else if (action == "remove")
			if(params["amount"] && beaker)
				var/datum/reagent/my_reagents = locate(params["remove"]) in reagents.reagent_list
				if(my_reagents)
					var/amount = Clamp((text2num(params["amount"])), 0, 200)
					var/contaminants = fetch_contaminants(user, reagents, my_reagents)
					if(to_beaker)
						reagents.trans_type_to(beaker, my_reagents.type, amount)
						for(var/datum/reagent/reagent in contaminants)
							reagents.trans_type_to(beaker, reagent.type, round(rand()*amount, 0.1))
					else
						reagents.remove_reagent(my_reagents.type, amount)
						for(var/datum/reagent/reagent in contaminants)
							reagents.remove_reagent(reagent.type, round(rand()*amount, 0.1))
			return TRUE

		else if (action == "removecustom")
			var/datum/reagent/my_reagents = locate(params["removecustom"]) in reagents.reagent_list
			if(my_reagents)
				useramount = input("Select the amount to transfer.", 30, useramount) as null|num
				if(useramount)
					useramount = Clamp(useramount, 0, 200)
					tgui_act("remove", list("amount" = "[useramount]", "remove" = params["removecustom"]), ui, state)
			return TRUE

		else if (action == "pill_dosage")
			var/initial_dosage = initial(pill_dosage)
			var/new_dosage = input("Select a new dosage for your pills.", initial_dosage, "Pill Dosage") as null|num
			if (!new_dosage)
				return TRUE
			new_dosage = Clamp(new_dosage, 0, initial_dosage)
			pill_dosage = new_dosage
			to_chat(user, SPAN_NOTICE("You configure \the [src] to create pills with a maximum dosage of [pill_dosage] units."))
			return TRUE

		else if (action == "bottle_dosage")
			var/initial_dosage = initial(bottle_dosage)
			var/new_dosage = input("Select a new dosage for your bottles.", initial_dosage, "Bottle Dosage") as null|num
			if (!new_dosage)
				return TRUE
			new_dosage = Clamp(new_dosage, 0, initial_dosage)
			bottle_dosage = new_dosage
			to_chat(user, SPAN_NOTICE("You configure \the [src] to fill bottles with [bottle_dosage] units of reagents."))
			return TRUE

		else if (action == "toggle")
			to_beaker = !to_beaker
			return TRUE

		else if (action == "toggle_sloppy")
			sloppy = !sloppy
			return TRUE

		else if (action == "main")
			analyzed_reagent = null
			switching_sprite = null
			return TRUE

		else if (action == "eject")
			eject_beaker(user)
			return TRUE

		else if (action == "createpill" || action == "createpill_multiple")
			if (!reagents.total_volume)
				to_chat(user, SPAN_WARNING("\The [src] doesn't have any reagents to make into a pill."))
				return TRUE
			var/count = 1

			if(reagents.total_volume/count < 1)
				return TRUE

			if (action == "createpill_multiple")
				count = input("Select the number of pills to make.", "Max [max_pill_count]", pillamount) as null|num
				if (!count)
					return TRUE
				count = Clamp(count, 1, max_pill_count)

			if(reagents.total_volume/count < 1)
				return TRUE

			var/amount_per_pill = reagents.total_volume / count
			if (amount_per_pill > pill_dosage)
				amount_per_pill = pill_dosage

			var/pill_name = sanitizeSafe(input(usr, "Name:", "Name your pill!", "[reagents.get_master_reagent_name()] ([amount_per_pill]u)") as null|text, MAX_NAME_LEN)
			if (!pill_name)
				return TRUE

			if(reagents.total_volume/count < 1)
				return TRUE

			while (count-- && count >= 0)
				var/obj/item/reagent_containers/pill/P = new/obj/item/reagent_containers/pill(loc)
				if(!pill_name) pill_name = reagents.get_master_reagent_name()
				P.SetName("[pill_name] pill")
				P.icon_state = "pill"+pillsprite
				if(P.icon_state in list("pill1", "pill2", "pill3", "pill4", "pill5"))
					P.color = reagents.get_color()
				reagents.trans_to_obj(P,amount_per_pill)
				if(loaded_pill_bottle)
					if(loaded_pill_bottle.contents.len < loaded_pill_bottle.max_storage_space)
						P.forceMove(loaded_pill_bottle)
			return TRUE

		else if (action == "createbottle")
			create_bottle(user)
			return TRUE
		else if (action == "createampule" || action == "createampule_multiple")
			create_ampules(user, action == "createampule_multiple", state)
			return TRUE
		else if(action == "change_pill")
			switching_sprite = CHEMMASTER_SWITCH_SPRITE_PILL
			return TRUE
		else if(action == "change_bottle")
			switching_sprite = CHEMMASTER_SWITCH_SPRITE_BOTTLE
			return TRUE
		else if(action == "pill_sprite")
			pillsprite = params["pill_sprite"]
			return TRUE
		else if(action == "bottle_sprite")
			bottlesprite = params["bottle_sprite"]
			return TRUE

	return TRUE

/obj/machinery/chem_master/condimaster
	name = "\improper CondiMaster 3000"
	desc = "A machine pre-supplied with plastic condiment containers to bottle up reagents for use with foods."
	core_skill = SKILL_COOKING
	production_options = CHEMMASTER_OPTIONS_CONDIMENTS

/obj/machinery/chem_master/condimaster/get_chem_info(datum/reagent/reagent)
	return ..(reagent, "Condiment Info", 0)

/obj/machinery/chem_master/condimaster/create_bottle(mob/user)
	var/obj/item/reagent_containers/food/condiment/P = new/obj/item/reagent_containers/food/condiment(loc)
	reagents.trans_to_obj(P, 50)

#undef CHEMMASTER_OPTIONS_BASE
#undef CHEMMASTER_OPTIONS_CONDIMENTS

#undef CHEMMASTER_SWITCH_SPRITE_PILL
#undef CHEMMASTER_SWITCH_SPRITE_BOTTLE

/obj/machinery/orbital_shaker
	name = "orbital shaker"
	desc = "A machine which continuously agitates beakers and flasks when activated."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "mixer0"
	anchored = TRUE
	density = TRUE
	idle_power_usage = 20
	active_power_usage = 100
	var/list/held_containers = list()
	var/active = FALSE
	var/next_shake = 0
	var/max_containers = 4

/obj/machinery/orbital_shaker/Destroy()
	active = FALSE
	for(var/obj/item/reagent_containers/glass/G in held_containers)
		if(!QDELETED(G))
			G.forceMove(get_turf(src))
	held_containers.Cut()
	return ..()

/obj/machinery/orbital_shaker/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/reagent_containers/glass))
		if(length(held_containers) >= max_containers)
			to_chat(user, SPAN_WARNING("\The [src] cannot hold any more containers."))
			return TRUE
		if(!user.unEquip(I))
			return TRUE
		I.forceMove(src)
		held_containers += I
		to_chat(user, SPAN_NOTICE("You place \the [I] on \the [src]."))
		return TRUE
	return ..()

/obj/machinery/orbital_shaker/attack_hand(mob/user)
	. = ..()
	if(stat & NOPOWER)
		to_chat(user, SPAN_WARNING("\The [src] has no power!"))
		return
	active = !active
	to_chat(user, SPAN_NOTICE("You [active ? "activate" : "deactivate"] \the [src]."))

/obj/machinery/orbital_shaker/Process()
	if(!active || (stat & (NOPOWER|BROKEN)))
		active = FALSE
		return
	if(world.time >= next_shake)
		next_shake = world.time + 1 SECOND
		playsound(src.loc, 'sounds/effects/glass_step.ogg', 15, TRUE, -4)
	for(var/obj/item/reagent_containers/glass/G in held_containers)
		if(QDELETED(G) || !G.reagents)
			continue
		G.reagents.process_reactions()

/obj/machinery/glass_recycler
	name = "glass recycler"
	desc = "A machine that recycles glass shards and containers into new glassware."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "mixer0"
	anchored = TRUE
	density = TRUE
	idle_power_usage = 10
	var/glass_amt = 5
	var/static/list/product_defs = list(
		"beaker" = list("name" = "Beaker", "path" = /obj/item/reagent_containers/glass/beaker, "cost" = 1),
		"large_beaker" = list("name" = "Large Beaker", "path" = /obj/item/reagent_containers/glass/beaker/large, "cost" = 2),
		"vial" = list("name" = "Vial", "path" = /obj/item/reagent_containers/glass/beaker/vial, "cost" = 1),
		"bottle" = list("name" = "Bottle", "path" = /obj/item/reagent_containers/glass/bottle, "cost" = 1)
	)

/obj/machinery/glass_recycler/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/glass_recycler/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GlassRecycler", "Glass Recycler", 360, 480)
		ui.open()

/obj/machinery/glass_recycler/tgui_data(mob/user)
	var/list/data = list()
	data["glassAmt"] = glass_amt
	var/list/products = list()
	for(var/key in product_defs)
		var/list/def = product_defs[key]
		products += list(list("name" = def["name"], "type" = key, "cost" = def["cost"]))
	data["products"] = products
	return data

/obj/machinery/glass_recycler/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return
	if(action != "create")
		return
	var/key = params["type"]
	if(!(key in product_defs))
		return
	create_product(key, ui.user)
	return TRUE

/obj/machinery/glass_recycler/proc/create_product(key, mob/living/user)
	if(!(key in product_defs))
		return FALSE
	if(stat & NOPOWER)
		if(user)
			to_chat(user, SPAN_WARNING("\The [src] has no power!"))
		return FALSE
	var/list/def = product_defs[key]
	if(glass_amt < def["cost"])
		visible_message(SPAN_WARNING("\The [src] doesn't have enough glass to make that!"))
		playsound(src.loc, 'sounds/machines/quiet_beep.ogg', 40, TRUE)
		return FALSE
	glass_amt -= def["cost"]
	var/product_path = def["path"]
	var/obj/item/made = new product_path(get_turf(src))
	visible_message(SPAN_NOTICE("\The [src] manufactures \a [made]!"))
	playsound(src.loc, 'sounds/machines/quiet_beep.ogg', 40, TRUE)
	if(user)
		user.put_in_hands(made)
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/glass_recycler/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/reagent_containers/glass))
		var/obj/item/reagent_containers/glass/G = W
		if(G.reagents && G.reagents.total_volume)
			if(tgui_alert(user, "\The [G] has reagents in it. Recycle it anyway?", "Recycler Alert", list("Yes", "No")) != "Yes")
				return TRUE
		var/gain = istype(W, /obj/item/reagent_containers/glass/beaker/large) ? 2 : 1
		if(!user.unEquip(W))
			return TRUE
		glass_amt += gain
		visible_message(SPAN_NOTICE("\The [user] inserts \the [W] into \the [src]."))
		playsound(src.loc, 'sounds/effects/Glassbr1.ogg', 40, TRUE)
		qdel(W)
		SStgui.update_uis(src)
		return TRUE
	if(istype(W, /obj/item/material/shard))
		if(!user.unEquip(W))
			return TRUE
		glass_amt += 1
		visible_message(SPAN_NOTICE("\The [user] inserts \the [W] into \the [src]."))
		playsound(src.loc, 'sounds/effects/Glassbr1.ogg', 40, TRUE)
		qdel(W)
		SStgui.update_uis(src)
		return TRUE
	return ..()

// ---------------------------------------------------------------------------
// ChemiCompiler programmable chemistry machine
// ---------------------------------------------------------------------------

#define CC_ERROR_INVALID_SX 1
#define CC_ERROR_INVALID_TX 2
#define CC_ERROR_INVALID_CONTAINER_SX 3
#define CC_ERROR_INVALID_CONTAINER_TX 4
#define CC_ERROR_INVALID_TEMPERATURE 5
#define CC_ERROR_CODE_PROTECTED 6
#define CC_ERROR_INSTRUCTION_LIMIT 7
#define CC_ERROR_INDEX_INVALID 8
#define CC_ERROR_MANUAL_ABORT 9
#define CC_NOTIFICATION_COMPLETE 101
#define CC_NOTIFICATION_SAVED 102
#define CC_STATUS_IDLE 1
#define CC_STATUS_RUNNING 2

/datum/chemicompiler_core
	var/list/buttons = list(null, null, null, null, null, null)
	var/list/cbf = list(null, null, null, null, null, null)
	var/output = ""
	var/load_timestamp = 0
	var/max_expensive_operations = 5
	var/max_operations = 30
	var/list/current_prog
	var/dp = 0
	var/list/data
	var/ip = 1
	var/sx = 0
	var/tx = 0
	var/ax = 0
	var/text_buffer = ""
	var/text_output = ""
	var/count = 0
	var/exec_count = 0
	var/running = FALSE
	var/is_heating = FALSE
	var/awaiting_reaction_tick = FALSE
	var/min_reservoir = 1
	var/max_reservoir = 10
	var/datum/chemicompiler_executor/executor
	var/list/util_reservoir = list(11, 12, 13)

/datum/chemicompiler_core/portable
	max_reservoir = 6

/datum/chemicompiler_core/New(datum/chemicompiler_executor/owner)
	if(!istype(owner))
		qdel(src)
		return
	executor = owner

/datum/chemicompiler_core/proc/read_cell()
	if(dp < 0 || dp > 1023)
		return 0
	if(dp + 1 > length(data))
		return 0
	var/list_val = data[dp + 1]
	return isnum(list_val) ? list_val : 0

/datum/chemicompiler_core/proc/write_cell(value)
	if(length(data) < 1024)
		data.len = 1024
	if(dp < 0 || dp > 1023)
		return
	data[dp + 1] = isnum(value) ? value : 0

/datum/chemicompiler_core/proc/reset_vm()
	dp = 0
	data = list()
	data.len = 1024
	ip = 1
	sx = 0
	tx = 0
	ax = 0
	text_buffer = ""
	text_output = ""
	count = 0
	exec_count = 0
	is_heating = FALSE
	awaiting_reaction_tick = FALSE

/datum/chemicompiler_core/proc/parse_program(text, button)
	var/list/inst = list()
	if(!text)
		return inst
	var/list/allowed_tokens = list(">", "<", "+", "-", ".", ",", "T", "A", "V", "N", "\[", "\]", "{", "}", "(", ")", "^", "'", "$", "@", "#", "*")
	var/text_length = length("[text]")
	for(var/i = 1 to text_length)
		var/token = copytext("[text]", i, i + 1)
		if(token in allowed_tokens)
			inst += token
		if(token == "~")
			buttons[button] = 0
	return inst

/datum/chemicompiler_core/proc/run_program(list/program)
	if(!islist(program))
		return FALSE
	reset_vm()
	running = TRUE
	current_prog = program
	executor.status_change(CC_STATUS_RUNNING)
	executor.start_processing()
	return TRUE

/datum/chemicompiler_core/proc/get_ui_data()
	var/list/data_out = list(
		"inputValue" = output,
		"loadTimestamp" = load_timestamp,
		"sx" = sx || 0,
		"tx" = tx || 0,
		"ax" = ax || 0,
	)
	var/list/buttons_data = list()
	for(var/i = 1 to 6)
		var/has_source = !isnull(buttons[i]) && buttons[i] != 0 && buttons[i] != ""
		buttons_data += list(list("button" = has_source, "cbf" = islist(cbf[i])))
	data_out["buttons"] = buttons_data
	return data_out

/datum/chemicompiler_core/proc/on_process()
	if(!running || !islist(current_prog))
		return
	var/loop_used = 0
	var/errored = FALSE
	for(loop_used = 0, loop_used < max_operations, loop_used++)
		if(ip > length(current_prog))
			running = FALSE
			break
		exec_count++
		if(exec_count > 50000)
			errored = TRUE
			executor.error(CC_ERROR_INSTRUCTION_LIMIT)
			running = FALSE
			break
		var/token = current_prog[ip++]
		switch(token)
			if(">")
				dp = (dp + 1) % 1024
			if("<")
				dp = (dp + 1023) % 1024
			if("+")
				write_cell(read_cell() + 1)
			if("-")
				write_cell(read_cell() - 1)
			if(".")
				text_buffer += ascii2text(clamp(round(read_cell()), 0, 255))
			if("T")
				loop_used += 9
				ax = executor.reagent_temperature(sx)
			if("A", ",")
				loop_used += 9
				ax = executor.reagent_aggregate_volume(sx)
			if("V")
				loop_used += 9
				ax = executor.reagent_volume(sx, round(read_cell()))
			if("N")
				loop_used += 9
				ax = executor.no_of_reagents(sx)
			if("\[")
				if(read_cell() == 0)
					var/depth = 1
					while(ip <= length(current_prog) && depth > 0)
						var/next_token = current_prog[ip]
						if(next_token == "\[")
							depth++
						else if(next_token == "\]")
							depth--
						ip++
					if(depth > 0)
						errored = TRUE
						executor.error(CC_ERROR_INSTRUCTION_LIMIT)
						running = FALSE
						break
			if("\]")
				loop_used += 9
				if(read_cell() != 0)
					var/depth = 1
					ip--
					while(ip > 1 && depth > 0)
						ip--
						var/next_token = current_prog[ip]
						if(next_token == "\]")
							depth++
						else if(next_token == "\[")
							depth--
					if(depth > 0)
						errored = TRUE
						executor.error(CC_ERROR_INSTRUCTION_LIMIT)
						running = FALSE
						break
			if("{")
				write_cell(sx)
			if("}")
				sx = read_cell()
			if("(")
				write_cell(tx)
			if(")")
				tx = read_cell()
			if("^")
				write_cell(ax)
			if("'")
				ax = read_cell()
			if("$")
				loop_used = max_operations
				var/heat_target = (T0C - tx) + ax
				if(executor.heat_reagents(sx, heat_target))
					ip--
			if("@")
				loop_used = max_operations
				executor.transfer_reagents(sx, tx, ax)
			if("#")
				loop_used = max_operations
				executor.isolate_reagent(sx, tx, ax, round(read_cell()))
			if("*")
				awaiting_reaction_tick = TRUE
				loop_used = max_operations
		if(length(text_buffer) > 80)
			text_output += "[text_buffer]<br>"
			text_buffer = ""
	if(!running)
		text_output += text_buffer
		executor.say_message(text_output)
		executor.status_change(CC_STATUS_IDLE)
		if(!errored)
			executor.error(CC_NOTIFICATION_COMPLETE)

/datum/chemicompiler_executor
	var/list/reservoirs = list()
	var/atom/movable/holder
	var/datum/chemicompiler_core/core
	var/list/temperature_locked = list()

/datum/chemicompiler_executor/New(atom/movable/holder, core_type = /datum/chemicompiler_core)
	if(!holder)
		qdel(src)
		return
	src.holder = holder
	src.core = new core_type(src)
	reservoirs.len = src.core.max_reservoir
	for(var/i = src.core.min_reservoir to src.core.max_reservoir)
		reservoirs[i] = null

/datum/chemicompiler_executor/Destroy()
	var/max_res = core ? core.max_reservoir : length(reservoirs)
	var/atom/drop_at
	if(holder)
		drop_at = get_turf(holder)
		if(!drop_at && holder.loc)
			drop_at = holder.loc
	for(var/i = 1 to max_res)
		var/obj/item/reagent_containers/glass/container = reservoirs[i]
		if(container && !QDELETED(container))
			unlock_temperature(container)
			reservoirs[i] = null
			if(drop_at)
				container.forceMove(drop_at)
			else
				container.dropInto(null)
	QDEL_NULL(core)
	holder = null
	return ..()

/datum/chemicompiler_executor/proc/lock_temperature(obj/item/container)
	if(!container)
		return
	unlock_temperature(container)
	if(!(container.atom_flags & ATOM_FLAG_NO_TEMP_CHANGE))
		container.atom_flags |= ATOM_FLAG_NO_TEMP_CHANGE
		temperature_locked[container] = TRUE

/datum/chemicompiler_executor/proc/unlock_temperature(obj/item/container)
	if(!container)
		return
	if(temperature_locked[container])
		container.atom_flags &= ~ATOM_FLAG_NO_TEMP_CHANGE
	temperature_locked -= container

/datum/chemicompiler_executor/proc/reservoir_check(rid)
	if(!isnum(rid))
		return FALSE
	rid = round(rid)
	if(rid < core.min_reservoir || rid > core.max_reservoir)
		return FALSE
	var/obj/item/reagent_containers/glass/container = reservoirs[rid]
	if(!istype(container) || QDELETED(container) || !container.reagents)
		return FALSE
	return TRUE

/datum/chemicompiler_executor/proc/index_check(source, index)
	if(!reservoir_check(source) || !isnum(index) || index < 1)
		return FALSE
	var/obj/item/reagent_containers/glass/container = reservoirs[round(source)]
	return length(container.reagents.reagent_list) >= round(index)

/datum/chemicompiler_executor/proc/status_change(new_status)
	if(!holder)
		return
	if(istype(holder, /obj/item/device/chemicompiler))
		var/obj/item/device/chemicompiler/CC = holder
		CC.on_compiler_status(new_status)
	else if(istype(holder, /obj/machinery/chemicompiler_stationary))
		var/obj/machinery/chemicompiler_stationary/M = holder
		M.on_compiler_status(new_status)
	if(SStgui)
		SStgui.update_uis(holder)

/datum/chemicompiler_executor/proc/start_processing()
	if(!holder)
		return
	if(istype(holder, /obj/machinery))
		var/obj/machinery/M = holder
		START_PROCESSING_MACHINE(M, MACHINERY_PROCESS_SELF)
	else
		START_PROCESSING(SSprocessing, holder)

/datum/chemicompiler_executor/proc/process_tick()
	if(!core)
		return FALSE
	if(core.awaiting_reaction_tick)
		core.awaiting_reaction_tick = FALSE
		return core.running
	if(core.running)
		core.on_process()
		if(holder && SStgui)
			SStgui.update_uis(holder)
	return core.running

/datum/chemicompiler_executor/proc/show_message(message)
	if(!holder)
		return
	if(ismob(holder.loc))
		to_chat(holder.loc, SPAN_NOTICE("[message]"))
	else
		holder.visible_message(SPAN_NOTICE("[message]"))

/datum/chemicompiler_executor/proc/say_message(message)
	if(!holder || !message)
		return
	var/clean_message = strip_html_properly(replacetext("[message]", "<br>", " "))
	if(!length(clean_message))
		return
	if(ismob(holder.loc))
		to_chat(holder.loc, SPAN_NOTICE("[holder] outputs: [html_encode(clean_message)]"))
	else
		holder.visible_message(SPAN_NOTICE("[holder] outputs: [html_encode(clean_message)]"))

/datum/chemicompiler_executor/proc/beep(loud = FALSE, amount = 1)
	if(!holder)
		return
	var/turf/beep_turf = get_turf(holder)
	if(!beep_turf)
		return
	if(loud)
		playsound(beep_turf, 'sounds/machines/buzz-sigh.ogg', 40, TRUE)
	else
		playsound(beep_turf, 'sounds/machines/quiet_beep.ogg', 30, TRUE)

/proc/chemicompiler_error_message(error_code)
	switch(error_code)
		if(CC_ERROR_INVALID_SX)
			return "invalid source reservoir id"
		if(CC_ERROR_INVALID_TX)
			return "invalid target reservoir id"
		if(CC_ERROR_INVALID_CONTAINER_SX)
			return "missing container in source reservoir"
		if(CC_ERROR_INVALID_CONTAINER_TX)
			return "missing container in target reservoir"
		if(CC_ERROR_INVALID_TEMPERATURE)
			return "invalid temperature"
		if(CC_ERROR_CODE_PROTECTED)
			return "code is protected"
		if(CC_ERROR_INSTRUCTION_LIMIT)
			return "instruction limit reached"
		if(CC_ERROR_INDEX_INVALID)
			return "invalid reagent index"
		if(CC_ERROR_MANUAL_ABORT)
			return "aborted by user"
		if(CC_NOTIFICATION_COMPLETE)
			return "program complete"
		if(CC_NOTIFICATION_SAVED)
			return "code saved"
	return "unknown error"

/datum/chemicompiler_executor/proc/error(error_code)
	if(!holder)
		return
	switch(error_code)
		if(CC_ERROR_INVALID_SX, CC_ERROR_INVALID_TX)
			beep(TRUE, 1)
		if(CC_ERROR_INVALID_CONTAINER_SX, CC_ERROR_INVALID_CONTAINER_TX)
			beep(TRUE, 3)
		if(CC_ERROR_INVALID_TEMPERATURE, CC_ERROR_INDEX_INVALID)
			beep(TRUE, 4)
		if(CC_ERROR_CODE_PROTECTED)
			beep(TRUE, 5)
		if(CC_ERROR_INSTRUCTION_LIMIT)
			beep(TRUE, 2)
		if(CC_ERROR_MANUAL_ABORT)
			beep(TRUE, 6)
		if(CC_NOTIFICATION_COMPLETE)
			beep(FALSE, 1)
		if(CC_NOTIFICATION_SAVED)
			beep(FALSE, 2)
	if(error_code != CC_NOTIFICATION_COMPLETE && error_code != CC_NOTIFICATION_SAVED)
		show_message("[holder] reports: [chemicompiler_error_message(error_code)].")
	else if(error_code == CC_NOTIFICATION_COMPLETE)
		show_message("[holder] beeps quietly once.")

/datum/chemicompiler_executor/proc/reservoir_click(rid, mob/user)
	if(!core || !isnum(rid))
		return
	rid = round(rid)
	if(rid < core.min_reservoir || rid > core.max_reservoir)
		return
	var/obj/item/reagent_containers/glass/container = reservoirs[rid]
	if(istype(container) && !QDELETED(container))
		unlock_temperature(container)
		reservoirs[rid] = null
		if(user && user.put_in_hands(container))
			to_chat(user, SPAN_NOTICE("You remove [container] from [holder]."))
		else
			container.forceMove(get_turf(holder) || get_turf(user))
			to_chat(user, SPAN_NOTICE("You remove [container] from [holder]."))
		if(SStgui)
			SStgui.update_uis(holder)
		return
	if(!user)
		return
	var/obj/item/held = user.get_active_hand()
	if(!istype(held, /obj/item/reagent_containers/glass) || !held.reagents)
		return
	if(!user.unEquip(held))
		to_chat(user, SPAN_WARNING("You can't let go of [held]."))
		return
	held.forceMove(holder)
	reservoirs[rid] = held
	lock_temperature(held)
	to_chat(user, SPAN_NOTICE("You place [held] into reservoir [rid] of [holder]."))
	if(SStgui)
		SStgui.update_uis(holder)

/datum/chemicompiler_executor/proc/get_ui_data()
	if(!core)
		return list()
	var/list/data_out = core.get_ui_data()
	var/list/reservoir_data = list()
	reservoir_data.len = core.max_reservoir
	for(var/i = core.min_reservoir to core.max_reservoir)
		var/obj/item/reagent_containers/glass/container = reservoirs[i]
		if(istype(container) && !QDELETED(container) && container.reagents)
			reservoir_data[i] = "[round(container.reagents.total_volume, 0.1)]/[container.reagents.maximum_volume]"
		else
			reservoir_data[i] = null
	data_out["reservoirs"] = reservoir_data
	return data_out

/datum/chemicompiler_executor/proc/execute_ui_act(action, list/params, mob/user)
	if(!core)
		return FALSE
	switch(action)
		if("reservoir")
			reservoir_click(text2num(params["index"]) + 1, user)
			return TRUE
		if("save")
			var/button = round(text2num(params["index"])) + 1
			if(button < 1 || button > 6)
				return TRUE
			core.buttons[button] = core.output
			core.cbf[button] = core.parse_program(core.output, button)
			error(CC_NOTIFICATION_SAVED)
			return TRUE
		if("load")
			var/button = round(text2num(params["index"])) + 1
			if(button < 1 || button > 6)
				return TRUE
			var/stored = core.buttons[button]
			if(isnull(stored) || stored == 0 || stored == "")
				error(CC_ERROR_CODE_PROTECTED)
				return TRUE
			core.output = stored
			core.load_timestamp = world.time
			return TRUE
		if("run")
			var/button = round(text2num(params["index"])) + 1
			if(button < 1 || button > 6 || core.running)
				return TRUE
			if(islist(core.cbf[button]))
				core.run_program(core.cbf[button])
				return TRUE
			return FALSE
		if("updateInputValue")
			core.output = params["value"] ? "[params["value"]]" : ""
			return FALSE
	return FALSE

/datum/chemicompiler_executor/proc/reagent_temperature(rid)
	if(!reservoir_check(rid))
		if(isnum(rid) && (rid < core.min_reservoir || rid > core.max_reservoir))
			error(CC_ERROR_INVALID_SX)
		else
			error(CC_ERROR_INVALID_CONTAINER_SX)
		return 0
	var/obj/item/reagent_containers/glass/container = reservoirs[round(rid)]
	return round(container.temperature - T0C, 1)

/datum/chemicompiler_executor/proc/reagent_aggregate_volume(rid)
	if(!reservoir_check(rid))
		if(isnum(rid) && (rid < core.min_reservoir || rid > core.max_reservoir))
			error(CC_ERROR_INVALID_SX)
		else
			error(CC_ERROR_INVALID_CONTAINER_SX)
		return 0
	var/obj/item/reagent_containers/glass/container = reservoirs[round(rid)]
	return round(container.reagents.total_volume, 1)

/datum/chemicompiler_executor/proc/reagent_volume(rid, reagent_index)
	if(!reservoir_check(rid))
		if(isnum(rid) && (rid < core.min_reservoir || rid > core.max_reservoir))
			error(CC_ERROR_INVALID_SX)
		else
			error(CC_ERROR_INVALID_CONTAINER_SX)
		return 0
	if(!index_check(rid, reagent_index))
		error(CC_ERROR_INDEX_INVALID)
		return 0
	var/obj/item/reagent_containers/glass/container = reservoirs[round(rid)]
	var/datum/reagent/reagent = container.reagents.reagent_list[round(reagent_index)]
	return reagent ? round(container.reagents.get_reagent_amount(reagent.type), 1) : 0

/datum/chemicompiler_executor/proc/no_of_reagents(rid)
	if(!reservoir_check(rid))
		if(isnum(rid) && (rid < core.min_reservoir || rid > core.max_reservoir))
			error(CC_ERROR_INVALID_SX)
		else
			error(CC_ERROR_INVALID_CONTAINER_SX)
		return 0
	var/obj/item/reagent_containers/glass/container = reservoirs[round(rid)]
	return length(container.reagents.reagent_list)

/datum/chemicompiler_executor/proc/validate_pouring(source, target, index = 0)
	if(!isnum(source) || !isnum(target))
		error(CC_ERROR_INVALID_SX)
		return FALSE
	source = round(source)
	target = round(target)
	if(source < core.min_reservoir || source > core.max_reservoir)
		error(CC_ERROR_INVALID_SX)
		return FALSE
	if((target < core.min_reservoir || target > core.max_reservoir) && !(target in core.util_reservoir))
		error(CC_ERROR_INVALID_TX)
		return FALSE
	if(!reservoir_check(source))
		error(CC_ERROR_INVALID_CONTAINER_SX)
		return FALSE
	if(target <= core.max_reservoir && !reservoir_check(target))
		error(CC_ERROR_INVALID_CONTAINER_TX)
		return FALSE
	if(index && !index_check(source, index))
		error(CC_ERROR_INDEX_INVALID)
		return FALSE
	return TRUE

/datum/chemicompiler_executor/proc/transfer_reagents(source, target, amount)
	if(!validate_pouring(source, target))
		return
	source = round(source)
	target = round(target)
	amount = isnum(amount) ? amount : 0
	var/obj/item/reagent_containers/glass/container = reservoirs[source]
	var/datum/reagents/RS = container.reagents
	show_message("[holder] emits a slight humming sound.")
	if(target <= core.max_reservoir)
		var/obj/item/reagent_containers/glass/destination = reservoirs[target]
		RS.trans_to_holder(destination.reagents, amount)
	else if(target == 11)
		if(RS.total_volume >= 1 && amount > 0)
			show_message("[holder] makes an alarming grinding noise!")
			var/obj/item/reagent_containers/pill/P = new(get_turf(holder))
			RS.trans_to_holder(P.reagents, amount)
			show_message("[holder] ejects a pill.")
		else
			show_message("[holder] doesn't have enough reagents to make a pill.")
	else if(target == 12)
		if(RS.total_volume >= 1 && amount > 0)
			var/obj/item/reagent_containers/glass/beaker/vial/V = new(get_turf(holder))
			RS.trans_to_holder(V.reagents, amount)
			show_message("[holder] ejects a vial of some unknown substance.")
		else
			show_message("[holder] doesn't have enough reagents to make a vial.")
	else if(target == 13)
		if(RS.total_volume > 0)
			RS.trans_to_turf(get_turf(holder), amount)
			show_message("Something drips out the side of [holder].")

/datum/chemicompiler_executor/proc/isolate_reagent(source, target, amount, index)
	if(!validate_pouring(source, target, index))
		return
	source = round(source)
	target = round(target)
	index = round(index)
	amount = isnum(amount) ? amount : 0
	var/obj/item/reagent_containers/glass/container = reservoirs[source]
	var/datum/reagents/RS = container.reagents
	var/datum/reagent/reagent = RS.reagent_list[index]
	if(!reagent)
		error(CC_ERROR_INDEX_INVALID)
		return
	var/move_amount = min(amount, reagent.volume)
	if(move_amount <= 0)
		return
	var/reagent_type = reagent.type
	show_message("[holder] emits a slight humming sound.")
	if(target <= core.max_reservoir)
		var/obj/item/reagent_containers/glass/destination = reservoirs[target]
		RS.trans_type_to(destination.reagents, reagent_type, move_amount)
	else if(target == 11)
		var/obj/item/reagent_containers/pill/P = new(get_turf(holder))
		RS.trans_type_to(P.reagents, reagent_type, move_amount)
		show_message("[holder] ejects a pill.")
	else if(target == 12)
		var/obj/item/reagent_containers/glass/beaker/vial/V = new(get_turf(holder))
		RS.trans_type_to(V.reagents, reagent_type, move_amount)
		show_message("[holder] ejects a vial of some unknown substance.")
	else if(target == 13)
		var/datum/reagents/temp = new /datum/reagents(max(move_amount, 1), GLOB.temp_reagents_holder)
		RS.trans_type_to(temp, reagent_type, move_amount)
		temp.touch_turf(get_turf(holder))
		qdel(temp)
		show_message("Something drips out the side of [holder].")

/datum/chemicompiler_executor/proc/heat_reagents(rid, target_temp)
	if(!isnum(rid) || round(rid) < core.min_reservoir || round(rid) > core.max_reservoir)
		error(CC_ERROR_INVALID_SX)
		return FALSE
	if(!reservoir_check(rid))
		error(CC_ERROR_INVALID_CONTAINER_SX)
		return FALSE
	if(!isnum(target_temp) || target_temp < 1 || target_temp > 9000)
		error(CC_ERROR_INVALID_TEMPERATURE)
		return FALSE
	rid = round(rid)
	var/obj/item/reagent_containers/glass/container = reservoirs[rid]
	var/current_temp = container.temperature
	var/difference = target_temp - current_temp
	var/heating_cap = 25
	var/new_temp
	if(difference >= 0)
		new_temp = current_temp + min(ceil(difference), heating_cap)
	else
		new_temp = max(1, current_temp + max(round(difference), -heating_cap))
	var/still_heating = abs(difference) > heating_cap
	container.temperature = new_temp
	HANDLE_REACTIONS(container.reagents)
	if(still_heating)
		if(!core.is_heating)
			core.is_heating = TRUE
			show_message("[holder] clicks.")
	else
		if(core.is_heating)
			core.is_heating = FALSE
			show_message("[holder] clicks.")
	return still_heating

/obj/item/device/chemicompiler
	name = "portable ChemiCompiler CCX7620"
	desc = "An extremely complex device for mixing, heating, or otherwise manipulating chemical mixes."
	icon = 'icons/obj/chemicompiler.dmi'
	icon_state = "chemicompiler"
	w_class = ITEM_SIZE_SMALL
	var/datum/chemicompiler_executor/executor

/obj/item/device/chemicompiler/Initialize()
	. = ..()
	executor = new(src, /datum/chemicompiler_core/portable)

/obj/item/device/chemicompiler/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	QDEL_NULL(executor)
	return ..()

/obj/item/device/chemicompiler/attack_self(mob/user)
	tgui_interact(user)

/obj/item/device/chemicompiler/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/reagent_containers/glass))
		tgui_interact(user)
		return TRUE
	return ..()

/obj/item/device/chemicompiler/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemiCompiler", name, 600, 500)
		ui.open()

/obj/item/device/chemicompiler/tgui_data(mob/user)
	return executor ? executor.get_ui_data() : list()

/obj/item/device/chemicompiler/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return TRUE
	if(!executor)
		return FALSE
	return executor.execute_ui_act(action, params, ui?.user || usr)

/obj/item/device/chemicompiler/proc/on_compiler_status(new_status)
	icon_state = (new_status == CC_STATUS_RUNNING) ? "chemicompiler_running" : "chemicompiler"
	update_icon()

/obj/item/device/chemicompiler/Process()
	if(executor && executor.process_tick())
		return
	return PROCESS_KILL

/obj/machinery/chemicompiler_stationary
	name = "ChemiCompiler CCS1001"
	desc = "This device looks very difficult to use."
	icon = 'icons/obj/chemicompiler.dmi'
	icon_state = "chemicompiler_st_off"
	density = TRUE
	anchored = TRUE
	use_power = POWER_USE_IDLE
	idle_power_usage = 10
	var/datum/chemicompiler_executor/executor
	var/core_running = FALSE

/obj/machinery/chemicompiler_stationary/Initialize()
	. = ..()
	executor = new(src, /datum/chemicompiler_core)
	update_compiler_icon()

/obj/machinery/chemicompiler_stationary/Destroy()
	QDEL_NULL(executor)
	return ..()

/obj/machinery/chemicompiler_stationary/proc/update_compiler_icon()
	if(stat & BROKEN || !powered())
		icon_state = "chemicompiler_st_off"
	else if(core_running)
		icon_state = "chemicompiler_st_working"
	else
		icon_state = "chemicompiler_st_on"
	update_icon()

/obj/machinery/chemicompiler_stationary/power_change()
	. = ..()
	update_compiler_icon()

/obj/machinery/chemicompiler_stationary/proc/on_compiler_status(new_status)
	core_running = (new_status == CC_STATUS_RUNNING)
	update_compiler_icon()

/obj/machinery/chemicompiler_stationary/attack_hand(mob/user)
	if(stat & BROKEN || !powered())
		to_chat(user, SPAN_WARNING("You can't seem to power it on!"))
		return TRUE
	tgui_interact(user)
	return TRUE

/obj/machinery/chemicompiler_stationary/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/reagent_containers/glass))
		if(stat & BROKEN || !powered())
			to_chat(user, SPAN_WARNING("You can't seem to power it on!"))
			return TRUE
		tgui_interact(user)
		return TRUE
	return ..()

/obj/machinery/chemicompiler_stationary/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ChemiCompiler", name, 600, 500)
		ui.open()

/obj/machinery/chemicompiler_stationary/tgui_state(mob/user)
	return GLOB.physical_tgui_state

/obj/machinery/chemicompiler_stationary/tgui_data(mob/user)
	return executor ? executor.get_ui_data() : list()

/obj/machinery/chemicompiler_stationary/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return TRUE
	if(!executor)
		return FALSE
	return executor.execute_ui_act(action, params, ui?.user || usr)

/obj/machinery/chemicompiler_stationary/Process()
	if(executor && executor.process_tick())
		return
	return PROCESS_KILL

/obj/machinery/chemicompiler_stationary/ex_act(severity)
	switch(severity)
		if(1.0)
			qdel(src)
			return
		if(2.0)
			if(prob(50))
				qdel(src)
				return
	return ..()

#undef CC_ERROR_INVALID_SX
#undef CC_ERROR_INVALID_TX
#undef CC_ERROR_INVALID_CONTAINER_SX
#undef CC_ERROR_INVALID_CONTAINER_TX
#undef CC_ERROR_INVALID_TEMPERATURE
#undef CC_ERROR_CODE_PROTECTED
#undef CC_ERROR_INSTRUCTION_LIMIT
#undef CC_ERROR_INDEX_INVALID
#undef CC_ERROR_MANUAL_ABORT
#undef CC_NOTIFICATION_COMPLETE
#undef CC_NOTIFICATION_SAVED
#undef CC_STATUS_IDLE
#undef CC_STATUS_RUNNING
