/obj/item/organ/internal/augment/active/polytool/surgical
	name = "surgical toolset"
	action_button_name = "Deploy Surgical Tool"
	desc = "Part of Zeng-Hu Pharmaceutical's line of biomedical augmentations, this device contains the full set of tools any surgeon would ever need."
	icon_state = "multitool_medical"
	paths = list(
		/obj/item/bonesetter,
		/obj/item/cautery,
		/obj/item/circular_saw,
		/obj/item/hemostat,
		/obj/item/retractor,
		/obj/item/scalpel,
		/obj/item/surgicaldrill
	)

/obj/item/organ/internal/augment/active/polytool/surgical/left
	organ_tag = BP_AUGMENT_L_HAND
	allowed_organs = null

/obj/item/organ/internal/augment/active/polytool/surgical/right
	organ_tag = BP_AUGMENT_R_HAND
	allowed_organs = null
