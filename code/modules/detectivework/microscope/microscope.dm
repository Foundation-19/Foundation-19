//microscope code itself
/obj/machinery/microscope
	name = "high powered electron microscope"
	desc = "A highly advanced microscope capable of zooming up to 3000x."
	icon = 'icons/obj/forensics.dmi'
	icon_state = "microscope"
	anchored = TRUE
	density = TRUE

	var/obj/item/sample = null
	var/report_num = 0

/obj/machinery/microscope/Destroy()
	if(sample)
		sample.dropInto(loc)
	..()

/obj/machinery/microscope/attackby(obj/item/W, mob/user)

	if(sample)
		to_chat(user, SPAN_WARNING("There is already a slide in the microscope."))
		return

	if(istype(W))
		if(istype(W, /obj/item/evidencebag))
			var/obj/item/evidencebag/B = W
			if(B.stored_item)
				to_chat(user, SPAN_NOTICE("You insert \the [B.stored_item] from \the [B] into the microscope."))
				sample = B.stored_item
				sample.forceMove(src) // the bag's Exited() empties it~
				return
		if(!user.unEquip(W, src))
			return
		to_chat(user, SPAN_NOTICE("You insert \the [W] into the microscope."))
		sample = W
		update_icon()

/obj/machinery/microscope/physical_attack_hand(mob/user)
	. = TRUE
	if(!sample)
		to_chat(user, SPAN_WARNING("The microscope has no sample to examine."))
		return

	to_chat(user, SPAN_NOTICE("The microscope whirrs as you examine \the [sample]."))

	if(!user.do_skilled(25, SKILL_FORENSICS, src) || !sample)
		to_chat(user, SPAN_NOTICE("You stop examining \the [sample]."))
		return

	if(!user.skill_check(SKILL_FORENSICS, SKILL_TRAINED))
		to_chat(user, SPAN_WARNING("You can't figure out what it means..."))
		return

	to_chat(user, SPAN_NOTICE("Printing findings now..."))
	var/obj/item/paper/report = new(get_turf(src))
	report.stamped = list(/obj/item/stamp)
	report.set_overlays(list("paper_stamped"))
	report_num++

	var/list/evidence = list()
	var/scaned_object = sample.name
	if(istype(sample, /obj/item/forensics/slide))
		var/obj/item/forensics/slide/slide = sample
		if(slide.has_swab)
			var/obj/item/forensics/swab/slide_swab = slide.has_swab
			scaned_object = slide_swab.name
			evidence["gunshot_residue"] = slide_swab.gunshot_residue_sample ? slide_swab.gunshot_residue_sample.Copy() : list()
		else if(slide.has_sample)
			var/obj/item/sample/fibers/slide_fibers = slide.has_sample
			scaned_object = slide_fibers.object
			evidence["fibers"] = slide_fibers.evidence ? slide_fibers.evidence.Copy() : list()
		else if(slide.reagents && slide.reagents.total_volume)
			evidence["biological"] = slide.reagents.get_reagent_amount(/datum/reagent/blood)
	else if(istype(sample, /obj/item/forensics/swab))
		var/obj/item/forensics/swab/swab = sample
		evidence["gunshot_residue"] = swab.gunshot_residue_sample.Copy()
	else if(istype(sample, /obj/item/sample/fibers))
		var/obj/item/sample/fibers/fibers = sample
		scaned_object = fibers.object
		evidence["fibers"] = fibers.evidence.Copy()
	else if(istype(sample, /obj/item/sample/print))
		var/obj/item/sample/print/card = sample
		scaned_object = card.object ? card.object : card.name
		evidence["prints"] = card.evidence.Copy()
	else
		if(sample.fingerprints)
			evidence["prints"] = sample.fingerprints.Copy()
		if(sample.suit_fibers)
			evidence["fibers"] = sample.suit_fibers.Copy()
		if(sample.gunshot_residue)
			evidence["gunshot_residue"] = sample.gunshot_residue.Copy()

	report.SetName("Forensic report #[++report_num]: [sample.name]")
	report.info = "<b>Scanned item:</b><br>[scaned_object]<br><br>"
	if("gunshot_residue" in evidence)
		report.info += "<b>Gunpowder residue analysis report #[report_num]</b>: [scaned_object]<br>"
		if(evidence["gunshot_residue"])
			report.info += "Residue from a [evidence["gunshot_residue"]] bullet detected."
		else
			report.info += "No gunpowder residue found."
	if("fibers" in evidence)
		if(LAZYLEN(evidence["fibers"]))
			report.info += "Molecular analysis on provided sample has determined the presence of unique fiber strings.<br><br>"
			for(var/fiber in evidence["fibers"])
				report.info += "<span class='notice'>Most likely match for fibers: [fiber]</span><br><br>"
		else
			report.info += "No fibers found."
	if("biological" in evidence)
		report.info += "<b>Biological sample analysis report</b>: [scaned_object]<br>"
		if(evidence["biological"] > 0)
			report.info += "Biological fluid detected on the slide.<br>"
		else
			report.info += "No biological sample found.<br>"
	if("prints" in evidence)
		report.info += "<b>Fingerprint analysis report</b>: [scaned_object]<br>"
		if(LAZYLEN(evidence["prints"]))
			report.info += "Surface analysis has determined unique fingerprint strings:<br><br>"
			for(var/prints in evidence["prints"])
				report.info += SPAN_NOTICE("Fingerprint string: ")
				if(!is_complete_print(evidence["prints"][prints]))
					report.info += "INCOMPLETE PRINT"
				else
					report.info += "[prints]"
				report.info += "<br>"
		else
			report.info += "No information available."

	if(report)
		report.update_icon()
		if(report.info)
			to_chat(user, report.info)
	return

/obj/machinery/microscope/proc/remove_sample(mob/living/remover)
	if(!istype(remover) || remover.incapacitated() || !Adjacent(remover))
		return
	if(!sample)
		to_chat(remover, SPAN_WARNING("\The [src] does not have a sample in it."))
		return
	to_chat(remover, SPAN_NOTICE("You remove \the [sample] from \the [src]."))
	remover.put_in_hands(sample)
	sample = null
	update_icon()

/obj/machinery/microscope/get_click_hints(mob/user)
	. = ..()
	if(sample)
		LAZYSET(., SCREENTIP_CONTEXT_ALT_LMB, "Remove the sample")

/obj/machinery/microscope/AltClick()
	remove_sample(usr)

/obj/machinery/microscope/MouseDrop(atom/other)
	if(usr == other)
		remove_sample(usr)
	else
		return ..()

/obj/machinery/microscope/on_update_icon()
	icon_state = "microscope"
	if(stat & NOPOWER)
		icon_state += "_unpowered"
	if(sample)
		icon_state += "_slide"

/obj/item/forensics/slide
	name = "microscope slide"
	desc = "A pair of thin glass panes used in the examination of samples beneath a microscope."
	icon_state = "slide"
	var/obj/item/forensics/swab/has_swab
	var/obj/item/sample/fibers/has_sample

/obj/item/forensics/slide/Initialize(mapload, ...)
	. = ..()
	create_reagents(5)

/obj/item/forensics/slide/examine(mob/user, distance)
	. = ..()
	if(distance > 1)
		return
	if(has_swab)
		to_chat(user, SPAN_NOTICE("It holds a used swab."))
	else if(has_sample)
		to_chat(user, SPAN_NOTICE("It holds a fiber sample."))
	else if(reagents && reagents.total_volume)
		to_chat(user, SPAN_NOTICE("It holds a fluid sample."))
	else
		to_chat(user, SPAN_NOTICE("It is empty. Use in hand to empty samples."))

/obj/item/forensics/slide/attackby(obj/item/attacking_item, mob/user)
	if(has_swab || has_sample || (reagents && reagents.total_volume))
		to_chat(user, SPAN_WARNING("There is already a sample in the slide."))
		return
	if(istype(attacking_item, /obj/item/forensics/swab))
		has_swab = attacking_item
		user.unEquip(attacking_item)
		attacking_item.forceMove(src)
	else if(istype(attacking_item, /obj/item/sample/fibers))
		has_sample = attacking_item
		user.unEquip(attacking_item)
		attacking_item.forceMove(src)
	else if(istype(attacking_item, /obj/item/reagent_containers))
		var/obj/item/reagent_containers/container = attacking_item
		if(!container.reagents || !container.reagents.has_reagent(/datum/reagent/blood))
			to_chat(user, SPAN_WARNING("You don't think this will fit."))
			return
		container.reagents.trans_type_to(reagents, /datum/reagent/blood, 5)
		if(!reagents.total_volume)
			return
	else
		to_chat(user, SPAN_WARNING("You don't think this will fit."))
		return
	to_chat(user, SPAN_NOTICE("You insert the sample into the slide."))
	update_icon()

/obj/item/forensics/slide/attack_self(mob/user)
	if(has_swab || has_sample)
		to_chat(user, SPAN_NOTICE("You remove the sample from \the [src]."))
		if(has_swab)
			user.put_in_hands(has_swab)
			has_swab = null
		if(has_sample)
			user.put_in_hands(has_sample)
			has_sample = null
		update_icon()
		return
	if(reagents && reagents.total_volume)
		to_chat(user, SPAN_NOTICE("You clean the fluid sample off \the [src]."))
		reagents.clear_reagents()
		update_icon()

/obj/item/forensics/slide/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(istype(target, /obj/item/reagent_containers) && reagents && reagents.total_volume)
		var/obj/item/reagent_containers/container = target
		if(!container.reagents)
			return
		reagents.trans_to_holder(container.reagents, 5)
		to_chat(user, SPAN_NOTICE("You transfer the sample from \the [src] into \the [container]."))
		update_icon()

/obj/item/forensics/slide/on_update_icon()
	if(!has_swab && !has_sample && !(reagents && reagents.total_volume))
		icon_state = "slide"
	else if(has_swab)
		icon_state = "slideswab"
	else if(has_sample)
		icon_state = "slidefiber"
	else
		icon_state = "slideblood"
