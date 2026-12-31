/obj/item/gun/energy/laser
	name = "laser carbine"
	desc = "A Hephaestus Industries G40E carbine, designed to kill with concentrated energy blasts."
	icon = 'icons/obj/guns/laser_carbine.dmi'
	icon_state = "laser"
	item_state = "laser"
	slot_flags = SLOT_BELT|SLOT_BACK
	w_class = ITEM_SIZE_LARGE
	force = 10
	one_hand_penalty = 2
	bulk = GUN_BULK_RIFLE
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(MATERIAL_STEEL = 2000)
	projectile_type = /obj/item/projectile/beam/midlaser
	wielded_item_state = "laser-wielded"

/obj/item/gun/energy/laser/mounted
	self_recharge = 1
	use_external_power = 1
	one_hand_penalty = 0 //just in case
	has_safety = FALSE

/obj/item/gun/energy/laser/practice
	name = "practice laser carbine"
	desc = "A modified version of the HI G40E, this one fires less concentrated energy bolts designed for target practice."
	icon_state = "laserp"
	projectile_type = /obj/item/projectile/beam/practice
	charge_cost = 10 //How much energy is needed to fire.

/obj/item/gun/energy/laser/practice/proc/hacked()
	return projectile_type != /obj/item/projectile/beam/practice

/obj/item/gun/energy/laser/practice/emag_act(remaining_charges, mob/user, emag_source)
	if(hacked())
		return EMAG_NO_ACT
	to_chat(user, SPAN_WARNING("You disable the safeties on [src] and crank the output to the lethal levels."))
	desc += " Its safeties are disabled and output is set to dangerous levels."
	projectile_type = /obj/item/projectile/beam/midlaser
	charge_cost = 20
	max_shots = rand(3,6) //will melt down after those
	return 1

/obj/item/gun/energy/laser/practice/handle_post_fire(mob/user, atom/target, pointblank=0, reflex=0)
	..()
	if(hacked())
		max_shots--
		if(!max_shots) //uh hoh gig is up
			to_chat(user, SPAN_DANGER("\The [src] sizzles in your hands, acrid smoke rising from the firing end!"))
			desc += " The optical pathway is melted and useless."
			projectile_type = null

/obj/item/gun/energy/retro
	name = "retro laser"
	icon = 'icons/obj/guns/retro_laser.dmi'
	icon_state = "retro"
	item_state = "retro"
	desc = "An older model of the basic lasergun. Nevertheless, it is still quite deadly and easy to maintain, making it a favorite amongst pirates and other outlaws."
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	w_class = ITEM_SIZE_NORMAL
	projectile_type = /obj/item/projectile/beam
	fire_delay = 15 //old technology, and a pistol

/obj/item/gun/energy/captain
	name = "antique laser gun"
	icon = 'icons/obj/guns/caplaser.dmi'
	icon_state = "caplaser"
	item_state = "caplaser"
	desc = "A rare weapon, handcrafted by a now defunct specialty manufacturer on Luna for a small fortune. It's certainly aged well."
	force = 5
	slot_flags = SLOT_BELT //too unusually shaped to fit in a holster
	w_class = ITEM_SIZE_NORMAL
	projectile_type = /obj/item/projectile/beam
	origin_tech = null
	max_shots = 5 //to compensate a bit for self-recharging
	one_hand_penalty = 1 //a little bulky
	self_recharge = 1

/obj/item/gun/energy/lasercannon
	name = "laser cannon"
	desc = "With the laser cannon, the lasing medium is enclosed in a tube lined with uranium-235 and subjected to high neutron flux in a nuclear reactor core. This incredible technology may help YOU achieve high excitation rates with small laser volumes!"
	icon_state = "lasercannon"
	icon = 'icons/obj/guns/laser_cannon.dmi'
	item_state = null
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_POWER = 3)
	slot_flags = SLOT_BELT|SLOT_BACK
	one_hand_penalty = 6 //large and heavy
	w_class = ITEM_SIZE_HUGE
	projectile_type = /obj/item/projectile/beam/heavylaser
	charge_cost = 40
	max_shots = 6
	accuracy = 2
	fire_delay = 20
	wielded_item_state = "gun_wielded"

/obj/item/gun/energy/lasercannon/mounted
	name = "mounted laser cannon"
	self_recharge = 1
	use_external_power = 1
	recharge_time = 10
	accuracy = 0 //mounted laser cannons don't need any help, thanks
	one_hand_penalty = 0
	has_safety = FALSE

/obj/item/gun/energy/xray
	name = "x-ray laser carbine"
	desc = "A high-power laser gun capable of emitting concentrated x-ray blasts, that are able to penetrate laser-resistant armor much more readily than standard photonic beams."
	icon = 'icons/obj/guns/xray.dmi'
	icon_state = "xray"
	item_state = "xray"
	slot_flags = SLOT_BELT|SLOT_BACK
	origin_tech = list(TECH_COMBAT = 5, TECH_MATERIAL = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 2)
	projectile_type = /obj/item/projectile/beam/xray/midlaser
	one_hand_penalty = 2
	w_class = ITEM_SIZE_LARGE
	charge_cost = 15
	max_shots = 10
	wielded_item_state = "gun_wielded"
	combustion = 0

/obj/item/gun/energy/xray/pistol
	name = "x-ray laser gun"
	icon = 'icons/obj/guns/xray_pistol.dmi'
	icon_state = "oldxray"
	item_state = "oldxray"
	slot_flags = SLOT_BELT|SLOT_HOLSTER
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 2)
	projectile_type = /obj/item/projectile/beam/xray
	one_hand_penalty = 1
	w_class = ITEM_SIZE_NORMAL
	fire_delay = 10

/obj/item/gun/energy/sniperrifle
	name = "marksman energy rifle"
	desc = "The HI DMR 9E is an older design of Hephaestus Industries. A designated marksman rifle capable of shooting powerful ionized beams, this is a weapon to kill from a distance."
	icon = 'icons/obj/guns/laser_sniper.dmi'
	icon_state = "sniper"
	item_state = "laser"
	origin_tech = list(TECH_COMBAT = 6, TECH_MATERIAL = 5, TECH_POWER = 4)
	projectile_type = /obj/item/projectile/beam/sniper
	one_hand_penalty = 5 // The weapon itself is heavy, and the long barrel makes it hard to hold steady with just one hand.
	slot_flags = SLOT_BACK
	charge_cost = 40
	max_shots = 4
	fire_delay = 35
	force = 10
	w_class = ITEM_SIZE_HUGE
	accuracy = -2 //shooting at the hip
	scoped_accuracy = 9
	scope_zoom = 2
	wielded_item_state = "gun_wielded"

/obj/item/gun/energy/sniperrifle/on_update_icon()
	..()
	item_state_slots[slot_back_str] = icon_state //so that the on-back overlay uses the different charged states

////////Laser Tag////////////////////

/obj/item/gun/energy/lasertag
	name = "laser tag gun"
	icon = 'icons/obj/guns/lasertag.dmi'
	icon_state = "bluetag"
	item_state = "laser"
	desc = "Standard issue weapon of the Imperial Guard."
	origin_tech = list(TECH_COMBAT = 1, TECH_MAGNET = 2)
	self_recharge = 1
	matter = list(MATERIAL_STEEL = 2000)
	projectile_type = /obj/item/projectile/beam/lastertag/blue
	var/required_vest

/obj/item/gun/energy/lasertag/special_check(mob/living/carbon/human/M)
	if(ishuman(M))
		if(!istype(M.wear_suit, required_vest))
			to_chat(M, SPAN_WARNING("You need to be wearing your laser tag vest!"))
			return 0
	return ..()

/obj/item/gun/energy/lasertag/blue
	icon_state = "bluetag"
	item_state = "bluetag"
	projectile_type = /obj/item/projectile/beam/lastertag/blue
	required_vest = /obj/item/clothing/suit/bluetag

/obj/item/gun/energy/lasertag/red
	icon_state = "redtag"
	item_state = "redtag"
	projectile_type = /obj/item/projectile/beam/lastertag/red
	required_vest = /obj/item/clothing/suit/redtag

/obj/item/gun/energy/laser/assault
	name = "assault laser rifle"
	desc = "An advanced fully automatic laser rifle, dubbed ALR-1. Capable of firing in several firemodes."
	icon_state = "lasersec"
	item_state = "lasersec"
	wielded_item_state = "lasersec-wielded"
	max_shots = 18
	origin_tech = list(TECH_COMBAT = 4, TECH_MAGNET = 3)
	matter = list(MATERIAL_STEEL = 4000)

	firemodes = list(
		list(mode_name="single fire", fire_delay=4, burst=1, one_hand_penalty = 2, dispersion=list(0, 0.2, 0.4)),
		list(mode_name="short bursts", fire_delay=4, burst=3, burst_delay = 2, one_hand_penalty=6, dispersion=list(0.6, 0.8, 1.0, 1.2, 1.4), burst_accuracy=list(0,-1,-1,-2,-3)),
		list(mode_name="full auto", fire_delay=2, burst=1, burst_delay=1, one_hand_penalty=4, dispersion=list(0.4, 0.6, 0.8, 1.0), burst_accuracy=list(0,-1,-1,-2), autofire_enabled=1),
		)

/**********************Modular Laser Weapons**************************/

/proc/laser_skill_level(mob/user)
	if(!user)
		return 4
	var/weapons = user.get_skill_value(SKILL_WEAPONS)
	var/reached = user.get_skill_value(SKILL_SCIENCE)
	if(!weapons)
		weapons = SKILL_UNTRAINED
	if(!reached)
		reached = SKILL_UNTRAINED
	return min(6, max(1, round((weapons + reached) / 2)))

/obj/item/laser_components
	name = "laser component"
	desc = "A modular laser weapon component."
	icon = 'icons/obj/guns/modular_laser.dmi'
	icon_state = "capacitor"
	w_class = ITEM_SIZE_SMALL
	var/reliability = 0
	var/damage = 1
	var/fire_delay = 1
	var/condition = 0
	var/base_malus = 0.1
	var/malus = 0
	var/malus_multiplier = 1
	var/shots = 1
	var/burst = 0
	var/improvement_potential = 0
	var/total_improved = 0
	var/improvement_cap = 100
	var/accuracy = 0
	var/obj/item/repair_item
	var/list/increasable_stats = list("reliability")
	var/list/decreaseable_stats = list()
	var/gun_overlay

/obj/item/laser_components/proc/degrade(increment = 1)
	if(increment)
		condition += increment
		if(condition > reliability)
			condition = reliability

/obj/item/laser_components/proc/handle_improvement(skill_level, mob/user)
	if(total_improved >= improvement_cap)
		to_chat(user, SPAN_NOTICE("You don't see any way to improve \the [src] any further."))
		improvement_potential = 0
		return

	while(improvement_potential > 0 && total_improved < improvement_cap)
		var/improvement = min(abs(improvement_potential / 100), 0.2)
		var/stat_direction = 1
		var/stat_name = null

		if(increasable_stats.len && decreaseable_stats.len)
			if(prob(50))
				stat_name = pick(increasable_stats)
			else
				stat_name = pick(decreaseable_stats)
				stat_direction = -1
		else if(increasable_stats.len)
			stat_name = pick(increasable_stats)
			stat_direction = 1
		else if(decreaseable_stats.len)
			stat_name = pick(decreaseable_stats)
			stat_direction = -1
		else
			break

		if(stat_name in src.vars)
			var/initial_value = initial(src.vars[stat_name])
			improvement_potential -= improvement * 100

			if(initial_value < 0)
				if(stat_direction > 0 && src.vars[stat_name] >= (initial_value * 0.5))
					continue
				if(stat_direction < 0 && src.vars[stat_name] <= (initial_value * 2))
					continue
			else
				if(src.vars[stat_name] >= (initial_value * 2) && stat_direction > 0)
					continue
				if(src.vars[stat_name] <= (initial_value * 0.5) && stat_direction < 0)
					continue

			switch(skill_level ? skill_level : 6)
				if(-INFINITY to 2)
					improvement *= (rand(-5, -1) / 10)
				if(3)
					improvement *= (rand(-5, 3) / 10)
				if(4)
					improvement *= (rand(3, 5) / 10)
				if(5)
					improvement *= (rand(7, 10) / 10)
				if(6 to INFINITY)
					improvement *= (rand(8, 12) / 10)

			src.vars[stat_name] += stat_direction * abs(initial_value * improvement)

			if(improvement > 0)
				total_improved += improvement * 100
				to_chat(user, SPAN_NOTICE("Your careful repairs to \the [src] [stat_direction > 0 ? "increase" : "decrease"] its [replacetext(stat_name, "_", " ")] by [round(improvement * 100, 0.1)] percent!"))
			else if(improvement == 0)
				to_chat(user, SPAN_NOTICE("Your repairs to \the [src] don't seem to improve it, but at least you didn't make it worse."))
			else
				to_chat(user, SPAN_WARNING("Your repairs to \the [src] end up damaging it!"))
		else
			break

		if(total_improved > improvement_cap)
			improvement_potential = 0
			to_chat(user, SPAN_NOTICE("You have improved \the [src] as much as you can."))

/obj/item/laser_components/examine(mob/user, distance)
	. = ..()
	if(distance && distance > 1)
		return .
	var/skill_level = laser_skill_level(user)
	if(condition > 0 || malus != base_malus)
		to_chat(user, SPAN_WARNING("It appears to be damaged."))
	if(improvement_potential > 0 && skill_level >= 4)
		to_chat(user, SPAN_NOTICE("It has [round(improvement_potential, 1)]% improvement potential."))
	if(repair_item && skill_level >= 4)
		var/repair_name = initial(repair_item.name)
		if(!repair_name)
			repair_name = "something"
		to_chat(user, SPAN_NOTICE("It can be repaired with \a [repair_name]."))
	return .

/obj/item/laser_components/attackby(obj/item/attacking_item, mob/user, params)
	if(!repair_item || !istype(attacking_item, repair_item))
		return ..()
	if(condition == 0 && malus == base_malus)
		to_chat(user, SPAN_WARNING("\The [src] is not damaged."))
		return ..()

	var/skill_level = laser_skill_level(user)
	var/delay = rand(2 SECONDS, max(2 SECONDS, (10 - skill_level) SECONDS))
	if(isWelder(attacking_item))
		var/obj/item/weldingtool/WT = attacking_item
		if(!WT.isOn())
			to_chat(user, SPAN_WARNING("\The [WT] must be lit to repair \the [src]."))
			return TRUE
		if(do_after(user, delay, src, bonus_percentage = 25) && WT.remove_fuel(1, user) && repair_module(attacking_item, skill_level, user))
			user.visible_message(SPAN_WARNING("[user] repairs \the [src]."), SPAN_NOTICE("You repair \the [src]."))
		else
			to_chat(user, SPAN_WARNING("You fail to repair \the [src]."))
		return TRUE

	if(do_after(user, delay, src) && repair_module(attacking_item, skill_level, user))
		to_chat(user, SPAN_NOTICE("You repair \the [src]."))
	else
		to_chat(user, SPAN_WARNING("You fail to repair \the [src]."))
	return TRUE

/obj/item/laser_components/proc/repair_module(obj/item/D, skill_level, mob/user)
	return 1

/obj/item/laser_components/modifier
	name = "modifier"
	desc = "A basic laser weapon modifier."
	reliability = -5
	var/mod_type
	var/gun_force = 0
	var/chargetime = 0
	var/burst_delay = 0
	var/scope_name
	var/criticality = 1
	repair_item = /obj/item/weldingtool

/obj/item/laser_components/modifier/degrade(increment = 1)
	if(increment)
		malus += increment
		if(malus > abs(base_malus * 2))
			malus = abs(base_malus * 2)

/obj/item/laser_components/modifier/repair_module(obj/item/weldingtool/W, skill_level, mob/user)
	if(!istype(W))
		return 0
	if(malus == base_malus)
		return 0
	if(W.remove_fuel(1, user))
		handle_improvement(skill_level, user)
		malus = max(malus - 5, base_malus)
		return 1
	return 0

/obj/item/laser_components/capacitor
	name = "capacitor"
	desc = "A basic laser weapon capacitor."
	icon_state = "capacitor"
	shots = 5
	damage = 10
	reliability = 50
	fire_delay = 5
	repair_item = /obj/item/stack/cable_coil
	increasable_stats = list("reliability", "damage", "shots")
	decreaseable_stats = list()

/obj/item/laser_components/capacitor/repair_module(obj/item/stack/cable_coil/C, skill_level, mob/user)
	if(!istype(C))
		return 0
	if(!(condition > 0))
		return 0
	if(C.use(2))
		handle_improvement(skill_level, user)
		condition = max(condition - 3 * skill_level, 0)
		return 1
	return 0

/obj/item/laser_components/capacitor/proc/electrocute_user(mob/living/user, obj/item/gun/energy/laser/prototype/prototype, shock_damage)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/left_hand = (H.l_hand == prototype)
		var/hand_zone = left_hand ? BP_L_HAND : BP_R_HAND
		var/arm_zone = left_hand ? BP_L_ARM : BP_R_ARM
		H.electrocute_act(shock_damage, prototype, 1.0, hand_zone)
		H.electrocute_act(shock_damage * 0.4, prototype, 1.0, arm_zone)
	else if(user)
		user.electrocute_act(shock_damage, prototype)
	else
		tesla_zap(prototype, 0, 1000 * prototype.criticality)

/obj/item/laser_components/capacitor/proc/small_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	var/shock_damage = max(1, round(damage * 0.25 * prototype.criticality) + rand(-5, 5))
	electrocute_user(user, prototype, shock_damage)

/obj/item/laser_components/capacitor/proc/medium_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	var/shock_damage = max(1, round(damage * 0.5 * prototype.criticality) + rand(-5, 5))
	electrocute_user(user, prototype, shock_damage)

/obj/item/laser_components/capacitor/proc/critical_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	var/shock_damage = max(1, round(damage * prototype.criticality) + rand(-5, 5))
	electrocute_user(user, prototype, shock_damage)

/obj/item/laser_components/focusing_lens
	name = "focusing lens"
	desc = "A basic laser weapon focusing lens."
	icon_state = "lens"
	var/list/dispersion = list(2, 4, 6, 8, 10)
	accuracy = 1
	reliability = 45
	repair_item = /obj/item/stack/material/glass
	increasable_stats = list("reliability", "accuracy")
	decreaseable_stats = list()

/obj/item/laser_components/focusing_lens/repair_module(obj/item/stack/material/glass/G, skill_level, mob/user)
	if(!istype(G))
		return 0
	if(!(condition > 0))
		return 0
	if(G.use(1))
		handle_improvement(skill_level, user)
		condition = max(condition - 3 * skill_level, 0)
		return 1
	return 0

/obj/item/laser_components/modulator
	name = "laser modulator"
	desc = "A modification that modulates the beam into a standard laser beam."
	icon_state = "laser"
	origin_tech = list(TECH_COMBAT = 1, TECH_MAGNET = 2)
	var/obj/item/projectile/projectile = /obj/item/projectile/beam
	var/firing_sound = 'sounds/weapons/laser1.ogg'

/obj/item/laser_components/modulator/degrade()
	return

/obj/item/laser_components/capacitor/reinforced
	name = "reinforced capacitor"
	desc = "A reinforced laser weapon capacitor."
	icon_state = "reinforced_capacitor"
	reliability = 100
	malus_multiplier = 0.9

/obj/item/laser_components/capacitor/reinforced/medium_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_DANGER("\The [src] powering \the [prototype] mostly contains the sparks as it overloads!"))
	..()

/obj/item/laser_components/capacitor/reinforced/critical_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_DANGER("\The [src] powering \the [prototype] goes critical but contains the worst of the sparks!"))
	..()

/obj/item/laser_components/capacitor/potato
	name = "starch capacitor"
	desc = "A powercell composed of a primarily starch-based conductor."
	icon_state = "starch_capacitor"
	reliability = 30
	shots = 1
	damage = 5

/obj/item/laser_components/capacitor/highcap
	name = "high-capacity capacitor"
	desc = "A capacitor with increased charge capacity, at the cost of peak output."
	icon_state = "reinforced_capacitor"
	reliability = 45
	shots = 15
	damage = 8

/obj/item/laser_components/capacitor/highpower
	name = "overclocked capacitor"
	desc = "A capacitor with higher output, at the cost of total charge."
	icon_state = "reinforced_capacitor"
	damage = 20
	shots = 4
	reliability = 45

/obj/item/laser_components/capacitor/nuclear
	name = "uranium-enriched capacitor"
	desc = "A capacitor built from uranium enriched materials."
	icon_state = "uranium_capacitor"
	damage = 20
	shots = 10
	reliability = 60

/obj/item/laser_components/capacitor/nuclear/small_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_WARNING("\The [src] powering \the [prototype] sparks and briefly glows a sickly yellow."))
	var/turf/T = get_turf(src)
	for(var/mob/living/M in range(0, T))
		to_chat(M, SPAN_WARNING("You feel a warm sensation."))
		M.apply_damage(rand(50, 100) * max(prototype.criticality, 1), IRRADIATE)
	..()

/obj/item/laser_components/capacitor/nuclear/medium_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_DANGER("\The [src] in \the [prototype] glows ominously as it overloads!"))
	var/turf/T = get_turf(src)
	for(var/mob/living/M in range(round(max(prototype.criticality, 1)), T))
		to_chat(M, SPAN_WARNING("You feel a warm sensation."))
		M.apply_damage(rand(100, 200) * max(prototype.criticality, 1), IRRADIATE)
	..()

/obj/item/laser_components/capacitor/nuclear/critical_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_DANGER("\The [src] in \the [prototype] goes critical and explodes in a burst of radiation!"))
	var/turf/T = get_turf(src)
	for(var/mob/living/M in range(rand(2, 6) * max(prototype.criticality, 1), T))
		to_chat(M, SPAN_WARNING("You feel a wave of heat wash over you."))
		M.apply_damage(300 * max(prototype.criticality, 1), IRRADIATE)
	if(T)
		SSradiation.radiate(src, 50 * max(prototype.criticality, 1))
	..()

/obj/item/laser_components/capacitor/teranium
	name = "teranium-enriched capacitor"
	desc = "A capacitor built from teranium enriched materials."
	icon_state = "teranium_capacitor"
	damage = 25
	shots = 15
	reliability = 55

/obj/item/laser_components/capacitor/teranium/small_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_WARNING("\The [src] in \the [prototype] spits angry sparks!"))
	tesla_zap(prototype, 2, 1000 * max(prototype.criticality, 1))

/obj/item/laser_components/capacitor/teranium/medium_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_WARNING("\The [src] in \the [prototype] shoots random arcs of electricity as it overloads!"))
	tesla_zap(prototype, round(max(prototype.criticality, 1) * 2, 1), 2000 * prototype.criticality)

/obj/item/laser_components/capacitor/teranium/critical_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_DANGER("\The [src] in \the [prototype] blasts huge lightning bolts in all directions as it goes critical!"))
	tesla_zap(prototype, round(max(prototype.criticality, 1) * 2, 1), 4000 * prototype.criticality, TRUE)
	..()

/obj/item/laser_components/capacitor/phoron
	name = "phoron-enriched capacitor"
	desc = "A capacitor built from phoron enriched materials."
	icon_state = "phoron_capacitor"
	damage = 30
	shots = 20
	reliability = 50

/obj/item/laser_components/capacitor/phoron/small_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	if(user)
		user.visible_message(
			SPAN_WARNING("\The [src] powering \the [prototype] sparks in \the [user]'s hand and briefly glows a sickly yellow."),
			SPAN_WARNING("\The [src] powering \the [prototype] sparks in your hand and briefly glows a sickly yellow.")
		)
		user.apply_damage(rand(50, 100) * max(prototype.criticality, 1), IRRADIATE)
	else
		visible_message(SPAN_WARNING("\The [src] powering \the [prototype] sparks and briefly glows a sickly yellow."))
		SSradiation.radiate(src, 10 * max(prototype.criticality, 1))
	..()

/obj/item/laser_components/capacitor/phoron/medium_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	if(user)
		user.visible_message(
			SPAN_WARNING("\The [src] powering \the [prototype] hisses in \the [user]'s hand and explosively vents hot phoron!"),
			SPAN_WARNING("\The [src] powering \the [prototype] hisses in your hand and explosively vents hot phoron!")
		)
		if(prototype in list(user.l_hand))
			user.apply_damage(25 * max(prototype.criticality, 1), BRUTE, BP_L_HAND, DAM_EXPLODE)
		else if(prototype in list(user.r_hand))
			user.apply_damage(25 * max(prototype.criticality, 1), BRUTE, BP_R_HAND, DAM_EXPLODE)
	else
		visible_message(SPAN_DANGER("\The [src] powering \the [prototype] hisses and explosively vents hot phoron!"))
	var/turf/PT = get_turf(prototype)
	if(PT)
		explosion(PT, 0, 0, round(max(prototype.criticality, 1) * 2, 1))
	..()

/obj/item/laser_components/capacitor/phoron/critical_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	if(user)
		user.visible_message(
			SPAN_DANGER("\The [src] powering \the [prototype] goes critical in \the [user]'s hand causing a massive explosion!"),
			SPAN_DANGER("\The [src] powering \the [prototype] goes critical in your hand causing a massive explosion!")
		)
		if(prototype in list(user.l_hand))
			user.apply_damage(40 * max(prototype.criticality, 1), BRUTE, BP_L_HAND, DAM_EXPLODE)
		else if(prototype in list(user.r_hand))
			user.apply_damage(40 * max(prototype.criticality, 1), BRUTE, BP_R_HAND, DAM_EXPLODE)
	else
		visible_message(SPAN_DANGER("\The [src] powering \the [prototype] goes critical causing a massive explosion!"))
	var/turf/PT = get_turf(prototype)
	if(PT)
		empulse(PT, round(max(prototype.criticality, 1), 1), round(max(prototype.criticality, 1) * 4, 1))
		explosion(PT, 0, round(max(prototype.criticality, 1), 1), round(max(prototype.criticality, 1) * 3, 1))
	..()

/obj/item/laser_components/capacitor/bluespace
	name = "bluespace-enriched capacitor"
	desc = "A capacitor built from bluespace enriched materials."
	icon_state = "bluespace_capacitor"
	damage = 35
	shots = 25
	reliability = 45

/obj/item/laser_components/capacitor/bluespace/small_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_WARNING("\The [src] in \the [prototype] sparks and everything touching it teleports a short distance!"))
	var/turf/T = get_turf(src)
	for(var/mob/living/M in range(round(max(prototype.criticality, 1), 1), T))
		var/list/destinations = RANGE_TURFS(T, rand(1, 3))
		if(length(destinations))
			do_teleport(M, pick(destinations))
	..()

/obj/item/laser_components/capacitor/bluespace/medium_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_WARNING("\The [src] in \the [prototype] flickers then vanishes along with everything around it!"))
	var/turf/T = get_turf(src)
	for(var/mob/living/M in range(round(3 * max(prototype.criticality, 1), 1), T))
		var/list/destinations = RANGE_TURFS(T, rand(2, 4))
		if(length(destinations))
			do_teleport(M, pick(destinations))
		empulse(T, 0, round(max(prototype.criticality, 1) * 2, 1))
	..()

/obj/item/laser_components/capacitor/bluespace/critical_fail(mob/living/user, obj/item/gun/energy/laser/prototype/prototype)
	visible_message(SPAN_DANGER("\The [src] in \the [prototype] implodes in a catastrophic spatial anomaly, teleporting everything around it!"))
	var/turf/T = get_turf(src)
	for(var/mob/living/M in range(round(6 * max(prototype.criticality, 1), 1), T))
		var/list/destinations = RANGE_TURFS(T, rand(3, 6))
		if(length(destinations))
			do_teleport(M, pick(destinations))
		empulse(T, 0, round(max(prototype.criticality, 1) * 4, 1))
	..()

/obj/item/laser_components/focusing_lens/shotgun
	name = "splitter lens"
	desc = "A focusing lens that splits the beam into several sub-beams."
	icon_state = "splitter_lens"
	dispersion = list(5, 10, 15, 20, 25, 30, 35, 40)
	burst = 4
	accuracy = -1
	reliability = 35

/obj/item/laser_components/focusing_lens/sniper
	name = "precise lens"
	desc = "A focusing lens that is made of refined crystal, providing enhanced clarity and precision."
	icon_state = "precise_lens"
	accuracy = 2
	reliability = 30
	dispersion = list(0, 0, 0, 0, 0, 1, 2, 3, 4, 5)

/obj/item/laser_components/focusing_lens/strong
	name = "reinforced lens"
	desc = "A focusing lens that is reinforced with stronger material."
	icon_state = "reinforced_lens"
	reliability = 60

/obj/item/laser_components/modifier/silencer
	name = "energy suppressor"
	desc = "A sophisticated audio dampener that negates much of the sound produced by an energy weapon."
	mod_type = "silence"
	icon_state = "energy_silencer"

/obj/item/laser_components/modifier/aeg
	name = "miniaturized reactor"
	desc = "An internal nuclear reactor which recharges the energy cell of the weapon. Feels tingly."
	icon_state = "mini_reactor"
	mod_type = "nuclear_charge"
	base_malus = 2
	malus = 2
	reliability = -10
	criticality = 1.5
	increasable_stats = list()
	decreaseable_stats = list("base_malus", "criticality")

/obj/item/laser_components/modifier/surge
	name = "surge protector"
	desc = "A surge protector along the cell minimizes capacitor failure."
	reliability = 0
	base_malus = 0
	malus = 0
	criticality = 0.5
	icon_state = "surge_protector"
	increasable_stats = list()
	decreaseable_stats = list("criticality")

/obj/item/laser_components/modifier/repeater
	name = "pulser"
	desc = "A modification to the energy cell that permits rudimentary burst fire."
	base_malus = 0.5
	malus = 0.5
	burst_delay = 1
	burst = 3
	damage = 1.1
	fire_delay = 3
	accuracy = -1
	icon_state = "pulser"
	increasable_stats = list("shots", "accuracy")
	decreaseable_stats = list("base_malus", "fire_delay", "burst_delay")

/obj/item/laser_components/modifier/auxiliarycap
	name = "auxiliary capacitor"
	desc = "A string of sub-capacitors along the central capacitor moderates its discharge, increasing capacitor efficiency by reducing peak output."
	base_malus = 3
	malus = 3
	reliability = -10
	shots = 2
	damage = 0.8
	criticality = 1.25
	icon_state = "aux_capacitor"
	increasable_stats = list("reliability", "shots", "damage")
	decreaseable_stats = list("base_malus", "criticality")

/obj/item/laser_components/modifier/overcharge
	name = "capacitor overcharge"
	desc = "A bypass to the internal cell's limiter, producing an explosive result."
	base_malus = 5
	malus = 5
	reliability = -25
	shots = 0.5
	damage = 2
	criticality = 2
	icon_state = "capacitor_overcharge"
	increasable_stats = list("reliability")
	decreaseable_stats = list("base_malus", "criticality")

/obj/item/laser_components/modifier/gatling
	name = "gatling rotator"
	desc = "A modification to the lens that permits rapid-fire for extended durations."
	base_malus = 0.5
	malus = 0.5
	burst_delay = 1
	burst = 10
	damage = 2
	fire_delay = 10
	chargetime = 2
	accuracy = -1
	icon_state = "rotating_lens"
	increasable_stats = list()
	decreaseable_stats = list("burst_delay", "chargetime")

/obj/item/laser_components/modifier/scope
	name = "telescopic sight"
	desc = "A modification that adds a zoom function to the prototype."
	scope_name = "proto-scope"
	gun_overlay = "scope"
	icon_state = "telescopic_sight"

/obj/item/laser_components/modifier/barrel
	name = "reinforced barrel"
	desc = "Reinforcement along the barrel extends the longevity of the prototype."
	reliability = 25
	improvement_cap = 50
	icon_state = "reinforced_barrel"

/obj/item/laser_components/modifier/barrel/nano
	name = "nano-reinforced barrel"
	desc = "Reinforcement along the barrel extends the longevity of the prototype even more than its predecessor barrel."
	reliability = 35
	improvement_cap = 50
	icon_state = "nano_barrel"

/obj/item/laser_components/modifier/vents
	name = "exhaust venting"
	desc = "More efficient exhaust venting reduces the impact of firing the prototype."
	reliability = 0
	improvement_cap = 50
	base_malus = -0.5
	malus = -0.5
	malus_multiplier = 0.5
	icon_state = "vents"
	increasable_stats = list()
	decreaseable_stats = list("base_malus")

/obj/item/laser_components/modifier/grip
	name = "enhanced grip"
	desc = "A modification that improves the fire delay of the prototype."
	improvement_cap = 50
	fire_delay = 0.8
	gun_overlay = "grip"
	icon_state = "grip"
	increasable_stats = list()
	decreaseable_stats = list("fire_delay")

/obj/item/laser_components/modifier/grip/improved
	name = "enhanced grip MK2"
	desc = "A modification that improves the fire delay of the prototype. Slight improvement over its predecessor."
	improvement_cap = 50
	fire_delay = 0.7
	gun_overlay = "grip"
	icon_state = "enhanced_grip"

/obj/item/laser_components/modifier/stock
	name = "improved stock"
	desc = "A modification that improves accuracy."
	fire_delay = 0.9
	accuracy = 1
	gun_overlay = "stock"
	icon_state = "improved_stock"
	increasable_stats = list("accuracy")
	decreaseable_stats = list("fire_delay")

/obj/item/laser_components/modifier/stock/gyro
	name = "stability stock"
	desc = "A better version of an improved stock. This stock is more ergonomic, with an in-built gyroscope increasing handling and accuracy."
	fire_delay = 0.8
	accuracy = 1.5
	icon_state = "stable_stock"

/obj/item/laser_components/modifier/bayonet
	name = "bayonet"
	desc = "A modification that adds a big knife to your gun. Science."
	improvement_cap = 50
	gun_force = 10
	gun_overlay = "bayonet"
	icon_state = "bayonet_item"
	increasable_stats = list("gun_force")
	decreaseable_stats = list()

/obj/item/laser_components/modifier/ebayonet
	name = "energy bayonet"
	desc = "A modification that adds a hardlight knife to your gun. Science!"
	improvement_cap = 50
	gun_force = 25
	gun_overlay = "ebayonet"
	icon_state = "ebayonet_item"
	increasable_stats = list("gun_force")
	decreaseable_stats = list()

/obj/item/laser_components/modulator/taser
	name = "TASER modulator"
	desc = "A modification that modulates the beam into a nonlethal electrical arc."
	damage = 0
	projectile = /obj/item/projectile/beam/stun
	icon_state = "taser"
	firing_sound = 'sounds/weapons/Taser.ogg'

/obj/item/laser_components/modulator/tesla
	name = "tesla modulator"
	desc = "A modification that modulates the beam into a lethal electrical arc."
	projectile = /obj/item/projectile/beam/stun/shock
	icon_state = "tesla"
	firing_sound = 'sounds/magic/LightningShock.ogg'

/obj/item/laser_components/modulator/pulse
	name = "pulse modulator"
	desc = "Amplifies the laser beam into a highly lethal pulse beam."
	projectile = /obj/item/projectile/beam/pulse
	damage = 1.5
	icon_state = "pulse"
	firing_sound = 'sounds/weapons/pulse.ogg'

/obj/item/laser_components/modulator/xray
	name = "xray modulator"
	desc = "Modulates the beam into a concentrated x-ray blast."
	projectile = /obj/item/projectile/beam/xray
	icon_state = "xray"
	firing_sound = 'sounds/weapons/laser3.ogg'

/obj/item/laser_components/modulator/ion
	name = "ion cannon"
	desc = "Modulates the prototype to fire disparate ion projectiles."
	shots = 0.5
	damage = 0
	projectile = /obj/item/projectile/ion
	icon_state = "ion"
	origin_tech = list(TECH_COMBAT = 2, TECH_MAGNET = 3)

/obj/item/laser_components/modulator/floramut
	name = "floral somatomodulator"
	desc = "Modulates the beam into firing controlled radiation which induces mutation in plant cells."
	projectile = /obj/item/projectile/energy/floramut
	icon_state = "somatoray"
	firing_sound = 'sounds/effects/stealthoff.ogg'
	damage = 0.1

/obj/item/laser_components/modulator/floramut2
	name = "betaray modulator"
	desc = "Modulates the beam into firing controlled radiation which induces enhanced reproduction in plant cells."
	projectile = /obj/item/projectile/energy/florayield
	icon_state = "betaray"
	firing_sound = 'sounds/effects/stealthoff.ogg'
	damage = 0.1

/obj/item/laser_components/modulator/mindflayer
	name = "mind flayer modulator"
	desc = "Modulates the beam into firing \"mind flayer\" beams."
	projectile = /obj/item/projectile/beam/mindflayer
	damage = 0.5
	icon_state = "flayer"

/obj/item/laser_components/modulator/decloner
	name = "decloner modulator"
	desc = "Modulates the beam into firing highly radioactive particulates."
	projectile = /obj/item/projectile/energy/declone
	damage = 0.4
	icon_state = "decloner"
	firing_sound = 'sounds/weapons/pulse3.ogg'
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 4, TECH_POWER = 3)

/obj/item/laser_components/modulator/ebow
	name = "dart modulator"
	desc = "Modulates the beam into firing minute energy darts."
	projectile = /obj/item/projectile/energy/dart
	damage = 0.25
	icon_state = "dart"
	firing_sound = 'sounds/weapons/Genhit.ogg'
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2, TECH_ESOTERIC = 3)

/obj/item/laser_components/modulator/tox
	name = "phoron bolt modulator"
	desc = "Modulates the beam into firing toxic phoron bolts."
	projectile = /obj/item/projectile/energy/phoron
	damage = 0.5
	icon_state = "tox"
	firing_sound = 'sounds/effects/stealthoff.ogg'
	origin_tech = list(TECH_COMBAT = 4, TECH_PHORON = 4)

/obj/item/laser_assembly
	name = "laser assembly (small)"
	desc = "A small pistol-sized assembly."
	icon = 'icons/obj/guns/modular_laser.dmi'
	icon_state = "small_1"
	var/base_icon_state = "small"
	var/stage = 1
	var/size = 1
	var/modifier_cap = 3
	var/list/obj/item/laser_components/modifier/gun_mods = list()
	var/obj/item/laser_components/capacitor/capacitor
	var/obj/item/laser_components/focusing_lens/focusing_lens
	var/obj/item/laser_components/modulator/modulator
	var/ready_to_craft = FALSE

/obj/item/laser_assembly/medium
	name = "laser assembly (medium)"
	desc = "A medium carbine-sized assembly."
	base_icon_state = "medium"
	icon_state = "medium_1"
	w_class = ITEM_SIZE_SMALL
	size = 2
	modifier_cap = 4

/obj/item/laser_assembly/large
	name = "laser assembly (large)"
	desc = "A large rifle-sized assembly."
	base_icon_state = "large"
	icon_state = "large_1"
	w_class = ITEM_SIZE_NORMAL
	size = 3
	modifier_cap = 5

/obj/item/laser_assembly/admin
	name = "laser assembly (obscene)"
	desc = "An obscene laser assembly."
	base_icon_state = "large"
	icon_state = "large_1"
	w_class = ITEM_SIZE_LARGE
	size = 3
	modifier_cap = 25

/obj/item/laser_assembly/Initialize()
	. = ..()
	update_icon()

/obj/item/laser_assembly/on_update_icon()
	..()
	underlays.Cut()
	icon_state = "[base_icon_state]_[stage]"
	for(var/obj/item/laser_components/mod in gun_mods)
		if(mod.gun_overlay)
			underlays += image(icon, mod.gun_overlay)

/obj/item/laser_assembly/examine(mob/user, distance)
	. = ..()
	if(distance && distance > 1)
		return .
	to_chat(user, "It is at assembly stage [stage] of 3 and can hold [modifier_cap] modifiers.")
	if(capacitor)
		to_chat(user, "The capacitor is installed.")
	if(focusing_lens)
		to_chat(user, "The focusing lens is installed.")
	if(modulator)
		to_chat(user, "The modulator is installed.")
	if(length(gun_mods))
		to_chat(user, "It has [length(gun_mods)] modifier\s installed.")
	return .

/obj/item/laser_assembly/attackby(obj/item/attacking_item, mob/user, params)
	if(!istype(attacking_item, /obj/item/laser_components))
		return ..()
	var/obj/item/laser_components/A = attacking_item
	var/skill_level = laser_skill_level(user)
	if(!ready_to_craft && skill_level < 4)
		to_chat(user, SPAN_WARNING("You cannot modify \the [src] by hand at your current skill level, you need to use a weapons analyzer."))
		return TRUE

	var/success = FALSE
	if(istype(A, /obj/item/laser_components/modifier) && length(gun_mods) < modifier_cap)
		var/obj/item/laser_components/modifier/m = A
		for(var/obj/item/laser_components/modifier/M in gun_mods)
			if(M.type == m.type)
				to_chat(user, SPAN_WARNING("\The [name] already has \a [m]."))
				return TRUE
		gun_mods += m
		user.drop_from_inventory(A, src)
		success = TRUE
	else if(istype(A, /obj/item/laser_components/capacitor) && stage == 1)
		var/obj/item/laser_components/capacitor/C = A
		capacitor = C
		user.drop_from_inventory(A, src)
		stage = 2
		success = TRUE
	else if(istype(A, /obj/item/laser_components/focusing_lens) && stage == 2)
		var/obj/item/laser_components/focusing_lens/L = A
		focusing_lens = L
		user.drop_from_inventory(A, src)
		stage = 3
		success = TRUE
	else if(istype(A, /obj/item/laser_components/modulator) && stage == 3)
		var/obj/item/laser_components/modulator/M = A
		modulator = M
		user.drop_from_inventory(A, src)
		success = TRUE
	else
		return ..()

	to_chat(user, SPAN_NOTICE("You insert \the [A] into the assembly."))
	update_icon()
	if(check_completion())
		success = 2
	return success

/obj/item/laser_assembly/proc/check_completion()
	if(capacitor && focusing_lens && modulator)
		return finish()

/obj/item/laser_assembly/proc/finish()
	var/obj/item/gun/energy/laser/prototype/A = new /obj/item/gun/energy/laser/prototype(get_turf(src))
	A.origin_chassis = size
	A.capacitor = capacitor
	capacitor.forceMove(A)
	A.focusing_lens = focusing_lens
	focusing_lens.forceMove(A)
	A.modulator = modulator
	modulator.forceMove(A)
	for(var/obj/item/laser_components/modifier/mod in gun_mods)
		A.gun_mods += mod
		mod.forceMove(A)
	A.updatetype()
	A.try_recharge()
	capacitor = null
	focusing_lens = null
	modulator = null
	gun_mods = null
	qdel(src)
	return TRUE

/obj/item/gun/energy/laser/prototype
	name = "laser prototype"
	desc = "A custom prototype laser weapon."
	icon = 'icons/obj/guns/modular_laser.dmi'
	icon_state = "large_3"
	item_state = "large_3"
	item_icons = list(
		slot_l_hand_str = 'icons/obj/guns/modular_laser.dmi',
		slot_r_hand_str = 'icons/obj/guns/modular_laser.dmi',
		)
	fire_sound = 'sounds/weapons/laser1.ogg'
	fire_sound_text = "laser blast"
	slot_flags = SLOT_BELT | SLOT_BACK
	w_class = ITEM_SIZE_NORMAL
	force = 15
	origin_tech = list(TECH_COMBAT = 3, TECH_MAGNET = 2)
	matter = list(MATERIAL_STEEL = 2000)
	zoomdevicename = null
	scope_zoom = 0
	max_shots = 0
	burst_delay = 0
	needspin = FALSE
	has_safety = FALSE
	charge_meter = FALSE
	projectile_type = /obj/item/projectile/beam

	var/origin_chassis = 1
	var/gun_type = ITEM_SIZE_NORMAL
	var/list/obj/item/laser_components/modifier/gun_mods = list()
	var/obj/item/laser_components/capacitor/capacitor
	var/obj/item/laser_components/focusing_lens/focusing_lens
	var/obj/item/laser_components/modulator/modulator
	var/chargetime = 0
	var/is_charging = FALSE
	var/criticality = 1
	var/fragility = 1
	var/named = FALSE
	var/described = FALSE
	var/improvement_potential = 0
	var/reliability = 100

/obj/item/gun/energy/laser/prototype/proc/try_recharge()
	if(power_supply)
		power_supply.maxcharge = max(max_shots * charge_cost, 1)
		power_supply.charge = power_supply.maxcharge

/obj/item/gun/energy/laser/prototype/handle_post_fire(mob/user, atom/target, pointblank = 0, reflex = 0)
	..()
	if(!target)
		return
	if(isliving(target))
		var/mob/living/L = target
		if(L.stat != DEAD)
			improvement_potential += 1 / max(1, burst)
	else if(!isturf(target))
		improvement_potential += 0.25 / max(1, burst)

/obj/item/gun/energy/laser/prototype/examine(mob/user, distance)
	. = ..()
	if(distance && distance > 1)
		return .
	var/skill_level = laser_skill_level(user)
	if((capacitor && capacitor.condition > 0) || (focusing_lens && focusing_lens.condition > 0) || (modulator && modulator.condition > 0))
		if(skill_level <= 3)
			to_chat(user, SPAN_WARNING("It appears to be damaged."))
		else if(reliability <= 65)
			to_chat(user, SPAN_DANGER("It appears to be damaged and could go critical! You estimate it to be around [round(reliability, 5)]% reliable!"))
		else if(reliability <= 80)
			to_chat(user, SPAN_DANGER("It appears to be damaged and could overload! You estimate it to be around [round(reliability, 5)]% reliable!"))
		else if(reliability <= 100)
			to_chat(user, SPAN_WARNING("It appears to be damaged and could malfunction! You estimate it to be around [round(reliability, 5)]% reliable!"))
		else
			to_chat(user, SPAN_NOTICE("It appears to be damaged. You estimate it to be around [round(reliability, 5)]% reliable."))
	if(skill_level >= 4)
		var/list/seen = list()
		if(capacitor)
			seen += "\a [icon2html(capacitor, user)][capacitor]"
		if(focusing_lens)
			seen += "\a [icon2html(focusing_lens, user)][focusing_lens]"
		if(modulator)
			seen += "\a [icon2html(modulator, user)][modulator]"
		for(var/obj/item/laser_components/modifier/modifier in gun_mods)
			seen += "\a [icon2html(modifier, user)][modifier]"
		if(length(seen))
			to_chat(user, SPAN_NOTICE("You can see [jointext(seen, ", ")] attached."))
		if(skill_level >= 5 && improvement_potential > 2.5)
			to_chat(user, SPAN_GOOD("You see a few places where damage has revealed design flaws. Correcting them could improve one of the weapon's components by up to [round(improvement_potential, 5)]%."))
	return .

/obj/item/gun/energy/laser/prototype/attackby(obj/item/attacking_item, mob/user, params)
	var/skill_level = laser_skill_level(user)
	if(istype(attacking_item, /obj/item/stack/nanopaste))
		var/obj/item/stack/nanopaste/N = attacking_item
		to_chat(user, "You begin applying \the [N] to \the [src], repairing it in such a slapdash manner will damage it.")
		if(do_after(user, (12 / max(1, skill_level)) SECONDS, src))
			repair_components(N, skill_level, user)
		return TRUE
	if(!isScrewdriver(attacking_item))
		return ..()
	to_chat(user, "You disassemble \the [src].")
	disassemble(user)
	return TRUE

/obj/item/gun/energy/laser/prototype/proc/repair_components(obj/item/stack/nanopaste/N, skill_level, mob/user)
	if(capacitor && capacitor.condition > 0)
		if(N.use(1))
			capacitor.condition = max(0, capacitor.condition - 5 * skill_level)
			capacitor.reliability = max(0, capacitor.reliability - 12 / max(1, skill_level))
			to_chat(user, "You repair \the [capacitor]. The leftover nanopaste is gumming up the delicate component, reducing its reliability.")
	else if(focusing_lens && focusing_lens.condition > 0)
		if(N.use(1))
			focusing_lens.condition = max(0, focusing_lens.condition - 5 * skill_level)
			focusing_lens.reliability = max(0, focusing_lens.reliability - 12 / max(1, skill_level))
			to_chat(user, "You repair \the [focusing_lens]. The leftover nanopaste is obscuring the lens, reducing its reliability.")
	else if(modulator && modulator.condition > 0)
		if(N.use(1))
			modulator.condition = max(0, modulator.condition - 5 * skill_level)
			modulator.reliability = max(0, modulator.reliability - 12 / max(1, skill_level))
			to_chat(user, "You repair \the [modulator]. The leftover nanopaste is blocking \the [modulator]'s emitters, reducing its reliability.")
	else
		to_chat(user, "There is nothing to repair on the gun!")

/obj/item/gun/energy/laser/prototype/on_update_icon()
	underlays.Cut()
	for(var/obj/item/laser_components/modifier/mod in gun_mods)
		if(mod.gun_overlay)
			underlays += image(icon, mod.gun_overlay)
	if(item_state)
		item_state_slots[slot_l_hand_str] = "[item_state]_lh"
		item_state_slots[slot_r_hand_str] = "[item_state]_rh"
	update_held_icon()
	update_gun_actions()

/obj/item/gun/energy/laser/prototype/proc/reset_vars()
	burst = initial(burst)
	burst_delay = initial(burst_delay)
	max_shots = initial(max_shots)
	charge_cost = initial(charge_cost)
	chargetime = initial(chargetime)
	fire_delay = initial(fire_delay)
	accuracy = initial(accuracy)
	criticality = initial(criticality)
	fragility = initial(fragility)
	fire_sound = initial(fire_sound)
	force = initial(force)
	reliability = initial(reliability)
	projectile_type = initial(projectile_type)
	dispersion = initial(dispersion)
	scoped_accuracy = initial(scoped_accuracy)
	zoomdevicename = initial(zoomdevicename)
	scope_zoom = initial(scope_zoom)
	self_recharge = FALSE
	STOP_PROCESSING(SSobj, src)
	verbs -= /obj/item/gun/proc/scope

/obj/item/gun/energy/laser/prototype/proc/delayed_overload(mob/user)
	if(capacitor && capacitor.reliability - capacitor.condition > 0)
		if(user)
			to_chat(user, SPAN_DANGER("\The [src.capacitor] stops overloading, you fixed it just in time."))
	else
		if(prob(50 * criticality))
			critical_fail(user)
		else if(prob(75 * criticality))
			medium_fail(user)
		else
			small_fail(user)
	if(capacitor)
		qdel(capacitor)
	capacitor = null
	disassemble(user)

/obj/item/gun/energy/laser/prototype/proc/updatetype(mob/user)
	reset_vars()
	if(!focusing_lens || !capacitor || !modulator)
		return
	update_chassis()

	reliability = (capacitor.reliability - capacitor.condition) + (focusing_lens.reliability - focusing_lens.condition)

	if(modulator.projectile)
		projectile_type = modulator.projectile

	fire_delay = capacitor.fire_delay
	max_shots = round(capacitor.shots)
	max_shots *= modulator.shots
	dispersion = focusing_lens.dispersion
	accuracy = focusing_lens.accuracy
	burst += round(focusing_lens.burst)
	fire_sound = modulator.firing_sound
	fragility = capacitor.malus_multiplier

	if(length(gun_mods))
		handle_mod()

	if(capacitor.reliability - capacitor.condition <= 0)
		var/overload_delay = 5 / max(criticality, 0.1)
		if(user)
			var/skill_level = laser_skill_level(user)
			switch(skill_level)
				if(1 to 3)
					to_chat(user, SPAN_DANGER("\The [src] hisses ominously!"))
					balloon_alert(user, "your gun hisses ominously!")
				if(4 to 5)
					overload_delay *= 2
					to_chat(user, SPAN_DANGER("\The [src] hisses ominously as \the [capacitor]'s housing begins to fail, you release the trigger but it's too late! Get rid of it!"))
					balloon_alert(user, "throw your gun!")
				if(6 to INFINITY)
					overload_delay *= 4
					to_chat(user, SPAN_DANGER("You instantly release the trigger as \the [capacitor]'s housing begins to fail! You have less than [round(overload_delay)] seconds to repair \the [src] or throw it away!"))
					balloon_alert(user, "fix or throw your gun!")
		else
			visible_message(SPAN_DANGER("\The [src] hisses ominously!"))
		addtimer(CALLBACK(src, PROC_REF(delayed_overload)), overload_delay SECONDS, TIMER_STOPPABLE)
		animate(src, time = overload_delay SECONDS, color = COLOR_RED)
		return

	if(focusing_lens.reliability - focusing_lens.condition <= 0)
		if(user)
			to_chat(user, SPAN_DANGER("\The [src]'s focusing lens shatters with a loud crack!"))
		qdel(focusing_lens)
		focusing_lens = null
		return

	if(power_supply)
		power_supply.maxcharge = max(max_shots * charge_cost, 1)
		power_supply.charge = min(power_supply.charge, power_supply.maxcharge)
	charge_cost = max(1, round(charge_cost / max(1, burst - 1)))
	scoped_accuracy = accuracy
	w_class = gun_type
	reliability = max(reliability, 1)
	update_icon()

/obj/item/gun/energy/laser/prototype/proc/update_chassis()
	switch(origin_chassis)
		if(1)
			gun_type = ITEM_SIZE_SMALL
			slot_flags = SLOT_BELT | SLOT_HOLSTER
			icon_state = "small_3"
			item_state = "small_3"
		if(2)
			gun_type = ITEM_SIZE_NORMAL
			slot_flags = SLOT_BELT | SLOT_BACK
			icon_state = "medium_3"
			item_state = "medium_3"
		if(3)
			gun_type = ITEM_SIZE_LARGE
			slot_flags = SLOT_BACK
			icon_state = "large_3"
			item_state = "large_3"

/obj/item/gun/energy/laser/prototype/proc/handle_mod()
	for(var/obj/item/laser_components/modifier/modifier in gun_mods)
		switch(modifier.mod_type)
			if("silence")
				silenced = TRUE
			if("nuclear_charge")
				if(!self_recharge)
					self_recharge = TRUE
					START_PROCESSING(SSobj, src)
		fire_delay *= modifier.fire_delay
		reliability += modifier.reliability
		burst += modifier.burst
		burst_delay += modifier.burst_delay
		max_shots *= modifier.shots
		force = min(force + modifier.gun_force, 40)
		chargetime += modifier.chargetime SECONDS
		accuracy += modifier.accuracy
		criticality *= modifier.criticality
		fragility *= modifier.malus_multiplier
		if(modifier.scope_name)
			zoomdevicename = modifier.scope_name
			scope_zoom = 2
			verbs |= /obj/item/gun/proc/scope

/obj/item/gun/energy/laser/prototype/consume_next_projectile(mob/user, bypass_degrade = FALSE)
	if(!power_supply)
		return null
	if(!ispath(projectile_type))
		return null
	if(!power_supply.checked_use(charge_cost))
		return null
	if(!capacitor || capacitor.condition >= capacitor.reliability)
		return null
	if(!focusing_lens || !modulator)
		return null
	var/obj/item/projectile/A = new projectile_type(src)
	A.damage = capacitor.damage
	var/damage_coeff = 1
	for(var/obj/item/laser_components/modifier/modifier in gun_mods)
		damage_coeff *= modifier.damage

	if(!bypass_degrade)
		for(var/obj/item/laser_components/modifier/modifier in gun_mods)
			if(prob(max(1, (length(gun_mods) * 2 * damage_coeff) / max(1, burst))))
				capacitor.degrade(modifier.malus * fragility)
			if(prob(max(1, (length(gun_mods) * damage_coeff) / max(1, burst))))
				focusing_lens.degrade(modifier.malus * fragility)
			if(prob(max(1, (5 + capacitor.condition) / max(1, burst))))
				modifier.degrade(0.2 * fragility)

	if(burst > 1)
		A.damage = A.damage / max(1, burst - 1)
	damage_coeff *= modulator.damage
	A.damage *= damage_coeff
	A.damage = min(A.damage, 60)

	updatetype(ismob(loc) ? loc : null)
	return A

/obj/item/gun/energy/laser/prototype/proc/disassemble(mob/user)
	var/turf/A = get_turf(src)
	if(!A)
		return

	var/list/obj/item/laser_components/damaged_components = list()
	if(capacitor && capacitor.condition > 0)
		damaged_components += capacitor
	if(focusing_lens && focusing_lens.condition > 0)
		damaged_components += focusing_lens
	if(modulator && modulator.condition > 0)
		damaged_components += modulator
	for(var/obj/item/laser_components/modifier/modifier in gun_mods)
		if(modifier.malus > modifier.base_malus)
			damaged_components += modifier

	while(improvement_potential > 0 && length(damaged_components))
		var/list/obj/item/laser_components/upgradable_components = list()
		for(var/obj/item/laser_components/component in damaged_components)
			if((component.total_improved + component.improvement_potential) < component.improvement_cap)
				if(length(component.increasable_stats) || length(component.decreaseable_stats))
					upgradable_components += component
			else
				damaged_components.Remove(component)

		if(!length(upgradable_components))
			if(user)
				to_chat(user, SPAN_WARNING("There's nothing to improve on the components of this gun."))
			break

		var/obj/item/laser_components/selected_component = pick(upgradable_components)
		var/potential_to_components = min(rand(0, improvement_potential), 30)
		if(potential_to_components)
			selected_component.improvement_potential += potential_to_components
			improvement_potential -= potential_to_components

	for(var/obj/item/laser_components/modifier/modifier in gun_mods)
		modifier.forceMove(A)
		gun_mods.Remove(modifier)
	if(capacitor)
		capacitor.forceMove(A)
		capacitor = null
	if(focusing_lens)
		focusing_lens.forceMove(A)
		focusing_lens = null
	if(modulator)
		modulator.forceMove(A)
		modulator = null
	if(pin)
		pin.forceMove(A)
		pin.gun = null
		pin = null
	switch(origin_chassis)
		if(1)
			new /obj/item/laser_assembly(A)
		if(2)
			new /obj/item/laser_assembly/medium(A)
		if(3)
			new /obj/item/laser_assembly/large(A)
	qdel(src)

/obj/item/gun/energy/laser/prototype/proc/small_fail(mob/user)
	if(capacitor)
		capacitor.small_fail(user, src)

/obj/item/gun/energy/laser/prototype/proc/medium_fail(mob/user)
	if(capacitor)
		capacitor.medium_fail(user, src)

/obj/item/gun/energy/laser/prototype/proc/critical_fail(mob/user)
	if(capacitor)
		capacitor.critical_fail(user, src)

/obj/item/gun/energy/laser/prototype/special_check(mob/user)
	if(is_charging && chargetime)
		to_chat(user, SPAN_DANGER("\The [src] is already charging!"))
		return 0
	if(chargetime)
		user.visible_message(
			SPAN_DANGER("\The [user] begins charging \the [src]!"),
			SPAN_DANGER("You begin charging \the [src]!"),
			SPAN_DANGER("You hear a low pulsing roar!"))
		is_charging = TRUE
		if(!do_after(user, chargetime))
			is_charging = FALSE
			return 0
		is_charging = FALSE
	if(user.get_active_hand() != src)
		return 0
	return ..()

/obj/item/gun/energy/laser/prototype/verb/rename_gun()
	set name = "Name Prototype"
	set category = "Object"
	set desc = "Name your invention so that its glory might be eternal"
	set src in usr

	var/mob/M = usr
	var/input = sanitize(tgui_input_text(M, "What do you want to name the gun?", "Name Prototype", "", MAX_NAME_LEN))
	if(src && input && !M.stat && in_range(M, src))
		name = input
		to_chat(M, "You name the gun [input]. Say hello to your new friend.")
		named = TRUE
		return 1

/obj/item/gun/energy/laser/prototype/verb/describe_gun()
	set name = "Describe Prototype"
	set category = "Object"
	set desc = "Describe your invention so that its glory might be eternal"
	set src in usr

	var/mob/M = usr
	var/input = sanitize(tgui_input_text(M, "What do you want to describe the gun as?", "Describe Prototype"))
	if(src && input && !M.stat && in_range(M, src))
		desc = input
		to_chat(M, "You describe the gun as [input]. Say hello to your new friend.")
		described = TRUE
		return 1

/obj/item/gun/energy/laser/prototype/proc/get_print_info()
	. = ""
	var/obj/item/projectile/P_type = projectile_type
	if(P_type)
		. += "Burst: [burst]<br>"
		. += "Projectile: [initial(P_type.name)]<br>"
		. += "Damage: [initial(P_type.damage)]<br>"
		. += "Reliability: [reliability]<br>"
	return .
