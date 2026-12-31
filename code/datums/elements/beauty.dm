
/datum/element/beauty
	element_flags = ELEMENT_BESPOKE | ELEMENT_DETACH
	id_arg_index = 2
	var/beauty = 0

/datum/element/beauty/Attach(datum/target, beauty = 0)
	. = ..()
	if(!isatom(target))
		return ELEMENT_INCOMPATIBLE
	src.beauty = beauty
	var/area/AR = get_area(target)
	if(AR)
		AR.total_beauty += beauty

/datum/element/beauty/Detach(datum/target)
	var/area/AR = get_area(target)
	if(AR)
		AR.total_beauty -= src.beauty
	return ..()

/datum/mood_event/beauty/pleasant
	description = "This place is pleasantly decorated."
	mood_change = 4

/datum/mood_event/beauty/ugly
	description = "This place is a depressing eyesore."
	mood_change = -4

/// Read the current area's beauty and apply/refresh the matching moodlet.
/datum/mood/proc/update_beauty_moodlets()
	var/area/A = get_area(mob_parent)
	if(!A)
		return
	if(A.total_beauty >= 25)
		add_mood_event(MOOD_CATEGORY_BEAUTY, /datum/mood_event/beauty/pleasant)
	else if(A.total_beauty <= -15)
		add_mood_event(MOOD_CATEGORY_BEAUTY, /datum/mood_event/beauty/ugly)
	else
		clear_mood_event(MOOD_CATEGORY_BEAUTY)

#define BAD_ART 12.5
#define GOOD_ART 25
#define GREAT_ART 50

/datum/element/art
	element_flags = ELEMENT_BESPOKE | ELEMENT_DETACH
	id_arg_index = 2
	var/impressiveness = 0

/datum/element/art/Attach(datum/target, impress)
	. = ..()
	if(!isatom(target) || isarea(target))
		return ELEMENT_INCOMPATIBLE
	impressiveness = impress
	RegisterSignal(target, COMSIG_ATOM_EXAMINED, PROC_REF(on_examine))

/datum/element/art/Detach(datum/target)
	UnregisterSignal(target, COMSIG_ATOM_EXAMINED)
	return ..()

/datum/element/art/proc/apply_moodlet(atom/source, mob/user, impress)
	var/msg
	switch(impress)
		if(GREAT_ART to INFINITY)
			msg = "What \a [pick("masterpiece", "chef-d'oeuvre")]. So [pick("transcended", "awe-inspiring", "bewitching", "impeccable")]!"
		if(GOOD_ART to GREAT_ART)
			msg = "[source.p_theyre(TRUE)] a [pick("respectable", "commendable", "laudable")] art piece, easy on the keen eye."
		if(BAD_ART to GOOD_ART)
			msg = "[source.p_theyre(TRUE)] fair to middling, enough to be called an \"art object\"."
		if(0 to BAD_ART)
			msg = "Wow, [source.p_they()] sucks."

	user.visible_message(SPAN_NOTICE("[user] stops and looks intently at [source]."), \
		SPAN_NOTICE("You appraise [source]... [msg]"))

/datum/element/art/proc/on_examine(datum/source, mob/user)
	SIGNAL_HANDLER
	if(!DOING_INTERACTION_WITH_TARGET(user, source))
		INVOKE_ASYNC(src, PROC_REF(appraise), source, user)

/datum/element/art/proc/appraise(atom/source, mob/user)
	to_chat(user, SPAN_NOTICE("You start appraising [source]..."))
	if(!do_after(user, 2 SECONDS, source))
		return
	apply_moodlet(source, user, impressiveness)
