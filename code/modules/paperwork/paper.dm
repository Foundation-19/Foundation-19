#define PAPER_CAMERA_DISTANCE 2
#define PAPER_EYEBALL_DISTANCE 3

#define PAPER_META(message) "<p><i>[message]</i></p>"
#define PAPER_META_BAD(message) "<p style='color:red'><i>[message]</i></p>"

/*
 * Paper
 * also scraps of paper
 */

/obj/item/paper
	name = "sheet of paper"
	gender = NEUTER
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	item_state = "paper"
	randpixel = 8
	throwforce = 0
	w_class = ITEM_SIZE_TINY
	throw_range = 1
	throw_speed = 1
	layer = ABOVE_OBJ_LAYER
	slot_flags = SLOT_HEAD
	body_parts_covered = HEAD
	attack_verb = list("bapped")

	var/info		//What's actually written on the paper.
	var/info_links	//A different version of the paper which includes html links at fields and EOF
	var/stamps		//The (text for the) stamps on the paper.
	var/fields		//Amount of user created fields
	var/free_space = MAX_PAPER_MESSAGE_LEN
	var/list/stamped
	var/list/ico[0]      //Icons and
	var/list/offset_x[0] //offsets stored for later
	var/list/offset_y[0] //usage by the photocopier
	var/last_modified_ckey
	var/age = 0
	var/list/metadata
	var/datum/language/language = LANGUAGE_ENGLISH // Language the paper was written in. Editable by users up until something's actually written

	///Whether or not title should be show in the desc.
	var/show_title = TRUE

	var/tgui_force
	var/tgui_editable

	var/const/deffont = "Verdana"
	var/const/signfont = "Times New Roman"
	var/const/crayonfont = "Comic Sans MS"
	var/const/fancyfont = "Segoe Script"

	var/scan_file_type = /datum/computer_file/data/text
	pickup_sound = 'sounds/items/pickup/paper.ogg'
	throw_impact_sound = 'sounds/items/drop/paper.ogg'

/obj/item/paper/New(loc, text, title, list/md = null, datum/language/L = null)
	if (L)
		language = L
	. = ..(loc)
	set_content(text ? text : info, title)
	metadata = md

/proc/convert_interactive_pencode(text)
	// Converts the interactive markers to their live spans. Unlike
	// pencode2html, this does NOT wrap in font tags or resolve [sign] --
	// it's for raw template text that skipped parsepencode.
	text = replacetext(text, "\[field\]", "<span class=\"paper_field\"></span>")
	text = replacetext(text, "\[check\]", "<span class=\"paper_check\" data-paper-act='check' data-checked='0'>&#9744;</span>")
	text = replacetext(text, "\[circle\]", "<span class=\"paper_circle\" data-paper-act='circle' data-circled='0'>&#9675;</span>")
	return text

/obj/item/paper/Initialize(mapload)
	. = ..(mapload)
	var/old_language = language
	if (!set_language(language, TRUE))
		log_debug("[src] ([type]) initialized with invalid or missing language `[old_language]` defined.")
		set_language(LANGUAGE_ENGLISH, TRUE)
	// Map-loaded papers skip New()/set_content(), so info_links was never
	// generated -- leaving blank sheets with NOTHING clickable in the tgui
	// paper view and templates without their per-field write links.
	// Foundation templates store RAW pencode ([field]/[check]/[circle])
	// that never passed through parsepencode, so the interactive spans
	// never existed either. Convert raw markers here, then rebuild links
	// and recount fields. Blank paper: info is empty -- both calls are
	// no-ops and updateinfolinks supplies the end-of-page write link.
	if(findtext(info, "\[field\]") || findtext(info, "\[check\]") || findtext(info, "\[circle\]"))
		info = convert_interactive_pencode(info)
	fields = count_fields_from_html(info)
	updateinfolinks()

/obj/item/paper/proc/set_content(text,title)
	if(title)
		SetName(title)
	info = html_encode(text)
	info = parsepencode(text)
	update_icon()
	update_space(info)
	updateinfolinks()

/obj/item/paper/proc/set_language(datum/language/new_language, force = FALSE)
	if (!new_language || (info && !force))
		return FALSE

	if (!istype(new_language))
		new_language = global.all_languages[new_language]
	if (!istype(new_language))
		return FALSE

	language = new_language
	return TRUE

/obj/item/paper/on_update_icon()
	if(icon_state == "paper_talisman")
		return
	else if(info)
		icon_state = "paper_words"
	else
		icon_state = "paper"

/obj/item/paper/proc/update_space(new_text)
	if(new_text)
		free_space -= length(strip_html_properly(new_text))

/obj/item/paper/examine(mob/user, distance)
	. = ..()
	if(name != "sheet of paper" && show_title)
		to_chat(user, "It's titled '[name]'.")
	if(distance <= 1)
		show_content(usr)
	else
		to_chat(user, SPAN_NOTICE("You have to go closer if you want to read it."))

/obj/item/paper/verb/user_set_language()
	set name = "Set writing language"
	set category = "Object"
	set src in usr

	choose_language(usr)

/obj/item/paper/proc/choose_language(mob/user, admin_force = FALSE)
	if (info)
		to_chat(user, SPAN_WARNING("\The [src] already has writing on it and cannot have its language changed."))
		return
	if (!admin_force && !user.languages.len)
		to_chat(user, SPAN_WARNING("You don't know any languages to choose from."))
		return

	var/list/selectable_languages = list()
	if (admin_force)
		for (var/key in global.all_languages)
			var/datum/language/L = global.all_languages[key]
			if (L.has_written_form)
				selectable_languages += L
	else
		for (var/datum/language/L in user.languages)
			if (L.has_written_form)
				selectable_languages += L

	var/new_language = tgui_input_list(user, "What language do you want to write in?", "Change language", selectable_languages, language)
	if (!new_language || new_language == language)
		to_chat(user, SPAN_NOTICE("You decide to leave the language as [language.name]."))
		return
	if (!admin_force && !Adjacent(user) && !CanInteract(user, GLOB.deep_inventory_state))
		to_chat(user, SPAN_WARNING("You must remain next to or continue holding \the [src] to do that."))
		return
	set_language(new_language)


/obj/item/paper/proc/show_content(mob/user, force, editable)
	if (isclient(user))
		var/client/C = user
		user = C.mob
	if (!user)
		return
	tgui_force = force
	tgui_editable = editable
	tgui_interact(user)

	if(isnull(name))
		crash_with("Paper failed a sanity check. It has no name. Report that! | Type: [type]")

/obj/item/paper/tgui_interact(mob/user, datum/tgui/ui)
	if (isclient(user))
		var/client/C = user
		user = C.mob
	if (!user)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "Paper", name)
		ui.open()
	if (ui)
		// Paper content only changes through acts (write/stamp/etc.),
		// which push an immediate update. Rebuilding the full document
		// HTML every background tick and re-rendering it client-side is
		// the main reason long papers felt sluggish.
		ui.set_autoupdate(FALSE)

/obj/item/paper/tgui_state(mob/user)
	if (tgui_force)
		return GLOB.always_tgui_state
	if (user && user.contains(src))
		return GLOB.deep_inventory_tgui_state
	return GLOB.default_tgui_state

/obj/item/paper/tgui_data(mob/user)
	if (isclient(user))
		var/client/C = user
		user = C.mob
	var/list/data = list()
	if (!user)
		return data

	var/can_read = tgui_force || isghost(user)
	if (!can_read)
		can_read = isAI(user)
		if (can_read)
			var/mob/living/silicon/ai/AI = user
			can_read = get_dist(src, AI.camera) < PAPER_CAMERA_DISTANCE
		else
			can_read = ishuman(user) || issilicon(user)
			if (can_read)
				can_read = get_dist(src, user) < PAPER_EYEBALL_DISTANCE

	var/has_content = length(info)
	var/has_language = tgui_force || (language in user.languages)
	var/editable = tgui_editable
	var/can_write = tgui_force || length(user.languages)
	var/unknown_language = has_content && !has_language && !isghost(user)
	var/can_change_language = editable && !has_content && can_write

	if (editable && !has_content && can_write && !has_language)
		language = user.languages[1]

	var/show_links = editable && (has_content ? (has_language || isghost(user)) : can_write)

	var/content = ""
	if (show_links)
		content = get_tgui_info_links()
	else if (has_content)
		content = (has_language || isghost(user)) ? info : language.scramble(info)

	var/obj/item/I = user.get_active_hand()
	var/has_pen = istype(I, /obj/item/pen)
	if (!has_pen && user.back && istype(user.back, /obj/item/rig))
		var/obj/item/rig/r = user.back
		var/obj/item/rig_module/device/pen/m = locate(/obj/item/rig_module/device/pen) in r.installed_modules
		if (!r.offline && m)
			has_pen = TRUE

	var/redact_mode = FALSE
	var/redact_charges = 0
	if(has_content && can_read && can_redact(user))
		redact_mode = TRUE
		var/obj/item/redaction_marker/_marker = get_redaction_marker(user)
		redact_charges = _marker ? _marker.charges : 0
		content = get_redaction_html()

	data["name"] = name
	data["content_html"] = content
	data["redact_mode"] = redact_mode
	data["redact_charges"] = redact_charges
	data["info_links"] = show_links ? get_tgui_info_links() : ""
	data["stamps"] = stamps ? stamps : ""
	data["language"] = language ? language.name : "Unknown"
	data["has_language"] = has_language
	data["has_content"] = has_content
	data["blank"] = !has_content
	data["editable"] = editable
	data["show_links"] = show_links
	data["can_read"] = can_read
	data["can_change_language"] = can_change_language
	data["no_language"] = editable && !has_content && !can_write
	data["unknown_language"] = unknown_language
	data["free_space"] = free_space
	data["has_pen"] = has_pen
	return data

/obj/item/paper/verb/rename()
	set name = "Rename paper"
	set category = "Object"
	set src in usr

	if(((MUTATION_CLUMSY in usr.mutations) || (HAS_TRAIT(usr, TRAIT_CLUMSY))) && prob(50))
		to_chat(usr, SPAN_WARNING("You cut yourself on the paper."))
		return

	var/u_name = tgui_input_text(usr, "What would you like to label the paper?", "Paper Labelling", name, MAX_NAME_LEN)
	if(!u_name)
		return
	var/n_name = sanitizeSafe(u_name, MAX_NAME_LEN)

	// We check loc one level up, so we can rename in clipboards and such. See also: /obj/item/photo/rename()
	if(!n_name || !CanInteract(usr, GLOB.deep_inventory_state))
		return
	SetName(n_name)
	add_fingerprint(usr)

/obj/item/paper/attack_self(mob/living/user as mob)
	if(user.a_intent == I_HURT)
		if(icon_state == "scrap")
			user.show_message(SPAN_WARNING("\The [src] is already crumpled."))
			return
		//crumple dat paper
		info = stars(info,85)
		user.visible_message("\The [user] crumples \the [src] into a ball!", "You crumple \the [src] into a ball!")
		icon_state = "scrap"
		return
	user.examinate(src)

/obj/item/paper/attack_ai(mob/living/silicon/ai/user)
	show_content(user)

/obj/item/paper/attack(mob/living/carbon/M, mob/living/carbon/user)
	if (user.zone_sel.selecting == BP_EYES)
		if(user == M)
			user.visible_message(
				SPAN_NOTICE("\The [user] holds up \the [src] and looks it over."),
				SPAN_NOTICE("You hold up \the [src] and look it over.")
			)
		else
			user.visible_message(
				SPAN_NOTICE("\The [user] holds up \the [src] and shows it to \the [M]."),
				SPAN_NOTICE("You show \the [src] to \the [M]."),
				exclude_mobs = list(M)
			)
			M.show_message(SPAN_NOTICE("\The [user] holds up \the [src] and shows it to you."), VISIBLE_MESSAGE)
		M.examinate(src)

	else if (ishuman(M)) // check human-specific interactions
		var/mob/living/carbon/human/H = M

		if (user.zone_sel.selecting == BP_MOUTH) // lipstick wiping
			if (H == user)
				user.visible_message(
					SPAN_NOTICE("\The [user] wipes off \his lipstick."),
					SPAN_NOTICE("You wipe off your lipstick.")
				)
				H.lip_style = null
				H.update_body()
			else
				user.visible_message(
					SPAN_WARNING("\The [user] begins to wipe \the [H]'s lipstick off with \the [src]."),
					SPAN_NOTICE("You begin to wipe off \the [H]'s lipstick."),
					exclude_mobs = list(H)
				)
				H.show_message(SPAN_WARNING("\The [user] begins to wipe your lipstick off with \the [src]."), VISIBLE_MESSAGE)
				if (do_after(user, 2 SECONDS, H, do_flags = DO_DEFAULT & ~DO_BOTH_CAN_TURN))
					user.visible_message(
						SPAN_NOTICE("\The [user] wipes \the [H]'s lipstick off with \the [src]."),
						SPAN_NOTICE("You wipe off \the [H]'s lipstick."),
						exclude_mobs = list(H)
					)
					H.show_message(SPAN_NOTICE("\The [user] wipes your lipstick off with \the [src]."), VISIBLE_MESSAGE)
					H.lip_style = null
					H.update_body()

		else if (user.zone_sel.selecting == BP_HEAD) // graffiti wiping
			var/obj/item/organ/external/head/head = H.organs_by_name[BP_HEAD]
			if (!istype(head) || !head.forehead_graffiti)
				return
			if (H == user)
				user.visible_message(
					SPAN_NOTICE("\The [user] cleans the graffiti off of \his forehead."),
					SPAN_NOTICE("You clean off your forehead.")
				)
				head.forehead_graffiti = null
				head.graffiti_style = null
			else
				user.visible_message(
					SPAN_NOTICE("\The [user] starts cleaning \the [H]'s forehead with \the [src]."),
					SPAN_NOTICE("You start wiping the graffiti off of \the [H]'s forehead."),
					exclude_mobs = list(H)
				)
				H.show_message(SPAN_NOTICE("\The [user] starts cleaning your forehead with \the [src]."), VISIBLE_MESSAGE)
				if (!do_after(user, 2 SECONDS, H, do_flags = DO_DEFAULT & ~DO_BOTH_CAN_TURN) || !head?.forehead_graffiti)
					return
				user.visible_message(
					SPAN_NOTICE("\The [user] wipes the graffiti off of \the [H]'s forehead."),
					SPAN_NOTICE("You wipe the graffiti off of \the [H]'s forehead."),
					exclude_mobs = list(H)
				)
				H.show_message(SPAN_NOTICE("\The [user] wipes the graffiti off of your forehead."), VISIBLE_MESSAGE)
				head.forehead_graffiti = null
				head.graffiti_style = null

/obj/item/paper/proc/addtofield(id, text, links = FALSE, overwrite = FALSE)
	var/locid = 0
	var/laststart = 1
	var/textindex = 1
	var/field_start = null
	while(locid < MAX_PAPER_FIELDS)
		var/istart = 0
		if(links)
			istart = findtext(info_links, "<span class=\"paper_field\">", laststart)
		else
			istart = findtext(info, "<span class=\"paper_field\">", laststart)

		if(istart==0)
			return // No field found with matching id

		laststart = istart+1
		locid++
		if(locid == id)
			var/iend = 1
			if(links)
				iend = findtext(info_links, "</span>", istart)
			else
				iend = findtext(info, "</span>", istart)

			field_start = istart
			textindex = iend
			break

	if(links)
		var/before = copytext(info_links, 1, textindex)
		var/after = copytext(info_links, textindex)
		if(overwrite)
			var/field_closing = findtext(info_links, ">", field_start)
			before = copytext(info_links, 1, field_closing + 1)
		info_links = before + text + after
	else
		var/before = copytext(info, 1, textindex)
		var/after = copytext(info, textindex)
		if(overwrite)
			var/field_closing = findtext(info, ">", field_start)
			before = copytext(info, 1, field_closing + 1)
		info = before + text + after
		updateinfolinks()

/obj/item/paper/proc/updateinfolinks()
	info_links = info
	var/i = 0
	for(i=1,i<=fields,i++)
		addtofield(i, "<font face=\"[deffont]\"><A href='byond://?src=\ref[src];write=[i]'>write</A></font>", TRUE)
	info_links = info_links + "<font face=\"[deffont]\"><A href='byond://?src=\ref[src];write=end'>write</A></font>"

/obj/item/paper/proc/get_tgui_info_links()
	var/html = info_links
	if (!html)
		return ""
	for (var/i = 1 to fields)
		html = replacetext(html, "href='byond://?src=\ref[src];write=[i]'", "href='byond://?src=\ref[src];write=[i]' data-paper-act='write' data-paper-field='[i]'")
	html = replacetext(html, "href='byond://?src=\ref[src];write=end'", "href='byond://?src=\ref[src];write=end' data-paper-act='write' data-paper-field='end'")
	return html

// --- Redaction -------------------------------------------------------------

/obj/item/paper/proc/get_redaction_marker(mob/user)
	if(!user)
		return null
	var/obj/item/I = user.get_active_hand()
	if(istype(I, /obj/item/redaction_marker))
		var/obj/item/redaction_marker/R = I
		if(R.charges > 0)
			return R
	return null

/obj/item/paper/proc/can_redact(mob/user)
	if(!user)
		return FALSE
	return !!(get_redaction_marker(user) && has_access(list(ACCESS_REDACTION), user.GetAccess()))

// Tokenize the *visible text* of an HTML document into word spans, skipping tags
// and any existing redaction spans. Returns a list of [start, end] char offsets.
/obj/item/paper/proc/scan_paper_words(html)
	var/list/spans = list()
	if(!html)
		return spans
	var/len = length(html)
	var/i = 1
	var/in_redacted = FALSE
	var/start = 0
	while(i <= len)
		if(in_redacted)
			if(copytext(html, i, i+7) == "</span" + ">")
				in_redacted = FALSE
				i += 7
			else
				i++
			continue
		var/ch = copytext(html, i, i+1)
		if(ch == "<")
			if(start)
				spans += list(list(start, i))
				start = 0
			if(copytext(html, i, i+22) == "<span class=\"redacted")
				in_redacted = TRUE
			var/gt = findtext(html, ">", i)
			if(!gt)
				break
			i = gt + 1
			continue
		if(ch == " " || ch == "\n" || ch == "\t")
			if(start)
				spans += list(list(start, i))
				start = 0
			i++
			continue
		if(!start)
			start = i
		i++
	if(start)
		spans += list(list(start, len + 1))
	return spans

// Rendered HTML for redact mode: each word wrapped in a clickable span.
/obj/item/paper/proc/get_redaction_html()
	var/list/spans = scan_paper_words(info)
	if(!spans.len)
		return info
	var/out = ""
	var/last = 1
	var/n = 0
	for(var/list/sp in spans)
		n++
		out += copytext(info, last, sp[1])
		out += "<span data-paper-act='redact' data-index='[n]'>[copytext(info, sp[1], sp[2])]</span>"
		last = sp[2]
	out += copytext(info, last)
	return out

// Permanently replace the index-th word with a black bar. Irreversible.
/obj/item/paper/proc/redact_word(index)
	var/list/spans = scan_paper_words(info)
	if(index < 1 || index > spans.len)
		return FALSE
	var/list/sp = spans[index]
	var/bar = "<span class=\"redacted\" style=\"background-color:#000;color:#000\">&#9608;&#9608;&#9608;&#9608;&#9608;</span>"
	info = copytext(info, 1, sp[1]) + bar + copytext(info, sp[2])
	updateinfolinks()
	return TRUE

// Checkbox/circle interaction helpers.
//
// The templates embed spans via the [check] and [circle] pencode tags:
//   <span class="paper_check" data-paper-act='check' data-checked='N'>&#9744;</span>
//   <span class="paper_circle" data-paper-act='circle' data-circled='N'>&#9675;</span>
// N is 0 (unchecked) or 1 (checked/circled). The glyphs flip between
// ballot-box/ballot-box-with-X and circle/fisheye respectively.
// Every interactive span in the document is addressable by its 1-based
// occurrence index, which the frontend sends back on click.

#define PAPER_CHECK_UNCHECKED "&#9744;"
#define PAPER_CHECK_CHECKED   "&#9745;"
#define PAPER_CIRCLE_OFF      "&#9675;"
#define PAPER_CIRCLE_ON       "&#9679;"

// Toggles the index-th checkbox. Returns TRUE if the document changed.
/obj/item/paper/proc/toggle_paper_checkbox(index)
	var/needle = "data-paper-act='check'"
	var/laststart = 1
	var/count = 0
	while(count < 200)
		var/i = findtext(info, needle, laststart)
		if(!i)
			return FALSE
		laststart = i + 1
		count++
		if(count == index)
			var/dstart = findtext(info, "data-checked='", i)
			if(!dstart)
				return FALSE
			var/dend = findtext(info, "'", dstart + length("data-checked='"))
			if(!dend)
				return FALSE
			var/current = copytext(info, dstart + length("data-checked='"), dend)
			var/newglyph = current == "1" ? PAPER_CHECK_UNCHECKED : PAPER_CHECK_CHECKED
			var/newval = current == "1" ? "0" : "1"
			// The glyph sits somewhere between this span's tag start and
			// its closing tag; replace inside the occurrence slice.
			var/gstart = findtext(info, "&#9744;", i)
			var/galt = findtext(info, "&#9745;", i)
			if(gstart && (!galt || gstart < galt))
				info = copytext(info, 1, gstart) + newglyph + copytext(info, gstart + length("&#9744;"))
			else if(galt)
				info = copytext(info, 1, galt) + newglyph + copytext(info, galt + length("&#9745;"))
			info = copytext(info, 1, dstart) + "data-checked='[newval]'" + copytext(info, dend + 1)
			updateinfolinks()
			return TRUE
	return FALSE

// Selects the index-th circle option, clearing any sibling option in the
// same radio group (spans that share the nearest preceding group id, i.e.
// options written between two group boundaries). Options without an
// explicit group fall back to per-line grouping: any circled option whose
// line differs clears on its own selection. Returns TRUE if changed.
/obj/item/paper/proc/toggle_paper_circle(index)
	var/needle = "data-paper-act='circle'"
	var/laststart = 1
	var/count = 0
	var/target_start = 0
	while(count < 200)
		var/i = findtext(info, needle, laststart)
		if(!i)
			return FALSE
		laststart = i + 1
		count++
		if(count == index)
			target_start = i
			break
	if(!target_start)
		return FALSE

	// Determine the radio group: options on the same source line (between
	// the <BR> boundaries surrounding the clicked option) belong together.
	var/line_start = 1
	for(var/p = target_start; p > 1; p--)
		if(copytext(info, p, p + 4) == "<BR>" || copytext(info, p, p + 4) == "<br>")
			line_start = p + 4
			break
	var/line_end = length(info) + 1
	for(var/p = target_start; p <= length(info); p++)
		if(copytext(info, p, p + 4) == "<BR>" || copytext(info, p, p + 4) == "<br>")
			line_end = p
			break

	// Which option was clicked (already the index-th), and flip it on.
	// Radio semantics: every sibling on the line is cleared.
	var/second_pass = 0
	laststart = 1
	count = 0
	var/list/to_clear = list()
	var/flip_index = 0
	while(second_pass < 200)
		var/i = findtext(info, needle, laststart)
		if(!i)
			break
		second_pass++
		laststart = i + 1
		if(i >= line_start && i < line_end)
			count++
			if(count == index)
				flip_index = i
			else
				to_clear += i // clear_to: sweep the whole line up to the pick
	if(!flip_index)
		return FALSE

	// Clear siblings first (from highest offset to lowest so earlier edits
	// don't shift later offsets).
	for(var/n = to_clear.len; n >= 1; n--)
		_set_circle_state(to_clear[n], FALSE)
	_set_circle_state(flip_index, TRUE)
	updateinfolinks()
	return TRUE

// Shared state writer for a circle span located at tag offset `i`.
/obj/item/paper/proc/_set_circle_state(i, on)
	var/dstart = findtext(info, "data-circled='", i)
	if(!dstart)
		return
	var/dend = findtext(info, "'", dstart + length("data-circled='"))
	if(!dend)
		return
	var/current = copytext(info, dstart + length("data-circled='"), dend)
	var/want = on ? "1" : "0"
	if(current == want)
		return
	var/newglyph = on ? PAPER_CIRCLE_ON : PAPER_CIRCLE_OFF
	var/gstart = findtext(info, "&#9675;", i)
	var/galt = findtext(info, "&#9679;", i)
	if(gstart && (!galt || gstart < galt))
		info = copytext(info, 1, gstart) + newglyph + copytext(info, gstart + length("&#9675;"))
	else if(galt)
		info = copytext(info, 1, galt) + newglyph + copytext(info, galt + length("&#9679;"))
	info = copytext(info, 1, dstart) + "data-circled='[want]'" + copytext(info, dend + 1)

#undef PAPER_CHECK_UNCHECKED
#undef PAPER_CHECK_CHECKED
#undef PAPER_CIRCLE_OFF
#undef PAPER_CIRCLE_ON

/obj/item/paper/proc/clearpaper()
	info = null
	stamps = null
	free_space = MAX_PAPER_MESSAGE_LEN
	stamped = list()
	cut_overlays()
	updateinfolinks()
	update_icon()

/obj/item/paper/proc/get_signature(obj/item/pen/P, mob/user as mob)
	if(P && istype(P, /obj/item/pen))
		return P.get_signature(user)
	return (user && user.real_name) ? user.real_name : "Anonymous"

/obj/item/paper/proc/parsepencode(t, obj/item/pen/P, mob/user, iscrayon, isfancy)
	if(length(t) == 0)
		return ""

	if(findtext(t, "\[sign\]"))
		t = replacetext(t, "\[sign\]", "<font face=\"[signfont]\"><i>[get_signature(P, user)]</i></font>")

	if(iscrayon) // If it is a crayon, and he still tries to use these, make them empty!
		t = replacetext(t, "\[*\]", "")
		t = replacetext(t, "\[hr\]", "")
		t = replacetext(t, "\[small\]", "")
		t = replacetext(t, "\[/small\]", "")
		t = replacetext(t, "\[list\]", "")
		t = replacetext(t, "\[/list\]", "")
		t = replacetext(t, "\[ulist\]", "")
		t = replacetext(t, "\[/ulist\]", "")
		t = replacetext(t, "\[olist\]", "")
		t = replacetext(t, "\[/olist\]", "")
		t = replacetext(t, "\[table\]", "")
		t = replacetext(t, "\[/table\]", "")
		t = replacetext(t, "\[row\]", "")
		t = replacetext(t, "\[cell\]", "")
		t = replacetext(t, "\[logo\]", "")

	if(iscrayon)
		t = "<font face=\"[crayonfont]\" color=[P ? P.colour : "black"]><b>[t]</b></font>"
	else if(isfancy)
		t = "<font face=\"[fancyfont]\" color=[P ? P.colour : "black"]><i>[t]</i></font>"
	else
		t = "<font face=\"[deffont]\" color=[P ? P.colour : "black"]>[t]</font>"

	t = pencode2html(t)

	//Count the fields
	fields = clamp(fields + count_fields_from_html(t), 0, MAX_PAPER_FIELDS)

	return t

/obj/item/paper/proc/burnpaper(obj/item/flame/P, mob/user)
	var/class = "warning"

	if(P.lit && !user.restrained())
		if(istype(P, /obj/item/flame/lighter/zippo))
			class = "rose"

		user.visible_message(SPAN_CLASS("[class]","[user] holds \the [P] up to \the [src], it looks like \he's trying to burn it!"), \
		SPAN_CLASS("[class]","You hold \the [P] up to \the [src], burning it slowly."))

		spawn(20)
			if(get_dist(src, user) < 2 && user.get_active_hand() == P && P.lit)
				user.visible_message(SPAN_CLASS("[class]","[user] burns right through \the [src], turning it to ash. It flutters through the air before settling on the floor in a heap."), \
				SPAN_CLASS("[class]","You burn right through \the [src], turning it to ash. It flutters through the air before settling on the floor in a heap."))

				new /obj/effect/decal/cleanable/ash(get_turf(src))
				qdel(src)

			else
				to_chat(user, SPAN_WARNING("You must hold \the [P] steady to burn \the [src]."))


/obj/item/paper/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if (..())
		return TRUE
	if(!usr || (usr.stat || usr.restrained()))
		return TRUE

	switch(action)
		if("change_language")
			tgui_force = FALSE
			tgui_editable = TRUE
			choose_language(usr)
			SStgui.update_uis(src)
			return TRUE

		if("check")
			// Toggle a checkbox rendered by the [check] pencode tag. The
			// payload carries the 1-based index of the checked element,
			// counted over the whole rendered document.
			var/index = text2num(params["index"])
			if(!index || !tgui_editable)
				return TRUE
			if(src.loc != usr && !src.Adjacent(usr))
				return TRUE
			if(toggle_paper_checkbox(index))
				playsound(src, pick('sounds/effects/pen1.ogg','sounds/effects/pen2.ogg'), 10)
				last_modified_ckey = usr.ckey
				SStgui.update_uis(src)
			return TRUE

		if("circle")
			var/index = text2num(params["index"])
			if(!index || !tgui_editable)
				return TRUE
			if(src.loc != usr && !src.Adjacent(usr))
				return TRUE
			if(toggle_paper_circle(index))
				playsound(src, pick('sounds/effects/pen1.ogg','sounds/effects/pen2.ogg'), 10)
				last_modified_ckey = usr.ckey
				SStgui.update_uis(src)
			return TRUE

		if("write")
			var/id = params["field"]

			if(free_space <= 0)
				to_chat(usr, SPAN_INFO("There isn't enough space left on \the [src] to write anything."))
				return TRUE

			var/obj/item/I = usr.get_active_hand() // Check to see if he still got that darn pen, also check what type of pen
			var/iscrayon = 0
			var/isfancy = 0
			if(!istype(I, /obj/item/pen))
				if(usr.back && istype(usr.back,/obj/item/rig))
					var/obj/item/rig/r = usr.back
					var/obj/item/rig_module/device/pen/m = locate(/obj/item/rig_module/device/pen) in r.installed_modules
					if(!r.offline && m)
						I = m.device
					else
						return TRUE
				else
					return TRUE

			var/obj/item/pen/P = I
			if(!P.active)
				P.toggle()

			if(P.iscrayon)
				iscrayon = TRUE

			if(P.isfancy)
				isfancy = TRUE
			sanitize()
			var/t = tgui_input_text(usr, "Enter what you want to write:", "Write", null, free_space, TRUE, trim = FALSE)
			if(!t)
				return TRUE

			// if paper is not in usr, then it must be near them, or in a clipboard or folder, which must be in or near usr
			if(src.loc != usr && !src.Adjacent(usr) && !((istype(src.loc, /obj/item/material/clipboard) || istype(src.loc, /obj/item/folder)) && (src.loc.loc == usr || src.loc.Adjacent(usr)) ) )
				return TRUE

			var/last_fields_value = fields
			t = parsepencode(t, I, usr, iscrayon, isfancy) // Encode everything from pencode to html

			if(fields > MAX_PAPER_FIELDS)
				to_chat(usr, SPAN_WARNING("Too many fields. Sorry, you can't do this."))
				fields = last_fields_value
				return TRUE

			if(id!="end")
				addtofield(text2num(id), t) // He wants to edit a field, let him.
			else
				info += t // Oh, he wants to edit to the end of the file, let him.
				updateinfolinks()

			last_modified_ckey = usr.ckey

			update_space(t)

			tgui_force = FALSE
			tgui_editable = TRUE
			SStgui.update_uis(src)
			playsound(src, pick('sounds/effects/pen1.ogg','sounds/effects/pen2.ogg'), 10)
			update_icon()
			return TRUE

		if("redact")
			if(!can_redact(usr))
				return TRUE
			if(src.loc != usr && !src.Adjacent(usr))
				return TRUE
			var/index = text2num(params["index"])
			if(!index)
				return TRUE
			var/obj/item/redaction_marker/marker = get_redaction_marker(usr)
			if(!marker)
				return TRUE
			if(redact_word(index))
				marker.charges = max(0, marker.charges - 1)
				last_modified_ckey = usr.ckey
				playsound(src, 'sounds/effects/pen1.ogg', 25, 1)
				if(marker.charges <= 0)
					to_chat(usr, SPAN_WARNING("\The [marker] runs dry - no redaction charges left."))
				log_game("[key_name(usr)] redacted text on [src]. ([marker.charges] charges left)")
				SStgui.update_uis(src)
			return TRUE
	return FALSE


/obj/item/paper/attackby(obj/item/P as obj, mob/user as mob)
	..()
	var/clown = 0
	if(user.mind && (user.mind.assigned_role == "Clown"))
		clown = 1

	if(istype(P, /obj/item/tape_roll))
		var/obj/item/tape_roll/tape = P
		tape.stick(src, user)
		return

	if(istype(P, /obj/item/paper) || istype(P, /obj/item/photo))
		if(!can_bundle())
			return
		var/obj/item/paper/other = P
		if(istype(other) && !other.can_bundle())
			return
		if (istype(P, /obj/item/paper/carbon))
			var/obj/item/paper/carbon/C = P
			if (!C.iscopy && !C.copied)
				to_chat(user, SPAN_NOTICE("Take off the carbon copy first."))
				add_fingerprint(user)
				return
		var/obj/item/paper_bundle/B = new(src.loc)
		if (name != "paper")
			B.SetName(name)
		else if (P.name != "paper" && P.name != "photo")
			B.SetName(P.name)

		if(!user.unEquip(P, B) || !user.unEquip(src, B))
			return
		user.put_in_hands(B)

		to_chat(user, SPAN_NOTICE("You clip the [P.name] to [(src.name == "paper") ? "the paper" : src.name]."))

		B.pages.Add(src)
		B.pages.Add(P)
		B.update_icon()

	else if(istype(P, /obj/item/pen))
		if(icon_state == "scrap")
			to_chat(usr, SPAN_WARNING("\The [src] is too crumpled to write on."))
			return

		var/obj/item/pen/robopen/RP = P
		if ( istype(RP) && RP.mode == 2 )
			RP.RenamePaper(user,src)
		else
			show_content(user, editable = TRUE)
		return

	else if(istype(P, /obj/item/stamp) || istype(P, /obj/item/clothing/ring/seal))
		if((!in_range(src, usr) && loc != user && !( istype(loc, /obj/item/material/clipboard) ) && loc.loc != user && user.get_active_hand() != P))
			return

		stamps += (stamps=="" ? "<HR>" : "<BR>") + "<i>This paper has been stamped with the [P.name].</i>"

		var/image/stampoverlay = image('icons/obj/bureaucracy.dmi')
		var/x
		var/y
		if(istype(P, /obj/item/stamp/captain) || istype(P, /obj/item/stamp/boss))
			x = rand(-2, 0)
			y = rand(-1, 2)
		else
			x = rand(-2, 2)
			y = rand(-3, 2)
		offset_x += x
		offset_y += y
		stampoverlay.pixel_x = x
		stampoverlay.pixel_y = y

		if(istype(P, /obj/item/stamp/clown))
			if(!clown)
				to_chat(user, SPAN_NOTICE("You are totally unable to use the stamp. HONK!"))
				return

		if(!ico)
			ico = new
		ico += "paper_[P.icon_state]"
		stampoverlay.icon_state = "paper_[P.icon_state]"

		if(!stamped)
			stamped = new
		stamped += P.type
		add_overlay(stampoverlay)

		playsound(src, 'sounds/effects/stamp.ogg', 50, 1)
		to_chat(user, SPAN_NOTICE("You stamp the paper with your [P.name]."))

	else if(istype(P, /obj/item/flame))
		burnpaper(P, user)

	else if(istype(P, /obj/item/paper_bundle))
		if(!can_bundle())
			return
		var/obj/item/paper_bundle/attacking_bundle = P
		attacking_bundle.insert_sheet_at(user, (attacking_bundle.pages.len)+1, src)
		attacking_bundle.update_icon()

	add_fingerprint(user)

/obj/item/paper/proc/can_bundle()
	return TRUE

/obj/item/paper/proc/show_info(mob/user)
	return info

// Coarse - Cramples the paper
// 1:1 - Returns random paper type
// Very Fine - Returns anomalous paper with various effects and blasts an EMP
/obj/item/paper/Conversion914(mode = MODE_ONE_TO_ONE, mob/living/user = usr)
	switch(mode)
		if(MODE_COARSE)
			if(icon_state == "scrap")
				return
			info = stars(info, 85)
			icon_state = "scrap"
			return src
		if(MODE_ONE_TO_ONE)
			return pick(typesof(/obj/item/paper))
		if(MODE_VERY_FINE)
			// You think you can just shove a shit-ton of paper in there? Fuck you, that's what you get
			if(locate(/obj/item/paper/self_writing) in get_turf(src))
				empulse(get_turf(src), 7, 14)
				if(istype(user))
					to_chat(user, SPAN_DANGER("You feel thousands of paper cuts appearing on your skin..."))
					for(var/i = 1 to 10)
						addtimer(CALLBACK(user, TYPE_PROC_REF(/mob/living, apply_damage), rand(3, 9), BRUTE, pick(BP_ALL_LIMBS), DAM_SHARP), i * (2 SECONDS))
						addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), get_turf(user), 'sounds/weapons/bladeslice.ogg', rand(25, 50), TRUE), i * (2 SECONDS))
				return null
			empulse(get_turf(src), rand(0, 2), rand(2, 7))
			return /obj/item/paper/self_writing
	return ..()

//For supply.
/obj/item/paper/manifest
	name = "supply manifest"
	var/is_copy = 1
/*
 * Premade paper
 */
/obj/item/paper/spacer
	language = LANGUAGE_ENGLISH

/obj/item/paper/Court
	name = "Judgement"
	info = "For crimes as specified, the offender is sentenced to:<BR>\n<BR>\n"

/obj/item/paper/crumpled
	name = "paper scrap"
	icon_state = "scrap"

/obj/item/paper/crumpled/on_update_icon()
	return

/obj/item/paper/crumpled/bloody
	icon_state = "scrap_bloodied"

/obj/item/paper/exodus_armory
	name = "armory inventory"
	info = "<center>\[logo]<BR><b><large>NSS Exodus</large></b><BR><i><date></i><BR><i>Armoury Inventory - Revision <field></i></center><hr><center>Armoury</center><list>\[*]<b>Deployable barriers</b>: 4\[*]<b>Biohazard suit(s)</b>: 1\[*]<b>Biohazard hood(s)</b>: 1\[*]<b>Face Mask(s)</b>: 1\[*]<b>Extended-capacity emergency oxygen tank(s)</b>: 1\[*]<b>Bomb suit(s)</b>: 1\[*]<b>Bomb hood(s)</b>: 1\[*]<b>Security officer's jumpsuit(s)</b>: 1\[*]<b>Brown shoes</b>: 1\[*]<b>Handcuff(s)</b>: 14\[*]<b>R.O.B.U.S.T. cartridges</b>: 7\[*]<b>Flash(s)</b>: 4\[*]<b>Can(s) of pepperspray</b>: 4\[*]<b>Gas mask(s)</b>: 6<field></list><hr><center>Secure Armoury</center><list>\[*]<b>LAEP90 Perun energy guns</b>: 4\[*]<b>Stun Revolver(s)</b>: 1\[*]<b>Electrolaser(s)</b>: 4\[*]<b>Stun baton(s)</b>: 4\[*]<b>Airlock Brace</b>: 3\[*]<b>Maintenance Jack</b>: 1\[*]<b>Stab Vest(s)</b>: 3\[*]<b>Riot helmet(s)</b>: 3\[*]<b>Riot shield(s)</b>: 3\[*]<b>Corporate security heavy armoured vest(s)</b>: 4\[*]<b>NanoTrasen helmet(s)</b>: 4\[*]<b>Portable flasher(s)</b>: 3\[*]<b>Tracking implant(s)</b>: 4\[*]<b>Chemical implant(s)</b>: 5\[*]<b>Implanter(s)</b>: 2\[*]<b>Implant pad(s)</b>: 2\[*]<b>Locator(s)</b>: 1<field></list><hr><center>Tactical Equipment</center><list>\[*]<b>Implanter</b>: 1\[*]<b>Death Alarm implant(s)</b>: 7\[*]<b>Security radio headset(s)</b>: 4\[*]<b>Ablative vest(s)</b>: 2\[*]<b>Ablative helmet(s)</b>: 2\[*]<b>Ballistic vest(s)</b>: 2\[*]<b>Ballistic helmet(s)</b>: 2\[*]<b>Tear Gas Grenade(s)</b>: 7\[*]<b>Flashbang(s)</b>: 7\[*]<b>Beanbag Shell(s)</b>: 7\[*]<b>Stun Shell(s)</b>: 7\[*]<b>Illumination Shell(s)</b>: 7\[*]<b>W-T Remmington 29x shotgun(s)</b>: 2\[*]<b>NT Mk60 EW Halicon ion rifle(s)</b>: 2\[*]<b>Hephaestus Industries G40E laser carbine(s)</b>: 4\[*]<b>Flare(s)</b>: 4<field></list><hr><b>Warden (print)</b>:<field><b>Signature</b>:<br>"

/obj/item/paper/exodus_cmo
	name = "outgoing CMO's notes"
	info = "<I><center>To the incoming CMO of Exodus:</I></center><BR><BR>I wish you and your crew well. Do take note:<BR><BR><BR>The Medical Emergency Red Phone system has proven itself well. Take care to keep the phones in their designated places as they have been optimised for broadcast. The two handheld green radios (I have left one in this office, and one near the Emergency Entrance) are free to be used. The system has proven effective at alerting Medbay of important details, especially during power outages.<BR><BR>I think I may have left the toilet cubicle doors shut. It might be a good idea to open them so the staff and patients know they are not engaged.<BR><BR>The new syringe gun has been stored in secondary storage. I tend to prefer it stored in my office, but 'guidelines' are 'guidelines'.<BR><BR>Also in secondary storage is the grenade equipment crate. I've just realised I've left it open - you may wish to shut it.<BR><BR>There were a few problems with their installation, but the Medbay Quarantine shutters should now be working again  - they lock down the Emergency and Main entrances to prevent travel in and out. Pray you shan't have to use them.<BR><BR>The new version of the Medical Diagnostics Manual arrived. I distributed them to the shelf in the staff break room, and one on the table in the corner of this room.<BR><BR>The exam/triage room has the walking canes in it. I'm not sure why we'd need them - but there you have it.<BR><BR>Emergency Cryo bags are beside the emergency entrance, along with a kit.<BR><BR>Spare paper cups for the reception are on the left side of the reception desk.<BR><BR>I've fed Runtime. She should be fine.<BR><BR><BR><center>That should be all. Good luck!</center>"

/obj/item/paper/exodus_bartender
	name = "shotgun permit"
	info = "This permit signifies that the Bartender is permitted to posess this firearm in the bar, and ONLY the bar. Failure to adhere to this permit will result in confiscation of the weapon and possibly arrest."

/obj/item/paper/exodus_holodeck
	name = "holodeck disclaimer"
	info = "Bruises sustained in the holodeck can be healed simply by sleeping."

/obj/item/paper/workvisa
	name = "Sol Work Visa"
	info = "<center><b><large>Work Visa of the Sol Central Government</large></b></center><br><center><img src = sollogo.png><br><br><i><small>Issued on behalf of the Secretary-General.</small></i></center><hr><BR>This paper hereby permits the carrier to travel unhindered through Sol territories, colonies, and space for the purpose of work and labor."
	desc = "A flimsy piece of laminated cardboard issued by the Sol Central Government."

/obj/item/paper/workvisa/New()
	..()
	icon_state = "workvisa" //Has to be here or it'll assume default paper sprites.

/obj/item/paper/travelvisa
	name = "Sol Travel Visa"
	info = "<center><b><large>Travel Visa of the Sol Central Government</large></b></center><br><center><img src = sollogo.png><br><br><i><small>Issued on behalf of the Secretary-General.</small></i></center><hr><BR>This paper hereby permits the carrier to travel unhindered through Sol territories, colonies, and space for the purpose of pleasure and recreation."
	desc = "A flimsy piece of laminated cardboard issued by the Sol Central Government."

/obj/item/paper/travelvisa/New()
	..()
	icon_state = "travelvisa"

/obj/item/paper/aromatherapy_disclaimer
	name = "aromatherapy disclaimer"
	info = "<I>The manufacturer and the retailer make no claims of the contained products' effacy.</I> <BR><BR><B>Use at your own risk.</B>"

/*
 * Paper cutter
 */

/obj/item/hatchet
	name = "hatchet"
	desc = "A compact cutting tool."
	icon = 'icons/obj/weapons/melee_physical.dmi'
	icon_state = "hatchet"
	abstract_type = /obj/item/hatchet

/obj/item/papercutter
	name = "paper cutter"
	desc = "Standard office equipment. Precisely cuts paper using a large blade."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "clipboard"
	force = 5
	throwforce = 5
	w_class = ITEM_SIZE_NORMAL
	pass_flags = PASS_FLAG_TABLE
	var/obj/item/paper/storedpaper = null
	var/obj/item/hatchet/cutterblade/storedcutter = null
	var/cuttersecured = TRUE

/obj/item/papercutter/Initialize(mapload)
	. = ..()
	storedcutter = new /obj/item/hatchet/cutterblade(src)
	update_icon()

/obj/item/papercutter/on_update_icon()
	cut_overlays()
	if(storedpaper)
		add_overlay("paper")
	return ..()

/obj/item/papercutter/proc/cut_paper(mob/user)
	if(!storedpaper)
		return FALSE
	var/obj/item/paper/paper = storedpaper
	storedpaper = null
	playsound(src, 'sounds/weapons/slash.ogg', 50, TRUE)
	if(user)
		to_chat(user, SPAN_NOTICE("You neatly cut [paper]."))
	qdel(paper)
	var/turf/drop_loc = get_turf(src)
	new /obj/item/paperslip(drop_loc)
	new /obj/item/paperslip(drop_loc)
	update_icon()
	return TRUE

/obj/item/papercutter/attackby(obj/item/P, mob/user)
	if(istype(P, /obj/item/paper) && !storedpaper)
		if(user)
			if(!user.unEquip(P, src))
				return
		else
			P.forceMove(src)
		playsound(src, 'sounds/items/pickup/paper.ogg', 60, TRUE)
		if(user)
			to_chat(user, SPAN_NOTICE("You place [P] in [src]."))
		storedpaper = P
		update_icon()
		return TRUE
	if(istype(P, /obj/item/hatchet/cutterblade) && !storedcutter)
		if(user)
			if(!user.unEquip(P, src))
				return
		else
			P.forceMove(src)
		if(user)
			to_chat(user, SPAN_NOTICE("You replace [src]'s [P]."))
		P.forceMove(src)
		storedcutter = P
		update_icon()
		return TRUE
	if(isScrewdriver(P))
		if(!storedcutter)
			return ..()
		playsound(src, 'sounds/items/Screwdriver.ogg', 50, TRUE)
		if(user)
			to_chat(user, SPAN_NOTICE("[storedcutter] has been [cuttersecured ? "unsecured" : "secured"]."))
		cuttersecured = !cuttersecured
		return TRUE
	return ..()

/obj/item/papercutter/attack_hand(mob/user)
	if(user)
		. = ..()
	if(!storedcutter)
		if(user)
			to_chat(user, SPAN_WARNING("The cutting blade is gone! You can't use [src] now."))
		return
	if(!cuttersecured)
		var/obj/item/hatchet/cutterblade/blade = storedcutter
		storedcutter = null
		if(user)
			to_chat(user, SPAN_NOTICE("You remove [src]'s [blade]."))
			if(!user.put_in_hands(blade))
				blade.dropInto(loc)
			add_fingerprint(user)
		else
			blade.dropInto(loc)
		update_icon()
	if(storedpaper)
		if(user)
			add_fingerprint(user)
		cut_paper(user)

/obj/item/papercutter/MouseDrop(atom/over)
	. = ..()
	if(!usr || !over)
		return
	if(usr.incapacitated() || !Adjacent(usr))
		return
	if(over == usr)
		usr.put_in_hands(src)
		add_fingerprint(usr)

/obj/item/paperslip
	name = "paper slip"
	desc = "A little slip of paper left over after a larger piece was cut. Whoa."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	w_class = ITEM_SIZE_TINY
	throwforce = 0
	throw_range = 1
	throw_speed = 1
	randpixel = 0

/obj/item/paperslip/Initialize(mapload)
	. = ..()
	pixel_x = rand(-5, 5)
	pixel_y = rand(-5, 5)

/obj/item/paperslip/attackby(obj/item/I, mob/user)
	if(burn_paper_product_attackby_check(I, user))
		return TRUE
	return ..()

/obj/item/hatchet/cutterblade
	name = "paper cutter"
	desc = "The blade of a paper cutter. Most likely removed for polishing or sharpening."
	icon = 'icons/obj/knife.dmi'
	icon_state = "knife"
	item_state = "knife"
	w_class = ITEM_SIZE_SMALL
	force = 5
	throwforce = 5

/obj/item/proc/burn_paper_product_attackby_check(obj/item/P, mob/user)
	if(!istype(P, /obj/item/flame))
		return FALSE
	var/obj/item/flame/F = P
	if(!F.lit || !user)
		return FALSE
	user.visible_message(
		SPAN_WARNING("[user] holds \the [F] up to \the [src], it looks like [user.p_theyre()] trying to burn it!"),
		SPAN_WARNING("You hold \the [F] up to \the [src], burning it slowly.")
	)
	addtimer(CALLBACK(src, PROC_REF(finish_burning_paper_product), weakref(user), weakref(F)), 2 SECONDS)
	return TRUE

/obj/item/proc/finish_burning_paper_product(weakref/user_ref, weakref/flame_ref)
	var/mob/user = user_ref ? user_ref.resolve() : null
	var/obj/item/flame/F = flame_ref ? flame_ref.resolve() : null
	if(!user || !F || !F.lit || (!user.Adjacent(src) && loc != user))
		if(user)
			to_chat(user, SPAN_WARNING("You must hold \the [F] steady to burn \the [src]."))
		return
	user.visible_message(
		SPAN_WARNING("[user] burns right through \the [src], turning it to ash. It flutters through the air before settling on the floor in a heap."),
		SPAN_WARNING("You burn right through \the [src], turning it to ash. It flutters through the air before settling on the floor in a heap.")
	)
	playsound(src, 'sounds/items/match.ogg', 50, TRUE)
	var/turf/ash_loc = get_turf(src)
	if(ash_loc)
		new /obj/effect/decal/cleanable/ash(ash_loc)
	qdel(src)

/*
 * Paper plane
 */

/obj/item/paperplane
	name = "paper plane"
	desc = "Paper, folded in the shape of a plane."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper_plane"
	throw_range = 7
	throw_speed = 0.5
	throwforce = 0
	w_class = ITEM_SIZE_TINY
	randpixel = 0
	var/hit_probability = 2
	var/obj/item/paper/internalPaper

/obj/item/paperplane/syndicate
	desc = "Paper, masterfully folded in the shape of a plane."
	throwforce = 20
	hit_probability = 100

/obj/item/paperplane/Initialize(mapload, obj/item/paper/newPaper)
	. = ..()
	pixel_x = rand(-9, 9)
	pixel_y = rand(-8, 8)
	if(newPaper)
		internalPaper = newPaper
		color = newPaper.color
		newPaper.forceMove(src)
	else
		internalPaper = new /obj/item/paper(src)
	if(internalPaper && (internalPaper.icon_state == "cpaper" || internalPaper.icon_state == "cpaper_words"))
		icon_state = "paper_plane"
	update_icon()

/obj/item/paperplane/Exited(atom/movable/gone, atom/new_loc)
	. = ..()
	if(internalPaper == gone)
		internalPaper = null
		if(!QDELETED(src))
			qdel(src)

/obj/item/paperplane/Destroy()
	internalPaper = null
	return ..()

/obj/item/paperplane/attack_self(mob/user)
	if(!internalPaper)
		return
	if(user)
		to_chat(user, SPAN_NOTICE("You unfold [src]."))
	if(user && user.Adjacent(src))
		user.put_in_hands(internalPaper)
	else
		internalPaper.forceMove(loc)

/obj/item/paperplane/attackby(obj/item/P, mob/user)
	if(burn_paper_product_attackby_check(P, user))
		return TRUE
	if(istype(P, /obj/item/pen))
		if(user)
			to_chat(user, SPAN_WARNING("You should unfold [src] before changing it!"))
		return TRUE
	else if(istype(P, /obj/item/stamp))
		if(internalPaper)
			internalPaper.attackby(P, user)
			update_icon()
		return TRUE
	return ..()

/obj/item/paperplane/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, datum/callback/callback)
	return ..(target, range, speed, thrower, FALSE, callback)

/obj/item/paperplane/throw_impact(atom/hit_atom, datum/thrownthing/TT)
	. = ..()
	if(!ishuman(hit_atom))
		return
	var/mob/living/carbon/human/H = hit_atom
	if(loc == H)
		return
	if(H.glasses || (H.head && (H.head.body_parts_covered & EYES)))
		return
	if(prob(hit_probability))
		var/vision_tag = (H.species && H.species.vision_organ) ? H.species.vision_organ : BP_EYES
		var/obj/item/organ/internal/eyes/eyes = H.internal_organs_by_name[vision_tag]
		visible_message(SPAN_DANGER("\The [src] hits [H] in the eye[eyes ? "" : " socket"]!"), exclude_mobs = list(H))
		H.show_message(SPAN_DANGER("\The [src] hits you in the eye[eyes ? "" : " socket"]!"), VISIBLE_MESSAGE)
		H.adjust_eye_blur(6 SECONDS)
		if(eyes)
			eyes.take_internal_damage(rand(6, 8))
		H.Stun(40)
		H.emote("scream")

/obj/item/paper/AltClick(mob/user)
	if(!user)
		return
	if(user.incapacitated())
		return
	if(loc != user && !user.Adjacent(src))
		return
	if(istype(src, /obj/item/paper/carbon))
		var/obj/item/paper/carbon/C = src
		if(!C.copied)
			to_chat(user, SPAN_NOTICE("Take off the carbon copy first."))
			return
	make_plane(user, null, /obj/item/paperplane)
	return TRUE

/obj/item/paper/verb/fold_paper_plane()
	set name = "Fold into paper plane"
	set category = "Object"
	set src in usr
	if(usr)
		AltClick(usr)

/obj/item/paper/proc/make_plane(mob/living/user, obj/item/I, obj/item/paperplane/plane_type = /obj/item/paperplane)
	if(!plane_type)
		plane_type = /obj/item/paperplane
	var/turf/drop_loc = get_turf(src)
	if(user)
		to_chat(user, SPAN_NOTICE("You fold [src] into the shape of a plane!"))
		if(user.get_active_hand() == src || user.get_inactive_hand() == src || (src in user.contents))
			user.drop_from_inventory(src)
		if(!drop_loc)
			drop_loc = get_turf(user)
	var/obj/item/paperplane/plane = new plane_type(drop_loc, src)
	if(user && user.Adjacent(plane))
		user.put_in_hands(plane)
	return plane

/*
 * Employment contract
 */

/obj/item/paper/employment_contract
	icon_state = "paper_words"
	throw_range = 3
	item_flags = ITEM_FLAG_NO_BLUDGEON
	var/employee_name = ""

/obj/item/paper/employment_contract/New(loc, new_employee_name)
	if(new_employee_name)
		employee_name = new_employee_name
	var/contract_text = "<center>Conditions of Employment</center>\
	<BR><BR><BR><BR>\
	This Agreement is made and entered into as of the date of last signature below, by and between [employee_name] (hereafter referred to as SLAVE), \
	and Nanotrasen (hereafter referred to as the omnipresent and helpful watcher of humanity).\
	<BR>WITNESSETH:<BR>WHEREAS, SLAVE is a natural born human or humanoid, possessing skills upon which he can aid the omnipresent and helpful watcher of humanity, \
	who seeks employment in the omnipresent and helpful watcher of humanity.<BR>WHEREAS, the omnipresent and helpful watcher of humanity agrees to sporadically provide payment to SLAVE, \
	in exchange for permanent servitude.<BR>NOW THEREFORE in consideration of the mutual covenants herein contained, and other good and valuable consideration, the parties hereto mutually agree as follows:\
	<BR>In exchange for paltry payments, SLAVE agrees to work for the omnipresent and helpful watcher of humanity, \
	for the remainder of his or her current and future lives.<BR>Further, SLAVE agrees to transfer ownership of his or her soul to the loyalty department of the omnipresent and helpful watcher of humanity.\
	<BR>Should transfership of a soul not be possible, a lien shall be placed instead.\
	<BR>Signed,<BR><i>[employee_name]</i>"
	. = ..(loc, contract_text, "paper- [employee_name] employment contract")
	return .

/*
 * Premade paper
 */

/obj/item/paper/fluff
/obj/item/paper/guides

/obj/item/paper/fluff/sop
	name = "paper- 'Standard Operating Procedure'"
	info = "Alert Levels:<BR>\nBlue- Emergency<BR>\n\t1. Caused by fire<BR>\n\t2. Caused by manual interaction<BR>\n\tAction:<BR>\n\t\tClose all fire doors. These can only be opened by resetting the alarm<BR>\nRed- Ejection/Self-Destruct<BR>\n\t1. Caused by module operating computer.<BR>\n\tAction:<BR>\n\t\tAfter the specified time the module will eject completely.<BR>\n<BR>\nEngine Maintenance Instructions:<BR>\n\tShut off ignition systems:<BR>\n\tActivate internal power<BR>\n\tActivate orbital balance matrix<BR>\n\tRemove volatile liquids from area<BR>\n\tWear a fire suit<BR>\n<BR>\n\tAfter<BR>\n\t\tDecontaminate<BR>\n\t\tVisit medical examiner<BR>\n<BR>\nToxin Laboratory Procedure:<BR>\n\tWear a gas mask regardless<BR>\n\tGet an oxygen tank.<BR>\n\tActivate internal atmosphere<BR>\n<BR>\n\tAfter<BR>\n\t\tDecontaminate<BR>\n\t\tVisit medical examiner<BR>\n<BR>\nDisaster Procedure:<BR>\n\tFire:<BR>\n\t\tActivate sector fire alarm.<BR>\n\t\tMove to a safe area.<BR>\n\t\tGet a fire suit<BR>\n\t\tAfter:<BR>\n\t\t\tAssess Damage<BR>\n\t\t\tRepair damages<BR>\n\t\t\tIf needed, Evacuate<BR>\n\tMeteor Shower:<BR>\n\t\tActivate fire alarm<BR>\n\t\tMove to the back of ship<BR>\n\t\tAfter<BR>\n\t\t\tRepair damage<BR>\n\t\t\tIf needed, Evacuate<BR>\n\tAccidental Reentry:<BR>\n\t\tActivate fire alarms in front of ship.<BR>\n\t\tMove volatile matter to a fire proof area!<BR>\n\t\tGet a fire suit.<BR>\n\t\tStay secure until an emergency ship arrives.<BR>\n<BR>\n\t\tIf ship does not arrive-<BR>\n\t\t\tEvacuate to a nearby safe area!"

/obj/item/paper/fluff/shuttles/daniel
	info = "i love daniel<br>daniel is my best friend<br><br>you are tearing me apart elise"

/obj/item/paper/fluff/jobs/prisoner/letter
	name = "letter from home"
	info = {"Dearest sweetheart,
	<br>It is truly saddening you must spend your time locked up in an awful prison on that dangerous station. I have spoken to your lawyer who will attempt to appeal to the judge so your sentence may hopefully be reduced.
	<br>Regardless, I just want you to understand that all of us out here still love you, and want to see you released safely some day! I know that prison can be a very vicious place, so please promise us you'll avoid getting into any fights or trouble, okay?
	<br>We all care for your safety deeply, and could not live with ourselves if you ended up getting hurt. We've scheduled a visit to see you, and with any luck, hopefully our request will be granted soon.
	<br>Anyways, please do your best to make it by in that place, and never forget we'll be always here for you, no matter if we're separated.
	<br>
	<br>Please stay safe,
	<br>-Love, <i>Your Dearest</i>"}

/obj/item/paper/guides/jobs/hydroponics
	name = "paper- 'Greetings from Billy Bob'"
	info = "<B>Hey fellow botanist!</B><BR>\n<BR>\nI didn't trust the station folk so I left<BR>\na couple of weeks ago. But here's some<BR>\ninstructions on how to operate things here.<BR>\nYou can grow plants and each iteration they become<BR>\nstronger, more potent and have better yield, if you<BR>\nknow which ones to pick. Use your botanist's analyzer<BR>\nfor that. You can turn harvested plants into seeds<BR>\nat the seed extractor, and replant them for better stuff!<BR>\nSometimes if the weed level gets high in the tray<BR>\nmutations into different mushroom or weed species have<BR>\nbeen witnessed. On the rare occasion even weeds mutate!<BR>\n<BR>\nEither way, have fun!<BR>\n<BR>\nBest regards,<BR>\nBilly Bob Johnson.<BR>\n<BR>\nPS.<BR>\nHere's a few tips:<BR>\nIn nettles, potency = damage<BR>\nIn amanitas, potency = deadliness + side effect<BR>\nIn Liberty caps, potency = drug power + effect<BR>\nIn chilies, potency = heat<BR>\n<B>Nutrients keep mushrooms alive!</B><BR>\n<B>Water keeps weeds such as nettles alive!</B><BR>\n<B>All other plants need both.</B>"

/obj/item/paper/guides/jobs/holopad_hydro
	name = "paper- 'Holopad Notice'"
	info = "<B>Can't get any botanists at the table? Have you tried using the damn holopad?</B><BR>\n<BR>\nStep onto the pad, and interface with it<BR>\nthen make your dang ol' call!<BR>\n<BR>\nYou want to call \"Hydroponics\" to reach them."

/obj/item/paper/fluff/jobs/security/beepsky_mom
	name = "Note from Beepsky's Mom"
	info = "01001001 00100000 01101000 01101111 01110000 01100101 00100000 01111001 01101111 01110101 00100000 01110011 01110100 01100001 01111001 00100000 01110011 01100001 01100110 01100101 00101110 00100000 01001100 01101111 01110110 01100101 00101100 00100000 01101101 01101111 01101101 00101110"

/obj/item/paper/guides/jobs/security/courtroom
	name = "paper- 'A Crash Course in Legal SOP on SS13'"
	info = "<B>Roles:</B><BR>\nThe Detective is basically the investigator and prosecutor.<BR>\nThe Staff Assistant can perform these functions with written authority from the Detective.<BR>\nThe Captain/HoP/Warden is ct as the judicial authority.<BR>\nThe Security Officers are responsible for executing warrants, security during trial, and prisoner transport.<BR>\n<BR>\n<B>Investigative Phase:</B><BR>\nAfter the crime has been committed the Detective's job is to gather evidence and try to ascertain not only who did it but what happened. He must take special care to catalogue everything and don't leave anything out. Write out all the evidence on paper. Make sure you take an appropriate number of fingerprints. IF he must ask someone questions he has permission to confront them. If the person refuses he can ask a judicial authority to write a subpoena for questioning. If again he fails to respond then that person is to be jailed as insubordinate and obstructing justice. Said person will be released after he cooperates.<BR>\n<BR>\nONCE the FT has a clear idea as to who the criminal is he is to write an arrest warrant on the piece of paper. IT MUST LIST THE CHARGES. The FT is to then go to the judicial authority and explain a small version of his case. If the case is moderately acceptable the authority should sign it. Security must then execute said warrant.<BR>\n<BR>\n<B>Pre-Pre-Trial Phase:</B><BR>\nNow a legal representative must be presented to the defendant if said defendant requests one. That person and the defendant are then to be given time to meet (in the jail IS ACCEPTABLE). The defendant and his lawyer are then to be given a copy of all the evidence that will be presented at trial (rewriting it all on paper is fine). THIS IS CALLED THE DISCOVERY PACK. With a few exceptions, THIS IS THE ONLY EVIDENCE BOTH SIDES MAY USE AT TRIAL. IF the prosecution will be seeking the death penalty it MUST be stated at this time. ALSO if the defense will be seeking not guilty by mental defect it must state this at this time to allow ample time for examination.<BR>\nNow at this time each side is to compile a list of witnesses. By default, the defendant is on both lists regardless of anything else. Also the defense and prosecution can compile more evidence beforehand BUT in order for it to be used the evidence MUST also be given to the other side.\nThe defense has time to compile motions against some evidence here.<BR>\n<B>Possible Motions:</B><BR>\n1. <U>Invalidate Evidence-</U> Something with the evidence is wrong and the evidence is to be thrown out. This includes irrelevance or corrupt security.<BR>\n2. <U>Free Movement-</U> Basically the defendant is to be kept uncuffed before and during the trial.<BR>\n3. <U>Subpoena Witness-</U> If the defense presents god reasons for needing a witness but said person fails to cooperate then a subpoena is issued.<BR>\n4. <U>Drop the Charges-</U> Not enough evidence is there for a trial so the charges are to be dropped. The FT CAN RETRY but the judicial authority must carefully reexamine the new evidence.<BR>\n5. <U>Declare Incompetent-</U> Basically the defendant is insane. Once this is granted a medical official is to examine the patient. If he is indeed insane he is to be placed under care of the medical staff until he is deemed competent to stand trial.<BR>\n<BR>\nALL SIDES MOVE TO A COURTROOM<BR>\n<B>Pre-Trial Hearings:</B><BR>\nA judicial authority and the 2 sides are to meet in the trial room. NO ONE ELSE BESIDES A SECURITY DETAIL IS TO BE PRESENT. The defense submits a plea. If the plea is guilty then proceed directly to sentencing phase. Now the sides each present their motions to the judicial authority. He rules on them. Each side can debate each motion. Then the judicial authority gets a list of crew members. He first gets a chance to look at them all and pick out acceptable and available jurors. Those jurors are then called over. Each side can ask a few questions and dismiss jurors they find too biased. HOWEVER before dismissal the judicial authority MUST agree to the reasoning.<BR>\n<BR>\n<B>The Trial:</B><BR>\nThe trial has three phases.<BR>\n1. <B>Opening Arguments</B>- Each side can give a short speech. They may not present ANY evidence.<BR>\n2. <B>Witness Calling/Evidence Presentation</B>- The prosecution goes first and is able to call the witnesses on his approved list in any order. He can recall them if necessary. During the questioning the lawyer may use the evidence in the questions to help prove a point. After every witness the other side has a chance to cross-examine. After both sides are done questioning a witness the prosecution can present another or recall one (even the EXACT same one again!). After prosecution is done the defense can call witnesses. After the initial cases are presented both sides are free to call witnesses on either list.<BR>\nFINALLY once both sides are done calling witnesses we move onto the next phase.<BR>\n3. <B>Closing Arguments</B>- Same as opening.<BR>\nThe jury then deliberates IN PRIVATE. THEY MUST ALL AGREE on a verdict. REMEMBER: They mix between some charges being guilty and others not guilty (IE if you supposedly killed someone with a gun and you unfortunately picked up a gun without authorization then you CAN be found not guilty of murder BUT guilty of possession of illegal weaponry.). Once they have agreed they present their verdict. If unable to reach a verdict and feel they will never they call a deadlocked jury and we restart at Pre-Trial phase with an entirely new set of jurors.<BR>\n<BR>\n<B>Sentencing Phase:</B><BR>\nIf the death penalty was sought (you MUST have gone through a trial for death penalty) then skip to the second part. <BR>\nI. Each side can present more evidence/witnesses in any order. There is NO ban on emotional aspects or anything. The prosecution is to submit a suggested penalty. After all the sides are done then the judicial authority is to give a sentence.<BR>\nII. The jury stays and does the same thing as I. Their sole job is to determine if the death penalty is applicable. If NOT then the judge selects a sentence.<BR>\n<BR>\nTADA you're done. Security then executes the sentence and adds the applicable convictions to the person's record.<BR>\n"

/obj/item/paper/guides/jobs/security/labor_camp
	name = "Labor Camp Operating Guide"
	info = "<b>Labor Camp Facility Operation Guide</b><br><br>Hello there, proud operator of an NT-Sec Prisoner Rehabilitation Center.  A solution to rising crime rates and falling productivity, these facilities are specifically designed for the safe, productive imprisonment of your most dangerous criminals.  <br><br>To press a long-term prisoner into the service of the station, replace his equipment with prisoners' garb at one of the prison lockers, as per normal operating procedure.  Before assigning a prisoner his ID, insert the ID into a prisoner management console and assign the prisoner a quota, based on the severity of his crime.  <br>A single sheet of most materials produces five points for the prisoner, and points can be expected to be produced at a rate of about 100 per minute, though punishments as severe as forced labor should be reserved for serious crimes of sentences not less than five minutes long.<br>Once you have prepared the prisoner, place him in the secure northern half of the labor shuttle, and send him to the station.  Once he meets his quota by feeding sheets to the stacker, he will be allowed to return to the station, and will be able to open the secure door to the prisoner release area.<br><br>In the case of dangerous prisoners, surveillance may be needed. To that end, there is a prisoner monitoring room on the mining station, equipped with a remote flasher and a lockdown button.  The mine itself is patrolled by a securibot, so the nearby security records console can also be used to secure hostile prisoners on the mine."

/obj/item/paper/fluff/jobs/jobs
	name = "paper- 'Job Information'"
	info = "Information on all formal jobs that can be assigned on Space Station 13 can be found on this document.<BR>\nThe data will be in the following form.<BR>\nGenerally lower ranking positions come first in this list.<BR>\n<BR>\n<B>Job Name</B>   general access>lab access-engine access-systems access (atmosphere control)<BR>\n\tJob Description<BR>\nJob Duties (in no particular order)<BR>\nTips (where applicable)<BR>\n<BR>\n<B>Research Assistant</B> 1>1-0-0<BR>\n\tThis is probably the lowest level position. Anyone who enters the space station after the initial job\nassignment will automatically receive this position. Access with this is restricted. Head of Personnel should\nappropriate the correct level of assistance.<BR>\n1. Assist the researchers.<BR>\n2. Clean up the labs.<BR>\n3. Prepare materials.<BR>\n<BR>\n<B>Staff Assistant</B> 2>0-0-0<BR>\n\tThis position assists the security officer in his duties. The staff assistants should primarily br\npatrolling the ship waiting until they are needed to maintain ship safety.\n(Addendum: Updated/Elevated Security Protocols admit issuing of low level weapons to security personnel)<BR>\n1. Patrol ship/Guard key areas<BR>\n2. Assist security officer<BR>\n3. Perform other security duties.<BR>\n<BR>\n<B>Technical Assistant</B> 1>0-0-1<BR>\n\tThis is yet another low level position. The technical assistant helps the engineer and the station\ntechnician with the upkeep and maintenance of the station. This job is very important because it usually\ngets to be a heavy workload on station technician and these helpers will alleviate that.<BR>\n1. Assist Station technician and Engineers.<BR>\n2. Perform general maintenance of station.<BR>\n3. Prepare materials.<BR>\n<BR>\n<B>Medical Assistant</B> 1>1-0-0<BR>\n\tThis is the fourth position yet it is slightly less common. This position doesn't have much power\noutside of the med bay. Consider this position like a nurse who helps to upkeep medical records and the\nmaterials (filling syringes and checking vitals)<BR>\n1. Assist the medical personnel.<BR>\n2. Update medical files.<BR>\n3. Prepare materials for medical operations.<BR>\n<BR>\n<B>Research Technician</B> 2>3-0-0<BR>\n\tThis job is primarily a step up from research assistant. These people generally do not get their own lab\nbut are more hands on in the experimentation process. At this level they are permitted to work as consultants to\nthe others formally.<BR>\n1. Inform superiors of research.<BR>\n2. Perform research alongside of official researchers.<BR>\n<BR>\n<B>Detective</B> 3>2-0-0<BR>\n\tThis job is in most cases slightly boring at best. Their sole duty is to\nperform investigations of crime scenes and analysis of the crime scene. This\nalleviates SOME of the burden from the security officer. This person's duty\nis to draw conclusions as to what happened and testify in court. Said person\nalso should store the evidence ly.<BR>\n1. Perform crime-scene investigations/draw conclusions.<BR>\n2. Store and catalogue evidence properly.<BR>\n3. Testify to superiors/inquiries on findings.<BR>\n<BR>\n<B>Station Technician</B> 2>0-2-3<BR>\n\tPeople assigned to this position must work to make sure all the systems aboard Space Station 13 are operable.\nThey should primarily work in the computer lab and repairing faulty equipment. They should work with the\natmospheric technician.<BR>\n1. Maintain SS13 systems.<BR>\n2. Repair equipment.<BR>\n<BR>\n<B>Atmospheric Technician</B> 3>0-0-4<BR>\n\tThese people should primarily work in the atmospheric control center and lab. They have the very important\njob of maintaining the delicate atmosphere on SS13.<BR>\n1. Maintain atmosphere on SS13<BR>\n2. Research atmospheres on the space station. (safely please!)<BR>\n<BR>\n<B>Engineer</B> 2>1-3-0<BR>\n\tPeople working as this should generally have detailed knowledge as to how the propulsion systems on SS13\nwork. They are one of the few classes that have unrestricted access to the engine area.<BR>\n1. Upkeep the engine.<BR>\n2. Prevent fires in the engine.<BR>\n3. Maintain a safe orbit.<BR>\n<BR>\n<B>Medical Researcher</B> 2>5-0-0<BR>\n\tThis position may need a little clarification. Their duty is to make sure that all experiments are safe and\nto conduct experiments that may help to improve the station. They will be generally idle until a new laboratory\nis constructed.<BR>\n1. Make sure the station is kept safe.<BR>\n2. Research medical properties of materials studied of Space Station 13.<BR>\n<BR>\n<B>Scientist</B> 2>5-0-0<BR>\n\tThese people study the properties, particularly the toxic properties, of materials handled on SS13.\nTechnically they can also be called Plasma Technicians as plasma is the material they routinely handle.<BR>\n1. Research plasma<BR>\n2. Make sure all plasma is properly handled.<BR>\n<BR>\n<B>Medical Doctor (Officer)</B> 2>0-0-0<BR>\n\tPeople working this job should primarily stay in the medical area. They should make sure everyone goes to\nthe medical bay for treatment and examination. Also they should make sure that medical supplies are kept in\norder.<BR>\n1. Heal wounded people.<BR>\n2. Perform examinations of all personnel.<BR>\n3. Monitor usage of medical equipment.<BR>\n<BR>\n<B>Security Officer</B> 3>0-0-0<BR>\n\tThese people should attempt to keep the peace inside the station and make sure the station is kept safe. One\nside duty is to assist in repairing the station. They also work like general maintenance personnel. They are not\ngiven a weapon and must use their own resources.<BR>\n(Addendum: Updated/Elevated Security Protocols admit issuing of weapons to security personnel)<BR>\n1. Maintain order.<BR>\n2. Assist others.<BR>\n3. Repair structural problems.<BR>\n<BR>\n<B>Head of Security</B> 4>5-2-2<BR>\n\tPeople assigned as Head of Security should issue orders to the security staff. They should\nalso carefully moderate the usage of all security equipment. All security matters should be reported to this person.<BR>\n1. Oversee security.<BR>\n2. Assign patrol duties.<BR>\n3. Protect the station and staff.<BR>\n<BR>\n<B>Head of Personnel</B> 4>4-2-2<BR>\n\tPeople assigned as head of personnel will find themselves moderating all actions done by personnel. \nAlso they have the ability to assign jobs and access levels.<BR>\n1. Assign duties.<BR>\n2. Moderate personnel.<BR>\n3. Moderate research. <BR>\n<BR>\n<B>Captain</B> 5>5-5-5 (unrestricted station wide access)<BR>\n\tThis is the highest position you can acquire on Space Station 13. They are allowed anywhere inside the\nspace station and therefore should protect their ID card. They also have the ability to assign positions\nand access levels. They should not abuse their power.<BR>\n1. Assign all positions on SS13<BR>\n2. Inspect the station for any problems.<BR>\n3. Perform administrative duties.<BR>\n"

/obj/item/paper/fluff/jobs/mining/smelter_notice
	name = "paper- Smelting Operations Closed"
	info = "<B>**NOTICE**</B><BR><BR>Smelting operations moved on-station.<BR><BR>Take your unrefined ore to the Redemption Machine in the Delivery Office to redeem points.<BR><BR>--SS13 Command"

/obj/item/paper/fluff/jobs/security/court_judgement
	name = "paper- 'Judgement'"
	info = "For crimes against the station, the offender is sentenced to:<BR>\n<BR>\n"

/obj/item/paper/fluff/jobs/ordnance/chemical_info
	name = "paper- 'Chemical Information'"
	info = "Known Onboard Toxins:<BR>\n\tGrade A Semi-Liquid Plasma:<BR>\n\t\tHighly poisonous. You cannot sustain concentrations above 15 units.<BR>\n\t\tA gas mask fails to filter plasma after 50 units.<BR>\n\t\tWill attempt to diffuse like a gas.<BR>\n\t\tFiltered by scrubbers.<BR>\n\t\tThere is a bottled version which is very different<BR>\n\t\t\tfrom the version found in canisters!<BR>\n<BR>\n\t\tWARNING: Highly Flammable. Keep away from heat sources<BR>\n\t\texcept in an enclosed fire area!<BR>\n\t\tWARNING: It is a crime to use this without authorization.<BR>\nKnown Onboard Anti-Toxin:<BR>\n\tAnti-Toxin Type 01P: Works against Grade A Plasma.<BR>\n\t\tBest if injected directly into bloodstream.<BR>\n\t\tA full injection is in every regular Med-Kit.<BR>\n\t\tSpecial toxin Kits hold around 7.<BR>\n<BR>\nKnown Onboard Chemicals (other):<BR>\n\tRejuvenation T#001:<BR>\n\t\tEven 1 unit injected directly into the bloodstream<BR>\n\t\t\twill cure unconscious and sleep toxins.<BR>\n\t\tIf administered to a dying patient it will prevent<BR>\n\t\t\tfurther damage for about units*3 seconds.<BR>\n\t\t\tit will not cure them or allow them to be cured.<BR>\n\t\tIt can be administered to a non-dying patient<BR>\n\t\t\tbut the chemicals disappear just as fast.<BR>\n\tMorphine T#054:<BR>\n\t\t5 units will induce precisely 1 minute of sleep.<BR>\n\t\t\tThe effect are cumulative.<BR>\n\t\tWARNING: It is a crime to use this without authorization"

/obj/item/paper/fluff/jobs/medical/hippocratic
	name = "paper- 'Hippocratic Oath'"
	info = {"<i>I swear to fulfill, to the best of my ability and judgment, this covenant:
	<br>
	I will respect the hard-won scientific gains of those physicians in whose steps I walk,
	and gladly share such knowledge as is mine with those who are to follow.
	<br>
	I will apply, for the benefit of the sick, all measures that are required,
	avoiding those twin traps of overtreatment and therapeutic nihilism.
	<br>
	I will remember that there is art to medicine as well as science,
	and that warmth, sympathy, and understanding may outweigh the surgeon's knife or the chemist's drug.
	<br>
	I will not be ashamed to say "I know not,"
	nor will I fail to call in my colleagues when the skills of another are needed for a patient's recovery.
	<br>
	I will respect the privacy of my patients, for their problems are not disclosed to me that the world may know. Most especially must I tread with care in matters of life and death.
	If it is given me to save a life, all thanks. But it may also be within my power to take a life;
	this awesome responsibility must be faced with great humbleness and awareness of my own frailty. Above all, I must not play at God.
	<br>
	I will remember that I do not treat a fever chart, a cancerous growth, but a sick human being, whose illness may affect the person's family and economic stability.
	My responsibility includes these related problems, if I am to care adequately for the sick.
	<br>
	I will prevent disease whenever I can, for prevention is preferable to cure.
	<br>
	I will remember that I remain a member of society, with special obligations to all my fellow human beings,
	those sound of mind and body as well as the infirm.
	<br>
	If I do not violate this oath, may I enjoy life and art, respected while I live and remembered with affection thereafter.
	May I always act so as to preserve the finest traditions of my calling and may I long experience the joy of healing those who seek my help.
	</i>"}

/obj/item/paper/fluff/stations/centcom/disk_memo
	name = "memo"
	info = "GET DAT FUKKEN DISK"

/obj/item/paper/fluff/stations/centcom/broken_evac
	info = "Due to circumstances beyond our control, your Emergency Evacuation Shuttle is out of service.<br><br>We apologize for the inconvenience this may cause you.<br><br>Please enjoy the use of this complementary book.<br><br>Sincerely,<br>CentCom Operations Demolitions Examination Retribution Bugfixing Underlining Services"

/obj/item/paper/fluff/stations/centcom/bulletin
	name = "paper- 'Official Bulletin'"
	info = "<BR>CentCom Security<BR>Port Division<BR>Official Bulletin<BR><BR>Inspector,<BR>There is an emergency shuttle arriving today.<BR><BR>Approval is restricted to Nanotrasen employees only. Deny all other entrants.<BR><BR>CentCom Port Commissioner"

/obj/item/paper/fluff/spaceruins/lizardsgas/memorandum
	name = "A Memorandum"
	info = {"To all employees:
	<br> Hey there, it's me, Josh. You know who I am, I hired you! Anyways, you're probably wondering why this gas station is themed after lizards. I just think they're pretty neat! I wish I was a lizard.
	<br>
	<br> Anywho, it's also called "The Lizard's Gas" for another reason... <i> weeeeeeeeeeeeeeeeeeeeeeeeeeed. </i> Yeah, I got a buddy who's a fucking wizard with growing weed.
	<br>
	<br> Anyways, I thought that when I bought this fuckin' joint (ha ha get it weed), that I should probably sell, y'know, <i> gas? </i> Get it? Gas. Like weed. God, I love weed so much.
	<br>
	<br> Back to my point, feel free to sling some of this weed on the side. I don't know what jurisdiction we're in, but it's fine. I know it's fine. I probably wouldn't care. Weed.
	<br>
	<br> Yep, all of my weed is in this box. Enjoy! I'm going to go home and hit a gram of my THC (that's like, concentrated weed) Pen (for weed). I'll be back, and those hemp ropes I tied should stay...
	<br>
	<br> Make sure you turn that SMES off before you leave! It needs to be on for everything to function, but there's only so much charge left and I can't afford a new one!
	<br>
	<br> Best of luck!
	<br> Josh."}

/obj/item/paper/contractor_guide
	name = "Contractor Guide"
	info = {"<p>Welcome agent, congratulations on your new position as contractor. On top of your already assigned objectives,
			this kit will provide you contracts to take on for TC payments.</p>

			<p>Provided within, we give your specialist contractor space suit. It's even more compact, being able to fit into a pocket, and faster than the
			Syndicate space suit available to you on the uplink. We also provide your chameleon jumpsuit and mask, both of which can be changed
			to any form you need for the moment. The cigarettes are a special blend - it'll heal your injuries slowly overtime.</p>

			<p>Your standard issue contractor baton hits harder than the ones you might be used to, and likely be your go to weapon for kidnapping your
			targets. The three additional items have been randomly selected from what we had available. We hope they're useful to you for your mission.</p>

			<p>The contractor hub, available at the top right of the uplink, will provide you unique items and abilities. These are bought using Contractor Rep,
			with two Rep being provided each time you complete a contract.</p>

			<h3>Using the tablet</h3>
			<ol>
				<li>Open the Syndicate Contract Uplink program.</li>
				<li>Here, you can accept a contract, and redeem your TC payments from completed contracts.</li>
				<li>The payment number shown in brackets is the bonus you'll receive when bringing your target <b>alive</b>. You receive the
				other number regardless of if they were alive or dead.</li>
				<li>Contracts are completed by bringing the target to designated dropoff, calling for extraction, and putting them
				inside the pod.</li>
			</ol>

			<p>Be careful when accepting a contract. While you'll be able to see the location of the dropoff point, cancelling will make it
			unavailable to take on again.</p>
			<p>The tablet can also be recharged at any cell charger.</p>
			<h3>Extracting</h3>
			<ol>
				<li>Make sure both yourself and your target are at the dropoff.</li>
				<li>Call the extraction, and stand back from the drop point.</li>
				<li>If it fails, make sure your target is inside, and there's a free space for the pod to land.</li>
				<li>Grab your target, and drag them into the pod.</li>
			</ol>
			<h3>Ransoms</h3>
			<p>We need your target for our own reasons, but we ransom them back to your mission area once their use is served. They will return back
			from where you sent them off from in several minutes time. Don't worry, we give you a cut of what we get paid. We pay this into whatever
			ID card you have equipped, on top of the TC payment we give.</p>

			<p>Good luck agent. You can burn this document with the supplied lighter.</p>"}

/obj/item/paper/contractor_guide/midround
	info = {"<p>Welcome agent, congratulations on successfully getting in range of the station.</p>

			<p>You likely already have your Contractor MODSuit equipped. It has a built in chameleon module, which only works when the MODSuit is undeployed,
			but is highly useful for on-station infiltrations. We also provide your chameleon jumpsuit and mask, both of which can be changed
			to any form you need for the moment. The cigarettes are a special blend - it'll heal your injuries slowly overtime.</p>

			<p>Your standard issue contractor baton can be found in the baton holster MODSuit module, it hits harder than the ones you might be used to,
			and will likely be your go to weapon for kidnapping your targets. We took the liberty of fully upgrading it beforehand, so don't worry about that.
			The three additional items have been randomly selected from what we had available. We hope they're useful to you for your mission.</p>

			<p>The contractor hub, available at the top right of the uplink, will provide you unique items and abilities. These are bought using Contractor Rep,
			with two Rep being provided each time you complete a contract.</p>

			<h3>Using the tablet</h3>
			<ol>
				<li>Open the Syndicate Contract Uplink program.</li>
				<li>Here, you can accept a contract, and redeem your TC payments from completed contracts.</li>
				<li>The payment number shown in brackets is the bonus you'll receive when bringing your target <b>alive</b>. You receive the
				other number regardless of if they were alive or dead.</li>
				<li>Contracts are completed by bringing the target to designated dropoff, calling for extraction, and putting them
				inside the pod.</li>
			</ol>

			<p>Be careful when accepting a contract. While you'll be able to see the location of the dropoff point, cancelling will make it
			unavailable to take on again.</p>
			<p>The tablet can also be recharged at any cell charger.</p>
			<h3>Extracting</h3>
			<ol>
				<li>Make sure both yourself and your target are at the dropoff.</li>
				<li>Call the extraction, and stand back from the drop point.</li>
				<li>If it fails, make sure your target is inside, and there's a free space for the pod to land.</li>
				<li>Grab your target, and drag them into the pod.</li>
			</ol>
			<h3>Ransoms</h3>
			<p>We need your target for our own reasons, but we ransom them back to your mission area once their use is served. They will return back
			from where you sent them off from in several minutes time. Don't worry, we give you a cut of what we get paid. We pay this into whatever
			ID card you have equipped, on top of the TC payment we give.</p>

			<p>Good luck agent. You can burn this document with the supplied lighter.</p>"}

#undef PAPER_CAMERA_DISTANCE
#undef PAPER_EYEBALL_DISTANCE

#undef PAPER_META
#undef PAPER_META_BAD

/obj/item/chem_hint
	name = "clue scroll"
	desc = "A scroll containing a hint for a chemical recipe."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	w_class = ITEM_SIZE_SMALL
	throwforce = 0
	var/chem_name = "An unnamed compound"
	var/hint_text = "The writing is too faint to make out."
	var/has_been_read = FALSE

/obj/item/chem_hint/Initialize(mapload)
	. = ..()
	var/static/list/hints = list(
		list("name" = "Thermite", "hint" = "An iron heart and an aluminium companion, ground fine and mixed with a volatile oxidizer, burn hot enough to cut steel."),
		list("name" = "Luminol", "hint" = "Hydrazine, carbon, and a pinch of something that glows in the dark will make blood reveal itself under blue light."),
		list("name" = "Chloral Hydrate", "hint" = "Chlorine and ethanol meet under cold conditions to produce a long, quiet sleep."),
		list("name" = "Napalm", "hint" = "Petroleum, welding fuel, and a thickening agent make a sticky flame that refuses to let go."),
		list("name" = "Mindbreaker Toxin", "hint" = "Silicon, hydrogen, and a touch of something bitter loosen the mind and the tongue."),
		list("name" = "Smoke Powder", "hint" = "Aluminium and phosphorus are the heart of a compact cloud that obscures and irritates."),
		list("name" = "Space Lube", "hint" = "A slippery silicone cocktail: mix it well and watch the floor become a hazard.")
	)
	var/list/chosen = pick(hints)
	chem_name = chosen["name"]
	hint_text = chosen["hint"]

/obj/item/chem_hint/attack_self(mob/living/user)
	if(!istype(user))
		return
	if(has_been_read)
		to_chat(user, SPAN_WARNING("The writing is all smudged up. You can't read anything on the scroll."))
		return
	has_been_read = TRUE
	to_chat(user, SPAN_NOTICE("You read the scroll:<br><div style='border: 3px solid #cf9f5f; font-size: 120%; color: #4f2f0f; text-align: center; background: #ffffdf;'><div style='font-size: 120%; color: #4f2f0f; text-align: center; background: #dfcf9f; padding: 4px;'>[chem_name]</div><div style='padding: 5px;'>[hint_text]</div></div>"))
	addtimer(CALLBACK(src, PROC_REF(expire)), 5 SECONDS)

/obj/item/chem_hint/proc/expire()
	visible_message(SPAN_WARNING("The clue scroll self-destructs!"))
	playsound(src, 'sounds/effects/bamf.ogg', 50, TRUE)
	qdel(src)

/obj/item/clothing/head/paper_hat
	name = "paper hat"
	desc = "A folded paper hat. Neat."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	item_state = "paper"
	w_class = ITEM_SIZE_TINY
	body_parts_covered = HEAD
	flags_inv = 0

/obj/item/paper/verb/fold_paper_hat()
	set name = "Fold into paper hat"
	set category = "Object"
	set src in usr
	var/mob/living/user = usr
	if(!user || user.incapacitated())
		return
	var/turf/drop_loc = get_turf(src)
	if(user.get_active_hand() == src || user.get_inactive_hand() == src || (src in user.contents))
		user.drop_from_inventory(src)
	if(!drop_loc)
		drop_loc = get_turf(user)
	var/obj/item/clothing/head/paper_hat/hat = new /obj/item/clothing/head/paper_hat(drop_loc)
	if(user.Adjacent(hat))
		user.put_in_hands(hat)
	to_chat(user, SPAN_NOTICE("You fold the paper into a hat! Neat."))
	qdel(src)

/obj/item/clothing/suit/charm
	name = "paper charm"
	desc = "A little folded paper charm with something written on the inside."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	item_state = "paper"
	w_class = ITEM_SIZE_SMALL
	body_parts_covered = UPPER_TORSO
	var/obj/item/paper/paper = null
	var/stain_reagent = null
	var/stain_kind = "none"
	var/charges = 0
	var/strung = FALSE

/obj/item/clothing/suit/charm/Initialize(mapload, obj/item/paper/new_paper)
	. = ..()
	if(new_paper)
		paper = new_paper
		paper.forceMove(src)
		SetName("paper charm ([new_paper.name])")

/obj/item/clothing/suit/charm/Destroy()
	QDEL_NULL(paper)
	return ..()

/obj/item/clothing/suit/charm/mob_can_equip(mob/M, slot, disable_warning = 0)
	if(!strung)
		if(!disable_warning)
			to_chat(M, SPAN_WARNING("\The [src] needs to be strung with cable coil before it can be worn."))
		return FALSE
	return ..()

/obj/item/clothing/suit/charm/attack_self(mob/living/user)
	if(paper)
		paper.tgui_interact(user)
	else
		to_chat(user, SPAN_NOTICE("\The [src] is blank inside."))

/obj/item/clothing/suit/charm/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/stack/cable_coil) && !strung)
		var/obj/item/stack/cable_coil/cable = W
		if(!cable.use(2))
			to_chat(user, SPAN_WARNING("You need at least 2 lengths of cable to string the charm."))
			return TRUE
		strung = TRUE
		to_chat(user, SPAN_NOTICE("You thread the charm onto a string."))
		return TRUE
	if(istype(W, /obj/item/reagent_containers) && !stain_reagent)
		var/obj/item/reagent_containers/container = W
		if(container.reagents && container.reagents.total_volume && length(container.reagents.reagent_list))
			var/datum/reagent/first_reagent = container.reagents.reagent_list[1]
			stain_with_reagent(first_reagent.type, user)
			return TRUE
	return ..()

/obj/item/clothing/suit/charm/proc/stain_with_reagent(reagent_type, mob/user)
	if(stain_reagent || !reagent_type)
		return FALSE
	stain_reagent = reagent_type
	if(reagent_type == /datum/reagent/blood)
		stain_kind = "ward"
		charges = 3
		to_chat(user, SPAN_NOTICE("The paper drinks in the blood and hardens into a warding charm."))
	else if(reagent_type == /datum/reagent/water/holywater)
		stain_kind = "calm"
		to_chat(user, SPAN_NOTICE("The paper softens with holy water, radiating a calming presence."))
	else
		stain_kind = "stained"
		to_chat(user, SPAN_NOTICE("The paper takes on a faint stain."))
	return TRUE

/obj/item/clothing/suit/charm/proc/apply_sanity_ward(mob/living/carbon/human/L, amount)
	if(amount >= 0 || !stain_reagent)
		return amount
	if(stain_kind == "ward" && charges > 0)
		charges--
		L.visible_message(SPAN_NOTICE("\The [src] smoulders as it wards off a surge of dread!"), SPAN_NOTICE("Your [src] smoulders as it wards off a surge of dread!"))
		if(charges <= 0)
			L.drop_from_inventory(src)
			var/turf/T = get_turf(L)
			if(T)
				new /obj/effect/decal/cleanable/ash(T)
			qdel(src)
		return amount * 0.5
	if(stain_kind == "calm")
		return amount * 0.75
	return amount

/obj/item/paper/verb/fold_paper_charm()
	set name = "Fold into paper charm"
	set category = "Object"
	set src in usr
	var/mob/living/user = usr
	if(!user || user.incapacitated())
		return
	if(!length(info))
		to_chat(user, SPAN_WARNING("You must inscribe this paper with words of faith and protection first!"))
		return
	var/turf/drop_loc = get_turf(src)
	if(user.get_active_hand() == src || user.get_inactive_hand() == src || (src in user.contents))
		user.drop_from_inventory(src)
	if(!drop_loc)
		drop_loc = get_turf(user)
	var/obj/item/clothing/suit/charm/charm = new /obj/item/clothing/suit/charm(drop_loc, src)
	if(user.Adjacent(charm))
		user.put_in_hands(charm)
	to_chat(user, SPAN_NOTICE("You carefully fold the paper into a charm. By your faith it has power."))

/obj/item/business_card
	name = "business card"
	desc = "A stiff card printed with contact details."
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "paper"
	item_state = "paper"
	w_class = ITEM_SIZE_TINY
	var/card_name = "Unnamed"
	var/card_title = "Assistant"
	var/card_contact = ""

/obj/item/business_card/attack_self(mob/living/user)
	var/new_name = tgui_input_text(user, "Name on card:", "Business Card", card_name, MAX_NAME_LEN)
	if(isnull(new_name))
		return
	card_name = copytext(sanitize(new_name), 1, MAX_NAME_LEN)
	var/new_title = tgui_input_text(user, "Title on card:", "Business Card", card_title, MAX_NAME_LEN)
	if(isnull(new_title))
		return
	card_title = copytext(sanitize(new_title), 1, MAX_NAME_LEN)
	var/new_contact = tgui_input_text(user, "Contact details:", "Business Card", card_contact, MAX_MESSAGE_LEN)
	if(isnull(new_contact))
		return
	card_contact = copytext(sanitize(new_contact), 1, MAX_MESSAGE_LEN)
	to_chat(user, SPAN_NOTICE("You update \the [src]."))

/obj/item/business_card/examine(mob/user, distance)
	. = ..()
	if(distance <= 1)
		to_chat(user, SPAN_NOTICE("<b>[card_name]</b><br>[card_title][card_contact ? "<br>[card_contact]" : ""]"))

/obj/item/paper/yachtdice
	name = "yacht dice sheet"
	info = "<center><b>YACHT DICE SCORECARD</b></center><br>Aces (sum of aces): \[field\]<br>Twos (sum of twos): \[field\]<br>Threes (sum of threes): \[field\]<br>Fours (sum of fours): \[field\]<br>Fives (sum of fives): \[field\]<br>Sixes (sum of sixes): \[field\]<br>Bonus over 63 (35): \[field\]<br>Upper Total: \[field\]<br><br>Three of a Kind (sum of all): \[field\]<br>Four of a Kind (sum of all): \[field\]<br>Full House (25): \[field\]<br>Small Straight (30): \[field\]<br>Large Straight (40): \[field\]<br>Yacht (50): \[field\]<br>Chance (sum of all): \[field\]<br>Lower Total: \[field\]<br><br>Grand Total: \[field\]"
