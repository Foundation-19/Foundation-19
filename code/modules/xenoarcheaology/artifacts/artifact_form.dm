/obj/item/paper/artifact_form
	name = "artifact analysis form"
	desc = "A standardized form for classifying anomalous artifacts, with a strip of adhesive on the back."
	show_title = FALSE
	var/artifact_origin = ""
	var/artifact_type = ""
	var/artifact_triggers = ""
	var/artifact_faults = ""
	var/artifact_details = ""
	var/list/crossed = list()
	var/last_analysis = 0
	var/last_analysis_errors = ""
	var/weakref/attached_artifact

/obj/item/paper/artifact_form/Destroy()
	detach_from_artifact()
	return ..()

/obj/item/paper/artifact_form/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/pen))
		add_fingerprint(user)
		tgui_interact(user)
		return TRUE
	return ..()

/obj/item/paper/artifact_form/attack_self(mob/living/user)
	if(user.a_intent == I_HURT)
		return ..()
	tgui_interact(user)
	return TRUE

/obj/item/paper/artifact_form/proc/resolve_artifact()
	if(!attached_artifact)
		return null
	var/obj/machinery/anomalous_artifact/O = attached_artifact.resolve()
	if(!istype(O))
		attached_artifact = null
		return null
	return O

/obj/item/paper/artifact_form/proc/attach_to_artifact(obj/machinery/anomalous_artifact/O, mob/user)
	if(!O || !user)
		return FALSE
	if(resolve_artifact() == O)
		to_chat(user, SPAN_NOTICE("\The [src] is already attached to \the [O]."))
		return FALSE
	if(resolve_artifact())
		detach_from_artifact()
	attached_artifact = weakref(O)
	O.attached_form = weakref(src)
	user.visible_message(
		SPAN_NOTICE("\The [user] sticks \the [src] onto \the [O]."),
		SPAN_NOTICE("You stick \the [src] onto \the [O]."))
	check_artifact_vars()
	return TRUE

/obj/item/paper/artifact_form/proc/detach_from_artifact()
	var/obj/machinery/anomalous_artifact/O = resolve_artifact()
	if(O)
		O.attached_form = null
	attached_artifact = null

/obj/item/paper/artifact_form/proc/trigger_required(datum/artifact_core/A)
	if(!A || A.automatic_activation)
		return FALSE
	if(length(A.triggers))
		return TRUE
	return A.max_triggers > 0

/obj/item/paper/artifact_form/proc/check_artifact_vars()
	var/obj/machinery/anomalous_artifact/O = resolve_artifact()
	last_analysis = 0
	last_analysis_errors = ""
	if(!O || !O.artifact_core)
		return FALSE
	var/datum/artifact_core/A = O.artifact_core
	var/list/errors = list()
	if(A.origin && A.origin.type_name == artifact_origin)
		last_analysis++
	else
		errors += "origin"
	if(A.type_name == artifact_type)
		last_analysis++
	else
		errors += "type"
	if(trigger_required(A))
		var/matched_trigger = FALSE
		for(var/datum/artifact_core_trigger/T in A.triggers)
			if(T.type_name == artifact_triggers)
				matched_trigger = TRUE
				break
		if(matched_trigger)
			last_analysis++
		else
			errors += "trigger"
	else
		last_analysis++
	last_analysis_errors = errors.Join(", ")
	if(artifact_origin)
		for(var/origin_key in GLOB.artifact_core_origins)
			var/datum/artifact_core_origin/OR = get_artifact_core_origin(origin_key)
			if(!OR || OR.type_name != artifact_origin)
				continue
			if(!A.used_names[artifact_origin])
				A.used_names[artifact_origin] = OR.generate_name()
			O.SetName(A.used_names[artifact_origin])
			break
	return last_analysis

/obj/item/paper/artifact_form/tgui_interact(mob/user, datum/tgui/ui)
	if(isclient(user))
		var/client/C = user
		user = C.mob
	if(!user)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ArtifactForm", name)
		ui.open()

/obj/item/paper/artifact_form/tgui_data(mob/user)
	var/list/data = list()
	var/obj/machinery/anomalous_artifact/O = resolve_artifact()
	var/obj/item/active = user ? user.get_active_hand() : null
	data["origins"] = get_artifact_core_origin_names()
	data["types"] = get_artifact_core_type_names()
	data["triggers"] = get_artifact_core_trigger_names()
	data["artifact_origin"] = artifact_origin
	data["artifact_type"] = artifact_type
	data["artifact_triggers"] = artifact_triggers
	data["artifact_faults"] = artifact_faults
	data["artifact_details"] = artifact_details
	data["crossed"] = crossed
	data["has_pen"] = isghost(user) || istype(active, /obj/item/pen)
	data["attached"] = O ? TRUE : FALSE
	data["attached_name"] = O ? O.name : ""
	data["last_analysis"] = last_analysis
	data["last_analysis_errors"] = last_analysis_errors
	return data

/obj/item/paper/artifact_form/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	var/mob/user = usr
	if(!user)
		return TRUE
	var/obj/item/active = user.get_active_hand()
	if(!isghost(user) && !istype(active, /obj/item/pen))
		to_chat(user, SPAN_WARNING("You need a pen to write on \the [src]."))
		return TRUE
	switch(action)
		if("origin")
			var/new_origin = params["value"]
			if(!(new_origin in get_artifact_core_origin_names()))
				return TRUE
			if(artifact_origin == new_origin)
				artifact_origin = ""
				crossed += new_origin
			else
				crossed -= new_origin
				artifact_origin = new_origin
		if("type")
			var/new_type = params["value"]
			if(!(new_type in get_artifact_core_type_names()))
				return TRUE
			if(artifact_type == new_type)
				artifact_type = ""
				crossed += new_type
			else
				crossed -= new_type
				artifact_type = new_type
		if("trigger")
			var/new_trigger = params["value"]
			if(!(new_trigger in get_artifact_core_trigger_names()))
				return TRUE
			if(artifact_triggers == new_trigger)
				artifact_triggers = ""
				crossed += new_trigger
			else
				crossed -= new_trigger
				artifact_triggers = new_trigger
		if("fault")
			artifact_faults = sanitize(params["value"], MAX_PAPER_MESSAGE_LEN)
		if("detail")
			artifact_details = sanitize(params["value"], MAX_PAPER_MESSAGE_LEN)
		if("detach")
			detach_from_artifact()
		else
			return FALSE
	add_fingerprint(user)
	check_artifact_vars()
	return TRUE
