/obj/item/device/hailer
	name = "hailer"
	desc = "Used by obese officers to save their breath for running."
	icon_state = "voice0"
	item_state = "flashbang"	//looks exactly like a flash (and nothing like a flashbang)
	w_class = ITEM_SIZE_TINY
	obj_flags = OBJ_FLAG_CONDUCTIBLE

	var/use_message = "Halt! Security!"
	var/spamcheck = 0
	var/insults

/obj/item/device/hailer/verb/set_message()
	set name = "Set Hailer Message"
	set category = "Object"
	set desc = "Alter the message shouted by your hailer."

	if(!isnull(insults))
		to_chat(usr, "The hailer is fried. The tiny input screen just shows a waving ASCII penis.")
		return

	var/new_message = input(usr, "Please enter new message (leave blank to reset).") as text
	if(!new_message || new_message == "")
		use_message = "Halt! Security!"
	else
		use_message = capitalize(copytext(sanitize(new_message), 1, MAX_MESSAGE_LEN))

	to_chat(usr, "You configure the hailer to shout \"[use_message]\".")

/obj/item/device/hailer/attack_self(mob/living/carbon/user as mob)
	if (spamcheck)
		return

	if(isnull(insults))
		playsound(get_turf(src), 'sounds/voice/halt.ogg', 100, 1, vary = 0)
		user.audible_message(SPAN_WARNING("[user]'s [name] rasps, \"[use_message]\""), null, SPAN_WARNING("\The [user] holds up \the [name]."))
	else
		to_chat(user, SPAN_DANGER("*BZZZZZZZZT*"))

	spamcheck = 1
	spawn(20)
		spamcheck = 0

/obj/item/device/hailer/emag_act(remaining_charges, mob/user)
	if(isnull(insults))
		to_chat(user, SPAN_DANGER("You overload \the [src]'s voice synthesizer."))
		insults = rand(1, 3)//to prevent dickflooding
		return 1
	else
		to_chat(user, "The hailer is fried. You can't even fit the sequencer into the input slot.")

// Hearing aids (adapted from Aurora.3, CC BY-SA 3.0 assets)
/obj/item/hearing_aid
	name = "grey hearing aid"
	desc = "A device that allows the naturally deaf to hear, to an extent."
	icon = 'icons/obj/hearing_aid.dmi'
	icon_override = 'icons/obj/hearing_aid.dmi'
	icon_state = "hearing_aid"
	item_state = "hearing_aid"
	slot_flags = SLOT_EARS
	w_class = ITEM_SIZE_SMALL

/obj/item/hearing_aid/black
	name = "black hearing aid"
	icon_state = "hearing_aid-b"
	item_state = "hearing_aid-b"

/obj/item/hearing_aid/silver
	name = "silver hearing aid"
	icon_state = "hearing_aid-s"
	item_state = "hearing_aid-s"

/obj/item/hearing_aid/white
	name = "white hearing aid"
	icon_state = "hearing_aid-w"
	item_state = "hearing_aid-w"

/obj/item/hearing_aid/skrell
	name = "skrellian hearing aid"
	desc = "A device that allows the naturally deaf to hear, to an extent. It seems to be Skrellian in design."
	icon_state = "hearing_aid_skrell"
	item_state = "hearing_aid_skrell"

/obj/item/storage/hearing_aid_case
	name = "hearing aid case"
	desc = "A small plastic case designed to hold a pair of hearing aids."
	w_class = ITEM_SIZE_SMALL
	can_hold = list(/obj/item/hearing_aid)
	icon = 'icons/obj/hearing_aid.dmi'
	icon_state = "hearing_aid_case"
	storage_slots = 2
	startswith = list(/obj/item/hearing_aid = 2)

/obj/item/storage/hearing_aid_case/black
	startswith = list(/obj/item/hearing_aid/black = 2)

/obj/item/storage/hearing_aid_case/silver
	startswith = list(/obj/item/hearing_aid/silver = 2)

/obj/item/storage/hearing_aid_case/white
	startswith = list(/obj/item/hearing_aid/white = 2)

/obj/item/storage/hearing_aid_case/skrell
	startswith = list(/obj/item/hearing_aid/skrell = 2)
