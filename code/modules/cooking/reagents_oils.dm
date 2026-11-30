// Ported from Aurora.3 generic_food.dm - fats and cooking oils
/datum/reagent/nutriment/triglyceride
	name = "Triglyceride"
	description = "More commonly known as fat, the third macronutrient, with over double the energy content of carbs and protein"

	reagent_state = SOLID
	nutriment_factor = 12
	color = "#ffdfb0"
	taste_description = "fat"

/datum/reagent/nutriment/triglyceride/oil
	//Having this base class in case we want to add more variants of oil
	name = "Oil"
	description = "Oils are liquid fats."
	reagent_state = LIQUID
	color = "#c79705"
	touch_met = 1.5
	var/lastburnmessage = 0
	taste_description = "some sort of oil"
	taste_mult = 0.1

/datum/reagent/nutriment/triglyceride/oil/touch_turf(turf/simulated/T, amount, datum/reagents/holder)
	if (!istype(T))
		return
	if (amount >= 3)
		T.wet_floor(amount)

/// Calculates a scaling factor for scalding damage, based on the temperature of the oil and creature's heat resistance
/datum/reagent/nutriment/triglyceride/oil/proc/heatdamage(mob/living/carbon/M, datum/reagents/holder)
	// Human heat damage threshold.
	var/threshold = 360
	var/step = 60
	if (ishuman(M))
		var/mob/living/carbon/human/H = M
		if (H.species)
			threshold = H.species.heat_level_1
			step = (H.species.heat_level_2 - H.species.heat_level_1)*1.5

	var/temperature = holder.my_atom ? holder.my_atom.temperature : T20C
	// If temperature is too low to burn, return a factor of 0. no damage.
	if (temperature < threshold)
		return 0

	return min((temperature - threshold)/step, 2.5)

/datum/reagent/nutriment/triglyceride/oil/corn
	name = "Corn Oil"
	description = "An oil derived from various types of corn."
	taste_description = "corn oil"

/datum/reagent/nutriment/triglyceride/oil/peanut
	name = "Peanut Oil"
	description = "A flavourful oil derived from roasted peanuts."
	color = "#ba8002"
	taste_description = "smoky peanut oil"
	taste_mult = 1
