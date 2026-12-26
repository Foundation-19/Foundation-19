/obj/effect/landmark
	name = "landmark"
	icon = 'icons/effects/landmarks.dmi'
	icon_state = "x2"
	anchored = TRUE
	acid_resistance = -1
	simulated = FALSE
	invisibility = 101
	var/delete_me = 0

/obj/effect/landmark/New()
	..()
	tag = "landmark*[name]"

	//TODO clean up this mess
	switch(name)			//some of these are probably obsolete
		if("monkey")
			GLOB.monkeystart += loc
			delete_me = 1
			return
		if("start")
			GLOB.newplayer_start += loc
			delete_me = 1
			return
		if("JoinLate")
			GLOB.latejoin += loc
			delete_me = 1
			return
		if("JoinLateGateway")
			GLOB.latejoin_gateway += loc
			delete_me = 1
			return
		if("JoinLateCryo")
			GLOB.latejoin_cryo += loc
			delete_me = 1
			return
		if("JoinLateCyborg")
			GLOB.latejoin_cyborg += loc
			delete_me = 1
			return
		if("prisonwarp")
			GLOB.prisonwarp += loc
			delete_me = 1
			return
		if("tdome1")
			GLOB.tdome1 += loc
		if("tdome2")
			GLOB.tdome2 += loc
		if("tdomeadmin")
			GLOB.tdomeadmin += loc
		if("tdomeobserve")
			GLOB.tdomeobserve += loc
		if("prisonsecuritywarp")
			GLOB.prisonsecuritywarp += loc
			delete_me = 1
			return
		if("endgame_exit")
			endgame_safespawns += loc
			delete_me = 1
			return
		if("bluespacerift")
			endgame_exits += loc
			delete_me = 1
		if ("scp106")
			new /mob/living/carbon/human/scp106 (loc)
			delete_me = 1
			return
		if ("scp049")
			new /mob/living/carbon/human/scp049 (loc)
			delete_me = 1
			return
		if ("scp457")
			new /mob/living/simple_animal/hostile/scp457 (loc)
			delete_me = 1
			return
		if ("scp527")
			new /mob/living/carbon/human/scp527 (loc)
			delete_me = 1
		if ("scp347")
			new /mob/living/carbon/human/scp347 (loc)
			delete_me = 1
			return
		if ("scp2020")
			new /mob/living/carbon/human/scp2020 (loc)
			delete_me = 1
			return
		if ("scp173")
			new /mob/living/scp173 (loc)
			delete_me = 1
			return
		if ("scp2343")
			new /mob/living/carbon/human/scp343/scp2343 (loc)
			delete_me = 1
			return
		if ("scp999")
			new /mob/living/scp999 (loc)
			delete_me = 1
			return
		if ("scp343")
			new /mob/living/carbon/human/scp343 (loc)
			delete_me = 1
			return
		if ("scp082")
			new /mob/living/carbon/human/scp082 (loc)
			delete_me = TRUE
			return
		if("JoinLateDclass")
			GLOB.latejoin_dclass += loc
			delete_me = 1
			return
		if("JoinLateComms")
			GLOB.latejoin_comms += loc
			delete_me = 1
			return
		if("NewPlayer")
			GLOB.new_player += loc
			delete_me = 1
			return

	landmarks_list += src
	return 1

/obj/effect/landmark/proc/delete()
	delete_me = 1

/obj/effect/landmark/Initialize()
	. = ..()
	if(delete_me)
		return INITIALIZE_HINT_QDEL

/obj/effect/landmark/Destroy()
	landmarks_list -= src
	return ..()

/obj/effect/landmark/start
	name = "start"
	icon = 'icons/mob/screen1.dmi'
	icon_state = "x"
	anchored = TRUE
	invisibility = 101

/obj/effect/landmark/start/New()
	..()
	tag = "start*[name]"
	return 1

//Costume spawner landmarks
/obj/effect/landmark/costume/New() //costume spawner, selects a random subclass and disappears

	var/list/options = typesof(/obj/effect/landmark/costume)
	var/PICK= options[rand(1,options.len)]
	new PICK(src.loc)
	delete_me = 1

//SUBCLASSES.  Spawn a bunch of items and disappear likewise
/obj/effect/landmark/costume/chameleon/New()
	new /obj/item/clothing/mask/chameleon(src.loc)
	new /obj/item/clothing/under/chameleon(src.loc)
	new /obj/item/clothing/glasses/chameleon(src.loc)
	new /obj/item/clothing/shoes/chameleon(src.loc)
	new /obj/item/clothing/gloves/chameleon(src.loc)
	new /obj/item/clothing/suit/chameleon(src.loc)
	new /obj/item/clothing/head/chameleon(src.loc)
	new /obj/item/storage/backpack/chameleon(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/gladiator/New()
	new /obj/item/clothing/under/gladiator(src.loc)
	new /obj/item/clothing/head/helmet/gladiator(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/madscientist/New()
	new /obj/item/clothing/under/gimmick/rank/captain/suit(src.loc)
	new /obj/item/clothing/head/flatcap(src.loc)
	new /obj/item/clothing/suit/storage/toggle/labcoat/mad(src.loc)
	new /obj/item/clothing/glasses/prescription/gglasses(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/elpresidente/New()
	new /obj/item/clothing/under/gimmick/rank/captain/suit(src.loc)
	new /obj/item/clothing/head/flatcap(src.loc)
	new /obj/item/clothing/mask/smokable/cigarette/cigar/havana(src.loc)
	new /obj/item/clothing/shoes/jackboots(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/nyangirl/New()
	new /obj/item/clothing/under/schoolgirl(src.loc)
	new /obj/item/clothing/head/kitty(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/maid/New()
	new /obj/item/clothing/under/blackskirt(src.loc)
	var/CHOICE = pick( /obj/item/clothing/head/beret , /obj/item/clothing/head/rabbitears )
	new CHOICE(src.loc)
	new /obj/item/clothing/glasses/blindfold(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/butler/New()
	new /obj/item/clothing/accessory/wcoat/black(src.loc)
	new /obj/item/clothing/under/suit_jacket(src.loc)
	new /obj/item/clothing/head/that(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/scratch/New()
	new /obj/item/clothing/gloves/white(src.loc)
	new /obj/item/clothing/shoes/white(src.loc)
	new /obj/item/clothing/under/scratch(src.loc)
	if (prob(30))
		new /obj/item/clothing/head/cueball(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/prig/New()
	new /obj/item/clothing/accessory/wcoat/black(src.loc)
	new /obj/item/clothing/glasses/monocle(src.loc)
	var/CHOICE= pick( /obj/item/clothing/head/bowler, /obj/item/clothing/head/that)
	new CHOICE(src.loc)
	new /obj/item/clothing/shoes/black(src.loc)
	new /obj/item/cane(src.loc)
	new /obj/item/clothing/under/sl_suit(src.loc)
	new /obj/item/clothing/mask/fakemoustache(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/plaguedoctor/New()
	new /obj/item/clothing/suit/bio_suit/plaguedoctorsuit(src.loc)
	new /obj/item/clothing/head/plaguedoctorhat(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/nightowl/New()
	new /obj/item/clothing/under/owl(src.loc)
	new /obj/item/clothing/mask/gas/owl_mask(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/waiter/New()
	new /obj/item/clothing/under/waiter(src.loc)
	var/CHOICE= pick( /obj/item/clothing/head/kitty, /obj/item/clothing/head/rabbitears)
	new CHOICE(src.loc)
	new /obj/item/clothing/suit/apron(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/pirate/New()
	new /obj/item/clothing/under/pirate(src.loc)
	new /obj/item/clothing/suit/pirate(src.loc)
	var/CHOICE = pick( /obj/item/clothing/head/pirate , /obj/item/clothing/mask/bandana/red)
	new CHOICE(src.loc)
	new /obj/item/clothing/glasses/eyepatch(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/commie/New()
	new /obj/item/clothing/under/soviet(src.loc)
	new /obj/item/clothing/head/ushanka(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/imperium_monk/New()
	new /obj/item/clothing/suit/imperium_monk(src.loc)
	if (prob(25))
		new /obj/item/clothing/mask/gas/cyborg(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/holiday_priest/New()
	new /obj/item/clothing/suit/holidaypriest(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/marisawizard/fake/New()
	new /obj/item/clothing/head/wizard/marisa/fake(src.loc)
	new/obj/item/clothing/suit/wizrobe/marisa/fake(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/cutewitch/New()
	new /obj/item/clothing/under/sundress(src.loc)
	new /obj/item/clothing/head/witchwig(src.loc)
	new /obj/item/staff/broom(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/fakewizard/New()
	new /obj/item/clothing/suit/wizrobe/fake(src.loc)
	new /obj/item/clothing/head/wizard/fake(src.loc)
	new /obj/item/staff/(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/sexyclown/New()
	new /obj/item/clothing/mask/gas/sexyclown(src.loc)
	new /obj/item/clothing/under/sexyclown(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/sexymime/New()
	new /obj/item/clothing/mask/gas/sexymime(src.loc)
	new /obj/item/clothing/under/sexymime(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/savagehunter/New()
	new /obj/item/clothing/mask/spirit(src.loc)
	new /obj/item/clothing/under/savage_hunter(src.loc)
	delete_me = 1

/obj/effect/landmark/costume/savagehuntress/New()
	new /obj/item/clothing/mask/spirit(src.loc)
	new /obj/item/clothing/under/savage_hunter/female(src.loc)
	delete_me = 1

/obj/effect/landmark/ruin
	var/datum/map_template/ruin/ruin_template

/obj/effect/landmark/ruin/New(loc, my_ruin_template)
	name = "ruin_[sequential_id(/obj/effect/landmark/ruin)]"
	..(loc)
	ruin_template = my_ruin_template
	GLOB.ruin_landmarks |= src

/obj/effect/landmark/ruin/Destroy()
	GLOB.ruin_landmarks -= src
	ruin_template = null
	return ..()

// Fauna spawner map effects ported from Aurora.3 and adapted to Foundation-19.

GLOBAL_LIST_EMPTY(fauna_spawners)
GLOBAL_LIST_EMPTY(mob_waypoints)
GLOBAL_LIST_EMPTY(organized_spawn_points)

/obj/effect/landmark/fauna_spawner
	name = "Mob spawner"
	desc = "A mob spawner you're not supposed to see"
	icon = 'icons/effects/mapping_helpers.dmi'
	anchored = TRUE
	simulated = FALSE
	invisibility = 101
	var/first_spawn_done = FALSE
	var/spawning_enabled = FALSE
	var/auto_start = TRUE
	var/list/active_mobs = list()
	var/max_active_mobs = 5
	var/list/mob_choices = list()
	var/min_spawn_cooldown = 5
	var/max_spawn_cooldown = 10
	var/obj/effect/landmark/mob_waypoint/waypoint = null

/obj/effect/landmark/fauna_spawner/Initialize()
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return .
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(mob_died))
	GLOB.fauna_spawners |= src
	return INITIALIZE_HINT_LATELOAD

/obj/effect/landmark/fauna_spawner/LateInitialize()
	var/list/z_waypoints = LAZYACCESS(GLOB.mob_waypoints, "[z]")
	if(islist(z_waypoints))
		for(var/obj/effect/landmark/mob_waypoint/W in z_waypoints)
			if(!QDELETED(W) && W.z == z)
				waypoint = W
				break
	if(!istype(waypoint))
		qdel(src)
		return
	if(auto_start)
		start_spawning()

/obj/effect/landmark/fauna_spawner/Destroy()
	spawning_enabled = FALSE
	UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH)
	for(var/mob/m in active_mobs)
		if(m && !QDELETED(m))
			UnregisterSignal(m, COMSIG_PARENT_QDELETING)
	active_mobs.Cut()
	GLOB.fauna_spawners -= src
	return ..()

/obj/effect/landmark/fauna_spawner/proc/start_spawning()
	if(spawning_enabled)
		return
	spawning_enabled = TRUE
	spawn()
		while(spawning_enabled && !QDELETED(src))
			for(var/i = length(active_mobs); i >= 1; i--)
				var/mob/living/M = active_mobs[i]
				if(!M || QDELETED(M) || M.stat == DEAD)
					active_mobs.Cut(i, i+1)
			if(length(active_mobs) < max_active_mobs)
				spawn_mob()
			sleep(rand(min_spawn_cooldown, max_spawn_cooldown) SECONDS)

/obj/effect/landmark/fauna_spawner/proc/spawn_mob()
	if(!mob_choices || !length(mob_choices))
		return
	var/mob_type
	var/move_speed = 5
	var/choice
	if(!first_spawn_done)
		choice = mob_choices[1]
		first_spawn_done = TRUE
	else
		choice = pick(mob_choices)
	if(islist(choice))
		mob_type = choice["type"]
		move_speed = choice["speed"]
	else
		mob_type = choice
	if(!mob_type)
		return
	var/mob/living/new_mob = new mob_type(src.loc)
	if(!new_mob)
		return
	active_mobs += new_mob
	RegisterSignal(new_mob, COMSIG_PARENT_QDELETING, PROC_REF(mob_deleted))
	if(src.waypoint && istype(new_mob, /mob/living/simple_animal/hostile))
		var/mob/living/simple_animal/hostile/H = new_mob
		spawn()
			lead_the_mob(H, src.waypoint, move_speed)

/obj/effect/landmark/fauna_spawner/proc/lead_the_mob(mob/living/simple_animal/hostile/H, obj/effect/landmark/mob_waypoint/W, move_speed = 5)
	if(!H || QDELETED(H) || !W || QDELETED(W))
		return
	var/turf/destination = get_turf(W)
	if(!destination)
		return
	var/move_delay = max(1, move_speed)
	while(!QDELETED(H) && !QDELETED(W) && H.stat != DEAD)
		var/turf/current_turf = get_turf(H)
		if(!current_turf || current_turf == destination)
			break
		if(!step_to(H, destination))
			break
		sleep(move_delay)

/obj/effect/landmark/fauna_spawner/proc/mob_died(datum/source, mob/living/mob_ref, gibbed)
	SIGNAL_HANDLER
	if(!mob_ref)
		return
	if(mob_ref in active_mobs)
		active_mobs -= mob_ref
		UnregisterSignal(mob_ref, COMSIG_PARENT_QDELETING)
	for(var/i = length(active_mobs); i >= 1; i--)
		var/mob/living/M = active_mobs[i]
		if(!M || QDELETED(M) || M.stat == DEAD)
			active_mobs.Cut(i, i+1)

/obj/effect/landmark/fauna_spawner/proc/mob_deleted(datum/source, force)
	SIGNAL_HANDLER
	if(source in active_mobs)
		active_mobs -= source

/obj/effect/landmark/fauna_spawner/proc/stop_spawning()
	spawning_enabled = FALSE

/proc/activate_fauna_spawners(z)
	if(!islist(GLOB.fauna_spawners) || !length(GLOB.fauna_spawners))
		return
	for(var/obj/effect/landmark/fauna_spawner/S in GLOB.fauna_spawners)
		if(S && S.z == z)
			S.start_spawning()

/obj/effect/landmark/fauna_spawner/organized
	name = "Organized mob spawner"
	desc = "You are not supposed to see this!"
	icon = 'icons/effects/mapping_helpers.dmi'
	anchored = TRUE
	simulated = FALSE
	invisibility = 101
	min_spawn_cooldown = 20
	max_spawn_cooldown = 25
	max_active_mobs = 15
	var/spawn_points_to_pick
	var/min_spawn = 2
	var/max_spawn = 3
	var/one_spawn_per_point = FALSE

/obj/effect/landmark/fauna_spawner/organized/spawn_mob()
	if(!mob_choices || !length(mob_choices))
		return
	var/obj/effect/landmark/organized_spawn_point/SP
	var/list/available_points = list()
	for(var/obj/effect/landmark/organized_spawn_point/point in GLOB.organized_spawn_points)
		if(point.z == src.z)
			available_points += point
	var/list/chosen_group = list()
	if(LAZYLEN(available_points))
		var/loop_amount = !spawn_points_to_pick ? rand(min_spawn, max_spawn) : spawn_points_to_pick
		for(var/i in 1 to loop_amount)
			if(!length(available_points))
				break
			var/obj/effect/landmark/organized_spawn_point/spawn_point
			if(one_spawn_per_point)
				spawn_point = pick_n_take(available_points)
			else
				spawn_point = pick(available_points)
			if(spawn_point.z == src.z)
				chosen_group += spawn_point
	for(SP in chosen_group)
		if(length(active_mobs) >= max_active_mobs)
			return
		var/turf/T = get_turf(SP)
		if(!T)
			continue
		var/mob_type
		var/move_speed = 5
		var/choice = pick(mob_choices)
		if(islist(choice))
			mob_type = choice["type"]
			move_speed = choice["speed"]
		else
			mob_type = choice
		if(!mob_type)
			continue
		var/mob/living/new_mob = new mob_type(T)
		if(!new_mob)
			continue
		active_mobs += new_mob
		RegisterSignal(new_mob, COMSIG_PARENT_QDELETING, PROC_REF(mob_deleted))
		if(src.waypoint && istype(new_mob, /mob/living/simple_animal/hostile))
			var/mob/living/simple_animal/hostile/H = new_mob
			INVOKE_ASYNC(src, PROC_REF(lead_the_mob), H, waypoint, move_speed)

/obj/effect/landmark/organized_spawn_point
	name = "spawn point"
	icon = 'icons/effects/mapping_helpers.dmi'

/obj/effect/landmark/organized_spawn_point/Initialize()
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return .
	GLOB.organized_spawn_points += src

/obj/effect/landmark/organized_spawn_point/Destroy()
	GLOB.organized_spawn_points -= src
	return ..()

/obj/effect/landmark/mob_waypoint
	name = "mob waypoint"
	var/list/registered_z_levels = null

/obj/effect/landmark/mob_waypoint/Initialize(mapload)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return .
	for(var/i in GetConnectedZlevels(z))
		LAZYADDASSOCLIST(GLOB.mob_waypoints, "[i]", src)
		LAZYADD(registered_z_levels, i)

/obj/effect/landmark/mob_waypoint/Destroy()
	if(registered_z_levels)
		for(var/i in registered_z_levels)
			LAZYREMOVEASSOC(GLOB.mob_waypoints, "[i]", src)
		registered_z_levels = null
	return ..()
