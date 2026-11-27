// Placement preview for held construction frames.
// While the frame is in its holder's active hand, the holder (and only the holder) sees a translucent
// image of what would be built on the tile under their mouse, as long as that tile is in view.
// The frame item supplies the image through get_build_preview().

/client
	var/datum/build_preview/build_preview // Set while this client's mob holds a frame with a placement preview.

// Only does anything while a frame is held; the hovered tile is passed on to its preview.
/client/MouseEntered(object, location, control, params)
	. = ..()
	if(build_preview)
		build_preview.on_hover(object, location)

/datum/build_preview
	var/obj/item/holder
	var/mob/user
	var/image/ghost
	var/client/shown_to
	var/turf/hovered

/datum/build_preview/New(obj/item/new_holder)
	holder = new_holder
	..()

/datum/build_preview/Destroy()
	detach()
	holder = null
	return ..()

/datum/build_preview/proc/attach(mob/M)
	if(!M)
		return
	if(M != user)
		detach()
		user = M
		RegisterSignal(user, COMSIG_MOVED, PROC_REF(on_user_changed))
		RegisterSignal(user, COMSIG_SWAPPED_HANDS, PROC_REF(on_hands_swapped))
		RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(detach))
	update()

/datum/build_preview/proc/detach()
	hide()
	if(user)
		if(user.client && user.client.build_preview == src)
			user.client.build_preview = null
		UnregisterSignal(user, list(COMSIG_MOVED, COMSIG_SWAPPED_HANDS, COMSIG_PARENT_QDELETING))
		user = null
	hovered = null

/datum/build_preview/proc/hide()
	if(ghost && shown_to)
		shown_to.images -= ghost
	ghost = null
	shown_to = null

/datum/build_preview/proc/on_hover(object, location)
	var/turf/T = isturf(location) ? location : null
	if(!T && isatom(object))
		var/atom/A = object
		if(A.z) // Screen objects have no z; ignore the HUD.
			T = get_turf(A)
	if(T == hovered)
		return
	hovered = T
	update()

/datum/build_preview/proc/on_user_changed()
	SIGNAL_HANDLER
	update()

// Sent before the active hand actually changes, so look again on the next tick.
/datum/build_preview/proc/on_hands_swapped()
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(update)), 1)

/datum/build_preview/proc/update()
	hide()
	if(QDELETED(holder) || !user || !user.client)
		return
	if(user.get_active_hand() != holder)
		if(user.client.build_preview == src)
			user.client.build_preview = null
		return
	user.client.build_preview = src
	if(!hovered || !(hovered in view(user.client.view, user)))
		return
	ghost = holder.get_build_preview(user, hovered)
	if(!ghost)
		return
	ghost.alpha = 110
	ghost.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	ghost.appearance_flags |= RESET_COLOR | RESET_ALPHA | KEEP_APART
	shown_to = user.client
	shown_to.images += ghost

// Returns an image of what this item would build at target for user, or null to show nothing.
/obj/item/proc/get_build_preview(mob/user, turf/target)
	return null

// Helper for frames: an image at target, tinted red when the spot is not usable.
/proc/make_build_preview(icon, icon_state, atom/target, valid, preview_plane = OBJ_PLANE, preview_layer = ABOVE_WINDOW_LAYER)
	var/image/I = image(icon, target, icon_state)
	I.plane = preview_plane
	I.layer = preview_layer
	if(!valid)
		I.color = "#ff4040"
	return I
