// Shared helpers for the Aurora-style cooking system

// Lightweight stand-in for Aurora's use_check framework
// Returns a string error message on failure, or null on success.
/proc/use_check_and_message(mob/user, flags = 0, atom/target = null)
	if (!istype(user) || !user.client)
		return "You cannot use [istype(user) ? user : "this"] right now."
	if (user.incapacitated())
		return "You cannot do that right now."
	if (!(flags & USE_ALLOW_NON_ADJACENT) && target && !target.Adjacent(user))
		return "You are too far away to do that."
	if (user.stat > CONSCIOUS)
		return "You cannot do that while unconscious."
	return null

// Convenience: returns TRUE when use_check_and_message succeeded
/proc/use_check(mob/user, flags = 0, atom/target = null)
	return isnull(use_check_and_message(user, flags, target))

// Word-pluralizer used by combination cooking result names
/proc/pluralize_word(word, pluralize = TRUE)
	if (!length(word))
		return word
	. = word
	var/regex/ends_in_s = regex("s$")
	if (!pluralize)
		if (ends_in_s.Find(word))
			return copytext(word, 1, length(word))
		return word
	if (ends_in_s.Find(word) || regex("ch$|sh$|x$").Find(word))
		return "[word]es"
	var/regex/ends_in_y = regex(@"[^aeiou]y$")
	if (ends_in_y.Find(word))
		return "[copytext(word, 1, length(word))]ies"
	return "[word]s"

// Plain /obj used as a transient reagent holder during recipe cooking
/obj/reagent_buffer_host
	name = "cooking buffer"
