/obj/machinery/beehive
	name = "apiary"
	icon = 'icons/obj/beekeeping.dmi'
	icon_state = "beehive-0"
	desc = "A wooden box designed specifically to house our buzzling buddies. Far more efficient than traditional hives. Just insert a frame and a queen, close it up, and you're good to go!"
	density = TRUE
	anchored = TRUE
	layer = BELOW_OBJ_LAYER

	var/closed = 0
	var/bee_count = 0 // Percent
	var/smoked = 0 // Timer
	var/honeycombs = 0 // Percent
	var/frames = 0
	var/maxFrames = 5
	var/list/owned_bee_swarms = list()

/obj/machinery/beehive/Initialize()
	. = ..()
	update_icon()

/obj/machinery/beehive/on_update_icon()
	cut_overlays()
	icon_state = "beehive-[closed]"
	if(closed)
		add_overlay("lid")
	if(frames)
		add_overlay("empty[frames]")
	if(honeycombs >= 100)
		add_overlay("full[round(honeycombs / 100)]")
	if(!smoked)
		switch(bee_count)
			if(1 to 20)
				add_overlay("bees1")
			if(21 to 40)
				add_overlay("bees2")
			if(41 to 60)
				add_overlay("bees3")
			if(61 to 80)
				add_overlay("bees4")
			if(81 to 100)
				add_overlay("bees5")

/obj/machinery/beehive/examine(mob/user)
	. = ..()
	if(!closed)
		to_chat(user, "The lid is open.")

/obj/machinery/beehive/attackby(obj/item/I, mob/user)
	if(isCrowbar(I))
		closed = !closed
		user.visible_message(SPAN_NOTICE("\The [user] [closed ? "closes" : "opens"] \the [src]."), SPAN_NOTICE("You [closed ? "close" : "open"] \the [src]."))
		update_icon()
		return
	else if(isWrench(I))
		anchored = !anchored
		user.visible_message(SPAN_NOTICE("\The [user] [anchored ? "wrenches" : "unwrenches"] \the [src]."), SPAN_NOTICE("You [anchored ? "wrench" : "unwrench"] \the [src]."))
		if(!smoked && !anchored && bee_count > 10)
			visible_message(SPAN_WARNING("The bees don't like their home being moved!"))
			release_bees(0.1, 5)
		return
	else if(istype(I, /obj/item/bee_smoker))
		if(closed)
			to_chat(user, SPAN_NOTICE("You need to open \the [src] with a crowbar before smoking the bees."))
			return
		user.visible_message(SPAN_NOTICE("\The [user] smokes the bees in \the [src]."), SPAN_NOTICE("You smoke the bees in \the [src]."))
		smoked = 30
		update_icon()
		return
	else if(istype(I, /obj/item/honey_frame))
		if(closed)
			to_chat(user, SPAN_NOTICE("You need to open \the [src] with a crowbar before inserting \the [I]."))
			return
		if(frames >= maxFrames)
			to_chat(user, SPAN_NOTICE("There is no place for an another frame."))
			return
		var/obj/item/honey_frame/H = I
		if(H.honey)
			to_chat(user, SPAN_NOTICE("\The [I] is full with beeswax and honey, empty it in the extractor first."))
			return
		++frames
		user.visible_message(SPAN_NOTICE("\The [user] loads \the [I] into \the [src]."), SPAN_NOTICE("You load \the [I] into \the [src]."))
		update_icon()
		qdel(I)
		return
	else if(istype(I, /obj/item/bee_pack))
		var/obj/item/bee_pack/B = I
		if(B.full && bee_count)
			to_chat(user, SPAN_NOTICE("\The [src] already has bees inside."))
			return
		if(!B.full && bee_count < 90)
			to_chat(user, SPAN_NOTICE("\The [src] is not ready to split."))
			return
		if(!B.full && !smoked)
			to_chat(user, SPAN_NOTICE("Smoke \the [src] first!"))
			return
		if(closed)
			to_chat(user, SPAN_NOTICE("You need to open \the [src] with a crowbar before moving the bees."))
			return
		if(B.full)
			user.visible_message(SPAN_NOTICE("\The [user] puts the queen and the bees from \the [I] into \the [src]."), SPAN_NOTICE("You put the queen and the bees from \the [I] into \the [src]."))
			bee_count = 20
			B.empty()
		else
			user.visible_message(SPAN_NOTICE("\The [user] puts bees and larvae from \the [src] into \the [I]."), SPAN_NOTICE("You put bees and larvae from \the [src] into \the [I]."))
			bee_count /= 2
			B.fill()
		update_icon()
		return
	else if(istype(I, /obj/item/device/scanner/plant))
		to_chat(user, SPAN_NOTICE("Scan result of \the [src]..."))
		to_chat(user, "Beehive is [bee_count ? "[round(bee_count)]% full" : "empty"].[bee_count > 90 ? " Colony is ready to split." : ""]")
		if(frames)
			to_chat(user, "[frames] frames installed, [round(honeycombs / 100)] filled.")
			if(honeycombs < frames * 100)
				to_chat(user, "Next frame is [round(honeycombs % 100)]% full.")
		else
			to_chat(user, "No frames installed.")
		if(smoked)
			to_chat(user, "The hive is smoked.")
		return 1
	else if(isScrewdriver(I))
		if(bee_count)
			to_chat(user, SPAN_NOTICE("You can't dismantle \the [src] with these bees inside."))
			return
		to_chat(user, SPAN_NOTICE("You start dismantling \the [src]..."))
		playsound(loc, 'sounds/items/Screwdriver.ogg', 50, 1)
		if(do_after(user, 30, src))
			user.visible_message(SPAN_NOTICE("\The [user] dismantles \the [src]."), SPAN_NOTICE("You dismantle \the [src]."))
			if(bee_count)
				visible_message(SPAN_WARNING("The bees are furious over the destruction of their home!"))
				release_bees(1, 30)
			new /obj/item/beehive_assembly(loc)
			qdel(src)
		return

/obj/machinery/beehive/physical_attack_hand(mob/user)
	if(!closed)
		. = TRUE
		if(honeycombs < 100)
			to_chat(user, SPAN_NOTICE("There are no filled honeycombs."))
			return
		if(!smoked && bee_count)
			to_chat(user, SPAN_NOTICE("The bees won't let you take the honeycombs out like this, smoke them first."))
			visible_message(SPAN_WARNING("The bees don't like their honey being taken!"))
			release_bees(0.2, 5)
			return
		user.visible_message(SPAN_NOTICE("\The [user] starts taking the honeycombs out of \the [src]."), SPAN_NOTICE("You start taking the honeycombs out of \the [src]..."))
		while(honeycombs >= 100 && do_after(user, 30, src))
			new /obj/item/honey_frame/filled(loc)
			honeycombs -= 100
			--frames
		update_icon()
		if(honeycombs < 100)
			to_chat(user, SPAN_NOTICE("You take all filled honeycombs out."))

/obj/machinery/beehive/Process()
	if(closed && !smoked && bee_count)
		pollinate_flowers()
		update_icon()
	else if(!closed && bee_count && prob(bee_count * 0.1))
		visible_message(SPAN_NOTICE("A few curious bees float out of the open beehive to buzz around."))
		release_bees(0.1, 0, 3)
	smoked = max(0, smoked - 1)
	if(!smoked && bee_count)
		bee_count = min(bee_count * 1.005, 100)
		update_icon()

/obj/machinery/beehive/proc/release_bees(severity, angry, swarmsize = 6)
	if(bee_count < 1)
		return
	severity = clamp(severity, 0, 1)
	var/bees_to_release = round(bee_count * severity, 1)
	bee_count -= bees_to_release

	var/list/spawn_turfs = list(get_turf(src))
	for(var/turf/candidate in orange(1, src))
		if(istype(candidate, /turf/simulated/floor))
			spawn_turfs += candidate

	while(bees_to_release > 0)
		var/spawn_turf = pick(spawn_turfs)
		var/swarm_count = min(bees_to_release, swarmsize)
		if(swarm_count < 1)
			swarm_count = 1
		var/mob/living/simple_animal/bee/new_swarm = new(spawn_turf, src)
		new_swarm.feral = angry
		new_swarm.strength = swarm_count
		new_swarm.update_icon()
		bees_to_release -= swarm_count

/obj/machinery/beehive/proc/pollinate_flowers()
	var/coef = bee_count / 100
	var/trays = 0
	for(var/obj/machinery/portable_atmospherics/hydroponics/H in view(7, src))
		if(H.seed && !H.dead)
			H.health += 0.05 * coef
			++trays
	honeycombs = min(honeycombs + 0.1 * coef * min(trays, 5), frames * 100)

/obj/machinery/honey_extractor
	name = "honey extractor"
	desc = "A machine used to extract honey and wax from a beehive frame."
	icon = 'icons/obj/virology.dmi'
	icon_state = "centrifuge"
	anchored = TRUE
	density = TRUE
	construct_state = /decl/machine_construction/default/panel_closed
	uncreated_component_parts = null
	stat_immune = 0

	machine_name = "honey extractor"
	machine_desc = "Extracts liquid honey and solid blocks of wax from filled beehive frames. Requires an attached reagent container to operate."

	var/processing = 0
	var/honey = 0

/obj/machinery/honey_extractor/components_are_accessible(path)
	return !processing && ..()

/obj/machinery/honey_extractor/cannot_transition_to(state_path, mob/user)
	if(processing)
		return SPAN_NOTICE("You must wait for \the [src] to finish first!")
	return ..()

/obj/machinery/honey_extractor/attackby(obj/item/I, mob/user)
	if(processing)
		to_chat(user, SPAN_NOTICE("\The [src] is currently spinning, wait until it's finished."))
		return
	if((. = component_attackby(I, user)))
		return
	if(istype(I, /obj/item/honey_frame))
		var/obj/item/honey_frame/H = I
		if(!H.honey)
			to_chat(user, SPAN_NOTICE("\The [H] is empty, put it into a beehive."))
			return
		user.visible_message(SPAN_NOTICE("\The [user] loads \the [H] into \the [src] and turns it on."), SPAN_NOTICE("You load \the [H] into \the [src] and turn it on."))
		processing = H.honey
		icon_state = "centrifuge_moving"
		qdel(H)
		spawn(50)
			new /obj/item/honey_frame(loc)
			new /obj/item/stack/wax(loc)
			honey += processing
			processing = 0
			icon_state = "centrifuge"
	else if(istype(I, /obj/item/reagent_containers/glass))
		if(!honey)
			to_chat(user, SPAN_NOTICE("There is no honey in \the [src]."))
			return
		var/obj/item/reagent_containers/glass/G = I
		var/transferred = min(G.reagents.maximum_volume - G.reagents.total_volume, honey)
		G.reagents.add_reagent(/datum/reagent/nutriment/honey, transferred)
		honey -= transferred
		user.visible_message(SPAN_NOTICE("\The [user] collects honey from \the [src] into \the [G]."), SPAN_NOTICE("You collect [transferred] units of honey from \the [src] into \the [G]."))
		return 1

/obj/item/bee_smoker
	name = "bee smoker"
	desc = "A device used to calm down bees before harvesting honey."
	icon = 'icons/obj/device.dmi'
	icon_state = "batterer"
	w_class = ITEM_SIZE_SMALL

/obj/item/honey_frame
	name = "beehive frame"
	desc = "A frame for the beehive that the bees will fill with honeycombs."
	icon = 'icons/obj/beekeeping.dmi'
	icon_state = "honeyframe"
	w_class = ITEM_SIZE_SMALL

	var/honey = 0

/obj/item/honey_frame/filled
	name = "filled beehive frame"
	desc = "A frame for the beehive that the bees have filled with honeycombs."
	honey = 20

/obj/item/honey_frame/filled/New()
	..()
	add_overlay("honeycomb")

/obj/item/beehive_assembly
	name = "beehive assembly"
	desc = "Contains everything you need to build a beehive."
	icon = 'icons/obj/apiary_bees_etc.dmi'
	icon_state = "apiary"

/obj/item/beehive_assembly/attack_self(mob/user)
	to_chat(user, SPAN_NOTICE("You start assembling \the [src]..."))
	if(do_after(user, 4 SECONDS, src, bonus_percentage = 25))
		user.visible_message(SPAN_NOTICE("\The [user] constructs a beehive."), SPAN_NOTICE("You construct a beehive."))
		new /obj/machinery/beehive(get_turf(user))
		qdel(src)

/obj/item/stack/wax
	name = "wax"
	singular_name = "wax piece"
	desc = "Soft substance produced by bees. Used to make candles."
	icon = 'icons/obj/beekeeping.dmi'
	icon_state = "wax"

/obj/item/stack/wax/New()
	..()
	recipes = wax_recipes

var/global/list/datum/stack_recipe/wax_recipes = list(
	new/datum/stack_recipe/candle
)

/obj/item/bee_pack
	name = "bee pack"
	desc = "Contains a queen bee and some worker bees. Everything you'll need to start a hive!"
	icon = 'icons/obj/beekeeping.dmi'
	icon_state = "beepack"
	var/full = 1

/obj/item/bee_pack/New()
	..()
	add_overlay("beepack-full")

/obj/item/bee_pack/proc/empty()
	full = 0
	name = "empty bee pack"
	desc = "A stasis pack for moving bees. It's empty."
	cut_overlays()
	add_overlay("beepack-empty")

/obj/item/bee_pack/proc/fill()
	full = initial(full)
	SetName(initial(name))
	desc = initial(desc)
	cut_overlays()
	add_overlay("beepack-full")

/obj/structure/closet/crate/hydroponics/beekeeping
	name = "beekeeping crate"
	desc = "All you need to set up your own beehive."

/obj/structure/closet/crate/hydroponics/beekeeping/New()
	..()
	new /obj/item/beehive_assembly(src)
	new /obj/item/bee_smoker(src)
	new /obj/item/bee_net(src)
	new /obj/item/honey_frame(src)
	new /obj/item/honey_frame(src)
	new /obj/item/honey_frame(src)
	new /obj/item/honey_frame(src)
	new /obj/item/honey_frame(src)
	new /obj/item/bee_pack(src)
	new /obj/item/crowbar(src)

/obj/item/bee_net
	name = "bee net"
	desc = "A net for catching rogue bees."
	icon = 'icons/obj/beekeeping.dmi'
	icon_state = "bee_net"
	item_state = "bee_net"
	w_class = ITEM_SIZE_SMALL
	var/caught_bees = 0
	var/feralbees = FALSE

/obj/item/bee_net/examine(mob/user, distance)
	. = ..()
	if(caught_bees)
		to_chat(user, SPAN_NOTICE("It contains [caught_bees] bees."))
	else
		to_chat(user, SPAN_NOTICE("It is empty."))

/obj/item/bee_net/attack_self(mob/user)
	var/turf/T = get_step(get_turf(user), user.dir)
	if(T)
		for(var/mob/living/simple_animal/bee/B in T)
			capture_bees(B, user)
	..()

/obj/item/bee_net/resolve_attackby(atom/A, mob/user, click_params)
	if(istype(A, /turf))
		var/turf/T = A
		for(var/mob/living/simple_animal/bee/B in T)
			capture_bees(B, user)
			return TRUE
	else if(istype(A, /mob/living/simple_animal/bee))
		capture_bees(A, user)
		return TRUE
	else if(istype(A, /obj/machinery/beehive) && caught_bees)
		deposit_bees(A, user)
		return TRUE
	return ..(A, user, click_params)

/obj/item/bee_net/proc/capture_bees(mob/living/simple_animal/bee/target, mob/living/user)
	if(!istype(target) || QDELETED(target))
		return
	if(user)
		user.setClickCooldown(CLICK_CD_ATTACK * 2)
		user.do_attack_animation(target)

	if(caught_bees)
		if(prob(caught_bees))
			if(user)
				user.visible_message(SPAN_WARNING("\The [user] fails at capturing bees and spills their overstuffed net."), SPAN_WARNING("All the bees break free of your overstuffed net!"))
			empty_bees()
			return

	var/success = 0
	if(target.feral <= 0)
		success = 1
	else if(prob((target.feral * 2) + 15))
		success = 0
	else
		success = rand() + 0.2
		success = min(success, 1)

	switch(success)
		if(1)
			if(user)
				user.visible_message(SPAN_NOTICE("\The [user] scoops up some bees."), SPAN_NOTICE("You scoop up [target.strength] of the docile bees."))
			caught_bees += target.strength
			target.strength = 0
			qdel(target)
		if(0)
			if(user)
				user.visible_message(SPAN_WARNING("\The [user] swings at some angry bees, they don't seem to like it."), SPAN_WARNING("You swing at some angry bees, and just manage to make them madder."))
			target.feral = 5
			target.target_mob = user
		else
			var/delta = round(target.strength * success, 1)
			delta = min(max(delta, 1), target.strength)
			if(user)
				if(delta >= target.strength)
					user.visible_message(SPAN_WARNING("\The [user] scoops up the angry bees."), SPAN_NOTICE("You scoop up all of the angry bees, lucky!"))
				else
					user.visible_message(SPAN_WARNING("\The [user] nets a couple of bees."), SPAN_WARNING("You catch [delta] of the angry bees, others slip through your net."))
			caught_bees += delta
			target.strength -= delta
			feralbees = TRUE
			if(target.strength <= 0)
				qdel(target)

	if(!QDELETED(target))
		target.update_icon()

/obj/item/bee_net/proc/deposit_bees(obj/machinery/beehive/newhome, mob/user)
	if(!newhome.closed)
		var/delta = min(100 - newhome.bee_count, caught_bees)
		newhome.bee_count += delta
		caught_bees -= delta
		if(caught_bees <= 0)
			caught_bees = 0
			feralbees = FALSE
		user.visible_message(SPAN_NOTICE("\The [user] deposits [delta] bees into the hive."), SPAN_NOTICE("You deposit [delta] bees into the hive."))
		newhome.update_icon()
	else
		to_chat(user, SPAN_WARNING("You'll have to open the lid before you can place bees inside."))

/obj/item/bee_net/verb/empty_bees()
	set src in usr
	set name = "Empty Bee Net"
	set category = "Object"

	var/mob/living/carbon/M
	if(iscarbon(usr))
		M = usr

	while(caught_bees > 0)
		while(caught_bees >= 5)
			var/mob/living/simple_animal/bee/B = new(get_turf(src))
			B.feral = 0
			if(feralbees)
				B.feral = 5
				B.target_mob = M
			B.strength = 6
			B.update_icon()
			caught_bees -= 6
			if(caught_bees < 0)
				caught_bees = 0
		if(caught_bees <= 0)
			break
		var/mob/living/simple_animal/bee/B = new(get_turf(src))
		B.strength = caught_bees
		B.feral = 0
		if(feralbees)
			B.feral = 5
			B.target_mob = M
		B.update_icon()
		caught_bees = 0

	feralbees = FALSE

/mob/living/simple_animal/bee
	name = "bees"
	desc = "A swarm of bees."
	icon = 'icons/obj/beekeeping.dmi'
	icon_state = "bees1"
	icon_living = "bees1"
	icon_dead = "bees1"
	health = 20
	maxHealth = 20
	density = FALSE
	pass_flags = PASS_FLAG_TABLE
	unsuitable_atmos_damage = 2.5
	unsuitable_atoms_damage = 2.5
	var/strength = 1
	var/feral = 0
	var/mut = 0
	var/toxic = 0
	var/turf/target_turf
	var/mob/target_mob
	var/obj/machinery/beehive/parent
	var/loner = FALSE
	var/obj/machinery/portable_atmospherics/hydroponics/my_hydrotray

/mob/living/simple_animal/bee/Initialize(mapload, obj/machinery/beehive/new_parent)
	. = ..()
	parent = new_parent
	if(parent)
		parent.owned_bee_swarms |= src
	update_icon()

/mob/living/simple_animal/bee/Destroy()
	if(parent)
		parent.owned_bee_swarms.Remove(src)
	my_hydrotray = null
	parent = null
	target_turf = null
	target_mob = null
	return ..()

/mob/living/simple_animal/bee/death(gibbed, deathmessage, show_dead_message)
	if(!QDELING(src))
		strength -= 1
		if(strength <= 0)
			if(prob(25))
				visible_message(SPAN_WARNING("The bee swarm completely dissipates."))
			qdel(src)
			return
		health = maxHealth
		if(prob(25))
			visible_message(SPAN_WARNING("The bee swarm starts to thin out a little."))
		update_icon()
	else
		..()

/mob/living/simple_animal/bee/Life()
	if(!loner && strength && !parent && prob(max(7 - strength, 1)))
		strength -= 1
	if(strength <= 0)
		death()
		return
	update_icon()
	. = ..()
	if(stat != CONSCIOUS)
		return
	think()

/mob/living/simple_animal/bee/proc/verify_stingable(mob/living/M)
	if(!istype(M))
		return FALSE
	if(M.isSynthetic())
		return FALSE
	return TRUE

/mob/living/simple_animal/bee/proc/do_sting()
	var/mob/living/carbon/human/M = target_mob
	if(!verify_stingable(M))
		target_mob = null
		return FALSE
	var/sting_prob = 40
	var/prob_mult = 1
	if(Adjacent(M))
		var/obj/item/clothing/worn_suit = M.wear_suit
		var/obj/item/clothing/worn_helmet = M.head
		if(worn_suit && worn_suit.armor)
			prob_mult -= 0.01 * min(worn_suit.armor["bio"] || 0, 70)
		if(worn_helmet && worn_helmet.armor)
			prob_mult -= 0.01 * min(worn_helmet.armor["bio"] || 0, 30)
		if(prob(sting_prob * max(prob_mult, 0)) && (M.stat == CONSCIOUS || (M.stat == UNCONSCIOUS && prob(25 * max(prob_mult, 0)))))
			M.apply_damage(min(strength * 0.85, 2) + mut, BURN, damage_flags = DAM_SHARP)
			var/venom_strength = max(strength * 0.2, round(feral / 10, 0.1) * max(round(strength / 20, 0.1), 1)) + toxic
			M.apply_damage(venom_strength, PAIN)
			if(prob(max(80, strength * 10)))
				M.apply_damage(venom_strength, OXY)
			update_icon()
			to_chat(M, SPAN_WARNING("You have been stung!"))
			M.flash_pain(5)
	else
		step_to(src, target_mob)

/mob/living/simple_animal/bee/proc/think()
	if(target_mob)
		do_sting()

	if(feral > 0 && !target_mob)
		if(prob(feral * 20))
			feral -= 1
	else
		if(feral < 0)
			feral += 1
		if(target_mob)
			target_mob = null
			target_turf = null
		if(strength > 5)
			var/mob/living/simple_animal/bee/B = new(get_turf(src))
			B.strength = rand(1, 5)
			strength -= B.strength
			update_icon()
			B.update_icon()
			if(parent)
				B.parent = parent
				parent.owned_bee_swarms |= B

	if(prob(2))
		audible_message("[SPAN_BOLD("\The [src]")] [pick("buzz", "hum")].")

	if(feral && isturf(loc))
		var/static/list/calmers = typecacheof(list(
			/obj/effect/effect/smoke,
			/obj/effect/effect/water,
			/obj/effect/effect/steam,
			/obj/effect/mist
		))
		var/calmed = FALSE
		for(var/atom/effect in range(2, src))
			if(calmers[effect.type])
				calmed = TRUE
				break
		if(calmed)
			if(feral > 0)
				visible_message(SPAN_NOTICE("The bees calm down!"))
			feral = -15
			target_mob = null
			target_turf = null

	for(var/mob/living/simple_animal/bee/B in src.loc)
		if(B == src)
			continue
		if(feral > 0 && prob(50))
			if(B.strength > strength)
				mut = B.mut
				toxic = B.toxic
			strength += B.strength
			B.strength = 0
			qdel(B)
			update_icon()
		else if(prob(10))
			var/total_bees = B.strength + src.strength
			if(total_bees < 10)
				B.strength = min(5, total_bees)
				strength = total_bees - B.strength
				update_icon()
				B.update_icon()
				if(strength <= 0)
					qdel(src)
					return
				var/turf/next_turf = get_step(src, pick(GLOB.cardinal))
				if(istype(next_turf, /turf/simulated/floor))
					Move(next_turf)
			break

	if(target_mob)
		if(target_mob in view(5, src))
			target_turf = get_turf(target_mob)
		else
			target_mob = null
			target_turf = null

	if(!target_mob && feral)
		for(var/mob/living/carbon/G in view(7, src))
			if(verify_stingable(G))
				target_mob = G
				break

	if(target_mob && prob(5))
		feral++

	if(target_turf)
		var/turf/step_turf = get_step(src, get_dir(src, target_turf))
		if(step_turf && !DirBlocked(step_turf, get_dir(src, target_turf)))
			Move(step_turf)
			if(prob(10) && target_mob)
				visible_message(SPAN_NOTICE("The bees swarm after [target_mob]!"))
		if(get_turf(src) == target_turf)
			target_turf = null
	else
		if(feral <= 0 && !my_hydrotray)
			var/obj/machinery/portable_atmospherics/hydroponics/tray = locate() in src.loc
			if(tray && !tray.dead && tray.seed)
				my_hydrotray = tray
		if(feral <= 0 && prob(30))
			var/turf/wander_turf = get_step(src, pick(GLOB.cardinal))
			if(wander_turf && !wander_turf.density)
				Move(wander_turf)

	animate(src, pixel_x = rand(-12, 12), pixel_y = rand(-12, 12), time = 5)

/mob/living/simple_animal/bee/on_update_icon()
	if(strength <= 5)
		icon_state = "bees[max(round(strength, 1), 1)]"
	else
		icon_state = "bees_swarm"

/mob/living/simple_animal/bee/adjustFireLoss(damage)
	..(damage * 2)

/mob/living/simple_animal/bee/can_fall(location_override)
	return FALSE

/mob/living/simple_animal/bee/standalone
	loner = TRUE

/mob/living/simple_animal/bee/standalone/Initialize()
	. = ..()
	strength = rand(4, 8)
	update_icon()

/mob/living/simple_animal/bee/beegun
	health = 30
	maxHealth = 30
	strength = 5
	feral = 30

/mob/living/simple_animal/bee/beegun/Initialize()
	. = ..()
	mut = rand(0, 1)
	toxic = rand(0, 1)
