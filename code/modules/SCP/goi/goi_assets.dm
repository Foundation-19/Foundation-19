/datum/goi_asset
	var/id = ""
	var/name = "Asset"
	var/description = ""
	var/list/groups = list()
	var/cost = 1
	var/tier = "Luxury"
	var/category = "Luxury"
	var/min_security_path = null
	var/block_delta = FALSE
	var/cooldown = 0
	var/max_per_round = 3
	var/quantity = 1
	var/list/item_types = list()

/datum/goi_asset/proc/get_security_name()
	if(!min_security_path)
		return ""
	var/decl/security_level/L = decls_repository.get_decl(min_security_path)
	if(!L)
		return ""
	return capitalize(L.name)

/datum/goi_asset/proc/get_items_for_group(group)
	return item_types

/datum/goi_asset/proc/get_block_reason(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, group, mob/living/carbon/human/user)
	if(!(group in groups))
		return "This asset is not available to your group."
	if(block_delta && scp_security_is(SEC_LEVEL_DELTA))
		return "Asset requests are unavailable under Code Delta."
	if(min_security_path)
		var/decl/security_state/security_state = scp_get_security_state()
		var/decl/security_level/min_level = decls_repository.get_decl(min_security_path)
		if(security_state && min_level && !security_state.current_security_level_is_same_or_higher_than(min_level))
			return "Requires [get_security_name()] or higher (current: [capitalize(scp_current_security_tag())])."
	if(state.favour < cost)
		return "Not enough favour ([state.favour]/[cost])."
	var/used = state.asset_purchases[id] || 0
	if(used >= max_per_round)
		return "Requisition limit reached for this shift ([max_per_round])."
	if(cooldown > 0)
		var/last_used = state.asset_last_used[id] || 0
		if(world.time < last_used + cooldown)
			var/remaining = round((last_used + cooldown - world.time) / (1 SECONDS))
			return "On cooldown for [remaining]s."
	return null

/datum/goi_asset/proc/deliver(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, mob/living/carbon/human/user, force = FALSE)
	if(!user || !istype(user, /mob/living/carbon/human))
		return FALSE
	var/turf/T = get_turf(user)
	if(!T)
		return FALSE
	var/list/available = get_items_for_group(state.group)
	if(!length(available))
		return FALSE
	for(var/i in 1 to quantity)
		var/item_path = pick(available)
		var/obj/item/I = new item_path(T)
		if(!user.put_in_hands(I))
			I.dropInto(T)
	to_chat(user, SPAN_NOTICE("Requisition delivered: [name]."))
	return TRUE

/datum/goi_asset/proc/get_ui_data(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, group, mob/living/carbon/human/user)
	var/used = state.asset_purchases[id] || 0
	var/last_used = state.asset_last_used[id] || 0
	var/cooldown_left = 0
	if(cooldown > 0 && world.time < last_used + cooldown)
		cooldown_left = round((last_used + cooldown - world.time) / (1 SECONDS))
	var/reason = get_block_reason(ss, state, group, user)
	return list(
		"id" = id,
		"name" = name,
		"description" = description,
		"category" = category,
		"tier" = tier,
		"cost" = cost,
		"used" = used,
		"max_per_round" = max_per_round,
		"cooldown_left" = cooldown_left,
		"security_required" = get_security_name(),
		"available" = isnull(reason),
		"reason" = reason
	)

/datum/goi_asset/luxury_cigar_pack
	id = "luxury_cigar_pack"
	name = "Cigar Pack"
	description = "A sealed pack of cigars for the delegation's private use."
	cost = 2
	max_per_round = 3
	item_types = list(/obj/item/storage/fancy/cigar)
	groups = list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ)

/datum/goi_asset/premium_cigars
	id = "premium_cigars"
	name = "Premium Cigars"
	description = "Two hand-rolled premium cigars from the delegation's private reserve."
	cost = 3
	max_per_round = 2
	quantity = 2
	item_types = list(/obj/item/clothing/mask/smokable/cigarette/cigar/cohiba, /obj/item/clothing/mask/smokable/cigarette/cigar/havana)
	groups = list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ)

/datum/goi_asset/premium_liquor
	id = "premium_liquor"
	name = "Premium Liquor"
	description = "A bottle of premium liquor for client meetings and quiet evenings."
	cost = 3
	max_per_round = 2
	item_types = list(
		/obj/item/reagent_containers/food/drinks/bottle/specialwhiskey,
		/obj/item/reagent_containers/food/drinks/bottle/cognac,
		/obj/item/reagent_containers/food/drinks/bottle/champagne
	)
	groups = list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ)

/datum/goi_asset/field_ammunition
	id = "field_ammunition"
	name = "Ammunition Resupply"
	description = "Two spare magazines matching the delegation's sidearms."
	cost = 3
	max_per_round = 3
	quantity = 2
	tier = "Field Supplies"
	category = "Field Supplies"
	groups = list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ)

/datum/goi_asset/field_ammunition/get_items_for_group(group)
	switch(group)
		if(FACTION_GOC)
			return list(/obj/item/ammo_magazine/scp/usp45)
		if(FACTION_UIU)
			return list(/obj/item/ammo_magazine/scp/mk9)
		if(FACTION_MC_D)
			return list(/obj/item/ammo_magazine/c45m)
		if(FACTION_GOLDBACKER_REINZ)
			return list(/obj/item/ammo_magazine/scp/m1911)
	return item_types

/datum/goi_asset/smoke_grenade
	id = "smoke_grenade"
	name = "Smoke Grenade"
	description = "A smoke grenade for discrete movement or crowd control."
	cost = 2
	max_per_round = 3
	tier = "Field Supplies"
	category = "Field Supplies"
	item_types = list(/obj/item/grenade/smokebomb)
	groups = list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ)

/datum/goi_asset/flashbang
	id = "flashbang"
	name = "Flashbang"
	description = "A flashbang for non-lethal room clearing."
	cost = 2
	max_per_round = 3
	tier = "Field Supplies"
	category = "Field Supplies"
	item_types = list(/obj/item/grenade/flashbang)
	groups = list(FACTION_GOC, FACTION_UIU, FACTION_MC_D, FACTION_GOLDBACKER_REINZ)

/datum/goi_asset/deployment
	category = "Field Team Deployment"
	tier = "Field Team"
	cost = 8
	min_security_path = /decl/security_level/code_red
	block_delta = TRUE
	cooldown = 10 MINUTES
	max_per_round = 2
	var/max_members = 3
	var/join_window = 2 MINUTES
	var/leader_outfit = null
	var/member_outfit = null
	var/leader_id_type = null
	var/member_id_type = null
	var/leader_role = "Team Leader"
	var/member_role = "Team Member"
	var/welcome_text = ""
	var/announcement_text = ""

/datum/goi_asset/deployment/get_block_reason(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, group, mob/living/carbon/human/user)
	. = ..()
	if(.)
		return
	if(ss.has_active_deployment(group))
		return "Your group already has a field team deployment active."
	if(length(ss.active_deployments) >= ss.max_active_deployments)
		return "The maximum number of active GOI deployments has been reached."

/datum/goi_asset/deployment/deliver(datum/controller/subsystem/goi_operations/ss, datum/goi_faction_state/state, mob/living/carbon/human/user, force = FALSE)
	if(!user || !istype(user, /mob/living/carbon/human))
		return FALSE
	var/datum/goi_asset_deployment/D = new(src, state.group, user)
	if(!D.begin(ss, user, force))
		qdel(D)
		return FALSE
	return TRUE

/datum/goi_asset/deployment/goc_strike_team
	id = "goc_strike_team"
	name = "GOC Strike Team"
	description = "Request a GOC strike team to deploy to your position: one leader and up to three operatives."
	groups = list(FACTION_GOC)
	cost = 10
	max_members = 4
	leader_outfit = /decl/hierarchy/outfit/goi/goc/leader
	member_outfit = /decl/hierarchy/outfit/goi/goc/soldier
	leader_id_type = /obj/item/card/id/goc/lead
	member_id_type = /obj/item/card/id/goc
	leader_role = "GOC Strike Leader"
	member_role = "GOC Strike Operative"
	welcome_text = "Your GOC strike team has been deployed at the request of your ambassador. Assist them, neutralize parathreats, and coordinate with your leader."
	announcement_text = "A GOC strike team has been authorized for deployment on site."

/datum/goi_asset/deployment/uiu_field_team
	id = "uiu_field_team"
	name = "UIU Field Team"
	description = "Request a UIU field team to deploy to your position: one lead and up to two agents."
	groups = list(FACTION_UIU)
	cost = 8
	max_members = 3
	leader_outfit = /decl/hierarchy/outfit/goi/uiu/leader
	member_outfit = /decl/hierarchy/outfit/goi/uiu/agent
	leader_id_type = /obj/item/card/id/uiu/lead
	member_id_type = /obj/item/card/id/uiu
	leader_role = "UIU Field Team Lead"
	member_role = "UIU Field Agent"
	welcome_text = "Your UIU field team has been deployed at the request of your liaison. Secure the incident, keep it quiet, and coordinate with your team lead."
	announcement_text = "A UIU field team has been authorized for deployment on site."

/datum/goi_asset/deployment/mcd_recovery_team
	id = "mcd_recovery_team"
	name = "MC&D Recovery Team"
	description = "Request an MC&D recovery team to deploy to your position: one lead and up to two recovery agents."
	groups = list(FACTION_MC_D)
	cost = 8
	max_members = 3
	leader_outfit = /decl/hierarchy/outfit/goi/mcd/leader
	member_outfit = /decl/hierarchy/outfit/goi/mcd/agent
	leader_id_type = /obj/item/card/id/mcd/lead
	member_id_type = /obj/item/card/id/mcd
	leader_role = "MC&D Recovery Lead"
	member_role = "MC&D Recovery Agent"
	welcome_text = "Your MC&D recovery team has been deployed at the request of your liaison. Secure valuable assets, protect the delegation, and coordinate with your team lead."
	announcement_text = "An MC&D recovery team has been authorized for deployment on site."

/datum/goi_asset/deployment/gr_loss_prevention_team
	id = "gr_loss_prevention_team"
	name = "Goldbaker-Reinz Loss Prevention Team"
	description = "Request a Goldbaker-Reinz loss prevention team to deploy to your position: one lead and up to two agents."
	groups = list(FACTION_GOLDBACKER_REINZ)
	cost = 8
	max_members = 3
	leader_outfit = /decl/hierarchy/outfit/goi/gr/leader
	member_outfit = /decl/hierarchy/outfit/goi/gr/agent
	leader_id_type = /obj/item/card/id/gr/lead
	member_id_type = /obj/item/card/id/gr
	leader_role = "Goldbaker-Reinz Loss Prevention Lead"
	member_role = "Goldbaker-Reinz Loss Prevention Agent"
	welcome_text = "Your Goldbaker-Reinz loss prevention team has been deployed at the request of your liaison. Protect corporate interests, recover assets, and coordinate with your team lead."
	announcement_text = "A Goldbaker-Reinz loss prevention team has been authorized for deployment on site."
