/obj/item/organ/internal/augment/active/polytool
	name = "Polytool embedded module"
	action_button_name = "Deploy Tool"
	icon_state = "multitool"
	allowed_organs = list(BP_AUGMENT_R_HAND, BP_AUGMENT_L_HAND)
	var/list/items = list()
	var/list/paths = list() //We may lose them
	augment_flags = AUGMENTATION_MECHANIC

/obj/item/organ/internal/augment/active/polytool/Initialize()
	. = ..()
	for(var/path in paths)
		var/obj/item/I = new path (src)
		I.canremove = FALSE
		items += I

/obj/item/organ/internal/augment/active/polytool/Destroy()
	for(var/obj/item/I in items)
		if(I.loc != src) // still deployed; let it be put down instead of deleting it out of the hand
			UnregisterSignal(I, COMSIG_DROPPED_ITEM)
			I.canremove = 1
			items -= I
	QDEL_NULL_LIST(items)
	. = ..()

// removed() calls this while the owner is still set
/obj/item/organ/internal/augment/active/polytool/onRemove()
	for(var/obj/item/I in items)
		if(owner && I.loc == owner)
			owner.drop_from_inventory(I, src)
	..()

/obj/item/organ/internal/augment/active/polytool/proc/holding_dropped(obj/item/I)

	UnregisterSignal(I, COMSIG_DROPPED_ITEM)

	if(I.loc != src) //something went wrong and is no longer attached/ it broke
		I.canremove = 1
		items -= I

/obj/item/organ/internal/augment/active/polytool/activate()
	if(!can_activate())
		return
	var/slot = null

	if(limb.organ_tag in list(BP_L_ARM, BP_L_HAND))
		slot = slot_l_hand
	else if(limb.organ_tag in list(BP_R_ARM, BP_R_HAND))
		slot = slot_r_hand

	var/obj/I = slot == slot_l_hand ? owner.l_hand : owner.r_hand

	if(I)
		if(is_type_in_list(I,paths) && !(I.type in items)) //We don't want several of same but you can replace parts whenever
			if(!owner.drop_from_inventory(I, src))
				to_chat(owner, "\the [I] fails to retract.")
				return
			items |= I
			owner.visible_message(
				SPAN_WARNING("[owner] retracts \his [I] into [limb]."),
				SPAN_NOTICE("You retract your [I] into [limb].")
			)
		else
			to_chat(owner, SPAN_WARNING("You must drop [I] before tool can be extend."))
	else
		var/obj/item = input(owner, "Select item for deploy") as null|anything in src
		if(!item || !(src in owner.internal_organs))
			return
		if(owner.equip_to_slot_if_possible(item, slot))
			//Keep track of it, make sure it returns
			RegisterSignal(item, COMSIG_DROPPED_ITEM, TYPE_PROC_REF(/obj/item/organ/internal/augment/active/simple, holding_dropped))
			owner.visible_message(
				SPAN_WARNING("[owner] extends \his [item.name] from [limb]."),
				SPAN_NOTICE("You extend your [item.name] from [limb].")
			)
