/*
 *	Contains:
 *		Gun case selections (pick one sidearm, get its case)
 *		Gun cases
 */

// -----------------------------
//      Gun case selections
// -----------------------------
/obj/item/selection/gun_case
	name = "gun case"
	abstract_type = /obj/item/selection/gun_case
	icon = 'icons/obj/gun_case.dmi'
	icon_state = "gun_case"
	item_state = "sec-case"
	w_class = ITEM_SIZE_NORMAL

/obj/item/selection/gun_case/security
	name = "security gun case"
	desc = "A case for storing a Security Department sidearm safely. The issue form inside lets you pick one."
	selection_options = list(
		"MK9 pistol (9mm)" = /obj/item/storage/gun_case/mk9,
		"MK45 Tactical pistol (.45)" = /obj/item/storage/gun_case/usp45
	)

/obj/item/selection/gun_case/investigation
	name = "investigation gun case"
	desc = "A case for storing an investigator's sidearm safely. The issue form inside lets you pick one."
	selection_options = list(
		"MK9 pistol (9mm)" = /obj/item/storage/gun_case/mk9,
		"Rhino revolver (.357)" = /obj/item/storage/gun_case/rhino
	)

// -----------------------------
//          Gun cases
// -----------------------------
/obj/item/storage/gun_case
	name = "gun case"
	abstract_type = /obj/item/storage/gun_case
	icon = 'icons/obj/gun_case.dmi'
	icon_state = "gun_case"
	item_state = "sec-case"
	w_class = ITEM_SIZE_NORMAL
	max_w_class = ITEM_SIZE_NORMAL
	storage_slots = 5
	use_sound = 'sounds/effects/storage/briefcase.ogg'

/obj/item/storage/gun_case/mk9
	name = "MK9 pistol case"
	desc = "A case for storing an MK9 Foundation pistol, its spare magazines and a box of ammunition."
	can_hold = list(
		/obj/item/gun/projectile/scp/pistol/mk9,
		/obj/item/ammo_magazine/scp/mk9,
		/obj/item/ammo_magazine/box/a9mm
	)
	startswith = list(
		/obj/item/gun/projectile/scp/pistol/mk9 = 1,
		/obj/item/ammo_magazine/scp/mk9 = 3,
		/obj/item/ammo_magazine/box/a9mm = 1
	)

/obj/item/storage/gun_case/usp45
	name = "MK45 Tactical pistol case"
	desc = "A case for storing an MK45 Tactical pistol, its spare magazines and a box of ammunition."
	can_hold = list(
		/obj/item/gun/projectile/scp/pistol/usp45tac,
		/obj/item/ammo_magazine/scp/usp45,
		/obj/item/ammo_magazine/box/acp45
	)
	startswith = list(
		/obj/item/gun/projectile/scp/pistol/usp45tac = 1,
		/obj/item/ammo_magazine/scp/usp45 = 3,
		/obj/item/ammo_magazine/box/acp45 = 1
	)

/obj/item/storage/gun_case/rhino
	name = "Rhino revolver case"
	desc = "A case for storing a Rhino revolver and a box of ammunition."
	storage_slots = 2
	can_hold = list(
		/obj/item/gun/projectile/scp/revolver/rhino,
		/obj/item/ammo_magazine/box/a357
	)
	startswith = list(
		/obj/item/gun/projectile/scp/revolver/rhino = 1,
		/obj/item/ammo_magazine/box/a357 = 1
	)
