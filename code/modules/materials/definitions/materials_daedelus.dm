/material/bluespace
	name = MATERIAL_BLUESPACE
	use_name = "bluespace"
	sheet_singular_name = "crystal"
	sheet_plural_name = "crystals"
	stack_type = /obj/item/stack/material/bluespace
	icon_colour = "#4e7dff"
	opacity = 0.2
	integrity = 75
	hardness = MATERIAL_RIGID
	weight = 16
	value = 15

/material/bluespace/generate_recipes(reinforce_material)
	return list()

/material/bananium
	name = MATERIAL_BANANIUM
	stack_type = /obj/item/stack/material/bananium
	icon_colour = "#ffff00"
	integrity = 100
	weight = 18
	hardness = MATERIAL_FLEXIBLE
	brute_armor = 2
	burn_armor = 0.2
	value = 200

/material/runite
	name = MATERIAL_RUNITE
	stack_type = /obj/item/stack/material/runite
	icon_colour = "#3f9995"
	integrity = 195
	weight = 26
	hardness = MATERIAL_VERY_HARD
	brute_armor = 1.5
	burn_armor = 1.5
	value = 30

/material/biomass
	name = MATERIAL_BIOMASS
	stack_type = null
	icon_colour = "#735b4d"
	integrity = 120
	weight = 16
	value = 100

/material/mythril
	name = MATERIAL_MYTHRIL
	stack_type = /obj/item/stack/material/mythril
	icon_colour = "#f2d5d7"
	integrity = 225
	weight = 24
	hardness = MATERIAL_VERY_HARD
	brute_armor = 1.3
	burn_armor = 1.3
	value = 75

/material/hot_ice
	name = MATERIAL_HOT_ICE
	stack_type = /obj/item/stack/material/hot_ice
	icon_colour = "#88cdf1"
	opacity = 0.4
	flags = MATERIAL_BRITTLE
	integrity = 60
	weight = 12
	hardness = MATERIAL_RIGID
	value = 20

/material/hot_ice/generate_recipes(reinforce_material)
	return list()

/material/snow
	name = MATERIAL_SNOW
	sheet_singular_name = "block"
	sheet_plural_name = "blocks"
	stack_type = /obj/item/stack/material/snow
	icon_colour = "#ffffff"
	integrity = 25
	weight = 5
	hardness = MATERIAL_FLEXIBLE
	brute_armor = 8
	burn_armor = 8
	value = 0

/material/snow/generate_recipes(reinforce_material)
	return list()

/material/runedmetal
	name = MATERIAL_RUNED_METAL
	stack_type = /obj/item/stack/material/runed_metal
	wall_icon = 'icons/turf/walls/cult_wall.dmi'
	icon_base = "cult"
	icon_colour = "#3c3434"
	integrity = 150
	weight = 20
	hardness = MATERIAL_HARD
	brute_armor = 1.7
	burn_armor = 1.3
	value = 0

/material/runedmetal/generate_recipes(reinforce_material)
	return list()

/material/paper
	name = MATERIAL_PAPER
	use_name = "paper"
	sheet_singular_name = "frame"
	sheet_plural_name = "frames"
	stack_type = /obj/item/stack/material/paperframes
	icon_colour = "#e5dcd5"
	flags = MATERIAL_BRITTLE
	ignition_point = T0C + 300
	integrity = 20
	weight = 2
	hardness = MATERIAL_FLEXIBLE
	value = 0

/material/paper/generate_recipes(reinforce_material)
	return list()

/material/zaukerite
	name = MATERIAL_ZAUKERITE
	sheet_singular_name = "crystal"
	sheet_plural_name = "crystals"
	stack_type = /obj/item/stack/material/zaukerite
	icon_colour = "#0d0d0d"
	integrity = 175
	weight = 20
	hardness = MATERIAL_RIGID
	brute_armor = 2.2
	burn_armor = 20
	value = 45

/material/zaukerite/generate_recipes(reinforce_material)
	return list()

/material/gnesis
	name = MATERIAL_GNESIS
	use_name = "gnesis"
	sheet_singular_name = "wafer"
	sheet_plural_name = "wafers"
	stack_type = /obj/item/stack/material/gnesis
	icon_colour = "#1bdebd"
	integrity = 30
	weight = 20
	hardness = MATERIAL_RIGID
	brute_armor = 2
	burn_armor = 2
	value = 5000

/material/gnesis_glass
	name = MATERIAL_GNESIS_GLASS
	display_name = "translucent gnesis"
	use_name = "translucent gnesis"
	sheet_singular_name = "wafer"
	sheet_plural_name = "wafers"
	stack_type = /obj/item/stack/material/gnesis_glass
	icon_colour = "#1bdebd"
	opacity = 0.4
	integrity = 15
	weight = 16
	hardness = MATERIAL_RIGID
	value = 5000

/material/hauntium
	name = MATERIAL_HAUNTIUM
	use_name = "haunted"
	stack_type = /obj/item/stack/material/hauntium
	icon_colour = "#eeeeee"
	opacity = 0.4
	integrity = 150
	weight = 20
	hardness = MATERIAL_HARD
	brute_armor = 1.8
	burn_armor = 2
	value = 5

/material/hauntium/generate_recipes(reinforce_material)
	return list()

/material/meat
	name = MATERIAL_MEAT
	use_name = "meat"
	stack_type = /obj/item/stack/material/meat
	icon_colour = "#d64343"
	integrity = 105
	weight = 14
	hardness = MATERIAL_FLEXIBLE
	brute_armor = 6.7
	burn_armor = 2
	value = 5

/material/pizza
	name = MATERIAL_PIZZA
	display_name = "pizza"
	use_name = "pepperoni"
	sheet_singular_name = "sheetzza"
	sheet_plural_name = "sheetzzas"
	stack_type = /obj/item/stack/material/pizza
	icon_colour = "#ff9f23"
	integrity = 105
	weight = 14
	hardness = MATERIAL_FLEXIBLE
	brute_armor = 6.7
	burn_armor = 2
	value = 5

/material/alloy

/material/alloy/plastitanium
	name = MATERIAL_PLASTITANIUM
	stack_type = /obj/item/stack/material/plastitanium
	alloy_product = TRUE
	alloy_materials = list(MATERIAL_TITANIUM = 2500, MATERIAL_PHORON = 2500)
	icon_colour = "#3a313a"
	integrity = 195
	weight = 18
	hardness = MATERIAL_RIGID
	brute_armor = 1.8
	burn_armor = 1.3
	value = 50

/material/alloy/plasmaglass
	name = MATERIAL_PLASMAGLASS
	use_name = "plasma glass"
	stack_type = /obj/item/stack/material/plasmaglass
	alloy_product = TRUE
	alloy_materials = list(MATERIAL_GLASS = 2500, MATERIAL_PHORON = 1250)
	icon_colour = "#ff80f4"
	opacity = 0.4
	integrity = 75
	weight = 14
	hardness = MATERIAL_RIGID
	brute_armor = 2.5
	burn_armor = 0.5
	value = 110

/material/alloy/titaniumglass
	name = MATERIAL_TITANIUM_GLASS
	use_name = "titanium glass"
	stack_type = /obj/item/stack/material/titaniumglass
	alloy_product = TRUE
	alloy_materials = list(MATERIAL_GLASS = 2500, MATERIAL_TITANIUM = 1250)
	icon_colour = "#cfbee0"
	opacity = 0.4
	integrity = 100
	weight = 14
	hardness = MATERIAL_RIGID
	brute_armor = 1.7
	burn_armor = 2.5
	value = 100

/material/alloy/plastitaniumglass
	name = MATERIAL_PLASTITANIUM_GLASS
	use_name = "plastitanium glass"
	stack_type = /obj/item/stack/material/plastitaniumglass
	alloy_product = TRUE
	alloy_materials = list(MATERIAL_GLASS = 2500, MATERIAL_PLASTITANIUM = 1250)
	icon_colour = "#5d3369"
	opacity = 0.4
	integrity = 165
	weight = 15
	hardness = MATERIAL_RIGID
	brute_armor = 1.7
	burn_armor = 1
	value = 120
