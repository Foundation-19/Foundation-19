// Structure spawners used by maps to place a window with its supporting frame.
/obj/effect/spawner/structure
	name = "map structure spawner"
	var/list/spawn_list

/obj/effect/spawner/structure/Initialize(mapload)
	. = ..()
	for(var/spawn_type in spawn_list)
		new spawn_type(loc)

	return INITIALIZE_HINT_QDEL

/obj/effect/spawner/structure/window
	name = "window spawner"
	icon = 'icons/obj/structures.dmi'
	icon_state = "wingrille"
	dir = SOUTH
	layer = 3.2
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

/obj/effect/spawner/structure/window/reinforced/phoron
	name = "reinforced phoron window spawner"
	icon_state = "pr-wingrille"
	spawn_list = list(/obj/structure/grille, /obj/structure/low_wall, /obj/structure/window/reinforced/phoron/fulltile)

/obj/effect/spawner/structure/window/hollow/reinforced/phoron
	name = "hollow reinforced phoron window spawner"
	icon_state = "pr-wingrille"
	window_path = /obj/structure/window/reinforced/phoron

/obj/effect/spawner/structure/window/hollow/reinforced/phoron/end
	hollow_layout = "end"

/obj/effect/spawner/structure/window/hollow/reinforced/phoron/middle
	hollow_layout = "middle"

/obj/effect/spawner/structure/window/hollow/reinforced/phoron/directional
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

/obj/effect/spawner/structure/window/phoron/prepainted/central
	name = "phoron window spawner (central paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/central, /obj/structure/window/phoron/fulltile)

/obj/effect/spawner/structure/window/prepainted/central
	name = "window spawner (central paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/central, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/cdcz
	name = "reinforced window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/central
	name = "reinforced window spawner (central paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/central, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/train
	name = "reinforced window spawner (train paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/train, /obj/structure/window/reinforced/fulltile)

/obj/effect/spawner/structure/window/reinforced/tinted/prepainted/cdcz
	name = "tinted reinforced window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/reinforced/tinted/fulltile)

/obj/effect/spawner/structure/window/reinforced/phoron/prepainted/cdcz
	name = "reinforced phoron window spawner (cdcz paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/cdcz, /obj/structure/window/reinforced/phoron/fulltile)

/obj/effect/spawner/structure/window/reinforced/phoron/prepainted/central
	name = "reinforced phoron window spawner (central paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/central, /obj/structure/window/reinforced/phoron/fulltile)

/obj/effect/spawner/structure/window/prepainted/maints
	name = "window spawner (maints paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/maints, /obj/structure/window/fulltile)

/obj/effect/spawner/structure/window/reinforced/prepainted/maints
	name = "reinforced window spawner (maints paint)"
	spawn_list = list(/obj/structure/low_wall/prepainted/maints, /obj/structure/window/reinforced/fulltile)
