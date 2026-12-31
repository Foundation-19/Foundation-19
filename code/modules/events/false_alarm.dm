/datum/event/false_alarm
	announceWhen = 0
	var/event_name = "an unknown anomaly"

/datum/event/false_alarm/setup()
	endWhen = rand(60, 180)

/datum/event/false_alarm/announce()
	var/list/candidates = list()
	for(var/severity in list(EVENT_LEVEL_MODERATE, EVENT_LEVEL_MAJOR))
		var/datum/event_container/EC = SSevent.event_containers[severity]
		if(!EC)
			continue
		for(var/datum/event_meta/EM in EC.available_events)
			if(EM.name == "Nothing" || EM.event_type == /datum/event/false_alarm)
				continue
			candidates += EM.name
	if(length(candidates))
		event_name = pick(candidates)
	if(prob(60))
		command_announcement.Announce("Automated sensors have detected [event_name] aboard [station_name()]. Personnel should stand by for further instructions.", "[station_name()] Sensor Array", zlevels = affecting_z)
	else
		command_announcement.Announce("Anomalous readings consistent with [event_name] have been logged aboard [station_name()]. Investigation is advised.", "[station_name()] Sensor Array", zlevels = affecting_z)

/datum/event/false_alarm/end()
	command_announcement.Announce("Error: the previous announcement regarding [event_name] appears to have been a sensor glitch. There is no cause for alarm; please return to regular duties.", "False Alarm", zlevels = affecting_z)
