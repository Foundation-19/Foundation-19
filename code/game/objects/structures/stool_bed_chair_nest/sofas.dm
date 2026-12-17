/obj/structure/chair/sofa
	name = "old ratty sofa"
	icon_state = "sofamiddle"
	icon = 'icons/obj/sofa.dmi'
	buildstackamount = 1
	item_chair = null

/obj/structure/chair/sofa/left
	icon_state = "sofaend_left"

/obj/structure/chair/sofa/right
	icon_state = "sofaend_right"

/obj/structure/chair/sofa/corner
	icon_state = "sofacorner"

// Original icon ported from Eris(?) and updated to work here.
/obj/structure/chair/sofa/corp
	name = "sofa"
	desc = "Soft and cushy."
	icon_state = "corp_sofamiddle"

/obj/structure/chair/sofa/corp/left
	icon_state = "corp_sofaend_left"

/obj/structure/chair/sofa/corp/right
	icon_state = "corp_sofaend_right"

/obj/structure/chair/sofa/corp/corner
	icon_state = "corp_sofacorner"

// Ported from Skyrat
/obj/structure/chair/sofa/bench
	name = "bench"
	desc = "Perfectly designed to be comfortable to sit on, and hellish to sleep on."
	icon_state = "bench_middle"
	padding_color = rgb(255,255,255)

/obj/structure/chair/sofa/bench/orange
	padding_color = "#af7d28"

/obj/structure/chair/sofa/bench/left
	icon_state = "bench_left"
	padding_color = rgb(255,255,255)

/obj/structure/chair/sofa/bench/left/orange
	padding_color = "#af7d28"

/obj/structure/chair/sofa/bench/right
	icon_state = "bench_right"
	padding_color = rgb(255,255,255)

/obj/structure/chair/sofa/bench/right/orange
	padding_color = "#af7d28"

/obj/structure/chair/sofa/bench/corner
	icon_state = "bench_corner"
	padding_color = rgb(255,255,255)

/obj/structure/chair/sofa/bench/corner/orange
	padding_color = "#af7d28"

/obj/structure/chair/pew
	name = "wooden pew"
	desc = "Kneel here and pray."
	icon = 'icons/obj/sofa.dmi'
	icon_state = "pewmiddle"
	health_max = 70
	buildstacktype = /obj/item/stack/material/wood
	buildstackamount = 3
	buckle_movable = FALSE
	obj_flags = 0
	item_chair = null

/obj/structure/chair/pew/left
	name = "left wooden pew end"
	icon_state = "pewend_left"

/obj/structure/chair/pew/right
	name = "right wooden pew end"
	icon_state = "pewend_right"
