/obj/item/ammo_magazine/scp
	icon = 'icons/obj/ammo.dmi'
	name = "MK3 magazine"
	icon_state = "45"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 10
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/ierichon
	name = "Jericho-114 magazine (.45)"
	icon_state = "9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c45
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".45"
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/ierichon/rubber
	name = "Jericho-114 magazine (.45 rubber)"
	icon_state = "R9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c45/rubber
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".45"
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/mk9
	name = "Pistol Magazine (9mm)"
	icon_state = "9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 17
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/mk9/rubber
	name = "pistol magazine (9mm Rubber)"
	icon_state = "R9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm/rubber
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 17
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/mk9/ap
	name = "pistol magazine (9mm Armor-Piercing)"
	icon_state = "R9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm/ap
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 17
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/mk9/hp
	name = "pistol magazine (9mm Hollow-Point)"
	icon_state = "R9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm/hp
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 12
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a9mm
	name = "pistol magazine (9mm)"
	icon_state = "9x19p"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a9mm/ap
	name = "pistol magazine (9mm Armor-Piercing)"
	icon_state = "9x19pap"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm/ap
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a9mm/hp
	name = "pistol magazine (9mm Hollow-Point)"
	icon_state = "9x19php"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm/hp
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a9mm/rubber
	name = "pistol magazine (9mm Rubber)"
	icon_state = "9x19pr"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm/rubber
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a380
	name = "pistol magazine (.380 ACP)"
	icon_state = "9x19p"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c380
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".380"
	max_ammo = 12
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a380
	name = "pistol magazine (.380 ACP)"
	icon_state = "9x19p"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c380
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".380"
	max_ammo = 7
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/a380/rubber
	name = "pistol magazine (.380 ACP Rubber)"
	icon_state = "9x19pr"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c380/rubber
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".380"
	max_ammo = 12
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/ak
	name = "magazine (7.62)"
	icon_state = "ak47_mag"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "7.62x39mm"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/rifle/a762
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/ak/big
	name = "big magazine (7.62)"
	icon_state = "7.62x39mm2"
	max_ammo = 45
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/stanag_mag
	name = "magazine (5.56)"
	desc = "A STANAG magazine for the M4A1."
	icon = 'icons/SCP/guns/rifles/m4carbine.dmi'
	icon_state = "magi"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "5.56x45mm"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/rifle/a556
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/stanag_mag/empty
	initial_ammo = 0

/obj/item/ammo_magazine/scp/stanag_mag/ext
	name = "extended magazine (5.56)"
	max_ammo = 60

/obj/item/ammo_magazine/scp/ak545
	name = "magazine (5.45)"
	desc = "A magazine for the AK-12, AK-74 and RPK-16."
	icon_state = "7.62x39mm"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "5.45x39mm"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/rifle/a545
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/ak545/empty
	initial_ammo = 0

/obj/item/ammo_magazine/scp/ak545/big
	name = "big magazine (5.45)"
	icon_state = "7.62x39mm2"
	max_ammo = 45

/obj/item/ammo_magazine/scp/ak545/drum
	name = "drum magazine (5.45)"
	icon = 'icons/SCP/guns/rifles/rpk16.dmi'
	icon_state = "magi-drum"
	gun_mag_icon = "mag-drum"
	max_ammo = 60
	w_class = ITEM_SIZE_NORMAL

/obj/item/ammo_magazine/scp/mp5_mag
	name = "mp5 magazine (9mm)"
	icon = 'icons/SCP/guns/smgs/mp5.dmi'
	icon_state = "mp5-mag"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "9mm"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	max_ammo = 30
	multiple_sprites = 1

/// Shells lying on the floor use their "-world" sprite where ammo.dmi has one
/obj/item/ammo_casing/shotgun/Initialize()
	. = ..()
	RegisterSignal(src, COMSIG_MOVED, PROC_REF(on_casing_moved))

/obj/item/ammo_casing/shotgun/proc/on_casing_moved()
	SIGNAL_HANDLER
	update_icon()

/obj/item/ammo_casing/shotgun/on_update_icon()
	var/static/list/world_states
	if(!world_states)
		world_states = list()
		for(var/state in icon_states(icon))
			world_states[state] = TRUE
	icon_state = (spent_icon && is_spent) ? spent_icon : initial(icon_state)
	if(isturf(loc) && world_states["[icon_state]-world"])
		icon_state = "[icon_state]-world"

/obj/item/ammo_magazine/scp/svd
	name = "magazine (7.62x54mmR)"
	icon_state = "7.62x54s"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "7.62x54mmR"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/rifle/a762x54
	max_ammo = 10
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/fnfal
	name = "magazine (7.62x51 NATO)"
	icon_state = "7.62x54s"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "a762nato"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/rifle/a762nato
	max_ammo = 20
	multiple_sprites = 1

/obj/item/ammo_magazine/a762
	name = "magazine (7.62mm)"
	icon_state = "5.56"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "7.62x39mm"
	matter = list(DEFAULT_WALL_MATERIAL = 1800)
	ammo_type = /obj/item/ammo_casing/rifle/a762
	max_ammo = 15 //if we lived in a world where normal mags had 30 rounds, this would be a 20 round mag
	multiple_sprites = 1

/obj/item/ammo_magazine/a762/empty
	initial_ammo = 0

/obj/item/ammo_magazine/a762/practice
	name = "magazine (7.62mm, practice)"
	ammo_type = /obj/item/ammo_casing/rifle/a762/practice

// BOXES //

// 9x19mm
/obj/item/ammo_magazine/box/a9x19mm
	name = "ammunition box (9x19mm)"
	desc = "A black and white box of ammunition cartridges, it says 9x19mm on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x19mm"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_9MM
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm
	max_ammo = 50

/obj/item/ammo_magazine/box/a9x19mm/rubber
	name = "ammunition box (9x19mm Rubber)"
	desc = "A black and white box of ammunition cartridges with a blue stripe, it says 9x19mm Rubber on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x19mmr"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/rubber

/obj/item/ammo_magazine/box/a9x19mm/ap
	name = "ammunition box (9x19mm Armor-Piercing)"
	desc = "A black and white box of ammunition cartridges with a white stripe, it says 9x19mm Armor-Piercing on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x19mmap"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/ap

/obj/item/ammo_magazine/box/a9x19mm/hp
	name = "ammunition box (9x19mm Hollow-Point)"
	desc = "A black and white box of ammunition cartridges with a red stripe, it says 9x19mm Hollow-Point on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x19mmhp"
	ammo_type = /obj/item/ammo_casing/pistol/c9x19mm/hp

// 9x25mm
/obj/item/ammo_magazine/box/a9x25mm
	name = "ammunition box (9x25mm)"
	desc = "A black and white box of ammunition cartridges, it says 9x25mm on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x25mm"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_9MM_NEW
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm
	max_ammo = 50

/obj/item/ammo_magazine/box/a9x25mm/rubber
	name = "ammunition box (9x25mm Rubber)"
	desc = "A black and white box of ammunition cartridges with a blue stripe, it says 9x25mm Rubber on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x25mmr"
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm/rubber

/obj/item/ammo_magazine/box/a9x25mm/ap
	name = "ammunition box (9x25mm Armor-Piercing)"
	desc = "A black and white box of ammunition cartridges with a white stripe, it says 9x25mm Armor-Piercing on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x25mmap"
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm/ap

/obj/item/ammo_magazine/box/a9x25mm/hp
	name = "ammunition box (9x25mm Hollow-Point)"
	desc = "A black and white box of ammunition cartridges with a red stripe, it says 9x25mm Hollow-Point on the box, also saying it has 50 cartridges. It has no specific branding but has, \"Parabellum\" in bold hollow lettering all over it, says it's made in Poland!"
	icon_state = "box_9x25mmhp"
	ammo_type = /obj/item/ammo_casing/pistol/c9x25mm/hp

// .357
/obj/item/ammo_magazine/box/a357
	name = "ammunition box (.357 Magnum)"
	desc = "A black box of ammunition cartridges with yellow on the top, it says .357 Magnum on the box, also saying it has 60 cartridges. Branded by Sellier & Bellot in fancy golden lettering."
	icon_state = "box_357"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_357
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/revolver/a357
	max_ammo = 60

/obj/item/ammo_magazine/box/a357/rubber
	name = "ammunition box (.357 Magnum Rubber)"
	desc = "A black box of ammunition cartridges with yellow on the top and a blue stripe, it says .357 Magnum Rubber on the box, also saying it has 60 cartridges. Branded by Sellier & Bellot in fancy golden lettering."
	icon_state = "box_357r"
	ammo_type = /obj/item/ammo_casing/revolver/a357/rubber

/obj/item/ammo_magazine/box/a357/ap
	name = "ammunition box (.357 Magnum Armor-Piercing)"
	desc = "A black box of ammunition cartridges with yellow on the top and a white stripe, it says .357 Magnum Armor-Piercing on the box, also saying it has 60 cartridges. Branded by Sellier & Bellot in fancy golden lettering."
	icon_state = "box_357ap"
	ammo_type = /obj/item/ammo_casing/revolver/a357/ap

/obj/item/ammo_magazine/box/a357/hp
	name = "ammunition box (.357 Magnum Hollow-Point)"
	desc = "A black box of ammunition cartridges with yellow on the top and a red stripe, it says .357 Magnum Hollow-Point on the box, also saying it has 60 cartridges. Branded by Sellier & Bellot in fancy golden lettering."
	icon_state = "box_357hp"
	ammo_type = /obj/item/ammo_casing/revolver/a357/hp

// .454
/obj/item/ammo_magazine/box/a454
	name = "ammunition box (.454 Casull)"
	icon_state = "ammobox_454"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_REVOLVER_HEAVY
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/revolver/heavy
	max_ammo = 60

// 45acp
/obj/item/ammo_magazine/box/a45
	name = "ammunition box (.45 ACP)"
	desc = "A black box of ammunition cartridges with orange on the bottom, it says .45 ACP on the box, also saying it has 50 cartridges. Branded by PMC Ammunition, with \"Bronze\" in bold fancy lettering."
	icon_state = "box_45acp"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_45
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/c45
	max_ammo = 50

/obj/item/ammo_magazine/box/a45/rubber
	name = "ammunition box (.45 ACP Rubber)"
	desc = "A black box of ammunition cartridges with orange on the bottom and a blue stripe, it says .45 ACP Rubber on the box, also saying it has 50 cartridges. Branded by PMC Ammunition, with \"Bronze\" in bold fancy lettering."
	icon_state = "box_45acpr"
	ammo_type = /obj/item/ammo_casing/pistol/c45/rubber

/obj/item/ammo_magazine/box/a45/ap
	name = "ammunition box (.45 ACP Armor-Piercing)"
	desc = "A black box of ammunition cartridges with orange on the bottom and a white stripe, it says .45 ACP Armor-Piercing on the box, also saying it has 50 cartridges. Branded by PMC Ammunition, with \"Bronze\" in bold fancy lettering."
	icon_state = "box_45acpap"
	ammo_type = /obj/item/ammo_casing/pistol/c45/ap

/obj/item/ammo_magazine/box/a45/hp
	name = "ammunition box (.45 ACP Hollow-Point)"
	desc = "A black box of ammunition cartridges with orange on the bottom and a red stripe, it says .45 ACP Hollow-Point on the box, also saying it has 50 cartridges. Branded by PMC Ammunition, with \"Bronze\" in bold fancy lettering."
	icon_state = "box_45acphp"
	ammo_type = /obj/item/ammo_casing/pistol/c45/hp

/obj/item/ammo_magazine/box/a380
	name = "ammunition box (.380 ACP)"
	desc = "A black box of ammunition cartridges with yellow on the bottom, it says .380 ACP on the box, also saying it has 50 cartridges. Branded by Sig Sauer, with \"SIG SAUER\", and \"ELITE PERFORMANCE\" in bold white and yellow lettering, their logo on the top."
	icon_state = "box_380acp"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_380
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/c380
	max_ammo = 50

/obj/item/ammo_magazine/box/a380/rubber
	name = "ammunition box (.380 ACP Rubber)"
	desc = "A black box of ammunition cartridges with yellow on the bottom and a blue stripe, it says .380 ACP Rubber on the box, also saying it has 50 cartridges. Branded by Sig Sauer, with \"SIG SAUER\", and \"ELITE PERFORMANCE\" in bold white and yellow lettering, their logo on the top."
	icon_state = "box_380acpr"
	ammo_type = /obj/item/ammo_casing/pistol/c380/rubber

/obj/item/ammo_magazine/box/a380/ap
	name = "ammunition box (.380 ACP Armor-Piercing)"
	desc = "A black box of ammunition cartridges with yellow on the bottom and a white stripe, it says .380 ACP Armor-Piercing on the box, also saying it has 50 cartridges. Branded by Sig Sauer, with \"SIG SAUER\", and \"ELITE PERFORMANCE\" in bold white and yellow lettering, their logo on the top."
	icon_state = "box_380acpap"
	ammo_type = /obj/item/ammo_casing/pistol/c380/ap

/obj/item/ammo_magazine/box/a380/hp
	name = "ammunition box (.380 ACP Hollow-Point)"
	desc = "A black box of ammunition cartridges with yellow on the bottom and a white stripe, it says .380 ACP Hollow-Point on the box, also saying it has 50 cartridges. Branded by Sig Sauer, with \"SIG SAUER\", and \"ELITE PERFORMANCE\" in bold white and yellow lettering, their logo on the top."
	icon_state = "box_380acphp"
	ammo_type = /obj/item/ammo_casing/pistol/c380/hp

/obj/item/ammo_magazine/box/a50
	name = "ammunition box (.44 magnum)"
	icon_state = "357"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = ".44"
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/a50
	max_ammo = 60

// 5.7x28mm
/obj/item/ammo_magazine/box/a57
	name = "ammunition box (5.7x28mm)"
	desc = "A quite heavy militarized ammunition box. It's green, and says ``5.7x28`` on the box. You can only guess what's in it."
	icon_state = "box_57x28mm"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = "5.7x28mm"
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/a57
	max_ammo = 200
	multiple_sprites = 1

/obj/item/ammo_magazine/box/a57/rubber
	name = "ammunition box (5.7x28mm Rubber)"
	desc = "A quite heavy militarized ammunition box. It's green, and says ``5.7x28`` on the box. It has a blue line for Rubber bullets. You can only guess what's in it."
	icon_state = "box_57x28mmr"
	ammo_type = /obj/item/ammo_casing/pistol/a57/rubber

/obj/item/ammo_magazine/box/a57/ap
	name = "ammunition box (5.7x28mm Armor-Piercing)"
	desc = "A quite heavy militarized ammunition box. It's green, and says ``5.7x28`` on the box. It has a white line for AP bullets. You can only guess what's in it."
	icon_state = "box_57x28mmap"
	ammo_type = /obj/item/ammo_casing/pistol/a57/ap

/obj/item/ammo_magazine/box/a57/hp
	name = "ammunition box (5.7x28mm Hollow-Point)"
	desc = "A quite heavy militarized ammunition box. It's green, and says ``5.7x28`` on the box. It has a red line for HP bullets. You can only guess what's in it."
	icon_state = "box_57x28mmhp"
	ammo_type = /obj/item/ammo_casing/pistol/a57/hp

// 5.56
/obj/item/ammo_magazine/box/a556
	name = "ammo box (5.56x45mm NATO)"
	desc = "A big blue box of ammunition cartridges, it says 5.56x45mm NATO on the box, also saying it has 100 cartridges. There's no apparent brand on it, except for SCP Foundation emblems."
	icon_state = "box_556x45mm"
	origin_tech = list(TECH_COMBAT = 3)
	w_class = ITEM_SIZE_LARGE
	mag_type = MAGAZINE
	caliber = CALIBER_556
	matter = list(DEFAULT_WALL_MATERIAL = 4500)
	ammo_type = /obj/item/ammo_casing/rifle/a556
	max_ammo = 100
	multiple_sprites = 0

/obj/item/ammo_magazine/box/a556/ap
	name = "ammo box (5.56x45mm NATO Armor-Piercing)"
	desc = "A big blue box with a white stripe of ammunition cartridges, it says 5.56x45mm NATO Armor-Piercing on the box, also saying it has 100 cartridges. There's no apparent brand on it, except for SCP Foundation emblems."
	icon_state = "box_556x45mmap"
	ammo_type = /obj/item/ammo_casing/rifle/a556/ap

/obj/item/ammo_magazine/box/a556/hp
	name = "ammo box (5.56x45mm NATO Hollow-Point)"
	desc = "A big blue box with a red stripe of ammunition cartridges, it says 5.56x45mm NATO Armor-Piercing on the box, also saying it has 100 cartridges. There's no apparent brand on it, except for SCP Foundation emblems."
	icon_state = "box_556x45mmhp"
	ammo_type = /obj/item/ammo_casing/rifle/a556/hp

// 7.62
/obj/item/ammo_magazine/box/a762
	name = "ammunition box (7.62)"
	icon_state = "csla_box"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = "7.62x39mm"
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/rifle/a762
	max_ammo = 100
	multiple_sprites = 1

// shotgun
/obj/item/ammo_magazine/box/buckshot
	name = "ammunition box (Buckshot)"
	icon_state = "12gbox-buckshot"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun/pellet
	max_ammo = 30


/obj/item/ammo_magazine/box/slug
	name = "ammunition box (Slug)"
	icon_state = "12gbox-slug"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun
	max_ammo = 30


/obj/item/ammo_magazine/box/beanbag
	name = "ammunition box (Beanbag)"
	icon_state = "12gbox-beanbag"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	max_ammo = 30

/obj/item/ammo_magazine/box/rubbershot
	name = "ammunition box (Rubbershot)"
	icon_state = "12gbox-rubbershot"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun/rubbershot
	max_ammo = 30

/obj/item/ammo_magazine/box/stunshell
	name = "ammunition box (Stunshell)"
	icon_state = "12gbox-stunshot"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun/stunshell
	max_ammo = 30

/obj/item/ammo_magazine/box/flash
	name = "ammunition box (Flash)"
	icon_state = "12gbox-flashshot"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun/flash
	max_ammo = 30

/obj/item/ammo_magazine/box/emp
	name = "ammunition box (EMP)"
	icon_state = "12gbox-empshot"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = CALIBER_SHOTGUN
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/shotgun/emp
	max_ammo = 30


// 45acp
/obj/item/ammo_magazine/box/acp45
	name = "ammunition box (.45)"
	icon_state = "ammobox"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = ".45"
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/pistol/c45
	max_ammo = 100



/* MTF AMMO STUFFS */
/obj/item/storage/box/mtf/pelletammo
	name = "pellet ammunition"
	desc = "Contains pellet ammunition for a shotgun."
	startswith = list(/obj/item/ammo_casing/shotgun/pellet = 7)

/obj/item/storage/box/mtf/empammo
	name = "emp ammunition"
	desc = "Contains EMP ammunition for a shotgun."
	startswith = list(/obj/item/ammo_casing/shotgun/emp = 7)

/obj/item/storage/box/mtf/beanbag
	name = "non-lethal ammunition"
	desc = "Contains beanbag ammunition for a shotgun."
	startswith = list(/obj/item/ammo_casing/shotgun/beanbag = 7)

/obj/item/ammo_magazine/scp/vectormag
	name = "magazine (Extended .45ACP)"
	icon_state = "4mm"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = ".45"
	matter = list(DEFAULT_WALL_MATERIAL = 1500)
	ammo_type = /obj/item/ammo_casing/pistol/c45
	max_ammo = 30
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/usp45
	name = "handgun magazine (.45ACP)"
	icon_state = "magnum"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c45
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".45"
	max_ammo = 12
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/m1911
	name = "handgun magazine (.45)"
	icon_state = "45"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c45
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = ".45"
	max_ammo = 8
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/saiga12
	name = "Saiga12 Magazine (Slug)"
	icon_state = "saiga12"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/beanbag
	name = "Saiga12 Magazine (Beanbag)"
	icon_state = "saiga12-beanbag"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/buckshot
	name = "Saiga12 Magazine (Buckshot)"
	icon_state = "saiga12-buckshot"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun/pellet
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/stunshell
	name = "Saiga12 Magazine (Stunshell)"
	icon_state = "saiga12-stunshell"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun/stunshell
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/flash
	name = "Saiga12 Magazine (Crowd Dispersing Flash)"
	icon_state = "saiga12-flash"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun/flash
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/rubbershot
	name = "Saiga12 Magazine (Rubbershot)"
	icon_state = "saiga12-rubbershot"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun/rubbershot
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/emp
	name = "Saiga12 Magazine (EMP Haywire)"
	icon_state = "saiga12-emp"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/shotgun/emp
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = CALIBER_SHOTGUN
	max_ammo = 8

/obj/item/ammo_magazine/scp/saiga12/empty
	initial_ammo = 0

/obj/item/ammo_magazine/scp/uzim9mm
	name = "UZI magazine (9mm)"
	desc = "A thin, 32-round magazine for the Uzi SMG. These rounds do okay damage, but struggle against armor."
	icon_state = "uzi9mm"
	caliber = "9mm"
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	max_ammo = 32
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/smgm9mm
	name = "MP5 magazine (9mm)"
	desc = "A 30-round magazine for 9mm submachine guns. These rounds do okay damage, but struggle against armor."
	icon_state = "smg9mm"
	caliber = "9mm"
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	matter = list(DEFAULT_WALL_MATERIAL = 1260)
	max_ammo = 30
	multiple_sprites = 1

// Magazines for the guns added after the PR #1167 port: M249, PKM and MP-443 Grach

/obj/item/ammo_magazine/scp/m249_box
	name = "\improper M249 box magazine (5.56x45mm)"
	desc = "A 200-round belt box for the M249 SAW."
	icon_state = "a762"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "5.56x45mm"
	matter = list(DEFAULT_WALL_MATERIAL = 5000)
	ammo_type = /obj/item/ammo_casing/rifle/a556
	max_ammo = 200
	multiple_sprites = 1
	w_class = ITEM_SIZE_NORMAL
	gun_mag_icon = "mag-box"

/obj/item/ammo_magazine/scp/m249_box/empty
	initial_ammo = 0

/obj/item/ammo_magazine/scp/pkm_box
	name = "\improper PKM box magazine (7.62x54mmR)"
	desc = "A 100-round belt box for the PKM machine gun."
	icon_state = "a762"
	origin_tech = list(TECH_COMBAT = 2)
	mag_type = MAGAZINE
	caliber = "7.62x54mmR"
	matter = list(DEFAULT_WALL_MATERIAL = 3000)
	ammo_type = /obj/item/ammo_casing/rifle/a762x54
	max_ammo = 100
	multiple_sprites = 1
	w_class = ITEM_SIZE_NORMAL
	gun_mag_icon = "mag-box"

/obj/item/ammo_magazine/scp/pkm_box/empty
	initial_ammo = 0

/obj/item/ammo_magazine/scp/grach
	name = "\improper MP-443 magazine (9mm)"
	desc = "A 17-round double-stack magazine for the MP-443 Grach."
	icon_state = "9mmds"
	mag_type = MAGAZINE
	ammo_type = /obj/item/ammo_casing/pistol/c9mm
	matter = list(DEFAULT_WALL_MATERIAL = 1200)
	caliber = "9mm"
	max_ammo = 17
	multiple_sprites = 1

/obj/item/ammo_magazine/scp/grach/empty
	initial_ammo = 0

/obj/item/ammo_magazine/box/a545
	name = "ammunition box (5.45x39mm)"
	icon_state = "csla_box"
	origin_tech = list(TECH_COMBAT = 2)
	caliber = "5.45x39mm"
	matter = list(DEFAULT_WALL_MATERIAL = 2250)
	ammo_type = /obj/item/ammo_casing/rifle/a545
	max_ammo = 100
	multiple_sprites = 1
