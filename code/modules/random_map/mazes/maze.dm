/datum/random_map/maze
	descriptor = "maze"
	initial_wall_cell = 100
	var/list/checked_coord_cache = list()
	var/list/openlist = list()
	var/list/closedlist = list()

/datum/random_map/maze/set_map_size()
	// Map has to be odd so that there are walls on all sides.
	if(limit_x%2==0) limit_x++
	if(limit_y%2==0) limit_y++
	..()

/datum/random_map/maze/generate_map()

	// Grab a random point on the map to begin the maze cutting at.
	var/start_x = rand(1,limit_x-2)
	var/start_y = rand(1,limit_y-2)
	if(start_x%2!=0) start_x++
	if(start_y%2!=0) start_y++

	// Create the origin cell to start us off.
	openlist += new /datum/maze_cell(start_x,start_y)

	while(openlist.len)
		// Grab a maze point to use and remove it from the open list.
		var/datum/maze_cell/next = pick(openlist)
		openlist -= next
		if(!isnull(closedlist[next.name]))
			continue

		// Preliminary marking-off...
		closedlist[next.name] = next
		map[get_map_cell(next.x,next.y)] = FLOOR_CHAR

		// Apply the values required and fill gap between this cell and origin point.
		if(next.ox && next.oy)
			if(next.ox < next.x)
				map[get_map_cell(next.x-1,next.y)] = FLOOR_CHAR
			else if(next.ox == next.x)
				if(next.oy < next.y)
					map[get_map_cell(next.x,next.y-1)] = FLOOR_CHAR
				else
					map[get_map_cell(next.x,next.y+1)] = FLOOR_CHAR
			else
				map[get_map_cell(next.x+1,next.y)] = FLOOR_CHAR

		// Grab valid neighbors for use in the open list!
		add_to_openlist(next.x,next.y+2,next.x,next.y)
		add_to_openlist(next.x-2,next.y,next.x,next.y)
		add_to_openlist(next.x+2,next.y,next.x,next.y)
		add_to_openlist(next.x,next.y-2,next.x,next.y)

	 // Cleanup. Map stays in memory for display proc.
	checked_coord_cache.Cut()
	openlist.Cut()
	closedlist.Cut()

/datum/random_map/maze/proc/add_to_openlist(tx, ty, nx, ny)
	if(tx < 1 || ty < 1 || tx > limit_x || ty > limit_y || !isnull(checked_coord_cache["[tx]-[ty]"]))
		return 0
	checked_coord_cache["[tx]-[ty]"] = 1
	map[get_map_cell(tx,ty)] = DOOR_CHAR
	var/datum/maze_cell/new_cell = new(tx,ty,nx,ny)
	openlist |= new_cell

/datum/random_map/maze/blockwise
	descriptor = "blockwise maze"
	preserve_map = 0

/datum/random_map/maze/windowed
	descriptor = "windowed maze"
	preserve_map = 0
	var/window_type = /obj/structure/window/reinforced/crescent

/datum/random_map/maze/windowed/get_appropriate_path(value)
	return null

/datum/random_map/maze/windowed/get_additional_spawns(value, turf/T)
	if(value != WALL_CHAR || !T)
		return
	for(var/D in GLOB.cardinal)
		var/obj/structure/window/reinforced/crescent/W = new window_type(T)
		W.setDir(D)

// Map-placed maze generator markers adapted from the Aurora.3/Daedalus maze system.
// Generation is delegated to /datum/random_map/maze instead of duplicating the maze algorithm.
/obj/effect/mazegen
	desc = "You should not be seeing this!"
	icon = 'icons/effects/mapping_helpers.dmi'
	icon_state = "x2"
	color = "#00FF00"

/obj/effect/mazegen/generator
	name = "maze generator"
	var/mwidth = 0
	var/mheight = 0

/obj/effect/mazegen/generator/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/effect/mazegen/generator/LateInitialize()
	run_generator()

/obj/effect/mazegen/generator/proc/is_blockwise()
	return FALSE

/obj/effect/mazegen/generator/proc/create_maze(turf/origin, width, height)
	var/datum/random_map/maze/windowed/M = new(null, origin.x, origin.y, origin.z, width, height, 1, 1, 1)
	if(M)
		M.apply_to_map()
	return M

/obj/effect/mazegen/generator/proc/run_generator()
	var/turf/origin = get_turf(src)
	if(!origin)
		qdel(src)
		return
	var/width = min(mwidth, world.maxx - origin.x + 1)
	var/height = min(mheight, world.maxy - origin.y + 1)
	if(width % 2 == 0)
		width++
	if(height % 2 == 0)
		height++
	if(width < 3 || height < 3)
		qdel(src)
		return
	var/start_time = world.time
	log_debug("\[MAZE] Started generation on maze at [origin.x],[origin.y],[origin.z] | [width * height] turfs total")
	var/list/obj/effect/mazegen/module_helper/helper_modules = list()
	var/list/obj/effect/mazegen/module_loot/loot_modules = list()
	for(var/turf/T in block(locate(origin.x, origin.y, origin.z), locate(origin.x + width - 1, origin.y + height - 1, origin.z)))
		for(var/obj/effect/mazegen/module_helper/MH in T)
			helper_modules += MH
		for(var/obj/effect/mazegen/module_loot/ML in T)
			loot_modules += ML
		CHECK_TICK
	var/datum/random_map/maze/maze = create_maze(origin, width, height)
	if(maze)
		apply_maze_modules(maze, helper_modules, loot_modules)
	log_debug("\[MAZE] Generation of maze at [origin.x],[origin.y],[origin.z] complete within [(world.time - start_time) * 0.1]s")
	qdel(src)

/obj/effect/mazegen/generator/proc/apply_maze_modules(datum/random_map/maze/maze, list/obj/effect/mazegen/module_helper/helper_modules, list/obj/effect/mazegen/module_loot/loot_modules)
	for(var/obj/effect/mazegen/module_helper/MH in helper_modules)
		MH.helper_run(is_blockwise(), src)
		qdel(MH)
	if(!length(loot_modules))
		return
	for(var/mx in 1 to maze.limit_x)
		for(var/my in 1 to maze.limit_y)
			var/index = maze.get_map_cell(mx, my)
			if(!index || maze.map[index] != FLOOR_CHAR)
				continue
			var/floor_neighbors = 0
			for(var/D in GLOB.cardinal)
				var/nx = mx + ((D & EAST) ? 1 : ((D & WEST) ? -1 : 0))
				var/ny = my + ((D & NORTH) ? 1 : ((D & SOUTH) ? -1 : 0))
				if(nx < 1 || ny < 1 || nx > maze.limit_x || ny > maze.limit_y)
					continue
				var/nindex = maze.get_map_cell(nx, ny)
				if(nindex && maze.map[nindex] == FLOOR_CHAR)
					floor_neighbors++
			if(floor_neighbors == 1)
				var/turf/T = locate(maze.origin_x + mx - 1, maze.origin_y + my - 1, maze.origin_z)
				if(T)
					var/obj/effect/mazegen/module_loot/ML = pick(loot_modules)
					if(prob(ML.spawn_probability))
						ML.spawn_loot(T)
			CHECK_TICK
		CHECK_TICK
	for(var/obj/effect/mazegen/module_loot/ML in loot_modules)
		qdel(ML)

/obj/effect/mazegen/generator/blockwise
	name = "blockwise maze generator"
	var/turf/wall_material = /turf/simulated/wall
	var/turf/floor_material = /turf/simulated/floor/plating

/obj/effect/mazegen/generator/blockwise/is_blockwise()
	return TRUE

/obj/effect/mazegen/generator/blockwise/create_maze(turf/origin, width, height)
	var/datum/random_map/maze/blockwise/M = new(null, origin.x, origin.y, origin.z, width, height, 1, 1, 1)
	if(M)
		M.wall_type = wall_material
		M.floor_type = floor_material
		M.apply_to_map()
	return M

/obj/effect/mazegen/module_helper
	name = "maze helper"

/obj/effect/mazegen/module_helper/proc/helper_run(blockwise = FALSE, host)
	CRASH("helper_run() not overridden for [type]")

/obj/effect/mazegen/module_helper/entry_exit
	name = "entrance/exit allocator"

/obj/effect/mazegen/module_helper/entry_exit/helper_run(blockwise = FALSE, host)
	var/turf/T = get_turf(src)
	if(!T)
		return
	if(blockwise)
		var/obj/effect/mazegen/generator/blockwise/BWG = host
		if(BWG)
			T.ChangeTurf(BWG.floor_material)
	else
		for(var/obj/structure/window/reinforced/crescent/MG in T)
			qdel(MG)

/obj/effect/mazegen/module_loot
	name = "maze loot"
	var/spawn_probability = 0

/obj/effect/mazegen/module_loot/proc/spawn_loot(turf/T)
	CRASH("spawn_loot() not overridden for [type]")

/obj/effect/mazegen/module_loot/turf_painter
	name = "turf painter"
	spawn_probability = 100

/obj/effect/mazegen/module_loot/turf_painter/spawn_loot(turf/T)
	T.color = "#12a5f4"

/obj/effect/mazegen/module_loot/trash
	name = "trash"
	spawn_probability = 80

/obj/effect/mazegen/module_loot/trash/spawn_loot(turf/T)
	new /obj/random/junk(T)
