/datum/species/proc/attempt_grab(mob/living/carbon/human/grabber, atom/movable/target, grab_type)
	if(grabber != target)
		var/mob/target_mob = ismob(target) && target != grabber ? target : null // null unless it is another mob~
		grabber.visible_message(
			SPAN_DANGER("[grabber] attempted to grab \the [target]!"),
			SPAN_DANGER("You attempted to grab \the [target]!"),
			exclude_mobs = list(target_mob)
		)
		target_mob?.show_message(SPAN_DANGER("[grabber] attempted to grab you!"), VISIBLE_MESSAGE)
	return grabber.make_grab(grabber, target, grab_type)
