/datum/design/item/weapon/AssembleDesignName()
	..()
	name = "Weapon prototype ([item_name])"

/datum/design/item/weapon/AssembleDesignDesc()
	if(!desc)
		if(build_path)
			var/obj/item/I = build_path
			desc = initial(I.desc)
		..()

/datum/design/item/weapon/chemsprayer
	desc = "An advanced chem spraying device."
	id = "chemsprayer"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_BIO = 2)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/reagent_containers/spray/chemsprayer
	sort_string = "TAAAA"

/datum/design/item/weapon/rapidsyringe
	id = "rapidsyringe"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_ENGINEERING = 3, TECH_BIO = 2)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/gun/launcher/syringe/rapid
	sort_string = "TAAAB"

/datum/design/item/weapon/temp_gun
	desc = "A gun that shoots high-powered glass-encased energy temperature bullets."
	id = "temp_gun"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 4, TECH_POWER = 3, TECH_MAGNET = 2)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 500, MATERIAL_SILVER = 3000)
	build_path = /obj/item/gun/energy/temperature
	sort_string = "TAAAC"

/datum/design/item/weapon/large_grenade
	id = "large_Grenade"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/grenade/chem_grenade/large
	sort_string = "TABAA"

/datum/design/item/weapon/anti_photon
	id = "anti_photon"
	req_tech = list(TECH_BLUESPACE = 4, TECH_MATERIAL = 4)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/grenade/anti_photon
	sort_string = "TABAB"

/datum/design/item/weapon/flora_gun
	id = "flora_gun"
	req_tech = list(TECH_MATERIAL = 2, TECH_BIO = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 500, MATERIAL_URANIUM = 500)
	build_path = /obj/item/gun/energy/floragun
	sort_string = "TACAA"

/datum/design/item/weapon/advancedflash
	id = "advancedflash"
	req_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 2)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 2000, MATERIAL_SILVER = 500)
	build_path = /obj/item/device/flash/advanced
	sort_string = "TADAA"

/datum/design/item/weapon/stunrevolver
	id = "stunrevolver"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 2)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/gun/energy/stunrevolver
	sort_string = "TADAB"

/datum/design/item/weapon/stunrifle
	id = "stun_rifle"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 1000, MATERIAL_SILVER = 500)
	build_path = /obj/item/gun/energy/stunrevolver/rifle
	sort_string = "TADAC"

/datum/design/item/weapon/confuseray
	id = "confuseray"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/gun/energy/confuseray
	sort_string = "TADAD"

/datum/design/item/weapon/lasercannon
	desc = "The lasing medium of this prototype is enclosed in a tube lined with uranium-235 and subjected to high neutron flux in a nuclear reactor core."
	id = "lasercannon"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 10000, MATERIAL_GLASS = 1000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/energy/lasercannon
	sort_string = "TAEAB"

/datum/design/item/weapon/xraypistol
	id = "xraypistol"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 2)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 500, MATERIAL_URANIUM = 500)
	build_path = /obj/item/gun/energy/xray/pistol
	sort_string = "TAFAA"

/datum/design/item/weapon/xrayrifle
	id = "xrayrifle"
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 2)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000, MATERIAL_URANIUM = 1000)
	build_path = /obj/item/gun/energy/xray
	sort_string = "TAFAB"

/datum/design/item/weapon/grenadelauncher
	id = "grenadelauncher"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/gun/launcher/grenade
	sort_string = "TAGAA"

/datum/design/item/weapon/flechette
	id = "flechette"
	req_tech = list(TECH_COMBAT = 8, TECH_MATERIAL = 4, TECH_MAGNET = 4)
	materials = list(MATERIAL_STEEL = 8000, MATERIAL_GOLD = 4000, MATERIAL_SILVER = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/magnetic/railgun/flechette
	sort_string = "TAHAA"

/datum/design/item/weapon/phoronpistol
	id = "ppistol"
	req_tech = list(TECH_COMBAT = 5, TECH_PHORON = 4)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 3000)
	build_path = /obj/item/gun/energy/toxgun
	sort_string = "TAJAA"

/datum/design/item/weapon/decloner
	id = "decloner"
	req_tech = list(TECH_COMBAT = 8, TECH_MATERIAL = 7, TECH_BIO = 5, TECH_POWER = 6)
	materials = list(MATERIAL_GOLD = 5000,MATERIAL_URANIUM = 10000)
	chemicals = list(/datum/reagent/unstable_mutagen = 40)
	build_path = /obj/item/gun/energy/decloner
	sort_string = "TAJAB"

/datum/design/item/weapon/pistol
	id = "hpistol"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_SILVER = 3000)
	build_path = /obj/item/gun/projectile/pistol/magnum_pistol
	sort_string = "TAPAA"

/datum/design/item/weapon/sec_smg
	id = "sec_smg"
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 8000, MATERIAL_SILVER = 2000, MATERIAL_DIAMOND = 1500)
	build_path = /obj/item/gun/projectile/automatic/sec_smg
	sort_string = "TAPAA"

/datum/design/item/weapon/smg
	id = "smg"
	req_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 4)
	materials = list(MATERIAL_STEEL = 8000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/projectile/automatic
	sort_string = "TAPAB"

/datum/design/item/weapon/bullpup
	id = "bullpup"
	req_tech = list(TECH_COMBAT = 8, TECH_MATERIAL = 5)
	materials = list(MATERIAL_STEEL = 10000, MATERIAL_SILVER = 5000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/gun/projectile/automatic/bullpup_rifle
	sort_string = "TAPAC"

/datum/design/item/weapon/sniper
	id = "sniper"
	req_tech = list(TECH_COMBAT = 8, TECH_MATERIAL = 5)
	materials = list(MATERIAL_STEEL = 10000, MATERIAL_SILVER = 5000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/gun/projectile/automatic/semistrip
	sort_string = "TAPAB"

/datum/design/item/weapon/ammunition/AssembleDesignName()
	..()
	name = "Ammunition prototype ([item_name])"

/datum/design/item/weapon/ammunition/ammo_small
	id = "ammo_small"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 1250, MATERIAL_SILVER = 100)
	build_path = /obj/item/ammo_magazine/magnum
	sort_string = "TBAAA"

/datum/design/item/weapon/ammunition/ammo_flechette
	id = "ammo_flechette"
	desc = "A high capacity magazine of armor piercing flechette."
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 4)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_SILVER = 500, MATERIAL_DIAMOND = 200)
	build_path = /obj/item/ammo_magazine/proto_smg
	sort_string = "TBAAB"

/datum/design/item/weapon/ammunition/ammo_sec
	id = "ammo_sec"
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_SILVER = 500, MATERIAL_DIAMOND = 200)
	build_path = /obj/item/ammo_magazine/smg_top
	sort_string = "TBAAH"

/datum/design/item/weapon/ammunition/ammo_bullpup
	id = "ammo_bullpup"
	req_tech = list(TECH_COMBAT = 8, TECH_MATERIAL = 5)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_SILVER = 750, MATERIAL_DIAMOND = 300)
	build_path = /obj/item/ammo_magazine/mil_rifle
	sort_string = "TBAAI"

/datum/design/item/weapon/ammunition/stunshell
	desc = "A stunning shell for a shotgun."
	id = "stunshell"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/ammo_casing/shotgun/stunshell
	sort_string = "TBAAC"

/datum/design/item/weapon/ammunition/ammo_emp_small
	name = "haywire 7mm"
	id = "ammo_emp_small"
	desc = "A box of small pistol rounds with integrated EMP charges."
	materials = list(MATERIAL_STEEL = 2500, MATERIAL_URANIUM = 750)
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	build_path = /obj/item/ammo_magazine/box/emp/smallpistol
	sort_string = "TBAAD"

/datum/design/item/weapon/ammunition/ammo_emp_pistol
	name = "haywire 10mm"
	id = "ammo_emp_pistol"
	desc = "A box of pistol rounds fitted with integrated EMP charges."
	materials = list(MATERIAL_STEEL = 2500, MATERIAL_URANIUM = 750)
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	build_path = /obj/item/ammo_magazine/box/emp/pistol
	sort_string = "TBAAF"

/datum/design/item/weapon/ammunition/ammo_emp_slug
	id = "ammo_emp_slug"
	desc = "A shotgun slug with an integrated EMP charge."
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_URANIUM = 1000)
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3)
	build_path = /obj/item/ammo_casing/shotgun/emp
	sort_string = "TBAAG"

/datum/design/item/weapon/modular_firing_pin
	id = "modular_firing_pin"
	req_tech = list(TECH_MATERIAL = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 500)
	build_path = /obj/item/firing_pin
	sort_string = "WZAAA"

/datum/design/item/weapon/modular_firing_pin_away
	id = "modular_firing_pin_away"
	req_tech = list(TECH_MATERIAL = 2, TECH_COMBAT = 2)
	materials = list(MATERIAL_STEEL = 1000)
	build_path = /obj/item/firing_pin/away_site
	sort_string = "WZAAB"

/datum/design/item/weapon/modular_firing_pin_access
	id = "modular_firing_pin_access"
	req_tech = list(TECH_MATERIAL = 3, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 500)
	build_path = /obj/item/firing_pin/access
	sort_string = "WZAAC"

/datum/design/item/weapon/modular_small
	id = "modular_small"
	req_tech = list(TECH_MATERIAL = 1)
	materials = list(MATERIAL_STEEL = 2000)
	build_path = /obj/item/laser_assembly
	sort_string = "WZAAD"

/datum/design/item/weapon/modular_medium
	id = "modular_medium"
	req_tech = list(TECH_MATERIAL = 1)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/laser_assembly/medium
	sort_string = "WZAAE"

/datum/design/item/weapon/modular_large
	id = "modular_large"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_STEEL = 8000)
	build_path = /obj/item/laser_assembly/large
	sort_string = "WZAAF"

/datum/design/item/weapon/modular_cap_cap
	id = "modular_cap_cap"
	req_tech = list(TECH_POWER = 2, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_STEEL = 1000)
	build_path = /obj/item/laser_components/capacitor
	sort_string = "WZAAG"

/datum/design/item/weapon/modular_cap_starch
	id = "modular_cap_starch"
	req_tech = list(TECH_ENGINEERING = 2)
	materials = list(MATERIAL_STEEL = 1000)
	build_path = /obj/item/laser_components/capacitor/potato
	sort_string = "WZAAH"

/datum/design/item/weapon/modular_cap_reinforced
	id = "modular_cap_reinforced"
	req_tech = list(TECH_POWER = 5, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/laser_components/capacitor/reinforced
	sort_string = "WZAAI"

/datum/design/item/weapon/modular_cap_highcap
	id = "modular_cap_highcap"
	req_tech = list(TECH_POWER = 3, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 500)
	build_path = /obj/item/laser_components/capacitor/highcap
	sort_string = "WZAAJ"

/datum/design/item/weapon/modular_cap_highpower
	id = "modular_cap_highpower"
	req_tech = list(TECH_POWER = 3, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 500)
	build_path = /obj/item/laser_components/capacitor/highpower
	sort_string = "WZAAK"

/datum/design/item/weapon/modular_cap_nuclear
	id = "modular_cap_nuclear"
	req_tech = list(TECH_POWER = 5, TECH_ENGINEERING = 5)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_URANIUM = 1000)
	build_path = /obj/item/laser_components/capacitor/nuclear
	sort_string = "WZAAL"

/datum/design/item/weapon/modular_cap_teranium
	id = "modular_cap_teranium"
	req_tech = list(TECH_POWER = 6, TECH_ENGINEERING = 4, TECH_MAGNET = 6)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 1000, MATERIAL_GOLD = 500)
	build_path = /obj/item/laser_components/capacitor/teranium
	sort_string = "WZAAM"

/datum/design/item/weapon/modular_cap_phoron
	id = "modular_cap_phoron"
	req_tech = list(TECH_POWER = 7, TECH_ENGINEERING = 5, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_PHORON = 3000, MATERIAL_URANIUM = 500)
	build_path = /obj/item/laser_components/capacitor/phoron
	sort_string = "WZAAN"

/datum/design/item/weapon/modular_cap_bluespace
	id = "modular_cap_bluespace"
	req_tech = list(TECH_POWER = 7, TECH_ENGINEERING = 7, TECH_PHORON = 6, TECH_BLUESPACE = 5)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_PHORON = 3000, MATERIAL_SILVER = 500, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/laser_components/capacitor/bluespace
	sort_string = "WZAAO"

/datum/design/item/weapon/modular_lens
	id = "modular_lens"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 500, MATERIAL_GLASS = 2000)
	build_path = /obj/item/laser_components/focusing_lens
	sort_string = "WZAAP"

/datum/design/item/weapon/modular_lens_splitter
	id = "modular_lens_splitter"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 750, MATERIAL_GLASS = 2000)
	build_path = /obj/item/laser_components/focusing_lens/shotgun
	sort_string = "WZAAQ"

/datum/design/item/weapon/modular_lens_precise
	id = "modular_lens_precise"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 750, MATERIAL_GLASS = 2000)
	build_path = /obj/item/laser_components/focusing_lens/sniper
	sort_string = "WZAAR"

/datum/design/item/weapon/modular_lens_reinforced
	id = "modular_lens_reinforced"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/laser_components/focusing_lens/strong
	sort_string = "WZAAS"

/datum/design/item/weapon/modular_mod_silencer
	id = "modular_mod_silencer"
	req_tech = list(TECH_MATERIAL = 2, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_STEEL = 2000)
	build_path = /obj/item/laser_components/modifier/silencer
	sort_string = "WZAAT"

/datum/design/item/weapon/modular_mod_aeg
	id = "modular_mod_aeg"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 5, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000, MATERIAL_URANIUM = 500)
	build_path = /obj/item/laser_components/modifier/aeg
	sort_string = "WZAAU"

/datum/design/item/weapon/modular_mod_surge
	id = "modular_mod_surge"
	req_tech = list(TECH_MATERIAL = 5, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/laser_components/modifier/surge
	sort_string = "WZAAV"

/datum/design/item/weapon/modular_mod_repeater
	id = "modular_mod_repeater"
	req_tech = list(TECH_MATERIAL = 5, TECH_COMBAT = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/laser_components/modifier/repeater
	sort_string = "WZAAW"

/datum/design/item/weapon/modular_mod_aux
	id = "modular_mod_aux"
	req_tech = list(TECH_MATERIAL = 5, TECH_COMBAT = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/laser_components/modifier/auxiliarycap
	sort_string = "WZAAX"

/datum/design/item/weapon/modular_mod_overcharge
	id = "modular_mod_overcharge"
	req_tech = list(TECH_MATERIAL = 5, TECH_COMBAT = 4, TECH_POWER = 4)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/laser_components/modifier/overcharge
	sort_string = "WZAAY"

/datum/design/item/weapon/modular_mod_gatling
	id = "modular_mod_gatling"
	req_tech = list(TECH_COMBAT = 6, TECH_PHORON = 5, TECH_MATERIAL = 6, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 750, MATERIAL_GLASS = 3000, MATERIAL_PHORON = 2000, MATERIAL_SILVER = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/laser_components/modifier/gatling
	sort_string = "WZAAZ"

/datum/design/item/weapon/modular_mod_scope
	id = "modular_mod_scope"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 500)
	build_path = /obj/item/laser_components/modifier/scope
	sort_string = "WZABA"

/datum/design/item/weapon/modular_mod_barrel
	id = "modular_mod_barrel"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/laser_components/modifier/barrel
	sort_string = "WZABB"

/datum/design/item/weapon/modular_mod_barrel_nano
	id = "modular_mod_barrel_nano"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 5000)
	build_path = /obj/item/laser_components/modifier/barrel/nano
	sort_string = "WZABC"

/datum/design/item/weapon/modular_mod_vents
	id = "modular_mod_vents"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/laser_components/modifier/vents
	sort_string = "WZABD"

/datum/design/item/weapon/modular_mod_stock
	id = "modular_mod_stock"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/laser_components/modifier/stock
	sort_string = "WZABE"

/datum/design/item/weapon/modular_mod_stock_gyro
	id = "modular_mod_stock_gyro"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 5000)
	build_path = /obj/item/laser_components/modifier/stock/gyro
	sort_string = "WZABF"

/datum/design/item/weapon/modular_mod_bayonet
	id = "modular_mod_bayonet"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/laser_components/modifier/bayonet
	sort_string = "WZABG"

/datum/design/item/weapon/modular_mod_ebayonet
	id = "modular_mod_ebayonet"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2, TECH_POWER = 2)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_SILVER = 500, MATERIAL_PHORON = 500)
	build_path = /obj/item/laser_components/modifier/ebayonet
	sort_string = "WZABH"

/datum/design/item/weapon/modular_mod_grip
	id = "modular_mod_grip"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/laser_components/modifier/grip
	sort_string = "WZABI"

/datum/design/item/weapon/modular_mod_grip_mk2
	id = "modular_mod_grip_mk2"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3)
	materials = list(MATERIAL_STEEL = 5000)
	build_path = /obj/item/laser_components/modifier/grip/improved
	sort_string = "WZABJ"

/datum/design/item/weapon/modular_mod_laser
	id = "modular_mod_laser"
	req_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 750, MATERIAL_GLASS = 500, MATERIAL_PHORON = 1000)
	build_path = /obj/item/laser_components/modulator
	sort_string = "WZABK"

/datum/design/item/weapon/modular_mod_taser
	id = "modular_mod_taser"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 2)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/laser_components/modulator/taser
	sort_string = "WZABL"

/datum/design/item/weapon/modular_mod_tesla
	id = "modular_mod_tesla"
	req_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 6, TECH_POWER = 4)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_SILVER = 1000, MATERIAL_PHORON = 2000)
	build_path = /obj/item/laser_components/modulator/tesla
	sort_string = "WZABM"

/datum/design/item/weapon/modular_mod_pulse
	id = "modular_mod_pulse"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 4, TECH_POWER = 4)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 1500)
	build_path = /obj/item/laser_components/modulator/pulse
	sort_string = "WZABN"

/datum/design/item/weapon/modular_mod_xray
	id = "modular_mod_xray"
	req_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 4, TECH_POWER = 4)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 1500)
	build_path = /obj/item/laser_components/modulator/xray
	sort_string = "WZABO"

/datum/design/item/weapon/modular_mod_ion
	id = "modular_mod_ion"
	req_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 3, TECH_POWER = 5)
	materials = list(MATERIAL_STEEL = 750, MATERIAL_GLASS = 500, MATERIAL_PHORON = 2000)
	build_path = /obj/item/laser_components/modulator/ion
	sort_string = "WZABP"

/datum/design/item/weapon/modular_mod_soma
	id = "modular_mod_soma"
	req_tech = list(TECH_MATERIAL = 2, TECH_BIO = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 250, MATERIAL_URANIUM = 250)
	build_path = /obj/item/laser_components/modulator/floramut
	sort_string = "WZABQ"

/datum/design/item/weapon/modular_mod_beta
	id = "modular_mod_beta"
	req_tech = list(TECH_MATERIAL = 2, TECH_BIO = 3, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 250, MATERIAL_URANIUM = 250)
	build_path = /obj/item/laser_components/modulator/floramut2
	sort_string = "WZABR"

/datum/design/item/weapon/modular_mod_mindflayer
	id = "modular_mod_mindflayer"
	req_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 4, TECH_POWER = 4)
	materials = list(MATERIAL_STEEL = 2500, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 1500)
	build_path = /obj/item/laser_components/modulator/mindflayer
	sort_string = "WZABS"

/datum/design/item/weapon/modular_mod_decloner
	id = "modular_mod_decloner"
	req_tech = list(TECH_COMBAT = 5, TECH_PHORON = 4)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 3000)
	build_path = /obj/item/laser_components/modulator/decloner
	sort_string = "WZABT"

/datum/design/item/weapon/modular_mod_ebow
	id = "modular_mod_ebow"
	req_tech = list(TECH_COMBAT = 5, TECH_PHORON = 4, TECH_ESOTERIC = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 3000)
	build_path = /obj/item/laser_components/modulator/ebow
	sort_string = "WZABU"

/datum/design/item/weapon/modular_mod_tox
	id = "modular_mod_tox"
	req_tech = list(TECH_COMBAT = 4, TECH_PHORON = 3)
	materials = list(MATERIAL_STEEL = 2500, MATERIAL_GLASS = 1000, MATERIAL_PHORON = 2000)
	build_path = /obj/item/laser_components/modulator/tox
	sort_string = "WZABV"
