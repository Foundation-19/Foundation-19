/atom/var/list/particle_refs

/obj/effect/particle_holder
	name = "particle holder"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = VIS_INHERIT_PLANE
	var/atom/parent

/obj/effect/particle_holder/Initialize(mapload, particle_data)
	if(!loc)
		return INITIALIZE_HINT_QDEL
	parent = loc
	. = ..()
	if(ispath(particle_data))
		particles = new particle_data()
	else if(particle_data)
		particles = particle_data
	else
		particles = new /particles/fx/spark()
	loc = null
	attach_to_parent()
	RegisterSignal(parent, COMSIG_PARENT_QDELETING, PROC_REF(on_parent_delete))
	return .

/obj/effect/particle_holder/Destroy()
	detach_from_parent()
	if(parent)
		UnregisterSignal(parent, COMSIG_PARENT_QDELETING)
	parent = null
	particles = null
	return ..()

/obj/effect/particle_holder/proc/attach_to_parent()
	if(!parent)
		return
	if(isturf(parent))
		var/turf/parent_turf = parent
		parent_turf.vis_contents += src
	else if(istype(parent, /atom/movable))
		var/atom/movable/parent_movable = parent
		parent_movable.vis_contents += src

/obj/effect/particle_holder/proc/detach_from_parent()
	if(!parent)
		return
	if(isturf(parent))
		var/turf/parent_turf = parent
		parent_turf.vis_contents -= src
	else if(istype(parent, /atom/movable))
		var/atom/movable/parent_movable = parent
		parent_movable.vis_contents -= src

/obj/effect/particle_holder/proc/on_parent_delete(datum/source, force)
	SIGNAL_HANDLER
	qdel(src)

/obj/effect/particle_holder/proc/set_particle_position(list/pos)
	if(particles)
		particles.position = pos

/atom/proc/update_particles(particles/P, key, effect_appearance_flags = NONE, force = FALSE, plane = null)
	if(!key)
		CRASH("update_particles called without a key.")
	if(!P)
		clear_specific_particles(key)
		return
	if(!particle_refs)
		particle_refs = list()
	var/obj/effect/particle_holder/holder = particle_refs[key]
	if(!holder)
		holder = new /obj/effect/particle_holder(src, P)
		if(!holder)
			return
		particle_refs[key] = holder
	if(!isnull(plane))
		holder.plane = plane
	if(effect_appearance_flags)
		holder.appearance_flags |= effect_appearance_flags
	if(!force && holder.particles == P)
		return holder
	holder.particles = P
	return holder

/atom/proc/clear_specific_particles(key)
	if(!key)
		CRASH("clear_specific_particles called without a key.")
	if(!particle_refs)
		return
	var/obj/effect/particle_holder/holder = particle_refs[key]
	particle_refs -= key
	if(holder)
		qdel(holder)

/atom/proc/clear_all_particles()
	if(!particle_refs)
		return
	for(var/key in particle_refs)
		var/obj/effect/particle_holder/holder = particle_refs[key]
		if(holder)
			qdel(holder)
	particle_refs.Cut()

/atom/proc/get_particles(key)
	if(!key)
		CRASH("get_particles called without a key.")
	if(!particle_refs)
		return null
	var/obj/effect/particle_holder/holder = particle_refs[key]
	return holder ? holder.particles : null

/atom/proc/get_particle_holder(key)
	if(!key)
		CRASH("get_particle_holder called without a key.")
	if(!particle_refs)
		return null
	return particle_refs[key]

/proc/particle_burst(atom/target, particle_type = /particles/fx/spark, duration = 1 SECOND, plane = null, appearance_flags = NONE)
	if(!target)
		return
	var/obj/effect/particle_holder/holder = new /obj/effect/particle_holder(target, particle_type)
	if(!holder)
		return
	if(!isnull(plane))
		holder.plane = plane
	if(appearance_flags)
		holder.appearance_flags |= appearance_flags
	if(duration > 0)
		QDEL_IN(holder, duration)
	return holder

/obj/effect/temp_visual/shockwave
	name = "shockwave"
	icon = 'icons/effects/shockwave.dmi'
	icon_state = "shockwave"
	plane = EFFECTS_ABOVE_LIGHTING_PLANE
	appearance_flags = PIXEL_SCALE
	pixel_x = -496
	pixel_y = -496

/obj/effect/temp_visual/shockwave/Initialize(mapload, radius = 3)
	duration = 5 * radius
	. = ..()
	transform = matrix().Scale(32 / 1024, 32 / 1024)
	animate(src, time = duration, transform = matrix().Scale((32 / 1024) * radius * 1.5, (32 / 1024) * radius * 1.5), easing = QUAD_EASING | EASE_OUT)

/particles/fx
	icon = 'icons/effects/particles.dmi'
	icon_state = "dot"

/particles/fx/spark
	width = 32
	height = 32
	count = 32
	spawning = 16
	bound1 = list(-24, -24, 0)
	bound2 = list(24, 24, 10)
	lifespan = 10
	fade = 5
	position = generator("sphere", 1, 2, NORMAL_RAND)
	gravity = list(0, 0.2)
	drift = generator("sphere", 1.5, 2, SQUARE_RAND)
	color = generator("color", "#ffff55", "#ff0000", UNIFORM_RAND)
	scale = generator("vector", list(0.5, 0.5), list(1, 1), NORMAL_RAND)

/particles/fx/spark/flame
	lifespan = 5
	fade = 2
	bound1 = list(-16, -16, -5)
	bound2 = list(16, 16, 10)
	friction = 0.05
	position = list(0, 0, 0)
	color = generator("color", "#ffffff", "#ffffbb", UNIFORM_RAND)
	drift = generator("sphere", 0.2, 1, NORMAL_RAND)

/particles/fx/spark/directed
	bound2 = list(24, 5, 10)
	fadein = 6
	velocity = generator("box", list(-1, -1, 0), list(1, 1, 0), UNIFORM_RAND)
	color = generator("color", "#ffff55", "#ff7777", UNIFORM_RAND)
	drift = generator("sphere", 0, 1, SQUARE_RAND)

/particles/fx/weld
	width = 32
	height = 32
	count = 24
	spawning = 12
	bound1 = list(-24, -24, 0)
	bound2 = list(24, 24, 10)
	lifespan = 8
	fade = 4
	position = generator("sphere", 1, 2, NORMAL_RAND)
	gravity = list(0, 0.15)
	drift = generator("sphere", 0.5, 1.5, SQUARE_RAND)
	color = generator("color", "#ffdd55", "#ff5500", UNIFORM_RAND)
	scale = generator("vector", list(0.4, 0.4), list(0.9, 0.9), NORMAL_RAND)

/particles/fx/embers
	width = 64
	height = 96
	count = 60
	spawning = 2
	lifespan = 30
	fade = 10
	fadein = 4
	position = generator("box", list(-12, -16, 0), list(12, 16, 0), NORMAL_RAND)
	drift = generator("vector", list(-0.1, 0.1, 0), list(0.1, 0.25, 0), UNIFORM_RAND)
	gravity = list(0, 0.15)
	spin = generator("num", -15, 15, NORMAL_RAND)
	scale = generator("vector", list(0.4, 0.4), list(1.2, 1.2), NORMAL_RAND)
	color = generator("color", "#FBAF4D", "#FD481C", UNIFORM_RAND)

/particles/fx/barrel_embers
	color = generator("color", "#FF2200", "#FF9933", UNIFORM_RAND)
	spawning = 0.5
	count = 30
	lifespan = 30
	fade = 5
	fadein = 10
	position = generator("vector", list(-3, 6, 0), list(3, 6, 0), NORMAL_RAND)
	gravity = list(0, 0.2, 0)
	friction = 0.2
	drift = generator("vector", list(0.25, 0, 0), list(-0.25, 0, 0), UNIFORM_RAND)

/particles/fx/smoke
	width = 200
	height = 200
	count = 10
	spawning = 0.3
	lifespan = 20
	fade = 10
	fadein = 2
	position = generator("box", list(-8, 4, 0), list(8, 16, 0), NORMAL_RAND)
	gravity = list(0, 0.25)
	scale = list(0.4, 0.4)
	rotation = generator("num", -90, 90, NORMAL_RAND)
	spin = generator("num", -5, 5, UNIFORM_RAND)
	grow = list(0.05, 0.05)
	color = "#bbbbbb88"

/particles/fx/barrel_smoke
	width = 200
	height = 200
	spawning = 0.08
	count = 3
	lifespan = 20
	fade = 10
	fadein = 2
	position = generator("vector", list(-2, 8, 0), list(2, 8, 0), NORMAL_RAND)
	gravity = list(0, 0.3, 0)
	scale = list(0.1, 0.1)
	rotation = generator("num", -90, 90, NORMAL_RAND)
	spin = generator("num", -5, 5, NORMAL_RAND)
	grow = list(0.05, 0.05)
	color = "#22222260"

/particles/fx/steam_leak
	width = 64
	height = 32
	count = 30
	spawning = 3
	lifespan = 12
	fade = 12
	fadein = 2
	position = generator("box", list(-4, -2, 0), list(4, 6, 0), UNIFORM_RAND)
	velocity = generator("box", list(2, 4, 0), list(1, 2, 0), UNIFORM_RAND)
	scale = generator("vector", list(0.4, 0.4), list(0.8, 0.8), UNIFORM_RAND)
	color = "#ffffff"

/particles/fx/stink
	count = 10
	spawning = 0.3
	lifespan = 30
	fade = 10
	fadein = 10
	position = generator("circle", 10, 12, NORMAL_RAND)
	friction = generator("num", 0.1, 0.3, NORMAL_RAND)
	drift = generator("box", list(0.1, 0.05, 0), list(-0.1, 0, 0), UNIFORM_RAND)
	rotation = generator("num", -45, 45, UNIFORM_RAND)
	color = generator("color", "#808000", "#806900", NORMAL_RAND)

/particles/fx/bloody_aura
	color = generator("color", "#440020", "#86090B", UNIFORM_RAND)
	spawning = 0.5
	count = 30
	lifespan = 15
	fade = 6
	fadein = 2
	position = generator("circle", 6, 8, NORMAL_RAND)
	scale = list(0.7, 0.7)
	grow = list(-0.03, -0.03)
	gravity = list(0, 0.5, 0)
	friction = 0.5
	drift = generator("vector", list(0.25, 0, 0), list(-0.25, 0, 0), UNIFORM_RAND)

/particles/fx/sanity_aura
	color = generator("color", "#5a2a6e", "#22102b", UNIFORM_RAND)
	spawning = 0.4
	count = 24
	lifespan = 18
	fade = 8
	fadein = 3
	position = generator("circle", 6, 8, NORMAL_RAND)
	scale = list(0.7, 0.7)
	grow = list(-0.03, -0.03)
	gravity = list(0, 0.4, 0)
	friction = 0.5
	drift = generator("vector", list(0.2, 0, 0), list(-0.2, 0, 0), UNIFORM_RAND)

/particles/fx/healing
	color = generator("color", "#63c94e", "#368826", UNIFORM_RAND)
	spawning = 0.75
	count = 20
	lifespan = 15
	fade = 6
	fadein = 2
	position = generator("circle", 6, 8, NORMAL_RAND)
	scale = list(0.8, 0.8)
	grow = list(-0.04, -0.04)
	gravity = list(0, 0.5, 0)
	friction = 0.5
	drift = generator("vector", list(0.25, 0, 0), list(-0.25, 0, 0), UNIFORM_RAND)

/particles/fx/petals
	color = generator("color", "#e268ff", "#9a68ff", UNIFORM_RAND)
	spawning = 0.2
	count = 30
	lifespan = 12
	fade = 6
	fadein = 2
	position = generator("box", list(-15, 15, 0), list(12, -12, 0), NORMAL_RAND)
	scale = list(0.8, 0.8)
	grow = list(-0.04, -0.04)
	gravity = list(0, 0.8, 0)
	spin = generator("num", 10, -10, NORMAL_RAND)
	friction = 0.5
	drift = generator("vector", list(0.25, 0, 0), list(-0.25, 0, 0), UNIFORM_RAND)

/particles/fx/sprinkle
	color = "#3399ff"
	spawning = 3
	count = 30
	lifespan = 4.5
	position = generator("box", list(-6, -5, 0), list(6, 20, 0), UNIFORM_RAND)
	gravity = list(0, -1, 0)
	scale = list(1.2, 1.2)

/particles/fx/water_droplets
	width = 32
	height = 36
	count = 5
	spawning = 0.2
	lifespan = 10
	fade = 5
	color = "#549EFF"
	position = generator("box", list(-9, -9, 0), list(9, 18, 0), NORMAL_RAND)
	scale = generator("vector", list(0.8, 0.8), list(1.1, 1.1), NORMAL_RAND)
	gravity = list(0, -0.9)

/particles/fx/impact_dust
	width = 350
	height = 350
	color = "#ddcea2"
	spawning = 10
	count = 10
	lifespan = 25
	fade = 15
	position = list(0, 0, 0)
	gravity = list(0, 0, 0)
	spin = generator("num", 5, -5, NORMAL_RAND)
	friction = generator("num", 0.4, 0.2, NORMAL_RAND)

/particles/fx/impact_smoke
	width = 350
	height = 350
	color = "#e6e6e680"
	spawning = 5
	count = 5
	lifespan = 15
	fade = 15
	position = list(0, 0, 0)
	gravity = list(0, 0, 0)
	scale = list(0.7, 1)
	grow = list(0.04, 0.08)
	spin = generator("num", 5, -5, NORMAL_RAND)
	friction = generator("num", 0.4, 0.3, NORMAL_RAND)
	drift = generator("vector", list(3, 3, 0), list(-3, -3, 0), NORMAL_RAND)

/particles/fx/impact_sparks
	width = 350
	height = 350
	color = "#d1bb77"
	spawning = 5
	count = 5
	lifespan = 10
	fade = 10
	position = list(0, 0, 0)
	gravity = list(0, 0, 0)
	spin = generator("num", 5, -5, NORMAL_RAND)
	friction = generator("num", 0.3, 0.2, NORMAL_RAND)
	drift = generator("vector", list(8, 8, 0), list(-8, -8, 0), NORMAL_RAND)

/particles/fx/impact_sparks/slow
	friction = generator("num", 0.4, 0.3, NORMAL_RAND)
	drift = generator("vector", list(4, 4, 0), list(-4, -4, 0), NORMAL_RAND)

/particles/fx/impact_energy
	width = 350
	height = 350
	color = "#ecdc81"
	spawning = 4
	count = 4
	lifespan = 12
	fade = 12
	scale = list(0.8, 0.7)
	position = list(0, 0, 0)
	gravity = list(0, 0, 0)
	grow = list(-0.05, -0.05)
	spin = generator("num", 5, -5, NORMAL_RAND)
	friction = generator("num", 0.5, 0.3, NORMAL_RAND)
	drift = generator("vector", list(4, 4, 0), list(-4, -4, 0), NORMAL_RAND)

/particles/fx/impact_bubble
	width = 350
	height = 350
	color = "#ffffff"
	spawning = 6
	count = 6
	lifespan = 20
	fade = 20
	scale = list(0.7, 0.7)
	position = list(0, 0, 0)
	gravity = list(0, 0, 0)
	spin = generator("num", 5, -5, NORMAL_RAND)
	friction = generator("num", 0.5, 0.3, NORMAL_RAND)

/particles/fx/impact_blood
	width = 350
	height = 350
	color = "#f12a23"
	spawning = 5
	count = 5
	lifespan = 20
	fade = 10
	position = list(0, 0, 0)
	gravity = list(0, -0.2, 0)
	friction = generator("num", 0.8, 0.6, NORMAL_RAND)

/particles/fx/debris
	width = 500
	height = 500
	count = 10
	spawning = 10
	lifespan = 7
	fade = 4
	drift = generator("circle", 0, 7, NORMAL_RAND)
	scale = 0.7
	velocity = list(50, 0)
	friction = generator("num", 0.1, 0.15, NORMAL_RAND)
	spin = generator("num", -20, 20, NORMAL_RAND)

/particles/fx/rune
	width = 500
	height = 500
	count = 120
	spawning = 4
	lifespan = 30
	fade = 10
	scale = list(1.2, 1.2)
	grow = list(-0.03, -0.03)
	color = generator("color", "#4dffb5", "#1f4d39", UNIFORM_RAND)
	position = generator("circle", 42, 46, UNIFORM_RAND)
	velocity = generator("circle", 1, 1, NORMAL_RAND)
	drift = generator("vector", list(0, 0.15, 0), list(0, 0.2, 0), NORMAL_RAND)
