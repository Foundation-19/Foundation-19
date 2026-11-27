// Placement preview for held construction frames.
// While the frame is in its holder's active hand, the holder (and only the holder) sees a translucent
// image of what would be built on the tile they are facing. The frame item supplies the image through
// get_build_preview(); it is refreshed whenever the holder moves, turns or swaps hands.

/datum/build_preview
	var/obj/item/holder
	var/mob/user
	var/image/ghost
	var/client/shown_to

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
		RegisterSignal(user, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_user_changed))
		RegisterSignal(user, COMSIG_SWAPPED_HANDS, PROC_REF(on_hands_swapped))
		RegisterSignal(user, COMSIG_PARENT_QDELETING, PROC_REF(detach))
	update()

/datum/build_preview/proc/detach()
	hide()
	if(user)
		UnregisterSignal(user, list(COMSIG_MOVED, COMSIG_ATOM_DIR_CHANGE, COMSIG_SWAPPED_HANDS, COMSIG_PARENT_QDELETING))
		user = null

/datum/build_preview/proc/hide()
	if(ghost && shown_to)
		shown_to.images -= ghost
	ghost = null
	shown_to = null

/datum/build_preview/proc/on_user_changed()
	SIGNAL_HANDLER
	update()

// Sent before the active hand actually changes, so look again on the next tick.
/datum/build_preview/proc/on_hands_swapped()
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(update)), 1)

/datum/build_preview/proc/update()
	hide()
	if(QDELETED(holder) || !user || !user.client || user.get_active_hand() != holder)
		return
	ghost = holder.get_build_preview(user)
	if(!ghost)
		return
	ghost.alpha = 110
	ghost.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	ghost.appearance_flags |= RESET_COLOR | RESET_ALPHA | KEEP_APART
	shown_to = user.client
	shown_to.images += ghost

// Returns an image of what this item would build for user, or null to show nothing.
/obj/item/proc/get_build_preview(mob/user)
	return null

// Helper for frames: an image at target, tinted red when the spot is not usable.
/proc/make_build_preview(icon, icon_state, atom/target, valid, preview_plane = OBJ_PLANE, preview_layer = ABOVE_WINDOW_LAYER)
	var/image/I = image(icon, target, icon_state)
	I.plane = preview_plane
	I.layer = preview_layer
	if(!valid)
		I.color = "#ff4040"
	return I
