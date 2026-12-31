//todo: toothbrushes, and some sort of "toilet-filthinator" for the hos
/obj/structure/hygiene
	var/next_gurgle = 0
	var/clogged = -1 // -1 = never clog
	var/being_unclogged = FALSE
	var/can_drain = 0
	var/drainage = 0.5
	var/last_gurgle = 0

/obj/structure/hygiene/New()
	..()
	SSfluids.hygiene_props += src
	START_PROCESSING(SSobj, src)

/obj/structure/hygiene/Destroy()
	SSfluids.hygiene_props -= src
	STOP_PROCESSING(SSobj, src)
	. = ..()

/obj/structure/hygiene/proc/clog(severity)
	if(clogged) //We can only clog if our state is zero, aka completely unclogged and cloggable
		return FALSE
	clogged = severity
	return TRUE

/obj/structure/hygiene/proc/unclog()
	clogged = 0

/obj/structure/hygiene/proc/attempt_unclog(obj/item/thing, mob/user)
	if(clogged <= 0)
		user.visible_message(SPAN_NOTICE("\The [src] isn't clogged."))
		return
	if(being_unclogged)
		user.visible_message(SPAN_WARNING("\The [src] is already being unclogged."))
		return
	being_unclogged = TRUE
	user.visible_message(
		SPAN_NOTICE("\The [user] strives valiantly to unclog \the [src] with \the [thing]!"),
		SPAN_NOTICE("You strive valiantly to unclog \the [src] with \the [thing]!")
	)
	if(do_after(user, 6 SECONDS, src, bonus_percentage = 25, focus_sound = 'sounds/effects/plunger.ogg') && clogged > 0)
		visible_message(SPAN_NOTICE("With a loud gurgle, \the [src] begins flowing more freely."))
		playsound(loc, pick(SSfluids.gurgles), 100, 1)
		clogged--
		if(clogged <= 0)
			unclog()
	being_unclogged = FALSE
	return

/obj/structure/hygiene/attackby(obj/item/thing, mob/user)
	if((clogged > 0) && isPlunger(thing))
		attempt_unclog(thing, user)
		return
	. = ..()

/obj/structure/hygiene/examine(mob/user)
	. = ..()
	switch(clogged)
		if(1)
			to_chat(user, SPAN_WARNING("It seems to be slightly clogged."))
		if(2)
			to_chat(user, SPAN_WARNING("It seems to be badly clogged."))
		if(3)
			to_chat(user, SPAN_WARNING("It seems to be completely clogged."))
		if(4 to INFINITY) // How
			to_chat(user, SPAN_WARNING("It looks like it was clogged for a millennia."))

/obj/structure/hygiene/Process()
	if(clogged <= 0)
		drain()
	var/flood_amt
	switch(clogged)
		if(1)
			flood_amt = FLUID_SHALLOW
		if(2)
			flood_amt = FLUID_OVER_MOB_HEAD
		if(3 to INFINITY) // Just in case it somehow happens
			flood_amt = FLUID_DEEP
	if(flood_amt)
		var/turf/T = loc
		if(istype(T))
			var/obj/effect/fluid/F = locate() in T
			if(!F) F = new(loc)
			T.show_bubbles()
			if(world.time > next_gurgle)
				visible_message("\The [src] gurgles and overflows!")
				next_gurgle = world.time + 80
				playsound(T, pick(SSfluids.gurgles), 50, 1)
			SET_FLUID_DEPTH(F, min(F.fluid_amount + (rand(30,50)*clogged), flood_amt))

/obj/structure/hygiene/proc/drain()
	if(!can_drain) return
	var/turf/T = get_turf(src)
	if(!istype(T)) return
	var/fluid_here = T.get_fluid_depth()
	if(fluid_here <= 0)
		return

	T.remove_fluid(ceil(fluid_here*drainage))
	T.show_bubbles()
	if(world.time > last_gurgle + 80)
		last_gurgle = world.time
		playsound(T, pick(SSfluids.gurgles), 50, 1)

/obj/structure/hygiene/toilet
	name = "toilet"
	desc = "The HT-451, a torque rotation-based, waste disposal unit for small matter. This one seems remarkably clean."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "toilet00"
	density = FALSE
	anchored = TRUE
	var/open = 0			//if the lid is up
	var/cistern = 0			//if the cistern bit is open
	var/w_items = 0			//the combined w_class of all the items in the cistern
	var/mob/living/swirlie = null	//the mob being given a swirlie

/obj/structure/hygiene/toilet/Initialize()
	. = ..()
	open = round(rand(0, 1))
	update_icon()

/obj/structure/hygiene/toilet/attack_hand(mob/living/user)
	if(swirlie)
		if(user == swirlie) // a grab can be on yourself~
			user.visible_message(SPAN_DANGER("\The [user] slams the toilet seat onto their own head!"), SPAN_DANGER("You slam the toilet seat onto your own head!"))
		else
			user.visible_message(SPAN_DANGER("\The [user] slams the toilet seat onto \the [swirlie]'s head!"), SPAN_DANGER("You slam the toilet seat onto \the [swirlie]'s head!"), blind_message = "You hear reverberating porcelain.", exclude_mobs = list(swirlie))
			swirlie.show_message(SPAN_DANGER("\The [user] slams the toilet seat onto your head!"), VISIBLE_MESSAGE, "You hear reverberating porcelain.", AUDIBLE_MESSAGE)
		swirlie.adjustBruteLoss(8)
		return

	if(cistern && !open)
		if(!contents.len)
			to_chat(user, SPAN_NOTICE("The cistern is empty."))
			return
		else
			var/obj/item/I = pick(contents)
			if(ishuman(user))
				user.put_in_hands(I)
			else
				I.dropInto(loc)
			to_chat(user, SPAN_NOTICE("You find \an [I] in the cistern."))
			w_items -= I.w_class
			return

	open = !open
	update_icon()

/obj/structure/hygiene/toilet/on_update_icon()
	icon_state = "toilet[open][cistern]"

/obj/structure/hygiene/toilet/attackby(obj/item/I as obj, mob/living/user)
	if(isCrowbar(I))
		to_chat(user, SPAN_NOTICE("You start to [cistern ? "replace the lid on the cistern" : "lift the lid off the cistern"]."))
		playsound(loc, 'sounds/effects/stonedoor_openclose.ogg', 50, 1)
		if(do_after(user, 3 SECONDS, src))
			user.visible_message(SPAN_NOTICE("[user] [cistern ? "replaces the lid on the cistern" : "lifts the lid off the cistern"]!"), SPAN_NOTICE("You [cistern ? "replace the lid on the cistern" : "lift the lid off the cistern"]!"), "You hear grinding porcelain.")
			cistern = !cistern
			update_icon()
			return

	if(istype(I, /obj/item/grab))
		var/obj/item/grab/G = I

		if(isliving(G.affecting))
			var/mob/living/GM = G.affecting
			if(!GM.loc == get_turf(src))
				to_chat(user, SPAN_WARNING("\The [GM] needs to be on the toilet."))
				return
			if(open && !swirlie)
				user.visible_message(
					SPAN_DANGER("\The [user] starts jamming \the [GM]'s face into \the [src]!"),
					SPAN_DANGER("You start jamming \the [GM]'s face into \the [src]!"),
					exclude_mobs = list(GM)
				)
				GM.show_message(SPAN_DANGER("\The [user] starts jamming your face into \the [src]!"), VISIBLE_MESSAGE)
				swirlie = GM
				if(do_after(user, 3 SECONDS, src))
					user.visible_message(
						SPAN_DANGER("\The [user] gives [GM.name] a swirlie!"),
						SPAN_DANGER("You give [GM.name] a swirlie!"),
						exclude_mobs = list(GM)
					)
					GM.show_message(SPAN_DANGER("\The [user] gives you a swirlie!"), VISIBLE_MESSAGE)
					GM.adjustOxyLoss(5)
				swirlie = null
			else
				user.visible_message(
					SPAN_DANGER("\The [user] slams [GM.name] into \the [src]!"),
					SPAN_NOTICE("You slam [GM.name] into \the [src]!"),
					exclude_mobs = list(GM)
				)
				GM.show_message(SPAN_DANGER("\The [user] slams you into \the [src]!"), VISIBLE_MESSAGE)
				GM.adjustBruteLoss(8)

	if(cistern && !istype(user,/mob/living/silicon/robot)) //STOP PUTTING YOUR MODULES IN THE TOILET.
		if(I.w_class > ITEM_SIZE_NORMAL)
			to_chat(user, SPAN_WARNING("\The [I] does not fit."))
			return
		if(w_items + I.w_class > 5)
			to_chat(user, SPAN_WARNING("The cistern is full."))
			return
		if(!user.unEquip(I, src))
			return
		w_items += I.w_class
		to_chat(user, SPAN_NOTICE("You carefully place \the [I] into the cistern."))
		return

	. = ..()

/obj/structure/hygiene/urinal
	name = "urinal"
	desc = "The HU-452, an experimental urinal."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "urinal"
	density = FALSE
	anchored = TRUE

/obj/structure/hygiene/urinal/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/grab))
		var/obj/item/grab/G = I
		if(isliving(G.affecting))
			var/mob/living/GM = G.affecting
			if(!GM.loc == get_turf(src))
				to_chat(user, SPAN_WARNING("[GM.name] needs to be on the urinal."))
				return
			if(user == GM) // a grab can be on yourself~
				user.visible_message(SPAN_DANGER("\The [user] slams into \the [src]!"), SPAN_DANGER("You slam yourself into \the [src]!"))
			else
				user.visible_message(SPAN_DANGER("\The [user] slams \the [GM] into \the [src]!"), SPAN_DANGER("You slam \the [GM] into \the [src]!"), exclude_mobs = list(GM))
				GM.show_message(SPAN_DANGER("\The [user] slams you into \the [src]!"), VISIBLE_MESSAGE)
			GM.adjustBruteLoss(8)
	. = ..()

/obj/structure/hygiene/shower
	name = "shower"
	desc = "The HS-451. Installed in the 2200s by the Hygiene Division."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "shower"
	density = FALSE
	anchored = TRUE
	clogged = -1
	can_drain = 1
	drainage = 0.2 			//showers are tiny, drain a little slower

	var/on = 0
	var/obj/effect/mist/mymist = null
	var/ismist = 0				//needs a var so we can make it linger~
	var/watertemp = "normal"	//freezing, normal, or boiling
	var/is_washing = 0
	var/list/temperature_settings = list("normal" = 310, "boiling" = T0C+100, "freezing" = T0C)

/obj/structure/hygiene/shower/New()
	..()
	create_reagents(50)

//add heat controls? when emagged, you can freeze to death in it?

/obj/effect/mist
	name = "mist"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "mist"
	layer = MOB_LAYER + 1
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/structure/hygiene/shower/attack_hand(mob/M)
	on = !on
	update_icon()
	if(on)
		if (M.loc == loc)
			wash(M)
			process_heat(M)
		for (var/atom/movable/G in src.loc)
			G.clean()

/obj/structure/hygiene/shower/attackby(obj/item/I as obj, mob/user)
	if(istype(I, /obj/item/device/scanner/gas))
		to_chat(user, SPAN_NOTICE("The water temperature seems to be [watertemp]."))
		return

	if(isWrench(I))
		var/newtemp = input(user, "What setting would you like to set the temperature valve to?", "Water Temperature Valve") in temperature_settings
		to_chat(user,SPAN_NOTICE("You begin to adjust the temperature valve with \the [I]."))
		playsound(src.loc, 'sounds/items/Ratchet.ogg', 50, 1)
		if(do_after(user, 7 SECONDS, src, bonus_percentage = 25, focus_sound = 'sounds/items/Ratchet.ogg'))
			watertemp = newtemp
			user.visible_message(SPAN_NOTICE("\The [user] adjusts \the [src] with \the [I]."), SPAN_NOTICE("You adjust the shower with \the [I]."))
			add_fingerprint(user)
			return
	. = ..()

/obj/structure/hygiene/shower/on_update_icon()	//this is terribly unreadable, but basically it makes the shower mist up
	cut_overlays()					//once it's been on for a while, in addition to handling the water overlay.
	if(mymist)
		qdel(mymist)
		mymist = null

	if(on)
		add_overlay(image('icons/obj/watercloset.dmi', src, "water", MOB_LAYER + 1, dir))
		if(temperature_settings[watertemp] < T20C)
			return //no mist for cold water
		if(!ismist)
			spawn(50)
				if(src && on)
					ismist = 1
					mymist = new /obj/effect/mist(loc)
		else
			ismist = 1
			mymist = new /obj/effect/mist(loc)
	else if(ismist)
		ismist = 1
		mymist = new /obj/effect/mist(loc)
		spawn(250)
			if(src && !on)
				qdel(mymist)
				mymist = null
				ismist = 0

//Yes, showers are super powerful as far as washing goes.
/obj/structure/hygiene/shower/proc/wash(atom/movable/washing)
	if(on)
		wash_mob(washing)
		if(isturf(loc))
			var/turf/tile = loc
			for(var/obj/effect/E in tile)
				if(istype(E,/obj/effect/decal/cleanable) || istype(E,/obj/effect/overlay))
					qdel(E)
		reagents.splash(washing, 10)

/obj/structure/hygiene/shower/Process()
	..()
	if(!on) return

	for(var/thing in loc)
		var/atom/movable/AM = thing
		var/mob/living/L = thing
		if(istype(AM) && AM.simulated)
			wash(AM)
			if(istype(L))
				process_heat(L)
	wash_floor()
	reagents.add_reagent(/datum/reagent/water, reagents.get_free_space())

/obj/structure/hygiene/shower/proc/wash_floor()
	if(!ismist && is_washing)
		return
	is_washing = 1
	var/turf/T = get_turf(src)
	reagents.splash(T, reagents.total_volume)
	T.clean(src)
	spawn(100)
		is_washing = 0

/obj/structure/hygiene/shower/proc/process_heat(mob/living/M)
	if(!on || !istype(M)) return

	var/water_temperature = temperature_settings[watertemp]
	var/temp_adj = between(BODYTEMP_COOLING_MAX, water_temperature - M.bodytemperature, BODYTEMP_HEATING_MAX)
	M.bodytemperature += temp_adj

	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(water_temperature >= H.species.heat_level_1)
			to_chat(H, SPAN_DANGER("The water is searing hot!"))
		else if(water_temperature <= H.species.cold_level_1)
			to_chat(H, SPAN_WARNING("The water is freezing cold!"))

/obj/item/bikehorn/rubberducky
	name = "rubber ducky"
	desc = "Rubber ducky you're so fine, you make bathtime lots of fuuun. Rubber ducky I'm awfully fooooond of yooooouuuu~"	//thanks doohl
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "rubberducky"
	item_state = "rubberducky"

/obj/structure/hygiene/sink
	name = "sink"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "sink"
	desc = "A sink used for washing one's hands and face."
	anchored = TRUE
	var/busy = 0 	//Something's being washed at the moment

/obj/structure/hygiene/sink/MouseDrop_T(obj/item/thing, mob/user)
	..()
	if(!istype(thing) || !thing.is_open_container())
		return ..()
	if(!usr.Adjacent(src))
		return ..()
	if(!thing.reagents || thing.reagents.total_volume == 0)
		to_chat(usr, SPAN_WARNING("\The [thing] is empty."))
		return
	// Clear the vessel.
	usr.visible_message(SPAN_NOTICE("\The [usr] tips the contents of \the [thing] into \the [src]."), SPAN_NOTICE("You tip the contents of \the [thing] into \the [src]."))
	thing.reagents.clear_reagents()
	thing.update_icon()

/obj/structure/hygiene/sink/attack_hand(mob/user)
	if (ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/organ/external/temp = H.organs_by_name[BP_R_HAND]
		if (user.hand)
			temp = H.organs_by_name[BP_L_HAND]
		if(temp && !temp.is_usable())
			to_chat(user,SPAN_NOTICE("You try to move your [temp.name], but cannot!"))
			return

	if(isrobot(user) || isAI(user))
		return

	if(!Adjacent(user))
		return

	if(busy)
		to_chat(user, SPAN_WARNING("Someone's already washing here."))
		return

	to_chat(usr, SPAN_NOTICE("You start washing your hands."))
	playsound(loc, 'sounds/effects/sink_long.ogg', 75, 1)

	busy = 1
	if(!do_after(user, 6 SECONDS, src, bonus_percentage = 25))
		busy = 0
		return TRUE
	busy = 0

	user.clean()
	user.visible_message( \
		SPAN_NOTICE("[user] washes their hands using \the [src]."), \
		SPAN_NOTICE("You wash your hands using \the [src]."))


/obj/structure/hygiene/sink/attackby(obj/item/O as obj, mob/living/user)
	if((clogged > 0) && isPlunger(O))
		attempt_unclog(O, user)
		return

	if(busy)
		to_chat(user, SPAN_WARNING("Someone's already washing here."))
		return

	var/obj/item/reagent_containers/RG = O
	if (istype(RG) && RG.is_open_container() && RG.reagents)
		RG.reagents.add_reagent(/datum/reagent/water, min(RG.volume - RG.reagents.total_volume, RG.amount_per_transfer_from_this))
		user.visible_message(SPAN_NOTICE("[user] fills \the [RG] using \the [src]."),SPAN_NOTICE("You fill \the [RG] using \the [src]."))
		playsound(loc, 'sounds/effects/sink.ogg', 75, 1)
		return 1

	else if (istype(O, /obj/item/melee/baton))
		var/obj/item/melee/baton/B = O
		if(B.bcell)
			if(B.bcell.charge > 0 && B.status == 1)
				flick("baton_active", src)
				user.Stun(4)
				user.adjust_stutter(5 SECONDS)
				user.Weaken(5)
				if(isrobot(user))
					var/mob/living/silicon/robot/R = user
					R.cell.charge -= 20
				else
					B.deductcharge(B.hitcost)
				user.visible_message(SPAN_DANGER("[user] was stunned by \his wet [O]!"), SPAN_DANGER("You are stunned by your wet [O]!"))
				return 1
	else if(istype(O, /obj/item/mop))
		O.reagents.add_reagent(/datum/reagent/water, 5)
		to_chat(user, SPAN_NOTICE("You wet \the [O] in \the [src]."))
		playsound(loc, 'sounds/effects/slosh.ogg', 25, 1)
		return

	var/turf/location = user.loc
	if(!isturf(location)) return

	var/obj/item/I = O
	if(!I || !istype(I,/obj/item)) return

	to_chat(usr, SPAN_NOTICE("You start washing \the [I]."))
	playsound(loc, 'sounds/effects/sink_long.ogg', 75, 1)

	busy = 1
	if(!do_after(user, 6 SECONDS, src, bonus_percentage = 25))
		busy = 0
		return TRUE
	busy = 0

	if(istype(O, /obj/item/extinguisher/)) return TRUE // We're washing, not filling.

	O.clean()
	user.visible_message( \
		SPAN_NOTICE("[user] washes \a [I] using \the [src]."), \
		SPAN_NOTICE("You wash \a [I] using \the [src]."))


/obj/structure/hygiene/sink/kitchen
	name = "kitchen sink"
	icon_state = "sink_alt"

/obj/structure/hygiene/sink/puddle	//splishy splashy ^_^
	name = "puddle"
	icon_state = "puddle"
	clogged = -1 // how do you clog a puddle

/obj/structure/hygiene/sink/puddle/attack_hand(mob/M)
	icon_state = "puddle-splash"
	..()
	icon_state = "puddle"

/obj/structure/hygiene/sink/puddle/attackby(obj/item/O as obj, mob/user)
	icon_state = "puddle-splash"
	..()
	icon_state = "puddle"

//toilet paper interaction for clogging toilets and other facilities

/obj/structure/hygiene/attackby(obj/item/I, mob/user)
	if (!istype(I, /obj/item/taperoll/bog))
		..()
		return
	if (clogged == -1)
		to_chat(user, SPAN_WARNING("Try as you might, you can not clog \the [src] with \the [I]."))
		return
	if (clogged)
		to_chat(user, SPAN_WARNING("\The [src] is already clogged."))
		return
	if (!do_after(user, 5 SECONDS, src, bonus_percentage = 25))
		return
	if (clogged || QDELETED(I) || !user.unEquip(I))
		return
	to_chat(user, SPAN_NOTICE("You unceremoniously jam \the [src] with \the [I]. What a rebel."))
	clog(1)
	qdel(I)

/obj/item/taperoll/bog
	name = "toilet paper roll"
	icon = 'icons/obj/watercloset.dmi'
	desc = "A unbranded roll of standard issue two ply toilet paper. Refined from carefully rendered down sea shells due to SolGov's 'Abuse Of The Trees Act'."
	tape_type = /obj/item/tape/bog
	icon_state = "bogroll"
	item_state = "mummy_poor"
	slot_flags = SLOT_HEAD | SLOT_OCLOTHING
	var/sheets = 30

/obj/item/tape/bog
	name = "toilet paper"
	desc = "A length of toilet paper. Seems like custodia is marking their territory again."
	icon_base = "stripetape"
	color = COLOR_WHITE
	detail_overlay = "stripes"
	detail_color = COLOR_WHITE

/obj/item/taperoll/bog/verb/tear_sheet()
	set category = "Object"
	set name = "Tear Sheet"
	set desc = "Tear a sheet of toilet paper."
	if (usr.incapacitated())
		return
	if(sheets > 0)
		usr.visible_message("\The [usr] tears a sheet from \the [src].", "You tear a sheet from \the [src].")
		var/obj/item/paper/crumpled/bog/C =  new(loc)
		usr.put_in_hands(C)
		sheets--
	if (sheets < 1)
		to_chat(usr, "\The [src] is depleted.")
		qdel(src)

/obj/item/paper/crumpled/bog
	name = "sheet of toilet paper"
	desc = "A single sheet of toilet paper. Two ply."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "bogroll_sheet"

/obj/structure/hygiene/faucet
	name = "faucet"
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "faucet"
	desc = "An outlet for liquids. Water you waiting for?"
	anchored = TRUE
	drainage = 0
	clogged = -1
	var/fill_level = 500
	var/open = FALSE

/obj/structure/hygiene/faucet/attack_hand(mob/user)
	. = ..()
	open = !open
	if(open)
		playsound(src.loc, 'sounds/effects/closet_open.ogg', 20, 1)
	else
		playsound(src.loc, 'sounds/effects/closet_close.ogg', 20, 1)

	user.visible_message(SPAN_NOTICE("\The [user] has [open ? "opened" : "closed"] the faucet."), SPAN_NOTICE("You [open ? "open" : "close"] the faucet."))
	update_icon()

/obj/structure/hygiene/faucet/on_update_icon()
	. = ..()
	icon_state = icon_state = "[initial(icon_state)][open ? "-on" : ""]"

/obj/structure/hygiene/faucet/proc/water_flow()
	if(!isturf(src.loc))
		return

	// Check for depth first, and pass if the water's too high. I know players will find a way to just submerge entire ship if I do not.
	var/turf/T = get_turf(src)

	if(!T || T.get_fluid_depth() > fill_level)
		return

	if(world.time > next_gurgle)
		next_gurgle = world.time + 80
		playsound(T, pick(SSfluids.gurgles), 50, 1)

	T.add_fluid(min(75, fill_level - T.get_fluid_depth()), /datum/reagent/water)

/obj/structure/hygiene/faucet/Process()
	..()
	if(open)
		water_flow()

/obj/structure/hygiene/faucet/examine(mob/user)
	. = ..()
	to_chat(user, "It is turned [open ? "on" : "off"]")

/obj/machinery/floor_flusher
	name = "floor flusher"
	desc = "A floor-mounted flush drain. Activating it washes blood, grime and loose filth away."
	icon = 'icons/obj/watercloset.dmi'
	icon_state = "puddle"
	anchored = TRUE
	density = FALSE
	layer = BELOW_OBJ_LAYER
	var/use_cooldown = 0
	var/flush_radius = 1

/obj/machinery/floor_flusher/attack_hand(mob/user)
	. = ..()
	if(world.time < use_cooldown)
		to_chat(user, SPAN_WARNING("\The [src] is still draining."))
		return
	use_cooldown = world.time + 15 SECONDS
	var/turf/center = get_turf(src)
	if(!center)
		return
	visible_message(SPAN_NOTICE("\The [src] gurgles and flushes the floor clean."))
	playsound(src, 'sounds/effects/spray.ogg', 50, TRUE)
	for(var/turf/T in range(flush_radius, center))
		for(var/obj/effect/decal/cleanable/C in T)
			C.clean()
		for(var/atom/movable/AM in T)
			if(!QDELETED(AM))
				AM.clean()
		if(istype(T, /turf/simulated))
			var/turf/simulated/S = T
			S.remove_cleanables(FALSE)
		T.clean()
		if(istype(T, /turf/simulated))
			var/turf/simulated/S2 = T
			S2.add_fluid(5, /datum/reagent/water)

/**********************Aquarium**************************/

/obj/item/fish
	name = "generic looking aquarium fish"
	desc = "A small fish."
	icon = 'icons/obj/aquarium.dmi'
	icon_state = "fish_greyscale"
	w_class = ITEM_SIZE_TINY
	var/required_fluid_type = AQUARIUM_FLUID_FRESHWATER
	var/required_temperature_min = MIN_AQUARIUM_TEMP
	var/required_temperature_max = MAX_AQUARIUM_TEMP
	var/food = /datum/reagent/nutriment
	var/feeding_frequency = 5 MINUTES
	var/last_feeding = 0
	var/status = FISH_ALIVE
	var/health = 100
	var/show_in_catalog = TRUE
	var/available_in_random_cases = TRUE
	var/random_case_rarity = FISH_RARITY_BASIC
	var/stable_population = 1
	var/last_breeding = 0
	var/breeding_timeout = 2 MINUTES
	var/in_stasis = FALSE

/obj/item/fish/Initialize()
	. = ..()
	if(!last_feeding)
		last_feeding = world.time
	if(!last_breeding)
		last_breeding = world.time
	if(!pixel_x)
		pixel_x = rand(-8, 8)
	if(!pixel_y)
		pixel_y = rand(-4, 4)
	START_PROCESSING(SSobj, src)

/obj/item/fish/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/fish/proc/enter_stasis()
	in_stasis = TRUE
	STOP_PROCESSING(SSobj, src)

/obj/item/fish/proc/exit_stasis()
	in_stasis = FALSE
	if(status != FISH_DEAD)
		START_PROCESSING(SSobj, src)

/obj/item/fish/proc/on_feeding()
	last_feeding = world.time

/obj/item/fish/proc/proper_environment()
	var/obj/structure/aquarium/aquarium = loc
	if(!istype(aquarium))
		return FALSE
	if(required_fluid_type != AQUARIUM_FLUID_ANADROMOUS)
		if(aquarium.fluid_type != required_fluid_type)
			return FALSE
	else if(aquarium.fluid_type != AQUARIUM_FLUID_SALTWATER && aquarium.fluid_type != AQUARIUM_FLUID_FRESHWATER)
		return FALSE
	if(aquarium.fluid_temp < required_temperature_min || aquarium.fluid_temp > required_temperature_max)
		return FALSE
	return TRUE

/obj/item/fish/proc/adjust_health(amt)
	health = clamp(amt, 0, initial(health))
	if(health <= 0)
		set_status(FISH_DEAD)

/obj/item/fish/proc/set_status(new_status)
	if(new_status == FISH_DEAD)
		status = FISH_DEAD
		STOP_PROCESSING(SSobj, src)
		if(istype(loc, /obj/structure/aquarium))
			loc.visible_message(SPAN_NOTICE("\The [name] dies."))
		else
			visible_message(SPAN_NOTICE("\The [name] dies."))
	else if(new_status == FISH_ALIVE)
		status = FISH_ALIVE
		health = initial(health)
		if(!in_stasis)
			START_PROCESSING(SSobj, src)

/obj/item/fish/proc/ready_to_reproduce()
	var/obj/structure/aquarium/aquarium = loc
	if(!istype(aquarium))
		return FALSE
	return aquarium.allow_breeding && health >= initial(health) && stable_population > 1 && world.time - last_breeding >= breeding_timeout

/obj/item/fish/proc/try_to_reproduce()
	var/obj/structure/aquarium/aquarium = loc
	if(!istype(aquarium))
		return
	var/fish_count = 0
	var/obj/item/fish/second_fish
	for(var/obj/item/fish/other in aquarium.contents)
		if(other.type != type)
			continue
		fish_count++
		if(other != src && other.ready_to_reproduce())
			second_fish = other
	if(fish_count >= stable_population || length(aquarium.contents) >= 20)
		return
	if(second_fish)
		new type(loc)
		last_breeding = world.time
		second_fish.last_breeding = world.time
		loc.visible_message(SPAN_NOTICE("New fish appear in \the [loc]."))

/obj/item/fish/Process()
	if(in_stasis || status != FISH_ALIVE)
		return
	var/health_change = 0
	if(!proper_environment())
		health_change -= 3
	if(last_feeding && world.time - last_feeding >= feeding_frequency)
		health_change -= 0.5
	else
		health_change += 0.5
	adjust_health(health + health_change)
	if(ready_to_reproduce())
		try_to_reproduce()

/proc/random_fish_type(case_fish_only = TRUE, required_fluid = null)
	var/list/chance_table = list()
	for(var/_fish_type in subtypesof(/obj/item/fish))
		if(_fish_type == /obj/item/fish)
			continue
		var/obj/item/fish/fish = _fish_type
		if(required_fluid && initial(fish.required_fluid_type) != required_fluid && initial(fish.required_fluid_type) != AQUARIUM_FLUID_ANADROMOUS)
			continue
		if(initial(fish.available_in_random_cases) || !case_fish_only)
			chance_table[fish] = initial(fish.random_case_rarity)
	if(!length(chance_table))
		return null
	return pickweight(chance_table)

/obj/item/fish/goldfish
	name = "goldfish"
	desc = "Despite common belief, goldfish do not have three-second memories. They can actually remember things that happened up to three months ago."
	icon_state = "goldfish"
	stable_population = 3

/obj/item/fish/angelfish
	name = "angelfish"
	desc = "Young Angelfish often live in groups, while adults prefer solitary life. They become territorial and aggressive toward other fish when they reach adulthood."
	icon_state = "angelfish"
	stable_population = 3

/obj/item/fish/guppy
	name = "guppy"
	desc = "Guppy is also known as rainbow fish because of the brightly colored body and fins."
	icon_state = "guppy"
	stable_population = 6

/obj/item/fish/plasmatetra
	name = "plasma tetra"
	desc = "Due to their small size, tetras are prey to many predators in their watery world, including eels, crustaceans, and invertebrates."
	icon_state = "plastetra"
	stable_population = 3

/obj/item/fish/catfish
	name = "cory catfish"
	desc = "A catfish has about 100,000 taste buds, and their bodies are covered with them to help detect chemicals present in the water and also to respond to touch."
	icon_state = "catfish"
	stable_population = 3

/obj/item/fish/clownfish
	name = "clownfish"
	desc = "Clownfish catch prey by swimming onto the reef, attracting larger fish, and luring them back to the anemone. The anemone will sting and eat the larger fish, leaving the remains for the clownfish."
	icon_state = "clownfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 4

/obj/item/fish/cardinal
	name = "cardinalfish"
	desc = "Cardinalfish are often found near sea urchins, where the fish hide when threatened."
	icon_state = "cardinalfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 4

/obj/item/fish/greenchromis
	name = "green chromis"
	desc = "The Chromis can vary in color from blue to green depending on the lighting and distance from the lights."
	icon_state = "greenchromis"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 5

/obj/item/fish/firefish
	name = "firefish goby"
	desc = "To communicate in the wild, the firefish uses its dorsal fin to alert others of potential danger."
	icon_state = "firefish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 3

/obj/item/fish/pufferfish
	name = "pufferfish"
	desc = "One Pufferfish contains enough toxins in its liver to kill 30 people."
	icon_state = "pufferfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 3

/obj/item/fish/lanternfish
	name = "lanternfish"
	desc = "Typically found in areas below 6600 feet below the surface of the ocean, they live in complete darkness."
	icon_state = "lanternfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	random_case_rarity = FISH_RARITY_VERY_RARE
	stable_population = 3

/obj/item/fish/dwarf_moonfish
	name = "dwarf moonfish"
	desc = "Ordinarily in the wild, the Zagoskian moonfish is around the size of a tuna, however through selective breeding a smaller breed suitable for being kept as an aquarium pet has been created."
	icon_state = "dwarf_moonfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 2

/obj/item/fish/gunner_jellyfish
	name = "gunner jellyfish"
	desc = "So called due to their resemblance to an artillery shell, the gunner jellyfish is native to Jitarai, where it is enjoyed as a delicacy."
	icon_state = "gunner_jellyfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 4

/obj/item/fish/needlefish
	name = "needlefish"
	desc = "A tiny, transparent fish which resides in large schools in the oceans of Jitarai. A common food for other, larger fish."
	icon_state = "needlefish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 12

/obj/item/fish/armorfish
	name = "armorfish"
	desc = "A small shellfish native to Jitarai's oceans, known for its exceptionally hard shell. Consumed similarly to prawns."
	icon_state = "armorfish"
	required_fluid_type = AQUARIUM_FLUID_SALTWATER
	stable_population = 10

/obj/item/fish/donkfish
	name = "donk co. company patent donkfish"
	desc = "A lab-grown donkfish. Its invention was an accident for the most part, as it was intended to be consumed in donk pockets. Unfortunately, it tastes horrible, so it has now become a pseudo-mascot."
	icon_state = "donkfish"
	random_case_rarity = FISH_RARITY_VERY_RARE
	required_fluid_type = AQUARIUM_FLUID_FRESHWATER
	stable_population = 4

/obj/item/fish/emulsijack
	name = "toxic emulsijack"
	desc = "Ah, the terrifying emulsijack. Created in a laboratory, this slimey, scaleless fish emits an invisible toxin that emulsifies other fish for it to feed on. Its only real use is for completely ruining a tank."
	icon_state = "emulsijack"
	random_case_rarity = FISH_RARITY_GOOD_LUCK_FINDING_THIS
	required_fluid_type = AQUARIUM_FLUID_ANADROMOUS
	stable_population = 3

/obj/item/fish/emulsijack/Process()
	var/emulsified = FALSE
	var/obj/structure/aquarium/aquarium = loc
	if(istype(aquarium))
		for(var/obj/item/fish/victim in aquarium.contents)
			if(istype(victim, /obj/item/fish/emulsijack))
				continue
			victim.adjust_health(victim.health - 3)
			emulsified = TRUE
	if(emulsified)
		adjust_health(health + 3)
		last_feeding = world.time
	return ..()

/obj/item/fish/ratfish
	name = "ratfish"
	desc = "A rat exposed to the murky waters of maintenance too long. Any higher power, if it revealed itself, would state that the ratfish's continued existence is extremely unwelcome."
	icon_state = "ratfish"
	random_case_rarity = FISH_RARITY_RARE
	required_fluid_type = AQUARIUM_FLUID_FRESHWATER
	stable_population = 10

/obj/item/fish_feed
	name = "fish feed can"
	desc = "Autogenerates nutritious fish feed based on the sample inside."
	icon = 'icons/obj/aquarium.dmi'
	icon_state = "fish_feed"
	w_class = ITEM_SIZE_TINY

/obj/item/fish_feed/attack_self(mob/user)
	to_chat(user, SPAN_NOTICE("You shake \the [src], producing a small amount of fish feed."))

/obj/item/aquarium_prop
	name = "generic aquarium prop"
	desc = "A decoration for an aquarium."
	icon = 'icons/obj/aquarium.dmi'
	w_class = ITEM_SIZE_TINY
	var/layer_mode = AQUARIUM_LAYER_MODE_BOTTOM

/obj/item/aquarium_prop/rocks
	name = "rocks"
	desc = "A small pile of smooth aquarium rocks."
	icon_state = "rocks"

/obj/item/aquarium_prop/seaweed_top
	name = "dense seaweeds"
	desc = "Tall swaying seaweeds."
	icon_state = "seaweeds_front"
	layer_mode = AQUARIUM_LAYER_MODE_TOP

/obj/item/aquarium_prop/seaweed
	name = "seaweeds"
	desc = "A patch of green seaweeds."
	icon_state = "seaweeds_back"

/obj/item/aquarium_prop/rockfloor
	name = "rock floor"
	desc = "A rocky floor piece for an aquarium."
	icon_state = "rockfloor"

/obj/item/aquarium_prop/treasure
	name = "tiny treasure chest"
	desc = "A tiny sunken treasure chest."
	icon_state = "treasure"

/obj/item/storage/box/aquarium_props
	name = "aquarium props box"
	desc = "All you need to make your aquarium look good."
	startswith = list(/obj/item/aquarium_prop/rocks = 1, /obj/item/aquarium_prop/seaweed_top = 1, /obj/item/aquarium_prop/seaweed = 1, /obj/item/aquarium_prop/rockfloor = 1, /obj/item/aquarium_prop/treasure = 1)

/obj/item/aquarium_kit
	name = "DIY aquarium construction kit"
	desc = "Everything you need to build your own aquarium. Use it in hand to build an aquarium."
	icon = 'icons/obj/aquarium.dmi'
	icon_state = "construction_kit"
	w_class = ITEM_SIZE_TINY

/obj/item/aquarium_kit/attack_self(mob/user)
	if(!user)
		return
	var/turf/T = get_turf(src)
	if(!T || T.density)
		to_chat(user, SPAN_WARNING("You need an open turf to build the aquarium."))
		return
	new /obj/structure/aquarium(T)
	user.visible_message(SPAN_NOTICE("\The [user] assembles \the [src] into an aquarium."), SPAN_NOTICE("You assemble \the [src] into an aquarium."))
	qdel(src)
	return TRUE

/obj/item/storage/fish_case
	name = "stasis fish case"
	desc = "A small case keeping any fish inside in stasis."
	icon = 'icons/obj/storage.dmi'
	icon_state = "box"
	w_class = ITEM_SIZE_SMALL
	var/obj/item/fish/contained_fish

/obj/item/storage/fish_case/Destroy()
	if(contained_fish)
		contained_fish.exit_stasis()
		contained_fish.forceMove(get_turf(src))
		contained_fish = null
	return ..()

/obj/item/storage/fish_case/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/fish))
		if(contained_fish)
			to_chat(user, SPAN_WARNING("\The [src] already holds a fish."))
			return TRUE
		user.drop_from_inventory(I, src)
		contained_fish = I
		contained_fish.enter_stasis()
		to_chat(user, SPAN_NOTICE("You place \the [I] into \the [src]."))
		return TRUE
	return ..()

/obj/item/storage/fish_case/attack_self(mob/user)
	if(contained_fish)
		var/obj/item/fish/released = contained_fish
		contained_fish = null
		released.exit_stasis()
		user.put_in_hands(released) || released.forceMove(get_turf(src))
		user.visible_message(SPAN_NOTICE("\The [user] releases \the [released] from \the [src]."), SPAN_NOTICE("You release \the [released] from \the [src]."))
		return TRUE
	to_chat(user, SPAN_NOTICE("\The [src] is empty."))
	return TRUE

/obj/item/storage/fish_case/random
	name = "random fish case"

/obj/item/storage/fish_case/random/Initialize()
	. = ..()
	var/fish_type = random_fish_type(TRUE)
	if(fish_type)
		var/obj/item/fish/F = new fish_type(src)
		contained_fish = F
		F.enter_stasis()

/obj/item/storage/fish_case/random/freshwater
	name = "freshwater fish case"

/obj/item/storage/fish_case/random/freshwater/Initialize()
	. = ..()
	var/fish_type = random_fish_type(TRUE, AQUARIUM_FLUID_FRESHWATER)
	if(fish_type)
		var/obj/item/fish/F = new fish_type(src)
		contained_fish = F
		F.enter_stasis()

/obj/item/storage/fish_case/random/saltwater
	name = "saltwater fish case"

/obj/item/storage/fish_case/random/saltwater/Initialize()
	. = ..()
	var/fish_type = random_fish_type(TRUE, AQUARIUM_FLUID_SALTWATER)
	if(fish_type)
		var/obj/item/fish/F = new fish_type(src)
		contained_fish = F
		F.enter_stasis()

/obj/item/book/fish_catalog
	name = "Fish Encyclopedia"
	desc = "Indexes all fish known to mankind (and related species)."
	icon = 'icons/obj/library.dmi'
	icon_state = "book"

/obj/item/book/fish_catalog/attack_self(mob/user)
	var/html = "<html><body><h2>Fish Encyclopedia</h2><table border='1' cellpadding='4'><tr><th>Fish</th><th>Water</th><th>Temperature</th><th>Description</th></tr>"
	for(var/_fish_type in subtypesof(/obj/item/fish))
		if(_fish_type == /obj/item/fish)
			continue
		var/obj/item/fish/fish = _fish_type
		if(!initial(fish.show_in_catalog))
			continue
		html += "<tr><td>[initial(fish.name)]</td><td>[initial(fish.required_fluid_type)]</td><td>[initial(fish.required_temperature_min)] - [initial(fish.required_temperature_max)] K</td><td>[initial(fish.desc)]</td></tr>"
	html += "</table></body></html>"
	show_browser(user, html, "window=fishcatalog;size=700x500")
	return TRUE

/obj/structure/aquarium
	name = "aquarium"
	desc = "A glass aquarium tank."
	density = TRUE
	anchored = TRUE
	icon = 'icons/obj/aquarium.dmi'
	icon_state = "aquarium_base"
	var/fluid_type = AQUARIUM_FLUID_FRESHWATER
	var/fluid_temp = DEFAULT_AQUARIUM_TEMP
	var/min_fluid_temp = MIN_AQUARIUM_TEMP
	var/max_fluid_temp = MAX_AQUARIUM_TEMP
	var/allow_breeding = FALSE
	var/panel_open = TRUE
	var/list/fluid_types = list(AQUARIUM_FLUID_SALTWATER, AQUARIUM_FLUID_FRESHWATER, AQUARIUM_FLUID_SULPHWATEVER, AQUARIUM_FLUID_AIR)

/obj/structure/aquarium/Initialize()
	. = ..()
	update_icon()

/obj/structure/aquarium/Destroy()
	var/turf/T = get_turf(src)
	for(var/atom/movable/AM in contents)
		AM.forceMove(T)
	return ..()

/obj/structure/aquarium/on_update_icon()
	cut_overlays()
	for(var/obj/item/aquarium_prop/prop in contents)
		if(prop.layer_mode == AQUARIUM_LAYER_MODE_BOTTOM)
			var/image/I = image(prop.icon, prop.icon_state, pixel_x = prop.pixel_x, pixel_y = prop.pixel_y)
			add_overlay(I)
	for(var/obj/item/fish/fish in contents)
		var/image/F = image(fish.icon, fish.icon_state, pixel_x = fish.pixel_x, pixel_y = fish.pixel_y)
		add_overlay(F)
	for(var/obj/item/aquarium_prop/prop in contents)
		if(prop.layer_mode == AQUARIUM_LAYER_MODE_TOP)
			var/image/I = image(prop.icon, prop.icon_state, pixel_x = prop.pixel_x, pixel_y = prop.pixel_y)
			add_overlay(I)
	if(panel_open)
		add_overlay("panel")
	add_overlay("aquarium_glass")

/obj/structure/aquarium/examine(mob/user, distance)
	. = ..()
	var/fish_count = 0
	for(var/obj/item/fish/fish in contents)
		fish_count++
	to_chat(user, SPAN_NOTICE("It is filled with [fluid_type] at [fluid_temp] K and contains [fish_count] fish. Alt-click to [panel_open ? "close" : "open"] the control panel."))
	return .

/obj/structure/aquarium/AltClick(mob/user)
	if(!user || !user.Adjacent(src))
		return ..()
	panel_open = !panel_open
	update_icon()
	return TRUE

/obj/structure/aquarium/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/fish))
		if(length(contents) >= 12)
			to_chat(user, SPAN_WARNING("\The [src] is full!"))
			return TRUE
		user.drop_from_inventory(I, src)
		if(!I.pixel_x)
			I.pixel_x = rand(-8, 8)
		if(!I.pixel_y)
			I.pixel_y = rand(-4, 4)
		to_chat(user, SPAN_NOTICE("You place \the [I] into \the [src]."))
		update_icon()
		return TRUE
	if(istype(I, /obj/item/aquarium_prop))
		user.drop_from_inventory(I, src)
		I.pixel_x = rand(-8, 8)
		I.pixel_y = rand(-4, 4)
		to_chat(user, SPAN_NOTICE("You place \the [I] into \the [src]."))
		update_icon()
		return TRUE
	if(istype(I, /obj/item/fish_feed))
		for(var/obj/item/fish/F in contents)
			F.on_feeding()
		user.visible_message(SPAN_NOTICE("\The [user] feeds the fish in \the [src]."), SPAN_NOTICE("You feed the fish in \the [src]."))
		return TRUE
	return ..()

/obj/structure/aquarium/attack_hand(mob/user)
	if(panel_open)
		open_menu(user)
	else
		to_chat(user, SPAN_NOTICE("The control panel is closed. Alt-click \the [src] to open it."))
	return TRUE

/obj/structure/aquarium/proc/open_menu(mob/user)
	var/choice = tgui_input_list(user, "Aquarium ([fluid_type], [fluid_temp] K)", "Aquarium Controls", list("Change fluid", "Set temperature", "Toggle breeding", "Remove contents"))
	if(!choice)
		return
	switch(choice)
		if("Change fluid")
			var/new_fluid = tgui_input_list(user, "Choose the aquarium fluid.", "Aquarium Fluid", fluid_types, fluid_type)
			if(new_fluid in fluid_types)
				fluid_type = new_fluid
				user.visible_message(SPAN_NOTICE("\The [user] fills \the [src] with [fluid_type]."), SPAN_NOTICE("You fill \the [src] with [fluid_type]."))
				update_icon()
		if("Set temperature")
			var/input = tgui_input_text(user, "Set temperature in Kelvin ([min_fluid_temp] - [max_fluid_temp] K).", "Aquarium Temperature", "[fluid_temp]", 6)
			var/value = text2num(input)
			if(isnum(value))
				fluid_temp = clamp(value, min_fluid_temp, max_fluid_temp)
				to_chat(user, SPAN_NOTICE("You set \the [src]'s heater to [fluid_temp] K."))
		if("Toggle breeding")
			allow_breeding = !allow_breeding
			to_chat(user, SPAN_NOTICE("You [allow_breeding ? "enable" : "disable"] fish breeding in \the [src]."))
		if("Remove contents")
			var/list/options = list()
			for(var/atom/movable/AM in contents)
				options += AM
			if(!length(options))
				to_chat(user, SPAN_NOTICE("\The [src] is empty."))
				return
			var/atom/movable/picked = tgui_input_list(user, "Remove what?", "Aquarium Contents", options)
			if(picked && (picked in contents))
				if(isitem(picked))
					if(!user.put_in_hands(picked))
						picked.forceMove(get_turf(src))
				else
					picked.forceMove(get_turf(src))
				to_chat(user, SPAN_NOTICE("You remove \the [picked] from \the [src]."))
				update_icon()

/obj/structure/aquarium/prefilled/Initialize()
	. = ..()
	new /obj/item/aquarium_prop/rocks(src)
	new /obj/item/aquarium_prop/seaweed(src)
	new /obj/item/fish/goldfish(src)
	new /obj/item/fish/angelfish(src)
	new /obj/item/fish/guppy(src)
	update_icon()
