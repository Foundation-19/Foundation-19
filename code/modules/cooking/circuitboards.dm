// Circuitboards for the Aurora-style cooking appliances.
/obj/item/stock_parts/circuitboard/appliance/stove
	name = T_BOARD("stove")
	build_path = /obj/machinery/appliance/cooker/stove
	board_type = "machine"
	origin_tech = list(TECH_BIO = 2, TECH_ENGINEERING = 2)
	req_components = list(
		/obj/item/stock_parts/capacitor = 3,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/matter_bin = 2)
	additional_spawn_components = list(
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)

/obj/item/stock_parts/circuitboard/appliance/oven
	name = T_BOARD("oven")
	build_path = /obj/machinery/appliance/cooker/oven
	board_type = "machine"
	origin_tech = list(TECH_BIO = 2, TECH_ENGINEERING = 2)
	req_components = list(
		/obj/item/stock_parts/capacitor = 3,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/matter_bin = 2)
	additional_spawn_components = list(
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)

/obj/item/stock_parts/circuitboard/appliance/microwave
	name = T_BOARD("microwave")
	build_path = /obj/machinery/appliance/cooker/microwave
	board_type = "machine"
	origin_tech = list(TECH_BIO = 2, TECH_ENGINEERING = 2)
	req_components = list(
		/obj/item/stock_parts/capacitor = 3,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/matter_bin = 2)
	additional_spawn_components = list(
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)

/obj/item/stock_parts/circuitboard/appliance/grill
	name = T_BOARD("grill")
	build_path = /obj/machinery/appliance/cooker/grill
	board_type = "machine"
	origin_tech = list(TECH_BIO = 1, TECH_ENGINEERING = 1)
	req_components = list(
		/obj/item/stock_parts/capacitor = 2,
		/obj/item/stock_parts/micro_laser = 1,
		/obj/item/stack/cable_coil = 5)
	additional_spawn_components = list(
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)

/obj/item/stock_parts/circuitboard/appliance/fryer
	name = T_BOARD("deep fryer")
	build_path = /obj/machinery/appliance/cooker/fryer
	board_type = "machine"
	origin_tech = list(TECH_BIO = 2, TECH_ENGINEERING = 2)
	req_components = list(
		/obj/item/stock_parts/capacitor = 3,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/matter_bin = 2)
	additional_spawn_components = list(
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)

/obj/item/stock_parts/circuitboard/appliance/candy
	name = T_BOARD("candy machine")
	build_path = /obj/machinery/appliance/mixer/candy
	board_type = "machine"
	origin_tech = list(TECH_BIO = 1, TECH_MATERIAL = 1)
	req_components = list(
		/obj/item/stock_parts/capacitor = 3,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/matter_bin = 2)
	additional_spawn_components = list(
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)

/obj/item/stock_parts/circuitboard/appliance/cereal
	name = T_BOARD("cereal maker")
	build_path = /obj/machinery/appliance/mixer/cereal
	board_type = "machine"
	origin_tech = list(TECH_BIO = 1, TECH_MATERIAL = 1)
	req_components = list(
		/obj/item/stock_parts/capacitor = 3,
		/obj/item/stock_parts/scanning_module = 1,
		/obj/item/stock_parts/matter_bin = 2)
	additional_spawn_components = list(
		/obj/item/stock_parts/console_screen = 1,
		/obj/item/stock_parts/keyboard = 1,
		/obj/item/stock_parts/power/apc/buildable = 1
	)
