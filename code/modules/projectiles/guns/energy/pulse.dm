/obj/item/gun/energy/pulse_rifle
	name = "ADS-3 Energy Rifle"
	desc = "An enlarged, heavy-frame directed-energy rifle developed under Project LANCE, intended to push the destructive capabilities of the ADS \
		platform beyond those of its earlier iterations. The ADS-3 incorporates a substantially reinforced discharge assembly and an advanced power \
		distribution system, allowing it to produce exceptionally powerful energy emissions. Its considerable output makes it particularly devastating \
		against heavily protected targets and hardened equipment, with even a single discharge capable of causing catastrophic damage. The weapon's \
		considerable weight, demanding power requirements, and experimental construction make it impractical for conventional deployment. Nevertheless, \
		it remains one of the most destructive standardized platforms produced by Project LANCE, reserved for personnel assigned to particularly \
		dangerous operations."
	icon = 'icons/obj/guns/pulse_rifle.dmi'
	icon_state = "pulse"
	item_state = "pulse"
	slot_flags = SLOT_BACK
	force = 12
	projectile_type = /obj/item/projectile/beam/pulse/heavy
	max_shots = 36
	w_class = ITEM_SIZE_HUGE
	one_hand_penalty= 6
	multi_aim = 1
	burst_delay = 3
	burst = 3
	move_delay = 4
	accuracy = 1
	wielded_item_state = "gun_wielded"
	bulk = GUN_BULK_RIFLE

/obj/item/gun/energy/pulse_rifle/carbine
	name = "ADS-2 Energy Carbine"
	desc = "An advanced directed-energy carbine developed as the primary long-arm platform of Project LANCE. Building upon the technology pioneered \
		by the ADS-1, the ADS-2 features a substantially larger discharge assembly capable of producing considerably more destructive energy \
		emissions. Its output is sufficient to cause catastrophic damage to personnel and severely compromise conventional protective equipment, \
		making it an exceptionally lethal weapon even by Foundation tactical standards. The carbine's experimental power system and considerable \
		discharge intensity demand specialized handling procedures, with its use reserved for situations in which conventional armaments are deemed \
		insufficient. Personnel are advised against unnecessary exposure to its discharge under any circumstances."
	icon = 'icons/obj/guns/pulse_carbine.dmi'
	icon_state = "pulse_carbine"
	slot_flags = SLOT_BACK|SLOT_BELT
	force = 8
	projectile_type = /obj/item/projectile/beam/pulse/mid
	max_shots = 24
	w_class = ITEM_SIZE_LARGE
	one_hand_penalty= 3
	burst_delay = 2
	move_delay = 2
	bulk = GUN_BULK_RIFLE - 3
	accuracy = 0

/obj/item/gun/energy/pulse_rifle/pistol
	name = "ADS-1 Energy Sidearm"
	desc = "An experimental directed-energy sidearm developed under Project LANCE. The ADS-1 utilizes a highly concentrated energy discharge system, \
		capable of releasing tremendous amounts of energy through a comparatively compact platform. Test results have demonstrated its ability to \
		inflict devastating trauma on unprotected targets, with individual discharges capable of rendering conventional protective equipment largely \
		ineffective. Despite its relatively small profile, the weapon is considered exceptionally dangerous and is not to be mistaken for a \
		conventional backup firearm. Its deployment remains restricted to personnel authorized for the evaluation and handling of experimental \
		Foundation weaponry."
	icon = 'icons/obj/guns/pulse_pistol.dmi'
	icon_state = "pulse_pistol"
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	force = 6
	projectile_type = /obj/item/projectile/beam/pulse
	max_shots = 21
	w_class = ITEM_SIZE_NORMAL
	one_hand_penalty=1 //a bit heavy
	burst_delay = 1
	move_delay = 1
	wielded_item_state = null
	bulk = 0
	accuracy = 0

/obj/item/gun/energy/pulse_rifle/mounted
	self_recharge = 1
	use_external_power = 1
	has_safety = FALSE

/obj/item/gun/energy/pulse_rifle/destroyer
	name = "ADS-4X Experimental Energy Destroyer Rifle"
	desc = "An extraordinarily rare and highly advanced experimental weapon, the ADS-4X represents the absolute pinnacle of Project LANCE's research \
		into directed-energy armaments. Unlike the standardized ADS platforms, the 4X was constructed around a radically unconventional discharge system, \
		incorporating experimental technologies that were never successfully replicated in subsequent production attempts. Its immense destructive \
		potential earned it the designation of a destroyer rifle, capable of unleashing energy emissions of such intensity that conventional protective \
		measures offer little meaningful resistance. Only a single ADS-4X was ever manufactured, making it an exceptionally valuable and fiercely \
		sought-after piece of Foundation technology. Its existence is surrounded by considerable secrecy, and access to the weapon is restricted to \
		the highest levels of authorization. Whether its unique capabilities can ever be reproduced remains an unresolved question within Project LANCE."
	cell_type = /obj/item/cell/super
	fire_delay = 25
	projectile_type=/obj/item/projectile/beam/pulse/destroy
	charge_cost= 40

/obj/item/gun/energy/pulse_rifle/destroyer/attack_self(mob/living/user as mob)
	to_chat(user, SPAN_WARNING("[src.name] has three settings, and they are all DESTROY."))

/obj/item/gun/energy/pulse_rifle/skrell
	name = "skrellian carbine"
	icon = 'icons/obj/guns/skrell_carbine.dmi'
	icon_state = "skrell_carbine"
	item_state = "skrell_carbine"
	slot_flags = SLOT_BACK|SLOT_BELT
	desc = "The Vuu'Xqu*ix T-3, known as 'VT-3' by SolGov. Rarely seen out in the wild by anyone outside of a Skrellian SDTF."
	cell_type = /obj/item/cell/high
	self_recharge = 1
	move_delay = 2
	projectile_type=/obj/item/projectile/beam/pulse/skrell/single
	charge_cost=120
	one_hand_penalty = 3
	burst=1
	burst_delay=null
	wielded_item_state = "skrell_carbine-wielded"
	accuracy = 1

	firemodes = list(
		list(mode_name="single", projectile_type=/obj/item/projectile/beam/pulse/skrell/single, charge_cost=120, burst=1, burst_delay=null),
		list(mode_name="heavy", projectile_type=/obj/item/projectile/beam/pulse/skrell/heavy, charge_cost=55, burst=2, burst_delay=3),
		list(mode_name="light", projectile_type=/obj/item/projectile/beam/pulse/skrell, charge_cost=40, burst=3, burst_delay=2)
		)
