/datum/gear/augment
	sort_category = "Augments"
	category = /datum/gear/augment
	denied_roles = list(/datum/job/classd)

// the augment type this pick spawns with the given tweak choices; a choice not saved yet counts as its default
/datum/gear/augment/proc/get_augment_type(list/metadata)
	var/datum/gear_data/gear_data = new(path)
	for(var/datum/gear_tweak/tweak in gear_tweaks)
		tweak.tweak_gear_data((metadata && metadata["[tweak]"]) || tweak.get_default(), gear_data)
	return gear_data.path

// every augment type this pick can spawn; more than one when it has a type or side choice
/datum/gear/augment/proc/get_augment_types()
	for(var/datum/gear_tweak/path/tweak in gear_tweaks)
		return list_values(tweak.valid_paths)
	return list(path)

/datum/gear/augment/minor_head
	display_name = "minor augments selection (head)"
	description = "A minor augment with no in-game effects."
	cost = 1
	path = /obj/item/organ/internal/augment/fluff/head
	flags = GEAR_HAS_SUBTYPE_SELECTION

/datum/gear/augment/minor_chest
	display_name = "minor augments selection (chest)"
	description = "A minor augment with no in-game effects."
	cost = 1
	path = /obj/item/organ/internal/augment/fluff/chest
	flags = GEAR_HAS_SUBTYPE_SELECTION

/datum/gear/augment/corrective_lenses
	display_name = "corrective lenses (head)"
	cost = 2
	path = /obj/item/organ/internal/augment/active/simple/equip/corrective_lenses

/datum/gear/augment/leukocyte_breeder
	display_name = "leukocyte breeder (chest)"
	cost = 4
	path = /obj/item/organ/internal/augment/active/leukocyte_breeder

/datum/gear/augment/glare_dampeners
	display_name = "glare dampeners (head)"
	cost = 3
	path = /obj/item/organ/internal/augment/active/simple/equip/glare_dampeners

/datum/gear/augment/integrated_health_hud
	display_name = "integrated health HUD (head)"
	cost = 4
	path = /obj/item/organ/internal/augment/active/hud/health
	allowed_roles = list(/datum/job/cmo, /datum/job/chemist, /datum/job/surgeon, /datum/job/emt, /datum/job/psychiatrist, /datum/job/medicaldoctor)

/datum/gear/augment/integrated_security_hud
	display_name = "integrated security HUD (head)"
	cost = 4
	path = /obj/item/organ/internal/augment/active/hud/security
	whitelist_department_flags = SEC

/datum/gear/augment/integrated_janitor_hud
	display_name = "integrated filth HUD (head)"
	cost = 4
	path = /obj/item/organ/internal/augment/active/hud/janitor

/datum/gear/augment/integrated_science_hud
	display_name = "integrated sciHUD (head)"
	cost = 4
	path = /obj/item/organ/internal/augment/active/hud/science

/datum/gear/augment/memory_inhibitor
	display_name = "class H amnestic implant (head)"
	description = "An implant that allows one to have control over their memories, allowing you to set a timer and remove any memories developed within it. This is most popular with the SCP foundation."
	cost = 2
	path = /obj/item/organ/internal/augment/active/memory_inhibitor

/datum/gear/augment/adaptive_binoculars
	display_name = "adaptive binoculars (head)"
	cost = 8
	path = /obj/item/organ/internal/augment/active/simple/equip/adaptive_binoculars

/datum/gear/augment/iatric_monitor
	display_name = "iatric monitor (head)"
	cost = 6
	path = /obj/item/organ/internal/augment/active/iatric_monitor

/datum/gear/augment/internal_air_system
	display_name = "internal air system (chest)"
	cost = 6
	path = /obj/item/organ/internal/augment/active/internal_air_system

/datum/gear/augment/subdermal_armor
	display_name = "subdermal armor (chest)"
	cost = 8
	path = /obj/item/organ/internal/augment/armor
	whitelist_department_flags = COM

/datum/gear/augment/muscles_left
	display_name = "mechanical muscles (left leg)"
	description = "Nanofiber tendons powered by an array of actuators increase the speed and agility of the user. They only work as a pair, so take the right leg as well."
	cost = 4
	path = /obj/item/organ/internal/augment/boost/muscle/left

/datum/gear/augment/muscles_right
	display_name = "mechanical muscles (right leg)"
	description = "Nanofiber tendons powered by an array of actuators increase the speed and agility of the user. They only work as a pair, so take the left leg as well."
	cost = 4
	path = /obj/item/organ/internal/augment/boost/muscle/right

/datum/gear/augment/engineering_toolset
	display_name = "engineering toolset (prosthetic hand)"
	cost = 6
	path = /obj/item/organ/internal/augment/active/polytool/engineer
	whitelist_department_flags = ENG | SCI

/datum/gear/augment/engineering_toolset/New()
	..()
	gear_tweaks += new /datum/gear_tweak/path(list(
		"left hand" = /obj/item/organ/internal/augment/active/polytool/engineer/left,
		"right hand" = /obj/item/organ/internal/augment/active/polytool/engineer/right
	))

/datum/gear/augment/surgical_toolset
	display_name = "surgical toolset (prosthetic hand)"
	cost = 6
	path = /obj/item/organ/internal/augment/active/polytool/surgical
	whitelist_department_flags = MED | SCI

/datum/gear/augment/surgical_toolset/New()
	..()
	gear_tweaks += new /datum/gear_tweak/path(list(
		"left hand" = /obj/item/organ/internal/augment/active/polytool/surgical/left,
		"right hand" = /obj/item/organ/internal/augment/active/polytool/surgical/right
	))

/datum/gear/augment/circuit_frame
	display_name = "integrated circuit frame (prosthetic arm)"
	description = "A DIY modular assembly, courtesy of Xion Industrial. Circuitry not included; use an augment assembly on the arm to load it."
	cost = 4
	path = /obj/item/organ/internal/augment/active/simple/circuit

/datum/gear/augment/circuit_frame/New()
	..()
	gear_tweaks += new /datum/gear_tweak/path(list(
		"left arm" = /obj/item/organ/internal/augment/active/simple/circuit/left,
		"right arm" = /obj/item/organ/internal/augment/active/simple/circuit/right
	))
