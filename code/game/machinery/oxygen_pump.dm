#define TANK_MAX_RELEASE_PRESSURE (3*ONE_ATMOSPHERE)
#define TANK_DEFAULT_RELEASE_PRESSURE ONE_ATMOSPHERE

/obj/machinery/oxygen_pump
	name = "emergency oxygen pump"
	icon = 'icons/obj/walllocker.dmi'
	desc = "A wall mounted oxygen pump with a retractable face mask that you can pull over your face in case of emergencies."
	icon_state = "emerg"

	anchored = TRUE

	var/obj/item/tank/tank
	var/mob/living/carbon/breather
	var/obj/item/clothing/mask/breath/contained

	var/spawn_type = /obj/item/tank/emergency/oxygen/engi
	var/mask_type = /obj/item/clothing/mask/breath/emergency
	var/icon_state_open = "emerg_open"
	var/icon_state_closed = "emerg"

	power_channel = ENVIRON
	idle_power_usage = 10
	active_power_usage = 120 // No idea what the realistic amount would be.

/obj/machinery/oxygen_pump/New()
	..()
	tank = new spawn_type (src)
	contained = new mask_type (src)

/obj/machinery/oxygen_pump/Destroy()
	if(breather)
		breather.set_internals(null)
	if(tank)
		qdel(tank)
	if(breather)
		breather.drop_from_inventory(contained)
		src.visible_message(SPAN_NOTICE("The mask rapidly retracts just before /the [src] is destroyed!"))
	qdel(contained)
	contained = null
	breather = null
	return ..()

/obj/machinery/oxygen_pump/MouseDrop(mob/living/carbon/human/target, src_location, over_location)
	..()
	if(istype(target) && CanMouseDrop(target))
		if(!can_apply_to_target(target, usr)) // There is no point in attempting to apply a mask if it's impossible.
			return
		if(usr == target)
			usr.visible_message(
				"\The [usr] begins placing the mask onto [usr.p_themself()]...",
				"You begin placing the mask onto yourself..."
			)
		else
			usr.visible_message(
				"\The [usr] begins placing the mask onto [target]...",
				"You begin placing the mask onto [target]...",
				exclude_mobs = list(target)
			)
			target.show_message("\The [usr] begins placing the mask onto you...", VISIBLE_MESSAGE)
		if(do_after(usr, 3 SECONDS, target, do_flags = DO_DEFAULT | DO_SHOW_TARGET, bonus_percentage = 25))
			if(!can_apply_to_target(target, usr))
				return
			// place mask and add fingerprints
			if(usr == target)
				usr.visible_message("\The [usr] has placed the mask on [usr.p_their()] mouth.", "You have placed the mask on your mouth.")
			else
				usr.visible_message(
					"\The [usr] has placed the mask on [target]'s mouth.",
					"You have placed the mask on [target]'s mouth.",
					exclude_mobs = list(target)
				)
				target.show_message("\The [usr] has placed the mask on your mouth.", VISIBLE_MESSAGE)
			attach_mask(target)
			src.add_fingerprint(usr)


/obj/machinery/oxygen_pump/physical_attack_hand(mob/user)
	if((stat & MAINT) && tank)
		user.visible_message(SPAN_NOTICE("\The [user] removes \the [tank] from \the [src]."), SPAN_NOTICE("You remove \the [tank] from \the [src]."))
		user.put_in_hands(tank)
		src.add_fingerprint(user)
		tank.add_fingerprint(user)
		tank = null
		return TRUE
	if(breather)
		detach_mask(user)
		return TRUE

/obj/machinery/oxygen_pump/interface_interact(mob/user)
	tgui_interact(user)
	return TRUE

/obj/machinery/oxygen_pump/proc/attach_mask(mob/living/carbon/C)
	if(C && istype(C))
		contained.dropInto(C.loc)
		C.equip_to_slot(contained, slot_wear_mask)
		if(tank)
			tank.forceMove(C)
		breather = C

/obj/machinery/oxygen_pump/proc/set_internals(mob/living/carbon/C)
	if(C && istype(C))
		if(!C.internal && tank)
			breather.set_internals(tank)
		update_use_power(POWER_USE_ACTIVE)

/obj/machinery/oxygen_pump/proc/detach_mask(mob/user)
	if(tank)
		tank.forceMove(src)
	breather.drop_from_inventory(contained, src)
	if(user)
		user.visible_message(SPAN_NOTICE("\The [user] detaches \the [contained] and it rapidly retracts back into \the [src]!"), SPAN_NOTICE("You detach \the [contained] and it rapidly retracts back into \the [src]!"))
	else
		visible_message(SPAN_NOTICE("\The [contained] rapidly retracts back into \the [src]!"))
	if(breather.internals)
		breather.internals.icon_state = "internal0"
	breather = null
	update_use_power(POWER_USE_IDLE)

/obj/machinery/oxygen_pump/proc/can_apply_to_target(mob/living/carbon/human/target, mob/user as mob)
	if(!user)
		user = target
	// Check target validity
	if(!target.organs_by_name[BP_HEAD])
		to_chat(user, SPAN_WARNING("\The [target] doesn't have a head."))
		return
	if(!target.check_has_mouth())
		to_chat(user, SPAN_WARNING("\The [target] doesn't have a mouth."))
		return
	if(target.wear_mask && target != breather)
		to_chat(user, SPAN_WARNING("\The [target] is already wearing a mask."))
		return
	if(target.head && (target.head.body_parts_covered & FACE))
		to_chat(user, SPAN_WARNING("Remove their [target.head] first."))
		return
	if(!tank)
		to_chat(user, SPAN_WARNING("There is no tank in \the [src]."))
		return
	if(stat & MAINT)
		to_chat(user, SPAN_WARNING("Please close \the maintenance hatch first."))
		return
	if(!Adjacent(target))
		to_chat(user, SPAN_WARNING("Please stay close to \the [src]."))
		return
	//when there is a breather:
	if(breather && target != breather)
		to_chat(user, SPAN_WARNING("\The pump is already in use."))
		return
	//Checking if breather is still valid
	if(target == breather && target.wear_mask != contained)
		to_chat(user, SPAN_WARNING("\The [target] is not using the supplied mask."))
		return
	return 1

/obj/machinery/oxygen_pump/attackby(obj/item/W as obj, mob/user as mob)
	if(isScrewdriver(W))
		stat ^= MAINT
		user.visible_message(SPAN_NOTICE("\The [user] [stat & MAINT ? "opens" : "closes"] \the [src]."), SPAN_NOTICE("You [stat & MAINT ? "open" : "close"] \the [src]."))
		if(stat & MAINT)
			icon_state = icon_state_open
		if(!stat)
			icon_state = icon_state_closed
		//TO-DO: Open icon
	if(istype(W, /obj/item/tank) && (stat & MAINT))
		if(tank)
			to_chat(user, SPAN_WARNING("\The [src] already has a tank installed!"))
		else
			if(!user.unEquip(W, src))
				return
			tank = W
			user.visible_message(SPAN_NOTICE("\The [user] installs \the [tank] into \the [src]."), SPAN_NOTICE("You install \the [tank] into \the [src]."))
			src.add_fingerprint(user)
	if(istype(W, /obj/item/tank) && !stat)
		to_chat(user, SPAN_WARNING("Please open the maintenance hatch first."))

/obj/machinery/oxygen_pump/examine(mob/user)
	. = ..()
	if(tank)
		to_chat(user, "The meter shows [round(tank.air_contents.return_pressure())]")
	else
		to_chat(user, SPAN_WARNING("It is missing a tank!"))


/obj/machinery/oxygen_pump/Process()
	if(breather)
		if(!can_apply_to_target(breather))
			detach_mask()
		else if(!breather.internal && tank)
			set_internals(breather)


//Create rightclick to view tank settings
/obj/machinery/oxygen_pump/verb/settings()
	set src in oview(1)
	set category = "Object"
	set name = "Show Tank Settings"
	tgui_interact(usr)

/obj/machinery/oxygen_pump/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "OxygenPump", "Tank", 500, 300)
		ui.open()

/obj/machinery/oxygen_pump/tgui_data(mob/user)
	var/list/data = list()
	if(!tank)
		data["tankPressure"] = 0
		data["releasePressure"] = 0
		data["defaultReleasePressure"] = 0
		data["maxReleasePressure"] = 0
		data["maskConnected"] = 0
		data["tankInstalled"] = 0
	if(tank)
		data["tankPressure"] = round(tank.air_contents.return_pressure() ? tank.air_contents.return_pressure() : 0)
		data["releasePressure"] = round(tank.distribute_pressure ? tank.distribute_pressure : 0)
		data["defaultReleasePressure"] = round(TANK_DEFAULT_RELEASE_PRESSURE)
		data["maxReleasePressure"] = round(TANK_MAX_RELEASE_PRESSURE)
		data["tankInstalled"] = 1

	data["maskConnected"] = breather ? 1 : 0

	return data

/obj/machinery/oxygen_pump/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE

	if(action == "dist_p")
		if(params["dist_p"] == "reset")
			tank.distribute_pressure = TANK_DEFAULT_RELEASE_PRESSURE
		else if(params["dist_p"] == "max")
			tank.distribute_pressure = TANK_MAX_RELEASE_PRESSURE
		else
			var/cp = text2num(params["dist_p"])
			tank.distribute_pressure += cp
		tank.distribute_pressure = min(max(round(tank.distribute_pressure), 0), TANK_MAX_RELEASE_PRESSURE)
		return TRUE
