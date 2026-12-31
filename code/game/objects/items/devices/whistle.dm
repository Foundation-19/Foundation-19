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

/obj/item/device/speech_pro
	name = "Speech Pro"
	desc = "This device can output a variety of phrases for easy communication."
	icon = 'icons/obj/device.dmi'
	icon_state = "voice0"
	item_state = "flashbang"
	w_class = ITEM_SIZE_SMALL
	slot_flags = SLOT_BELT
	var/use_cooldown = 0
	var/list/phrases = list(
		"Hello.",
		"Goodbye.",
		"Help!",
		"What?",
		"Thank you.",
		"Sorry.",
		"Good job.",
		"Please wait.",
		"Yes.",
		"No.",
		"Follow me.",
		"Stay close."
	)
	var/list/say_verbs = list("squawks", "beeps", "boops", "says", "screeches")

/obj/item/device/speech_pro/attack_self(mob/living/user)
	if(world.time < use_cooldown)
		to_chat(user, SPAN_WARNING("\The [src] needs a moment to recharge."))
		return
	var/phrase = tgui_input_list(user, "Select phrase", "Speech Pro", phrases)
	if(!phrase)
		return
	use_cooldown = world.time + 1 SECOND
	playsound(src, 'sounds/machines/quiet_beep.ogg', 30, TRUE)
	visible_message(SPAN_NOTICE("\The [src] [pick(say_verbs)], \"[phrase]\""))
