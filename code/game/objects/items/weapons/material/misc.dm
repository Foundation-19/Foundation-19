/obj/item/material/harpoon
	name = "harpoon"
	desc = "A short throwing spear with a deep barb, specifically designed to embed itself in its target."
	sharp = TRUE
	edge = TRUE
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "harpoon"
	item_state = "harpoon"
	max_force = 20
	force_multiplier = 0.3 // 18 with hardness 60 (steel)
	thrown_force_multiplier = 1.8
	attack_verb = list("jabbed","stabbed","ripped")
	does_spin = FALSE
	var/spent
	worth_multiplier = 15


/obj/item/material/harpoon/bomb
	name = "explosive harpoon"
	desc = "A short throwing spear with a deep barb and an explosive fitted in the head. Traditionally fired from some kind of cannon to harvest big game."
	icon = 'icons/obj/weapons/other.dmi'
	icon_state = "harpoon_bomb"

/obj/item/material/harpoon/bomb/has_embedded()
	if(spent)
		return
	audible_message(SPAN_WARNING("\The [src] emits a long, harsh tone!"))
	playsound(loc, 'sounds/weapons/bombwhine.ogg', 100, 0, -3)
	addtimer(CALLBACK(src, PROC_REF(harpoon_detonate)), 4 SECONDS) //for suspense

/obj/item/material/harpoon/bomb/proc/harpoon_detonate()
	audible_message(SPAN_DANGER("\The [src] detonates!")) //an actual sound will be handled by explosion()
	var/turf/T = get_turf(src)
	explosion(T, 0, 0, 2, 0, 1, UP|DOWN, 1)
	fragmentate(T, 4, 2)
	handle_afterbomb()

/obj/item/material/harpoon/bomb/proc/handle_afterbomb()
	spent = TRUE
	SetName("broken harpoon")
	desc = "A short spear with just a barb - if it once had a spearhead, it doesn't any more."
	icon_state = "harpoon_bomb_spent"
	force_multiplier = 0.1
	thrown_force_multiplier = 0.3
	sharp = FALSE
	edge = FALSE
	worth_multiplier = 6

/obj/item/material/hatchet
	name = "hatchet"
	desc = "A very sharp axe blade upon a short fibremetal handle. It has a long history of chopping things, but now it is used for chopping wood."
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "hatchet"
	max_force = 15
	force_multiplier = 0.2 // 12 with hardness 60 (steel)
	thrown_force_multiplier = 0.75 // 15 with weight 20 (steel)
	w_class = ITEM_SIZE_SMALL
	sharp = TRUE
	edge = TRUE
	origin_tech = list(TECH_MATERIAL = 2, TECH_COMBAT = 1)
	attack_verb = list("chopped", "torn", "cut")
	applies_material_colour = 0
	hitsound = SFX_CHOP

/obj/item/material/hatchet/unbreakable
	unbreakable = TRUE

/obj/item/material/hatchet/tacknife
	name = "tactical knife"
	desc = "You'd be killing loads of people if this was 'Medal of Honor'."
	icon = 'icons/obj/weapons.dmi'
	icon_state = "tacknife"
	item_state = "knife"
	attack_verb = list("stabbed", "chopped", "cut")
	applies_material_colour = 1

/obj/item/material/hatchet/machete
	name = "machete"
	desc = "A long, sturdy blade with a rugged handle. Leading the way to cursed treasures since before space travel."
	icon = 'icons/obj/weapons/melee_physical.dmi'
	item_state = "machete"
	w_class = ITEM_SIZE_NORMAL
	slot_flags = SLOT_BELT
	default_material = MATERIAL_TITANIUM
	base_parry_chance = 50
	attack_cooldown_modifier = 1
	max_force = 20
	force_multiplier = 0.2

/obj/item/material/hatchet/machete/unbreakable
	unbreakable = TRUE

/obj/item/material/hatchet/machete/steel
	name = "fabricated machete"
	desc = "A long, machine-stamped blade with a somewhat ungainly handle. Found in military surplus stores, malls, and horror movies since before interstellar travel."
	default_material = MATERIAL_STEEL
	base_parry_chance = 40
	matter = list(MATERIAL_STEEL = 15000, MATERIAL_PLASTIC = 2500)

/obj/item/material/hatchet/machete/Initialize()
	icon_state = "machete[pick("","_red","_blue", "_black", "_olive")]"
	. = ..()

/obj/item/material/hatchet/machete/deluxe
	name = "deluxe machete"
	desc = "A fine example of a machete, with a polished blade, wooden handle and a leather cord loop."

/obj/item/material/hatchet/machete/deluxe/Initialize()
	. = ..()
	icon_state = "machetedx"

/obj/item/material/minihoe // -- Numbers
	name = "mini hoe"
	desc = "It's used for removing weeds or scratching your back."
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "hoe"
	item_state = "hoe"
	max_force = 5
	force_multiplier = 0.25 // 5 with weight 20 (steel)
	thrown_force_multiplier = 0.25 // as above
	w_class = ITEM_SIZE_SMALL
	attack_verb = list("slashed", "sliced", "cut", "clawed")

/obj/item/material/minihoe/unbreakable
	unbreakable = TRUE

/obj/item/material/scythe
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "scythe0"
	name = "scythe"
	desc = "A sharp and curved blade on a long fibremetal handle, this tool makes it easy to reap what you sow."
	max_force = 15
	force_multiplier = 0.275 // 16 with hardness 60 (steel)
	thrown_force_multiplier = 0.25 // 5 with weight 20 (steel)
	sharp = TRUE
	edge = TRUE
	throw_speed = 1
	throw_range = 3
	w_class = ITEM_SIZE_HUGE
	slot_flags = SLOT_BACK
	origin_tech = list(TECH_MATERIAL = 2, TECH_COMBAT = 2)
	attack_verb = list("chopped", "sliced", "cut", "reaped")
	worth_multiplier = 20


/obj/item/material/cross
	name = "cross"
	desc = "It's a cross, commonly used as a holy symbol by Christians."
	icon = 'icons/obj/weapons/other.dmi'
	icon_state = "cross"
	max_force = 5
	force_multiplier = 0.1
	thrown_force_multiplier = 0.1
	w_class = ITEM_SIZE_SMALL
	attack_verb = list("attacked", "bashed")

/obj/item/material/cross/wood
	default_material = MATERIAL_WOOD

/obj/item/material/cross/silver
	default_material = MATERIAL_SILVER

/obj/item/material/cross/gold
	default_material = MATERIAL_GOLD



/**********************Fishing**************************/

GLOBAL_LIST_INIT(generic_fishing_rare_list, list(
	/mob/living/simple_animal/aquatic/fish/shark = 1,
	/mob/living/simple_animal/aquatic/fish/judge = 3
))

GLOBAL_LIST_INIT(generic_fishing_uncommon_list, list(
	/mob/living/simple_animal/aquatic/fish/grump = 6,
	/mob/living/simple_animal/aquatic/fish/carp = 8
))

GLOBAL_LIST_INIT(generic_fishing_common_list, list(
	/mob/living/simple_animal/aquatic/fish = 10,
	/mob/living/simple_animal/aquatic/fish/carp = 6,
	/mob/living/simple_animal/aquatic/fish/grump = 4
))

GLOBAL_LIST_INIT(generic_fishing_junk_list, list(
	/obj/item/bananapeel = 4,
	/obj/item/bikehorn/rubberducky = 2,
	/obj/item/trash/candy = 5,
	/obj/item/trash/chips = 5,
	/obj/item/trash/cheesie = 5,
	/obj/item/spacecash/bundle/c1 = 3
))

GLOBAL_LIST_INIT(generic_fishing_pool_list, list(
	/obj/item/bikehorn/rubberducky = 10,
	/obj/item/trash/candy = 20,
	/obj/item/trash/chips = 20,
	/obj/item/spacecash/bundle/c1 = 15,
	/obj/item/spacecash/bundle/c10 = 8,
	/obj/item/spacecash/bundle/c100 = 2
))

GLOBAL_LIST_INIT(generic_fishing_chance_list, list("rare" = 5, "uncommon" = 15, "common" = 30, "junk" = 30, "nothing" = 40))

/datum/fishing_water
	var/has_fish = TRUE
	var/list/rare_fish_list
	var/list/uncommon_fish_list
	var/list/common_fish_list
	var/list/junk_list
	var/list/fishing_loot
	var/fishing_cooldown = 30 SECONDS
	var/last_fished = 0
	var/fish_type
	var/min_fishing_time = 30
	var/max_fishing_time = 90
	var/being_fished = FALSE
	var/is_pool = FALSE

/datum/fishing_water/New(pool = FALSE)
	..()
	is_pool = pool
	if(is_pool)
		rare_fish_list = GLOB.generic_fishing_pool_list
		uncommon_fish_list = GLOB.generic_fishing_pool_list
		common_fish_list = GLOB.generic_fishing_pool_list
		junk_list = GLOB.generic_fishing_pool_list
	else
		rare_fish_list = GLOB.generic_fishing_rare_list
		uncommon_fish_list = GLOB.generic_fishing_uncommon_list
		common_fish_list = GLOB.generic_fishing_common_list
		junk_list = GLOB.generic_fishing_junk_list
	fishing_loot = GLOB.generic_fishing_chance_list

/datum/fishing_water/proc/pick_fish()
	if(!has_fish)
		fish_type = null
		return
	var/table = pickweight(fishing_loot)
	if(table == "rare" && length(rare_fish_list))
		fish_type = pickweight(rare_fish_list)
	else if(table == "uncommon" && length(uncommon_fish_list))
		fish_type = pickweight(uncommon_fish_list)
	else if(table == "common" && length(common_fish_list))
		fish_type = pickweight(common_fish_list)
	else if(table == "junk" && length(junk_list))
		fish_type = pickweight(junk_list)
	else
		fish_type = null

/datum/fishing_water/proc/cast(turf/water_turf, obj/item/material/fishing_rod/R, mob/user)
	if(!istype(R) || !user || !istype(water_turf))
		return FALSE
	if(!R.strung)
		to_chat(user, SPAN_NOTICE("It is hard to go fishing without any line!"))
		return TRUE
	if(R.cast)
		to_chat(user, SPAN_NOTICE("You can only cast one line at a time!"))
		return TRUE
	if(being_fished)
		to_chat(user, SPAN_NOTICE("Someone is already fishing here!"))
		return TRUE
	playsound(water_turf, 'sounds/effects/slosh.ogg', 5, 1, 5)
	to_chat(user, SPAN_NOTICE("You cast \the [R.name] into \the [water_turf]."))
	being_fished = TRUE
	R.cast = TRUE
	var/fishing_time = rand(min_fishing_time SECONDS, max_fishing_time SECONDS) * R.toolspeed
	if(do_after(user, fishing_time, user))
		playsound(water_turf, 'sounds/effects/slosh.ogg', 5, 1, 5)
		to_chat(user, SPAN_NOTICE("You feel a tug and begin pulling!"))
		if(!has_fish)
			fish_type = null
		else if(world.time >= last_fished + fishing_cooldown)
			pick_fish()
			last_fished = world.time
		else
			fish_type = null
			if(prob(3))
				has_fish = FALSE
		if(!fish_type)
			to_chat(user, SPAN_NOTICE("You caught... nothing. How sad."))
		else
			var/fished = new fish_type(get_turf(user))
			if(isliving(fished))
				R.consume_bait()
				var/mob/living/L = fished
				if(prob(rand(L.mob_size) + 10) && R.line_break)
					R.strung = FALSE
					R.update_icon()
					user.visible_message(SPAN_DANGER("\The [R]'s string snaps!"))
				if(prob(33))
					L.death()
			to_chat(user, SPAN_NOTICE("You fish out \the [fished] from the water with [R.name]!"))
	R.cast = FALSE
	being_fished = FALSE
	return TRUE

/datum/fishing_water/proc/ex_act(severity, turf/T)
	if(has_fish && prob(5 * severity))
		pick_fish()
		if(fish_type)
			var/fished = new fish_type(T)
			if(isliving(fished))
				var/mob/living/L = fished
				L.death()
	has_fish = FALSE

/obj/item/material/fishing_rod
	name = "crude fishing rod"
	desc = "A crude rod made for catching fish."
	icon = 'icons/obj/weapons.dmi'
	icon_state = "fishing_rod"
	item_state = "fishing_rod"
	force_multiplier = 0.25
	throwforce = 7
	sharp = TRUE
	attack_verb = list("whipped", "battered", "slapped", "fished", "hooked")
	hitsound = 'sounds/weapons/punchmiss.ogg'
	applies_material_colour = TRUE
	default_material = MATERIAL_WOOD
	attack_cooldown = 3 SECONDS
	var/strung = TRUE
	var/line_break = TRUE
	var/obj/item/reagent_containers/food/snacks/Bait
	var/bait_type = /obj/item/reagent_containers/food/snacks
	var/cast = FALSE
	var/toolspeed = 1

/obj/item/material/fishing_rod/built
	strung = FALSE

/obj/item/material/fishing_rod/examine(mob/user, distance)
	. = ..()
	if(Bait)
		to_chat(user, SPAN_NOTICE("It has \the [Bait] hanging on its hook."))
	return .

/obj/item/material/fishing_rod/CtrlClick(mob/user)
	if((src.loc == user || Adjacent(user)) && Bait)
		Bait.forceMove(get_turf(user))
		to_chat(user, SPAN_NOTICE("You remove the bait from \the [src]."))
		Bait = null
		update_bait()
		return TRUE
	return ..()

/obj/item/material/fishing_rod/Initialize()
	. = ..()
	update_icon()

/obj/item/material/fishing_rod/attackby(obj/item/I, mob/user, params)
	if(isWirecutter(I) && strung)
		strung = FALSE
		to_chat(user, SPAN_NOTICE("You cut \the [src]'s string!"))
		update_icon()
		return TRUE
	else if(istype(I, /obj/item/stack/cable_coil) && !strung)
		var/obj/item/stack/cable_coil/C = I
		if(C.amount < 5)
			to_chat(user, SPAN_WARNING("You do not have enough length in \the [C] to string this!"))
			return TRUE
		if(do_after(user, rand(10 SECONDS, 20 SECONDS)))
			C.use(5)
			strung = TRUE
			to_chat(user, SPAN_NOTICE("You string \the [src]!"))
			update_icon()
		return TRUE
	else if(istype(I, bait_type))
		if(Bait)
			Bait.forceMove(get_turf(user))
			to_chat(user, SPAN_NOTICE("You swap \the [Bait] with \the [I]."))
		Bait = I
		user.drop_from_inventory(Bait)
		Bait.forceMove(src)
		update_bait()
		return TRUE
	return ..()

/obj/item/material/fishing_rod/on_update_icon()
	..()
	if(strung)
		add_overlay("[icon_state]_string")

/obj/item/material/fishing_rod/proc/update_bait()
	if(istype(Bait, bait_type) && Bait.reagents)
		var/foodvolume = 0
		for(var/datum/reagent/re in Bait.reagents.reagent_list)
			foodvolume += re.volume
		toolspeed = initial(toolspeed) * min(0.75, (0.5 / max(0.5, (foodvolume / max(1, Bait.reagents.maximum_volume)))))
	else
		toolspeed = initial(toolspeed)

/obj/item/material/fishing_rod/proc/consume_bait()
	if(Bait)
		qdel(Bait)
		Bait = null
		update_bait()
		return TRUE
	return FALSE

/obj/item/material/fishing_rod/modern
	name = "fishing rod"
	desc = "A refined rod for catching fish."
	icon_state = "fishing_rod_modern"
	item_state = "fishing_rod"
	attack_cooldown = 2 SECONDS
	default_material = MATERIAL_TITANIUM
	toolspeed = 0.75

/obj/item/material/fishing_rod/modern/built
	strung = FALSE

/obj/item/material/fishing_rod/modern/cheap
	name = "cheap fishing rod"
	desc = "Mass produced, but somewhat reliable."
	default_material = MATERIAL_PLASTIC
	toolspeed = 0.9

/obj/item/material/fishing_net
	name = "fishing net"
	desc = "A crude fishing net."
	icon = 'icons/obj/items.dmi'
	icon_state = "net"
	item_state = "net"
	var/empty_state = "net"
	var/contain_state = "net_full"
	w_class = ITEM_SIZE_SMALL
	item_flags = ITEM_FLAG_NO_BLUDGEON
	var/slowdown = 0.5
	var/reach = 2
	default_material = MATERIAL_CLOTH
	var/list/accepted_mobs = list(/mob/living/simple_animal/aquatic/fish)

/obj/item/material/fishing_net/Initialize()
	. = ..()
	update_icon()

/obj/item/material/fishing_net/afterattack(atom/A, mob/user, proximity, params)
	if(!A || get_dist(get_turf(src), A) > reach)
		return ..()
	if(istype(A, /turf))
		for(var/mob/living/M in A.contents)
			if(is_type_in_list(M, accepted_mobs))
				afterattack(M, user, proximity)
				break
		return
	if(istype(A, /mob))
		var/accept = FALSE
		for(var/D in accepted_mobs)
			if(istype(A, D))
				accept = TRUE
				break
		for(var/atom/At in src.contents)
			if(isliving(At))
				to_chat(user, SPAN_NOTICE("Your net is already holding something!"))
				accept = FALSE
		if(!accept)
			to_chat(user, SPAN_NOTICE("[A] can't be trapped in \the [src]."))
			return
		var/mob/L = A
		user.visible_message(SPAN_NOTICE("[user] snatches [L] with \the [src]."), SPAN_NOTICE("You snatch [L] with \the [src]."))
		L.forceMove(src)
		update_icon()
		update_weight()
		return
	return ..()

/obj/item/material/fishing_net/attack_self(mob/user)
	for(var/mob/M in src)
		M.forceMove(get_turf(src))
		user.visible_message(SPAN_NOTICE("[user] releases [M] from \the [src]."), SPAN_NOTICE("You release [M] from \the [src]."))
	for(var/obj/item/I in src)
		I.forceMove(get_turf(src))
		user.visible_message(SPAN_NOTICE("[user] dumps \the [I] out of \the [src]."), SPAN_NOTICE("You dump \the [I] out of \the [src]."))
	update_icon()
	update_weight()
	return TRUE

/obj/item/material/fishing_net/attackby(obj/item/W, mob/user, params)
	for(var/mob/living/L in contents)
		if(prob(25))
			L.attackby(W, user)
	return ..()

/obj/item/material/fishing_net/on_update_icon()
	underlays.Cut()
	cut_overlays()
	..()
	name = initial(name)
	desc = initial(desc)
	var/contains_mob = FALSE
	for(var/mob/M in src)
		var/image/victim = image(M.icon, M.icon_state)
		underlays += victim
		name = "filled net"
		desc = "A net with [M] inside."
		contains_mob = TRUE
	if(contains_mob)
		icon_state = contain_state
	else
		icon_state = empty_state

/obj/item/material/fishing_net/proc/update_weight()
	if(icon_state == contain_state)
		slowdown = initial(slowdown) * 2
		reach = 1
	else
		slowdown = initial(slowdown)
		reach = initial(reach)
