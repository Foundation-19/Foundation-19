/datum/player_action/delimb
	action_tag = "mob_delimb"
	name = "Delimb"
	permissions_required = R_VAREDIT

/datum/player_action/delimb/act(client/user, mob/target, list/params)
	if(!params["limbs"] || !ishuman(target))
		return

	var/mob/living/carbon/human/H = target

	for(var/limb in params["limbs"])
		if(!limb)
			continue

		if(!H.has_organ(limb))
			continue

		var/obj/item/organ/external/L = H.get_organ(limb)
		L.droplimb()

	playsound(target, "bone_break", 45, TRUE)
	target.emote("scream")

	return TRUE

/datum/player_action/relimb
	action_tag = "mob_relimb"
	name = "Relimb"
	permissions_required = R_VAREDIT

/datum/player_action/relimb/act(client/user, mob/target, list/params)
	if(!params["limbs"] || !ishuman(target))
		return

	var/mob/living/carbon/human/H = target

	// These will always be last, because they get appended after.
	for(var/limb in params["limbs"])
		switch(limb)
			if("r_leg")
				params["limbs"] += "r_foot"
			if("l_leg")
				params["limbs"] += "l_foot"
			if("r_arm")
				params["limbs"] += "r_hand"
			if("l_arm")
				params["limbs"] += "l_hand"

	for(var/limb in params["limbs"])
		if(!limb)
			continue

		limb = H.species.has_limbs[limb]["path"]
		new limb(H)

	to_chat(target, SPAN_NOTICE("You feel your limbs regrow back."))

	return TRUE

/datum/player_action/set_speed
	action_tag = "set_speed"
	name = "Set Speed"
	permissions_required = R_VAREDIT

/datum/player_action/set_speed/act(client/user, mob/target, list/params)
	if(isnull(params["speed"]))
		return

	target.move_speed = text2num(params["speed"])

	return TRUE

/datum/player_action/set_status_flags
	action_tag = "set_status_flags"
	name = "Set Status Flags"
	permissions_required = R_VAREDIT

/datum/player_action/set_status_flags/act(client/user, mob/target, list/params)
	if(isnull(params["status_flags"]))
		return

	target.status_flags = text2num(params["status_flags"])

	return TRUE

/datum/player_action/damage_menu
	action_tag = "damage_menu"
	name = "Damage Menu"
	permissions_required = R_ADMIN

/datum/player_action/damage_menu/act(client/user, mob/target, list/params)
	if(!ishuman(target))
		return
	var/datum/damage_menu/menu = new(target)
	menu.tgui_interact(user)
	return TRUE

/datum/damage_menu
	var/weakref/target_human

/datum/damage_menu/New(mob/living/carbon/human/target)
	. = ..()
	if(istype(target))
		target_human = weakref(target)

/datum/damage_menu/tgui_interact(mob/user, datum/tgui/ui)
	if(!user?.client?.holder)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/human_name = "Unknown"
		var/human_ckey = "None"
		var/mob/living/carbon/human/H = target_human?.resolve()
		if(istype(H))
			human_name = H.real_name
			if(H.ckey)
				human_ckey = H.ckey
		ui = new(user, src, "DamageMenu", "Damage Menu | [human_name] ([human_ckey])", 640, 720)
	ui.open()

/datum/damage_menu/tgui_state(mob/user)
	return GLOB.admin_tgui_state

/datum/damage_menu/tgui_data(mob/user)
	var/list/data = list()
	if(!user?.client?.holder)
		return data
	var/mob/living/carbon/human/H = target_human?.resolve()
	if(!istype(H) || QDELETED(H))
		SStgui.close_uis(src)
		return data
	data["target_name"] = H.real_name
	data["target_ckey"] = H.ckey

	var/list/limbs = list()
	for(var/zone in H.species.has_limbs)
		var/obj/item/organ/external/L = H.organs_by_name[zone]
		limbs += list(list(
			"tag" = zone,
			"name" = capitalize(parse_zone(zone)),
			"present" = !!L,
			"brute" = L ? round(L.brute_dam) : 0,
			"burn" = L ? round(L.burn_dam) : 0,
			"germ" = L ? L.germ_level : 0,
			"broken" = L ? !!(L.status & ORGAN_BROKEN) : FALSE,
			"arterial" = L ? !!(L.status & ORGAN_ARTERY_CUT) : FALSE
		))
	data["limbs"] = limbs

	var/list/organs = list()
	for(var/name in H.species.has_organ)
		var/obj/item/organ/internal/O = H.internal_organs_by_name[name]
		organs += list(list(
			"tag" = name,
			"name" = capitalize(name),
			"present" = !!O,
			"damage" = O ? O.damage : 0,
			"germ" = O ? O.germ_level : 0,
			"bruised" = O ? O.damage >= O.min_bruised_damage : FALSE,
			"broken" = O ? O.damage >= O.min_broken_damage : FALSE
		))
	data["organs"] = organs
	return data

/datum/damage_menu/proc/log_damage_action(message, mob/living/carbon/human/H)
	if(!usr)
		return
	log_admin("[key_name(usr)] used the Damage Menu to [message] on [key_name(H)] ([H.real_name]).")
	message_staff("[key_name_admin(usr)] used the Damage Menu to [message] on [key_name_admin(H)].")

/datum/damage_menu/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return
	if(!check_rights(R_ADMIN))
		return
	var/mob/living/carbon/human/H = target_human?.resolve()
	if(!istype(H) || QDELETED(H))
		return
	var/zone = params["tag"]
	switch(action)
		if("limb")
			var/obj/item/organ/external/L = H.organs_by_name[zone]
			if(!L)
				to_chat(usr, SPAN_WARNING("\The [H] doesn't have that limb!"))
				return
			switch(params["action"])
				if("brute")
					var/damage_dealt = tgui_input_number(usr, "How much brute damage? (Current Brute: [round(L.brute_dam)] | Current Burn: [round(L.burn_dam)])", "Brute Damage", 10, 500, 0)
					if(damage_dealt)
						H.apply_damage(damage_dealt, BRUTE, L, armor_pen = 100)
						log_damage_action("deal [damage_dealt] brute damage to [H]'s [parse_zone(zone)]", H)
				if("burn")
					var/damage_dealt = tgui_input_number(usr, "How much burn damage? (Current Brute: [round(L.brute_dam)] | Current Burn: [round(L.burn_dam)])", "Burn Damage", 10, 500, 0)
					if(damage_dealt)
						H.apply_damage(damage_dealt, BURN, L, armor_pen = 100)
						log_damage_action("deal [damage_dealt] burn damage to [H]'s [parse_zone(zone)]", H)
				if("infection")
					switch(tgui_alert(usr, "Do you want to increase or decrease the infection level? (Current: [L.germ_level])", "Infection Level", list("Increase", "Decrease", "Cancel")))
						if("Increase")
							L.germ_level += 50
							log_damage_action("increase the infection level of [H]'s [parse_zone(zone)]", H)
						if("Decrease")
							L.germ_level = max(0, L.germ_level - 50)
							log_damage_action("decrease the infection level of [H]'s [parse_zone(zone)]", H)
				if("shatter")
					var/threshold = L.min_broken_damage * config.organ_health_multiplier
					if(L.brute_dam < threshold)
						H.apply_damage(threshold - L.brute_dam, BRUTE, L, armor_pen = 100)
					L.fracture()
					log_damage_action("shatter [H]'s [parse_zone(zone)]", H)
				if("arterial")
					if(L.status & ORGAN_ARTERY_CUT)
						if(tgui_alert(usr, "Do you want to stop the arterial bleeding?", "Arterial Bleeding", list("Yes", "No")) == "Yes")
							L.status &= ~ORGAN_ARTERY_CUT
							L.update_damages()
							log_damage_action("stop an arterial bleed in [H]'s [parse_zone(zone)]", H)
					else
						if(tgui_alert(usr, "Do you want to start an arterial bleed?", "Arterial Bleeding", list("Yes", "No")) == "Yes")
							if(L.sever_artery())
								log_damage_action("start an arterial bleed in [H]'s [parse_zone(zone)]", H)
							else
								to_chat(usr, SPAN_WARNING("For whatever reason, \the [L] cannot gain an arterial bleed!"))
				if("sever")
					switch(tgui_alert(usr, "Do you want to cleanly sever the limb, or gib it into blood and gore?", "Sever Limb", list("Cleanly Sever", "Gib", "Cancel")))
						if("Cleanly Sever")
							L.droplimb(TRUE, DROPLIMB_EDGE)
							log_damage_action("cleanly sever [H]'s [parse_zone(zone)]", H)
						if("Gib")
							L.droplimb(FALSE, DROPLIMB_BLUNT)
							log_damage_action("gib [H]'s [parse_zone(zone)]", H)
		if("organ")
			var/obj/item/organ/internal/O = H.internal_organs_by_name[zone]
			if(!O)
				to_chat(usr, SPAN_WARNING("\The [H] doesn't have that organ!"))
				return
			switch(params["action"])
				if("damage")
					var/damage_dealt = tgui_input_number(usr, "How much damage? (Current Damage: [O.damage])", "Organ Damage", 10, 500, 0)
					if(damage_dealt)
						O.take_internal_damage(damage_dealt)
						log_damage_action("deal [damage_dealt] damage to [H]'s [capitalize(zone)]", H)
				if("infection")
					switch(tgui_alert(usr, "Do you want to increase or decrease the infection level? (Current: [O.germ_level])", "Infection Level", list("Increase", "Decrease", "Cancel")))
						if("Increase")
							O.germ_level += 50
							log_damage_action("increase the infection level of [H]'s [capitalize(zone)]", H)
						if("Decrease")
							O.germ_level = max(0, O.germ_level - 50)
							log_damage_action("decrease the infection level of [H]'s [capitalize(zone)]", H)
				if("bruise")
					if(O.damage < O.min_bruised_damage)
						O.take_internal_damage(O.min_bruised_damage - O.damage + 1)
						log_damage_action("bruise [H]'s [capitalize(zone)]", H)
				if("break")
					if(O.damage < O.min_broken_damage)
						O.take_internal_damage(O.min_broken_damage - O.damage + 1)
						log_damage_action("break [H]'s [capitalize(zone)]", H)
				if("remove")
					O.removed(H)
					qdel(O)
					log_damage_action("remove and delete [H]'s [capitalize(zone)]", H)
		if("misc")
			log_damage_action("use [params["action"]]", H)
			switch(params["action"])
				if("seizure")
					H.seizure()
				if("kill")
					H.death(FALSE)
				if("gib")
					H.gib()
				if("dust")
					H.dust()

	return TRUE
