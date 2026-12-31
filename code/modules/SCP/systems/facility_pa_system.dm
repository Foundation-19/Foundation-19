SUBSYSTEM_DEF(facility_pa)
	name = "Facility PA"
	wait = 1 MINUTES
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME

	var/announcement_cooldown = 0
	var/announcement_cooldown_time = 30 SECONDS
	var/last_announcement = ""
	var/announcement_count = 0
	var/next_auto_announce = 0

var/list/foundation_quotes = list(
	"Per Site Directive 4-12, all personnel must display valid identification at all times. Non-compliance will be noted.",
	"Class-D personnel are advised that unauthorized movement beyond designated zones constitutes grounds for termination, effective immediately and without appeal.",
	"Containment maintenance crews are to report to their nearest zone checkpoint for scheduled inspection. Please bring Form 27-B.",
	"Photography within containment zones requires Level 4 authorization. Unapproved images will be confiscated and the photographer reassigned.",
	"All anomaly test proposals must clear Ethics Committee review prior to approval. Submissions made after the fact will not be reviewed.",
	"Personnel experiencing unusual sounds, sights, or thoughts are required to notify their assigned psychological liaison within one shift.",
	"Eyewash and decontamination stations are located at every zone checkpoint. Familiarity with their locations is a condition of employment.",
	"A scheduled fire-suppression systems test will take place within the hour. Audible chimes are anticipated and do not warrant a report.",
	"Secure. Contain. Protect. This reminder is issued in accordance with Foundation charter.",
	"Any object or entity observed in a location where it should not be present is not to be acknowledged. Report to the nearest checkpoint and file an incident summary.",
	"SCP-173 chambers remain under continuous observation. Maintaining line of sight is mandatory. Lapses are subject to disciplinary review.",
	"Personnel who believe they are being observed are advised that this is expected and consistent with policy. Please resume assigned duties.",
	"Any personnel experiencing deja vu during this announcement should report to Medical. This is a routine notification and has been issued previously.",
	"Direct viewing of the mural is not recommended. Please proceed to your assigned station at your earliest convenience.",
	"The walls are not listening. This has been reviewed and confirmed. Continue working.",
	"This is a routine reminder. There is nothing behind you. Per policy, no further action is required. Continue working.",
	"We die in the dark so that you may live in the light. Condolence forms are available on request.",
	"The Foundation stands between the normal and the impossible. Staff are reminded that this is a full-time responsibility.",
	"No anomaly escapes. No secret leaks. Violations of either will be addressed through the appropriate channels.",
	"In the dark, we hold the line. Shift handover procedures remain in effect.",
	"Certain matters must remain contained so that others may sleep. Questions should be directed to your department head, in writing.",
	"Order is maintained one chamber at a time. Please do not skip ahead.",
	"Vigilance is the price of an ordinary world. Payment is due daily.",
	"Anomalies do not rest. Neither do we. Overtime requests will be reviewed in due course."
)

/datum/controller/subsystem/facility_pa/Initialize()
	. = ..()
	next_auto_announce = world.time + rand(10, 15) MINUTES

/datum/controller/subsystem/facility_pa/fire()
	if(world.time < next_auto_announce)
		return
	if(world.time < announcement_cooldown)
		return
	if(announce_automated())
		next_auto_announce = world.time + rand(10, 15) MINUTES

/datum/controller/subsystem/facility_pa/proc/get_random_quote()
	if(!length(foundation_quotes))
		return null
	return pick(foundation_quotes)

/datum/controller/subsystem/facility_pa/proc/has_awake_personnel()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(!QDELETED(H) && H.stat == CONSCIOUS && H.client)
			return TRUE
	return FALSE

/datum/controller/subsystem/facility_pa/proc/announce_automated()
	var/quote = get_random_quote()
	if(!quote)
		return FALSE
	if(!has_awake_personnel())
		return FALSE
	if(SSintensity_director && SSintensity_director.get_active_breach_count() > 0)
		return FALSE
	if(scp_current_security_tag() in list("navy", "red", "black", "pitchblack", "delta"))
		return FALSE
	return broadcast_pa_message(quote, null, "Facility-Wide", null)

/datum/controller/subsystem/facility_pa/proc/broadcast_pa_message(message, mob/sender, zone_name, zone_tag)
	if(world.time < announcement_cooldown)
		return FALSE
	announcement_cooldown = world.time + announcement_cooldown_time
	last_announcement = message
	announcement_count++
	var/header = "FACILITY PA - [zone_name]"
	var/formatted = "<h2 class='alert'>[html_encode(header)]</h2><br><span style='font-size:120%'>[html_encode(message)]</span>"
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(QDELETED(H) || H.stat == DEAD || !H.client)
			continue
		if(zone_tag && scp_zone_of(get_area(H)) != zone_tag)
			continue
		to_chat(H, formatted)
	if(sender)
		log_game("[key_name(sender)] made a PA announcement to [zone_name]: [message]")
	else
		log_game("AUTOMATED PA announcement to [zone_name]: [message]")
	return TRUE

/datum/controller/subsystem/facility_pa/proc/broadcast_emergency(emergency_type, mob/sender)
	switch(emergency_type)
		if("containment_breach")
			broadcast_pa_message("CONTAINMENT BREACH DETECTED ON-SITE.", sender, "Facility-Wide", null)
		if("biohazard")
			broadcast_pa_message("BIOLOGICAL HAZARD DETECTED ON-SITE. DON PROTECTIVE EQUIPMENT. PROCEED TO QUARANTINE IF EXPOSED.", sender, "Facility-Wide", null)
		if("power_failure")
			broadcast_pa_message("POWER GRID INSTABILITY DETECTED ON-SITE.", sender, "Facility-Wide", null)
		if("dclass_incident")
			broadcast_pa_message("D-CLASS DISTURBANCE IN PROGRESS. SECURITY RESPOND TO D-CLASS BLOCK.", sender, "Facility-Wide", null)
		if("evacuation")
			broadcast_pa_message("EVACUATION ORDER, PROCEED TO THE BREACH SHELTER OR THE NEAREST SHELTER AVAILABLE ACCORDING TO YOUR CLASSIFICATION.", sender, "Facility-Wide", null)
