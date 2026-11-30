// Ported from Aurora.3: code\modules\reagents\reagent_containers\food\snacks\breads.dm

/obj/item/reagent_containers/food/snacks/angry_bread
	name = "angry bread"
	desc = "Slices of flatbread with strips of grilled or ground xenomeat lying on top of thinly sliced grilled carrots, topped with walnuts, spices and/or grated cheddar. This recipe was created by a miner from New Gibson who runs a food blog."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "angrybread"
	bitesize = 5
	trash = /obj/item/trash/plate
	filling_color = "#1d5a25"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 9)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 10, "carrot" = 6), /datum/reagent/nutriment/protein = list("nutty umami meat" = 10,  "cheese" = 5))

//================================
// Toasts and Toasted Sandwiches
//================================
/obj/item/reagent_containers/food/snacks/bagel
	name = "bagel"
	desc = "Goes great with cream cheese and smoked salmon."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "bagel"
	filling_color = "#F1B45E"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasty dough" = 2))
	bitesize = 1
/obj/item/reagent_containers/food/snacks/bagel/cream_cheese
	name = "cream cheese bagel"
	desc = "Oy Gevalt, you put a little bit of shmear and call this a bagel? Where's the smoked salmon? No, it's fine, it's fine, I'll eat it like this..."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "creamcheese_bagel"
	filling_color = "#e9e8e6"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasty dough" = 2))
	bitesize = 1
/obj/item/reagent_containers/food/snacks/bagel/smoked_salmon
	name = "smoked salmon bagel"
	desc = "What, you call this fakakta thing a smoked salmon bagel? What, is there a shortage? Be a mensch and put some more on there, will ya?"
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "salmon_bagel"
	filling_color = "#d16246"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasty dough" = 2))
	bitesize = 1
/obj/item/reagent_containers/food/snacks/slice/bananabread
	name = "banana-nut bread slice"
	desc = "A slice of delicious banana bread."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "bananabreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#EDE5AD"
	bitesize = 2
	center_of_mass = "x=16;y=8"
/obj/item/reagent_containers/food/snacks/blt
	name = "BLT"
	desc = "Bacon, lettuce, tomatoes. The perfect lunch."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "blt"
	filling_color = "#D63C3C"
	center_of_mass = "x=16;y=16"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/protein = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("bread" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/cheese_cracker
	name = "supreme cheese toast"
	desc = "A piece of toast lathered with butter, cheese, spices, and herbs."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "cheese_cracker"
	item_state = "toast"
	slot_flags = SLOT_MASK
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("cheese toast" = 8))
	filling_color = "#FFF97D"
/obj/item/reagent_containers/food/snacks/crab_leg_grilled_cheese_sandwich
	name = "crab leg grilled cheese sandwich"
	desc = "The fancier cousin of your boring, run-of-the-mill grilled cheese sandwich, adding a buttery crab leg to the mix for a unique upgrade."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "crableggrilledcheese"
	trash = /obj/item/trash/plate
	filling_color = "#d99b29"
	food_reagents = list(/datum/reagent/nutriment/protein = 2)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("crab meat" = 5, "cheese" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/cream_cheese_toast
	name = "cream cheese toast"
	desc = "Part of this complete breakfast."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "creamcheesetoast"
	item_state = "toast"
	slot_flags = SLOT_MASK
	trash = /obj/item/trash/plate
	filling_color = "#ffffff"
	center_of_mass = "x=16;y=8"
	food_reagents = list(/datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/slice/creamcheesebread
	name = "cream cheese bread slice"
	desc = "A slice of yum!"
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "creamcheesebreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#FFF896"
	bitesize = 2
	center_of_mass = "x=16;y=13"
/obj/item/reagent_containers/food/snacks/croissant
	name = "croissant"
	desc = "True french cuisine."
	filling_color = "#E3D796"
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "croissant"

	food_reagents = list(/datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("french bread" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/egginthebasket
	name = "egg in the basket"
	desc = "Egg in the basket, also known as <i>egg in a hole</i>, or <i>bullseye egg</i>, or <i>egg in a nest</i>, or <i>framed egg</i>, or..."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "egginthebasket"
	item_state = "toast"
	slot_flags = SLOT_MASK
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/fairy_bread
	name = "fairy bread"
	desc = "A piece of bread covered in sprinkles. Absolutely delicious!"
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "fairy_bread"
	item_state = "toast"
	slot_flags = SLOT_MASK
	filling_color = "#FEFECC"
	food_reagents = list(/datum/reagent/nutriment = 3)
	bitesize = 1
/obj/item/reagent_containers/food/snacks/french_toast
	name = "french toast"
	desc = "Two slices of bread pan-fried in a mixture of egg yolk, honey and milk. Serve with a side of fruit or bacon, depending on if you want to maintain the illusion that this could somehow be considered a nutritious breakfast, or just double down on how much it absolutely isn't."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "frenchtoast"
	filling_color = "#e7b160"
	center_of_mass = "x=15;y=12"
	food_reagents = list(/datum/reagent/nutriment = 6, /datum/reagent/nutriment/protein/egg = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("milky bread" = 5, "honey" = 5))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/garlicbread
	name = "garlic bread"
	desc = "Delicious garlic bread, but you probably shouldn't eat it for every meal."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "garlicbread"
	item_state = "toast"
	slot_flags = SLOT_MASK
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/garlicsauce = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 2, "flavorful butter" = 3))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/grilled_mac_and_cheese
	name = "grilled mac and cheese sandwich"
	desc = "You know what would make these carbs better? MORE CARBS! Gooey macaroni and cheese between two careful slices of crunchy, toasted bread. This was either invented by a hipster, a broke college student, or both."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "maccheesesandwich"
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	food_reagents = list(/datum/reagent/nutriment/protein = 1)
	food_reagent_data = list(/datum/reagent/nutriment/protein = list("cheese" = 5))
	bitesize = 3
/obj/item/reagent_containers/food/snacks/grilled_triple_cheese_crunch_sandwich
	name = "grilled triple cheese crunch sandwich"
	desc = "Who needs a four cheese medley when you have the classy and playful variety of cheddar, nakarka, and uh... whatever that glowy orange crud they put in cheesie honkers is, all in one sandwich?"
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "triplecheesecrunch"
	trash = /obj/item/trash/plate
	filling_color = "#b9d929"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 5)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 2, "tangy cheese" = 3), /datum/reagent/nutriment/protein = list("sharp cheese" = 3, "crunchy cheese" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/honeybun
	name = "honey bun"
	desc = "A sticky pastry bun glazed with honey."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "honeybun"
	food_reagents = list(/datum/reagent/nutriment = 3, /datum/reagent/nutriment/honey = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("pastry" = 1))
	bitesize = 3
	filling_color = "#A66829"
/obj/item/reagent_containers/food/snacks/honeytoast
	name = "piece of honeyed toast"
	desc = "For those who like their breakfast sweet."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "honeytoast"
	item_state = "toast"
	slot_flags = SLOT_MASK
	trash = /obj/item/trash/plate
	filling_color = "#EDE5AD"
	center_of_mass = "x=16;y=9"
	food_reagents = list(/datum/reagent/nutriment = 1, /datum/reagent/nutriment/honey = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("bread" = 3))
	bitesize = 4
/obj/item/reagent_containers/food/snacks/slice/meatbread
	name = "meatbread slice"
	desc = "A slice of delicious meatbread."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "meatbreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#FF7575"
	bitesize = 2
	center_of_mass = "x=16;y=13"
/obj/item/reagent_containers/food/snacks/ntella_bread
	name = "NTella bread slice"
	desc = "A slice of bread covered with delicious chocolate-hazelnut spread."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "chocobread"
	item_state = "toast"
	slot_flags = SLOT_MASK
	filling_color = "#4b270f"
	center_of_mass = "x=16;y=8"
	food_reagents = list(/datum/reagent/nutriment = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("bread" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pbjsandwich
	name = "pbj sandwich"
	desc = "A staple classic lunch of gooey jelly and peanut butter."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "pbjsandwich"
	trash = /obj/item/trash/plate
	filling_color = "#BB6A54"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("bread" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pbtoast
	name = "peanut butter toast"
	desc = "A slice of bread covered with appetizing peanut butter."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "pbtoast"
	item_state = "toast"
	slot_flags = SLOT_MASK
	trash = /obj/item/trash/plate
	filling_color = "#B572AB"
	center_of_mass = "x=16;y=8"
	food_reagents = list(/datum/reagent/nutriment = 1)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 2))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pita
	name = "pita"
	desc = "A plain, fluffy, pocket-shaped flatbread to put things in or dip into various dishes and dips."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "pita"
	item_state = "pita"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("bread" = 3))
	filling_color = "#d8af79"
/obj/item/reagent_containers/food/snacks/pita/chocolate
	name = "chocolate pita"
	desc = "Fluffy dough filled with a creamy chocolate spread, what's not to love? This is the sort of meal kids of Middle Eastern or Elyran heritage might occasionaly take to school with them."
	icon_state = "chocolatepita"
	filling_color = "#311909"
	food_reagents = list(/datum/reagent/nutriment = 4, /datum/reagent/nutriment/choconutspread = 4)
	food_reagent_data = list(/datum/reagent/nutriment = list("chocolate" = 8, "pita bread" = 5, "childhood" = 3))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pita/falafel
	name = "falafel"
	desc = "Falafel balls in a fluffy pita with some hummus, chips, and/or salad - popular, beloved, cheap street food. Originates in the middle east, also common in Elyra."
	icon_state = "falafel"
	filling_color = "#443011"
	food_reagents = list(/datum/reagent/nutriment = 10)
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("fried chickpeas" = 3, "hummus" = 2, "pita bread" = 2))
/obj/item/reagent_containers/food/snacks/pita/hummus
	name = "hummus pita"
	desc = "Pita bread stuffed to the brim with Hummus. Just as it should be."
	icon_state = "pita_hummus"
	filling_color = "#ffe4c1"
/obj/item/reagent_containers/food/snacks/pita/omelette
	name = "omelette pita"
	desc = "An omelette sitting comfortably in a fluffy pocket of pita bread."
	icon_state = "omelettepita"
	filling_color = "#dbb302"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("pita bread" = 5), /datum/reagent/nutriment/protein = list("omelette" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pita/peanut_butter
	name = "peanut butter pita"
	desc = "It's basically a simple peanut butter sandwich, but in the form of a fluffy dough pocket."
	icon_state = "pbpita"
	filling_color = "#a06935"
	food_reagents = list(/datum/reagent/nutriment = 8)
	food_reagent_data = list(/datum/reagent/nutriment = list("peanut butter" = 5, "pita bread" = 4))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pita/sabich
	name = "sabich"
	desc = "The 'c' is silent. This Israeli dish is fried eggplants and egg in a Pita, with Hummus, Tahini, Salad, or other sides."
	icon_state = "sabich"
	food_reagents = list(/datum/reagent/nutriment = 10)
	bitesize = 2
	food_reagent_data = list(/datum/reagent/nutriment = list("eggplant" = 5, "eggs" = 4, "pita bread" = 2))
/obj/item/reagent_containers/food/snacks/pita/schnitzel
	name = "schnitzel pita"
	desc = "Elyran style schnitzels in a pita bread pocket, served with some Hummus or Tahini. Optionally with some fries, salad, or sauces."
	icon_state = "schnitzelpita"
	filling_color = "#cf7105"
	bitesize = 2
/obj/item/reagent_containers/food/snacks/pita/tuna
	name = "tuna salad pita"
	desc = "It's kind of like a tuna sandwich except... Not."
	icon_state = "tunapita"
	filling_color = "#e7dac9"
	food_reagents = list(/datum/reagent/nutriment = 5, /datum/reagent/nutriment/protein/seafood = 3)
	food_reagent_data = list(/datum/reagent/nutriment = list("mayonnaise" = 3,"pita bread" = 2), /datum/reagent/nutriment/protein/seafood = list("tuna" = 5))
	bitesize = 2
/obj/item/reagent_containers/food/snacks/reubensandwich
	name = "reuben sandwich"
	desc = "A toasted sandwich packed with savory, meat and sour goodness!"
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "reubensandwich"
	filling_color = "#BF8E60"
	food_reagents = list(/datum/reagent/nutriment = 8, /datum/reagent/nutriment/protein = 4, /datum/reagent/nutriment/ketchup = 2, /datum/reagent/nutriment/mayonnaise = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("a savory blend of sweet and salty ingredients" = 6, "toasted bread" = 2))
	bitesize = 3
	trash = /obj/item/trash/plate
/obj/item/reagent_containers/food/snacks/toast
	name = "toasted bread"
	desc = "Plain, but consistent and reliable toast."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "toast"
	item_state = "toast"
	slot_flags = SLOT_MASK
	trash = /obj/item/trash/plate
	filling_color = "#D9BE29"
	food_reagents = list(/datum/reagent/nutriment = 2)
	food_reagent_data = list(/datum/reagent/nutriment = list("toasted bread" = 2))
	bitesize = 1
/obj/item/reagent_containers/food/snacks/slice/tofubread
	name = "tofubread slice"
	desc = "A slice of delicious tofubread."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "tofubreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#F7FFE0"
	bitesize = 2
	center_of_mass = "x=16;y=13"
/obj/item/reagent_containers/food/snacks/slice/xenomeatbread
	name = "xenomeatbread slice"
	desc = "A slice of delicious meatbread. Extra Heretical."
	icon = 'icons/obj/cooking/food/bread.dmi'
	icon_state = "xenobreadslice"
	trash = /obj/item/trash/plate
	filling_color = "#8AFF75"
	bitesize = 2
	center_of_mass = "x=16;y=13"
