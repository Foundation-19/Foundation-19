

/obj/item/organ/internal/augment/active/polytool/engineer
	name = "\improper Engineering toolset"
	action_button_name = "Deploy Engineering Tool"
	desc = "A lightweight augmentation for the engineer on-the-go. This one comes with a series of common tools."
	paths = list(
		/obj/item/screwdriver/finger,
		/obj/item/wrench/finger,
		/obj/item/weldingtool/finger,
		/obj/item/crowbar/finger,
		/obj/item/wirecutters/finger,
		/obj/item/device/multitool/finger
	)

/obj/item/organ/internal/augment/active/polytool/engineer/left
	organ_tag = BP_AUGMENT_L_HAND
	allowed_organs = null

/obj/item/organ/internal/augment/active/polytool/engineer/right
	organ_tag = BP_AUGMENT_R_HAND
	allowed_organs = null

/obj/item/weldingtool/finger
	name = "digital welder"
	desc = "A precise, high quality welding tool."
	icon_state = "welder_finger"
	icon = 'icons/obj/augment_tools.dmi'


/obj/item/weldingtool/finger/on_update_icon()
	icon_state = welding ? "welder_finger_on" : "welder_finger"

/obj/item/wirecutters/finger
	name = "digital splicer"
	desc = "A small embedded cutter in your finger."
	icon_state = "wirecutter_finger"
	icon = 'icons/obj/augment_tools.dmi'
	build_from_parts = FALSE

/obj/item/wirecutters/finger/Initialize()
	. = ..()
	icon_state = initial(icon_state)
	item_state = initial(item_state)

/obj/item/screwdriver/finger
	name = "digital screwdriver"
	desc = "A nifty powertool at your literal fingertips."
	icon_state = "screwdriver_finger"
	icon = 'icons/obj/augment_tools.dmi'
	build_from_parts = FALSE

/obj/item/screwdriver/finger/Initialize()
	. = ..()
	icon_state = initial(icon_state)
	item_state = initial(item_state)

/obj/item/crowbar/finger
	name = "digital prybar"
	desc = "A somewhat awkward to use prybar. It doubles as bottle opener."
	icon_state = "prybar_finger"
	icon = 'icons/obj/augment_tools.dmi'

/obj/item/crowbar/finger/Initialize()
	. = ..()
	icon_state = initial(icon_state)
	item_state = initial(item_state)

/obj/item/wrench/finger
	name = "digital wrench"
	desc = "A rotating wrench. Don't get your hair caught in it."
	icon_state = "wrench_finger"
	icon = 'icons/obj/augment_tools.dmi'

/obj/item/wrench/finger/Initialize()
	. = ..()
	icon_state = initial(icon_state)
	item_state = initial(item_state)

/obj/item/device/multitool/finger
	name = "digital multitool"
	desc = "A multitool inside of a multitool. Doubletool?"
	icon_state = "multitool_finger"
	icon = 'icons/obj/augment_tools.dmi'

/obj/item/organ/internal/augment/active/simple/integrated_lighter
	name = "integrated lighter"
	desc = "A zippo-styled lighter built into a finger. A quick flick deploys it for lighting cigarettes, candles, or anything else that needs a flame."
	action_button_name = "Deploy Lighter"
	icon_state = "multitool"
	allowed_organs = list(BP_AUGMENT_R_HAND, BP_AUGMENT_L_HAND)
	holding_type = /obj/item/flame/lighter/zippo
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)

/obj/item/organ/internal/augment/active/simple/integrated_pen
	name = "retractable pen"
	desc = "A compact pen mechanism concealed in a finger, ready to deploy at a moment's notice."
	action_button_name = "Deploy Pen"
	icon_state = "multitool"
	allowed_organs = list(BP_AUGMENT_R_HAND, BP_AUGMENT_L_HAND)
	holding_type = /obj/item/pen
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)

/obj/item/organ/internal/augment/active/simple/integrated_crayon
	name = "integrated crayon"
	desc = "A retractable crayon stored in a finger. Useful for marking just about anything."
	action_button_name = "Deploy Crayon"
	icon_state = "multitool"
	allowed_organs = list(BP_AUGMENT_R_HAND, BP_AUGMENT_L_HAND)
	holding_type = /obj/item/pen/crayon
	origin_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)

/obj/item/organ/internal/augment/active/simple/integrated_drill
	name = "integrated mining drill"
	desc = "A compact mining drill mounted inside the forearm, deploying into the hand for digging through rock and other stubborn obstacles."
	action_button_name = "Deploy Drill"
	icon_state = "multitool"
	allowed_organs = list(BP_AUGMENT_R_HAND, BP_AUGMENT_L_HAND)
	holding_type = /obj/item/pickaxe/drill
	origin_tech = list(TECH_MATERIAL = 2, TECH_POWER = 3, TECH_ENGINEERING = 2)
