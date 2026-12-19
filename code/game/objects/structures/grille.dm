/obj/structure/grille
	name = "grille"
	desc = "A flimsy lattice of metal rods, with screws to secure it to the floor."
	icon = 'icons/obj/smooth_structures/grille.dmi'
	icon_state = "grille-0"
	color = COLOR_STEEL
	layer = 2.9
	density = TRUE
	anchored = TRUE
	obj_flags = OBJ_FLAG_CONDUCTIBLE
	explosion_resistance = 1
	rad_resistance_modifier = 0.1
	health_max = 10
	health_resistances = list(
		BRUTE = 0.1
	)
	damage_hitsound = 'sounds/effects/grillehit.ogg'
	var/init_material = MATERIAL_STEEL
	var/tmp/grille_junction = 0

/obj/structure/grille/get_material()
	return material

/obj/structure/grille/Initialize(mapload, new_material)
	. = ..()
	if(!new_material)
		new_material = init_material
	material = SSmaterials.get_material_by_name(new_material)
	if(!istype(material))
		..()
		return INITIALIZE_HINT_QDEL

	var/broken = is_broken()
	name = "[broken ? "broken " : null][material.display_name] grille"
	desc = "[broken ? "The remains of a" : "A"] lattice of [material.display_name] rods, with screws to secure it to the floor."
	color =  material.icon_colour
	if(!broken)
		set_max_health(max(1, round(material.integrity / 15)))
	update_connections(1)
	update_icon()

/obj/structure/grille/Destroy()
	var/turf/location = loc
	. = ..()
	for(var/obj/structure/grille/G in orange(1, location))
		G.update_connections()
		G.queue_icon_update()

/obj/structure/grille/update_connections(propagate = FALSE)
	var/list/grille_dirs = list()
	var/new_junction = 0

	for(var/direction in GLOB.cardinal)
		var/turf/T = get_step(src, direction)
		for(var/obj/structure/grille/G in T)
			if(!G.can_visually_connect())
				continue
			grille_dirs += direction
			new_junction |= direction
			break

	for(var/direction in GLOB.alldirs)
		if(direction in GLOB.cardinal)
			continue
		var/turf/T = get_step(src, direction)
		for(var/obj/structure/grille/G in T)
			if(G.can_visually_connect())
				grille_dirs += direction
				break

	if((new_junction & NORTH) && (new_junction & EAST) && (NORTHEAST in grille_dirs))
		new_junction |= (1<<4)
	if((new_junction & SOUTH) && (new_junction & EAST) && (SOUTHEAST in grille_dirs))
		new_junction |= (1<<5)
	if((new_junction & SOUTH) && (new_junction & WEST) && (SOUTHWEST in grille_dirs))
		new_junction |= (1<<6)
	if((new_junction & NORTH) && (new_junction & WEST) && (NORTHWEST in grille_dirs))
		new_junction |= (1<<7)

	connections = dirs_to_corner_states(grille_dirs)
	other_connections = connections.Copy()
	grille_junction = new_junction
	icon_state = is_broken() ? "brokengrille" : "grille-[grille_junction]"

	if(propagate)
		for(var/obj/structure/grille/G in orange(1, src))
			G.update_connections()
			G.queue_icon_update()

/obj/structure/grille/on_update_icon()
	if(is_broken())
		icon_state = "brokengrille"
	else
		icon_state = "grille-[grille_junction]"

/obj/structure/grille/proc/is_on_frame()
	return (locate(/obj/structure/wall_frame) in loc) || (locate(/obj/structure/low_wall) in loc)

/obj/structure/grille/Bumped(atom/user)
	if(ismob(user)) shock(user, 70)

/obj/structure/grille/attack_hand(mob/user as mob)

	user.setClickCooldown(CLICK_CD_ATTACK)
	playsound(loc, 'sounds/effects/grillehit.ogg', 80, 1)
	user.do_attack_animation(src)

	var/damage_dealt = 1
	var/attack_message = "kicks"
	if(istype(user,/mob/living/carbon/human))
		var/mob/living/carbon/human/H = user
		if(H.species.can_shred(H))
			attack_message = "mangles"
			damage_dealt = 5

	if(shock(user, 70))
		return

	if(MUTATION_HULK in user.mutations)
		damage_dealt += 5
	else
		damage_dealt += 1

	attack_generic(user,damage_dealt,attack_message)

/obj/structure/grille/CanPass(atom/movable/mover, turf/target, height=0, air_group=0)
	if(air_group || (height==0)) return 1
	if(istype(mover) && mover.checkpass(PASS_FLAG_GRILLE))
		return 1
	else
		if(istype(mover, /obj/item/projectile))
			return prob(30)
		else
			return !density

/obj/structure/grille/bullet_act(obj/item/projectile/Proj)
	if(!Proj)	return

	//Flimsy grilles aren't so great at stopping projectiles. However they can absorb some of the impact
	var/damage = Proj.get_structure_damage()
	var/passthrough = 0

	if(!damage) return

	//20% chance that the grille provides a bit more cover than usual. Support structure for example might take up 20% of the grille's area.
	//If they click on the grille itself then we assume they are aiming at the grille itself and the extra cover behaviour is always used.
	switch(Proj.damage_type)
		if(BRUTE)
			//bullets
			if(Proj.original == src || prob(20))
				Proj.damage *= between(0, Proj.damage/60, 0.5)
				if(prob(max((damage-10)/25, 0))*100)
					passthrough = 1
			else
				Proj.damage *= between(0, Proj.damage/60, 1)
				passthrough = 1
		if(BURN)
			//beams and other projectiles are either blocked completely by grilles or stop half the damage.
			if(!(Proj.original == src || prob(20)))
				Proj.damage *= 0.5
				passthrough = 1

	if(passthrough)
		. = PROJECTILE_CONTINUE
		damage = between(0, (damage - Proj.damage)*(Proj.damage_type == BRUTE? 0.4 : 1), 10) //if the bullet passes through then the grille avoids most of the damage

	damage_health(damage, Proj.damage_type)

/obj/structure/grille/attackby(obj/item/W as obj, mob/user as mob)
	if(user.a_intent == I_HURT)
		if(!(W.obj_flags & OBJ_FLAG_CONDUCTIBLE) || !shock(user, 70))
			..()
		return
	if(isWirecutter(W))
		if(!shock(user, 100))
			playsound(loc, 'sounds/items/Wirecutter.ogg', 100, 1)
			new /obj/item/stack/material/rods(get_turf(src), is_broken() ? 1 : 2, material.name)
			qdel(src)
		return
	if((isScrewdriver(W)) && (istype(loc, /turf/simulated) || anchored))
		if(!shock(user, 90))
			playsound(loc, 'sounds/items/Screwdriver.ogg', 100, 1)
			anchored = !anchored
			user.visible_message(SPAN_NOTICE("[user] [anchored ? "fastens" : "unfastens"] the grille."), \
								 SPAN_NOTICE("You have [anchored ? "fastened the grille to" : "unfastened the grill from"] the floor."))
			update_connections(1)
			update_icon()
		return

//window placing
	if(istype(W,/obj/item/stack/material))
		var/obj/item/stack/material/ST = W
		if(ST.material.opacity > 0.7)
			return 0

		var/dir_to_set = 5
		if(!is_on_frame())
			if(loc == user.loc)
				dir_to_set = user.dir
			else
				dir_to_set = get_dir(loc, user)
				if(dir_to_set & (dir_to_set - 1)) //Only works for cardinal direcitons, diagonals aren't supposed to work like this.
					to_chat(user, SPAN_NOTICE("You can't reach."))
					return
		place_window(user, loc, dir_to_set, ST)
		return

	if(!(W.obj_flags & OBJ_FLAG_CONDUCTIBLE) || !shock(user, 70))
		..()

/obj/structure/grille/handle_death_change(new_death_state)
	if(new_death_state)
		visible_message(SPAN_WARNING("\The [src] falls to pieces!"))
		new /obj/item/stack/material/rods(get_turf(src), 1, material.name)
		new /obj/structure/grille/broken(get_turf(src), material.name)
		qdel(src)

// shock user with probability prb (if all connections & power are working)
// returns 1 if shocked, 0 otherwise

/obj/structure/grille/proc/shock(mob/user as mob, prb)
	if(!anchored || is_broken())		// anchored/destroyed grilles are never connected
		return 0
	if(material && !material.conductive)
		return 0
	if(!prob(prb))
		return 0
	if(!in_range(src, user))//To prevent TK and exosuit users from getting shocked
		return 0
	var/turf/T = get_turf(src)
	var/obj/structure/cable/C = T.get_cable_node()
	if(C)
		if(electrocute_mob(user, C, src))
			if(C.powernet)
				C.powernet.trigger_warning()
			var/datum/effect/effect/system/spark_spread/s = new /datum/effect/effect/system/spark_spread
			s.set_up(3, 1, src)
			s.start()
			if(user.stunned)
				return 1
		else
			return 0
	return 0

/obj/structure/grille/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(!is_broken() && exposed_temperature > material.melting_point)
		damage_health(1, BURN)
	..()

/obj/structure/grille/broken
	name = "broken grille"
	desc = "The remains of a flimsy lattice of metal rods, with screws to secure it to the floor."
	icon_state = "broken"
	health_max = 3
	density = FALSE

/obj/structure/grille/broken/handle_death_change(new_death_state)
	if(new_death_state)
		visible_message(SPAN_WARNING("The remains of \the [src] break apart!"))
		new /obj/item/stack/material/rods(get_turf(src), 1, material.name)
		qdel(src)

/obj/structure/grille/proc/is_broken()
	return istype(src, /obj/structure/grille/broken)

/obj/structure/grille/cult
	name = "cult grille"
	desc = "A matrice built out of an unknown material, with some sort of force field blocking air around it."
	init_material = MATERIAL_CULT

/obj/structure/grille/cult/CanPass(atom/movable/mover, turf/target, height = 1.5, air_group = 0)
	if(air_group)
		return 0 //Make sure air doesn't drain
	..()

/proc/place_grille(mob/user, loc, obj/item/stack/material/rods/ST)
	if(ST.in_use)
		return
	if(ST.get_amount() < 2)
		to_chat(user, SPAN_WARNING("You need at least two rods to do this."))
		return
	to_chat(user, SPAN_NOTICE("Assembling grille..."))
	ST.in_use = 1
	if (!do_after(user, 1 SECOND, bonus_percentage = 50))
		ST.in_use = 0
		return
	if(!ST.use(2))
		return
	var/obj/structure/grille/F = new /obj/structure/grille(loc, ST.material.name)
	to_chat(user, SPAN_NOTICE("You assemble a grille"))
	ST.in_use = 0
	F.add_fingerprint(user)

/*
/obj/structure/grille/CanPathingPass(obj/item/card/id/ID, to_dir, atom/movable/caller, no_id = FALSE)
	. = !density
	if(caller)
		. = . || (caller.pass_flags & PASSGRILLE)
*/
