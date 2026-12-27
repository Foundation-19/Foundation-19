/*!
 * Copyright (c) 2020 Aleksej Komarov
 * SPDX-License-Identifier: MIT
 */

/**
 * Circumvents the message queue and sends the message
 * to the recipient (target) as soon as possible.
 */
/proc/to_chat_immediate(
	target,
	html,
	type = null,
	text = null,
	avoid_highlighting = FALSE,
	// FIXME: These flags are now pointless and have no effect
	handle_whitespace = TRUE,
	trailing_newline = TRUE,
	confidential = FALSE
)
	// Useful where the integer 0 is the entire message. Use case is enabling to_chat(target, some_boolean) while preventing to_chat(target, "")
	html = "[html]"
	text = "[text]"

	if(!target)
		return
	if(!html && !text)
		CRASH("Empty or null string in to_chat proc call.")
	if(target == world)
		target = GLOB.clients

	// Build a message
	var/message = list()
	if(type) message["type"] = type
	if(text) message["text"] = text
	if(html) message["html"] = html
	if(avoid_highlighting) message["avoidHighlighting"] = avoid_highlighting
	var/message_blob = TGUI_CREATE_MESSAGE("chat/message", message)
	var/message_html = message_to_html(message)
	if(islist(target))
		for(var/_target in target)
			var/client/client = CLIENT_FROM_VAR(_target)
			if(client)
				// Send to tgchat
				client.tgui_panel?.window.send_raw_message(message_blob)
				// Send to old chat
				legacy_chat(client, message_html)
		return
	var/client/client = CLIENT_FROM_VAR(target)
	if(client)
		// Send to tgchat
		client.tgui_panel?.window.send_raw_message(message_blob)
		// Send to old chat
		legacy_chat(client, message_html)

/**
 * Sends the message to the recipient (target).
 *
 * Recommended way to write to_chat calls:
 * ```
 * to_chat(client,
 *     type = MESSAGE_TYPE_INFO,
 *     html = "You have found <strong>[object]</strong>")
 * ```
 */
/proc/to_chat(
	target,
	html,
	type = null,
	text = null,
	avoid_highlighting = FALSE,
	// FIXME: These flags are now pointless and have no effect
	handle_whitespace = TRUE,
	trailing_newline = TRUE,
	confidential = FALSE
)
	if(isnull(Master) || !SSchat?.initialized)
		to_chat_immediate(target, html, type, text, avoid_highlighting)
		return

	// Useful where the integer 0 is the entire message. Use case is enabling to_chat(target, some_boolean) while preventing to_chat(target, "")
	html = "[html]"
	text = "[text]"

	if(!target)
		return
	if(!html && !text)
		return
	if(target == world)
		target = GLOB.clients

	// Build a message
	var/message = list()
	if(type) message["type"] = type
	if(text) message["text"] = text
	if(html) message["html"] = html
	if(avoid_highlighting) message["avoidHighlighting"] = avoid_highlighting
	SSchat.queue(target, message)

// Chat emoji parsing adapted from tgstation (AGPLv3).
/proc/emoji_parse(text, atom/target = null)
	if(!text)
		return text
	. = text
	var/static/list/emoji_states = icon_states(icon('icons/ui/chat/emoji.dmi'))
	if(!length(emoji_states))
		return
	var/icon/emoji_icon = icon('icons/ui/chat/emoji.dmi')
	var/parsed = ""
	var/pos = 1
	var/search = 0
	while(TRUE)
		search = findtext(text, ":", pos)
		parsed += copytext(text, pos, search)
		if(search)
			pos = search
			search = findtext(text, ":", pos + 1)
			if(search)
				var/emoji_name = lowertext(copytext(text, pos + 1, search))
				if(emoji_name in emoji_states)
					parsed += icon2html(emoji_icon, target ? target : world, emoji_name, extra_classes = "emoji")
					pos = search + 1
				else
					parsed += copytext(text, pos, search)
					pos = search
				continue
			else
				parsed += copytext(text, pos)
		break
	return parsed

/proc/emoji_sanitize(text)
	. = text
	if(!text)
		return
	var/static/list/emoji_states = icon_states(icon('icons/ui/chat/emoji.dmi'))
	if(!length(emoji_states))
		return
	var/final = ""
	var/pos = 1
	var/search = 0
	while(TRUE)
		search = findtext(text, ":", pos)
		if(search)
			pos = search
			search = findtext(text, ":", pos + 1)
			if(search)
				var/word = lowertext(copytext(text, pos + 1, search))
				if(word in emoji_states)
					final += copytext(text, pos, search + 1)
				pos = search + 1
				continue
		break
	return final
