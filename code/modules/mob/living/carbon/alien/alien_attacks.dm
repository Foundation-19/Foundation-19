//can't equip anything
/mob/living/carbon/alien/attack_ui(slot_id)
	return

/mob/living/carbon/alien/attack_hand(mob/living/carbon/M as mob)

	..()

	switch(M.a_intent)

		if (I_HELP)
			help_shake_act(M)

		else
			var/damage = rand(1, 9)
			if (prob(90))
				if (MUTATION_HULK in M.mutations)
					damage += 5
					spawn(0)
						Paralyse(1)
						step_away(src,M,15)
						sleep(3)
						step_away(src,M,15)
				playsound(loc, SFX_PUNCH, 25, 1, -1)
				M.visible_message(
					SPAN_DANGER("\The [M] has punched \the [src]!"),
					SPAN_DANGER("You have punched \the [src]!"),
					exclude_mobs = list(src)
				)
				show_message(SPAN_DANGER("\The [M] has punched you!"), VISIBLE_MESSAGE)
				if (damage > 4.9)
					Weaken(rand(10,15))
					M.visible_message(
						SPAN_DANGER("\The [M] has weakened \the [src]!"),
						SPAN_DANGER("You have weakened \the [src]!"),
						SPAN_WARNING("You hear someone fall."),
						exclude_mobs = list(src)
					)
					show_message(SPAN_DANGER("\The [M] has weakened you!"), VISIBLE_MESSAGE, SPAN_WARNING("You hear someone fall."), AUDIBLE_MESSAGE)
				adjustBruteLoss(damage)
				updatehealth()
			else
				playsound(loc, 'sounds/weapons/punchmiss.ogg', 25, 1, -1)
				M.visible_message(
					SPAN_DANGER("\The [M] has attempted to punch \the [src]!"),
					SPAN_DANGER("You have attempted to punch \the [src]!"),
					exclude_mobs = list(src)
				)
				show_message(SPAN_DANGER("\The [M] has attempted to punch you!"), VISIBLE_MESSAGE)
	return
