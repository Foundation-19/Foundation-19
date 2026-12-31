/obj/structure/statue //yeah i made an entire file for this, trolled!
	name = "statue"
	desc = "An incredibly lifelike marble carving."
	icon = 'icons/obj/statue.dmi'
	icon_state = "human_male"
	density = TRUE
	anchored = TRUE
	var/impressiveness = 10

/obj/structure/statue/Initialize()
	. = ..()
	AddElement(/datum/element/beauty, impressiveness)

//Material and decorative statue variants

/obj/structure/statue/uranium
	name = "uranium statue"
	desc = "A sickening green statue made from uranium."
	icon_state = "nuke"
	impressiveness = 25

/obj/structure/statue/uranium/nuke
	name = "statue of a nuclear fission explosive"
	desc = "This is a grand statue of a Nuclear Explosive. It has a sickening green colour."
	icon_state = "nuke"

/obj/structure/statue/uranium/eng
	name = "statue of an engineer"
	desc = "This statue has a sickening green colour."
	icon_state = "eng"

/obj/structure/statue/plasma
	name = "plasma statue"
	desc = "This statue is suitably made from plasma."
	icon_state = "sci"
	impressiveness = 20

/obj/structure/statue/plasma/scientist
	name = "statue of a scientist"
	icon_state = "sci"

/obj/structure/statue/plasma/xeno
	name = "statue of a xenomorph"
	icon_state = "xeno"

/obj/structure/statue/gold
	name = "gold statue"
	desc = "This is a highly valuable statue made from gold."
	icon_state = "hos"
	impressiveness = 25

/obj/structure/statue/gold/hos
	name = "statue of the security marshal"
	icon_state = "hos"

/obj/structure/statue/gold/hop
	name = "statue of the head of personnel"
	icon_state = "hop"

/obj/structure/statue/gold/cmo
	name = "statue of the medical director"
	icon_state = "cmo"

/obj/structure/statue/gold/ce
	name = "statue of the chief engineer"
	icon_state = "ce"

/obj/structure/statue/gold/rd
	name = "statue of the research director"
	icon_state = "rd"

/obj/structure/statue/silver
	name = "silver statue"
	desc = "This is a valuable statue made from silver."
	icon_state = "md"
	impressiveness = 25

/obj/structure/statue/silver/md
	name = "statue of a medical officer"
	icon_state = "md"

/obj/structure/statue/silver/janitor
	name = "statue of a janitor"
	icon_state = "jani"

/obj/structure/statue/silver/sec
	name = "statue of a security officer"
	icon_state = "sec"

/obj/structure/statue/silver/secborg
	name = "statue of a security cyborg"
	icon_state = "secborg"

/obj/structure/statue/silver/medborg
	name = "statue of a medical cyborg"
	icon_state = "medborg"

/obj/structure/statue/diamond
	name = "diamond statue"
	desc = "This is a very expensive diamond statue."
	icon_state = "cap"
	impressiveness = 50

/obj/structure/statue/diamond/captain
	name = "statue of THE captain"
	icon_state = "cap"

/obj/structure/statue/diamond/ai1
	name = "statue of the AI hologram"
	icon_state = "ai1"

/obj/structure/statue/diamond/ai2
	name = "statue of the AI core"
	icon_state = "ai2"

/obj/structure/statue/bananium
	name = "bananium statue"
	desc = "A bananium statue with a small engraving: 'HOOOOOOONK'."
	icon_state = "clown"
	impressiveness = 50

/obj/structure/statue/bananium/clown
	name = "statue of a clown"
	icon_state = "clown"

/obj/structure/statue/sandstone
	name = "sandstone statue"
	desc = "A cheap statue carved from sandstone."
	icon_state = "assist"
	impressiveness = 15

/obj/structure/statue/sandstone/assistant
	name = "statue of an assistant"
	desc = "A cheap statue of sandstone for a greyshirt."
	icon_state = "assist"

/obj/structure/statue/sandstone/venus
	name = "statue of a pure maiden"
	desc = "An ancient marble statue. The subject is depicted with a floor-length braid and is wielding a toolbox. By Jove, it's easily the most gorgeous depiction of a woman you've ever seen. The artist must truly be a master of his craft. Shame about the broken arm, though."
	icon = 'icons/obj/statuelarge.dmi'
	icon_state = "venus"

/obj/structure/statue/snow
	name = "snow statue"
	desc = "A statue sculpted from packed snow."
	icon_state = "snowman"
	impressiveness = 15

/obj/structure/statue/snow/snowman
	name = "snowman"
	desc = "Several lumps of snow put together to form a snowman."
	icon_state = "snowman"

/obj/structure/statue/snow/snowlegion
	name = "snowlegion"
	desc = "Looks like that weird kid with the tiger plushie has been round here again."
	icon_state = "snowlegion"

/obj/structure/statue/bronze
	name = "bronze statue"
	desc = "A statue cast in bronze."
	icon_state = "marx"
	impressiveness = 20

/obj/structure/statue/bronze/marx
	name = "\improper Karl Marx bust"
	desc = "A bust depicting a certain 19th century economist. You get the feeling a specter is haunting the station."
	icon_state = "marx"

/obj/structure/statue/elder_atmosian
	name = "Elder Atmosian"
	desc = "A statue of an Elder Atmosian, capable of bending the laws of thermodynamics to their will."
	icon_state = "eng"
	impressiveness = 100
