/obj/item/anobattery
	name = "Anomaly power battery"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "anobattery0"
	var/datum/artifact_effect/battery_effect
	var/capacity = 300
	var/stored_charge = 0
	var/effect_id = ""

/obj/item/anobattery/proc/UpdateSprite()
	var/p = (stored_charge/capacity)*100
	p = min(p, 100)
	icon_state = "anobattery[round(p,25)]"

/obj/item/anobattery/proc/use_power(amount)
	stored_charge = max(0, stored_charge - amount)

/obj/item/anodevice
	name = "Anomaly power utilizer"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "anodev"
	var/activated = 0
	var/duration = 0
	var/interval = 0
	var/time_end = 0
	var/last_activation = 0
	var/last_process = 0
	var/obj/item/anobattery/inserted_battery
	var/turf/archived_loc
	var/energy_consumed_on_touch = 100

/obj/item/anodevice/Initialize()
	. = ..()
	START_PROCESSING(SSobj, src)

/obj/item/anodevice/attackby(obj/I as obj, mob/user as mob)
	if(istype(I, /obj/item/anobattery))
		if(!inserted_battery)
			if(!user.unEquip(I, src))
				return
			to_chat(user, SPAN_NOTICE("You insert the battery."))
			inserted_battery = I
			UpdateSprite()
	else
		return ..()

/obj/item/anodevice/attack_self(mob/user as mob)
	tgui_interact(user)

/obj/item/anodevice/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DeviceBattery", name)
		ui.open()

/obj/item/anodevice/tgui_data(mob/user)
	var/list/data = list()
	data["activated"] = activated
	data["has_battery"] = inserted_battery ? 1 : 0
	data["duration"] = duration / 10
	data["interval"] = interval / 10
	if(inserted_battery)
		data["battery_name"] = inserted_battery.name
		data["artifact_id"] = inserted_battery.battery_effect?.artifact_id ? inserted_battery.battery_effect.artifact_id : "NA"
		data["stored_charge"] = inserted_battery.stored_charge
		data["capacity"] = inserted_battery.capacity
		data["time_left"] = round(max((time_end - last_process) / 10, 0))
	return data

/obj/item/anodevice/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	switch(action)
		if("changetime")
			var/timedif = text2num(params["changetime"])
			if(params["duration"])
				duration += timedif
				//max 30 sec duration
				duration = min(max(duration, 0), 300)
				if(activated)
					time_end += timedif
			else if(params["interval"])
				interval += timedif
				//max 10 sec interval
				interval = min(max(interval, 0), 100)
			return TRUE
		if("startup")
			if(inserted_battery && inserted_battery.battery_effect && (inserted_battery.stored_charge > 0) )
				activated = 1
				last_process = world.time
				src.visible_message(SPAN_NOTICE("[icon2html(src, viewers(get_turf(src)))] [src] whirrs."), SPAN_NOTICE("[icon2html(src, src)] You hear something whirr."))
				if(!inserted_battery.battery_effect.activated)
					inserted_battery.battery_effect.ToggleActivate(1)
				time_end = world.time + duration
			return TRUE
		if("shutdown")
			activated = 0
			return TRUE
		if("ejectbattery")
			shutdown_emission()
			inserted_battery.dropInto(loc)
			inserted_battery = null
			UpdateSprite()
			return TRUE
	return FALSE

/obj/item/anodevice/Process()
	SStgui.update_uis(src)
	if(activated)
		if(inserted_battery && inserted_battery.battery_effect && (inserted_battery.stored_charge > 0) )
			//make sure the effect is active
			if(!inserted_battery.battery_effect.activated)
				inserted_battery.battery_effect.ToggleActivate(1)

			//update the effect loc
			var/turf/T = get_turf(src)
			if(T != archived_loc)
				archived_loc = T
				inserted_battery.battery_effect.UpdateMove()

			//if someone is holding the device, do the effect on them
			var/mob/holder
			if(ismob(src.loc))
				holder = src.loc

			//handle charge
			if(world.time - last_activation > interval)
				if(inserted_battery.battery_effect.effect == EFFECT_TOUCH)
					if(interval > 0)
						//apply the touch effect to the holder
						if(holder)
							to_chat(holder, "The [icon2html(src, holder)] [src] held by [holder] shudders in your grasp.")
						else
							src.loc.visible_message("The [icon2html(src, viewers(src.loc))] [src] shudders.")
						inserted_battery.battery_effect.DoEffectTouch(holder)

						//consume power
						inserted_battery.use_power(energy_consumed_on_touch)
					else
						//consume power equal to time passed
						inserted_battery.use_power(world.time - last_process)

				else if(inserted_battery.battery_effect.effect == EFFECT_PULSE)
					inserted_battery.battery_effect.chargelevel = inserted_battery.battery_effect.chargelevelmax

					//consume power relative to the time the artifact takes to charge and the effect range
					inserted_battery.use_power(inserted_battery.battery_effect.effectrange * inserted_battery.battery_effect.effectrange * inserted_battery.battery_effect.chargelevelmax)

				else
					//consume power equal to time passed
					inserted_battery.use_power(world.time - last_process)

				last_activation = world.time

			//process the effect
			inserted_battery.battery_effect.process()

			//work out if we need to shutdown
			if(inserted_battery.stored_charge <= 0)
				src.loc.visible_message(SPAN_NOTICE("[icon2html(src, viewers(src.loc))] [src] buzzes."), SPAN_NOTICE("[icon2html(src, src.loc)] You hear something buzz."))
				shutdown_emission()
			else if(world.time > time_end)
				src.loc.visible_message(SPAN_NOTICE("[icon2html(src, viewers(src.loc))] [src] chimes."), SPAN_NOTICE("[icon2html(src, src.loc)] You hear something chime."))
				shutdown_emission()
		else
			src.visible_message(SPAN_NOTICE("[icon2html(src, viewers(get_turf(src)))] [src] buzzes."), SPAN_NOTICE("[icon2html(src, src)] You hear something buzz."))
			shutdown_emission()
		last_process = world.time

/obj/item/anodevice/proc/shutdown_emission()
	if(activated)
		activated = 0
		if(inserted_battery.battery_effect.activated)
			inserted_battery.battery_effect.ToggleActivate(1)
		if(inserted_battery.stored_charge <= 0)
			inserted_battery.battery_effect = null

/obj/item/anodevice/proc/UpdateSprite()
	if(!inserted_battery)
		icon_state = "anodev"
		return
	var/p = (inserted_battery.stored_charge/inserted_battery.capacity)*100
	p = min(p, 100)
	icon_state = "anodev[round(p,25)]"

/obj/item/anodevice/Destroy()
	STOP_PROCESSING(SSobj, src)
	..()

/obj/item/anodevice/attack(mob/living/M as mob, mob/living/user as mob, def_zone)
	if (!istype(M))
		return

	if(activated && inserted_battery.battery_effect.effect == EFFECT_TOUCH && !isnull(inserted_battery))
		inserted_battery.battery_effect.DoEffectTouch(M)
		inserted_battery.use_power(energy_consumed_on_touch)
		user.visible_message(
			SPAN_NOTICE("[user] taps [M] with [src], and it shudders on contact."),
			SPAN_NOTICE("You tap [M] with [src], and it shudders on contact."),
			exclude_mobs = M == user ? null : list(M)
		)
		if(M != user)
			M.show_message(SPAN_NOTICE("[user] taps you with [src], and it shudders on contact."), VISIBLE_MESSAGE)
	else
		user.visible_message(
			SPAN_NOTICE("[user] taps [M] with [src], but nothing happens."),
			SPAN_NOTICE("You tap [M] with [src], but nothing happens."),
			exclude_mobs = M == user ? null : list(M)
		)
		if(M != user)
			M.show_message(SPAN_NOTICE("[user] taps you with [src], but nothing happens."), VISIBLE_MESSAGE)

	if(inserted_battery.battery_effect)
		admin_attack_log(user, M, "Tapped their victim with \a [src] (EFFECT: [inserted_battery.battery_effect.name])", "Was tapped by \a [src] (EFFECT: [inserted_battery.battery_effect.name])", "used \a [src] (EFFECT: [inserted_battery.battery_effect.name]) to tap")
