/datum/reagent/medicine/antiparasitic
	name = "Antiparasitic"
	description = "A broad-spectrum vermifuge that purges internal parasites."
	taste_description = "bitter medicine"
	color = "#8ba85a"
	metabolism = REM * 0.5

/datum/reagent/medicine/antiparasitic/affect_blood(mob/living/carbon/M, alien, removed)
	if(alien == IS_DIONA)
		return
	M.add_chemical_effect(CE_ANTIPARASITE, 2)
