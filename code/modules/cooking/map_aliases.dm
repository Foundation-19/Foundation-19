// TEMPORARY migration shells: existing maps still place the old kitchen machine
// paths, so these types spawn the current machines at their location and delete
// themselves on init. Map edits can replace them one for one at leisure.
// NOTE: every shell MUST call ..() in Initialize so ATOM_FLAG_INITIALIZED
// gets set before the QDEL hint fires; otherwise /atom/movable/Destroy
// crashes with "Was deleted before initalization" on every server start.
// TODO: delete this file once no map references the old cooker paths.
/obj/machinery/microwave
	name = "microwave"
	icon = 'icons/obj/cooking/cooking_machines.dmi'
	icon_state = "mw"
	density = TRUE
	anchored = TRUE

/obj/machinery/microwave/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	var/obj/machinery/appliance/cooker/microwave/M = new(T)
	M.setDir(dir)
	return INITIALIZE_HINT_QDEL

/obj/machinery/stove
	name = "stove"
	icon = 'icons/obj/cooking/cooking_machines.dmi'
	icon_state = "stove"
	density = TRUE
	anchored = TRUE

/obj/machinery/stove/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	var/obj/machinery/appliance/cooker/stove/S = new(T)
	S.setDir(dir)
	return INITIALIZE_HINT_QDEL

/obj/machinery/stove/hotplate
	name = "hot plate"
	icon_state = "stove"

/obj/machinery/cooker
	name = "cooker"
	icon = 'icons/obj/cooking/cooking_machines.dmi'
	density = TRUE
	anchored = TRUE
	var/upgrade_path

/obj/machinery/cooker/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	if (upgrade_path)
		var/obj/machinery/M = new upgrade_path(T)
		M.setDir(dir)
	return INITIALIZE_HINT_QDEL

/obj/machinery/cooker/grill
	name = "grill"
	icon_state = "grill_off"
	upgrade_path = /obj/machinery/appliance/cooker/grill

/obj/machinery/cooker/fryer
	name = "deep fryer"
	icon_state = "fryer_off"
	upgrade_path = /obj/machinery/appliance/cooker/fryer

/obj/machinery/cooker/cereal
	name = "cereal maker"
	icon_state = "cereal_off"
	upgrade_path = /obj/machinery/appliance/mixer/cereal

/obj/machinery/cooker/candy
	name = "candy machine"
	icon_state = "mixer_off"
	upgrade_path = /obj/machinery/appliance/mixer/candy

/obj/machinery/cooker/oven
	name = "oven"
	icon_state = "ovenopen"
	upgrade_path = /obj/machinery/appliance/cooker/oven
