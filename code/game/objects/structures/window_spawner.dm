// Ported from Haine and WrongEnd with much gratitude!
/* ._.-'~'-._.-'~'-._.-'~'-._.-'~'-._.-'~'-._.-'~'-._.-'~'-._. */
/*-=-=-=-=-=-=-=-=-=-=-=-=-=WHAT-EVER=-=-=-=-=-=-=-=-=-=-=-=-=-*/
/* '~'-._.-'~'-._.-'~'-._.-'~'-._.-'~'-._.-'~'-._.-'~'-._.-'~' */
/*
/obj/effect/wingrille_spawn
	name = "window grille spawner"
	icon = 'icons/obj/structures.dmi'
	icon_state = "wingrille"
	density = TRUE
	anchored = TRUE
	var/win_path = /obj/structure/window
	var/activated = FALSE
	var/fulltile = FALSE

// stops ZAS expanding zones past us, the windows will block the zone anyway
/obj/effect/wingrille_spawn/CanPass()
	return 0

/obj/effect/wingrille_spawn/attack_hand()
	attack_generic()

/obj/effect/wingrille_spawn/attack_ghost()
	attack_generic()

/obj/effect/wingrille_spawn/attack_generic()
	activate()

/obj/effect/wingrille_spawn/Initialize(mapload)
	. = ..()
	if(!win_path)
		return

	// sometimes it's useful to plonk these down and activate them all manually,
	// once all your ducks are in a row. So if we're already playing, only
	// auto-activate if this has been put down by a maploader, not a creative admin
	// see https://github.com/Baystation12/Baystation12/pull/9907#issuecomment-114896669
	var/auto_activate = mapload || (GAME_STATE < RUNLEVEL_GAME)

	if(auto_activate)
		activate()
		return INITIALIZE_HINT_QDEL

/obj/effect/wingrille_spawn/proc/activate()
	if(activated) return

	if(locate(/obj/structure/window) in loc)
		warning("Window Spawner: A window structure already exists at [loc.x]-[loc.y]-[loc.z]")

	var/list/neighbours = list()
	if(fulltile)
		var/obj/structure/window/new_win = new win_path(loc)
		handle_window_spawn(new_win)
	else
		for (var/dir in GLOB.cardinal)
			var/turf/T = get_step(src, dir)
			var/obj/effect/wingrille_spawn/other = locate(type) in T
			if(!other)
				var/found_connection
				if(locate(/obj/structure/grille) in T)
					for(var/obj/structure/window/W in T)
						if(W.type == win_path && W.dir == get_dir(T,src))
							found_connection = 1
							qdel(W)
				if(!found_connection)
					var/obj/structure/window/new_win = new win_path(loc)
					new_win.setDir(dir)
					handle_window_spawn(new_win)
			else
				neighbours |= other

	if(locate(/obj/structure/grille) in loc)
		warning("Window Spawner: A grille already exists at [loc.x]-[loc.y]-[loc.z]")
	else
		var/obj/structure/grille/G = new /obj/structure/grille(loc)
		handle_grille_spawn(G)

	activated = 1
	for(var/obj/effect/wingrille_spawn/other in neighbours)
		if(!other.activated) other.activate()

/obj/effect/wingrille_spawn/proc/handle_window_spawn(obj/structure/window/W)
	return

// Currently unused, could be useful for pre-wired electrified windows.
/obj/effect/wingrille_spawn/proc/handle_grille_spawn(obj/structure/grille/G)
	return

/obj/effect/wingrille_spawn/reinforced
	name = "reinforced window grille spawner"
	icon_state = "r-wingrille"
	win_path = /obj/structure/window/reinforced

/obj/effect/wingrille_spawn/reinforced/full
	name = "reinforced window grille spawner - full tile"
	icon_state = "rf-wingrille"
	fulltile = TRUE
	win_path = /obj/structure/window/reinforced/fulltile

/obj/effect/wingrille_spawn/reinforced/crescent
	name = "Crescent window grille spawner"
	win_path = /obj/structure/window/reinforced/crescent

/obj/effect/wingrille_spawn/phoron
	name = "phoron window grille spawner"
	icon_state = "p-wingrille"
	win_path = /obj/structure/window/phoron

/obj/effect/wingrille_spawn/reinforced_phoron
	name = "reinforced phoron window grille spawner"
	icon_state = "pr-wingrille"
	win_path = /obj/structure/window/reinforced/phoron

/obj/effect/wingrille_spawn/reinforced_phoron/full
	name = "reinforced phoron window grille spawner - full tile"
	fulltile = TRUE
	win_path = /obj/structure/window/reinforced/phoron/fulltile

/obj/effect/wingrille_spawn/reinforced/polarized
	name = "polarized window grille spawner"
	color = "#444444"
	win_path = /obj/structure/window/reinforced/polarized
	var/id

/obj/effect/wingrille_spawn/reinforced/polarized/full
	name = "polarized window grille spawner - full tile"
	fulltile = TRUE
	win_path = /obj/structure/window/reinforced/polarized/full

/obj/effect/wingrille_spawn/reinforced/polarized/handle_window_spawn(obj/structure/window/reinforced/polarized/P)
	if(id)
		P.id = id
*/

// Structure spawners used by maps to place a window with its supporting frame.
/obj/effect/spawner/structure
	name = "map structure spawner"
	var/list/spawn_list

/obj/effect/spawner/structure/Initialize(mapload)
	. = ..()
	for(var/spawn_type in spawn_list)
		new spawn_type(loc)

/obj/effect/spawner/structure/window
	name = "window spawner"
	icon = 'icons/obj/structures.dmi'
	icon_state = "wingrille"
	dir = SOUTH
	layer = ABOVE_OBJ_LAYER
	spawn_list = list(/obj/structure/low_wall, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/wood
	name = "window with wooden low wall spawner"
	spawn_list = list(/obj/structure/low_wall/wood, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/hollow
	name = "hollow window spawner"
	var/window_path = /obj/structure/window
	var/hollow_layout = "full"
	spawn_list = null

/obj/effect/spawner/structure/window/hollow/Initialize(mapload)
	. = ..()
	var/list/pane_dirs
	switch(hollow_layout)
		if("full")
			pane_dirs = list(SOUTH, NORTH, EAST, WEST)
		if("end")
			switch(dir)
				if(NORTH)
					pane_dirs = list(NORTH, EAST, WEST)
				if(EAST)
					pane_dirs = list(NORTH, EAST, SOUTH)
				if(SOUTH)
					pane_dirs = list(EAST, SOUTH, WEST)
				if(WEST)
					pane_dirs = list(NORTH, SOUTH, WEST)
		if("middle")
			if(dir == NORTH || dir == SOUTH)
				pane_dirs = list(NORTH, SOUTH)
			else
				pane_dirs = list(EAST, WEST)
		if("directional")
			switch(dir)
				if(NORTH)
					pane_dirs = list(NORTH)
				if(NORTHEAST)
					pane_dirs = list(NORTH, EAST)
				if(EAST)
					pane_dirs = list(EAST)
				if(SOUTHEAST)
					pane_dirs = list(SOUTH, EAST)
				if(SOUTH)
					pane_dirs = list(SOUTH)
				if(SOUTHWEST)
					pane_dirs = list(SOUTH, WEST)
				if(WEST)
					pane_dirs = list(WEST)
				if(NORTHWEST)
					pane_dirs = list(NORTH, WEST)

	new /obj/structure/grille(loc)
	for(var/pane_dir in pane_dirs)
		var/obj/structure/window/W = new window_path(loc)
		W.setDir(pane_dir)

/obj/effect/spawner/structure/window/hollow/end
	hollow_layout = "end"

/obj/effect/spawner/structure/window/hollow/middle
	hollow_layout = "middle"

/obj/effect/spawner/structure/window/hollow/directional
	hollow_layout = "directional"

/obj/effect/spawner/structure/window/reinforced
	name = "reinforced window spawner"
	icon_state = "rf-wingrille"
	spawn_list = list(/obj/structure/low_wall, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/reinforced/grille
	name = "reinforced window with grille spawner"
	spawn_list = list(/obj/structure/grille, /obj/structure/low_wall, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/reinforced/wood
	name = "reinforced window with wooden low wall spawner"
	spawn_list = list(/obj/structure/low_wall/wood, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/hollow/reinforced
	name = "hollow reinforced window spawner"
	icon_state = "rf-wingrille"
	window_path = /obj/structure/window/reinforced

/obj/effect/spawner/structure/window/hollow/reinforced/end
	hollow_layout = "end"

/obj/effect/spawner/structure/window/hollow/reinforced/middle
	hollow_layout = "middle"

/obj/effect/spawner/structure/window/hollow/reinforced/directional
	hollow_layout = "directional"

/obj/effect/spawner/structure/window/reinforced/tinted
	name = "tinted reinforced window spawner"
	icon_state = "r-wingrille"
	spawn_list = list(/obj/structure/low_wall, /obj/structure/window/reinforced/tinted/fulltile)

/obj/effect/spawner/structure/window/reinforced/tinted/grille
	name = "tinted reinforced window with grille spawner"
	spawn_list = list(/obj/structure/grille, /obj/structure/low_wall, /obj/structure/window/reinforced/tinted/fulltile)

/obj/effect/spawner/structure/window/phoron
	name = "phoron window spawner"
	icon_state = "p-wingrille"
	spawn_list = list(/obj/structure/low_wall, /obj/structure/window/phoron/fulltile)

/obj/effect/spawner/structure/window/hollow/phoron
	name = "hollow phoron window spawner"
	icon_state = "p-wingrille"
	window_path = /obj/structure/window/phoron

/obj/effect/spawner/structure/window/hollow/phoron/end
	hollow_layout = "end"

/obj/effect/spawner/structure/window/hollow/phoron/middle
	hollow_layout = "middle"

/obj/effect/spawner/structure/window/hollow/phoron/directional
	hollow_layout = "directional"

/obj/effect/spawner/structure/window/reinforced/plasma
	name = "reinforced plasma window spawner"
	icon_state = "pr-wingrille"
	spawn_list = list(/obj/structure/grille, /obj/structure/low_wall, /obj/structure/window/reinforced/phoron/fulltile)

/obj/effect/spawner/structure/window/hollow/reinforced/plasma
	name = "hollow reinforced plasma window spawner"
	icon_state = "pr-wingrille"
	window_path = /obj/structure/window/reinforced/phoron

/obj/effect/spawner/structure/window/hollow/reinforced/plasma/end
	hollow_layout = "end"

/obj/effect/spawner/structure/window/hollow/reinforced/plasma/middle
	hollow_layout = "middle"

/obj/effect/spawner/structure/window/hollow/reinforced/plasma/directional
	hollow_layout = "directional"

/obj/effect/spawner/structure/window/prepainted/lcz
	name = "window spawner (lcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/lcz, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/lcz
	name = "reinforced window spawner (lcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/lcz, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/prepainted/ez
	name = "window spawner (ez paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/ez, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/ez
	name = "reinforced window spawner (ez paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/ez, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/prepainted/cdcz
	name = "window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/cdcz
	name = "reinforced window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/reinforced/tinted/prepainted/cdcz
	name = "tinted reinforced window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/reinforced/tinted/fulltile)

/obj/effect/spawner/structure/window/reinforced/phoron/prepainted/cdcz
	name = "reinforced phoron window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/reinforced/phoron/fulltile)

/obj/effect/spawner/structure/window/prepainted/maints
	name = "window spawner (maints paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/maints, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/maints
	name = "reinforced window spawner (maints paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/maints, /obj/structure/window/reinforced/fulltile)
