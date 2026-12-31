/obj/item/razorweb
	name = "razorweb wad"
	desc = "A wad of crystalline monofilament."
	icon = 'icons/effects/razorweb.dmi'
	icon_state = "wad"
	var/web_type = /obj/effect/razorweb

/obj/item/razorweb/throw_impact(atom/hit_atom)
	var/obj/effect/razorweb/web = new web_type(get_turf(hit_atom))
	. = ..()
	if(isliving(hit_atom))
		web.buckle_mob(hit_atom)
		web.visible_message(SPAN_DANGER("\The [hit_atom] is tangled in \the [web]!"))
	web.entangle(hit_atom, TRUE)
	playsound(usr, 'sounds/effects/razorweb_twang.ogg', 50)
	qdel(src)

// Hey, did you ever see The Cube (1997) directed by Vincenzo Natali?
/obj/effect/razorweb
	name = "razorweb"
	desc = "A glimmering web of razor-sharp crystalline strands. Probably not something you want to sprint through."
	icon = 'icons/effects/razorweb.dmi'
	icon_state = "razorweb"
	anchored = TRUE

	var/mob/owner
	var/decays = TRUE
	var/break_chance = 100
	var/last_light
	var/image/gleam
	var/image/web
	var/global/species_immunity_list = list(
		SPECIES_MANTID_ALATE   = TRUE,
		SPECIES_MANTID_GYNE    = TRUE,
		SPECIES_MONARCH_QUEEN  = TRUE,
		SPECIES_MONARCH_WORKER = TRUE
	)

/obj/effect/razorweb/Destroy()
	if(owner)
		var/obj/item/organ/external/groin/insectoid/mantid/spinner = locate() in owner
		if(spinner)
			spinner.existing_webs -= src
		owner = null
	. = ..()

/obj/effect/razorweb/mapped
	decays = FALSE

/obj/effect/razorweb/tough
	name = "tough razorweb"
	break_chance = 33

/obj/effect/razorweb/Initialize(mapload)

	. = ..(mapload)

	for(var/obj/effect/razorweb/otherweb in loc)
		if(otherweb != src)
			return INITIALIZE_HINT_QDEL

	if(decays)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/obj/effect/razorweb, decay)), 15 MINUTES)

	web = image(icon = icon, icon_state = "razorweb")
	gleam = image(icon = icon, icon_state = "razorweb-gleam")
	gleam.layer = EYE_GLOW_LAYER
	gleam.plane = EFFECTS_ABOVE_LIGHTING_PLANE
	var/turf/T = get_turf(src)
	if(T) last_light = T.get_lumcount()
	icon_state = ""
	update_icon()
	START_PROCESSING(SSobj, src)

/obj/effect/razorweb/proc/decay()
	playsound(usr, 'sounds/effects/razorweb_break.ogg', 50)
	qdel_self()

/obj/effect/razorweb/attack_hand(mob/living/user)
	user.visible_message(SPAN_DANGER("\The [user] yanks on \the [src]!"), SPAN_DANGER("You yank on \the [src]!"))
	entangle(user, TRUE)
	qdel_self()

/obj/effect/razorweb/attackby(obj/item/thing, mob/user)

	var/destroy_self
	if(thing.force)
		user.visible_message(SPAN_DANGER("\The [user] breaks \the [src] with \the [thing]!"), SPAN_DANGER("You break \the [src] with \the [thing]!"))
		destroy_self = TRUE

	if(prob(15) && user.unEquip(thing))
		visible_message(SPAN_DANGER("\The [thing] is sliced apart!"))
		qdel(thing)

	if(destroy_self)
		qdel(src)

/obj/effect/razorweb/on_update_icon()
	cut_overlays()
	web.alpha = 255 * last_light
	set_overlays(list(web, gleam))

/obj/effect/razorweb/Process()
	var/turf/T = get_turf(src)
	if(T)
		var/current_light = T.get_lumcount()
		if(current_light != last_light)
			last_light = current_light
			update_icon()

/obj/effect/razorweb/user_unbuckle_mob(mob/user)
	var/mob/living/M = unbuckle_mob()
	if(M)
		if(M != user)
			user.visible_message(SPAN_NOTICE("\The [user] drags \the [M] free of \the [src]!"), SPAN_NOTICE("You drag \the [M] free of \the [src]!"), exclude_mobs = list(M))
			M.show_message(SPAN_NOTICE("\The [user] drags you free of \the [src]!"), VISIBLE_MESSAGE)
			entangle(user, silent = TRUE)
		else
			user.visible_message(SPAN_NOTICE("\The [user] writhes free of \the [src]!"), SPAN_NOTICE("You writhe free of \the [src]!"))
		entangle(M, silent = TRUE)
		add_fingerprint(user)
	return M

/obj/effect/razorweb/Crossed(mob/living/L)
	. = ..()
	entangle(L)

/obj/effect/razorweb/proc/entangle(mob/living/L, silent)

	if(!istype(L) || !L.simulated || L.lying || (MOVING_DELIBERATELY(L) && prob(25)) || L.is_floating)
		return

	var/mob/living/carbon/human/H
	if(ishuman(L))
		H = L
		if(species_immunity_list[H.species.name])
			return

	if(!silent)
		L.visible_message(SPAN_DANGER("\The [L] blunders into \the [src]!"), SPAN_DANGER("You blunder into \the [src]!"))

	var/severed = FALSE
	var/armour_prob = prob(100 * L.get_blocked_ratio(null, BRUTE, damage = ARMOR_MELEE_RESISTANT))
	if(H && prob(35))
		var/obj/item/organ/external/E
		for(var/thing in shuffle(H.organs_by_name))
			var/obj/item/organ/external/limb = H.organs_by_name[thing]
			if(!istype(limb) || limb.is_stump() || !(limb.limb_flags & ORGAN_FLAG_CAN_AMPUTATE))
				continue
			var/is_vital = FALSE
			for(var/obj/item/organ/internal/I in limb.internal_organs)
				if(I.vital)
					is_vital = TRUE
					break
			if(!is_vital)
				E = thing
				break
		if(E && !armour_prob)
			E = H.organs_by_name[E]
			H.visible_message(
				SPAN_DANGER("The crystalline strands slice straight through \the [H]'s [E.amputation_point || E.name]!"),
				SPAN_DANGER("The crystalline strands slice straight through your [E.amputation_point || E.name]!")
			)
			E.droplimb()
			severed = TRUE

	if(!severed && !armour_prob)
		L.apply_damage(rand(25, 50), used_weapon = src)
		L.visible_message(SPAN_DANGER("The crystalline strands cut deeply into \the [L]!"), SPAN_DANGER("The crystalline strands cut deeply into you!"))

	if(prob(break_chance))
		visible_message(SPAN_DANGER("\The [src] breaks apart!"))
		playsound(usr, 'sounds/effects/razorweb_break.ogg', 50)
		qdel(src)
	else
		playsound(usr, 'sounds/effects/razorweb_twang.ogg', 50)
		break_chance = min(break_chance+10, 100)
