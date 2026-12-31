/obj/item/implanter
	name = "implanter"
	icon = 'icons/obj/items.dmi'
	icon_state = "implanter0"
	item_state = "syringe_0"
	throw_speed = 1
	throw_range = 5
	w_class = ITEM_SIZE_SMALL
	matter = list(MATERIAL_ALUMINIUM = 1000, MATERIAL_GLASS = 1000)
	var/obj/item/implant/imp = null

/obj/item/implanter/New()
	if(ispath(imp))
		imp = new imp(src)
	..()
	update_icon()

/obj/item/implanter/on_update_icon()
	if (imp)
		icon_state = "implanter1"
	else
		icon_state = "implanter0"

/obj/item/implanter/proc/can_use()

	if(!ismob(loc))
		return 0

	var/mob/M = loc

	if(M.incapacitated())
		return 0
	if((src in M.contents) || (istype(loc, /turf) && in_range(src, M)))
		return 1
	return 0

/obj/item/implanter/attackby(obj/item/I, mob/user)
	if(!imp && istype(I, /obj/item/implant) && user.unEquip(I,src))
		to_chat(user, SPAN_NOTICE("You slide \the [I] into \the [src]."))
		imp = I
		update_icon()
	else
		..()

/obj/item/implanter/attack(mob/M as mob, mob/user as mob)
	if (!istype(M, /mob/living/carbon))
		return
	if (user && src.imp)
		if(user == M)
			user.visible_message(
				SPAN_WARNING("[user] is attempting to implant [user.p_themself()]."),
				SPAN_WARNING("You are attempting to implant yourself.")
			)
		else
			user.visible_message(
				SPAN_WARNING("[user] is attempting to implant [M]."),
				SPAN_WARNING("You are attempting to implant [M]."),
				exclude_mobs = list(M)
			)
			M.show_message(SPAN_WARNING("[user] is attempting to implant you."), VISIBLE_MESSAGE)

		user.setClickCooldown(CLICK_CD_QUICK)
		user.do_attack_animation(M)

		var/target_zone = user.zone_sel.selecting
		if(src.imp.can_implant(M, user, target_zone))
			var/imp_name = imp.name // kept now; implanting can rename the implant~

			if(do_after(user, 7 SECONDS, M, do_flags = DO_DEFAULT | DO_SHOW_TARGET, bonus_percentage = 25) && src.imp?.implant_in_mob(M, user, target_zone))
				if(user == M)
					user.visible_message(SPAN_WARNING("[user] has implanted [user.p_themself()]."), SPAN_WARNING("You have implanted yourself."))
				else
					user.visible_message(
						SPAN_WARNING("[M] has been implanted by [user]."),
						SPAN_WARNING("You have implanted [M]."),
						exclude_mobs = list(M)
					)
					M.show_message(SPAN_WARNING("You have been implanted by [user]."), VISIBLE_MESSAGE)
				admin_attack_log(user, M, "Implanted using \the [src] ([imp_name])", "Implanted with \the [src] ([imp_name])", "used an implanter, \the [src] ([imp_name]), on")

				src.imp = null
				update_icon()

	return
