/obj/item/lipstick
	gender = PLURAL
	name = "red lipstick"
	desc = "A generic brand of lipstick."
	icon = 'icons/obj/items.dmi'
	icon_state = "lipstick"
	w_class = ITEM_SIZE_TINY
	slot_flags = SLOT_EARS
	var/colour = "red"
	var/open = 0

/obj/item/lipstick/purple
	name = "purple lipstick"
	colour = "purple"

/obj/item/lipstick/jade
	name = "jade lipstick"
	colour = "jade"

/obj/item/lipstick/black
	name = "black lipstick"
	colour = "black"

/obj/item/lipstick/random
	name = "lipstick"

/obj/item/lipstick/random/Initialize()
	. = ..()
	colour = pick("red","purple","jade","black")
	name = "[colour] lipstick"

/obj/item/lipstick/attack_self(mob/user as mob)
	to_chat(user, SPAN_NOTICE("You twist \the [src] [open ? "closed" : "open"]."))
	open = !open
	if(open)
		icon_state = "[initial(icon_state)]_[colour]"
	else
		icon_state = initial(icon_state)

/obj/item/lipstick/attack(atom/A, mob/user as mob, target_zone)
	if(!open)	return

	if(ishuman(A))
		var/mob/living/carbon/human/H = A
		var/obj/item/organ/external/head/head = H.organs_by_name[BP_HEAD]

		if(!istype(head))
			return

		if(user.a_intent == I_HELP && target_zone == BP_HEAD)
			head.write_on(user, src.name)
		else if(head.has_lips)
			if(H.lip_style)	//if they already have lipstick on
				to_chat(user, SPAN_NOTICE("You need to wipe off the old lipstick first!"))
				return
			if(H == user)
				user.visible_message(SPAN_NOTICE("[user] does their lips with \the [src]."), \
									 SPAN_NOTICE("You take a moment to apply \the [src]. Perfect!"))
				H.lip_style = colour
				H.update_body()
			else
				user.visible_message(
					SPAN_WARNING("[user] begins to do [H]'s lips with \the [src]."),
					SPAN_NOTICE("You begin to apply \the [src]."),
					exclude_mobs = list(H)
				)
				H.show_message(SPAN_WARNING("[user] begins to do your lips with \the [src]."), VISIBLE_MESSAGE)
				if(do_after(user, 5 SECONDS, H, do_flags = DO_DEFAULT | DO_SHOW_TARGET, bonus_percentage = 25))
					user.visible_message(
						SPAN_NOTICE("[user] does [H]'s lips with \the [src]."),
						SPAN_NOTICE("You apply \the [src]."),
						exclude_mobs = list(H)
					)
					H.show_message(SPAN_NOTICE("[user] does your lips with \the [src]."), VISIBLE_MESSAGE)
					H.lip_style = colour
					H.update_body()
	else if(istype(A, /obj/item/organ/external/head))
		var/obj/item/organ/external/head/head = A
		head.write_on(user, src)

//you can wipe off lipstick with paper! see code/modules/paperwork/paper.dm, paper/attack()


/obj/item/haircomb //sparklysheep's comb
	name = "plastic comb"
	desc = "A pristine comb made from flexible plastic."
	w_class = ITEM_SIZE_TINY
	slot_flags = SLOT_EARS
	icon = 'icons/obj/items.dmi'
	icon_state = "comb"
	item_state = "comb"

/obj/item/haircomb/random/Initialize()
	. = ..()
	color = get_random_colour(lower = 150)

/obj/item/haircomb/attack_self(mob/living/carbon/human/user)
	if(!user.incapacitated())
		user.visible_message(
			SPAN_NOTICE("\The [user] uses \the [src] to comb their hair with incredible style and sophistication. What a [user.gender == FEMALE ? "lady" : "guy"]."),
			SPAN_NOTICE("You use \the [src] to comb your hair with incredible style and sophistication. What a [user.gender == FEMALE ? "lady" : "guy"].")
		)

/obj/item/haircomb/brush
	name = "hairbrush"
	desc = "A surprisingly decent hairbrush with a false wood handle and semi-soft bristles."
	w_class = ITEM_SIZE_SMALL
	slot_flags = null
	icon_state = "brush"
	item_state = "brush"

/obj/item/haircomb/brush/attack_self(mob/living/carbon/human/user)
	if(!user.incapacitated())
		var/datum/sprite_accessory/hair/hair_style = GLOB.hair_styles_list[user.h_style]
		if(hair_style.flags & VERY_SHORT)
			user.visible_message(
				SPAN_NOTICE("\The [user] just sort of runs \the [src] over their scalp."),
				SPAN_NOTICE("You just sort of run \the [src] over your scalp.")
			)
		else
			user.visible_message(
				SPAN_NOTICE("\The [user] meticulously brushes their hair with \the [src]."),
				SPAN_NOTICE("You meticulously brush your hair with \the [src].")
			)

//Barbering tools and wigs

/obj/item/scissors
	name = "scissors"
	desc = "A pair of sharp scissors, useful for trimming hair."
	icon = 'icons/obj/barber.dmi'
	icon_state = "scissors"
	item_state = "scalpel"
	w_class = ITEM_SIZE_TINY
	force = 6
	throwforce = 5
	sharp = TRUE
	edge = TRUE
	hitsound = 'sounds/weapons/bladeslice.ogg'
	attack_verb = list("snipped", "cut", "trimmed")
	attack_cooldown = CLICK_CD_QUICK

/obj/item/scissors/attack(mob/living/M, mob/living/user, target_zone, animate = TRUE)
	if(!ishuman(M) || !user || user.a_intent == I_HURT || M.stat == DEAD)
		return ..()
	var/mob/living/carbon/human/H = M
	var/list/options = list()
	for(var/style in H.generate_valid_hairstyles())
		options += style
	if(!length(options))
		to_chat(user, SPAN_WARNING("\The [H] has no hair that can be styled."))
		return TRUE
	var/new_style = tgui_input_list(user, "Choose a hairstyle for \the [H].", "Barber", options, H.h_style)
	if(!new_style)
		return TRUE
	if(!user.Adjacent(H) || M.stat == DEAD)
		return TRUE
	apply_haircut(H, user, new_style)
	return TRUE

/obj/item/scissors/proc/apply_haircut(mob/living/carbon/human/H, mob/living/user, style)
	if(!ishuman(H) || !style)
		return FALSE
	if(H.head && (H.head.flags_inv & (BLOCKHAIR | BLOCKHEADHAIR)))
		to_chat(user, SPAN_WARNING("\The [H]'s headgear is in the way!"))
		return FALSE
	if(!(style in GLOB.hair_styles_list))
		return FALSE
	H.change_hair(style)
	user.visible_message(
		SPAN_NOTICE("\The [user] cuts \the [H]'s hair."),
		SPAN_NOTICE("You cut \the [H]'s hair."),
		exclude_mobs = H == user ? null : list(H)
	)
	if(H != user)
		H.show_message(SPAN_NOTICE("\The [user] cuts your hair."), VISIBLE_MESSAGE)
	return TRUE

/obj/item/razor_blade
	name = "razor blade"
	desc = "A straight razor, useful for shaving."
	icon = 'icons/obj/barber.dmi'
	icon_state = "razor_blade"
	item_state = "scalpel"
	w_class = ITEM_SIZE_TINY
	force = 5
	throwforce = 5
	sharp = TRUE
	edge = TRUE
	hitsound = 'sounds/weapons/bladeslice.ogg'
	attack_verb = list("sliced", "cut", "shaved")
	attack_cooldown = CLICK_CD_QUICK

/obj/item/razor_blade/attack(mob/living/M, mob/living/user, target_zone, animate = TRUE)
	if(!ishuman(M) || !user || user.a_intent == I_HURT || M.stat == DEAD)
		return ..()
	var/mob/living/carbon/human/H = M
	var/list/options = list()
	for(var/style in H.generate_valid_facial_hairstyles())
		options += style
	if(!length(options))
		to_chat(user, SPAN_WARNING("\The [H] has no facial hair that can be shaved."))
		return TRUE
	var/new_style = tgui_input_list(user, "Choose a facial hairstyle for \the [H].", "Barber", options, H.f_style)
	if(!new_style)
		return TRUE
	if(!user.Adjacent(H) || M.stat == DEAD)
		return TRUE
	apply_shave(H, user, new_style)
	return TRUE

/obj/item/razor_blade/proc/apply_shave(mob/living/carbon/human/H, mob/living/user, style)
	if(!ishuman(H) || !style)
		return FALSE
	if((H.head && (H.head.flags_inv & HIDEFACE)) || (H.wear_mask && (H.wear_mask.flags_inv & HIDEFACE)))
		to_chat(user, SPAN_WARNING("\The [H]'s face is covered!"))
		return FALSE
	if(!(style in GLOB.facial_hair_styles_list))
		return FALSE
	H.change_facial_hair(style)
	user.visible_message(
		SPAN_NOTICE("\The [user] shaves \the [H]'s face."),
		SPAN_NOTICE("You shave \the [H]'s face."),
		exclude_mobs = H == user ? null : list(H)
	)
	if(H != user)
		H.show_message(SPAN_NOTICE("\The [user] shaves your face."), VISIBLE_MESSAGE)
	return TRUE

/obj/item/clothing/head/wig
	name = "wig"
	desc = "A carefully styled wig that can change its wearer's hairstyle while worn."
	icon_state = "pwig"
	item_state = "pwig"
	body_parts_covered = 0
	var/wig_style
	var/wig_r = 0
	var/wig_g = 0
	var/wig_b = 0
	var/has_wig_color = FALSE
	var/stored_style
	var/stored_r
	var/stored_g
	var/stored_b

/obj/item/clothing/head/wig/equipped(mob/user, slot)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		stored_style = H.h_style
		stored_r = H.r_hair
		stored_g = H.g_hair
		stored_b = H.b_hair
		if(wig_style && (wig_style in GLOB.hair_styles_list))
			H.change_hair(wig_style)
		if(has_wig_color)
			H.change_hair_color(wig_r, wig_g, wig_b)
	return ..(user, slot)

/obj/item/clothing/head/wig/dropped(mob/user)
	if(ishuman(user) && stored_style)
		var/mob/living/carbon/human/H = user
		H.change_hair(stored_style)
		H.change_hair_color(stored_r, stored_g, stored_b)
		stored_style = null
	return ..()
