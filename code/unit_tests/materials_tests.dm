/datum/unit_test/daedelus_material_sheets
	name = "Daedelus material sheets - material registrations"

/datum/unit_test/daedelus_material_sheets/start_test()
	var/list/material_stacks = list(
		MATERIAL_BLUESPACE = /obj/item/stack/material/bluespace,
		MATERIAL_BANANIUM = /obj/item/stack/material/bananium,
		MATERIAL_RUNITE = /obj/item/stack/material/runite,
		MATERIAL_MYTHRIL = /obj/item/stack/material/mythril,
		MATERIAL_HOT_ICE = /obj/item/stack/material/hot_ice,
		MATERIAL_SNOW = /obj/item/stack/material/snow,
		MATERIAL_RUNED_METAL = /obj/item/stack/material/runed_metal,
		MATERIAL_PAPER = /obj/item/stack/material/paperframes,
		MATERIAL_ZAUKERITE = /obj/item/stack/material/zaukerite,
		MATERIAL_GNESIS = /obj/item/stack/material/gnesis,
		MATERIAL_GNESIS_GLASS = /obj/item/stack/material/gnesis_glass,
		MATERIAL_HAUNTIUM = /obj/item/stack/material/hauntium,
		MATERIAL_MEAT = /obj/item/stack/material/meat,
		MATERIAL_PIZZA = /obj/item/stack/material/pizza,
		MATERIAL_PLASTITANIUM = /obj/item/stack/material/plastitanium,
		MATERIAL_PLASMAGLASS = /obj/item/stack/material/plasmaglass,
		MATERIAL_TITANIUM_GLASS = /obj/item/stack/material/titaniumglass,
		MATERIAL_PLASTITANIUM_GLASS = /obj/item/stack/material/plastitaniumglass,
		MATERIAL_SAND = /obj/item/stack/material/sandblock,
		MATERIAL_BRONZE = /obj/item/stack/material/bronze,
		MATERIAL_BONE_GENERIC = /obj/item/stack/material/bone
	)

	for(var/material_name in material_stacks)
		var/material/material = SSmaterials.get_material_by_name(material_name)
		if(!material)
			fail("Could not register Daedelus material [material_name].")
			return 1
		if(material.stack_type != material_stacks[material_name])
			fail("[material_name] uses [material.stack_type], expected [material_stacks[material_name]].")
			return 1

	var/material/biomass = SSmaterials.get_material_by_name(MATERIAL_BIOMASS)
	if(!biomass || biomass.stack_type)
		fail("Biomass should be registered without a sheet stack.")
		return 1

	pass("Daedelus material sheets and backing materials are registered.")
	return 1
