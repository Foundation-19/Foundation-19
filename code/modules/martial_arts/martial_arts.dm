/*
 * Lean martial-arts framework (adapted from Aurora.3, rebuilt on our
 * human_attackhand contract). A learned art sets primary_martial_art; the
 * attack handler offers each intent to the art before normal unarmed combat.
 *
 * Hooks return TRUE when they fully handled the attack, FALSE to fall through.
 */
/datum/martial_art
	var/name = "Martial Art"
	var/id = "martial_art"

/datum/martial_art/proc/help_act(mob/living/carbon/human/A, mob/living/D)
	return FALSE

/datum/martial_art/proc/grab_act(mob/living/carbon/human/A, mob/living/D)
	return FALSE

/datum/martial_art/proc/harm_act(mob/living/carbon/human/A, mob/living/D)
	return FALSE

/datum/martial_art/proc/disarm_act(mob/living/carbon/human/A, mob/living/D)
	return FALSE

/datum/martial_art/proc/teach(mob/living/carbon/human/H)
	if(!istype(H))
		return
	H.primary_martial_art = src
	H.known_martial_arts |= src
	to_chat(H, SPAN_NOTICE("You have learned the basics of [name]."))

/datum/martial_art/proc/remove(mob/living/carbon/human/H)
	if(!istype(H))
		return
	H.known_martial_arts -= src
	if(H.primary_martial_art == src)
		H.primary_martial_art = null

/// Shared baseline strike so styles don't have to reimplement unarmed math.
/datum/martial_art/proc/basic_hit(mob/living/carbon/human/A, mob/living/D, damage = 6, hit_zone = BP_CHEST)
	if(!isliving(D))
		return
	var/zone = A.zone_sel ? A.zone_sel.selecting : hit_zone
	A.do_attack_animation(D)
	D.apply_damage(damage, BRUTE, zone)
	playsound(get_turf(D), SFX_PUNCH, 25, 1, -1)
	A.visible_message(SPAN_DANGER("\The [A] strikes \the [D] with a practiced blow!"))

/datum/martial_art/sol_combat
	name = "Sol Combat"
	id = "sol_combat"

/datum/martial_art/sol_combat/harm_act(mob/living/carbon/human/A, mob/living/D)
	if(!isliving(D))
		return FALSE
	basic_hit(A, D, rand(8, 14))
	if(prob(20))
		D.AdjustWeakened(2 SECONDS)
	return TRUE

/datum/martial_art/sol_combat/disarm_act(mob/living/carbon/human/A, mob/living/D)
	if(!isliving(D))
		return FALSE
	var/obj/item/I = D.get_active_hand()
	if(I && D.unEquip(I))
		I.throw_at_random(FALSE, 1, 1)
		A.visible_message(SPAN_DANGER("\The [A] knocks \the [I] out of \the [D]'s hand!"))
	if(prob(35))
		D.AdjustWeakened(2 SECONDS)
	return TRUE

/datum/martial_art/wrestling
	name = "Wrestling"
	id = "wrestling"

/datum/martial_art/wrestling/grab_act(mob/living/carbon/human/A, mob/living/D)
	if(!isliving(D) || D.anchored)
		return FALSE
	A.visible_message(SPAN_DANGER("\The [A] grapples \the [D] and slams them to the ground!"))
	D.apply_damage(rand(5, 10), BRUTE, BP_CHEST)
	D.AdjustWeakened(3 SECONDS)
	D.AdjustStunned(1 SECONDS)
	playsound(get_turf(D), 'sounds/weapons/thudswoosh.ogg', 50, 1, -1)
	return TRUE

/datum/martial_art/wrestling/harm_act(mob/living/carbon/human/A, mob/living/D)
	if(!isliving(D))
		return FALSE
	basic_hit(A, D, rand(6, 10))
	return TRUE

// Manuals teach their art on use in-hand.
/obj/item/martial_manual
	name = "combat manual"
	desc = "A worn manual describing a hand-to-hand fighting style."
	icon = 'icons/obj/library.dmi'
	icon_state = "book1"
	w_class = ITEM_SIZE_SMALL
	/// Typepath of the /datum/martial_art taught by this manual.
	var/datum/martial_art/art_type = /datum/martial_art/sol_combat

/obj/item/martial_manual/attack_self(mob/user)
	if(!ishuman(user))
		to_chat(user, SPAN_WARNING("You can't make sense of the diagrams."))
		return
	var/mob/living/carbon/human/H = user
	var/datum/martial_art/MA = new art_type()
	MA.teach(H)

/obj/item/martial_manual/sol_combat
	name = "\improper Sol Combat manual"
	art_type = /datum/martial_art/sol_combat

/obj/item/martial_manual/wrestling
	name = "wrestling manual"
	art_type = /datum/martial_art/wrestling

// Admin entry point so martial arts are testable without map/asset work.
/client/proc/cmd_admin_teach_martial_art()
	set name = "Teach Martial Art"
	set category = "Admin"
	set desc = "Teach a martial art to a player."
	if(!check_rights(R_ADMIN, FALSE))
		return
	var/mob/living/carbon/human/target = input(src, "Who should learn it?", "Martial Arts") as null|anything in GLOB.player_list
	if(!istype(target))
		return
	var/list/arts = list()
	for(var/art_path in subtypesof(/datum/martial_art))
		var/datum/martial_art/probe = new art_path()
		arts[probe.name] = art_path
	var/chosen = input(src, "Which art?", "Martial Arts") as null|anything in arts
	if(!chosen)
		return
	var/selected_path = arts[chosen]
	var/datum/martial_art/MA = new selected_path()
	MA.teach(target)
	to_chat(src, SPAN_NOTICE("Taught [key_name(target)] [MA.name]."))
	log_admin("[key_name(src)] taught [key_name(target)] the martial art [MA.name].")