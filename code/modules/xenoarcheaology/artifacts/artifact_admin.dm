/client/proc/spawn_artifact()
	set name = "Spawn Anomalous Artifact"
	set category = "Admin"
	set desc = "Spawn a new anomalous artifact at your location."
	if(!check_rights(R_ADMIN) || !mob)
		return
	var/turf/T = get_turf(mob)
	if(!T)
		return
	var/type_choice = tgui_input_list(mob, "Choose an artifact type:", "Spawn Anomalous Artifact", list("Random") + get_artifact_core_type_names())
	if(!type_choice)
		return
	var/origin_choice = tgui_input_list(mob, "Choose an artifact origin:", "Spawn Anomalous Artifact", list("Random") + get_artifact_core_origin_names())
	if(!origin_choice)
		return
	var/force_type = null
	if(type_choice != "Random")
		for(var/core_type in subtypesof(/datum/artifact_core))
			if(initial(core_type:type_name) == type_choice)
				force_type = core_type
				break
	var/force_origin = null
	if(origin_choice != "Random")
		for(var/origin_key in GLOB.artifact_core_origins)
			var/datum/artifact_core_origin/OR = get_artifact_core_origin(origin_key)
			if(OR && OR.type_name == origin_choice)
				force_origin = origin_key
				break
	var/obj/machinery/anomalous_artifact/A = spawn_anomalous_artifact(T, force_origin, force_type)
	if(!A)
		to_chat(mob, SPAN_WARNING("Failed to spawn an artifact."))
		return
	var/datum/artifact_core/AC = A.artifact_core
	var/type_label = AC ? AC.type_name : "unknown"
	log_and_message_staff("ARTIFACT: [ckey] spawned [type_label] at [A.x],[A.y],[A.z] ([origin_choice]).")
	to_chat(mob, SPAN_NOTICE("Spawned [A.name] ([type_label], origin [origin_choice] at [A.x],[A.y],[A.z])."))

/client/proc/artifact_controller()
	set name = "Artifact Controller"
	set category = "Admin"
	set desc = "Inspect and manipulate anomalous artifacts in the world."
	if(!check_rights(R_ADMIN) || !mob)
		return
	while(TRUE)
		var/list/entries = list()
		var/list/artifact_map = list()
		for(var/obj/machinery/anomalous_artifact/A in GLOB.anomalous_artifacts)
			if(QDELETED(A))
				continue
			var/datum/artifact_core/AC = A.artifact_core
			var/type_part = ""
			if(AC)
				type_part = " ([AC.type_name])"
			var/active_part = ""
			if(AC && AC.activated)
				active_part = " - ACTIVE"
			var/label = "[A.name][type_part] at [A.x],[A.y],[A.z][active_part]"
			if(artifact_map[label])
				label = "[label] ([REF(A)])"
			entries += label
			artifact_map[label] = A
		if(!length(entries))
			to_chat(mob, SPAN_NOTICE("No anomalous artifacts exist."))
			return
		entries += "Cancel"
		var/choice = tgui_input_list(mob, "Select an artifact:", "Artifact Controller", entries)
		if(!choice || choice == "Cancel")
			return
		var/obj/machinery/anomalous_artifact/A = artifact_map[choice]
		if(!A || QDELETED(A))
			continue
		handle_artifact_action(A)

/client/proc/handle_artifact_action(obj/machinery/anomalous_artifact/A)
	var/list/actions = list("View Details", "Activate", "Deactivate", "Damage 25", "Destroy", "Teleport To Me", "Spawn Analysis Form", "Cancel")
	var/action = tgui_input_list(mob, "Action on [A.name]:", "Artifact Controller", actions)
	if(!action || action == "Cancel")
		return
	log_and_message_staff("ARTIFACT: [ckey] used Artifact Controller action '[action]' on [A.name] at [A.x],[A.y],[A.z].")
	switch(action)
		if("View Details")
			var/datum/artifact_core/AC = A.artifact_core
			if(!AC)
				to_chat(mob, SPAN_NOTICE("\The [A] has no artifact datum."))
				return
			var/catalogued = AC.internal_name ? AC.internal_name : "uncatalogued"
			var/origin_label = AC.origin ? AC.origin.type_name : "unknown"
			var/origin_key_label = AC.origin ? AC.origin.name : "?"
			var/apparent_label = AC.apparent_origin ? AC.apparent_origin.type_name : "unknown"
			var/active_label = AC.activated ? "yes" : "no"
			var/auto_label = AC.automatic_activation ? "yes" : "no"
			var/out = "<b>Artifact details:</b> [AC.type_name] ([catalogued])<br>"
			out += "True origin: [origin_label] ([origin_key_label]); apparent: [apparent_label]<br>"
			out += "Health: [AC.health]/[AC.max_health]; activated: [active_label]; automatic: [auto_label]<br>"
			out += "Triggers: "
			if(length(AC.triggers))
				var/list/trigger_names = list()
				for(var/datum/artifact_core_trigger/T in AC.triggers)
					var/amount_label = T.do_amount_check ? " [T.stimulus_amount]" : ""
					trigger_names += "[T.type_name] ([T.stimulus_required], [T.stimulus_type][amount_label])"
				out += trigger_names.Join("; ")
			else
				out += "none"
			out += "<br>Faults: "
			if(length(AC.faults))
				var/list/fault_names = list()
				for(var/datum/artifact_core_fault/F in AC.faults)
					fault_names += F.type_name
				out += fault_names.Join("; ")
			else
				out += "none"
			to_chat(mob, SPAN_NOTICE(out))
		if("Activate")
			var/was_active = A.artifact_core && A.artifact_core.activated
			A.artifact_activate()
			if(A.artifact_core && A.artifact_core.activated && !was_active)
				to_chat(mob, SPAN_NOTICE("\The [A] is now active."))
			else if(!was_active)
				to_chat(mob, SPAN_WARNING("\The [A] refused to activate (no trigger, on cooldown, or already active)."))
		if("Deactivate")
			A.artifact_deactivate()
			to_chat(mob, SPAN_NOTICE("\The [A] has been deactivated."))
		if("Damage 25")
			A.artifact_take_damage(25)
			if(!QDELETED(A))
				to_chat(mob, SPAN_NOTICE("\The [A] has been damaged. Remaining integrity: [A.artifact_core ? A.artifact_core.health : 0]."))
		if("Destroy")
			if(!QDELETED(A))
				A.artifact_destroyed()
			to_chat(mob, SPAN_NOTICE("\The [A] has been destroyed."))
		if("Teleport To Me")
			var/turf/T = get_turf(mob)
			if(T && !QDELETED(A))
				A.anchored = FALSE
				A.forceMove(T)
				to_chat(mob, SPAN_NOTICE("\The [A] has been moved to your location."))
		if("Spawn Analysis Form")
			var/turf/T = get_turf(A)
			if(T)
				new /obj/item/paper/artifact_form(T)
				to_chat(mob, SPAN_NOTICE("Spawned an artifact analysis form at [A.x],[A.y],[A.z]."))
