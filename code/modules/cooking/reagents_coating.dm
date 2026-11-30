// Ported from Aurora.3 generic_ingredients.dm
// Coatings are used in cooking. Dipping food items in a reagent container with
// a coating in it covers the food in that, which adds a masked overlay to the sprite.
// Coatings have both a raw and a cooked image. Raw coating is generally unhealthy.
// Generally coatings are intended for deep frying foods.
/datum/reagent/nutriment/coating
	name = "coating"
	nutriment_factor = 4 //Less dense than the food itself, but coatings still add extra calories
	taste_description = "some sort of frying coating"
	var/icon_raw
	var/icon_cooked
	var/coated_adj = "coated"
	var/cooked_name = "coating"

/datum/reagent/nutriment/coating/affect_ingest(mob/living/carbon/M, alien, removed)
	if (!islist(data) || !data["cooked"])
		//Raw coatings will sometimes cause vomiting
		if (ishuman(M) && prob(1))
			var/mob/living/carbon/human/H = M
			H.empty_stomach()
	. = ..()

//Batter which is part of objects at compiletime spawns in a cooked state
/datum/reagent/nutriment/coating/batter
	name = "Batter Mix"
	cooked_name = "batter"
	color = "#f5f4e9"
	reagent_state = LIQUID
	icon_raw = "batter_raw"
	icon_cooked = "batter_cooked"
	coated_adj = "battered"
	taste_description = "batter"

/datum/reagent/nutriment/coating/beerbatter
	name = "Beer Batter Mix"
	cooked_name = "beer batter"
	color = "#f5f4e9"
	reagent_state = LIQUID
	icon_raw = "batter_raw"
	icon_cooked = "batter_cooked"
	coated_adj = "beer-battered"
	taste_description = "beer-batter"
