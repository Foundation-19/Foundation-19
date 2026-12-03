/datum/codex_entry/tray
	associated_paths = list(/obj/item/tray, /obj/item/tray/robotray, /obj/item/tray/baking)
	entry_text = "A storage item for food; foodstuffs on the tray take up half as much space as they normally would, letting you carry ingredients or food easily.\
	<br><br>Switch to Grab intent to scoop up items by hitting them, or add them to the tray directly. Hit a table with Grab intent active to unload the tray's contents onto it. \
	You can also activate the tray in-hand to dump its contents onto whatever's beneath you.\
	<br><br>Non-Grab intents can be used to put the tray down onto surfaces without dumping it out, or Harm intent can be used to hit people with the tray itself. \
	If you're a cyborg, robot, or other non-human, Help intent replaces Grab intent for interactions that use it."

/datum/codex_entry/stove
	associated_paths = list(/obj/machinery/appliance/cooker/stove)
	entry_text = "The stove is the primary cooking tool you have at your disposal. It has four burners, each holding a skillet, saucepan, or pot. \
	<br><br>Cooking is done with containers: click the stove with an empty hand to pick a burner's contents, or place a skillet/pot/saucepan directly. \
	Then drop ingredients in, control-click the stove to set the temperature, and wait for it to ping. Recipes check the contents of each container \
	and extra ingredients are simply left over; if a recipe fails entirely the food burns into a blackened mess, so don't wander off. \
	<br><br>Simple dishes: egg + salt and pepper in a skillet makes fried eggs (or two plain eggs); an egg boiled in a pot with water makes boiled eggs; \
	meat + salt and pepper in a skillet makes a steak; spaghetti boiled in a pot of water makes boiled spaghetti. The codex lists every recipe that works on the stove."

/datum/codex_entry/microwave
	associated_paths = list(/obj/machinery/appliance/cooker/microwave)
	entry_text = "Microwaves are used to cook simple food in bulk. Everything goes onto the microwave plate: click the machine with an ingredient to \
	slide it on, choose a cook time by control-clicking (30 to 180 seconds), and it pings when done. \
	<br><br>Cooking a wrong recipe or letting something burn splatters muck everywhere and may break the machine; a rag or some space cleaner gets it \
	working again, and a screwdriver and wrench fix a properly broken one. \
	<br><br>Some ingredients convert directly when microwaved: dough becomes a bun, raw cutlets become cooked cutlets, an egg becomes a fried egg. \
	If your cooking skill is at least Trained, examining such a food tells you what it turns into."

/datum/codex_entry/cooker
	associated_paths = list(/obj/machinery/appliance/cooker)
	entry_text = "Cookers are the freeform cooking machines: a grill, a deep fryer, an oven, a candy machine, and a cereal maker. \
	Insert ingredients, control-click to set the temperature (or cook time for the microwave), and wait. Leave food in too long and it burns. \
	<br><br>Each machine shines differently: the grill slow-cooks meat on its grate; the deep fryer fries anything (keep it topped up with oil - \
	scoop some out with a glass to check); the oven holds five oven dishes at once and can combine a whole dish's worth of ingredients into \
	pizzas, bread, pies, cakes, donuts and more when you set an output via its Choose Output verb; the candy machine and cereal maker \
	transform anything you give them into candy or breakfast cereal."

/datum/codex_entry/cooking_container
	associated_paths = list(/obj/item/reagent_containers/cooking_container)
	entry_text = "Cooking containers hold ingredients for the kitchen machines. Skillets, saucepans and pots go on the stove; oven dishes go in the oven; \
	fryer baskets go in the deep fryer; a grill grate goes on the grill; a microwave plate goes in the microwave; a mixing bowl or chopping board \
	lets you prepare no-heat recipes by dragging the board onto yourself. \
	<br><br>Containers hold both items and reagents, so recipes can check everything at once. Alt-click a container to dump its solid items out."
