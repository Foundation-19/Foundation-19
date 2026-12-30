/datum/design/item/mining/AssembleDesignName()
	..()
	name = "Mining equipment design ([item_name])"

/datum/design/item/mining/jackhammer
	id = "jackhammer"
	req_tech = list(TECH_MATERIAL = 3, TECH_POWER = 2, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 500, MATERIAL_SILVER = 500)
	build_path = /obj/item/pickaxe/jackhammer
	sort_string = "KAAAA"

/datum/design/item/mining/drill
	id = "drill"
	req_tech = list(TECH_MATERIAL = 2, TECH_POWER = 3, TECH_ENGINEERING = 2)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_GLASS = 1000) //expensive, but no need for miners.
	build_path = /obj/item/pickaxe/drill
	sort_string = "KAAAB"

/datum/design/item/mining/plasmacutter
	id = "plasmacutter"
	req_tech = list(TECH_MATERIAL = 4, TECH_PHORON = 3, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 1500, MATERIAL_GLASS = 500, MATERIAL_GOLD = 500, MATERIAL_PHORON = 500)
	build_path = /obj/item/gun/energy/plasmacutter
	sort_string = "KAAAC"

/datum/design/item/mining/pick_diamond
	id = "pick_diamond"
	req_tech = list(TECH_MATERIAL = 6)
	materials = list(MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/pickaxe/diamond
	sort_string = "KAAAD"

/datum/design/item/mining/drill_diamond
	id = "drill_diamond"
	req_tech = list(TECH_MATERIAL = 6, TECH_POWER = 4, TECH_ENGINEERING = 4)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 1000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/pickaxe/diamonddrill
	sort_string = "KAAAE"

/datum/design/item/mining/depth_scanner
	desc = "Used to check spatial depth and density of rock outcroppings."
	id = "depth_scanner"
	req_tech = list(TECH_MAGNET = 2, TECH_ENGINEERING = 2, TECH_BLUESPACE = 2)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 500, MATERIAL_ALUMINIUM = 150)
	build_path = /obj/item/device/depth_scanner
	sort_string = "KAAAF"
/datum/design/item/mining/kinetic_analyzer
	desc = "A hand held tool for analyzing kinetic accelerators."
	id = "kinetic_analyzer"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/kinetic_analyzer
	sort_string = "KAAAG"

/datum/design/item/mining/ka_frame01
	id = "ka_frame01"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1)
	materials = list(MATERIAL_STEEL = 3000)
	build_path = /obj/item/gun/custom_ka/frame01
	sort_string = "KAAAH"

/datum/design/item/mining/ka_frame02
	id = "ka_frame02"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 4000)
	build_path = /obj/item/gun/custom_ka/frame02
	sort_string = "KAAAI"

/datum/design/item/mining/ka_frame03
	id = "ka_frame03"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_SILVER = 2000)
	build_path = /obj/item/gun/custom_ka/frame03
	sort_string = "KAAAJ"

/datum/design/item/mining/ka_frame04
	id = "ka_frame04"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_SILVER = 2000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/gun/custom_ka/frame04
	sort_string = "KAAAK"

/datum/design/item/mining/ka_frame05
	id = "ka_frame05"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_SILVER = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/gun/custom_ka/frame05
	sort_string = "KAAAL"

/datum/design/item/mining/ka_frameA
	id = "ka_frameA"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/gun/custom_ka/frameA
	sort_string = "KAAAM"

/datum/design/item/mining/ka_frameB
	id = "ka_frameB"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	materials = list(MATERIAL_STEEL = 7000, MATERIAL_SILVER = 4000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/gun/custom_ka/frameB
	sort_string = "KAAAN"

/datum/design/item/mining/ka_frameC
	id = "ka_frameC"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 5)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/gun/custom_ka/frameC
	sort_string = "KAAAO"

/datum/design/item/mining/ka_frameD
	id = "ka_frameD"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	materials = list(MATERIAL_STEEL = 7000, MATERIAL_SILVER = 5000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/gun/custom_ka/frameD
	sort_string = "KAAAP"

/datum/design/item/mining/ka_frameE
	id = "ka_frameE"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 6)
	materials = list(MATERIAL_STEEL = 7000, MATERIAL_SILVER = 5000, MATERIAL_DIAMOND = 4000)
	build_path = /obj/item/gun/custom_ka/frameE
	sort_string = "KAAAQ"

/datum/design/item/mining/ka_frameF
	id = "ka_frameF"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 3)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_SILVER = 3000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/gun/custom_ka/frameF
	sort_string = "KAAAR"

/datum/design/item/mining/ka_cell01
	id = "ka_cell01"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 1, TECH_POWER = 1)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 1000)
	build_path = /obj/item/custom_ka_upgrade/cells/cell01
	sort_string = "KAAAS"

/datum/design/item/mining/ka_cell02
	id = "ka_cell02"
	req_tech = list(TECH_MATERIAL = 3, TECH_ENGINEERING = 1, TECH_MAGNET = 1, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 1000, MATERIAL_SILVER = 1000)
	build_path = /obj/item/custom_ka_upgrade/cells/cell02
	sort_string = "KAAAT"

/datum/design/item/mining/ka_cell03
	id = "ka_cell03"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_MAGNET = 2, TECH_POWER = 3)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 3000, MATERIAL_SILVER = 3000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/cells/cell03
	sort_string = "KAAAU"

/datum/design/item/mining/ka_cell04
	id = "ka_cell04"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 4, TECH_MAGNET = 3, TECH_POWER = 5)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 3000, MATERIAL_SILVER = 3000, MATERIAL_GOLD = 1000, MATERIAL_URANIUM = 5000)
	build_path = /obj/item/custom_ka_upgrade/cells/cell04
	sort_string = "KAAAV"

/datum/design/item/mining/ka_cell05
	id = "ka_cell05"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 5, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 3000, MATERIAL_SILVER = 3000, MATERIAL_GOLD = 1000, MATERIAL_URANIUM = 5000)
	build_path = /obj/item/custom_ka_upgrade/cells/cell05
	sort_string = "KAAAW"

/datum/design/item/mining/ka_cellinertia
	id = "ka_cellinertia"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 5, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_GLASS = 4000, MATERIAL_SILVER = 4000, MATERIAL_GOLD = 4000, MATERIAL_URANIUM = 5000)
	build_path = /obj/item/custom_ka_upgrade/cells/inertia_charging
	sort_string = "KAAAX"

/datum/design/item/mining/ka_cellphoron
	id = "ka_cellphoron"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 5, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_GLASS = 4000, MATERIAL_SILVER = 5000, MATERIAL_GOLD = 5000, MATERIAL_PHORON = 4000)
	build_path = /obj/item/custom_ka_upgrade/cells/loader
	sort_string = "KAAAY"

/datum/design/item/mining/ka_celluranium
	id = "ka_celluranium"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 5, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_GLASS = 4000, MATERIAL_SILVER = 7000, MATERIAL_GOLD = 7000, MATERIAL_URANIUM = 3000)
	build_path = /obj/item/custom_ka_upgrade/cells/loader/uranium
	sort_string = "KAAAZ"

/datum/design/item/mining/ka_cellhydrogen
	id = "ka_cellhydrogen"
	req_tech = list(TECH_MATERIAL = 5, TECH_ENGINEERING = 6, TECH_MAGNET = 5, TECH_POWER = 5, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_GLASS = 4000, MATERIAL_SILVER = 4000, MATERIAL_GOLD = 4000, MATERIAL_URANIUM = 2000)
	build_path = /obj/item/custom_ka_upgrade/cells/loader/hydrogen
	sort_string = "KAABA"

/datum/design/item/mining/ka_barrel01
	id = "ka_barrel01"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 1, TECH_PHORON = 2)
	materials = list(MATERIAL_STEEL = 2000, MATERIAL_GLASS = 2000, MATERIAL_URANIUM = 500)
	build_path = /obj/item/custom_ka_upgrade/barrels/barrel01
	sort_string = "KAABB"

/datum/design/item/mining/ka_barrel02
	id = "ka_barrel02"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 3, TECH_PHORON = 2)
	materials = list(MATERIAL_STEEL = 3000, MATERIAL_GLASS = 2000, MATERIAL_URANIUM = 500)
	build_path = /obj/item/custom_ka_upgrade/barrels/barrel02
	sort_string = "KAABC"

/datum/design/item/mining/ka_barrel03
	id = "ka_barrel03"
	req_tech = list(TECH_MATERIAL = 4, TECH_ENGINEERING = 3, TECH_MAGNET = 3, TECH_PHORON = 3)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 2000, MATERIAL_URANIUM = 1000)
	build_path = /obj/item/custom_ka_upgrade/barrels/barrel03
	sort_string = "KAABD"

/datum/design/item/mining/ka_barrel04
	id = "ka_barrel04"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 3, TECH_MAGNET = 5, TECH_PHORON = 4)
	materials = list(MATERIAL_STEEL = 5000, MATERIAL_GLASS = 3000, MATERIAL_GOLD = 3000, MATERIAL_URANIUM = 3000, MATERIAL_DIAMOND = 1000)
	build_path = /obj/item/custom_ka_upgrade/barrels/barrel04
	sort_string = "KAABE"

/datum/design/item/mining/ka_barrel05
	id = "ka_barrel05"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_MAGNET = 6, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 6000, MATERIAL_GLASS = 4000, MATERIAL_GOLD = 4000, MATERIAL_URANIUM = 4000, MATERIAL_DIAMOND = 2000)
	build_path = /obj/item/custom_ka_upgrade/barrels/barrel05
	sort_string = "KAABF"

/datum/design/item/mining/ka_barrel02_alt
	id = "ka_barrel02_alt"
	req_tech = list(TECH_MATERIAL = 1, TECH_ENGINEERING = 1, TECH_MAGNET = 3, TECH_PHORON = 2)
	materials = list(MATERIAL_STEEL = 4000, MATERIAL_GLASS = 3000, MATERIAL_URANIUM = 600)
	build_path = /obj/item/custom_ka_upgrade/barrels/barrel02_alt
	sort_string = "KAABG"

/datum/design/item/mining/ka_barrelphoron
	id = "ka_barrelphoron"
	req_tech = list(TECH_MATERIAL = 6, TECH_ENGINEERING = 5, TECH_MAGNET = 6, TECH_PHORON = 5)
	materials = list(MATERIAL_STEEL = 8000, MATERIAL_GLASS = 6000, MATERIAL_GOLD = 6000, MATERIAL_PHORON = 6000, MATERIAL_DIAMOND = 3000)
	build_path = /obj/item/custom_ka_upgrade/barrels/phoron
	sort_string = "KAABH"

/datum/design/item/mining/ka_upgrade01
	id = "ka_upgrade01"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/damage
	sort_string = "KAABI"

/datum/design/item/mining/ka_upgrade02
	id = "ka_upgrade02"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/firerate
	sort_string = "KAABJ"

/datum/design/item/mining/ka_upgrade03
	id = "ka_upgrade03"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/effeciency
	sort_string = "KAABK"

/datum/design/item/mining/ka_upgrade04
	id = "ka_upgrade04"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/recoil
	sort_string = "KAABL"

/datum/design/item/mining/ka_upgrade05
	id = "ka_upgrade05"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/focusing
	sort_string = "KAABM"

/datum/design/item/mining/ka_upgrade06
	id = "ka_upgrade06"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/capacity
	sort_string = "KAABN"

/datum/design/item/mining/ka_upgrade07
	id = "ka_upgrade07"
	req_tech = list(TECH_POWER = 4, TECH_MAGNET = 4, TECH_DATA = 4)
	materials = list(MATERIAL_STEEL = 1000, MATERIAL_GLASS = 2000, MATERIAL_GOLD = 1000)
	build_path = /obj/item/custom_ka_upgrade/upgrade_chips/explosive
	sort_string = "KAABO"
