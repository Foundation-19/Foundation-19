/datum/event/vent_clog
	announceWhen = 1
	startWhen = 5
	endWhen = 35
	var/interval = 2
	var/list/obj/machinery/atmospherics/unary/vent_scrubber/vents = list()
	var/list/gunk = list(
		/datum/reagent/water = 10,
		/datum/reagent/carbon = 5,
		/datum/reagent/nutriment/flour = 8,
		/datum/reagent/nutriment = 6,
		/datum/reagent/capsaicin/condensed = 2,
		/datum/reagent/fuel = 4,
		/datum/reagent/blood = 2,
		/datum/reagent/drink/coffee = 4,
		/datum/reagent/drink/hot_coco = 3,
		/datum/reagent/luminol = 2,
		/datum/reagent/toxin = 3,
		/datum/reagent/toxin/fertilizer = 2,
		/datum/reagent/crayon_dust = 1,
		/datum/reagent/sugar = 2,
		/datum/reagent/sodiumchloride = 2,
		/datum/reagent/water/holywater = 1
	)

/datum/event/vent_clog/setup()
	endWhen = rand(25, 100)
	for(var/obj/machinery/atmospherics/unary/vent_scrubber/vent in SSmachines.machinery)
		if(!vent || !(vent.z in affecting_z))
			continue
		if(vent.welded)
			continue
		if(!vent.network || vent.network.normal_members.len <= 20)
			continue
		vents += vent
	if(!length(vents))
		kill()

/datum/event/vent_clog/tick()
	if(activeFor % interval == 0)
		var/obj/machinery/atmospherics/unary/vent_scrubber/vent = pick_n_take(vents)
		if(vent && vent.loc && !vent.welded)
			var/chem = pickweight(gunk)
			var/reagent_amount = rand(2, 5) * 5
			var/datum/reagents/R = new /datum/reagents(reagent_amount, vent)
			R.add_reagent(chem, reagent_amount)
			var/turf/vent_turf = get_turf(vent)
			var/datum/effect/effect/system/smoke_spread/chem/smoke = new
			smoke.show_log = 0
			smoke.attach(vent_turf)
			smoke.set_up(R, 10, 0, vent_turf)
			playsound(vent.loc, 'sounds/effects/smoke.ogg', 50, 1, -3)
			smoke.start()
			qdel(R)

/datum/event/vent_clog/announce()
	command_announcement.Announce("The scrubbers network is experiencing a backpressure surge. Some ejection of contents may occur.", "Atmospherics alert", zlevels = affecting_z)
