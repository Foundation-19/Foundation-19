/obj/machinery/sleeper
	name = "sleeper"
	desc = "A fancy bed with built-in injectors, a dialysis machine, and a limited health scanner."
	icon = 'icons/obj/Cryogenic2.dmi'
	icon_state = "sleeper_0"
	density = TRUE
	anchored = TRUE
	clicksound = 'sounds/machines/buttonbeep.ogg'
	clickvol = 30
	base_type = /obj/machinery/sleeper
	construct_state = /decl/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0
	machine_name = "sleeper"
	machine_desc = "Sleepers are high-powered, full-body beds that can synthesize and inject simple chemicals, as well as dialyze substances from a patient's blood and slow down their body functions."
	var/mob/living/carbon/human/occupant = null
	var/list/base_chemicals = list("Inaprovaline" = /datum/reagent/medicine/inaprovaline, "Paracetamol" = /datum/reagent/medicine/painkiller/paracetamol, "Dylovene" = /datum/reagent/medicine/dylovene, "Dexalin" = /datum/reagent/medicine/dexalin)
	var/list/available_chemicals = list()
	var/list/upgrade_chemicals = list("Imidazoline" = /datum/reagent/medicine/imidazoline, "Alkysine" = /datum/reagent/medicine/alkysine, "Hyronalin" = /datum/reagent/medicine/hyronalin)
	var/list/upgrade2_chemicals = list("Bicaridine" = /datum/reagent/medicine/bicaridine, "Kelotane" = /datum/reagent/medicine/kelotane)
	var/list/antag_chemicals = list("Hair Remover" = /datum/reagent/toxin/hair_remover, "Chloral Hydrate" = /datum/reagent/chloral_hydrate)
	var/obj/item/reagent_containers/glass/beaker = null
	var/filtering = 0
	var/pump
	var/list/stasis_settings = list(1, 2, 5, 10)
	var/stasis = 1
	var/synth_modifier = 1
	var/pump_speed
	var/stasis_power = 5 KILOWATTS

	idle_power_usage = 15
	active_power_usage = 1 KILOWATTS //builtin health analyzer, dialysis machine, injectors.

/obj/machinery/sleeper/Initialize(mapload, d = 0, populate_parts = TRUE)
	. = ..()
	if(populate_parts)
		beaker = new /obj/item/reagent_containers/glass/beaker/large(src)
	update_icon()

/obj/machinery/sleeper/examine(mob/user, distance)
	. = ..()
	if (distance <= 1)
		if (beaker)
			to_chat(user, "It is loaded with a beaker.")
		if(occupant)
			occupant.examine(arglist(args))
		if (emagged && user.skill_check(SKILL_MEDICAL, SKILL_EXPERIENCED))
			to_chat(user, "The sleeper chemical synthesis controls look tampered with.")


/obj/machinery/sleeper/Process()
	if(stat & (NOPOWER|BROKEN))
		if(occupant)
			go_out()
		return

	if(filtering > 0)
		if(beaker)
			if(beaker.reagents.total_volume < beaker.reagents.maximum_volume)
				var/pumped = 0
				for(var/datum/reagent/x in occupant.reagents.reagent_list)
					occupant.reagents.trans_to_obj(beaker, pump_speed)
					pumped++
				if(ishuman(occupant))
					occupant.vessel.trans_to_obj(beaker, pumped + 1)
		else
			toggle_filter()
	if(pump > 0)
		if(beaker && istype(occupant))
			if(beaker.reagents.total_volume < beaker.reagents.maximum_volume)
				var/datum/reagents/ingested = occupant.get_ingested_reagents()
				if(ingested)
					for(var/datum/reagent/x in ingested.reagent_list)
						ingested.trans_to_obj(beaker, pump_speed)
		else
			toggle_pump()

	if(iscarbon(occupant) && stasis > 1)
		occupant.SetStasis(stasis)
		if (occupant.stat == UNCONSCIOUS && prob(2))
			to_chat(occupant, SPAN_NOTICE(SPAN_BOLD("... [pick("comfy", "feels slow", "warm")] ...")))

/obj/machinery/sleeper/on_update_icon()
	if(!occupant)
		icon_state = "sleeper_0"
	else if(stat & (BROKEN|NOPOWER))
		icon_state = "sleeper_1"
	else
		icon_state = "sleeper_2"

/obj/machinery/sleeper/DefaultTopicState()
	return GLOB.outside_state

/obj/machinery/sleeper/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/sleeper/tgui_interact(mob/user, datum/tgui/ui)
	if(user == occupant)
		to_chat(user, SPAN_WARNING("You can't reach the controls from the inside."))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Sleeper", "Sleeper UI")
		ui.open()

/obj/machinery/sleeper/tgui_data(mob/user)
	var/list/data = list()
	data["power"] = stat & (NOPOWER|BROKEN) ? 0 : 1

	var/list/reagents = list()
	for(var/T in available_chemicals)
		var/list/reagent = list()
		reagent["name"] = T
		if(occupant && occupant.reagents)
			reagent["amount"] = occupant.reagents.get_reagent_amount(available_chemicals[T])
		reagents += list(reagent)
	data["reagents"] = reagents

	if(istype(occupant))
		var/scan = user.skill_check(SKILL_MEDICAL, SKILL_TRAINED) ? medical_scan_results(occupant) : SPAN_CLASS("white","<b>Contains: \the [occupant]</b>")
		scan = replacetext(scan,"'scan_notice'","'white'")
		scan = replacetext(scan,"'scan_warning'","'average'")
		scan = replacetext(scan,"'scan_danger'","'bad'")
		data["occupant"] = scan
	else
		data["occupant"] = 0
	if(beaker)
		data["beaker"] = beaker.reagents.get_free_space()
	else
		data["beaker"] = -1
	data["filtering"] = filtering
	data["pump"] = pump
	data["stasis"] = stasis
	data["stasis_settings"] = stasis_settings
	data["skill_check"] = user.skill_check(SKILL_MEDICAL, SKILL_BASIC)
	return data

/obj/machinery/sleeper/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	if(usr == occupant)
		return

	switch(action)
		if("eject")
			go_out()
			return TRUE
		if("beaker")
			remove_beaker()
			return TRUE
		if("filter")
			if(filtering != text2num(params["filter"]))
				toggle_filter()
			return TRUE
		if("pump")
			if(pump != text2num(params["pump"]))
				toggle_pump()
			return TRUE
		if("chemical")
			var/amount = text2num(params["amount"])
			var/chemical_name = params["chemical"]
			if(occupant && occupant.stat != DEAD)
				if(chemical_name in available_chemicals)
					inject_chemical(usr, chemical_name, amount)
			return TRUE
		if("stasis")
			var/nstasis = text2num(params["stasis"])
			if(stasis != nstasis && (nstasis in stasis_settings))
				stasis = nstasis
				change_power_consumption(initial(active_power_usage) + stasis_power * (stasis-1), POWER_USE_ACTIVE)
			return TRUE

/obj/machinery/sleeper/state_transition(decl/machine_construction/default/new_state)
	. = ..()
	if(istype(new_state))
		updateUsrDialog()
		go_out()

/obj/machinery/sleeper/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_containers/glass))
		add_fingerprint(user)
		if(!beaker)
			if(!user.unEquip(I, src))
				return
			beaker = I
			user.visible_message(SPAN_NOTICE("\The [user] adds \a [I] to \the [src]."), SPAN_NOTICE("You add \a [I] to \the [src]."))
		else
			to_chat(user, SPAN_WARNING("\The [src] has a beaker already."))
		return TRUE
	return ..()

/obj/machinery/sleeper/MouseDrop_T(mob/target, mob/user)
	if(!CanMouseDrop(target, user))
		return
	if(!istype(target))
		return
	if(target.buckled)
		to_chat(user, SPAN_WARNING("Unbuckle the subject before attempting to move them."))
		return
	if(panel_open)
		to_chat(user, SPAN_WARNING("Close the maintenance panel before attempting to place the subject in the sleeper."))
		return
	go_in(target, user)

/obj/machinery/sleeper/relaymove(mob/user)
	..()
	go_out()

/obj/machinery/sleeper/emp_act(severity)
	if(filtering)
		toggle_filter()

	if(stat & (BROKEN|NOPOWER))
		..(severity)
		return

	go_out()

	..(severity)
/obj/machinery/sleeper/proc/toggle_filter()
	if(!occupant || !beaker)
		filtering = 0
		return
	to_chat(occupant, SPAN_WARNING("You feel like your blood is being sucked away."))
	filtering = !filtering

/obj/machinery/sleeper/proc/toggle_pump()
	if(!occupant || !beaker)
		pump = 0
		return
	to_chat(occupant, SPAN_WARNING("You feel a tube jammed down your throat."))
	pump = !pump

/obj/machinery/sleeper/proc/go_in(mob/M, mob/user)
	if(!M)
		return
	if(stat & (BROKEN|NOPOWER))
		return
	if(occupant)
		to_chat(user, SPAN_WARNING("\The [src] is already occupied."))
		return

	if(M == user)
		user.visible_message("\The [user] starts climbing into \the [src].", "You start climbing into \the [src].")
	else
		user.visible_message(
			"\The [user] starts putting [M] into \the [src].",
			"You start putting [M] into \the [src].",
			exclude_mobs = list(M)
		)
		M.show_message("\The [user] starts putting you into \the [src].", VISIBLE_MESSAGE)

	if(do_after(user, 2.5 SECONDS, src, bonus_percentage = 25))
		if(occupant)
			to_chat(user, SPAN_WARNING("\The [src] is already occupied."))
			return
		set_occupant(M)

/obj/machinery/sleeper/proc/go_out()
	if(!occupant)
		return
	if(occupant.client)
		occupant.client.eye = occupant.client.mob
		occupant.client.perspective = MOB_PERSPECTIVE
	occupant.dropInto(loc)
	set_occupant(null)

	for(var/obj/O in (contents - component_parts)) // In case an object was dropped inside or something. Excludes the beaker and component parts.
		if(O == beaker)
			continue
		O.dropInto(loc)
	toggle_filter()

/obj/machinery/sleeper/AltClick(mob/user)
	if(CanDefaultInteract(user))
		go_out()
	else
		..()

/obj/machinery/sleeper/handle_atom_del(atom/deleting_atom)
	. = ..()
	if(deleting_atom == occupant)
		set_occupant(null)
		toggle_filter() // shuts itself off with nobody inside

/obj/machinery/sleeper/proc/set_occupant(mob/living/carbon/occupant)
	src.occupant = occupant
	update_icon()
	if(!occupant)
		SetName(initial(name))
		update_use_power(POWER_USE_IDLE)
		return
	occupant.forceMove(src)
	occupant.stop_pulling()
	if(occupant.client)
		occupant.client.perspective = EYE_PERSPECTIVE
		occupant.client.eye = src
	SetName("[name] ([occupant])")
	update_use_power(POWER_USE_ACTIVE)

/obj/machinery/sleeper/proc/remove_beaker()
	if(beaker)
		beaker.dropInto(loc)
		beaker = null
		toggle_filter()
		toggle_pump()

/obj/machinery/sleeper/proc/inject_chemical(mob/living/user, chemical_name, amount)
	if(stat & (BROKEN|NOPOWER))
		return

	var/chemical_type = available_chemicals[chemical_name]
	if(occupant && occupant.reagents)
		if(occupant.reagents.get_reagent_amount(chemical_type) + amount <= 20)
			use_power_oneoff(amount * CHEM_SYNTH_ENERGY * synth_modifier)
			occupant.reagents.add_reagent(chemical_type, amount)
			var/datum/reagent/R = chemical_type
			if (initial(R.should_admin_log))
				admin_inject_log(user, occupant, src, chemical_type, amount)
			to_chat(user, "Occupant now has [occupant.reagents.get_reagent_amount(chemical_type)] unit\s of [chemical_name] in their bloodstream.")
		else
			to_chat(user, "The subject has too many chemicals.")
	else
		to_chat(user, "There's no suitable occupant in \the [src].")

/obj/machinery/sleeper/RefreshParts()
	..()
	var/T = Clamp(total_component_rating_of_type(/obj/item/stock_parts/scanning_module), 1, 10)
	T = max(T,1)
	synth_modifier = 1/T
	pump_speed = 2 + T

	T = total_component_rating_of_type(/obj/item/stock_parts/manipulator)
	available_chemicals = base_chemicals.Copy()
	if (T >= 4)
		available_chemicals |= upgrade_chemicals
	if (T >= 6)
		available_chemicals |= upgrade2_chemicals


/obj/machinery/sleeper/emag_act(remaining_charges, mob/user)
	emagged = !emagged
	to_chat(user, SPAN_DANGER("You [emagged ? "disable" : "enable"] \the [src]'s chemical synthesis safety checks."))

	if (emagged)
		available_chemicals |= antag_chemicals
	else
		available_chemicals -= antag_chemicals
	return 1
