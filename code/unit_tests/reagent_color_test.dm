
/datum/unit_test/reagent_colors_test
	name = "REAGENTS: Reagents must have valid colors without alpha in color value"

/datum/unit_test/reagent_colors_test/start_test()
	var/list/bad_reagents = list()

	for(var/T in typesof(/datum/reagent))
		var/datum/reagent/R = T
		if(length(initial(R.color)) != 7)
			bad_reagents += "[T] ([initial(R.color)])"

	if(length(bad_reagents))
		fail("Reagents with invalid colors found: [english_list(bad_reagents)]")
	else
		pass("All reagents have valid colors.")

	return 1

/datum/unit_test/reagent_reaction_definitions_shall_be_valid
	name = "REAGENTS: Chemical reaction definitions shall reference valid reagents"

/datum/unit_test/reagent_reaction_definitions_shall_be_valid/start_test()
	var/list/reactions = SSchemistry.chemical_reactions
	if(!length(reactions))
		fail("The chemistry subsystem did not populate any chemical reactions.")
		return 1

	var/list/problems = list()
	var/expected_count = 0
	for(var/reaction_type in subtypesof(/datum/chemical_reaction))
		expected_count++
	if(length(reactions) != expected_count)
		problems += "The chemistry subsystem registered [length(reactions)] reactions for [expected_count] reaction types."

	for(var/datum/chemical_reaction/R in reactions)
		if(R.result)
			if(!ispath(R.result, /datum/reagent))
				problems += "[R.type] result is not a valid reagent type: [R.result]."
			if(!isnum(R.result_amount) || R.result_amount <= 0)
				problems += "[R.type] has result [R.result] but an invalid result_amount: [R.result_amount]."
		check_definition_reagent_list(R.required_reagents, "[R.type].required_reagents", problems)
		check_definition_reagent_list(R.catalysts, "[R.type].catalysts", problems, TRUE)
		check_definition_reagent_list(R.inhibitors, "[R.type].inhibitors", problems, TRUE)
		check_definition_reagent_list(R.results, "[R.type].results", problems)
		check_definition_reagent_list(R.byproducts, "[R.type].byproducts", problems)
		if(!isnum(R.minimum_temperature) || !isnum(R.maximum_temperature) || R.minimum_temperature > R.maximum_temperature)
			problems += "[R.type] has an invalid temperature range: [R.minimum_temperature] to [R.maximum_temperature]."
		else if(!isnull(R.ideal_temperature) && (!isnum(R.ideal_temperature) || R.ideal_temperature < R.minimum_temperature || R.ideal_temperature > R.maximum_temperature))
			problems += "[R.type] has an ideal_temperature outside its allowed temperature range."

	if(length(problems))
		for(var/problem in problems)
			log_bad(problem)
		fail("[length(problems)] chemical reaction definition issue\s found.")
	else
		pass("All [length(reactions)] chemical reactions reference valid reagents.")
	return 1

/datum/unit_test/reagent_reaction_definitions_shall_be_valid/proc/check_definition_reagent_list(list/entries, where, list/problems, allow_presence_only = FALSE)
	if(isnull(entries))
		return
	if(!islist(entries))
		problems += "[where] is not a list."
		return
	for(var/reagent_type in entries)
		if(!ispath(reagent_type, /datum/reagent))
			problems += "[where] references an invalid reagent: [reagent_type]."
		var/amount = entries[reagent_type]
		if(isnull(amount) && allow_presence_only)
			continue
		if(!isnum(amount) || amount <= 0)
			problems += "[where] has an invalid amount for [reagent_type]: [amount]."

/datum/unit_test/reagent_thermal_products_shall_be_valid
	name = "REAGENTS: Heating and chilling products shall reference valid reagents"

/datum/unit_test/reagent_thermal_products_shall_be_valid/start_test()
	var/list/problems = list()
	var/datum/reagents/holder = new(1000, GLOB.temp_reagents_holder)
	for(var/reagent_type in subtypesof(/datum/reagent))
		if(ispath(reagent_type, /datum/reagent/random))
			continue
		var/datum/reagent/R = new reagent_type(holder)
		check_thermal_product_list(R.heating_products, "[reagent_type].heating_products", problems)
		check_thermal_product_list(R.chilling_products, "[reagent_type].chilling_products", problems)
		if(LAZYLEN(R.heating_products) && isnull(R.heating_point))
			problems += "[reagent_type] defines heating_products but no heating_point."
		if(LAZYLEN(R.chilling_products) && isnull(R.chilling_point))
			problems += "[reagent_type] defines chilling_products but no chilling_point."
		qdel(R)
	qdel(holder)

	if(length(problems))
		for(var/problem in problems)
			log_bad(problem)
		fail("[length(problems)] reagent thermal product issue\s found.")
	else
		pass("All reagent heating and chilling products reference valid reagents.")
	return 1

/datum/unit_test/reagent_thermal_products_shall_be_valid/proc/check_thermal_product_list(list/entries, where, list/problems)
	if(isnull(entries))
		return
	if(!islist(entries))
		problems += "[where] is not a list."
		return
	for(var/reagent_type in entries)
		if(!ispath(reagent_type, /datum/reagent))
			problems += "[where] references an invalid reagent: [reagent_type]."
