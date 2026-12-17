/obj/machinery/door/airlock
	var/tmp/access_helper_any_processed = FALSE

/obj/effect/mapping_helpers/airlock/access
	name = "airlock access helper"
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = "access_helper"
	layer = ABOVE_OBJ_LAYER

/obj/effect/mapping_helpers/airlock/access/Initialize(mapload)
	. = ..()
	if(!mapload)
		log_error("[src] spawned outside of mapload.")
		return INITIALIZE_HINT_QDEL
	return INITIALIZE_HINT_LATELOAD

/obj/effect/mapping_helpers/airlock/access/LateInitialize()
	var/obj/machinery/door/airlock/airlock = locate(/obj/machinery/door/airlock) in loc
	if(!airlock)
		log_error("[src] at [AREACOORD(src)] failed to find an airlock.")
	else
		payload(airlock)
	qdel(src)

/obj/effect/mapping_helpers/airlock/access/proc/payload(obj/machinery/door/airlock/airlock)
	return

/obj/effect/mapping_helpers/airlock/access/proc/get_access()
	return list()

/obj/effect/mapping_helpers/airlock/access/any/payload(obj/machinery/door/airlock/airlock)
	if(airlock.access_helper_any_processed)
		return
	airlock.access_helper_any_processed = TRUE

	var/list/access_list = list()
	for(var/obj/effect/mapping_helpers/airlock/access/any/helper in loc)
		access_list |= helper.get_access()

	if(access_list.len)
		airlock.req_access += list(access_list)

/obj/effect/mapping_helpers/airlock/access/any
	icon_state = "access_helper"

/obj/effect/mapping_helpers/airlock/access/any/security
	icon_state = "access_helper_sec"

/obj/effect/mapping_helpers/airlock/access/any/security/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/security/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/security/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/security/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/security/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin
	icon_state = "access_helper_adm"

/obj/effect/mapping_helpers/airlock/access/any/admin/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/general/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_GENERAL
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/thunderdome/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_THUNDER
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/medical/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_MEDICAL
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/living/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_LIVING
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/storage/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_STORAGE
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/teleporter/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_TELEPORTER
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/admin/captain/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_CAPTAIN
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/science
	icon_state = "access_helper_sci"

/obj/effect/mapping_helpers/airlock/access/any/science/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/science/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/science/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/science/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/science/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/medical
	icon_state = "access_helper_med"

/obj/effect/mapping_helpers/airlock/access/any/medical/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/medical/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/medical/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/medical/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/medical/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/engineering
	icon_state = "access_helper_eng"

/obj/effect/mapping_helpers/airlock/access/any/engineering/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/engineering/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/engineering/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/engineering/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/engineering/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/any/syndicate
	icon_state = "access_helper_syn"

/obj/effect/mapping_helpers/airlock/access/any/syndicate/general/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SYNDICATE
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/payload(obj/machinery/door/airlock/airlock)
	for(var/access in get_access())
		if(!(access in airlock.req_access))
			airlock.req_access += access

/obj/effect/mapping_helpers/airlock/access/all
	icon_state = "access_helper"

/obj/effect/mapping_helpers/airlock/access/all/security
	icon_state = "access_helper_sec"

/obj/effect/mapping_helpers/airlock/access/all/security/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/security/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/security/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/security/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/security/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SECURITY_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin
	icon_state = "access_helper_adm"

/obj/effect/mapping_helpers/airlock/access/all/admin/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ADMIN_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/general/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_GENERAL
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/thunderdome/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_THUNDER
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/medical/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_MEDICAL
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/living/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_LIVING
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/storage/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_STORAGE
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/teleporter/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_TELEPORTER
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/admin/captain/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_CENT_CAPTAIN
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/science
	icon_state = "access_helper_sci"

/obj/effect/mapping_helpers/airlock/access/all/science/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/science/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/science/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/science/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/science/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SCIENCE_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/medical
	icon_state = "access_helper_med"

/obj/effect/mapping_helpers/airlock/access/all/medical/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/medical/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/medical/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/medical/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/medical/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_MEDICAL_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/engineering
	icon_state = "access_helper_eng"

/obj/effect/mapping_helpers/airlock/access/all/engineering/level1/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL1
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/engineering/level2/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL2
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/engineering/level3/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL3
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/engineering/level4/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL4
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/engineering/level5/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_ENGINEERING_LVL5
	return access_list

/obj/effect/mapping_helpers/airlock/access/all/syndicate
	icon_state = "access_helper_syn"

/obj/effect/mapping_helpers/airlock/access/all/syndicate/general/get_access()
	var/list/access_list = ..()
	access_list += ACCESS_SYNDICATE
	return access_list
