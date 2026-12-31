/obj/item/organ/internal/augment/active/timepiece
	name = "integrated timepiece"
	desc = "A small chronometer embedded beside the skull, with a subdermal display readable at a thought."
	organ_tag = BP_AUGMENT_HEAD_MINOR
	icon_state = "circuit"
	action_button_name = "Check Integrated Timepiece"
	origin_tech = list(TECH_DATA = 1, TECH_MATERIAL = 1)

/obj/item/organ/internal/augment/active/timepiece/activate()
	if(!can_activate())
		return
	to_chat(owner, SPAN_NOTICE("Your integrated timepiece reads: [worldtime2text()], [stationdate2text()]."))

/obj/item/organ/internal/augment/active/gustatorial
	name = "gustatorial centre"
	desc = "A small analyzer wired into the tongue and palate that reports the taste of whatever it samples."
	organ_tag = BP_AUGMENT_HEAD
	icon_state = "multitool"
	action_button_name = "Use Gustatorial Centre"
	augment_flags = AUGMENTATION_ORGANIC
	origin_tech = list(TECH_DATA = 2, TECH_BIO = 2)
	var/taste_sensitivity = TASTE_NORMAL

/obj/item/organ/internal/augment/active/gustatorial/activate()
	if(!can_activate())
		return
	var/obj/item/reagent_containers/container = owner.get_active_hand()
	if(istype(container))
		if(!container.is_open_container())
			to_chat(owner, SPAN_WARNING("\The [container] is closed."))
			return
		if(!container.reagents)
			to_chat(owner, SPAN_WARNING("\The [container] has nothing to sample."))
			return
		owner.visible_message(
			SPAN_NOTICE("[owner] samples \the [container]."),
			SPAN_NOTICE("You sample \the [container].")
		)
		to_chat(owner, SPAN_NOTICE("Your gustatorial centre reports that \the [container] tastes like: [container.reagents.generate_taste_message(owner, taste_sensitivity)]."))
		return
	var/list/tastes = list(
		"Hypersensitive" = TASTE_HYPERSENSITIVE,
		"Sensitive" = TASTE_SENSITIVE,
		"Normal" = TASTE_NORMAL,
		"Dull" = TASTE_DULL,
		"Numb" = TASTE_NUMB,
	)
	var/taste_choice = tgui_input_list(owner, "How well do you want to taste?", "Taste Sensitivity", tastes)
	if(taste_choice)
		taste_sensitivity = tastes[taste_choice]
		to_chat(owner, SPAN_NOTICE("Your gustatorial centre will now report tastes as if you were [lowertext(taste_choice)]."))

/obj/item/organ/internal/augment/taste_booster
	name = "taste booster"
	desc = "A small implant that fine-tunes the taste buds, letting the owner pick out more subtle flavors."
	organ_tag = BP_AUGMENT_HEAD_MINOR
	parent_organ = BP_HEAD
	icon_state = "booster"
	augment_flags = AUGMENTATION_ORGANIC
	origin_tech = list(TECH_BIO = 2)
	/// Taste sensitivity used in place of the owner's species default.
	var/new_taste = TASTE_SENSITIVE

/obj/item/organ/internal/augment/taste_booster/dull
	name = "taste duller"
	desc = "A small implant that dampens the taste buds, making strong or unpleasant flavors much easier to tolerate."
	new_taste = TASTE_DULL
