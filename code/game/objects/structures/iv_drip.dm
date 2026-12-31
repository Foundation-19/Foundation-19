/obj/structure/iv_drip
	name = "\improper IV drip"
	icon = 'icons/obj/iv_drip.dmi'
	anchored = FALSE
	density = FALSE
	/// What the line is plugged into; null while nobody is hooked up.
	var/obj/item/iv_catheter/catheter
	var/mode = 1 // 1 is injecting, 0 is taking blood.
	var/obj/item/reagent_containers/beaker
	var/list/transfer_amounts = list(REM, 1, 2)
	var/transfer_amount = 1

/obj/structure/iv_drip/verb/set_amount_per_transfer_from_this()
	set name = "Set IV transfer amount"
	set category = "Object"
	set src in range(1)
	if(!CanPhysicallyInteract(usr))
		to_chat(usr, SPAN_NOTICE("You're in no condition to do that!'"))
		return
	var/N = input("Amount per transfer from this:","[src]") as null|anything in transfer_amounts
	if(!CanPhysicallyInteract(usr)) // because input takes time and the situation can change
		to_chat(usr, SPAN_NOTICE("You're in no condition to do that!'"))
		return
	if(N)
		transfer_amount = N

/obj/structure/iv_drip/on_update_icon()
	if(catheter)
		icon_state = "hooked"
	else
		icon_state = ""

	cut_overlays()

	if(beaker)
		var/datum/reagents/reagents = beaker.reagents
		var/percent = round((reagents.total_volume / beaker.volume) * 100)
		if(reagents.total_volume)
			var/image/filling = image('icons/obj/iv_drip.dmi', src, "reagent")

			switch(percent)
				if(0 to 9)		filling.icon_state = "reagent0"
				if(10 to 24) 	filling.icon_state = "reagent10"
				if(25 to 49)	filling.icon_state = "reagent25"
				if(50 to 74)	filling.icon_state = "reagent50"
				if(75 to 79)	filling.icon_state = "reagent75"
				if(80 to 90)	filling.icon_state = "reagent80"
				if(91 to INFINITY)	filling.icon_state = "reagent100"
			// adds the color to the dark sprite; plain multiplying would leave it almost black
			var/list/fluid_color = rgb2num(reagents.get_color())
			filling.color = list(1,0,0, 0,1,0, 0,0,1, fluid_color[1] / 255, fluid_color[2] / 255, fluid_color[3] / 255)
			add_overlay(filling)

		if(catheter)
			var/image/light = image('icons/obj/iv_drip.dmi', "light_full")
			if(percent < 15)
				light.icon_state = "light_low"
			else if(percent < 60)
				light.icon_state = "light_mid"
			add_overlay(light)

/obj/structure/iv_drip/MouseDrop(over_object, src_location, over_location)
	if(!CanMouseDrop(over_object))
		return
	if(catheter)
		drip_detach()
	else if(ishuman(over_object))
		hook_up_iv(over_object, usr)

/obj/structure/iv_drip/attackby(obj/item/attacking_item, mob/user)
	var/obj/item/reagent_containers/ivbag/new_bag = attacking_item
	if(!istype(new_bag))
		return ..()

	if(beaker)
		to_chat(user, "There is already a reagent container loaded!")
		return
	if(!can_hang_iv_bag(new_bag, user) || !user.unEquip(new_bag, src))
		return

	beaker = new_bag
	to_chat(user, "You attach \the [new_bag] to \the [src].")
	take_over_iv_line(new_bag)
	queue_icon_update()

/obj/structure/iv_drip/Destroy()
	STOP_PROCESSING(SSobj,src)
	catheter?.come_off_iv()
	qdel(beaker)
	beaker = null
	. = ..()

/obj/structure/iv_drip/Process()
	var/mob/living/carbon/human/patient = catheter?.get_patient()
	if(!patient)
		return PROCESS_KILL
	if(!Adjacent(patient))
		catheter.pull_iv()
		return PROCESS_KILL

	if(!beaker)
		return

	//SSObj fires twice as fast as SSMobs, so gotta slow down to not OD our victims.
	if(SSobj.times_fired % 2)
		return

	if(mode) // Give blood
		if(beaker.reagents.total_volume > 0)
			beaker.reagents.trans_to_mob(patient, transfer_amount, CHEM_BLOOD)
			queue_icon_update()
		else if(prob(5)) // same reminder as a full bag gives when taking blood
			visible_message("\The [src] pings.")
	else // Take blood
		var/amount = beaker.reagents.maximum_volume - beaker.reagents.total_volume
		amount = min(amount, 4)

		if(amount == 0) // If the beaker is full, ping
			if(prob(5)) visible_message("\The [src] pings.")
			return

		if(!patient.should_have_organ(BP_HEART))
			return

		// If the human is losing too much blood, beep.
		if(patient.get_blood_volume() < BLOOD_VOLUME_SAFE * 1.05)
			visible_message("\The [src] beeps loudly.")

		if(patient.take_blood(beaker,amount))
			queue_icon_update()

/obj/structure/iv_drip/attack_hand(mob/user as mob)
	if(catheter)
		drip_detach()
	else if(beaker)
		beaker.dropInto(loc)
		beaker = null
		queue_icon_update()
	else
		return ..()

/obj/structure/iv_drip/attack_robot(mob/user)
	if(Adjacent(user))
		attack_hand(user)

/obj/structure/iv_drip/verb/drip_detach()
	set category = "Object"
	set name = "Detach IV Drip"
	set src in range(1)

	if(!catheter)
		return

	if(!CanPhysicallyInteractWith(usr, src))
		to_chat(usr, SPAN_NOTICE("You're in no condition to do that!"))
		return

	catheter.detach_iv(usr)

/obj/structure/iv_drip/verb/toggle_mode()
	set category = "Object"
	set name = "Toggle IV Mode"
	set src in view(1)
	if(!CanPhysicallyInteract(usr))
		to_chat(usr, SPAN_NOTICE("You're in no condition to do that!'"))
		return
	mode = !mode
	to_chat(usr, "The IV drip is now [mode ? "injecting" : "taking blood"].")

/obj/structure/iv_drip/examine(mob/user, distance)
	. = ..()

	if (distance >= 2)
		return

	to_chat(user, "The IV drip is [mode ? "injecting" : "taking blood"].")
	to_chat(user, "It is set to transfer [transfer_amount]u of chemicals per cycle.")

	if(beaker)
		if(beaker.reagents && beaker.reagents.total_volume)
			to_chat(usr, SPAN_NOTICE("Attached is \a [beaker] with [beaker.reagents.total_volume] units of liquid."))
		else
			to_chat(usr, SPAN_NOTICE("Attached is an empty [beaker]."))
	else
		to_chat(usr, SPAN_NOTICE("No chemicals are attached."))

	to_chat(usr, SPAN_NOTICE("[catheter?.get_patient() || "No one"] is hooked up to it."))

/obj/structure/iv_drip/can_connect_iv(mob/living/carbon/human/target, obj/item/reagent_containers/ivbag/new_bag)
	return ..() && !catheter && Adjacent(target)

/obj/structure/iv_drip/on_iv_connected(obj/item/iv_catheter/new_catheter)
	catheter = new_catheter
	queue_icon_update()
	START_PROCESSING(SSobj, src)

/obj/structure/iv_drip/on_iv_disconnected(obj/item/iv_catheter/old_catheter)
	catheter = null
	STOP_PROCESSING(SSobj, src)
	if(!QDELETED(src))
		queue_icon_update()
