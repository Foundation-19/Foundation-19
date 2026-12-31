#define CBM_STEP_CUT_OPEN "cut open"
#define CBM_STEP_FRACTURE "fracture"
#define CBM_STEP_INSTALL_AUGMENT "install augment"
#define CBM_STEP_SEAL "seal"
#define AUTOSURGEON_INFINITE -1

/obj/item/device/compact_bionic_module
	name = "compact bionic module"
	desc = "An oblong box with an irregular shape and a seam running down the center."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "compact_bionic_module"
	w_class = ITEM_SIZE_NORMAL
	origin_tech = list(TECH_DATA = 3, TECH_ESOTERIC = 3)
	var/obj/item/organ/internal/augment/loaded_augment
	var/augment_type
	var/working
	/// If not false, then installation will be instant and cause no damage; useful for admins or debugging
	var/cbm_debug = FALSE

/obj/item/device/compact_bionic_module/Initialize()
	. = ..()
	if (!isnull(augment_type))
		loaded_augment = new augment_type(src)

/obj/item/device/compact_bionic_module/examine(mob/user)
	. = ..()
	if (isobserver(user) || (user.mind && user.mind.special_role != null) || user.skill_check(SKILL_DEVICES, SKILL_MASTER))
		to_chat(user, "This is a compact bionic module - an illicit, one-use augment installer. It can be used even by individuals with no medical knowledge.")
		to_chat(user, SPAN_DANGER("This device does NOT come with its own painkillers or anesthetic. Installing without painkillers is theoretically possible, but dangerous and very traumatic."))
	// Label is keyed based on "is it safe from detection?"
	// Two Y's means it's fully hidden
	// One N means that either it can be scanned or that it can be discovered via limb inspection
	// Two N's means that it can be scanned as well as discovered through limb inspection
	if (!isnull(loaded_augment))
		to_chat(user, "A machine-printed label on the side reads \
		'[SPAN_NOTICE(uppertext(loaded_augment.name))] - [loaded_augment.known ? "N" : "Y"][loaded_augment.discoverable ? "N" : "Y"]'.")
	else
		to_chat(user, "It seems to be empty.")
	if (is_admin(user) && !user.is_stealthed())
		to_chat(user, SPAN_NOTICE("<b>ADMIN NOTICE:</b> If you'd like to make installation instant, varedit the <b>cbm_debug</b> variable to anything but 0."))

/obj/item/device/compact_bionic_module/attackby(obj/item/W, mob/living/user)
	if (isScrewdriver(W) && loaded_augment)
		return loaded_augment.attackby(W, user)
	else if (isCrowbar(W) && loaded_augment)
		user.visible_message(
			SPAN_WARNING("\The [user] starts prying out \the [loaded_augment] from \the [src]!"),
			SPAN_WARNING("You start prying out \the [loaded_augment] from \the [src]..."),
			SPAN_WARNING("You hear metal creaking.")
		)
		playsound(user, 'sounds/items/Crowbar.ogg', 50, TRUE)
		if (!do_after(user, 12 SECONDS, src, bonus_percentage = 25) || !loaded_augment)
			return
		user.visible_message(
			SPAN_WARNING("\The [user] levers \the [loaded_augment] out of \the [src]."),
			SPAN_WARNING("You permanently remove \the [src]'s [loaded_augment.name]."),
			SPAN_WARNING("You hear a clunk.")
		)
		playsound(user, 'sounds/items/Deconstruct.ogg', 50, TRUE)
		loaded_augment.forceMove(get_turf(user))
		loaded_augment = null
	..()

/obj/item/device/compact_bionic_module/attack_self(mob/living/user)
	. = ..()
	if (working)
		return
	if (!loaded_augment)
		to_chat(user, SPAN_WARNING("\The [src] has no augment, or has been used up."))
		return
	if (!ishuman(user))
		to_chat(user, SPAN_WARNING("\The [src] detects an incompatible physiology and refuses to activate."))
		return
	if (!user.buckled && !user.lying && !cbm_debug)
		to_chat(user, SPAN_WARNING("You must be buckled or lying to use the CBM."))
		return
	else
		var/mob/living/carbon/human/H = user
		var/obj/item/organ/external/affected = H.get_organ(loaded_augment.parent_organ)
		var/beep_boop = BP_IS_ROBOTIC(affected)
		if (!affected)
			to_chat (user, SPAN_WARNING("\The [src] detects no valid operation spot."))
			return
		else if(beep_boop && !(loaded_augment.augment_flags & AUGMENTATION_MECHANIC))
			to_chat(user, SPAN_WARNING("The [loaded_augment.name] cannot function within a mechanical part."))
			return
		else if (!beep_boop && !(loaded_augment.augment_flags & AUGMENTATION_ORGANIC))
			to_chat(user, SPAN_WARNING("The [loaded_augment.name] cannot function within an organic part."))
			return
		else if (affected.get_damage() >= affected.max_damage * 0.25 && !cbm_debug)
			to_chat(user, SPAN_WARNING("Your [affected.name] is too damaged to safely use a CBM on."))
			return
		else
			var/obj/item/organ/internal/I = H.internal_organs_by_name[loaded_augment.organ_tag]
			if(I && (I.parent_organ == loaded_augment.parent_organ))
				to_chat(H, SPAN_WARNING("You can only have one [loaded_augment.organ_tag]."))
				return
			operate(user, affected)

/obj/item/device/compact_bionic_module/proc/operate(mob/living/carbon/human/user, obj/item/organ/external/affected)
	if (!cbm_debug)
		working = TRUE
		to_chat(user, SPAN_WARNING("\icon[src] Commencing operation. Please remain still."))
		user.visible_message(
			SPAN_WARNING("\The [user] places \the [src] against \his [affected.name]..."),
			SPAN_DANGER("You push \the [src] against your [affected.name] and activate it...")
		)
		if (!do_after(user, 3 SECONDS, bonus_percentage = 25))
			working = FALSE
			return
		var/robot_part = BP_IS_ROBOTIC(affected)
		if (!robot_part)
			user.visible_message(
				SPAN_DANGER("\The [src] whirrs and begins slicing open \the [user]'s [affected.name]!"),
				SPAN_DANGER("\The [src] viciously cuts open your [affected.name] and starts operating on it!")
			)
			user.custom_pain("Your [affected.name] feels like it's being torn apart!", 160) // Massive pain because of the trauma of installation
		else
			user.visible_message(
				SPAN_DANGER("\The [src] whirrs and begins operating on \the [user]'s [affected.name]!"),
				SPAN_DANGER("\The [src] pries open your [affected.name] and starts rooting through its components.")
			)
			playsound(user, 'sounds/items/electronic_assembly_emptying.ogg', 50, TRUE)
		affected.createwound(CUT, affected.min_broken_damage / 2, 1)
		affected.clamp_organ()
		affected.open_incision()
		affected.fracture()
		if (!do_after(user, 10 SECONDS, bonus_percentage = 25))
			working = FALSE
			to_chat(user, SPAN_WARNING("\The [src] falls away from your [affected.name], leaving behind a mangled mess."))
			return
		user.visible_message(
			SPAN_WARNING("\The [src] inserts something into \the [user]'s [affected.name]!"),
			SPAN_WARNING("\The [src] starts installing \the [loaded_augment] into your [affected.name]!")
		)
		if (!robot_part)
			user.custom_pain("You feel something moving around inside your [affected.name]!", 160)
			playsound(user, 'sounds/effects/squelch1.ogg', 25, TRUE)
		else
			playsound(user, 'sounds/items/jaws_pry.ogg', 50, TRUE)
		if (!do_after(user, 10 SECONDS, bonus_percentage = 25))
			working = FALSE
			to_chat(user, SPAN_WARNING("\The [src] falls away from your [affected.name], leaving behind a mangled mess."))
			return
	loaded_augment.forceMove(user)
	loaded_augment.replaced(user, affected)
	loaded_augment = null
	if (!cbm_debug)
		to_chat(user, SPAN_WARNING("\The [src] seals up your [affected.name] and powers down."))
		affected.status &= ~ORGAN_BROKEN
		affected.stage = 0
		affected.update_wounds()
		var/datum/wound/W = affected.get_incision()
		if(istype(W))
			W.close()
		if(affected.clamped())
			affected.remove_clamps()
		affected.update_wounds()
	to_chat(user, SPAN_WARNING("\icon[src] Operation complete."))
	playsound(src, 'sounds/machines/ping.ogg', 50, FALSE)
	working = FALSE



/obj/item/device/compact_bionic_module/iatric_monitor
	augment_type = /obj/item/organ/internal/augment/active/iatric_monitor/hidden

/obj/item/device/compact_bionic_module/wrist_blade
	augment_type = /obj/item/organ/internal/augment/active/simple/wrist_blade

/obj/item/device/compact_bionic_module/popout_shotgun
	augment_type = /obj/item/organ/internal/augment/active/simple/popout_shotgun

/obj/item/device/compact_bionic_module/nerve_dampeners
	augment_type = /obj/item/organ/internal/augment/active/nerve_dampeners

/obj/item/device/compact_bionic_module/internal_air_system
	augment_type = /obj/item/organ/internal/augment/active/internal_air_system/hidden

/obj/item/device/compact_bionic_module/adaptive_binoculars
	augment_type = /obj/item/organ/internal/augment/active/simple/equip/adaptive_binoculars/hidden

/obj/item/device/compact_bionic_module/engineering_toolset
	augment_type = /obj/item/organ/internal/augment/active/polytool/engineer

/obj/item/autosurgeon
	name = "autosurgeon"
	desc = "A device that automatically inserts an organ or augment into the user without the hassle of extensive surgery. It has a slot for loading an organ and a screwdriver slot for removing accidentally added items."
	icon = 'icons/obj/device.dmi'
	icon_state = "implant"
	w_class = ITEM_SIZE_SMALL
	origin_tech = list(TECH_BIO = 4, TECH_ENGINEERING = 3)
	var/uses = AUTOSURGEON_INFINITE
	/// Accepted organ type path when loading the device.
	var/organ_type = /obj/item/organ/internal
	/// Organ type spawned inside the device on Initialize.
	var/starting_organ = null
	/// Time multiplier for applying the device to another person.
	var/surgery_speed = 1
	var/obj/item/organ/internal/storedorgan

/obj/item/autosurgeon/Initialize()
	. = ..()
	if(starting_organ)
		load_organ(new starting_organ(src))

/obj/item/autosurgeon/examine(mob/user, distance)
	. = ..()
	if(distance > 1)
		return
	if(storedorgan)
		to_chat(user, SPAN_NOTICE("It currently contains \the [storedorgan]."))
	else if(uses)
		to_chat(user, SPAN_NOTICE("It is empty."))
	else
		to_chat(user, SPAN_NOTICE("It looks like it has been used up."))

/obj/item/autosurgeon/proc/load_organ(obj/item/organ/internal/organ)
	storedorgan = organ
	organ.forceMove(src)
	name = "[initial(name)] ([organ.name])"

/obj/item/autosurgeon/proc/use_autosurgeon()
	storedorgan = null
	name = initial(name)
	if(uses != AUTOSURGEON_INFINITE)
		uses--
	if(!uses)
		desc = "[initial(desc)] Looks like it's been used up."

/obj/item/autosurgeon/proc/can_install(mob/living/carbon/human/target, mob/living/user)
	if(!istype(target))
		return FALSE
	if(!uses)
		if(user)
			to_chat(user, SPAN_WARNING("\The [src] has already been used up."))
		return FALSE
	if(!storedorgan)
		if(user)
			to_chat(user, SPAN_WARNING("\The [src] currently has no organ stored."))
		return FALSE
	if(storedorgan.status & ORGAN_CUT_AWAY)
		if(user)
			to_chat(user, SPAN_WARNING("\The [storedorgan] is severed and cannot be installed."))
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(storedorgan.parent_organ)
	if(!affected)
		if(user)
			to_chat(user, SPAN_WARNING("\The [target] has no suitable location for \the [storedorgan]."))
		return FALSE
	var/obj/item/organ/internal/existing = target.internal_organs_by_name[storedorgan.organ_tag]
	if(existing && existing.parent_organ == storedorgan.parent_organ)
		if(user)
			to_chat(user, SPAN_WARNING("\The [target] already has \a [existing]."))
		return FALSE
	if(istype(storedorgan, /obj/item/organ/internal/augment))
		var/obj/item/organ/internal/augment/A = storedorgan
		if(BP_IS_ROBOTIC(affected) && !(A.augment_flags & AUGMENTATION_MECHANIC))
			if(user)
				to_chat(user, SPAN_WARNING("\The [storedorgan] cannot function within a mechanical part."))
			return FALSE
		if(!BP_IS_ROBOTIC(affected) && !(A.augment_flags & AUGMENTATION_ORGANIC))
			if(user)
				to_chat(user, SPAN_WARNING("\The [storedorgan] cannot function within an organic part."))
			return FALSE
	if(BP_IS_ROBOTIC(storedorgan) && (target.species.spawn_flags & SPECIES_NO_ROBOTIC_INTERNAL_ORGANS))
		if(user)
			to_chat(user, SPAN_WARNING("\The [target]'s biology rejects \the [storedorgan]."))
		return FALSE
	return TRUE

/obj/item/autosurgeon/proc/use_on_target(mob/living/user, mob/living/carbon/human/target)
	if(!can_install(target, user))
		return FALSE
	var/obj/item/organ/external/affected = target.get_organ(storedorgan.parent_organ)
	var/obj/item/organ/internal/organ = storedorgan
	storedorgan = null
	organ.replaced(target, affected)
	if(organ.owner != target)
		storedorgan = organ
		organ.forceMove(src)
		if(user)
			to_chat(user, SPAN_WARNING("\The [organ] fails to integrate with \the [target]."))
		return FALSE
	use_autosurgeon()
	return TRUE

/obj/item/autosurgeon/attack_self(mob/living/user)
	if(!ishuman(user))
		to_chat(user, SPAN_WARNING("Only humans can use \the [src]."))
		return
	var/mob/living/carbon/human/H = user
	if(!use_on_target(user, H))
		return
	user.visible_message(
		SPAN_NOTICE("[user] presses a button on \the [src], and you hear a short mechanical noise."),
		SPAN_NOTICE("You feel a sharp sting as \the [src] plunges into your body.")
	)
	playsound(get_turf(user), 'sounds/weapons/circsawhit.ogg', 50, TRUE)

/obj/item/autosurgeon/attack(mob/living/M, mob/living/user, target_zone)
	if(!ishuman(M) || M == user)
		return ..()
	var/mob/living/carbon/human/target = M
	if(!can_install(target, user))
		return TRUE
	user.visible_message(
		SPAN_NOTICE("[user] prepares to use \the [src] on \the [target]."),
		SPAN_NOTICE("You begin preparing to use \the [src] on \the [target]."),
		exclude_mobs = target == user ? null : list(target)
	)
	if(target != user)
		target.show_message(SPAN_NOTICE("[user] prepares to use \the [src] on you."), VISIBLE_MESSAGE)
	if(!do_after(user, 8 SECONDS * surgery_speed, target, bonus_percentage = 25))
		return TRUE
	if(!use_on_target(user, target))
		return TRUE
	user.visible_message(
		SPAN_NOTICE("[user] presses a button on \the [src], and you hear a short mechanical noise."),
		SPAN_NOTICE("You press a button on \the [src] as it plunges into \the [target]'s body.")
	)
	to_chat(target, SPAN_NOTICE("You feel a sharp sting as something plunges into your body!"))
	playsound(get_turf(user), 'sounds/weapons/circsawhit.ogg', 50, TRUE)
	return TRUE

/obj/item/autosurgeon/attackby(obj/item/weapon, mob/user)
	if(istype(weapon, organ_type))
		if(storedorgan)
			to_chat(user, SPAN_WARNING("\The [src] already has an organ stored."))
			return TRUE
		if(!uses)
			to_chat(user, SPAN_WARNING("\The [src] has already been used up."))
			return TRUE
		if(!user.unEquip(weapon, src))
			return TRUE
		load_organ(weapon)
		to_chat(user, SPAN_NOTICE("You insert \the [weapon] into \the [src]."))
		return TRUE
	if(isScrewdriver(weapon))
		if(!storedorgan)
			to_chat(user, SPAN_WARNING("There's no organ in \the [src] for you to remove."))
			return TRUE
		var/obj/item/organ/internal/removed_organ = storedorgan
		removed_organ.forceMove(user.drop_location())
		to_chat(user, SPAN_NOTICE("You remove \the [removed_organ] from \the [src]."))
		playsound(src, 'sounds/items/Screwdriver.ogg', 50, TRUE)
		use_autosurgeon()
		return TRUE
	return ..()

/obj/item/autosurgeon/medical_hud
	name = "medical autosurgeon"
	desc = "A single use autosurgeon that contains a medical heads-up display augment. A screwdriver can be used to remove it, but the augment can't be placed back in."
	uses = 1
	starting_organ = /obj/item/organ/internal/augment/active/hud/health

/obj/item/autosurgeon/syndicate
	name = "suspicious autosurgeon"
	desc = "A device that automatically inserts an augment or organ into the user without the hassle of extensive surgery. It has a slot for loading an organ and a screwdriver slot for removing accidentally added items."
	surgery_speed = 0.75

/obj/item/autosurgeon/syndicate/wrist_blade
	name = "suspicious wrist blade autosurgeon"
	desc = "A single use autosurgeon that contains a concealed wrist blade augment. A screwdriver can be used to remove it, but the augment can't be placed back in."
	uses = 1
	starting_organ = /obj/item/organ/internal/augment/active/simple/wrist_blade

/obj/item/autosurgeon/syndicate/popout_shotgun
	name = "suspicious pop-out shotgun autosurgeon"
	desc = "A single use autosurgeon that contains a pop-out shotgun augment. A screwdriver can be used to remove it, but the augment can't be placed back in."
	uses = 1
	starting_organ = /obj/item/organ/internal/augment/active/simple/popout_shotgun

/obj/item/autosurgeon/syndicate/nerve_dampeners
	name = "suspicious nerve dampener autosurgeon"
	starting_organ = /obj/item/organ/internal/augment/active/nerve_dampeners

#undef AUTOSURGEON_INFINITE
#undef CBM_STEP_CUT_OPEN
#undef CBM_STEP_FRACTURE
#undef CBM_STEP_INSTALL_AUGMENT
#undef CBM_STEP_SEAL
