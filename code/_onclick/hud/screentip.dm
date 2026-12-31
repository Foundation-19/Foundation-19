#define SCREENTIP_LAYER 9999

// What to call each click in a hint; also the order hints are listed in.
GLOBAL_LIST_INIT(click_hint_labels, list(
	SCREENTIP_CONTEXT_LMB = "LMB",
	SCREENTIP_CONTEXT_RMB = "RMB",
	SCREENTIP_CONTEXT_ALT_LMB = "Alt-click",
	SCREENTIP_CONTEXT_CTRL_LMB = "Ctrl-click",
	SCREENTIP_CONTEXT_SHIFT_LMB = "Shift-click",
	SCREENTIP_CONTEXT_CTRL_SHIFT_LMB = "Ctrl-Shift-click",
	SCREENTIP_CONTEXT_CTRL_ALT_LMB = "Ctrl-Alt-click"
))

/atom/movable/screen/screentip
	icon = null
	icon_state = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	screen_loc = "TOP,LEFT"
	maptext_height = 480
	maptext_width = 480
	maptext = ""
	layer = SCREENTIP_LAYER

/datum/hud
	var/screentips_enabled = SCREENTIP_PREFERENCE_ENABLED
	var/screentip_color = "#ffffff"
	var/atom/movable/screen/screentip/screentip_text = null
