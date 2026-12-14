/mob/observer/ghost/Login()
	..()

	if (ghost_image)
		ghost_image.appearance = src
		ghost_image.appearance_flags = RESET_ALPHA
	SSghost_images.queue_image_update(src)
	// ghosts made during a dispatch window still get the join verb
	if(send_emergency_team && !(/mob/observer/ghost/proc/join_response_team in verbs))
		add_verb(src, /mob/observer/ghost/proc/join_response_team)
	if(goi_dispatch_active && !(/mob/observer/ghost/proc/join_goi_squad in verbs))
		add_verb(src, /mob/observer/ghost/proc/join_goi_squad)
	change_light_colour(DARKTINT_GOOD)
