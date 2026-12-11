GLOBAL_DATUM_INIT(goi_squad, /datum/antagonist/goi_squad, new)
var/global/goi_dispatch_active = FALSE

/datum/antagonist/goi_squad
	id = "goi_squad"
	role_text = "Chaos Insurgency Operative"
	role_text_plural = "Chaos Insurgency Operatives"
	welcome_text = "You are an operative of the Chaos Insurgency. Seize anomalous material and disrupt Foundation operations."
	antag_text = "You are an antagonist. Disrupt Foundation operations and seize anomalous material, but keep it fun for the crew. Follow the rules and adminhelp if unsure."
	landmark_id = "Response Team"
	id_type = /obj/item/card/id/chaos
	var/group = FACTION_CHAOS_INSURGENCY
	flags = ANTAG_OVERRIDE_JOB | ANTAG_HAS_LEADER | ANTAG_CHOOSE_NAME | ANTAG_RANDOM_EXCEPTED
	hard_cap = 5
	hard_cap_round = 6
	initial_spawn_req = 1
	initial_spawn_target = 3
	show_objectives_on_creation = 0

/datum/antagonist/goi_squad/greet(datum/mind/player)
	if(!..())
		return
	to_chat(player.current, "Your cell has been inserted to hit this facility. Seize anomalies, steal intel, and withdraw before the Foundation recovers.")
	to_chat(player.current, "Gear up with your team before moving out. Do not take needless risks; your handlers expect a return.")
	to_chat(player.current, "You should first gear up and discuss a plan with your team. More members may be joining, don't move out before you're ready.")

/datum/antagonist/goi_squad/equip(mob/living/carbon/human/player)
	player.add_language(LANGUAGE_ENGLISH)
	var/is_leader = (player.mind == leader)
	var/outfit_path = is_leader ? /decl/hierarchy/outfit/chaos/leader : /decl/hierarchy/outfit/chaos/soldier
	var/decl/hierarchy/outfit/outfit = outfits_decls_by_type_[outfit_path]
	if(outfit)
		dressup_human(player, outfit, TRUE)
	var/role = is_leader ? "Chaos Insurgency Cell Leader" : "Chaos Insurgency Operative"
	player.mind.assigned_role = role
	player.mind.role_alt_title = null
	player.mind.special_role = role
	role_text = role
	var/obj/item/card/id/W = player.GetIdCard()
	if(W)
		W.assignment = role
		player.set_id_info(W)
	return 1

/proc/goi_dispatch_squad(group, reason = "")
	if(!group)
		group = GLOB.goi_manager.pick_hostile_group()
	if(!group)
		return FALSE
	if(goi_dispatch_active || send_emergency_team)
		return FALSE
	goi_dispatch_active = TRUE
	GLOB.goi_squad.group = group
	priority_announcement.Announce("Security reports an unidentified armed group converging on the facility. All personnel to defensive stations.", "Perimeter Breach", 'sounds/effects/siren.ogg')
	log_game("GOI squad dispatched: [group][reason ? " ([reason])" : ""].")
	spawn(5 MINUTES)
		goi_dispatch_active = FALSE
		if(GLOB.goi_squad)
			GLOB.goi_squad.group = null
	return TRUE

/client/verb/join_goi_squad()
	set name = "Join Chaos Insurgency Cell"
	set category = "IC"

	if(!MayRespawn(1))
		to_chat(usr, SPAN_WARNING("You cannot join the GOI squad at this time."))
		return
	if(!goi_dispatch_active)
		to_chat(usr, "No GOI squad is currently inbound.")
		return
	if(!isghost(usr) && !isnewplayer(usr))
		to_chat(usr, "You need to be an observer or new player to use this.")
		return
	if(!GLOB.goi_squad)
		return
	if(GLOB.goi_squad.current_antagonists.len >= GLOB.goi_squad.hard_cap)
		to_chat(usr, "The GOI squad is already full!")
		return
	GLOB.goi_squad.create_default(usr)

/client/verb/goi_force_incursion()
	set name = "GOI: Force Incursion"
	set category = "Admin"
	set desc = "Dispatch a hostile GOI incursion squad to the site."

	if(!check_rights(R_ADMIN))
		return
	if(!goi_dispatch_squad(GLOB.goi_manager.pick_hostile_group(), "admin"))
		to_chat(usr, SPAN_WARNING("Unable to dispatch a GOI squad (no hostile group, or one is already active)."))
		return
	to_chat(usr, SPAN_NOTICE("GOI incursion squad dispatched."))
