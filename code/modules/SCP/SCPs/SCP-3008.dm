/obj/machinery/scp3008_entrance
	name = "freestanding store entrance"
	desc = "A pair of glass retail doors standing alone against the wall. Beyond them, rows of shelving stretch impossibly far."
	icon = 'icons/obj/doors/station/door.dmi'
	icon_state = "preview"
	density = TRUE
	anchored = TRUE
	var/datum/scp3008_dimension/dimension

/obj/machinery/scp3008_entrance/Initialize()
	. = ..()
	SCP = new /datum/scp(src, "endless store", SCP_EUCLID, "3008")
	dimension = new(src)

/obj/machinery/scp3008_entrance/Destroy()
	QDEL_NULL(dimension)
	QDEL_NULL(SCP)
	return ..()

/obj/machinery/scp3008_entrance/attack_hand(mob/user)
	if(!ishuman(user))
		return ..()
	enter_dimension(user)

/obj/machinery/scp3008_entrance/proc/enter_dimension(mob/living/carbon/human/user)
	if(!user || !dimension)
		return
	if(user.z == dimension.z)
		return
	if(!dimension.ensure_dimension())
		to_chat(user, SPAN_WARNING("The doorway refuses to open."))
		return
	var/turf/dest = dimension.get_entry_turf()
	if(!dest)
		return
	user.forceMove(dest)
	to_chat(user, SPAN_WARNING("You step through the doorway. The store goes on forever in every direction."))
	hook_scp_interaction("3008", user, "exploration")
	if(SCP && SCP.research)
		SCP.research.add_research_points(10, "exploration")

/obj/machinery/scp3008_entrance/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("The aisles beyond the glass continue past where the wall of the chamber should be."))

/datum/scp3008_dimension
	var/obj/machinery/scp3008_entrance/entrance
	var/generated = FALSE
	var/z = 0
	var/turf/entry_turf
	var/turf/landing_turf
	var/turf/return_turf
	var/list/turf/floor_turfs = list()
	var/radius = 28

/datum/scp3008_dimension/New(obj/machinery/scp3008_entrance/E)
	entrance = E

/datum/scp3008_dimension/proc/ensure_dimension()
	if(generated)
		return z > 0
	z = GLOB.using_map.get_empty_zlevel()
	if(!z)
		return FALSE
	generate()
	generated = TRUE
	return TRUE

/datum/scp3008_dimension/proc/generate()
	var/cx = 128
	var/cy = 128
	for(var/x = cx - radius, x <= cx + radius, x++)
		for(var/y = cy - radius, y <= cy + radius, y++)
			var/turf/T = locate(x, y, z)
			if(!T)
				continue
			if(x == cx - radius || x == cx + radius || y == cy - radius || y == cy + radius)
				T.ChangeTurf(/turf/simulated/wall)
				continue
			T = T.ChangeTurf(/turf/simulated/floor/tiled)
			floor_turfs += T
			if(x % 6 == 0 && y % 6 != 0 && prob(70))
				new /obj/structure/table(T)
	return_turf = get_turf(entrance)
	entry_turf = locate(cx, cy, z)
	if(entry_turf)
		var/obj/structure/scp3008_exit/exit_door = new(entry_turf)
		exit_door.entrance = entrance
		landing_turf = get_step(entry_turf, SOUTH)
		if(!landing_turf)
			landing_turf = entry_turf
	spawn_staff()

/datum/scp3008_dimension/proc/spawn_staff()
	if(!length(floor_turfs))
		return
	for(var/i = 1 to 5)
		var/turf/T = pick(floor_turfs)
		if(!T || (entry_turf && get_dist(T, entry_turf) < 4))
			continue
		new /mob/living/simple_animal/hostile/scp3008_staff(T)

/datum/scp3008_dimension/proc/get_entry_turf()
	if(landing_turf && !landing_turf.density)
		return landing_turf
	if(entry_turf && !entry_turf.density)
		return entry_turf
	if(length(floor_turfs))
		return pick(floor_turfs)
	return null

/obj/structure/scp3008_exit
	name = "staff exit"
	desc = "A pair of doors plastered with a faded 'EXIT' sign. Through them lies the real world."
	density = TRUE
	anchored = TRUE
	var/obj/machinery/scp3008_entrance/entrance

/obj/structure/scp3008_exit/attack_hand(mob/user)
	. = ..()
	if(!ishuman(user))
		return
	var/turf/dest
	if(entrance && entrance.dimension)
		dest = entrance.dimension.return_turf
	if(!dest && entrance)
		dest = get_turf(entrance)
	if(!dest)
		return
	user.forceMove(dest)
	to_chat(user, SPAN_NOTICE("You push through the exit and stumble back into the real world."))

/mob/living/simple_animal/hostile/scp3008_staff
	name = "store employee"
	desc = "A tall figure in a faded yellow uniform. Where its face should be, there is nothing at all."
	icon = 'icons/mob/simple_animal/critter.dmi'
	icon_state = "otherthing"
	icon_living = "otherthing"
	icon_dead = "otherthing-dead"
	health = 60
	maxHealth = 60
	natural_weapon = /obj/item/natural_weapon/claws
	faction = "scp3008"
	movement_cooldown = 4
	ai_holder_type = null
	ai_controller_type = /datum/ai_controller/basic_hostile
	say_list_type = /datum/say_list/scp3008_staff

/mob/living/simple_animal/hostile/scp3008_staff/apply_melee_effects(atom/A)
	if(ishuman(A))
		hook_scp_combat(A, "3008", 10, 0)

/datum/say_list/scp3008_staff
	speak = list(
		"The store is now closed.",
		"Please proceed to the nearest exit.",
		"Staff only beyond this point.",
		"Have you considered the Fjordrange line?",
		"Your presence here is not permitted.",
		"Attention: unauthorized personnel detected."
	)
	emote_hear = list("recites a product number", "hums a store jingle", "shuffles its feet", "cracks its knuckles")
	emote_see = list("tilts its head", "steps forward stiffly", "stands perfectly still", "points toward the aisles")
