/obj/structure/chair/sofa
	name = "old ratty sofa"
	icon = 'icons/obj/sofa.dmi'
	icon_state = "sofamiddle"
	base_icon = "sofamiddle"
	material_alteration = MATERIAL_ALTERATION_COLOR
	buildstackamount = 1
	item_chair = null

/obj/structure/chair/sofa/left
	icon_state = "sofaend_left"
	base_icon = "sofaend_left"

/obj/structure/chair/sofa/right
	icon_state = "sofaend_right"
	base_icon = "sofaend_right"

/obj/structure/chair/sofa/corner
	icon_state = "sofacorner"
	base_icon = "sofacorner"

// Original icon ported from Eris(?) and updated to work here.
/obj/structure/chair/sofa/corp
	name = "sofa"
	desc = "Soft and cushy."
	icon_state = "corp_sofamiddle"
	base_icon = "corp_sofamiddle"
	material_alteration = MATERIAL_ALTERATION_NONE

/obj/structure/chair/sofa/corp/left
	icon_state = "corp_sofaend_left"
	base_icon = "corp_sofaend_left"

/obj/structure/chair/sofa/corp/right
	icon_state = "corp_sofaend_right"
	base_icon = "corp_sofaend_right"

/obj/structure/chair/sofa/corp/corner
	icon_state = "corp_sofacorner"
	base_icon = "corp_sofacorner"

/obj/structure/chair/sofa/bench
	name = "bench"
	desc = "Perfectly designed to be comfortable to sit on, and hellish to sleep on."
	icon_state = "bench_middle"
	base_icon = "bench_middle"
	frame_icon_state = "bench_middle_base"
	material_alteration = MATERIAL_ALTERATION_NONE
	padding_color = rgb(255,255,255)

/obj/structure/chair/sofa/bench/orange
	padding_color = "#af7d28"

/obj/structure/chair/sofa/bench/left
	icon_state = "bench_left"
	padding_color = rgb(255,255,255)
	base_icon = "bench_left"
	frame_icon_state = "bench_left_base"

/obj/structure/chair/sofa/bench/left/orange
	padding_color = "#af7d28"

/obj/structure/chair/sofa/bench/right
	icon_state = "bench_right"
	padding_color = rgb(255,255,255)
	base_icon = "bench_right"
	frame_icon_state = "bench_right_base"

/obj/structure/chair/sofa/bench/right/orange
	padding_color = "#af7d28"

/obj/structure/chair/sofa/bench/corner
	icon_state = "bench_corner"
	padding_color = rgb(255,255,255)
	base_icon = "bench_corner"
	frame_icon_state = "bench_corner_base"

/obj/structure/chair/sofa/bench/corner/orange
	padding_color = "#af7d28"

/obj/structure/chair/pew
	name = "wooden pew"
	desc = "Kneel here and pray."
	icon = 'icons/obj/sofa.dmi'
	icon_state = "pewmiddle"
	base_icon = "pewmiddle"
	material_alteration = MATERIAL_ALTERATION_NONE
	health_max = 70
	buildstacktype = /obj/item/stack/material/wood
	buildstackamount = 3
	buckle_movable = FALSE
	obj_flags = 0
	item_chair = null
	var/pew_material = MATERIAL_WOOD

/obj/structure/chair/pew/New(newloc)
	..(newloc, pew_material)

/obj/structure/chair/pew/left
	name = "left wooden pew end"
	icon_state = "pewend_left"
	base_icon = "pewend_left"

/obj/structure/chair/pew/right
	name = "right wooden pew end"
	icon_state = "pewend_right"
	base_icon = "pewend_right"

/obj/structure/chair/pew/mahogany
	pew_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany

/obj/structure/chair/pew/left/mahogany
	pew_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany

/obj/structure/chair/pew/right/mahogany
	pew_material = MATERIAL_MAHOGANY
	buildstacktype = /obj/item/stack/material/wood/mahogany
