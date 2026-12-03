/datum/asset/simple/tgui
	keep_local_name = TRUE
	assets = list(
		"tgui.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui.bundle.css" = file("tgui/public/tgui.bundle.css"),
		"tgui.acs.css" = file("html/acs.css"),
	)

// Cache-busted names: BYOND clients can serve stale rsc entries when the
// filename is unchanged. Bump the number when a bundle change doesn't seem
// to reach clients.
/datum/asset/simple/tgui_v2
	keep_local_name = TRUE
	assets = list(
		"tgui2.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui2.bundle.css" = file("tgui/public/tgui.bundle.css"),
		"tgui.acs.css" = file("html/acs.css"),
	)

// v4: clients were serving stale tgui3 bundles (name unchanged since
// Nov 29 while the bundle content kept being rebuilt -- Playtime, whitelist
// and command-report interfaces landed after). New filename forces a
// re-download with the current interfaces baked in.
/datum/asset/simple/tgui_v4
	keep_local_name = TRUE
	assets = list(
		"tgui4.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui4.bundle.css" = file("tgui/public/tgui.bundle.css"),
		"tgui.acs.css" = file("html/acs.css"),
	)

/datum/asset/simple/tgui_panel
	keep_local_name = TRUE
	assets = list(
		"tgui-panel.bundle.js" = file("tgui/public/tgui-panel.bundle.js"),
		"tgui-panel.bundle.css" = file("tgui/public/tgui-panel.bundle.css"),
	)
