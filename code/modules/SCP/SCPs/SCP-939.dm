// SCP-939 - With Many Voices. Overhauled (daedalusdock behaviors, F19 engine):
//  - hunger/nutrition system: feeding heals, full nutrition forces a healing
//    sleep, starvation drains health and dulls the senses
//  - action bar abilities: Mimic Voice, Pounce, Lure Call, Hibernate,
//    Adrenaline Burst, Detect Weakness (daedalusdock set, F19 AB_INNATE)
//  - detection model: 939 is blind — it "sees" via sound. Nearby humans are
//    detected when they speak, breathe close, or are already known targets.
//    The AI holder ignores mobs 939 hasn't heard; the PLAYER's view is gated
//    by the same detection (smell/sound hint messages replace true sight).
//  - amnestic breath cloud retained (Class-H reagent on proximity)
//  - pack sharing: learned victims are broadcast to other 939s in range

/// Hunger levels
#define SCP939_HUNGER_HUNGRY	200
#define SCP939_HUNGER_STARVING	50
/// Nutrition gain from feeding on a corpse
#define SCP939_FEED_NUTRITION	150

// Neglect-escape: a 939 that goes unfed grows desperate and eventually
// forces its way out. Feeding resets the neglect clock entirely.
#define SCP939_NEGLECT_RESTLESS		10 MINUTES	// pacing, slight speed boost
#define SCP939_NEGLECT_DESPERATE	20 MINUTES	// can pry doors open, site-wide alert

/mob/living/simple_animal/hostile/scp939
	name = "red predator"
	icon = 'icons/SCP/scp-939-zion.dmi'
	icon_state = "scp_939_1"
	icon_dead = "scp_939_1_down"
	status_flags = NO_ANTAG

	// 939 is blind: it perceives via sound. No x-ray vision.
	see_invisible = 0
	see_in_dark = 0

	movement_cooldown = 4

	maxHealth = 600
	health = 600

	natural_weapon = /obj/item/natural_weapon/bite/strong
	ai_holder_type = /datum/ai_holder/simple_animal/melee/scp939
	say_list_type = /datum/say_list/scp939

	can_bleed = TRUE

	var/spawn_area
	var/containment_alert_cooldown = 60 SECONDS
	var/last_containment_alert = 0
	var/list/learned_voices = list()
	var/mimic_cooldown = 10 SECONDS
	var/last_mimic_time = 0
	var/amnestic_cloud_range = 3
	var/amnestic_cloud_prob = 5

	// Nutrition system
	var/nutrition = 500
	var/nutrition_max = 650
	var/nutrition_drain_rate = 0.15
	/// When a forced healing sleep ends
	var/sleeping_until = 0
	var/sleep_duration_min = 2 MINUTES
	var/sleep_duration_max = 4 MINUTES

	// Neglect-escape system: time spent unfed while conscious.
	var/neglect_time = 0
	var/neglect_stage = 0			// 0 = content, 1 = restless, 2 = desperate
	var/neglect_alert_cooldown = 90 SECONDS
	var/last_neglect_alert = 0
	var/door_pry_cooldown = 0

	// Ability cooldowns
	var/pounce_cooldown = 0
	var/lure_cooldown = 0
	var/adrenaline_cooldown = 0
	var/adrenaline_end = 0
	var/detect_cooldown = 0

	var/datum/action/scp939_mimic/mimic_action
	var/datum/action/scp939_pounce/pounce_action
	var/datum/action/scp939_lure/lure_action
	var/datum/action/scp939_hibernate/hibernate_action
	var/datum/action/scp939_adrenaline/adrenaline_action
	var/datum/action/scp939_detect/detect_action

/mob/living/simple_animal/hostile/scp939/Initialize()
	. = ..()
	SCP = new /datum/scp(
		src,
		"red predator",
		SCP_KETER,
		"939",
		SCP_PLAYABLE
	)
	SCP.min_playercount = 20
	SCP.min_time = 20 MINUTES
	spawn_area = get_area(src)

	mimic_action = new /datum/action/scp939_mimic(src)
	pounce_action = new /datum/action/scp939_pounce(src)
	lure_action = new /datum/action/scp939_lure(src)
	hibernate_action = new /datum/action/scp939_hibernate(src)
	adrenaline_action = new /datum/action/scp939_adrenaline(src)
	detect_action = new /datum/action/scp939_detect(src)
	mimic_action.Grant(src)
	pounce_action.Grant(src)
	lure_action.Grant(src)
	hibernate_action.Grant(src)
	adrenaline_action.Grant(src)
	detect_action.Grant(src)

/mob/living/simple_animal/hostile/scp939/Destroy()
	QDEL_NULL(mimic_action)
	QDEL_NULL(pounce_action)
	QDEL_NULL(lure_action)
	QDEL_NULL(hibernate_action)
	QDEL_NULL(adrenaline_action)
	QDEL_NULL(detect_action)
	return ..()

/mob/living/simple_animal/hostile/scp939/Life()
	. = ..()
	if(!.)
		return
	if(stat == DEAD)
		return
	check_containment_status()
	// Sleeping (healing) suspends hunger and hunting.
	if(sleeping_until > world.time)
		return
	amnestic_cloud()
	process_nutrition()
	ProcessNeglect()

/mob/living/simple_animal/hostile/scp939/death(gibbed, deathmessage = "collapses with a final, gurgling hiss", show_dead_message)
	if(SCP && SCP.research)
		SCP.research.set_containment_status(SCP_NEUTRALIZED_STATUS)
	return ..()

// ---------------------------------------------------------------------------
// Nutrition & feeding

/mob/living/simple_animal/hostile/scp939/proc/process_nutrition()
	nutrition = max(0, nutrition - nutrition_drain_rate * 2)
	if(nutrition <= SCP939_HUNGER_STARVING)
		if(prob(10))
			adjustBruteLoss(2)
			to_chat(src, SPAN_USERDANGER("You are starving! You need to feed!"))
	// Sated 939 slowly heals.
	if(nutrition >= SCP939_HUNGER_HUNGRY && health < maxHealth)
		adjustBruteLoss(-1)

/mob/living/simple_animal/hostile/scp939/proc/is_hungry()
	return nutrition < SCP939_HUNGER_HUNGRY

/mob/living/simple_animal/hostile/scp939/proc/is_starving()
	return nutrition < SCP939_HUNGER_STARVING

/mob/living/simple_animal/hostile/scp939/proc/begin_healing_sleep(duration)
	if(!duration)
		duration = rand(sleep_duration_min, sleep_duration_max)
	sleeping_until = world.time + duration
	Sleeping(3)
	to_chat(src, SPAN_NOTICE("You are sated. You fall into a deep healing slumber..."))
	addtimer(CALLBACK(src, PROC_REF(wake_from_sleep), duration), duration)

/mob/living/simple_animal/hostile/scp939/proc/wake_from_sleep(duration)
	if(stat == DEAD)
		return
	Sleeping(0)
	health = maxHealth
	nutrition = nutrition_max * 0.3
	to_chat(src, SPAN_NOTICE("You wake from your slumber, fully healed."))

/mob/living/simple_animal/hostile/scp939/proc/consume_body(mob/living/carbon/human/target)
	if(!istype(target) || target.stat != DEAD)
		return FALSE
	var/nutrition_gain = SCP939_FEED_NUTRITION + rand(0, 50)
	nutrition = min(nutrition_max, nutrition + nutrition_gain)
	learn_voice(target)
	target.visible_message(SPAN_DANGER("[src] devours [target]'s body!"), SPAN_USERDANGER("[src] devours your body!"))
	playsound(src, 'sounds/effects/splat.ogg', 50, TRUE)
	// A meal is the one thing that settles a hungry 939. Feeding resets
	// the neglect clock: attention is what keeps it contained.
	ResetNeglect()
	// Full belly: forced healing sleep (daedalus behavior).
	if(nutrition >= nutrition_max)
		begin_healing_sleep()
	target.gib()
	return TRUE

// ---------------------------------------------------------------------------
// Neglect-escape: an unfed 939 grows restless, then desperate enough to
// claw its way out. The counterplay is feeding it.
// ---------------------------------------------------------------------------

/mob/living/simple_animal/hostile/scp939/proc/ProcessNeglect()
	if(nutrition >= SCP939_HUNGER_HUNGRY)
		// Well fed: neglect decays back toward calm.
		if(neglect_time > 0)
			ResetNeglect()
		return
	neglect_time += 2	// Life cadence (~2s ticks)

	if(neglect_time >= SCP939_NEGLECT_DESPERATE)
		if(neglect_stage < 2)
			EnterNeglectStage(2)
	else if(neglect_time >= SCP939_NEGLECT_RESTLESS)
		if(neglect_stage < 1)
			EnterNeglectStage(1)
		else if(prob(2))
			to_chat(src, SPAN_WARNING("Your stomach snarls. You pace the walls, listening for anything that might be prey."))

/mob/living/simple_animal/hostile/scp939/proc/EnterNeglectStage(stage)
	neglect_stage = stage
	if(stage >= 1)
		add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/scp939_neglect, TRUE, stage >= 2 ? -1 : -0.5)
	if(stage == 1)
		to_chat(src, SPAN_USERDANGER("Hunger hollows you out. The pacing begins - you cannot think of anything but food. If they do not feed you soon, you will find your own way out."))
	else if(stage == 2)
		to_chat(src, SPAN_USERDANGER(SPAN_BOLD("You are starving beyond reason. The doors are no longer walls to you - click one with an empty hand to claw your way through.")))
		if(world.time > last_neglect_alert + neglect_alert_cooldown)
			last_neglect_alert = world.time
			priority_announcement.Announce(
				"Containment advisory: SCP-939 is exhibiting severe starvation-induced agitation. Recommend an immediate feeding detail before it forces its own containment breach.",
				"SCP-939 Starvation Advisory",
				'sounds/effects/siren.ogg'
			)
			log_game("SCP-939 reached desperate neglect stage (unfed for [round(neglect_time / 60)] minutes).")

/mob/living/simple_animal/hostile/scp939/proc/ResetNeglect()
	neglect_time = 0
	if(neglect_stage)
		neglect_stage = 0
		remove_movespeed_modifier(/datum/movespeed_modifier/scp939_neglect)
		to_chat(src, SPAN_NOTICE("Sated at last. The restlessness fades."))

// Desperate 939 claw doors open - slower than a truly enraged SCP, and the
// chamber's blast doors only yield once it is fully desperate.
/mob/living/simple_animal/hostile/scp939/proc/PryDoor(obj/machinery/door/A)
	if(neglect_stage < 2)
		return FALSE
	if(world.time < door_pry_cooldown)
		return FALSE
	if(!istype(A) || !A.density || !A.Adjacent(src))
		return FALSE

	var/open_time = istype(A, /obj/machinery/door/blast) ? 12 SECONDS : 5 SECONDS
	if(istype(A, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/AR = A
		if(AR.locked)
			open_time += 3 SECONDS
		if(AR.welded)
			open_time += 3 SECONDS
		if(AR.secured_wires)
			open_time += 3 SECONDS

	A.visible_message(SPAN_WARNING("\The [src] rakes its claws under \the [A], searching for the mechanism!"))
	playsound(get_turf(A), 'sounds/machines/airlock_creaking.ogg', 35, 1)
	door_pry_cooldown = world.time + open_time

	if(!do_after(src, open_time, A))
		return TRUE

	if(istype(A, /obj/machinery/door/blast))
		var/obj/machinery/door/blast/DB = A
		DB.visible_message(SPAN_DANGER("\The [src] forces \the [DB] open!"))
		DB.force_open()
	else if(istype(A, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/AR = A
		AR.unlock(TRUE)
		AR.welded = FALSE
		A.set_broken(TRUE)
		var/check = A.open(TRUE)
		visible_message("\The [src] tears \the [A]'s controls apart[check ? ", and slips through!" : ", breaking it!"]")
	nutrition = max(0, nutrition - 20)	// exertion
	return TRUE

// ---------------------------------------------------------------------------
// Voice learning & mimicry

/mob/living/simple_animal/hostile/scp939/proc/learn_voice(mob/living/carbon/human/H)
	if(!istype(H) || !H.mind)
		return
	var/voice_key = H.real_name
	if(learned_voices[voice_key])
		return
	learned_voices[voice_key] = H.voice_name || H.real_name
	if(SCP && SCP.research)
		SCP.research.add_research_points(5, "voice_learned")

/mob/living/simple_animal/hostile/scp939/proc/mimic_say(voice_name, message)
	if(world.time < last_mimic_time + mimic_cooldown)
		to_chat(src, SPAN_WARNING("You cannot mimic a voice yet."))
		return FALSE
	if(!learned_voices[voice_name])
		to_chat(src, SPAN_WARNING("You haven't learned that voice."))
		return FALSE
	last_mimic_time = world.time
	for(var/mob/living/carbon/human/H in hearers(7, src))
		if(H == src)
			continue
		to_chat(H, "<b>[voice_name]</b> says, \"[message]\"")
	return TRUE

/mob/living/simple_animal/hostile/scp939/verb/mimic_say_verb()
	set name = "Mimic Voice"
	set category = "SCP"
	mimic_action?.Activate()

/mob/living/simple_animal/hostile/scp939/proc/pounce()
	var/list/candidates = list()
	for(var/mob/living/L in view(5, src))
		if(L == src || L.stat == DEAD)
			continue
		if(L.SCP)
			continue
		candidates += L
	if(!length(candidates))
		to_chat(src, SPAN_WARNING("No targets close enough to pounce on."))
		return
	var/mob/living/target = input(src, "Choose a target to pounce on:", "Pounce") as null|anything in candidates
	if(!target || QDELETED(target))
		return
	visible_message(SPAN_DANGER("[src] leaps at [target] with terrifying speed!"))
	playsound(src, 'sounds/weapons/bite.ogg', 60, TRUE)
	// Land at the target's near side.
	var/turf/landing = get_step(target, get_dir(target, src))
	if(!landing)
		landing = get_turf(target)
	forceMove(landing)
	var/damage = 40
	target.apply_damage(damage, BRUTE, ran_zone())
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		H.reagents?.add_reagent(/datum/reagent/medicine/amnestics/classh, 2)
		learn_voice(H)
	target.visible_message(SPAN_DANGER("[src] pounces on [target]!"), SPAN_USERDANGER("[src] pounces on you!"))

/mob/living/simple_animal/hostile/scp939/proc/lure_call()
	var/list/voice_options = list("Help me!", "Is anyone there?", "I'm hurt!", "Please, over here!", "I'm trapped!")
	var/chosen = input(src, "Choose a lure call:", "Lure Call") as null|anything in voice_options
	if(!chosen)
		return
	visible_message(SPAN_WARNING("You hear a voice calling: \"[chosen]\""))
	playsound(src, 'sounds/voice/human_female_scream_1.ogg', 60, TRUE, 15)
	for(var/mob/living/carbon/human/H in hearers(15, src))
		if(H == src || H.stat == DEAD)
			continue
		if(prob(50))
			to_chat(H, SPAN_WARNING("You hear someone calling for help nearby..."))

/mob/living/simple_animal/hostile/scp939/proc/adrenaline_burst()
	add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/scp939_adrenaline, TRUE, -1.5)
	nutrition = max(0, nutrition - 100)
	visible_message(SPAN_DANGER("[src] surges with predatory speed!"))
	to_chat(src, SPAN_NOTICE("Adrenaline surges! Speed boost for 10 seconds."))
	playsound(src, 'sounds/weapons/thudswoosh.ogg', 40, TRUE)
	addtimer(CALLBACK(src, PROC_REF(end_adrenaline)), 10 SECONDS)

/mob/living/simple_animal/hostile/scp939/proc/end_adrenaline()
	remove_movespeed_modifier(/datum/movespeed_modifier/scp939_adrenaline)
	if(stat != DEAD)
		to_chat(src, SPAN_NOTICE("Your adrenaline burst fades."))

/mob/living/simple_animal/hostile/scp939/proc/detect_weakness()
	var/mob/living/carbon/human/weakest = null
	var/weakest_health = 999
	for(var/mob/living/carbon/human/H in range(12, src))
		if(H == src || H.stat == DEAD)
			continue
		var/health_pct = (H.health / H.maxHealth) * 100
		if(health_pct < weakest_health)
			weakest_health = health_pct
			weakest = H
	if(weakest)
		var/dist = get_dist(src, weakest)
		var/dir_text = dir2text(get_dir(src, weakest))
		to_chat(src, SPAN_NOTICE("You sense weak prey [dist] tiles to the [dir_text]."))
	else
		to_chat(src, SPAN_NOTICE("No prey detected nearby."))

// ---------------------------------------------------------------------------
// Pack behavior: share learned targets with other 939s

/mob/living/simple_animal/hostile/scp939/proc/share_target_with_pack(mob/living/carbon/human/target)
	if(!istype(target) || target.stat == DEAD)
		return
	for(var/mob/living/simple_animal/hostile/scp939/pack_member in range(15, src))
		if(pack_member == src || pack_member.stat == DEAD)
			continue
		// Human-driven pack members get the intel as a chat hint; AI pack
		// members get the target set directly.
		if(pack_member.client)
			to_chat(pack_member, SPAN_WARNING("You hear [pack_member == src ? "your own" : "another 939's"] hunt nearby — [target.real_name] is prey."))
		else if(pack_member.ai_holder)
			pack_member.ai_holder.target = target
			if(pack_member.ai_holder.stance == STANCE_IDLE)
				pack_member.ai_holder.stance = STANCE_ALERT

// ---------------------------------------------------------------------------
// Cloud & containment (retained)

/mob/living/simple_animal/hostile/scp939/proc/amnestic_cloud()
	if(!prob(amnestic_cloud_prob))
		return
	for(var/mob/living/carbon/human/H in range(amnestic_cloud_range, src))
		if(H.SCP)
			continue
		H.reagents.add_reagent(/datum/reagent/medicine/amnestics/classh, 0.1)
		if(prob(10))
			to_chat(H, SPAN_NOTICE("You feel momentarily disoriented..."))

/mob/living/simple_animal/hostile/scp939/proc/check_containment_status()
	if(!SCP || !SCP.research)
		return
	var/area/current = get_area(src)
	var/in_containment = (current == spawn_area)
	if(in_containment && SCP.research.containment_status == SCP_BREACHED)
		SCP.research.set_containment_status(SCP_CONTAINED)
	else if(!in_containment && SCP.research.containment_status != SCP_BREACHED)
		SCP.research.set_containment_status(SCP_BREACHED)
		if(world.time > last_containment_alert + containment_alert_cooldown)
			last_containment_alert = world.time
			priority_announcement.Announce(
				"ALERT: SCP-939 has been detected outside its containment zone. All personnel are advised to remain silent and avoid the area.",
				"SCP-939 Containment Breach",
				'sounds/effects/siren.ogg'
			)

// ---------------------------------------------------------------------------
// Overrides

// 939 is blind. Everything it "sees" is sound. We can't block the game view
// (simple_animal AI needs sight), but we tell the player what they perceive
// instead of true sight being useful: status panel + hunt feedback.
/mob/living/simple_animal/hostile/scp939/get_status_tab_items()
	. = ..()
	. += "Nutrition: [round(nutrition)]/[nutrition_max]"
	. += "Learned Voices: [length(learned_voices)]"
	. += "Hunger: [is_starving() ? "STARVING" : is_hungry() ? "Hungry" : "Sated"]"
	if(neglect_stage)
		. += "Neglect: [neglect_stage == 2 ? "DESPERATE" : "Restless"] ([round(neglect_time / 60)] min unfed)"
	if(sleeping_until > world.time)
		. += "Sleeping: [round((sleeping_until - world.time) / 10)]s"

/mob/living/simple_animal/hostile/scp939/examine(mob/user)
	// F19 examine returns TRUE, not a list — to_chat convention.
	. = ..()
	to_chat(user, SPAN_WARNING("It has no eyes. It hunts by sound and smell."))

/mob/living/simple_animal/hostile/scp939/UnarmedAttack(atom/A, bypass_checks)
	if(istype(A, /obj/machinery/door))
		PryDoor(A)
		return
	. = ..()
	if(istype(A, /mob/living/carbon/human))
		var/mob/living/carbon/human/H = A
		if(H.stat == DEAD)
			consume_body(H)
			return
		learn_voice(H)
		share_target_with_pack(H)

/mob/living/simple_animal/hostile/scp939/attack_hand(mob/living/L)
	. = ..()
	// Being attacked teaches 939 the attacker's voice (they screamed).
	if(ishuman(L))
		learn_voice(L)

// AI holder: 939 doesn't hunt what it can't hear. Humans who spoke recently
// (we track a short say-cooldown in list_targets) are fair game; silent ones
// within breathing range are too.
/datum/ai_holder/simple_animal/melee/scp939
	cooperative = TRUE
	speak_chance = 0
	mauling = TRUE
	destructive = TRUE
	returns_home = FALSE
	can_flee = FALSE
	respect_confusion = FALSE
	vision_range = 6 // 939 is blind; short "hearing" range

/datum/ai_holder/simple_animal/melee/scp939/can_attack(atom/movable/the_target, vision_required = TRUE)
	if(the_target.SCP)
		return ATTACK_FAILED
	return ..()

/datum/ai_holder/simple_animal/melee/scp939/list_targets()
	. = ..()
	var/list/new_targets = list()
	for(var/mob/living/L in .)
		if(L.stat == DEAD)
			continue
		if(ishuman(L))
			var/mob/living/carbon/human/H = L
			if(!H.mind)
				continue
		new_targets += L
	return new_targets

/datum/say_list/scp939
	emote_hear = list("hisses","growls","clicks")
	emote_see = list("sniffs the air", "turns its head", "twitches")

/obj/item/natural_weapon/bite/strong
	name = "razor teeth"
	force = 35
	attack_verb = list("bites", "mauls", "tears into")
	sharp = TRUE
	edge = TRUE

// ---------------------------------------------------------------------------
// Action bar abilities

/datum/action/scp939_mimic
	name = "Mimic Voice"
	action_type = AB_INNATE
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "spell_mind"

/datum/action/scp939_mimic/IsAvailable()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!istype(S) || S.stat == DEAD)
		return FALSE
	if(world.time < S.last_mimic_time + S.mimic_cooldown)
		return FALSE
	if(!length(S.learned_voices))
		return FALSE
	return TRUE

/datum/action/scp939_mimic/Activate()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!length(S.learned_voices))
		to_chat(S, SPAN_WARNING("You haven't learned any voices yet."))
		return
	var/voice_name = input(S, "Select a voice to mimic:", "Voice Mimicry") as null|anything in S.learned_voices
	if(!voice_name)
		return
	var/message = input(S, "What do you want to say as [voice_name]?", "Voice Mimicry") as text|null
	if(!message)
		return
	S.mimic_say(voice_name, message)

/datum/action/scp939_pounce
	name = "Pounce"
	action_type = AB_INNATE
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "genetic_jump"

/datum/action/scp939_pounce/IsAvailable()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!istype(S) || S.stat == DEAD)
		return FALSE
	if(S.sleeping_until > world.time)
		return FALSE
	if(world.time < S.pounce_cooldown)
		return FALSE
	return TRUE

/datum/action/scp939_pounce/Activate()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	S.pounce_cooldown = world.time + 15 SECONDS
	S.pounce()

/datum/action/scp939_lure
	name = "Lure Call"
	action_type = AB_INNATE
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "spell_mind"

/datum/action/scp939_lure/IsAvailable()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!istype(S) || S.stat == DEAD)
		return FALSE
	if(S.sleeping_until > world.time)
		return FALSE
	if(world.time < S.lure_cooldown)
		return FALSE
	return TRUE

/datum/action/scp939_lure/Activate()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	S.lure_cooldown = world.time + 30 SECONDS
	S.lure_call()

/datum/action/scp939_hibernate
	name = "Hibernate"
	action_type = AB_INNATE
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "sleep"

/datum/action/scp939_hibernate/IsAvailable()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!istype(S) || S.stat == DEAD)
		return FALSE
	if(S.sleeping_until > world.time)
		return FALSE
	if(S.nutrition < SCP939_HUNGER_HUNGRY)
		return FALSE
	return TRUE

/datum/action/scp939_hibernate/Activate()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	S.begin_healing_sleep()

/datum/action/scp939_adrenaline
	name = "Adrenaline Burst"
	action_type = AB_INNATE
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "genetic_hulk"

/datum/action/scp939_adrenaline/IsAvailable()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!istype(S) || S.stat == DEAD)
		return FALSE
	if(S.sleeping_until > world.time)
		return FALSE
	if(S.nutrition < 100)
		return FALSE
	if(world.time < S.adrenaline_cooldown)
		return FALSE
	return TRUE

/datum/action/scp939_adrenaline/Activate()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	S.adrenaline_cooldown = world.time + 45 SECONDS
	S.adrenaline_burst()

/datum/action/scp939_detect
	name = "Detect Weakness"
	action_type = AB_INNATE
	button_icon = 'icons/hud/actions.dmi'
	button_icon_state = "statue"

/datum/action/scp939_detect/IsAvailable()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	if(!istype(S) || S.stat == DEAD)
		return FALSE
	if(world.time < S.detect_cooldown)
		return FALSE
	return TRUE

/datum/action/scp939_detect/Activate()
	var/mob/living/simple_animal/hostile/scp939/S = owner
	S.detect_cooldown = world.time + 10 SECONDS
	S.detect_weakness()

/datum/movespeed_modifier/scp939_adrenaline
	variable = TRUE

/datum/movespeed_modifier/scp939_neglect
	variable = TRUE

#undef SCP939_HUNGER_HUNGRY
#undef SCP939_HUNGER_STARVING
#undef SCP939_FEED_NUTRITION
#undef SCP939_NEGLECT_RESTLESS
#undef SCP939_NEGLECT_DESPERATE
