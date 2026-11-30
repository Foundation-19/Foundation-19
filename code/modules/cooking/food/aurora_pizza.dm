// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\pizza.dm

/obj/item/reagent_containers/food/snacks/bacon_flatbread // HUH?????
	name = "bacon cheese flatbread"
	desc = "Not a pizza."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "bacon_pizza"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("flatbread" = 5))
	filling_color = "#BD8939"
/obj/item/reagent_containers/food/snacks/chocolate_pizza_slice
	name = "chocolate pizza slice"
	desc = "About 9 different sugary things that are horribly bad for you and at least 3 infractions of culinary law spread colorfully on some pizza dough. This candy-coated slice of what can only charitably be referred to as pizza is sure to give you seconds of joy and days of elevated blood pressure!"
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "chocolate_pizza_slice"
	filling_color = "#5f2e12"
	bitesize = 2
	center_of_mass = "x=18;y=13"

//Deep Dish
/obj/item/reagent_containers/food/snacks/deepdish/margheritaslice
	name = "deep dish margherita slice"
	icon = 'icons/obj/cooking/food/pizza.dmi'
	desc = "There are only two places in the spur where you can find an authentic deep dish pizza - Chicago and Biesel."
	icon_state = "deepdish_margherita_slice"
	filling_color = "#b32b13"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/deepdish/mushroom_slice
	name = "deep dish mushroom pizza slice"
	desc = "In a deep dish, there is mushroom for your pizza." //*air horn noise*
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "deepdish_mushroom_slice"
	filling_color = "#ebd780"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/deepdish/pepperoni_slice
	name = "deep dish pepperoni pizza slice"
	desc = "A thick, cakey slice of pizza with slices of zesty pepperoni on it. Not quite what our Italian ancestors imagined, but delicious nevertheless."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "deepdish_pepperoni_slice"
	filling_color = "#b32b13"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/deepdish/seafood_slice
	name = "deep dish seafood pizza slice"
	desc = "A delicious Craterview-style slice of deep dish pizza for people on a seafood diet. They sea food, they... uh... pizza. Uhm. Yeah, hang on, I need to workshop this one."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "deepdish_seafood_slice"
	filling_color = "#b32b13"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/margheritaslice
	name = "margherita slice"
	desc = "A slice of the classic pizza."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pizzamargheritaslice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/meatpizzaslice
	name = "meatpizza slice"
	desc = "A slice of a meaty pizza."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "meatpizzaslice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/mushroompizzaslice
	name = "mushroompizza slice"
	desc = "Maybe it is the last slice of pizza in your life."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "mushroompizzaslice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/pepperonipizzaslice
	name = "pepperoni pizza slice"
	desc = "A slice of pepperoni pizza."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pepperonipizzaslice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/pineappleslice
	name = "ham & pineapple pizza slice"
	desc = "A slice of contraband."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pineapple_pizza_slice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
/obj/item/reagent_containers/food/snacks/pizzacrunchslice
	name = "pizza crunch"
	desc = "A little piece of a heart attack. It's toppings are a mystery, hidden under batter"
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pizzacrunchslice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/coating/batter = 2, /datum/reagent/nutriment/triglyceride/oil = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("pizza crust" = 5))
	coating = /datum/reagent/nutriment/coating/batter
/obj/item/reagent_containers/food/snacks/sliceable/pizza/chocolate_pizza
	name = "chocolate pizza"
	desc = "Chocolate, nougat, candy... Absolutely zero cheese... This isn't even pizza, it's just a very flat chocolate pie that looks like a birthday party exploded over it. This will make your inner 8 year old very very happy, and your inner 40 year old very very nauseous."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "chocolate_pizza"
	slice_path = /obj/item/reagent_containers/food/snacks/chocolate_pizza_slice
	slices_num = 6
	center_of_mass = "x=16;y=11"
	filling_color = "#5f2e12"
	food_reagents = list(/datum/reagent/nutriment = 30, /datum/reagent/sugar = 12)
	food_reagent_data = list(/datum/reagent/nutriment = list("sugarpocalypse" = 10))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/sliceable/pizza/crunch
	name = "pizza crunch"
	desc = "This was once a normal pizza, but it has been coated in batter and deep-fried. Whatever toppings it once had are a mystery, but they're still under there, somewhere..."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pizzacrunch"
	slice_path = /obj/item/reagent_containers/food/snacks/pizzacrunchslice
	slices_num = 6
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 25, /datum/reagent/nutriment/coating/batter = 6, /datum/reagent/nutriment/triglyceride/oil = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("pizza crust" = 15))
	bitesize = 2

/obj/item/reagent_containers/food/snacks/sliceable/pizza/crunch/Initialize()
	. = ..()
	coating = /datum/reagent/nutriment/coating/batter
/obj/item/reagent_containers/food/snacks/sliceable/pizza/deepdish/margherita
	name = "deep dish margherita pizza"
	desc = "Just as New York and Chicago took the concept of pizza from Italy, claimed it as part of their own identity, forever warring about which is better - deep dish or thin crust, so did Biesel, taking the concept of Deep Dish pizza from Chicago and then arguing with the rest of the universe about it."
	icon_state = "deepdish_margherita"
	slice_path = /obj/item/reagent_containers/food/snacks/deepdish/margheritaslice
	filling_color = "#b32b13"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 36, /datum/reagent/nutriment/protein/cheese = 6, /datum/reagent/drink/juice/tomato = 9)
	food_reagent_data = list(/datum/reagent/nutriment = list("soft dough" = 10, "tomato" = 10, "gooey cheese" = 10))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/sliceable/pizza/deepdish/mushroom
	name = "deep dish mushroom pizza"
	desc = "Oh boy, it's like a big cake with mushrooms on it! Yummy...?"
	icon_state = "deepdish_mushroom"
	slice_path = /obj/item/reagent_containers/food/snacks/deepdish/mushroom_slice
	filling_color = "#ebd780"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 36, /datum/reagent/nutriment/protein/cheese = 6, /datum/reagent/drink/juice/tomato = 9)
	food_reagent_data = list(/datum/reagent/nutriment = list("soft dough" = 10, "mushrooms" = 10, "tomato" = 10, "gooey cheese" = 10))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/sliceable/pizza/deepdish/pepperoni
	name = "deep dish pepperoni pizza"
	desc = "Wow! Who knew this much cholesterol in one place is legal to sell?"
	icon_state = "deepdish_pepperoni"
	slice_path = /obj/item/reagent_containers/food/snacks/deepdish/pepperoni_slice
	filling_color = "#b32b13"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 30, /datum/reagent/nutriment/protein= 6, /datum/reagent/nutriment/protein/cheese = 6, /datum/reagent/drink/juice/tomato = 9)
	food_reagent_data = list(/datum/reagent/nutriment = list("soft dough" = 10, "tomato" = 10, "gooey cheese" = 10), /datum/reagent/nutriment/protein = list("spicy sausage" = 10))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/sliceable/pizza/deepdish/seafood
	name = "deep dish seafood pizza"
	desc = "A deep dish pizza in the style of Craterview. A mixture of shrimp and onions befitting of only the finest touristy marinas."
	icon_state = "deepdish_seafood"
	slice_path = /obj/item/reagent_containers/food/snacks/deepdish/seafood_slice
	filling_color = "#b32b13"
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 30, /datum/reagent/nutriment/protein/cheese = 6, /datum/reagent/nutriment/protein/seafood = 6, /datum/reagent/drink/juice/tomato = 9)
	food_reagent_data = list(/datum/reagent/nutriment = list("soft cheesy dough" = 10, "tomato" = 10, "onions" = 8), /datum/reagent/nutriment/protein/seafood = list("shrimp" = 10))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/sliceable/pizza/pepperoni
	name = "pepperoni pizza"
	desc = "Who doesn't love a good pepperoni pizza after a hard day in the Chainlink?"
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pepperonipizza"
	slice_path = /obj/item/reagent_containers/food/snacks/pepperonipizzaslice
	slices_num = 6
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 10, /datum/reagent/nutriment/protein = 44, /datum/reagent/nutriment/protein/cheese = 10, /datum/reagent/drink/juice/tomato = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("pizza crust" = 10, "tomato" = 10, "pepperoni" = 15))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/sliceable/pizza/pineapple
	name = "ham & pineapple pizza"
	desc = "One of the most debated pizzas in existence."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "pineapple_pizza"
	slice_path = /obj/item/reagent_containers/food/snacks/pineappleslice
	slices_num = 6
	center_of_mass = "x=16;y=11"
	food_reagents = list(/datum/reagent/nutriment = 30, /datum/reagent/nutriment/protein = 4, /datum/reagent/nutriment/protein/cheese = 5, /datum/reagent/drink/juice/tomato = 6)
	food_reagent_data = list(/datum/reagent/nutriment = list("pizza crust" = 10, "tomato" = 10, "ham" = 10))
	bitesize = 2
	filling_color = "#BD8939"
/obj/item/reagent_containers/food/snacks/vegetablepizzaslice
	name = "vegetable pizza slice"
	desc = "A slice of the most green pizza of all pizzas not containing green ingredients."
	icon = 'icons/obj/cooking/food/pizza.dmi'
	icon_state = "vegetablepizzaslice"
	filling_color = "#BAA14C"
	bitesize = 2
	center_of_mass = "x=18;y=13"
