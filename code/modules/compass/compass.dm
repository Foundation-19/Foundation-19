#define COMPASS_INTERVAL       3
#define COMPASS_PERIOD        15
#define COMPASS_LABEL_OFFSET 150

/image/compass_marker
	maptext_height = 64
	maptext_width = 128
	maptext_x = -48
	maptext_y = -32

/datum/compass_waypoint
	var/name
	var/x
	var/y
	var/z
	var/color
	var/hidden = FALSE
	var/image/compass_overlay

/datum/compass_waypoint/proc/set_values(_name, _x, _y, _z, _color)
	name = _name
	x = _x
	y = _y
	z = _z
	color = _color
	compass_overlay = new /image/compass_marker
	compass_overlay.loc = src
	compass_overlay.maptext = "<center><font color = '[color]' size = '2px'><b>|</b>\n[name]</font></center>"
	compass_overlay.filters = filter(type = "drop_shadow", color = "[color]aa", size = 2, offset = 1, x = 0, y = 0)
	compass_overlay.layer = UNDER_HUD_LAYER

/datum/compass_waypoint/proc/recalculate_heading(cx, cy)
	var/matrix/M = matrix()
	M.Translate(0, (name ? COMPASS_LABEL_OFFSET - 4 : COMPASS_LABEL_OFFSET))
	M.Turn(arctan(cy - y, cx - x) + 180)
	compass_overlay.transform = M

/obj/compass_holder
	icon = null
	icon_state = null
	screen_loc = "CENTER,CENTER"

	var/mob/owner
	var/show_heading = TRUE
	var/numeric_directions = FALSE
	var/image/compass_heading_marker
	var/list/compass_static_labels
	var/list/compass_waypoints
	var/list/compass_waypoint_markers

	var/static/list/angle_step_to_dir = list(
		"N",
		"NE",
		"E",
		"SE",
		"S",
		"SW",
		"W",
		"NW",
		"N",
	)

/obj/compass_holder/Initialize()
	. = ..()
	compass_heading_marker = new /image/compass_marker
	compass_heading_marker.maptext = "<center><font color = '#00ffffff' size = 2><b>?</b></font></center>"
	compass_heading_marker.filters = filter(type = "drop_shadow", color = "#00ffffaa", size = 2, offset = 1, x = 0, y = 0)
	compass_heading_marker.layer = UNDER_HUD_LAYER
	compass_heading_marker.plane = HUD_PLANE
	for(var/i in 0 to (360 / COMPASS_PERIOD) - 1)
		var/image/I = new /image/compass_marker
		I.loc = src
		var/str
		var/str_col
		if(i % COMPASS_INTERVAL == 0)
			var/angle = i * COMPASS_PERIOD
			if(numeric_directions)
				str = "[angle]"
			else
				str = angle_step_to_dir[clamp(round(angle / 45) + 1, 1, length(angle_step_to_dir))]
			str_col = "#ffffffaa"
		else
			str = "?"
			str_col = "#aaaaaa88"
		I.maptext = "<center><font color = '[str_col]' size = '1px'><b>[str]</b></font></center>"
		var/matrix/M = matrix()
		M.Translate(0, COMPASS_LABEL_OFFSET)
		M.Turn(COMPASS_PERIOD * i)
		I.transform = M
		I.filters = filter(type = "drop_shadow", color = "#77777777", size = 2, offset = 1, x = 0, y = 0)
		I.layer = UNDER_HUD_LAYER
		I.plane = HUD_PLANE
		LAZYADD(compass_static_labels, I)
	update_compass()

/obj/compass_holder/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	if(length(compass_waypoints))
		for(var/waypoint_id in compass_waypoints)
			var/datum/compass_waypoint/waypoint = compass_waypoints[waypoint_id]
			if(istype(waypoint))
				qdel(waypoint)
		compass_waypoints.Cut()
	compass_waypoint_markers = null
	compass_heading_marker = null
	compass_static_labels = null
	owner = null
	return ..()

/obj/compass_holder/Process(wait, times_fired, datum/controller/subsystem/processing/subsystem)
	if(!owner || QDELETED(owner))
		return PROCESS_KILL
	rebuild_overlay_lists(FALSE)
	update_compass()

/obj/compass_holder/proc/get_heading()
	if(owner)
		return dir2angle(owner.dir)
	return 0

/obj/compass_holder/proc/update_compass()
	if(show_heading)
		var/matrix/M = matrix()
		M.Translate(0, round(COMPASS_LABEL_OFFSET - 35))
		M.Turn(get_heading())
		compass_heading_marker.transform = M
	var/list/new_overlays = list()
	if(compass_static_labels)
		new_overlays |= compass_static_labels
	if(compass_waypoint_markers)
		new_overlays |= compass_waypoint_markers
	if(show_heading)
		new_overlays |= compass_heading_marker
	overlays = new_overlays

/obj/compass_holder/proc/clear_waypoint(id)
	var/datum/compass_waypoint/wp = LAZYACCESS(compass_waypoints, id)
	if(wp)
		qdel(wp)
	LAZYREMOVE(compass_waypoints, id)
	rebuild_overlay_lists(TRUE)

/obj/compass_holder/proc/set_waypoint(id, label, heading_x, heading_y, heading_z, label_color)
	var/datum/compass_waypoint/wp = LAZYACCESS(compass_waypoints, id)
	if(!wp)
		wp = new /datum/compass_waypoint()
	wp.set_values(label, heading_x, heading_y, heading_z, label_color)
	LAZYSET(compass_waypoints, id, wp)
	rebuild_overlay_lists(TRUE)

/obj/compass_holder/proc/show_waypoint(id)
	var/datum/compass_waypoint/wp = compass_waypoints[id]
	if(!wp)
		return
	wp.hidden = FALSE
	rebuild_overlay_lists(TRUE)

/obj/compass_holder/proc/hide_waypoint(id)
	var/datum/compass_waypoint/wp = compass_waypoints[id]
	if(!wp)
		return
	wp.hidden = TRUE
	rebuild_overlay_lists(TRUE)

/obj/compass_holder/proc/hide_waypoints(rebuild_overlays = FALSE)
	for(var/id in compass_waypoints)
		var/datum/compass_waypoint/wp = compass_waypoints[id]
		if(wp)
			wp.hidden = TRUE
	if(rebuild_overlays)
		rebuild_overlay_lists(TRUE)

/obj/compass_holder/proc/rebuild_overlay_lists(update_icon = FALSE)
	compass_waypoint_markers = null
	var/turf/T = get_turf(owner)
	if(istype(T))
		for(var/id in compass_waypoints)
			var/datum/compass_waypoint/wp = compass_waypoints[id]
			if(wp && !wp.hidden && (!wp.z || wp.z == T.z))
				wp.recalculate_heading(T.x, T.y)
				LAZYADD(compass_waypoint_markers, wp.compass_overlay)
	if(update_icon)
		update_compass()

/mob/verb/toggle_compass()
	set name = "Toggle Compass"
	set category = "OOC"
	set desc = "Show or hide a directional compass on your HUD."

	if(!client)
		return
	var/obj/compass_holder/existing = locate() in client.screen
	if(existing)
		client.screen -= existing
		qdel(existing)
		to_chat(src, SPAN_NOTICE("You disable your compass."))
		return
	var/obj/compass_holder/compass = new(null)
	compass.owner = src
	compass.show_heading = TRUE
	START_PROCESSING(SSprocessing, compass)
	compass.update_compass()
	client.screen += compass
	to_chat(src, SPAN_NOTICE("You enable your compass."))

#undef COMPASS_INTERVAL
#undef COMPASS_PERIOD
#undef COMPASS_LABEL_OFFSET
