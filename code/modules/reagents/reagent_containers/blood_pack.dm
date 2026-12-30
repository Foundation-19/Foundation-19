/obj/item/storage/box/bloodpacks
	name = "blood packs box"
	desc = "This box contains blood packs."
	icon_state = "sterile"
	startswith = list(/obj/item/reagent_containers/ivbag = 7)

/obj/item/reagent_containers/ivbag
	name = "\improper IV bag"
	desc = "Flexible bag for IV injectors."
	icon = 'icons/obj/bloodpack.dmi'
	icon_state = "empty"
	w_class = ITEM_SIZE_TINY
	volume = 120
	possible_transfer_amounts = "0.2;1;2"
	amount_per_transfer_from_this = REM
	atom_flags = ATOM_FLAG_OPEN_CONTAINER

	/// What the line is plugged into; null while nobody is hooked up.
	var/obj/item/iv_catheter/catheter

/obj/item/reagent_containers/ivbag/Destroy()
	STOP_PROCESSING(SSobj,src)
	catheter?.come_off_iv()
	. = ..()

/obj/item/reagent_containers/ivbag/on_reagent_change()
	update_icon()
	if(reagents.total_volume > volume/2)
		w_class = ITEM_SIZE_SMALL
	else
		w_class = ITEM_SIZE_TINY

/obj/item/reagent_containers/ivbag/on_update_icon()
	cut_overlays()
	var/percent = round(reagents.total_volume / volume * 100)
	if(reagents.total_volume)
		var/image/filling = image('icons/obj/bloodpack.dmi', "[round(percent,25)]")
		filling.color = reagents.get_color()
		add_overlay(filling)
	add_overlay(image('icons/obj/bloodpack.dmi', "top"))
	if(catheter)
		add_overlay(image('icons/obj/bloodpack.dmi', "dongle"))

/obj/item/reagent_containers/ivbag/MouseDrop(over_object, src_location, over_location)
	if(!CanMouseDrop(over_object))
		return
	if(!ismob(loc))
		return
	if(catheter)
		catheter.detach_iv(usr)
	else if(ishuman(over_object))
		hook_up_iv(over_object, usr)

/obj/item/reagent_containers/ivbag/can_connect_iv(mob/living/carbon/human/target, obj/item/reagent_containers/ivbag/new_bag)
	return ..() && !catheter && ismob(loc)

/obj/item/reagent_containers/ivbag/on_iv_connected(obj/item/iv_catheter/new_catheter)
	catheter = new_catheter
	update_icon()
	START_PROCESSING(SSobj, src)

/obj/item/reagent_containers/ivbag/on_iv_disconnected(obj/item/iv_catheter/old_catheter)
	catheter = null
	STOP_PROCESSING(SSobj, src)
	if(!QDELETED(src))
		update_icon()

/obj/item/reagent_containers/ivbag/Process()
	var/mob/living/carbon/human/patient = catheter?.get_patient()
	if(!patient)
		return PROCESS_KILL

	var/atom/holder = ismob(loc) ? loc : src
	if(holder != patient && !holder.Adjacent(patient))
		catheter.pull_iv()
		return PROCESS_KILL

	var/mob/M = loc
	if(!istype(M) || (M.l_hand != src && M.r_hand != src)) // it only runs while someone holds it up
		return

	if(!reagents.total_volume)
		return

	reagents.trans_to_mob(patient, amount_per_transfer_from_this, CHEM_BLOOD) // on_reagent_change() redraws the bag

/obj/item/reagent_containers/ivbag/nanoblood/New()
	..()
	reagents.add_reagent(/datum/reagent/medicine/nanoblood, volume)

/obj/item/reagent_containers/ivbag/blood
	name = "blood pack"
	var/blood_type = null

/obj/item/reagent_containers/ivbag/blood/New()
	..()
	if(blood_type)
		name = "blood pack [blood_type]"
		reagents.add_reagent(/datum/reagent/blood, volume, list("donor" = null, "blood_DNA" = null, "blood_type" = blood_type, "trace_chem" = null))

/obj/item/reagent_containers/ivbag/blood/APlus
	blood_type = "A+"

/obj/item/reagent_containers/ivbag/blood/AMinus
	blood_type = "A-"

/obj/item/reagent_containers/ivbag/blood/BPlus
	blood_type = "B+"

/obj/item/reagent_containers/ivbag/blood/BMinus
	blood_type = "B-"

/obj/item/reagent_containers/ivbag/blood/OPlus
	blood_type = "O+"

/obj/item/reagent_containers/ivbag/blood/OMinus
	blood_type = "O-"
