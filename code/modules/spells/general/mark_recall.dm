/datum/spell/mark_recall
	name = "Mark and Recall"
	desc = "This spell was created so wizards could get home from the bar without driving. Does not require wizard garb."
	charge_max = 600 //1 minutes for how OP this shit is (apparently not as op as I thought)
	spell_flags = Z2NOCAST
	invocation = "Re-Alki R'natha."
	invocation_type = INVOKE_WHISPER
	cooldown_min = 300

	smoke_amt = 1
	smoke_spread = 5

	level_max = list(UPGRADE_TOTAL = 4, UPGRADE_SPEED = 4, UPGRADE_POWER = 1)

	cast_sound = 'sounds/effects/teleport.ogg'
	hud_state = "wiz_mark"
	var/mark = null

	spell_cost = 1
	mana_cost = 5

/datum/spell/mark_recall/choose_targets(mob/user = usr)
	if(!mark)
		perform(user, list("magical fairy dust")) //because why not
	else
		perform(user, list(mark))

/datum/spell/mark_recall/cast(list/targets,mob/user)
	if(!targets.len)
		return 0
	var/target = targets[1]
	if(istext(target))
		mark = new /obj/effect/cleanable/wizard_mark(get_turf(user),src)
		return 1
	if(!istype(target,/obj)) //something went wrong
		return 0
	var/turf/T = get_turf(target)
	if(!T)
		return 0
	user.forceMove(T)
	..()

/datum/spell/mark_recall/ImproveSpellPower()
	if(!..())
		return 0

	spell_flags = NO_SOMATIC

	return "You will always be able to cast this spell, even while unconscious or handcuffed."

/obj/effect/cleanable/wizard_mark
	name = "\improper Mark of the Wizard"
	desc = "A strange rune said to be made by wizards. Or its just some shmuck playing with crayons again."
	icon = 'icons/obj/rune.dmi'
	icon_state = "wizard_mark"

	anchored = TRUE
	acid_resistance = -1
	layer = TURF_LAYER

	var/datum/spell/mark_recall/spell

/obj/effect/cleanable/wizard_mark/New(newloc,mrspell)
	..()
	spell = mrspell

/obj/effect/cleanable/wizard_mark/Destroy()
	spell.mark = null //dereference pls.
	spell = null
	..()

/obj/effect/cleanable/wizard_mark/attack_hand(mob/user)
	if(user == spell.holder)
		user.visible_message("\The [user] mutters an incantation and \the [src] disappears!", "You mutter an incantation and \the [src] disappears!")
		qdel(src)
	..()

/obj/effect/cleanable/wizard_mark/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/nullrod) || istype(I, /obj/item/spellbook))
		user.setClickCooldown(CLICK_CD_ATTACK)
		src.visible_message("\The [src] fades away!")
		qdel(src)
		return
	..()
