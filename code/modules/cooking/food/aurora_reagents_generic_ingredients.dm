// Ported from Aurora.3: code\modules\reagents\Chemistry-Reagents\Chemistry-Reagents-Food-Drink\generic_ingredients.dm

/datum/reagent/browniemix
	name = "Brownie Mix"
	description = "A dry mix for making delicious brownies."
	reagent_state = SOLID
	color = "#441a03"
	taste_description = "chocolate"
/datum/reagent/condiment/syrup_berry
	name = "Berry Syrup"
	description = "Thick berry syrup used to flavor drinks."
	taste_description = "berry"
	color = "#c00726"
	glass_name = "berry syrup"
	glass_desc = "Thick berry syrup used to flavor drinks."
	condiment_desc = "It's not just berry, it's VERY berry! Which berry? Don't worry about it!"
	condiment_icon_state = "syrup_berry"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_blueberry
	name = "Blueberry Syrup"
	description = "Thick blueberry syrup used to flavor drinks."
	taste_description = "blueberry"
	color = "#0a0094"
	glass_name = "blueberry syrup"
	glass_desc = "Thick blueberry syrup used to flavor drinks."
	condiment_desc = "Da ba dee da be da."
	condiment_icon_state = "syrup_blueberry"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_blueraspberry
	name = "Blue Raspberry Syrup"
	description = "Thick blue raspberry syrup used to flavor drinks."
	taste_description = "blue raspberry"
	color = "#21154d"
	glass_name = "blue raspberry syrup"
	glass_desc = "Thick blue raspberry syrup used to flavor drinks."
	taste_mult = 5
	condiment_desc = "Now with extra GMOs!"
	condiment_icon_state = "syrup_blue_raspberry"
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_caramel
	name = "Caramel Syrup"
	description = "Thick caramel syrup used to flavor drinks."
	taste_description = "caramel"
	color = "#85461e"
	glass_name = "caramel syrup"
	glass_desc = "Thick caramel syrup used to flavor drinks."
	condiment_desc = "There wasn't enough sugar in your sugar so we added sugar to it."
	condiment_icon_state = "syrup_caramel"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_chocolate
	name = "Chocolate Syrup"
	description = "Thick chocolate syrup used to flavor drinks."
	taste_description = "chocolate"
	color = "#542a0c"
	glass_name = "chocolate syrup"
	glass_desc = "Thick chocolate syrup used to flavor drinks."
	condiment_desc = "Must... resist... urge... to directly... pour... in mouth..."
	condiment_icon_state = "syrup_chocolate"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_pumpkin
	name = "Pumpkin Spice Syrup"
	description = "Thick spiced pumpkin syrup used to flavor drinks."
	taste_description = "spiced pumpkin"
	color = "#d88b4c"
	glass_name = "pumpkin spice syrup"
	glass_desc = "Thick spiced pumpkin syrup used to flavor drinks."
	condiment_desc = "A concentrated, emergency ration of pumpkin spice to apply in case of cold weather."
	condiment_icon_state = "syrup_pumpkin"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_raspberry
	name = "Raspberry Syrup"
	description = "Thick raspberry syrup used to flavor drinks."
	taste_description = "raspberry"
	color = "#ad0042"
	glass_name = "raspberry syrup"
	glass_desc = "Thick raspberry syrup used to flavor drinks."
	condiment_desc = "Ra ra raspberry concentrated flavoring!"
	condiment_icon_state = "syrup_raspberry"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_strawberry
	name = "Strawberry Syrup"
	description = "Thick strawberry syrup used to flavor drinks."
	taste_description = "strawberry"
	color = "#b40000"
	glass_name = "strawberry syrup"
	glass_desc = "Thick strawberry syrup used to flavor drinks."
	condiment_desc = "Made with real strawberries! Probably! Somewhere in there, I'm sure!"
	condiment_icon_state = "syrup_strawberry"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/condiment/syrup_vanilla
	name = "Vanilla Syrup"
	description = "Thick vanilla syrup used to flavor drinks."
	taste_description = "vanilla"
	color = "#f3e5ab"
	glass_name = "vanilla syrup"
	glass_desc = "Thick vanilla syrup used to flavor drinks."
	condiment_desc = "A bottle of vanilla flavored syrup. For pancakes, drinks and... whatever else!"
	condiment_icon_state = "syrup_vanilla"
	taste_mult = 5
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/nutriment/caramel
	name = "Caramel Sugar"
	reagent_state = SOLID
	description = "Caramelised sugar, used in various recipes."
	taste_description = "toasty sweetness"
/datum/reagent/nutriment/choconutspread
	name = "Choco-Nut Spread"
	description = "Creamy chocolate spread with a nutty undertone."
	reagent_state = LIQUID
	nutriment_factor = 5
	color = "#2c1000"
	taste_description = "nutty chocolate"
	taste_mult = 2
	condiment_name = "NTella jar"
	condiment_desc = "Originally called 'Entella', it was rebranded after being bought by Getmore. Some Humans insist this chocolate hazelnut spread might be the best thing they've ever created."
	condiment_icon_state = "NTellajar"
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/nutriment/gelatin
	name = "Gelatin"
	description = "A translucent, typically flavorless powder used in cooking."
	reagent_state = SOLID
	nutriment_factor = 1
	color = "#CBBCA9"
	taste_description = "jiggliness"
	condiment_name = "Gelatin Box"
	condiment_icon_state = "gello"
	condiment_desc = "An unassuming box of raw powdered gelatin. Let's get jiggly."
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/nutriment/grapejelly
	name = "Grape Jelly"
	description = "A jelly produced from blending grapes."
	color = "#410083"
	taste_description = "grapes"
	condiment_name = "Grape Jelly"
	condiment_desc = "A jar of jelly derived from grapes. Superior to cherry jelly."
	condiment_icon_state = "grapejelly"
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/nutriment/mayonnaise
	name = "Mayonnaise"
	description = "Mayonnaise, a staple classic for sandwiches."
	taste_description = "mayonnaise"
	reagent_state = LIQUID
	nutriment_factor = 4
	color = "#F0EBD8"
	condiment_name = "mayonnaise"
	condiment_desc = "Great for sandwiches!"
	condiment_icon_state = "mayonnaise"
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/nutriment/peanutbutter
	name = "Peanut Butter"
	description = "Clearer the better spread, exception for those who are deathly allergic."
	reagent_state = LIQUID
	nutriment_factor = 5
	color = "#AD7937"
	taste_description = "peanut butter"
	taste_mult = 2
	condiment_name = "peanut butter jar"
	condiment_desc = "Great with jelly!"
	condiment_icon_state = "pbjar"
	condiment_center_of_mass = "x=16;y=8"
/datum/reagent/nutriment/protein/cream_cheese
	name = "Cream Cheese"
	description = "Cheese of the creamed variety."
	taste_description = "cream cheese"
	reagent_state = LIQUID
	nutriment_factor = 3
	color = "#ffffff"
	condiment_name = "cream cheese"
	condiment_desc = "Cheese of the creamed variety."
	condiment_icon_state = "cream_cheese"
	value = 0.2
	taste_mult = 2
/datum/reagent/nutriment/sweet_chili
	name = "Sweet Chili Sauce"
	description = "Spicy AND sweet!"
	reagent_state = LIQUID
	color = "#dd4103"
	taste_description = "sweet chili"
	taste_mult = 1.5
	value = 0.2
	condiment_name = "sweet chili"
	condiment_desc = "Sweet chili sauce, for those who want spicy food but are afraid to commit."
	condiment_icon_state = "sweet_chili"
/datum/reagent/nutriment/vanilla
	name = "Vanilla Extract"
	description = "The extract from vanilla beans..."
	color = "#e8efe5"
	taste_description = "vanilla"
	condiment_desc = "A cute little bottle holding great and intense powers within. The power of Vanilla extract."
	condiment_icon_state = "vanilla"
/datum/reagent/spacespice
	name = "Space Spice"
	description = "An exotic blend of spices for cooking. It must flow."
	reagent_state = SOLID
	color = "#e08702"
	taste_description = "spices"
	taste_mult = 1.5
	fallback_specific_heat = 2
	condiment_name = "bottle of space spice"
	condiment_icon_state = "spacespicebottle"
	condiment_center_of_mass = "x=16;y=10"
/datum/reagent/spacespice/pumpkinspice
	name = "Pumpkin Spice"
	description = "A delicious seasonal flavoring."
	color = "#AE771C"
	taste_description = "autumn bliss"
	condiment_name = "Pumpkin Spice"
	condiment_desc = "Every teenager's favorite seasonal ingredient."
	condiment_icon_state = "pumpkinspice"
	condiment_center_of_mass = "x=16;y=8"
