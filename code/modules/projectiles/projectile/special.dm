/obj/item/projectile/ion
	name = "ion bolt"
	icon_state = "ion"
	fire_sound = 'sounds/weapons/Laser.ogg'
	damage = 0
	damage_type = BURN
	damage_flags = 0
	nodamage = TRUE
	var/heavy_effect_range = 1
	var/light_effect_range = 2

/obj/item/projectile/ion/on_impact(atom/A)
	empulse(A, heavy_effect_range, light_effect_range)
	return 1

/obj/item/projectile/ion/small
	name = "ion pulse"
	heavy_effect_range = 0
	light_effect_range = 1

/obj/item/projectile/ion/tiny
	heavy_effect_range = 0
	light_effect_range = 0

/obj/item/projectile/bullet/gyro
	name ="explosive bolt"
	icon_state= "bolter"
	damage = 60
	damage_flags = DAM_BULLET | DAM_SHARP | DAM_EDGE

/obj/item/projectile/bullet/gyro/on_hit(atom/target, blocked = 0)
	explosion(target, -1, 0, 2)
	return 1

/obj/item/projectile/temp
	name = "freeze beam"
	icon_state = "ice_2"
	fire_sound = 'sounds/weapons/pulse3.ogg'
	damage = 0
	damage_type = BURN
	damage_flags = 0
	nodamage = TRUE
	var/firing_temperature = -40 // Temperature that will be added to the target

/obj/item/projectile/temp/on_hit(atom/target, blocked = 0)
	if(istype(target, /mob/living))
		var/mob/living/M = target
		var/thermal_protection = 1
		if(firing_temperature <= 0)
			thermal_protection = M.get_cold_protection(M.bodytemperature + firing_temperature) // target temp
		else
			thermal_protection = M.get_heat_protection(M.bodytemperature + firing_temperature)

		var/temp_damage = round(firing_temperature*(1-thermal_protection), 1)
		if(thermal_protection < 1)
			if((M.bodytemperature + temp_damage) > 3) // So you don't go below arbitrary "minimum" temperature
				M.bodytemperature += temp_damage
			else
				M.bodytemperature = 3
	return 1

/obj/item/projectile/temp/heat
	name = "heat beam"
	icon_state = "heat"
	firing_temperature = 40

/obj/item/projectile/meteor
	name = "meteor"
	icon = 'icons/obj/meteor.dmi'
	icon_state = "small"
	damage = 0
	damage_type = BRUTE
	nodamage = TRUE

/obj/item/projectile/meteor/Initialize()
	. = ..()
	SpinAnimation()

/obj/item/projectile/meteor/Bump(atom/A, forced=0)
	if(!istype(A))
		return
	if(A == firer)
		forceMove(A.loc)
		return
	A.ex_act(2)
	playsound(src.loc, 'sounds/effects/meteorimpact.ogg', 40, 1)
	for(var/mob/M in range(10, src))
		if(!M.stat && !istype(M, /mob/living/silicon/ai))
			shake_camera(M, 3, 1)
	qdel(src)
	return TRUE

/obj/item/projectile/energy/floramut
	name = "alpha somatoray"
	icon_state = "energy"
	fire_sound = 'sounds/effects/stealthoff.ogg'
	damage = 0
	damage_type = TOX
	nodamage = TRUE

/obj/item/projectile/energy/floramut/on_hit(atom/target, blocked = 0)
	var/mob/living/M = target
	if(ishuman(target))
		var/mob/living/carbon/human/H = M
		if((H.species.species_flags & SPECIES_FLAG_IS_PLANT) && (H.nutrition < 500))
			if(prob(15))
				H.apply_damage((rand(30,80)),IRRADIATE, damage_flags = DAM_DISPERSED)
				H.Weaken(5)
				for (var/mob/V in viewers(src))
					V.show_message(SPAN_WARNING("[M] writhes in pain as \his vacuoles boil."), 3, SPAN_WARNING("You hear the crunching of leaves."), 2)
			if(prob(35))
				if(prob(80))
					randmutb(M)
					domutcheck(M,null)
				else
					randmutg(M)
					domutcheck(M,null)
			else
				M.adjustFireLoss(rand(5,15))
				M.show_message(SPAN_DANGER("The radiation beam singes you!"))
	else if(istype(target, /mob/living/carbon/))
		M.show_message(SPAN_NOTICE("The radiation beam dissipates harmlessly through your body."))
	else
		return 1

/obj/item/projectile/energy/floramut/gene
	name = "gamma somatoray"
	icon_state = "energy2"
	fire_sound = 'sounds/effects/stealthoff.ogg'
	damage = 0
	damage_type = TOX
	nodamage = TRUE
	var/decl/plantgene/gene = null

/obj/item/projectile/energy/florayield
	name = "beta somatoray"
	icon_state = "energy2"
	fire_sound = 'sounds/effects/stealthoff.ogg'
	damage = 0
	damage_type = TOX
	nodamage = TRUE

/obj/item/projectile/energy/florayield/on_hit(atom/target, blocked = 0)
	var/mob/M = target
	if(ishuman(target)) //These rays make plantmen fat.
		var/mob/living/carbon/human/H = M
		if((H.species.species_flags & SPECIES_FLAG_IS_PLANT) && (H.nutrition < 500))
			H.adjust_nutrition(30)
	else if (istype(target, /mob/living/carbon/))
		M.show_message(SPAN_NOTICE("The radiation beam dissipates harmlessly through your body."))
	else
		return 1


/obj/item/projectile/beam/mindflayer
	name = "flayer ray"

/obj/item/projectile/beam/mindflayer/on_hit(atom/target, blocked = 0)
	if(ishuman(target))
		var/mob/living/carbon/human/M = target
		M.adjust_confusion(rand(6 SECONDS, 10 SECONDS))

/obj/item/projectile/chameleon
	name = "bullet"
	icon_state = "bullet"
	damage = 1 // stop trying to murderbone with a fake gun dumbass!!!
	embed = FALSE // nope
	nodamage = TRUE
	damage_type = PAIN
	damage_flags = 0
	muzzle_type = /obj/effect/projectile/muzzle/bullet

/obj/item/projectile/venom
	name = "venom bolt"
	icon_state = "venom"
	damage = 5 //most damage is in the reagent
	damage_type = TOX
	damage_flags = DAM_BIO
	armor_penetration = ARMOR_BIO_MINOR // soaks through a uniform, it takes real protection to stop it

/obj/item/projectile/venom/on_hit(atom/target, blocked, def_zone)
	. = ..()
	if(!.)
		return
	var/mob/living/L = target
	L.reagents?.add_reagent(/datum/reagent/toxin/venom, 5 * blocked_mult(blocked)) // only what gets past the suit or shield

/obj/item/projectile/hotgas
	name = "gas vent"
	icon_state = null
	damage_type = BURN
	damage_flags = 0
	life_span = 3
	silenced = TRUE

/obj/item/projectile/hotgas/on_hit(atom/target, blocked, def_zone)
	. = ..()
	if(isliving(target))
		var/mob/living/L = target
		to_chat(target, SPAN_WARNING("You feel a wave of heat wash over you!"))
		L.adjust_fire_stacks(rand(5,8))
		L.IgniteMob()

/obj/item/projectile/kinetic
	name = "kinetic force"
	icon_state = null
	damage = 0
	damage_type = BRUTE
	nondirectional_sprite = TRUE
	range = 5
	ignore_source_check = TRUE
	var/base_damage = 0
	var/mineral_damage = 0
	var/aoe = 1
	var/struck = FALSE

/obj/item/projectile/kinetic/on_hit(atom/target, blocked = 0, def_zone = null)
	. = ..()
	var/turf/target_turf = get_turf(target)
	if(!target_turf)
		target_turf = get_turf(src)
	if(istype(target_turf))
		strike_thing(target_turf)

/obj/item/projectile/kinetic/on_impact(atom/A)
	if(!struck && A && A.density && !isliving(A))
		var/turf/target_turf = get_turf(A)
		if(istype(target_turf))
			strike_thing(target_turf)
	return ..()

/obj/item/projectile/kinetic/proc/do_damage(turf/T, living_damage = 1, mineral_damage = 1)
	if(!istype(T))
		return
	var/pressure = 0
	var/datum/gas_mixture/environment = T.return_air()
	if(environment)
		pressure = environment.return_pressure()
	living_damage *= max(1 - (pressure / 100) * 0.75, 0)
	new /obj/effect/temp_visual/kinetic_blast(T)
	for(var/mob/living/L in T)
		L.take_overall_damage(min(living_damage, 50), 0)
		L.visible_message(SPAN_DANGER("\The [L] is hit by \the [src]!"), SPAN_DANGER("You are hit by \the [src]!"))
	if(istype(T, /turf/simulated/mineral))
		var/turf/simulated/mineral/M = T
		M.kinetic_hit(mineral_damage)

/obj/item/projectile/kinetic/proc/strike_thing(turf/target_turf)
	if(struck)
		return
	struck = TRUE
	for(var/new_target in RANGE_TURFS(target_turf, aoe))
		var/turf/aoe_turf = new_target
		do_damage(aoe_turf, max(base_damage - base_damage * get_dist(aoe_turf, target_turf) * 0.25, 0), mineral_damage)
