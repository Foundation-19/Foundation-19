/obj/item/paper_bin
	name = "paper bin"
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper_bin1"
	item_state = "sheet-metal"
	randpixel = 0
	throwforce = 1
	w_class = ITEM_SIZE_NORMAL
	throw_speed = 3
	throw_range = 7
	layer = BELOW_OBJ_LAYER
	var/amount = 30					//How much paper is in the bin.
	var/list/papers = new/list()	//List of papers put in the bin for reference.
	///The pen stored in the bin, if any. Drawn as an overlay on top of it.
	var/obj/item/pen/bin_pen

/obj/item/paper_bin/Initialize(mapload)
	. = ..()
	if(mapload)
		var/obj/item/pen/pen = locate(/obj/item/pen) in loc //map making compatibility
		if(pen)
			pen.forceMove(src)
			bin_pen = pen
	update_icon()

/obj/item/paper_bin/Destroy()
	QDEL_NULL(bin_pen)
	return ..()

/obj/item/paper_bin/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	if(gone == bin_pen)
		bin_pen = null
		update_icon()

/obj/item/paper_bin/MouseDrop(mob/user as mob)
	if((user == usr && (!( usr.restrained() ) && (!( usr.stat ) && (list_find(usr.contents, src) || in_range(src, usr))))))
		if(!istype(usr, /mob/living/carbon/slime) && !istype(usr, /mob/living/simple_animal))
			if( !usr.get_active_hand() )		//if active hand is empty
				var/mob/living/carbon/human/H = user
				var/obj/item/organ/external/temp = H.organs_by_name[BP_R_HAND]

				if (H.hand)
					temp = H.organs_by_name[BP_L_HAND]
				if(temp && !temp.is_usable())
					to_chat(user, SPAN_NOTICE("You try to move your [temp.name], but cannot!"))
					return

				to_chat(user, SPAN_NOTICE("You pick up \the [src]."))
				user.put_in_hands(src)

	return

/obj/item/paper_bin/attack_hand(mob/user as mob)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/organ/external/temp = H.organs_by_name[BP_R_HAND]
		if (H.hand)
			temp = H.organs_by_name[BP_L_HAND]
		if(temp && !temp.is_usable())
			to_chat(user, SPAN_NOTICE("You try to move your [temp.name], but cannot!"))
			return
	if(bin_pen) //The pen sits on top, so it comes out before any paper.
		var/obj/item/pen/pen = bin_pen
		pen.add_fingerprint(user)
		pen.forceMove(user.loc) //Exited() clears bin_pen and updates the icon
		user.put_in_hands(pen)
		to_chat(user, SPAN_NOTICE("You take \the [pen] out of \the [src]."))
		add_fingerprint(user)
		return
	var/response = ""
	if(!papers.len > 0)
		response = alert(user, "Do you take regular paper, or Carbon copy paper?", "Paper type request", "Regular", "Carbon-Copy", "Cancel")
		if (response != "Regular" && response != "Carbon-Copy")
			add_fingerprint(user)
			return
	if(amount >= 1)
		amount--
		if(!amount)
			update_icon()

		var/obj/item/paper/P
		if(papers.len > 0)	//If there's any custom paper on the stack, use that instead of creating a new paper.
			P = papers[papers.len]
			papers.Remove(P)
		else
			if(response == "Regular")
				P = new /obj/item/paper
			else if (response == "Carbon-Copy")
				P = new /obj/item/paper/carbon
		user.put_in_hands(P)
		to_chat(user, SPAN_NOTICE("You take \the [P] out of \the [src]."))
	else
		to_chat(user, SPAN_NOTICE("[src] is empty!"))

	add_fingerprint(user)
	return


/obj/item/paper_bin/attackby(obj/item/i as obj, mob/user as mob)
	if(istype(i, /obj/item/paper))
		if(!user.unEquip(i, src))
			return
		to_chat(user, SPAN_NOTICE("You put \the [i] in \the [src]."))
		papers.Add(i)
		update_icon()
		amount++
	else if(istype(i, /obj/item/pen) && !bin_pen)
		if(!user.unEquip(i, src))
			return
		to_chat(user, SPAN_NOTICE("You put \the [i] in \the [src]."))
		bin_pen = i
		update_icon()
	else if(istype(i, /obj/item/paper_bundle))
		to_chat(user, SPAN_NOTICE("You loosen \the [i] and add its papers into \the [src]."))
		var/was_there_a_photo = 0
		for(var/obj/item/bundleitem in i) //loop through items in bundle
			if(istype(bundleitem, /obj/item/paper)) //if item is paper, add into the bin
				papers.Add(bundleitem)
				update_icon()
				amount++
			else if(istype(bundleitem, /obj/item/photo)) //if item is photo, drop it on the ground
				was_there_a_photo = 1
				bundleitem.dropInto(user.loc)
				bundleitem.reset_plane_and_layer()
		qdel(i)
		if(was_there_a_photo)
			to_chat(user, SPAN_NOTICE("The photo cannot go into \the [src]."))


/obj/item/paper_bin/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		if(amount)
			to_chat(user, SPAN_NOTICE("There " + (bin_pen ? "is \a [bin_pen] and " + (amount > 1 ? "there are [amount] papers" : "there is one paper") : (amount > 1 ? "are [amount] papers" : "is one paper")) + " in the bin."))
		else
			to_chat(user, SPAN_NOTICE("There are no papers in the bin."))


/obj/item/paper_bin/on_update_icon()
	cut_overlays()
	if(amount < 1)
		icon_state = "paper_bin0"
	else
		icon_state = "paper_bin1"
	if(bin_pen)
		add_overlay(mutable_appearance(bin_pen.icon, bin_pen.icon_state))

/*
 * Ticket machine
 */

GLOBAL_LIST_EMPTY(ticket_machines)

/obj/machinery/ticket_machine
	name = "ticket machine"
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper_bin2"
	desc = "A marvel of bureaucratic engineering encased in an efficient plastic shell. It can be refilled with a hand labeler refill roll and linked to buttons with a multitool."
	density = FALSE
	maptext_height = 26
	maptext_width = 32
	maptext_x = 7
	maptext_y = 10
	layer = ABOVE_OBJ_LAYER
	var/ticket_number = 0
	var/current_number = 0
	var/max_number = 100
	var/cooldown = 5 SECONDS
	var/ready = TRUE
	id_tag = "ticket_machine_default"

/obj/machinery/ticket_machine/Initialize(mapload)
	. = ..()
	GLOB.ticket_machines += src
	update_icon()

/obj/machinery/ticket_machine/Destroy()
	GLOB.ticket_machines -= src
	return ..()

/obj/machinery/ticket_machine/on_update_icon()
	if(ticket_number <= 49)
		icon_state = "paper_bin2"
	else if(ticket_number <= 99)
		icon_state = "paper_bin1"
	else
		icon_state = "paper_bin0"
	handle_maptext()
	return ..()

/obj/machinery/ticket_machine/proc/handle_maptext()
	switch(current_number)
		if(0 to 9)
			maptext_x = 13
		if(10 to 99)
			maptext_x = 10
		if(100)
			maptext_x = 8
	maptext = MAPTEXT(current_number)

/obj/machinery/ticket_machine/proc/increment()
	if(current_number > ticket_number)
		return FALSE
	if(current_number < ticket_number)
		current_number++
		playsound(src, 'sounds/machines/ding.ogg', 50, FALSE)
		audible_message(SPAN_NOTICE("<b>\The [src]</b> announces, \"Now serving ticket #[current_number]!\""))
		update_icon()
		return TRUE
	return FALSE

/obj/machinery/ticket_machine/proc/reset_cooldown()
	ready = TRUE

/obj/machinery/ticket_machine/proc/dispense_ticket(mob/living/user)
	if(!ready)
		if(user)
			to_chat(user, SPAN_WARNING("You press the button, but nothing happens..."))
		return null
	if(ticket_number >= max_number)
		if(user)
			to_chat(user, SPAN_WARNING("Ticket supply depleted, please refill this unit with a hand labeller refill cartridge!"))
		return null
	playsound(src, 'sounds/machines/chime.ogg', 60, FALSE)
	ticket_number++
	if(user)
		to_chat(user, SPAN_NOTICE("You take a ticket from [src], looks like you're ticket number #[ticket_number]..."))
	var/turf/drop_loc = get_turf(src)
	var/obj/item/ticket_machine_ticket/theirticket = new /obj/item/ticket_machine_ticket(drop_loc)
	theirticket.name = "Ticket #[ticket_number]"
	theirticket.maptext = MAPTEXT(ticket_number)
	theirticket.saved_maptext = MAPTEXT(ticket_number)
	if(user)
		user.put_in_hands(theirticket)
	update_icon()
	if(emagged)
		ready = FALSE
		addtimer(CALLBACK(src, PROC_REF(reset_cooldown)), cooldown)
		theirticket.fire_act()
		if(user)
			if(!QDELETED(theirticket) && (theirticket in user.contents))
				user.drop_from_inventory(theirticket)
			user.adjust_fire_stacks(1)
			user.IgniteMob()
	return theirticket

/obj/machinery/ticket_machine/interface_interact(mob/user)
	dispense_ticket(user)
	return TRUE

/obj/machinery/ticket_machine/attack_hand(mob/user)
	if(!user)
		return interface_interact(null)
	if(stat & BROKEN)
		return
	if(user.stat || user.incapacitated())
		return
	if(!Adjacent(user) && !user.contains(src))
		return
	return interface_interact(user)

/obj/machinery/ticket_machine/emag_act(remaining_charges, mob/user, emag_source)
	if(emagged)
		return EMAG_NO_ACT
	if(user)
		to_chat(user, SPAN_WARNING("You overload [src]'s bureaucratic logic circuitry to its MAXIMUM setting."))
	ticket_number = rand(0, max_number)
	current_number = ticket_number
	emagged = TRUE
	update_icon()
	return TRUE

/obj/machinery/ticket_machine/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/device/multitool))
		var/obj/item/device/multitool/M = I
		M.set_buffer(src)
		if(user)
			to_chat(user, SPAN_NOTICE("You store linkage information in [I]'s buffer."))
		return TRUE
	if(istype(I, /obj/item/hand_labeler_refill))
		if(ticket_number < max_number && user)
			var/confirm = tgui_alert(user, "[src] still has [max_number - ticket_number] ticket[max_number - ticket_number == 1 ? null : "s"] left, are you sure you want to refill it?", "Tactical Refill", list("Refill", "Cancel"))
			if(confirm != "Refill")
				return TRUE
		if(user)
			to_chat(user, SPAN_NOTICE("You start to refill [src]'s ticket holder."))
		if(do_after(user, 3 SECONDS, src, bonus_percentage = 25))
			if(user)
				to_chat(user, SPAN_NOTICE("You insert [I] into [src] as it whirs nondescriptly."))
			qdel(I)
			ticket_number = 0
			current_number = 0
			update_icon()
		return TRUE
	return ..()

/obj/item/ticket_machine_ticket
	name = "Ticket"
	desc = "A ticket which shows your place in the Head of Personnel's line. Made from Nanotrasen patented NanoPaper(R). Though solid, its form seems to shimmer slightly. Feels (and burns) just like the real thing."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	maptext_x = 7
	maptext_y = 10
	w_class = ITEM_SIZE_TINY
	var/saved_maptext = null

/obj/item/ticket_machine_ticket/attack_hand(mob/user)
	if(user)
		. = ..()
	maptext = saved_maptext

/obj/item/ticket_machine_ticket/attackby(obj/item/P, mob/user)
	if(burn_paper_product_attackby_check(P, user))
		return TRUE
	return ..()

/obj/item/ticket_machine_ticket/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	var/turf/ash_loc = get_turf(src)
	if(ash_loc)
		new /obj/effect/decal/cleanable/ash(ash_loc)
	qdel(src)

/obj/item/device/ticket_writer
	name = "security ticket writer"
	desc = "A device used to issue citations from the security department."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	var/use_cooldown = 0

/obj/item/device/ticket_writer/attack_self(mob/living/user)
	if(world.time < use_cooldown)
		to_chat(user, SPAN_WARNING("\The [src] is still printing."))
		return
	if(!ishuman(user))
		to_chat(user, SPAN_WARNING("Only human crew can operate \the [src]."))
		return
	var/mob/living/carbon/human/H = user
	var/obj/item/card/id/I = H.GetIdCard()
	if(!I || !(ACCESS_SECURITY in I.access))
		to_chat(H, SPAN_ALERT("Insufficient access."))
		return
	var/ticket_target = tgui_input_text(H, "Ticket recipient:", "Ticket Writer")
	ticket_target = copytext(sanitize(ticket_target), 1, MAX_NAME_LEN)
	if(!ticket_target)
		return
	var/ticket_reason = tgui_input_text(H, "Ticket reason:", "Ticket Writer")
	ticket_reason = copytext(sanitize(ticket_reason), 1, MAX_MESSAGE_LEN)
	if(!ticket_reason || !H.is_holding(src))
		return
	use_cooldown = world.time + 2 SECONDS
	playsound(src, 'sounds/machines/quiet_beep.ogg', 50, TRUE)
	var/issuer = I.registered_name ? I.registered_name : H.real_name
	var/issuer_job = I.assignment ? I.assignment : (I.rank ? I.rank : "Security")
	var/obj/item/paper/citation = new /obj/item/paper(get_turf(H))
	citation.SetName("Security Citation - [ticket_target]")
	citation.info = "<center><b><font size=\"4\">SECURITY CITATION</font></b></center><br><br><b>Issued by:</b> [issuer] ([issuer_job])<br><b>Recipient:</b> [ticket_target]<br><b>Reason:</b> [ticket_reason]<br><br><i>Report to Security to resolve this citation.</i>"
	citation.updateinfolinks()
	citation.update_icon()
	H.put_in_hands(citation)
	H.visible_message(SPAN_NOTICE("\The [H] writes a citation for [ticket_target] with \the [src]."), SPAN_NOTICE("You write a citation for [ticket_target]."))
