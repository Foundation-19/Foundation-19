// Reagents that put people to sleep, slow them down, or otherwise directly impair their functions.
// This doesn't include things like cryptobiolin and impedrezene - sedatives are strictly for sleepiness and slowing, even if they're also toxic.

/datum/reagent/soporific
	name = "Soporific"
	description = "An effective hypnotic used to treat insomnia."
	taste_description = "bitterness"
	reagent_state = LIQUID
	color = "#009ca8"
	metabolism = REM * 0.5
	overdose = REAGENTS_OVERDOSE
	value = 2.5
	scannable = TRUE
	should_admin_log = TRUE

/datum/reagent/soporific/affect_blood(mob/living/carbon/M, alien, removed)
	if (alien == IS_DIONA)
		return

	var/threshold = 1
	if (alien == IS_SKRELL)
		threshold = 1.2

	if (M.chem_doses[type] < 1 * threshold)
		if (M.chem_doses[type] == metabolism * 2 || prob(5))
			M.emote("yawn")
	else if (M.chem_doses[type] < 1.5 * threshold)
		M.set_eye_blur_if_lower(10 SECONDS)
	else if (M.chem_doses[type] < 5 * threshold)
		if (prob(50))
			M.Weaken(2)
			M.add_chemical_effect(CE_SEDATE, 1)
		M.set_drowsiness_if_lower(20 SECONDS)
	else
		M.sleeping = max(M.sleeping, 20)
		M.set_drowsiness_if_lower(60 SECONDS)
		M.add_chemical_effect(CE_SEDATE, 1)
	M.add_chemical_effect(CE_PULSE, -1)

// Simple animals have no metabolism, so sedatives only reach them through
// the touch path (e.g. a chemdart payload dumped via trans_to_mob's
// fallback). Weaken decays 1 per Life tick on simple animals.
/datum/reagent/soporific/touch_mob(mob/living/L, amount)
	if(istype(L, /mob/living/simple_animal/hostile/scp247))
		L.Weaken(min(amount * 1.5, 45))
		L.visible_message(SPAN_WARNING("\The [L] staggers, eyelids drooping!"), SPAN_WARNING("You stagger, your eyelids drooping!"))
		remove_self(amount)

/datum/reagent/vecuronium_bromide/touch_mob(mob/living/L, amount)
	if(istype(L, /mob/living/simple_animal/hostile/scp247))
		L.Weaken(min(amount * 1.5, 45))
		L.visible_message(SPAN_WARNING("\The [L] wobbles as its muscles slacken!"), SPAN_WARNING("You wobble as your muscles slacken!"))
		remove_self(amount)

/datum/reagent/chloral_hydrate/touch_mob(mob/living/L, amount)
	if(istype(L, /mob/living/simple_animal/hostile/scp247))
		L.Weaken(min(amount * 2, 60))
		L.visible_message(SPAN_DANGER("\The [L] collapses into a dazed heap!"), SPAN_DANGER("You collapse into a dazed heap!"))
		remove_self(amount)



/datum/reagent/vecuronium_bromide
	name = "Vecuronium Bromide"
	description = "A powerful paralytic."
	taste_description = "metallic"
	reagent_state = SOLID
	color = "#ff337d"
	metabolism = REM * 0.5
	overdose = REAGENTS_OVERDOSE * 0.5
	value = 2.6
	should_admin_log = TRUE

/datum/reagent/vecuronium_bromide/affect_blood(mob/living/carbon/M, alien, removed)
	if (alien == IS_DIONA)
		return

	var/threshold = 2
	if (alien == IS_SKRELL)
		threshold = 2.4

	if (M.chem_doses[type] >= metabolism * threshold * 0.5)
		M.set_confusion_if_lower(5 SECONDS)
		M.add_chemical_effect(CE_VOICELOSS, 1)
	if (M.chem_doses[type] > threshold * 0.5)
		M.adjust_dizzy(3 SECONDS)
		M.Weaken(2)
	if (M.chem_doses[type] == round(threshold * 0.5, metabolism))
		to_chat(M, SPAN_WARNING("Your muscles slacken and cease to obey you."))
	if (M.chem_doses[type] >= threshold)
		M.add_chemical_effect(CE_SEDATE, 1)
		M.set_eye_blur_if_lower(10 SECONDS)

	if (M.chem_doses[type] > 1 * threshold)
		M.adjustToxLoss(removed)



/datum/reagent/chloral_hydrate
	name = "Chloral Hydrate"
	description = "A powerful sedative."
	taste_description = "bitterness"
	reagent_state = SOLID
	color = "#000067"
	metabolism = REM * 0.5
	overdose = REAGENTS_OVERDOSE * 0.5
	value = 2.6
	should_admin_log = TRUE

/datum/reagent/chloral_hydrate/affect_blood(mob/living/carbon/M, alien, removed)
	if (alien == IS_DIONA)
		return

	var/threshold = 1
	if (alien == IS_SKRELL)
		threshold = 1.2
	M.add_chemical_effect(CE_SEDATE, 1)

	if (M.chem_doses[type] <= metabolism * threshold)
		M.adjust_confusion(2 SECONDS)
		M.adjust_drowsiness(2 SECONDS)

	if (M.chem_doses[type] < 2 * threshold)
		M.Weaken(30)
		M.set_eye_blur_if_lower(10 SECONDS)
	else
		M.sleeping = max(M.sleeping, 30)

	if (M.chem_doses[type] > 1 * threshold)
		M.adjustToxLoss(removed)



/// Chloral hydrate disguised as beer, for use by emagged/traitor service robots.
/datum/reagent/chloral_hydrate/beer
	name = "Beer"
	description = "An alcoholic beverage made from malted grains, hops, yeast, and water. The fermentation appears to be incomplete." //If the players manage to analyze this, they deserve to know something is wrong.
	taste_description = "shitty piss water"
	reagent_state = LIQUID
	color = "#ffd300"

	glass_name = "beer"
	glass_desc = "A freezing pint of beer"



/datum/reagent/toxin/zombie_powder
	name = "Zombie Powder"
	description = "A strong neurotoxin that puts the subject into a death-like state."
	taste_description = "death"
	reagent_state = SOLID
	color = "#669900"
	metabolism = REM
	strength = 3
	target_organ = BP_BRAIN
	heating_message = "melts into a liquid slurry."
	heating_products = list(/datum/reagent/toxin/carpotoxin, /datum/reagent/soporific, /datum/reagent/copper)
	heating_prod_english = "<span codexlink='carpotoxin (chemical)'>carpotoxin</span>, <span codexlink='soporific (chemical)'>soporific</span>, and <span codexlink='copper (chemical)'>copper</span>"

/datum/reagent/toxin/zombie_powder/affect_blood(mob/living/carbon/M, alien, removed)
	..()
	if (alien == IS_DIONA)
		return
	M.status_flags |= FAKEDEATH
	M.adjustOxyLoss(3 * removed)
	M.Weaken(10)
	M.set_silence_if_lower(10 SECONDS)
	if (M.chem_doses[type] <= removed) //half-assed attempt to make timeofdeath update only at the onset
		M.timeofdeath = world.time
	M.add_chemical_effect(CE_NOPULSE, 1)

/datum/reagent/toxin/zombie_powder/Destroy()
	if (holder && holder.my_atom && ismob(holder.my_atom))
		var/mob/M = holder.my_atom
		M.status_flags &= ~FAKEDEATH
	. = ..()
