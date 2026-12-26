/obj/item/ammo_casing/pistol
	desc = "A pistol bullet casing."
	caliber = CALIBER_PISTOL
	projectile_type = /obj/item/projectile/bullet/pistol
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/rubber
	desc = "A rubber pistol bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/practice
	desc = "A practice pistol bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/practice
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/small
	desc = "A small pistol bullet casing."
	caliber = CALIBER_PISTOL_SMALL
	projectile_type = /obj/item/projectile/bullet/pistol/holdout
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/small/rubber
	desc = "A small pistol rubber bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber/holdout
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/small/practice
	desc = "A small pistol practice bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/practice
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/magnum
	desc = "A high-power pistol bullet casing."
	caliber = CALIBER_PISTOL_MAGNUM
	projectile_type = /obj/item/projectile/bullet/pistol/strong
	icon_state = "magnum-brass"
	spent_icon = "magnum-brass-empty"

/obj/item/ammo_casing/pistol/throwback
	desc = "An antique pistol bullet casing. Somewhere between 9 and 11 mm in caliber."
	caliber = CALIBER_PISTOL_ANTIQUE

/obj/item/ammo_casing/revolver
	desc = "A revolver bullet casing."
	icon_state = "magnum-brass"
	spent_icon = "magnum-brass-empty"
	caliber = CALIBER_REVOLVER
	projectile_type = /obj/item/projectile/bullet/revolver

/obj/item/ammo_casing/revolver/rubber
	desc = "A small rubber pellet."
	caliber = CALIBER_REVOLVER
	projectile_type = /obj/item/projectile/bullet/revolver/rubber

/obj/item/ammo_casing/revolver/small
	desc = "A small revolver bullet casing."
	caliber = CALIBER_REVOLVER_SMALL
	projectile_type = /obj/item/projectile/bullet/revolver/small

/obj/item/ammo_casing/revolver/medium
	caliber = CALIBER_REVOLVER_MEDIUM
	projectile_type = /obj/item/projectile/bullet/revolver/medium

/obj/item/ammo_casing/revolver/heavy
	desc = "A high-power revolver bullet casing."
	caliber = CALIBER_REVOLVER_HEAVY
	projectile_type = /obj/item/projectile/bullet/revolver/heavy

/obj/item/ammo_casing/revolver/heavy/enhanced
	desc = "A high-power revolver bullet casing with a hardened, black-tipped bullet. The headstamp is an O5 seal."
	projectile_type = /obj/item/projectile/bullet/revolver/heavy/enhanced

/obj/item/ammo_casing/gyrojet
	desc = "A minirocket casing."
	caliber = CALIBER_GYROJET
	projectile_type = /obj/item/projectile/bullet/gyro
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"

/obj/item/ammo_casing/flechette
	desc = "A flechette casing."
	caliber = CALIBER_PISTOL_FLECHETTE
	projectile_type = /obj/item/projectile/bullet/flechette
	icon_state = "flechette-casing"
	spent_icon = "flechette-casing-spent"

/obj/item/ammo_casing/flechette/hp
	projectile_type = /obj/item/projectile/bullet/flechette/hp

/obj/item/ammo_casing/rifle
	desc = "A rifle bullet casing."
	caliber = CALIBER_RIFLE
	projectile_type = /obj/item/projectile/bullet/rifle
	icon_state = "rifle-brass"
	spent_icon = "rifle-brass-empty"

/obj/item/ammo_casing/shell
	name = "shell casing"
	desc = "An antimaterial shell casing."
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"
	caliber = CALIBER_ANTIMATERIAL
	projectile_type = /obj/item/projectile/bullet/rifle/shell
	matter = list(MATERIAL_STEEL = 1250)

/obj/item/ammo_casing/shell/apds
	name = "\improper APDS shell casing"
	desc = "An Armour Piercing Discarding Sabot shell."
	projectile_type = /obj/item/projectile/bullet/rifle/shell/apds

/obj/item/ammo_casing/rifle/military
	desc = "A military rifle bullet casing."
	caliber = CALIBER_RIFLE_MILITARY
	projectile_type = /obj/item/projectile/bullet/rifle/military
	icon_state = "rifle-brass"
	spent_icon = "rifle-brass-empty"

/obj/item/ammo_casing/rifle/military/practice
	desc = "A military rifle practice bullet casing."
	projectile_type = /obj/item/projectile/bullet/rifle/military/practice
	icon_state = "rifle-brass-rubber"

/obj/item/ammo_casing/rifle/t12
	caliber = CALIBER_T12
	projectile_type = /obj/item/projectile/bullet/rifle/t12

/obj/item/ammo_casing/rocket
	name = "rocket shell"
	desc = "An explosive designed to be fired from a launcher."
	icon_state = "shell_he"
	projectile_type = /obj/item/projectile/bullet/rocket
	caliber = CALIBER_ROCKET
	fall_sounds = null

/obj/item/ammo_casing/rocket/expend()
	. = new projectile_type(src)
	QDEL_IN(src, 0)

/obj/item/ammo_casing/rocket/heavy
	name = "heavy rocket shell"
	desc = "A high explosive designed to be fired from a launcher."
	projectile_type = /obj/item/projectile/bullet/rocket/heavy

/obj/item/ammo_casing/cap
	name = "cap"
	desc = "A cap for children toys."
	caliber = CALIBER_CAPS
	color = "#ff0000"
	projectile_type = /obj/item/projectile/bullet/pistol/cap

/obj/item/ammo_casing/pistol/a357
	desc = "A .357 bullet casing."
	caliber = ".357"
	projectile_type = /obj/item/projectile/bullet/pistol/strong/revolver
	icon_state = "magnum-brass"

/obj/item/ammo_casing/pistol/a50
	desc = "A .44 magnum bullet casing."
	caliber = ".44"
	projectile_type = /obj/item/projectile/bullet/pistol/medium/revolver
	icon_state = "magnum-brass"

/obj/item/ammo_casing/a127
	desc = "A 12.7x50mm bullet casing."
	caliber = "12.7x50"
	projectile_type = /obj/item/projectile/bullet/pistol/strong
	icon_state = "big-brass"

/obj/item/ammo_casing/pistol/m500
	desc = "A .500 S&W Magnum bullet casing."
	caliber = ".500 Magnum"
	projectile_type = /obj/item/projectile/bullet/pistol/vstrong
	icon_state = "magnum-brass"

/obj/item/ammo_casing/pistol/c38
	desc = "A .38 bullet casing."
	caliber = "38"
	projectile_type = /obj/item/projectile/bullet/pistol

/obj/item/ammo_casing/pistol/c38/rubber
	desc = "A .38 rubber bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c9mm
	desc = "A 9mm bullet casing."
	caliber = "9mm"
	projectile_type = /obj/item/projectile/bullet/pistol
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/c9mm/rubber
	desc = "A 9mm rubber bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c9mm/flash
	desc = "A 9mm flash shell casing."
	projectile_type = /obj/item/projectile/energy/flash

/obj/item/ammo_casing/pistol/c9mm/practice
	desc = "A 9mm practice bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/practice
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c9mm/ap
	desc = "A 9mm armor-piercing bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/ap
	icon_state = "pistol-brass-ap"

/obj/item/ammo_casing/pistol/c9mm/hp
	desc = "A 9mm hollow-point bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/hp
	icon_state = "pistol-brass-hollow"

/obj/item/ammo_casing/pistol/c44
	desc = "A .44 magnum bullet casing."
	caliber = ".44"
	projectile_type = /obj/item/projectile/bullet/pistol/medium/revolver

/obj/item/ammo_casing/pistol/c44/rubber
	desc = "A .44 magnum rubber bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c45/practice
	desc = "A .45 practice bullet casing."
	projectile_type = /obj/item/projectile/bullet/pistol/practice
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c45/flash
	desc = "A .45 flash shell casing."
	projectile_type = /obj/item/projectile/energy/flash

/obj/item/ammo_casing/shotgun
	name = "slug shell"
	desc = "A 12 gauge slug."
	icon_state = "shell-slug"
	spent_icon = "shell-slug-spent"
	caliber = CALIBER_SHOTGUN
	projectile_type = /obj/item/projectile/bullet/shotgun
	fall_sounds = 'sounds/weapons/guns/shotgun_fall.ogg'
	matter = list(DEFAULT_WALL_MATERIAL = 360)

/obj/item/ammo_casing/shotgun/pellet
	name = "buckshot shell"
	desc = "A 12 gauge 00 buck shell."
	icon_state = "shell-pellet"
	spent_icon = "shell-pellet-spent"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun
	matter = list(DEFAULT_WALL_MATERIAL = 360)

/obj/item/ammo_casing/shotgun/rubbershot
	name = "rubbershot shell"
	desc = "A 12 gauge rubbershot shell."
	icon_state = "shell-rubbershot"
	spent_icon = "shell-rubbershot-spent"
	projectile_type = /obj/item/projectile/bullet/pellet/shotgun/rubbershot
	matter = list(DEFAULT_WALL_MATERIAL = 360)

/obj/item/ammo_casing/shotgun/blank
	name = "blank shell"
	desc = "A blank shell."
	icon_state = "shell-blank"
	spent_icon = "shell-blank-spent"
	projectile_type = /obj/item/projectile/bullet/blank
	matter = list(DEFAULT_WALL_MATERIAL = 90)

/obj/item/ammo_casing/shotgun/practice
	name = "practice shell"
	desc = "A practice shell."
	icon_state = "shell-practise"
	spent_icon = "shell-practise-spent"
	projectile_type = /obj/item/projectile/bullet/shotgun/practice
	matter = list("metal" = 90)

/obj/item/ammo_casing/shotgun/beanbag
	name = "beanbag shell"
	desc = "A beanbag shell."
	icon_state = "shell-beanbag"
	spent_icon = "shell-beanbag-spent"
	projectile_type = /obj/item/projectile/bullet/shotgun/beanbag
	matter = list(DEFAULT_WALL_MATERIAL = 180)

//Can stun in one hit if aimed at the head, but
//is blocked by clothing that stops tasers and is vulnerable to EMP
/obj/item/ammo_casing/shotgun/stunshell
	name = "stun shell"
	desc = "A 12 gauge taser cartridge."
	icon_state = "shell-stun"
	spent_icon = "shell-stun-spent"
	projectile_type = /obj/item/projectile/energy/electrode/stunshot
	leaves_residue = 0
	matter = list(DEFAULT_WALL_MATERIAL = 360, "glass" = 720)

/obj/item/ammo_casing/shotgun/stunshell/emp_act(severity)
	if(prob(100/severity))
		is_spent = TRUE
	update_icon()

//Does not stun, only blinds, but has area of effect.
/obj/item/ammo_casing/shotgun/flash
	name = "flash shell"
	desc = "A chemical shell used to signal distress or provide illumination."
	icon_state = "shell-flash"
	spent_icon = "shell-flash-spent"
	projectile_type = /obj/item/projectile/energy/flash/flare
	matter = list(DEFAULT_WALL_MATERIAL = 90, "glass" = 90)

/obj/item/ammo_casing/rifle/a545
	desc = "A 5.45mm bullet casing."
	caliber = "5.45x39mm"
	projectile_type = /obj/item/projectile/bullet/rifle/a545

/obj/item/ammo_casing/rifle/a762
	desc = "A 7.62x39mm bullet casing."
	caliber = "7.62x39mm"
	projectile_type = /obj/item/projectile/bullet/rifle/a762

/obj/item/ammo_casing/rifle/a762/practice
	desc = "A 7.62mm practice bullet casing."
	projectile_type = /obj/item/projectile/bullet/rifle/a762/practice

/obj/item/ammo_casing/rifle/a762x54
	desc = "A 7.62x54mmR bullet casing."
	caliber = "7.62x54mmR"
	projectile_type = /obj/item/projectile/bullet/rifle/a762x54

/obj/item/ammo_casing/rifle/a762nato
	desc = "A 7.62x51mm NATO bullet casing."
	caliber = "a762nato"
	projectile_type = /obj/item/projectile/bullet/rifle/a762nato
	icon_state = "rifle-brass"
	spent_icon = "rifle-brass-empty"

/obj/item/ammo_casing/a145
	name = "shell casing"
	desc = "A 14.5mm shell."
	icon_state = "lcasing"
	spent_icon = "lcasing-spent"
	caliber = "14.5mm"
	projectile_type = /obj/item/projectile/bullet/rifle/a145
	matter = list(DEFAULT_WALL_MATERIAL = 1250)

/obj/item/ammo_casing/a145/apds
	name = "APDS shell casing"
	desc = "A 14.5mm Armour Piercing Discarding Sabot shell."
	projectile_type = /obj/item/projectile/bullet/rifle/a145/apds

// EMP ammo.
/obj/item/ammo_casing/pistol/c38/emp
	name = ".38 haywire round"
	desc = "A .38 bullet casing fitted with a single-use ion pulse generator."
	icon_state = "pistol-casing-emp"
	projectile_type = /obj/item/projectile/ion/small
	matter = list(DEFAULT_WALL_MATERIAL = 130, "uranium" = 100)

/obj/item/ammo_casing/pistol/c45/emp
	name = ".45 haywire round"
	desc = "A .45 bullet casing fitted with a single-use ion pulse generator."
	projectile_type = /obj/item/projectile/ion/small
	icon_state = "pistol-brass-emp"
	matter = list(DEFAULT_WALL_MATERIAL = 130, "uranium" = 100)

/obj/item/ammo_casing/pistol/a10mm/emp
	name = "10mm haywire round"
	desc = "A 10mm bullet casing fitted with a single-use ion pulse generator."
	projectile_type = /obj/item/projectile/ion/small
	icon_state = "pistol-brass-emp"
	matter = list(DEFAULT_WALL_MATERIAL = 130, "uranium" = 100)

/obj/item/ammo_casing/shotgun/emp
	name = "haywire slug"
	desc = "A 12-gauge shotgun slug fitted with a single-use ion pulse generator."
	icon_state = "shell-emp"
	spent_icon = "shell-emp-spent"
	projectile_type  = /obj/item/projectile/ion
	matter = list(DEFAULT_WALL_MATERIAL = 260, "uranium" = 200)

/obj/item/ammo_casing/pistol/emp
	name = "haywire round"
	desc = "A pistol bullet casing fitted with a single-use ion pulse generator."
	projectile_type = /obj/item/projectile/ion/small
	icon_state = "pistol-brass-emp"
	matter = list(MATERIAL_STEEL = 130, MATERIAL_URANIUM = 100)

/obj/item/ammo_casing/pistol/small/emp
	name = "small haywire round"
	desc = "A small bullet casing fitted with a single-use ion pulse generator."
	projectile_type = /obj/item/projectile/ion/tiny
	icon_state = "pistol-brass-emp"

/* Used bullet casings **/
/obj/item/ammo_casing/rifle/used/Initialize()
	. = ..()
	expend()
	pixel_x = rand(-10, 10)
	pixel_y = rand(-10, 10)

/obj/item/ammo_casing/pistol/used/Initialize()
	. = ..()
	expend()
	pixel_x = rand(-10, 10)
	pixel_y = rand(-10, 10)

/obj/item/ammo_casing/pistol/magnum/used/Initialize()
	. = ..()
	expend()
	pixel_x = rand(-10, 10)
	pixel_y = rand(-10, 10)

/obj/item/ammo_casing/pistol/c9x19mm
	name = "9x19mm bullet casing"
	desc = "A 9x19mm bullet casing."
	caliber = CALIBER_9MM
	projectile_type = /obj/item/projectile/bullet/pistol/c9x19mm
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/c9x19mm/ap
	name = "9x19mm armor-piercing bullet casing"
	desc = "A 9x19mm bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/pistol/c9x19mm/ap
	icon_state = "pistol-brass-ap"

/obj/item/ammo_casing/pistol/c9x19mm/hp
	name = "9x19mm hollow-point bullet casing"
	desc = "A 9x19mm bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/pistol/c9x19mm/hp
	icon_state = "pistol-brass-hollow"

/obj/item/ammo_casing/pistol/c9x19mm/rubber
	name = "9x19mm rubber bullet casing"
	desc = "A 9x19mm bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/item/projectile/bullet/pistol/c9x19mm/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c9x25mm
	name = "9x25mm bullet casing"
	desc = "A modern 9x25mm bullet casing."
	caliber = CALIBER_9MM_NEW
	projectile_type = /obj/item/projectile/bullet/pistol/c9x25mm
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/c9x25mm/rubber
	name = "9x25mm rubber bullet casing"
	desc = "A modern 9x25mm bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/item/projectile/bullet/pistol/c9x25mm/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c9x25mm/ap
	name = "9x25mm armor-piercing bullet casing"
	desc = "A modern 9x25mm bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/pistol/c9x25mm/ap
	icon_state = "pistol-brass-ap"

/obj/item/ammo_casing/pistol/c9x25mm/hp
	name = "9x25mm hollow-point bullet casing"
	desc = "A modern 9x25mm bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/pistol/c9x25mm/hp
	icon_state = "pistol-brass-hollow"

/obj/item/ammo_casing/pistol/c45
	name = ".45 ACP bullet casing"
	desc = "A .45 ACP bullet casing."
	caliber = CALIBER_45
	projectile_type = /obj/item/projectile/bullet/pistol/c45
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/c45/ap
	name = ".45 ACP armor-piercing bullet casing"
	desc = "A .45 ACP bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/pistol/c45/ap
	icon_state = "pistol-brass-ap"

/obj/item/ammo_casing/pistol/c45/hp
	name = ".45 ACP hollow-point bullet casing"
	desc = "A .45 ACP bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/pistol/c45/hp
	icon_state = "pistol-brass-hollow"

/obj/item/ammo_casing/pistol/c45/rubber
	name = ".45 ACP rubber bullet casing"
	desc = "A .45 ACP bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/item/projectile/bullet/pistol/c45/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/pistol/c380
	name = ".380 ACP bullet casing"
	desc = "A .380 ACP bullet casing."
	caliber = CALIBER_380
	projectile_type = /obj/item/projectile/bullet/pistol/c380
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/c380/ap
	name = ".380 ACP armor-piercing bullet casing"
	desc = "A .380 ACP bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/pistol/c380/rubber
	icon_state = "pistol-brass-ap"

/obj/item/ammo_casing/pistol/c380/hp
	name = ".380 ACP hollow-point bullet casing"
	desc = "A .380 ACP bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/pistol/c380/hp
	icon_state = "pistol-brass-hollow"

/obj/item/ammo_casing/pistol/c380/rubber
	name = ".380 ACP rubber bullet casing"
	desc = "A .380 ACP bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/item/projectile/bullet/pistol/c380/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/rifle/a556
	name = "5.56x45mm NATO bullet casing"
	desc = "A 5.56x45mm NATO bullet casing."
	caliber = CALIBER_556
	projectile_type = /obj/item/projectile/bullet/rifle/a556
	icon_state = "rifle-brass"
	spent_icon = "rifle-brass-empty"

/obj/item/ammo_casing/rifle/a556/ap
	name = "5.56x45mm NATO armor-piercing bullet casing"
	desc = "A 5.56x45mm NATO bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/rifle/a556/ap
	icon_state = "rifle-brass-ap"

/obj/item/ammo_casing/rifle/a556/hp
	name = "5.56x45mm NATO hollow-point bullet casing"
	desc = "A 5.56x45mm NATO bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/rifle/a556/hp
	icon_state = "rifle-brass-hollow"

/obj/item/ammo_casing/pistol/a57
	name = "5.7x28mm NATO bullet casing"
	desc = "A 5.7x28mm NATO bullet casing."
	caliber = CALIBER_57
	projectile_type = /obj/item/projectile/bullet/a57
	icon_state = "pistol-brass"
	spent_icon = "pistol-brass-empty"

/obj/item/ammo_casing/pistol/a57/ap
	name = "5.7x28mm NATO armor-piercing bullet casing"
	desc = "A 5.7x28mm NATO bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/a57/ap
	icon_state = "pistol-brass-ap"

/obj/item/ammo_casing/pistol/a57/hp
	name = "5.7x28mm NATO hollow-point bullet casing"
	desc = "A 5.7x28mm NATO bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/a57/hp
	icon_state = "pistol-brass-hollow"

/obj/item/ammo_casing/pistol/a57/rubber
	name = "5.7x28mm NATO rubber bullet casing"
	desc = "A 5.7x28mm NATO bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/item/projectile/bullet/a57/rubber
	icon_state = "pistol-brass-rubber"

/obj/item/ammo_casing/revolver/a357
	name = ".357 Magnum bullet casing"
	desc = "A .357 Magnum bullet casing."
	caliber = CALIBER_357
	projectile_type = /obj/item/projectile/bullet/revolver/a357
	icon_state = "magnum-brass"
	spent_icon = "magnum-brass-empty"

/obj/item/ammo_casing/revolver/a357/ap
	name = ".357 Magnum armor-piercing bullet casing"
	desc = "A .357 Magnum bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/item/projectile/bullet/revolver/a357/ap
	icon_state = "magnum-brass-ap"

/obj/item/ammo_casing/revolver/a357/hp
	name = ".357 Magnum hollow-point bullet casing"
	desc = "A .357 Magnum bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/item/projectile/bullet/revolver/a357/hp
	icon_state = "magnum-brass-hollow"

/obj/item/ammo_casing/revolver/a357/rubber
	name = ".357 Magnum rubber bullet casing"
	desc = "A .357 Magnum bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/item/projectile/bullet/revolver/a357/hp
	icon_state = "magnum-brass-rubber"
