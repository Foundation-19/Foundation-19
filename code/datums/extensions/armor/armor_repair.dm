// field repairs for armor that wears down; every repair lowers how far the item can be restored
/decl/armor_repair
	/// Shown to the player when they hold the wrong thing.
	var/name
	/// What has to be in hand.
	var/tool_type
	/// Which ARMOR_MATERIAL_* this works on, null for all of them.
	var/armor_material
	/// Stack units or welding fuel spent on one repair, 0 for things that don't run out.
	var/cost = 1
	/// Share of the full integrity one repair gives back.
	var/restored = 0.1
	/// Integrity the limit loses for each point given back, before the construction skill.
	var/limit_loss = 0.5
	/// Share of the full integrity one repair adds to the limit.
	var/limit_restored = 0
	/// How long one repair takes.
	var/repair_time = 3 SECONDS
	/// Played when the repair is done.
	var/repair_sound = 'sounds/items/Deconstruct.ogg'

/decl/armor_repair/polymer
	name = "plastic sheets"
	tool_type = /obj/item/stack/material/plastic
	armor_material = ARMOR_MATERIAL_SOFT

/decl/armor_repair/tape
	name = "duct tape"
	tool_type = /obj/item/tape_roll
	armor_material = ARMOR_MATERIAL_SOFT
	cost = 0
	restored = 0.05
	limit_loss = 1
	repair_sound = 'sounds/effects/tape.ogg'

/decl/armor_repair/steel
	name = "steel sheets"
	tool_type = /obj/item/stack/material/steel
	armor_material = ARMOR_MATERIAL_METAL

/decl/armor_repair/plasteel
	name = "plasteel sheets"
	tool_type = /obj/item/stack/material/plasteel
	armor_material = ARMOR_MATERIAL_METAL
	limit_loss = 0.25

/decl/armor_repair/welder
	name = "a lit welding tool"
	tool_type = /obj/item/weldingtool
	armor_material = ARMOR_MATERIAL_METAL
	cost = 5
	restored = 0.05
	repair_sound = 'sounds/items/Welder.ogg'

// the only fix for ceramic
/decl/armor_repair/nanopaste
	name = "nanopaste"
	tool_type = /obj/item/stack/nanopaste
	cost = 5
	restored = 0.2
	limit_loss = 0
	limit_restored = 0.05
	repair_time = 5 SECONDS

/decl/armor_repair/proc/check_tool(obj/item/tool, mob/living/user)
	if(istype(tool, /obj/item/stack))
		var/obj/item/stack/stack = tool
		if(!stack.can_use(cost))
			to_chat(user, SPAN_WARNING("You need [cost] units of \the [tool] for this."))
			return FALSE
	else if(istype(tool, /obj/item/weldingtool))
		var/obj/item/weldingtool/welder = tool
		if(!welder.isOn())
			to_chat(user, SPAN_WARNING("\The [welder] has to be lit."))
			return FALSE
	return TRUE

/decl/armor_repair/proc/spend_tool(obj/item/tool, mob/living/user)
	if(istype(tool, /obj/item/stack))
		var/obj/item/stack/stack = tool
		return stack.use(cost)
	if(istype(tool, /obj/item/weldingtool))
		var/obj/item/weldingtool/welder = tool
		return welder.remove_fuel(cost, user)
	return TRUE

// what one repair would do; list(integrity given back, limit afterwards)
/datum/extension/armor/ablative/integrity/proc/get_repair_result(decl/armor_repair/repair, skill = SKILL_TRAINED)
	var/loss = repair.limit_loss * (1 + (SKILL_TRAINED - skill) * ARMOR_REPAIR_SKILL_STEP)
	var/limit = min(max_integrity, integrity_limit + repair.limit_restored * max_integrity)
	var/given = clamp((limit - integrity) / (1 + loss), 0, repair.restored * max_integrity)
	return list(given, limit - given * loss)

// anything under a point of integrity isn't worth the material
/datum/extension/armor/ablative/integrity/proc/can_repair(decl/armor_repair/repair, skill = SKILL_TRAINED)
	var/list/result = get_repair_result(repair, skill)
	return result[1] >= 1 || result[2] - integrity_limit >= 1

/datum/extension/armor/ablative/integrity/proc/apply_repair(decl/armor_repair/repair, skill = SKILL_TRAINED)
	var/list/result = get_repair_result(repair, skill)
	set_integrity(integrity + result[1])
	integrity_limit = result[2]
	hit_roll = 1

// the worn down armor a click should repair; the piece over the aimed limb comes first
/obj/item/clothing/proc/get_repairable_armor(mob/living/carbon/human/user)
	RETURN_TYPE(/datum/extension/armor/ablative/integrity)
	var/obj/item/organ/external/limb = istype(user) ? user.get_organ(check_zone(user.zone_sel?.selecting)) : null
	for(var/obj/item/clothing/piece in (list(src) + accessories))
		var/datum/extension/armor/ablative/integrity/armor_datum = get_extension(piece, /datum/extension/armor)
		if(!istype(armor_datum) || armor_datum.integrity >= armor_datum.max_integrity)
			continue
		if(limb && (piece.body_parts_covered & limb.body_part))
			return armor_datum
		if(!.)
			. = armor_datum

// TRUE when a repair was started; anything else lets the click go on, so tape can still be put in a pocket
/obj/item/clothing/proc/try_repair_armor(obj/item/tool, mob/living/user)
	if(!isliving(user) || istype(loc, /obj/item/clothing)) // attached pieces are handled by the suit they are on
		return FALSE
	var/decl/armor_repair/repair
	var/list/all_repairs = decls_repository.get_decls_of_subtype(/decl/armor_repair)
	for(var/repair_type in all_repairs)
		var/decl/armor_repair/candidate = all_repairs[repair_type]
		if(istype(tool, candidate.tool_type))
			repair = candidate
			break
	if(!repair)
		return FALSE
	var/datum/extension/armor/ablative/integrity/armor_datum = get_repairable_armor(user)
	if(!armor_datum)
		return FALSE

	var/obj/item/clothing/piece = armor_datum.holder
	if(repair.armor_material && repair.armor_material != piece.armor_material)
		var/list/fitting = list()
		for(var/repair_type in all_repairs)
			var/decl/armor_repair/candidate = all_repairs[repair_type]
			if(!candidate.armor_material || candidate.armor_material == piece.armor_material)
				fitting += candidate.name
		to_chat(user, SPAN_WARNING("\The [tool] won't fix \the [piece]. It takes [english_list(fitting, and_text = " or ")]."))
		return FALSE

	var/skill = user.get_skill_value(SKILL_CONSTRUCTION)
	if(!armor_datum.can_repair(repair, skill))
		to_chat(user, SPAN_WARNING("\The [piece] can't be patched up any further with \the [tool]."))
		return FALSE
	if(!repair.check_tool(tool, user))
		return FALSE

	. = TRUE
	user.visible_message(SPAN_NOTICE("\The [user] starts patching up \the [piece] with \the [tool]."), SPAN_NOTICE("You start patching up \the [piece] with \the [tool]."))
	if(!do_after(user, repair.repair_time, piece) || !Adjacent(user) || !armor_datum.can_repair(repair, skill) || !repair.spend_tool(tool, user))
		return
	armor_datum.apply_repair(repair, skill)
	playsound(src, repair.repair_sound, 50, TRUE)
	to_chat(user, SPAN_NOTICE("You patch up \the [piece]. It can be restored to [round(100 * armor_datum.integrity_limit / armor_datum.max_integrity)]% at most now."))
