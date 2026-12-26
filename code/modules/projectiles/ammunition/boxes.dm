/obj/item/ammo_magazine/speedloader
	name = "speed loader"
	desc = "A speed loader for revolvers."
	icon_state = "spdloader"
	caliber = CALIBER_REVOLVER
	ammo_type = /obj/item/ammo_casing/revolver
	matter = list(MATERIAL_STEEL = 1260)
	max_ammo = 6
	multiple_sprites = 1

/obj/item/ammo_magazine/speedloader/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/revolver/rubber

/obj/item/ammo_magazine/c50
	name = "speed loader (.44 magnum)"
	desc = "A speed loader for revolvers."
	icon_state = "38"
	caliber = ".44"
	ammo_type = /obj/item/ammo_casing/pistol/a50
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	max_ammo = 6
	multiple_sprites = 1

/obj/item/ammo_magazine/speedloader/small
	caliber = CALIBER_REVOLVER_SMALL
	ammo_type = /obj/item/ammo_casing/revolver/small
	matter = list(MATERIAL_STEEL = 1060)

/obj/item/ammo_magazine/speedloader/medium
	caliber = CALIBER_REVOLVER_MEDIUM
	ammo_type = /obj/item/ammo_casing/revolver/medium
	matter = list(MATERIAL_STEEL = 1440)

/obj/item/ammo_magazine/speedloader/a357
	name = "speed loader (.357 Magnum)"
	desc = "A speed loader for specific revolvers."
	icon_state = "357"
	max_ammo = 6
	caliber = CALIBER_357
	ammo_type = /obj/item/ammo_casing/revolver/a357
	matter = list(MATERIAL_STEEL = 1820)

/obj/item/ammo_magazine/speedloader/heavy
	name = "speed loader (.454 Casull)"
	desc = "A speed loader for heavy revolvers."
	icon_state = "454"
	max_ammo = 7
	caliber = CALIBER_REVOLVER_HEAVY
	ammo_type = /obj/item/ammo_casing/revolver/heavy
	matter = list(MATERIAL_STEEL = 1820)

/obj/item/ammo_magazine/speedloader/heavy/enhanced
	name = "speed loader (.454 Casull, O5 issue)"
	desc = "A speed loader for heavy revolvers. The rounds in it are black-tipped and stamped with an O5 seal."
	ammo_type = /obj/item/ammo_casing/revolver/heavy/enhanced

/obj/item/ammo_magazine/speedloader/pclip
	name = "pistol stripper clip"
	desc = "A stripper clip for pistol caliber weapons."
	icon_state = "pclip"
	caliber = CALIBER_PISTOL_MAGNUM
	ammo_type = /obj/item/ammo_casing/pistol/magnum
	matter = list(MATERIAL_STEEL = 1300)
	max_ammo = 5
	multiple_sprites = 1

/obj/item/ammo_magazine/speedloader/clip
	name = "rifle stripper clip"
	desc = "A stripper clip for rifle caliber weapons."
	icon_state = "clip"
	caliber = CALIBER_RIFLE
	ammo_type = /obj/item/ammo_casing/rifle
	matter = list(MATERIAL_STEEL = 1800)
	max_ammo = 5
	multiple_sprites = 1

/obj/item/ammo_magazine/shotholder
	name = "shotgun slug holder"
	desc = "A convenient pouch that holds 12 gauge shells."
	icon_state = "shotholder"
	caliber = CALIBER_SHOTGUN
	ammo_type = /obj/item/ammo_casing/shotgun
	matter = list(MATERIAL_STEEL = 1440)
	max_ammo = 6
	multiple_sprites = 1

/obj/item/ammo_magazine/shotholder/attack_hand(mob/user)
	if((user.a_intent == I_HURT) && (stored_ammo.len))
		var/obj/item/ammo_casing/C = stored_ammo[stored_ammo.len]
		stored_ammo-=C
		user.put_in_hands(C)
		user.visible_message("\The [user] removes \a [C] from [src].", SPAN_NOTICE("You remove \a [C] from [src]."))
		update_icon()
	else
		..()

/obj/item/ammo_magazine/shotholder/shell
	name = "shotgun shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/pellet

/obj/item/ammo_magazine/shotholder/beanbag
	name = "beanbag shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	matter = list(MATERIAL_STEEL = 720)

/obj/item/ammo_magazine/shotholder/flash
	name = "illumination shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/flash
	matter = list(MATERIAL_STEEL = 360, MATERIAL_GLASS = 360)

/obj/item/ammo_magazine/shotholder/stun
	name = "stun shell holder"
	ammo_type = /obj/item/ammo_casing/shotgun/stunshell
	matter = list(MATERIAL_STEEL = 1440, MATERIAL_GLASS = 2880)

/obj/item/ammo_magazine/shotholder/empty
	name = "shotgun ammunition holder"
	matter = list(MATERIAL_STEEL = 250)
	initial_ammo = 0

/obj/item/ammo_magazine/machine_pistol
	name = "stick magazine"
	icon_state = "uzi45"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol
	matter = list(MATERIAL_STEEL = 1200)
	caliber = CALIBER_PISTOL
	max_ammo = 16
	multiple_sprites = 1

/obj/item/ammo_magazine/machine_pistol/empty
	initial_ammo = 0

/obj/item/ammo_magazine/smg_top
	name = "top mounted magazine"
	icon_state = "9mmt"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/small
	matter = list(MATERIAL_STEEL = 1200)
	caliber = CALIBER_PISTOL_SMALL
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/smg_top/empty
	initial_ammo = 0

/obj/item/ammo_magazine/smg_top/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/pistol/small/rubber

/obj/item/ammo_magazine/smg_top/practice
	labels = list("practice")
	ammo_type = /obj/item/ammo_casing/pistol/small/practice

/obj/item/ammo_magazine/smg
	name = "box magazine"
	icon_state = "smg"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_PISTOL
	matter = list(MATERIAL_STEEL = 1500)
	ammo_type = /obj/item/ammo_casing/pistol
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/smg/empty
	initial_ammo = 0

/obj/item/ammo_magazine/pistol
	name = "pistol magazine"
	icon_state = "pistol_mag"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_PISTOL
	matter = list(MATERIAL_STEEL = 750)
	ammo_type = /obj/item/ammo_casing/pistol
	max_ammo = 10
	multiple_sprites = 1

/obj/item/ammo_magazine/pistol/empty
	initial_ammo = 0

/obj/item/ammo_magazine/pistol/rubber
	labels = list("rubber")
	ammo_type = /obj/item/ammo_casing/pistol/rubber

/obj/item/ammo_magazine/pistol/double
	name = "doublestack pistol magazine"
	icon_state = "9mmds"
	matter = list(MATERIAL_STEEL = 1050)
	max_ammo = 15

/obj/item/ammo_magazine/pistol/double/rubber
	labels = list("rubber")
	icon_state = "R9mmds"
	ammo_type = /obj/item/ammo_casing/pistol/rubber

/obj/item/ammo_magazine/pistol/double/practice
	labels = list("practice")
	icon_state = "R9mmds"
	ammo_type = /obj/item/ammo_casing/pistol/practice

/obj/item/ammo_magazine/pistol/small
	icon_state = "holdout"
	matter = list(MATERIAL_STEEL = 480)
	caliber = CALIBER_PISTOL_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/small
	max_ammo = 8

/obj/item/ammo_magazine/pistol/small/empty
	initial_ammo = 0

/obj/item/ammo_magazine/magnum
	name = "magazine"
	icon_state = "magnum"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_PISTOL_MAGNUM
	matter = list(MATERIAL_STEEL = 1680)
	ammo_type = /obj/item/ammo_casing/pistol/magnum
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/magnum/empty
	initial_ammo = 0

/obj/item/ammo_magazine/box/smallpistol
	name = "ammunition box"
	icon_state = "smallpistol"
	origin_tech = list(TECH_COMBAT = 2)
	matter = list(MATERIAL_STEEL = 1800)
	caliber = CALIBER_PISTOL_SMALL
	ammo_type = /obj/item/ammo_casing/pistol/small
	max_ammo = 30

/obj/item/ammo_magazine/box/pistol
	name = "ammunition box"
	icon_state = "smallpistol"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_PISTOL
	matter = list(MATERIAL_STEEL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol
	max_ammo = 30

/obj/item/ammo_magazine/box/pistol/empty
	initial_ammo = 0

/obj/item/ammo_magazine/pistol/throwback
	name = "pistol magazine"
	caliber = CALIBER_PISTOL_ANTIQUE
	ammo_type = /obj/item/ammo_casing/pistol/throwback

/obj/item/ammo_magazine/box/emp/pistol
	name = "ammunition box"
	desc = "A box containing loose rounds of standard EMP ammo."
	labels = list("haywire")
	ammo_type = /obj/item/ammo_casing/pistol/emp
	caliber = CALIBER_PISTOL
	max_ammo = 15

/obj/item/ammo_magazine/box/emp/smallpistol
	name = "ammunition box"
	desc = "A box containing loose rounds of small EMP ammo."
	labels = list("haywire")
	ammo_type = /obj/item/ammo_casing/pistol/small/emp
	caliber = CALIBER_PISTOL_SMALL
	max_ammo = 8

/obj/item/ammo_magazine/proto_smg
	name = "submachine gun magazine"
	icon_state = CALIBER_PISTOL_FLECHETTE
	origin_tech = list(TECH_COMBAT = 4)
	mag_type = MAGAZINE
	caliber = CALIBER_PISTOL_FLECHETTE
	matter = list(MATERIAL_STEEL = 2000)
	ammo_type = /obj/item/ammo_casing/flechette
	max_ammo = 40
	multiple_sprites = 1

/obj/item/ammo_magazine/proto_smg/hp
	name = "submachine gun magazine (HP)"
	ammo_type = /obj/item/ammo_casing/flechette/hp

/obj/item/ammo_magazine/gyrojet
	name = "microrocket magazine"
	icon_state = "gyrojet"
	mag_type = MAGAZINE
	caliber = CALIBER_GYROJET
	ammo_type = /obj/item/ammo_casing/gyrojet
	multiple_sprites = 1
	max_ammo = 4

/obj/item/ammo_magazine/gyrojet/empty
	initial_ammo = 0

/obj/item/ammo_magazine/box/machinegun
	name = "magazine box"
	icon_state = "usmc_box"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_RIFLE
	matter = list(MATERIAL_STEEL = 4500)
	ammo_type = /obj/item/ammo_casing/rifle
	max_ammo = 100
	multiple_sprites = 1

/obj/item/ammo_magazine/box/machinegun/empty
	initial_ammo = 0

/obj/item/ammo_magazine/rifle
	name = "assault rifle magazine"
	icon_state = "assault_rifle"
	mag_type = MAGAZINE
	caliber = CALIBER_RIFLE
	matter = list(MATERIAL_STEEL = 1800)
	ammo_type = /obj/item/ammo_casing/rifle
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/mil_rifle
	name = "assault rifle magazine"
	icon_state = "bullup"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_RIFLE_MILITARY
	matter = list(MATERIAL_STEEL = 1800)
	ammo_type = /obj/item/ammo_casing/rifle/military
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/mil_rifle/empty
	initial_ammo = 0

/obj/item/ammo_magazine/mil_rifle/practice
	labels = list("practice")
	ammo_type = /obj/item/ammo_casing/rifle/military/practice

/obj/item/ammo_magazine/caps
	name = "speed loader"
	desc = "A cheap plastic speed loader for some kind of revolver."
	icon_state = "T38"
	caliber = CALIBER_CAPS
	ammo_type = /obj/item/ammo_casing/cap
	matter = list(MATERIAL_STEEL = 600)
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/t12
	name = "T12 magazine"
	icon = 'icons/SCP/guns/rifles/g36c.dmi'
	icon_state = "magi"
	mag_type = MAGAZINE
	caliber = CALIBER_T12
	matter = list(MATERIAL_STEEL = 2400)
	ammo_type = /obj/item/ammo_casing/rifle/t12
	max_ammo = 50
	multiple_sprites = 1

/obj/item/ammo_magazine/fsp17
	name = "FSP-17 pistol magazine (9x19mm)"
	desc = "A compact, old magazine for the FSP-17, holds 12 9x19mm bullets."
	icon_state = "fsp17_mag"
	origin_tech = list(TECH_COMBAT = 1)
	mag_type = MAGAZINE
	caliber = CALIBER_9MM
	matter = list(MATERIAL_STEEL = 800)
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm
	max_ammo = 12
	multiple_sprites = 1

/obj/item/ammo_magazine/fsp17/empty
	initial_ammo = 0

/obj/item/ammo_magazine/fsp17/rubber
	name = "FSP-17 pistol magazine (9x19mm Rubber)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/rubber

/obj/item/ammo_magazine/fsp17/ap
	name = "FSP-17 pistol magazine (9x19mm Armor-Piercing)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/ap

/obj/item/ammo_magazine/fsp17/hp
	name = "FSP-17 pistol magazine (9x19mm Hollow-Point)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/hp

/obj/item/ammo_magazine/fsp52
	name = "FSP-52 pistol magazine (9x25mm)"
	desc = "A modern magazine for the FSP-52, holds 15 9x25mm bullets."
	icon_state = "fsp52_mag"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_9MM_NEW
	matter = list(MATERIAL_STEEL = 800)
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm
	max_ammo = 15
	multiple_sprites = 1

/obj/item/ammo_magazine/fsp52/empty
	initial_ammo = 0

/obj/item/ammo_magazine/fsp52/rubber
	name = "FSP-17 pistol magazine (9x25mm Rubber)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm/rubber

/obj/item/ammo_magazine/fsp52/ap
	name = "FSP-17 pistol magazine (9x25mm Armor-Piercing)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm/ap

/obj/item/ammo_magazine/fsp52/hp
	name = "FSP-17 pistol magazine (9x25mm Hollow-Point)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm/hp

/obj/item/ammo_magazine/mantis9
	name = "Mantis-9 smg magazine (9x19mm)"
	desc = "A sleek magazine for the Mantis-9, holds 30 9x19mm bullets."
	icon_state = "mantis9_mag"
	origin_tech = list(TECH_COMBAT = 3)
	mag_type = MAGAZINE
	caliber = CALIBER_9MM
	matter = list(MATERIAL_STEEL = 1800)
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/mantis9/empty
	initial_ammo = 0

/obj/item/ammo_magazine/mantis9/rubber
	name = "Mantis-9 smg magazine (9x19mm Rubber)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/rubber

/obj/item/ammo_magazine/mantis9/ap
	name = "Mantis-9 smg magazine (9x19mm Armor-Piercing)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/ap

/obj/item/ammo_magazine/mantis9/hp
	name = "Mantis-9 smg magazine (9x19mm Hollow-Point)"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/hp

/obj/item/ammo_magazine/fcp14
	name = "FCP-14 pistol magazine (.45 ACP)"
	desc = "A bulky magazine for the FCP-14, holds 12 .45 ACP bullets."
	icon_state = "fcp14_mag"
	origin_tech = list(TECH_COMBAT = 4)
	mag_type = MAGAZINE
	caliber = CALIBER_45
	matter = list(MATERIAL_STEEL = 800)
	ammo_type = /obj/item/ammo_casing/pistol/c45
	max_ammo = 12
	multiple_sprites = 1

/obj/item/ammo_magazine/fcp14/empty
	initial_ammo = 0

/obj/item/ammo_magazine/fcp14/rubber
	name = "FCP-14 pistol magazine (.45 ACP Rubber)"
	ammo_type = /obj/item/ammo_casing/pistol/c45/rubber

/obj/item/ammo_magazine/fcp14/ap
	name = "FCP-14 pistol magazine (.45 ACP Armor-Percing)"
	ammo_type = /obj/item/ammo_casing/pistol/c45/ap

/obj/item/ammo_magazine/fcp14/hp
	name = "FCP-14 pistol magazine (.45 ACP Hollow-Point)"
	ammo_type = /obj/item/ammo_casing/pistol/c45/hp

/obj/item/ammo_magazine/vostok11
	name = "Vostok-11 pistol magazine (.380 ACP)"
	desc = "A bulky magazine for the Vostok-11, holds 8 .380 ACP bullets."
	icon_state = "vostok11_mag"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_380
	matter = list(MATERIAL_STEEL = 800)
	ammo_type = /obj/item/ammo_casing/pistol/c380
	max_ammo = 8
	multiple_sprites = 1

/obj/item/ammo_magazine/vostok11/empty
	initial_ammo = 0

/obj/item/ammo_magazine/vostok11/rubber
	name = "Vostok-11 pistol magazine (.380 ACP Rubber)"
	ammo_type = /obj/item/ammo_casing/pistol/c380/rubber

/obj/item/ammo_magazine/vostok11/ap
	name = "Vostok-11 pistol magazine (.380 ACP Armor-Percing)"
	ammo_type = /obj/item/ammo_casing/pistol/c380/ap

/obj/item/ammo_magazine/vostok11/hp
	name = "Vostok-11 pistol magazine (.380 ACP Hollow-Point)"
	ammo_type = /obj/item/ammo_casing/pistol/c380/hp

/obj/item/ammo_magazine/a556
	name = "rifle magazine (5.56x45mm NATO)"
	desc = "A heavy magazine for assault rifles, holds 30 5.56x45mm NATO bullets."
	icon_state = "556_mag"
	origin_tech = list(TECH_COMBAT = 3)
	mag_type = MAGAZINE
	caliber = CALIBER_556
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/rifle/a556
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/a556/empty
	initial_ammo = 0

/obj/item/ammo_magazine/a556/extended
	name = "extended rifle magazine (5.56x45mm NATO)"
	desc = "A very heavy extended magazine for assault rifles, holds 60 5.56x45mm NATO bullets, it's hard to store."
	icon_state = "556_mag_extended"
	origin_tech = list(TECH_COMBAT = 4)
	w_class = ITEM_SIZE_NORMAL
	matter = list(DEFAULT_WALL_MATERIAL = 3000)
	max_ammo = 60

/obj/item/ammo_magazine/a556/extended/empty
	initial_ammo = 0

/obj/item/ammo_magazine/fang50
	name = "Fang-50 magazine (5.7x28mm NATO)"
	icon_state = "p90"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = CALIBER_57
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/pistol/a57
	max_ammo = 50
	multiple_sprites = 1

/obj/item/ammo_magazine/fang50/empty
	initial_ammo = 0

/obj/item/ammo_magazine/fang50/rubber
	name = "Fang-50 magazine (5.7x28mm NATO Rubber)"
	icon_state = "p90r"
	ammo_type = /obj/item/ammo_casing/pistol/a57/rubber

/obj/item/ammo_magazine/fang50/ap
	name = "Fang-50 magazine (5.7x28mm NATO Armor-Piercing)"
	icon_state = "p90ap"
	ammo_type = /obj/item/ammo_casing/pistol/a57/ap

/obj/item/ammo_magazine/fang50/hp
	name = "Fang-50 magazine (5.7x28mm NATO Hollow-Point)"
	icon_state = "p90hp"
	ammo_type = /obj/item/ammo_casing/pistol/a57/hp
