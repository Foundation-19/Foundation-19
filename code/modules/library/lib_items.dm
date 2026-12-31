/* Library Items
 *
 * Contains:
 *		Bookcase
 *		Book
 */


/*
 * Bookcase
 */

/obj/structure/bookcase
	name = "bookcase"
	icon = 'icons/obj/library.dmi'
	icon_state = "book-0"
	anchored = TRUE
	density = TRUE
	opacity = 1
	obj_flags = OBJ_FLAG_ANCHORABLE
	var/load_random_books = FALSE
	var/random_category = null
	var/books_to_load = 0

/obj/structure/bookcase/Initialize()
	for(var/obj/item/I in loc)
		if(istype(I, /obj/item/book))
			I.forceMove(src)
	update_icon()
	. = ..()

/obj/structure/bookcase/attackby(obj/O as obj, mob/user as mob)
	if(isbook(O))
		if(!shelve_book(O, user))
			return
	else if(istype(O, /obj/item/pen))
		var/newname = sanitizeSafe(input("What would you like to title this bookshelf?"), MAX_NAME_LEN)
		if(!newname)
			return
		else
			SetName("bookcase ([newname])")
	else if(isScrewdriver(O))
		playsound(loc, 'sounds/items/Screwdriver.ogg', 75, 1)
		to_chat(user, SPAN_NOTICE("You begin dismantling \the [src]."))
		if(do_after(user, 3 SECONDS, src, bonus_percentage = 25))
			to_chat(user, SPAN_NOTICE("You dismantle \the [src]."))
			new/obj/item/stack/material/wood(get_turf(src), 5)
			for(var/obj/item/book/b in contents)
				b.dropInto(loc)
			qdel(src)

	else
		..()
	return

/obj/structure/bookcase/attack_hand(mob/user as mob)
	if(contents.len)
		var/obj/item/choice = input("Which book would you like to remove from the shelf?") as null|obj in contents
		if(choice)
			if(!CanPhysicallyInteract(user))
				return
			retrieve_book(user, choice)

/obj/structure/bookcase/ex_act(severity)
	switch(severity)
		if(1.0)
			for(var/obj/item/book/b in contents)
				qdel(b)
			qdel(src)
			return
		if(2.0)
			for(var/obj/item/book/b in contents)
				if (prob(50)) b.dropInto(loc)
				else qdel(b)
			qdel(src)
			return
		if(3.0)
			if (prob(50))
				for(var/obj/item/book/b in contents)
					b.dropInto(loc)
				qdel(src)
			return
		else
	return

/obj/structure/bookcase/on_update_icon()
	if(contents.len < 5)
		icon_state = "book-[contents.len]"
	else
		icon_state = "book-5"



/obj/structure/bookcase/manuals/medical
	name = "Medical Manuals bookcase"

/obj/structure/bookcase/manuals/medical/New()
	..()
	new /obj/item/book/manual/medical_cloning(src)
	new /obj/item/book/manual/medical_diagnostics_manual(src)
	new /obj/item/book/manual/medical_diagnostics_manual(src)
	new /obj/item/book/manual/medical_diagnostics_manual(src)
	new /obj/item/book/manual/chemistry_recipes(src)
	update_icon()


/obj/structure/bookcase/manuals/engineering
	name = "Engineering Manuals bookcase"

/obj/structure/bookcase/manuals/engineering/New()
	..()
	new /obj/item/book/manual/engineering_construction(src)
	new /obj/item/book/manual/engineering_particle_accelerator(src)
	new /obj/item/book/manual/engineering_hacking(src)
	new /obj/item/book/manual/engineering_guide(src)
	new /obj/item/book/manual/atmospipes(src)
	new /obj/item/book/manual/engineering_singularity_safety(src)
	new /obj/item/book/manual/evaguide(src)
	new /obj/item/book/manual/rust_engine(src)
	update_icon()

/obj/structure/bookcase/manuals/research_and_development
	name = "R&D Manuals bookcase"

/obj/structure/bookcase/manuals/research_and_development/New()
	..()
	new /obj/item/book/manual/research_and_development(src)
	update_icon()


/*
 * Book
 */
/obj/item/book
	name = "book"
	icon = 'icons/obj/library.dmi'
	icon_state ="book"
	throw_speed = 1
	throw_range = 5
	w_class = ITEM_SIZE_NORMAL		 //upped to three because books are, y'know, pretty big. (and you could hide them inside eachother recursively forever)
	attack_verb = list("bashed", "whacked", "educated")
	var/dat			 // Actual page content
	var/author		 // Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	var/unique = 0   // 0 - Normal book, 1 - Should not be treated as normal book, unable to be copied, unable to be modified
	var/title		 // The real name of the book.
	var/carved = 0	 // Has the book been hollowed out for use as a secret storage item?
	var/obj/item/store	//What's in the book?
	var/datum/book_info/book_data
	pickup_sound = 'sounds/items/pickup/book.ogg'
	throw_impact_sound = 'sounds/items/drop/book.ogg'

/obj/item/book/attack_self(mob/user as mob)
	if(carved)
		if(store)
			to_chat(user, SPAN_NOTICE("[store] falls out of [title]!"))
			store.dropInto(loc)
			store = null
			return
		else
			to_chat(user, SPAN_NOTICE("The pages of [title] have been cut out!"))
			return
	if(src.dat)
		show_browser(user, dat, "window=book;size=1000x550")
		user.visible_message(
			"[user] opens a book titled \"[src.title]\" and begins reading intently.",
			"You open a book titled \"[src.title]\" and begin reading intently."
		)
		onclose(user, "book")
	else
		to_chat(user, "This book is completely blank!")

/obj/item/book/attackby(obj/item/W as obj, mob/user as mob)
	if(carved == 1)
		if(!store)
			if(W.w_class < ITEM_SIZE_NORMAL)
				if(!user.unEquip(W, src))
					return
				store = W
				to_chat(user, SPAN_NOTICE("You put [W] in [title]."))
				return
			else
				to_chat(user, SPAN_NOTICE("[W] won't fit in [title]."))
				return
		else
			to_chat(user, SPAN_NOTICE("There's already something in [title]!"))
			return
	if(istype(W, /obj/item/pen))
		if(unique)
			to_chat(user, "These pages don't seem to take the ink well. Looks like you can't modify it.")
			return
		var/choice = input("What would you like to change?") in list("Title", "Contents", "Author", "Cancel")
		switch(choice)
			if("Title")
				var/newtitle = reject_bad_text(sanitizeSafe(input("Write a new title:")))
				if(!newtitle)
					to_chat(usr, "The title is invalid.")
					return
				else
					src.SetName(newtitle)
					src.title = newtitle
					src.book_data = null
			if("Contents")
				var/content = sanitize(input("Write your book's contents (HTML NOT allowed):") as message|null, MAX_BOOK_MESSAGE_LEN)
				if(!content)
					to_chat(usr, "The content is invalid.")
					return
				else
					src.dat += content
					src.book_data = null
			if("Author")
				var/newauthor = sanitize(input(usr, "Write the author's name:"))
				if(!newauthor)
					to_chat(usr, "The name is invalid.")
					return
				else
					src.author = newauthor
					src.book_data = null
			else
				return
	else if(istype(W, /obj/item/material/knife) || isWirecutter(W))
		if(carved)	return
		to_chat(user, SPAN_NOTICE("You begin to carve out [title]."))
		if(do_after(user, 4 SECONDS, src, bonus_percentage = 25))
			to_chat(user, SPAN_NOTICE("You carve out the pages from [title]! You didn't want to read it anyway."))
			carved = 1
			return
	else
		..()

/obj/item/book/attack(mob/living/carbon/M as mob, mob/living/carbon/user as mob)
	if(user.zone_sel.selecting == BP_EYES)
		user.visible_message(
			SPAN_NOTICE("\The [user] opens up a book and shows it to \the [M]."),
			SPAN_NOTICE("You open up the book and show it to \the [M]."),
			exclude_mobs = M == user ? null : list(M)
		)
		if(M != user)
			M.show_message(SPAN_NOTICE("\The [user] opens up a book and shows it to you."), VISIBLE_MESSAGE)
		show_browser(M, "<i>Author: [author].</i><br><br>" + "[dat]", "window=book;size=1000x550")
		user.setClickCooldown(CLICK_CD_QUICK) //to prevent spam

/*
 * Manual Base Object
 */
/obj/item/book/manual
	icon = 'icons/obj/library.dmi'
	unique = 1   // 0 - Normal book, 1 - Should not be treated as normal book, unable to be copied, unable to be modified
	var/url

/obj/item/book/manual/New()
	..()
	if(url)		// URL provided for this manual
		// If we haven't wikiurl or it included in url - just use url
		if(config.wikiurl && !findtextEx(url, config.wikiurl, 1, length(config.wikiurl)+1))
			// If we have wikiurl, but it hasn't "index.php" then add it and making full link in url
			if(config.wikiurl && !findtextEx(config.wikiurl, "/index.php", -10))
				if(findtextEx(config.wikiurl, "/", -1))
					url = config.wikiurl + "index.php?title=" + url
				else
					url = config.wikiurl + "/index.php?title=" + url
			else	//Or just making full link in url
				url = config.wikiurl + "?title=" + url
		dat = {"
			<html>
				<head>
				</head>
				<body>
					<iframe width='100%' height='100%' src="[url]&printable=yes&remove_links=1" frameborder="0" id="main_frame"></iframe>
				</body>
			</html>
			"}

/*
 * Book info
 */

/datum/book_info
	var/title
	var/author
	var/content

/datum/book_info/New(_title, _author, _content)
	title = _title
	author = _author
	content = _content

/datum/book_info/proc/set_title(_title, trusted = FALSE)
	if(trusted)
		title = _title
		return
	var/clean = copytext(trim(html_encode(_title || "")), 1, 31)
	title = reject_bad_text(clean, 30) || "Untitled"

/datum/book_info/proc/get_title(default = "N/A")
	return html_decode(title) || default

/datum/book_info/proc/set_author(_author, trusted = FALSE)
	if(trusted)
		author = _author
		return
	var/clean = copytext(trim(html_encode(_author || "")), 1, MAX_NAME_LEN + 1)
	author = reject_bad_text(clean, MAX_NAME_LEN) || "Unknown"

/datum/book_info/proc/get_author(default = "N/A")
	return html_decode(author) || default

/datum/book_info/proc/set_content(_content, trusted = FALSE)
	if(trusted)
		content = _content
		return
	content = copytext(trim(html_encode(_content || "")), 1, MAX_PAPER_MESSAGE_LEN + 1)

/datum/book_info/proc/get_content(default = "N/A")
	return html_decode(content) || default

/datum/book_info/proc/return_copy()
	var/datum/book_info/copycat = new /datum/book_info(title, author, content)
	return copycat

/datum/book_info/proc/copy_into(datum/book_info/copycat)
	copycat.set_title(title, trusted = TRUE)
	copycat.set_author(author, trusted = TRUE)
	copycat.set_content(content, trusted = TRUE)
	return copycat

/datum/book_info/proc/compare(datum/book_info/cmp_with)
	if(!istype(cmp_with))
		return FALSE
	if(author != cmp_with.author)
		return FALSE
	if(title != cmp_with.title)
		return FALSE
	if(content != cmp_with.content)
		return FALSE
	return TRUE

/proc/isbook(atom/A)
	return istype(A, /obj/item/book) || istype(A, /obj/item/spellbook)

/*
 * Book data helpers
 */

/obj/item/book/proc/gen_random_icon_state(maximum_book_state = 8)
	icon_state = "book[rand(1, maximum_book_state)]"

/obj/item/book/proc/get_book_info(refresh = FALSE)
	RETURN_TYPE(/datum/book_info)
	if(refresh || !book_data)
		var/book_title = title || name || "Untitled"
		var/book_author = author || "Unknown"
		var/book_content = dat || ""
		book_data = new /datum/book_info(book_title, book_author, book_content)
	return book_data

/obj/item/book/proc/apply_book_info(datum/book_info/info, rename = FALSE)
	if(!istype(info))
		return FALSE
	book_data = info.return_copy()
	title = book_data.title
	author = book_data.author
	dat = book_data.content
	if(rename)
		SetName("Book: [title]")
	return TRUE

/*
 * Bookcase random shelves and helpers
 */

/obj/structure/bookcase/proc/load_shelf()
	if(load_random_books && books_to_load > 0)
		create_random_books(books_to_load, src, FALSE, random_category)
		update_icon()
	return TRUE

/obj/structure/bookcase/proc/shelve_book(obj/item/B, mob/user)
	if(!isbook(B))
		return FALSE
	if(user)
		if(!user.unEquip(B, src))
			return FALSE
	else
		B.forceMove(src)
	update_icon()
	return TRUE

/obj/structure/bookcase/proc/retrieve_book(mob/user, obj/item/choice = null)
	if(!choice)
		var/list/obj/item/available = list()
		for(var/obj/item/O in contents)
			if(isbook(O))
				available += O
		if(!length(available))
			return null
		choice = available[length(available)]
	if(!isbook(choice) || !(choice in contents))
		return null
	if(user && ishuman(user) && !user.get_active_hand())
		user.put_in_hands(choice)
	else
		choice.dropInto(loc)
	update_icon()
	return choice

GLOBAL_LIST_INIT(random_book_templates, list(
	list("Fiction", "The Glass Ocean", "A. Mariner", "<p>A quiet voyage across a sea that reflects every choice its sailors never made.</p>"),
	list("Fiction", "Clockwork Garden", "E. Vane", "<p>In a garden of brass flowers, a caretaker learns that winding the world has a price.</p>"),
	list("Non-Fiction", "Notes on Orbital Agriculture", "Dr. L. Sato", "<p>A practical survey of hydroponic yields, nutrient balance, and stubborn tomato plants.</p>"),
	list("Non-Fiction", "A Short History of Paper", "M. Quill", "<p>From bark and clay to carbon copies and the eternal frustration of misplaced forms.</p>"),
	list("Religion", "Hymns of the Quiet Star", "Anonymous", "<p>Collected verses about patience, small kindnesses, and looking up at the dark.</p>"),
	list("Religion", "Meditations on the Void", "Sister Halden", "<p>Reflections written for long shifts aboard deep-space installations.</p>"),
	list("Adult", "The Velvet Ledger", "N. Dusk", "<p>A scandalous accountant's memoir, heavily redacted and suspiciously popular.</p>"),
	list("Reference", "Field Guide to Bureaucracy", "Office of Records", "<p>A concise reference for filing, stamping, folding, and surviving paperwork.</p>"),
	list("Reference", "Handbook of Common Devices", "Engineering Guild", "<p>Plain explanations for tools, machines, and the occasional mysterious button.</p>")
))

/proc/create_random_books(amount, location, fail_loud = FALSE, category = null, obj/item/book/existing_book)
	. = list()
	if(!isnum(amount) || amount < 1)
		return
	if(prob(25))
		category = null
	var/created_count = 0
	if(SSdbcore.Connect())
		var/datum/db_query/query_get_random_books = SSdbcore.NewQuery({"
			SELECT title, author, content
			FROM [format_table_name("library")]
			WHERE isnull(deleted) AND (:category IS NULL OR category = :category)
			ORDER BY rand() LIMIT :limit
		"}, list("category" = category, "limit" = amount))
		if(query_get_random_books.Execute(async = FALSE))
			while(query_get_random_books.NextRow())
				var/list/book_deets = query_get_random_books.item
				var/obj/item/book/to_randomize = existing_book ? existing_book : new /obj/item/book(location)
				var/datum/book_info/data = new /datum/book_info()
				data.set_title(book_deets[1], trusted = TRUE)
				data.set_author(book_deets[2], trusted = TRUE)
				data.set_content(book_deets[3], trusted = TRUE)
				to_randomize.apply_book_info(data, rename = TRUE)
				if(!existing_book)
					to_randomize.gen_random_icon_state()
				. += to_randomize
				created_count++
				if(existing_book)
					break
		qdel(query_get_random_books)
	while(created_count < amount)
		var/list/candidates = list()
		for(var/list/entry in GLOB.random_book_templates)
			if(!category || entry[1] == category)
				candidates += entry
		if(!length(candidates))
			candidates = GLOB.random_book_templates
		var/list/chosen = pick(candidates)
		var/obj/item/book/to_randomize = existing_book ? existing_book : new /obj/item/book(location)
		var/datum/book_info/data = new /datum/book_info(chosen[2], chosen[3], chosen[4])
		to_randomize.apply_book_info(data, rename = TRUE)
		if(!existing_book)
			to_randomize.gen_random_icon_state()
		. += to_randomize
		created_count++
		if(existing_book)
			break
	return

/obj/item/book/manual/random
	icon_state = "random_book"

/obj/item/book/manual/random/Initialize(mapload)
	..()
	var/static/banned_books = list(/obj/item/book/manual/random, /obj/item/book/manual/nuclear)
	var/list/candidates = subtypesof(/obj/item/book/manual) - banned_books
	if(length(candidates))
		var/newtype = pick(candidates)
		new newtype(loc)
	return INITIALIZE_HINT_QDEL

/obj/item/book/random
	icon_state = "random_book"
	var/random_category = null
	var/random_loaded = FALSE

/obj/item/book/random/Initialize(mapload)
	. = ..()
	gen_random_icon_state()

/obj/item/book/random/attack_self(mob/user)
	if(!random_loaded)
		create_random_books(1, loc, TRUE, random_category, src)
		random_loaded = TRUE
	if(!user)
		return
	return ..()

/obj/structure/bookcase/random
	load_random_books = TRUE
	books_to_load = 2
	icon_state = "book-0"

/obj/structure/bookcase/random/Initialize(mapload)
	. = ..()
	if(books_to_load && isnum(books_to_load))
		books_to_load += pick(-1, -1, 0, 1, 1)
	load_shelf()
	update_icon()
	return .

/obj/structure/bookcase/random/fiction
	name = "bookcase (Fiction)"
	random_category = "Fiction"

/obj/structure/bookcase/random/nonfiction
	name = "bookcase (Non-Fiction)"
	random_category = "Non-fiction"

/obj/structure/bookcase/random/religion
	name = "bookcase (Religion)"
	random_category = "Religion"

/obj/structure/bookcase/random/adult
	name = "bookcase (Adult)"
	random_category = "Adult"

/obj/structure/bookcase/random/reference
	name = "bookcase (Reference)"
	random_category = "Reference"
	var/ref_book_prob = 20

/obj/structure/bookcase/random/reference/load_shelf()
	while(books_to_load > 0 && prob(ref_book_prob))
		books_to_load--
		new /obj/item/book/manual/random(src)
	return ..()

/*
 * Codex Gigas
 */

/obj/item/book/codex_gigas
	name = "\improper Codex Gigas"
	desc = "A book documenting the nature of devils."
	icon = 'icons/obj/library.dmi'
	icon_state = "demonomicon"
	throw_range = 10
	title = "the Codex Gigas"
	author = "Forces beyond your comprehension"
	dat = "<p>A book documenting the nature of devils.</p>"
	unique = 1

/*
 * Barcode scanner
 */

/obj/item/barcodescanner
	name = "barcode scanner"
	icon = 'icons/obj/library.dmi'
	icon_state = "scanner"
	desc = "A fabulous tool if you need to scan a barcode."
	throw_range = 5
	w_class = ITEM_SIZE_TINY
	var/weakref/computer_ref
	var/datum/book_info/book_data
	var/mode = 0

/obj/item/barcodescanner/attack_self(mob/user)
	mode += 1
	if(mode > 3)
		mode = 0
	var/modedesc
	switch(mode)
		if(0)
			modedesc = "Scan book to local buffer."
		if(1)
			modedesc = "Scan book to local buffer and set associated computer buffer to match."
		if(2)
			modedesc = "Scan book to local buffer, attempt to check in scanned book."
		if(3)
			modedesc = "Scan book to local buffer, attempt to add book to general inventory."
		else
			modedesc = "ERROR"
	if(user)
		to_chat(user, "[src] Status Display:")
		to_chat(user, " - Mode [mode] : [modedesc]")
		if(computer_ref && computer_ref.resolve())
			to_chat(user, SPAN_GOOD("Computer has been associated with this unit."))
		else
			to_chat(user, SPAN_BAD("No associated computer found. Only local scans will function properly."))
		to_chat(user, "\n")

/obj/item/barcodescanner/resolve_attackby(atom/A, mob/user, click_params)
	if(istype(A, /obj/item/book))
		return scan_book(A, user)
	if(istype(A, /obj/machinery/libraryscanner))
		computer_ref = weakref(A)
		if(user)
			to_chat(user, SPAN_NOTICE("You link [src] to [A]."))
		return TRUE
	return ..()

/obj/item/barcodescanner/proc/scan_book(obj/item/book/B, mob/user)
	if(!istype(B))
		return FALSE
	var/datum/book_info/info = B.get_book_info(TRUE).return_copy()
	book_data = info
	var/obj/machinery/libraryscanner/computer = computer_ref ? computer_ref.resolve() : null
	if(!istype(computer))
		if(mode == 0)
			if(user)
				to_chat(user, SPAN_NOTICE("[src]'s screen flashes: 'Book stored in buffer.'"))
			return TRUE
		if(user)
			to_chat(user, SPAN_ALERT("[src]'s screen flashes: 'No associated computer found!'"))
		return TRUE
	switch(mode)
		if(0)
			if(user)
				to_chat(user, SPAN_NOTICE("[src]'s screen flashes: 'Book stored in buffer.'"))
		if(1)
			computer.cache = B
			if(user)
				to_chat(user, SPAN_NOTICE("[src]'s screen flashes: 'Book stored in buffer. Book title stored in associated computer buffer.'"))
		if(2)
			if(computer.check_in_book(info))
				if(user)
					to_chat(user, SPAN_NOTICE("[src]'s screen flashes: 'Book stored in buffer. Book has been checked in.'"))
			else
				if(user)
					to_chat(user, SPAN_NOTICE("[src]'s screen flashes: 'Book stored in buffer. No active check-out record found for current title.'"))
		if(3)
			computer.add_to_inventory(info)
			if(user)
				to_chat(user, SPAN_NOTICE("[src]'s screen flashes: 'Book stored in buffer. Title added to general inventory.'"))
	return TRUE

/obj/item/language_manual
	name = "language manual"
	desc = "A slim book that promises to teach a language in seconds."
	icon = 'icons/obj/library.dmi'
	icon_state = "book2"
	w_class = ITEM_SIZE_SMALL
	/// Charges remaining; negative values mean unlimited uses.
	var/charges = 1
	/// Type path (or instance) of the language taught by this manual.
	var/datum/language/language = /datum/language/english
	/// Flavour text shown when the language is learned.
	var/flavour_text = "suddenly your mind is filled with new words and phrases"

/obj/item/language_manual/proc/get_language_datum()
	if(ispath(language))
		return all_languages[initial(language.name)]
	if(istype(language))
		return language
	return all_languages[language]

/obj/item/language_manual/attack_self(mob/living/user)
	if(!isliving(user))
		return
	var/datum/language/L = get_language_datum()
	if(!L)
		to_chat(user, SPAN_WARNING("\The [src] seems to be missing its text."))
		return
	if(L in user.languages)
		to_chat(user, SPAN_WARNING("You skim through \the [src], but you already know [L.name]."))
		return
	to_chat(user, SPAN_WARNING("You start skimming through \the [src], and [flavour_text]."))
	user.add_language(L.name)
	use_charge(user)

/obj/item/language_manual/attack(mob/living/M, mob/living/user, target_zone, animate = TRUE)
	if(!istype(M) || !istype(user))
		return ..()
	if(M == user)
		attack_self(user)
		return TRUE
	var/datum/language/L = get_language_datum()
	if(!L)
		return ..()
	playsound(src, SFX_PUNCH, 25, TRUE, -1)
	if(M.stat == DEAD)
		M.visible_message(
			SPAN_DANGER("[user] smacks \the [M]'s lifeless corpse with \the [src]."),
			SPAN_DANGER("[user] smacks your lifeless corpse with \the [src]."),
			SPAN_NOTICE("You hear smacking."),
			exclude_mobs = list(user)
		)
		user.show_message(SPAN_DANGER("You smack \the [M]'s lifeless corpse with \the [src]."), VISIBLE_MESSAGE, SPAN_NOTICE("You hear smacking."), AUDIBLE_MESSAGE)
	else if(L in M.languages)
		M.visible_message(
			SPAN_DANGER("[user] beats \the [M] over the head with \the [src]!"),
			SPAN_DANGER("[user] beats you over the head with \the [src]!"),
			SPAN_NOTICE("You hear smacking."),
			exclude_mobs = list(user)
		)
		user.show_message(SPAN_DANGER("You beat \the [M] over the head with \the [src]!"), VISIBLE_MESSAGE, SPAN_NOTICE("You hear smacking."), AUDIBLE_MESSAGE)
	else
		M.visible_message(
			SPAN_NOTICE("[user] teaches \the [M] by beating \the [M] over the head with \the [src]!"),
			SPAN_NOTICE("As [user] hits you with \the [src], [flavour_text]."),
			SPAN_NOTICE("You hear smacking."),
			exclude_mobs = list(user)
		)
		user.show_message(SPAN_NOTICE("You teach \the [M] by beating \the [M] over the head with \the [src]!"), VISIBLE_MESSAGE, SPAN_NOTICE("You hear smacking."), AUDIBLE_MESSAGE)
		M.add_language(L.name)
		use_charge(user)
	return TRUE

/obj/item/language_manual/proc/use_charge(mob/user)
	if(charges > 0)
		charges--
	if(charges != 0)
		return
	user.visible_message(
		SPAN_NOTICE("The cover of \the [src] shifts and changes, and it slips out of [user]'s hands!"),
		SPAN_WARNING("The cover and contents of \the [src] start shifting and changing!")
	)
	new /obj/item/book/manual/random(get_turf(src))
	qdel(src)

/obj/item/language_manual/codespeak_manual
	name = "codespeak manual"
	desc = "The book's cover reads: \"Codespeak(tm) - Secure your communication with metaphors so elaborate, they seem randomly generated!\""
	language = /datum/language/codespeak
	flavour_text = "suddenly your mind is filled with codewords and responses"

/obj/item/language_manual/codespeak_manual/unlimited
	name = "deluxe codespeak manual"
	charges = -1

/obj/item/language_manual/random_human
	name = "human language manual"
	desc = "A compact language primer."
	charges = 5
	flavour_text = "you feel empowered with a mastery of a new tongue"

/obj/item/language_manual/random_human/Initialize()
	. = ..()
	var/list/available_languages = list(
		/datum/language/human/german,
		/datum/language/human/chinese,
		/datum/language/human/arabic,
		/datum/language/human/indian,
		/datum/language/human/iberian,
		/datum/language/human/russian,
		/datum/language/human/french,
		/datum/language/human/japanese,
		/datum/language/human/italian
	)
	language = pick(available_languages)
	var/datum/language/L = get_language_datum()
	if(L)
		name = "[L.name] manual"
		desc = "A slim language primer for learning [L.name]."

// ---------------------------------------------------------------------------
// Painting and gallery art system
// ---------------------------------------------------------------------------

/obj/structure/easel
	name = "easel"
	desc = "Only for the finest of art!"
	icon = 'icons/obj/artstuff.dmi'
	icon_state = "easel"
	density = TRUE
	var/obj/item/canvas/painting = null

/obj/structure/easel/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/canvas))
		var/obj/item/canvas/canvas = I
		if(!user.unEquip(canvas))
			return TRUE
		painting = canvas
		canvas.forceMove(get_turf(src))
		canvas.layer = layer + 0.1
		user.visible_message(SPAN_NOTICE("[user] puts \the [canvas] on \the [src]."), SPAN_NOTICE("You place \the [canvas] on \the [src]."))
		return TRUE
	return ..()

/obj/structure/easel/Move()
	var/turf/T = get_turf(src)
	. = ..()
	if(!.)
		return
	if(painting && painting.loc == T)
		painting.forceMove(get_turf(src))
	else
		painting = null

/obj/item/canvas
	name = "canvas"
	desc = "Draw out your soul on this canvas!"
	icon = 'icons/obj/artstuff.dmi'
	icon_state = "11x11"
	w_class = ITEM_SIZE_NORMAL
	var/width = 11
	var/height = 11
	var/list/grid
	/// empty canvas color
	var/canvas_color = "#ffffff"
	/// Is it clean canvas or was there something painted on it at some point, used to decide when to show wip splotch overlay
	var/used = FALSE
	var/finalized = FALSE
	var/icon_generated = FALSE
	var/icon/generated_icon
	/// boolean that blocks persistence from saving it.
	var/no_save = FALSE

	/// reference to the last patron's mind datum, used to allow them (and no others) to change the frame before the round ends.
	var/weakref/last_patron

	var/datum/painting/painting_metadata

	var/framed_offset_x = 11
	var/framed_offset_y = 10
	var/pixels_per_unit = 24

	pixel_x = 11
	pixel_y = 10

/obj/item/canvas/Initialize()
	. = ..()
	reset_grid()
	painting_metadata = new /datum/painting
	painting_metadata.title = "Untitled Artwork"
	painting_metadata.creation_round_id = game_id
	painting_metadata.width = width
	painting_metadata.height = height

/obj/item/canvas/proc/reset_grid()
	grid = new/list(width, height)
	for(var/x in 1 to width)
		for(var/y in 1 to height)
			grid[x][y] = canvas_color

/obj/item/canvas/attack_self(mob/user)
	tgui_interact(user)

/obj/item/canvas/tgui_state(mob/user)
	if(finalized)
		return GLOB.physical_obscured_tgui_state
	return GLOB.default_tgui_state

/obj/item/canvas/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Canvas", name, 520, 520)
		ui.open()

/obj/item/canvas/attackby(obj/item/I, mob/user, params)
	if(user.a_intent != I_HURT)
		tgui_interact(user)
		return TRUE
	return ..()

/obj/item/canvas/tgui_data(mob/user)
	var/list/data = list()
	data["px_per_unit"] = pixels_per_unit
	data["grid"] = grid
	data["name"] = painting_metadata.title
	data["author"] = painting_metadata.creator_name
	data["patron"] = painting_metadata.patron_name
	data["medium"] = painting_metadata.medium
	data["date"] = painting_metadata.creation_date
	data["finalized"] = finalized
	data["editable"] = !finalized
	data["show_plaque"] = istype(loc, /obj/structure/sign/painting)
	var/obj/item/painting_implement = user?.get_active_hand()
	data["paint_tool_color"] = get_paint_tool_color(painting_implement)
	data["paint_tool_palette"] = get_paint_tool_palette(painting_implement)
	return data

/obj/item/canvas/examine(mob/user)
	. = ..()
	tgui_interact(user)

/obj/item/canvas/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	. = ..()
	if(.)
		return TRUE
	var/mob/user = ui?.user || usr
	switch(action)
		if("paint")
			if(finalized)
				return TRUE
			var/obj/item/painting_implement = user.get_active_hand()
			var/tool_color = get_paint_tool_color(painting_implement)
			if(!tool_color)
				return FALSE
			var/list/point_data = params["data"]
			if(!islist(point_data))
				return TRUE
			for(var/list/point in point_data)
				if(!islist(point))
					continue
				var/x = text2num("[point["x"]]")
				var/y = text2num("[point["y"]]")
				if(!x || !y || x < 1 || x > width || y < 1 || y > height)
					continue
				grid[x][y] = tool_color
			var/medium = get_paint_tool_medium(painting_implement)
			if(medium)
				if(painting_metadata.medium && painting_metadata.medium != medium)
					painting_metadata.medium = "Mixed medium"
				else
					painting_metadata.medium = medium
			used = TRUE
			update_icon()
			return TRUE
		if("select_color")
			var/obj/item/painting_implement = user.get_active_hand()
			if(istype(painting_implement, /obj/item/paint_palette))
				var/obj/item/paint_palette/palette = painting_implement
				var/selected = params["selected_color"]
				if(istext(selected))
					palette.current_color = selected
			return TRUE
		if("finalize")
			finalize(user)
			return TRUE
		if("patronage")
			patron(user)
			return TRUE
	return FALSE

/obj/item/canvas/proc/finalize(mob/user)
	if(painting_metadata.loaded_from_json || finalized)
		return
	finalized = TRUE
	if(user)
		painting_metadata.creator_ckey = user.ckey
		painting_metadata.creator_name = user.real_name ? user.real_name : user.name
	painting_metadata.creation_date = time2text(world.realtime)
	painting_metadata.creation_round_id = game_id
	generate_proper_overlay()
	try_rename(user)

/obj/item/canvas/proc/patron(mob/user)
	if(!finalized || !isliving(user))
		return
	if(!painting_metadata.loaded_from_json)
		if(tgui_alert(user, "The painting hasn't been archived yet and will be lost at the end of the shift if not placed in an eligible frame. Continue?", "Unarchived Painting", list("Yes", "No")) != "Yes")
			return
	var/mob/living/living_user = user
	var/obj/item/card/id/id_card = living_user.GetIdCard()
	if(!id_card)
		to_chat(user, SPAN_WARNING("You don't even have an ID and you want to be an art patron?"))
		return
	if(!id_card.associated_account_number)
		to_chat(user, SPAN_WARNING("No valid account found."))
		return
	var/datum/money_account/account = get_account(id_card.associated_account_number)
	if(!account)
		to_chat(user, SPAN_WARNING("No valid account found."))
		return
	if(account.money < painting_metadata.credit_value)
		to_chat(user, SPAN_WARNING("You can't afford this."))
		return
	var/sniped_amount = painting_metadata.credit_value
	var/offer_amount = tgui_input_number(user, "How much do you want to offer?", "Patronage Amount", (painting_metadata.credit_value + 1), account.money, painting_metadata.credit_value)
	if(!offer_amount || QDELETED(user) || QDELETED(src))
		return
	if(sniped_amount != painting_metadata.credit_value)
		return
	if(!account.withdraw(offer_amount, "Painting patronage", "Art Gallery"))
		to_chat(user, SPAN_WARNING("Transaction failure. Please try again."))
		return
	painting_metadata.patron_ckey = user.ckey
	painting_metadata.patron_name = user.real_name
	painting_metadata.credit_value = offer_amount
	last_patron = weakref(user.mind)
	to_chat(user, SPAN_NOTICE("The gallery thanks you for your contribution. You're now the official patron of this painting."))
	var/list/possible_frames = SSpersistent_paintings.get_available_frames(offer_amount)
	if(possible_frames.len <= 1)
		return
	if(tgui_alert(user, "Do you want to change the frame appearance now? You can do so later this shift with Alt-Click as long as you're a patron.", "Patronage Frame", list("Yes", "No")) != "Yes")
		return
	if(!can_select_frame(user))
		return
	SStgui.close_uis(src)
	select_new_frame(user, possible_frames)

/obj/item/canvas/proc/can_select_frame(mob/user)
	if(!istype(loc, /obj/structure/sign/painting))
		return FALSE
	if(!user || user.stat == DEAD || user.incapacitated())
		return FALSE
	if(!user.Adjacent(loc))
		return FALSE
	if(!last_patron || last_patron.resolve() != user.mind)
		return FALSE
	return TRUE

/obj/item/canvas/proc/select_new_frame(mob/user, list/candidates)
	var/list/possible_frames = candidates || SSpersistent_paintings.get_available_frames(painting_metadata.credit_value)
	var/list/radial_options = list()
	for(var/frame_name in possible_frames)
		var/state_name = "[icon_state]frame_[frame_name]"
		if(!(state_name in icon_states(icon)))
			continue
		radial_options[frame_name] = image(icon, state_name)
	if(!length(radial_options))
		return
	var/result = show_radial_menu(user, loc, radial_options, radius = 60, custom_check = CALLBACK(src, PROC_REF(can_select_frame), user))
	if(!result)
		return
	painting_metadata.frame_type = result
	var/obj/structure/sign/painting/our_frame = loc
	if(istype(our_frame))
		our_frame.balloon_alert(user, "frame set to [result]")
		our_frame.update_icon()

/obj/item/canvas/on_update_icon()
	cut_overlays()
	if(icon_generated && generated_icon)
		var/mutable_appearance/detail = mutable_appearance(generated_icon)
		detail.pixel_x = 1
		detail.pixel_y = 1
		add_overlay(detail)
		return
	if(!used)
		return
	var/state_name = "[icon_state]wip"
	if(state_name in icon_states(icon))
		var/mutable_appearance/detail = mutable_appearance(icon, state_name)
		detail.pixel_x = 1
		detail.pixel_y = 1
		add_overlay(detail)

/obj/item/canvas/proc/generate_proper_overlay()
	if(icon_generated)
		return
	ensure_painting_image_dir()
	var/png_filename = "data/paintings/images/temp_painting.png"
	var/image_data = get_data_string()
	var/result = rustg_dmi_create_png(png_filename, "[width]", "[height]", image_data)
	if(result)
		stack_trace("Error generating painting png: [result]")
		return
	painting_metadata.md5 = md5(lowertext(image_data))
	generated_icon = icon(file(png_filename))
	if(!generated_icon)
		stack_trace("Error loading generated painting png.")
		return
	icon_generated = TRUE
	update_icon()

/obj/item/canvas/proc/get_data_string()
	var/list/data = list()
	for(var/y in 1 to height)
		for(var/x in 1 to width)
			data += grid[x][y]
	return jointext(data, "")

/obj/item/canvas/proc/get_paint_tool_color(obj/item/painting_implement)
	if(!painting_implement)
		return
	if(istype(painting_implement, /obj/item/paint_palette))
		var/obj/item/paint_palette/palette = painting_implement
		return palette.current_color
	if(istype(painting_implement, /obj/item/pen/crayon))
		var/obj/item/pen/crayon/crayon = painting_implement
		return crayon.colour
	if(istype(painting_implement, /obj/item/pen))
		var/obj/item/pen/pen = painting_implement
		return painting_pen_color(pen.colour)
	if(istype(painting_implement, /obj/item/soap) || istype(painting_implement, /obj/item/reagent_containers/glass/rag))
		return canvas_color
	return

/proc/painting_pen_color(colour)
	if(!colour)
		return "#000000"
	var/colour_text = "[colour]"
	if(findtext(colour_text, "#"))
		return colour_text
	switch(lowertext(colour_text))
		if("black")
			return "#000000"
		if("blue")
			return "#0000ff"
		if("red")
			return "#ff0000"
		if("green")
			return "#008000"
		if("white")
			return "#ffffff"
	return "#000000"

/obj/item/canvas/proc/get_paint_tool_medium(obj/item/painting_implement)
	if(!painting_implement)
		return
	if(istype(painting_implement, /obj/item/paint_palette))
		return "Oil on canvas"
	if(istype(painting_implement, /obj/item/pen/crayon))
		return "Crayon on canvas"
	if(istype(painting_implement, /obj/item/pen))
		return "Ink on canvas"
	if(istype(painting_implement, /obj/item/soap) || istype(painting_implement, /obj/item/reagent_containers/glass/rag))
		return
	return "Unknown medium"

/obj/item/canvas/proc/get_paint_tool_palette(obj/item/painting_implement)
	if(!istype(painting_implement, /obj/item/paint_palette))
		return
	var/obj/item/paint_palette/palette = painting_implement
	var/list/painting_data = list()
	for(var/hexcolor in palette.colors)
		painting_data += list(list(
			"color" = hexcolor,
			"is_selected" = (hexcolor == palette.current_color),
		))
	return painting_data

/obj/item/canvas/proc/try_rename(mob/user)
	if(!user || painting_metadata.loaded_from_json)
		return
	var/new_name = tgui_input_text(user, "What do you want to name the painting?", "Title Your Masterpiece", painting_metadata.title)
	if(new_name && new_name != painting_metadata.title && user.Adjacent(src))
		painting_metadata.title = new_name
	var/sign_choice = tgui_alert(user, "Do you want to sign it or remain anonymous?", "Sign painting?", list("Yes", "No"))
	if(sign_choice != "Yes")
		painting_metadata.creator_name = "Anonymous"
	SStgui.update_uis(src)

/obj/item/canvas/proc/fill_grid_from_icon(icon/I)
	var/h = I.Height() + 1
	for(var/x in 1 to width)
		for(var/y in 1 to height)
			var/px = I.GetPixel(x, h - y)
			grid[x][y] = px ? px : canvas_color

/obj/item/canvas/nineteen_nineteen
	name = "canvas (19x19)"
	icon_state = "19x19"
	width = 19
	height = 19
	pixel_x = 7
	pixel_y = 7
	framed_offset_x = 7
	framed_offset_y = 7

/obj/item/canvas/twentythree_nineteen
	name = "canvas (23x19)"
	icon_state = "23x19"
	width = 23
	height = 19
	pixel_x = 5
	pixel_y = 7
	framed_offset_x = 5
	framed_offset_y = 7

/obj/item/canvas/twentythree_twentythree
	name = "canvas (23x23)"
	icon_state = "23x23"
	width = 23
	height = 23
	pixel_x = 5
	pixel_y = 5
	framed_offset_x = 5
	framed_offset_y = 5

/obj/item/canvas/twentyfour_twentyfour
	name = "canvas (AI Universal Standard)"
	desc = "Besides being almost too large for a standard frame, the AI can accept these as a display from their internal database after you've hung it up."
	icon_state = "24x24"
	width = 24
	height = 24
	pixel_x = 4
	pixel_y = 4
	framed_offset_x = 4
	framed_offset_y = 4

/obj/item/canvas/thirtysix_twentyfour
	name = "canvas (36x24)"
	desc = "A very large canvas to draw out your soul on. You'll need a larger frame to put it on a wall."
	icon = 'icons/obj/artstuff_64x64.dmi'
	icon_state = "36x24"
	width = 36
	height = 24
	pixel_x = -4
	pixel_y = 4
	framed_offset_x = 14
	framed_offset_y = 4
	pixels_per_unit = 20
	w_class = ITEM_SIZE_LARGE

/obj/item/canvas/fortyfive_twentyseven
	name = "canvas (45x27)"
	desc = "The largest canvas available on the space market. You'll need a larger frame to put it on a wall."
	icon = 'icons/obj/artstuff_64x64.dmi'
	icon_state = "45x27"
	width = 45
	height = 27
	pixel_x = -8
	pixel_y = 2
	framed_offset_x = 9
	framed_offset_y = 4
	pixels_per_unit = 18
	w_class = ITEM_SIZE_LARGE

/obj/item/paint_palette
	name = "paint palette"
	desc = "paintbrush included"
	icon = 'icons/obj/artstuff.dmi'
	icon_state = "palette"
	item_state = "palette"
	item_icons = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/palette_lefthand.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/palette_righthand.dmi',
	)
	w_class = ITEM_SIZE_TINY
	var/current_color = "#000000"
	var/list/colors = list("#000000", "#ffffff", "#da0000", "#ff9300", "#fff200", "#a8e61d", "#00b7ef", "#da00ff", "#ff69b4", "#8b4513", "#808080", "#00ffff", "#c0c0c0", "#800000")

/obj/item/paint_palette/attack_self(mob/user)
	var/chosen_color = input(user, "Pick a paint color.", name, current_color) as color|null
	if(chosen_color)
		current_color = chosen_color
	return

/obj/item/paint_palette/examine(mob/user)
	. = ..()
	to_chat(user, SPAN_NOTICE("It is currently set to [current_color]. Use it in-hand to choose a different color, or pick a preset from the canvas palette."))

/obj/structure/sign/painting
	name = "Painting"
	desc = "Art or \"Art\"? You decide."
	icon = 'icons/obj/decals.dmi'
	icon_state = "frame-empty"
	var/obj/item/canvas/current_canvas
	var/desc_with_canvas
	var/persistence_id
	/// The list of canvas types accepted by this frame
	var/list/accepted_canvas_types = list(
		/obj/item/canvas,
		/obj/item/canvas/nineteen_nineteen,
		/obj/item/canvas/twentythree_nineteen,
		/obj/item/canvas/twentythree_twentythree,
		/obj/item/canvas/twentyfour_twentyfour,
	)

/obj/structure/sign/painting/Initialize()
	. = ..()
	if(SSpersistent_paintings)
		SSpersistent_paintings.painting_frames += src
		if(SSpersistent_paintings.initialized)
			load_persistent()

/obj/structure/sign/painting/Destroy()
	if(SSpersistent_paintings)
		SSpersistent_paintings.painting_frames -= src
	return ..()

/obj/structure/sign/painting/attackby(obj/item/I, mob/user, params)
	if(!current_canvas && istype(I, /obj/item/canvas))
		frame_canvas(user, I)
		return TRUE
	if(current_canvas && current_canvas.painting_metadata.title == "Untitled Artwork" && istype(I, /obj/item/pen))
		try_rename(user)
		return TRUE
	if(current_canvas && isWirecutter(I))
		current_canvas.forceMove(get_turf(src))
		to_chat(user, SPAN_NOTICE("You remove the painting from the frame."))
		return TRUE
	return ..()

/obj/structure/sign/painting/examine(mob/user)
	. = ..()
	if(persistence_id)
		to_chat(user, SPAN_NOTICE("Any painting placed here will be archived at the end of the shift."))
	if(current_canvas)
		current_canvas.tgui_interact(user)
		to_chat(user, SPAN_NOTICE("Use wirecutters to remove the painting."))
		if(current_canvas.last_patron && current_canvas.last_patron.resolve() == user?.mind)
			to_chat(user, SPAN_NOTICE("<b>Alt-Click</b> to select a new appearance for the frame of this painting."))

/obj/structure/sign/painting/Exited(atom/movable/movable, atom/new_loc)
	. = ..()
	if(movable == current_canvas)
		current_canvas = null
		update_icon()

/obj/structure/sign/painting/AltClick(mob/user)
	if(current_canvas && current_canvas.can_select_frame(user))
		INVOKE_ASYNC(current_canvas, TYPE_PROC_REF(/obj/item/canvas, select_new_frame), user)

/obj/structure/sign/painting/proc/frame_canvas(mob/user, obj/item/canvas/new_canvas)
	if(!(new_canvas.type in accepted_canvas_types))
		to_chat(user, SPAN_WARNING("[new_canvas] won't fit in this frame."))
		return FALSE
	if(!user.unEquip(new_canvas, src))
		to_chat(user, SPAN_WARNING("You can't let go of [new_canvas]."))
		return FALSE
	current_canvas = new_canvas
	if(!current_canvas.finalized)
		current_canvas.finalize(user)
	to_chat(user, SPAN_NOTICE("You frame [current_canvas]."))
	update_icon()
	return TRUE

/obj/structure/sign/painting/proc/try_rename(mob/user)
	if(current_canvas && current_canvas.painting_metadata.title == "Untitled Artwork")
		current_canvas.try_rename(user)

/obj/structure/sign/painting/on_update_icon()
	cut_overlays()
	if(!current_canvas || !current_canvas.generated_icon)
		icon = initial(icon)
		icon_state = initial(icon_state)
		SetName(initial(name))
		desc = initial(desc)
		return
	icon = null
	var/mutable_appearance/painting = mutable_appearance(current_canvas.generated_icon)
	painting.pixel_x = current_canvas.framed_offset_x
	painting.pixel_y = current_canvas.framed_offset_y
	add_overlay(painting)
	var/frame_type = current_canvas.painting_metadata.frame_type || "simple"
	var/frame_state = "[current_canvas.icon_state]frame_[frame_type]"
	if(frame_state in icon_states(current_canvas.icon))
		add_overlay(image(current_canvas.icon, frame_state))
	SetName("painting - [current_canvas.painting_metadata.title]")
	desc = desc_with_canvas || initial(desc)

/obj/structure/sign/painting/proc/load_persistent()
	if(!persistence_id)
		return FALSE
	var/list/valid_paintings = SSpersistent_paintings.get_paintings_with_tag(persistence_id)
	if(!length(valid_paintings))
		return FALSE
	var/datum/painting/painting = pick(valid_paintings)
	var/png = "data/paintings/images/[painting.md5].png"
	if(!fexists(png))
		return FALSE
	var/icon/I = icon(file(png))
	if(!I)
		return FALSE
	var/obj/item/canvas/new_canvas
	var/w = I.Width()
	var/h = I.Height()
	for(var/T in typesof(/obj/item/canvas))
		var/obj/item/canvas/candidate = new T(src)
		if(candidate.width == w && candidate.height == h)
			if(!(candidate.type in accepted_canvas_types))
				stack_trace("Found painting with canvas size not compatible with this frame. Canvas type: [candidate.type]")
				qdel(candidate)
				return FALSE
			new_canvas = candidate
			break
		qdel(candidate)
	if(!istype(new_canvas))
		stack_trace("Found painting size with no matching canvas type.")
		return FALSE
	new_canvas.painting_metadata = painting
	new_canvas.fill_grid_from_icon(I)
	new_canvas.generated_icon = I
	new_canvas.icon_generated = TRUE
	new_canvas.finalized = TRUE
	new_canvas.SetName("painting - [painting.title]")
	current_canvas = new_canvas
	current_canvas.update_icon()
	update_icon()
	return TRUE

/obj/structure/sign/painting/proc/save_persistent()
	if(!persistence_id || !current_canvas || current_canvas.no_save || current_canvas.painting_metadata.loaded_from_json)
		return
	ensure_painting_image_dir()
	var/data = current_canvas.get_data_string()
	var/painting_md5 = md5(lowertext(data))
	for(var/datum/painting/entry in SSpersistent_paintings.paintings)
		if(entry.md5 == painting_md5)
			return
	current_canvas.painting_metadata.md5 = painting_md5
	if(!current_canvas.painting_metadata.tags)
		current_canvas.painting_metadata.tags = list(persistence_id)
	else
		current_canvas.painting_metadata.tags |= persistence_id
	var/png_path = "data/paintings/images/[painting_md5].png"
	var/result = rustg_dmi_create_png(png_path, "[current_canvas.width]", "[current_canvas.height]", data)
	if(result)
		stack_trace("Error saving persistent painting: [result]")
		return
	SSpersistent_paintings.paintings += current_canvas.painting_metadata
	SSpersistent_paintings.cache_paintings()

/obj/structure/sign/painting/library
	name = "\improper Public Painting Exhibit mounting"
	desc = "For art pieces hung by the public."
	desc_with_canvas = "A piece of art (or \"art\"). Anyone could've hung it."
	persistence_id = "library"

/obj/structure/sign/painting/library_secure
	name = "\improper Curated Painting Exhibit mounting"
	desc = "For masterpieces hand-picked by the archivist."
	desc_with_canvas = "A masterpiece hand-picked by the archivist, supposedly."
	persistence_id = "library_secure"

/obj/structure/sign/painting/library_private
	name = "\improper Private Painting Exhibit mounting"
	desc = "For art pieces deemed too subversive or too illegal to be shared outside of archivists."
	desc_with_canvas = "A painting hung away from lesser minds."
	persistence_id = "library_private"

/obj/structure/sign/painting/large
	icon = 'icons/obj/artstuff_64x64.dmi'
	accepted_canvas_types = list(
		/obj/item/canvas/thirtysix_twentyfour,
		/obj/item/canvas/fortyfive_twentyseven,
	)

/obj/structure/sign/painting/large/Initialize()
	. = ..()
	finalize_size()

/obj/structure/sign/painting/large/proc/finalize_size()
	switch(dir)
		if(SOUTH)
			pixel_y = -32
			bound_width = 64
		if(NORTH)
			bound_width = 64
		if(WEST)
			pixel_x = -29
			bound_height = 64
		if(EAST)
			bound_height = 64

/obj/structure/sign/painting/large/frame_canvas(mob/user, obj/item/canvas/new_canvas)
	. = ..()
	if(.)
		set_painting_offsets()

/obj/structure/sign/painting/large/load_persistent()
	. = ..()
	if(.)
		set_painting_offsets()

/obj/structure/sign/painting/large/proc/set_painting_offsets()
	switch(dir)
		if(EAST)
			transform = transform.Turn(90)
			pixel_x += 29
			pixel_y += 29
		if(WEST)
			transform = transform.Turn(-90)
		if(NORTH)
			pixel_y += 29

/obj/structure/sign/painting/large/Exited(atom/movable/movable, atom/new_loc)
	if(movable == current_canvas)
		switch(dir)
			if(EAST)
				transform = transform.Turn(-90)
				pixel_x -= 29
				pixel_y -= 29
			if(WEST)
				transform = transform.Turn(90)
			if(NORTH)
				pixel_y -= 29
	return ..()

/obj/structure/sign/painting/large/library
	name = "\improper Large Painting Exhibit mounting"
	desc = "For the bulkier art pieces, hand-picked by the archivist."
	desc_with_canvas = "A curated, large piece of art (or \"art\"). Hopefully the price of the canvas was worth it."
	persistence_id = "library_large"

/obj/structure/sign/painting/large/library_private
	name = "\improper Private Painting Exhibit mounting"
	desc = "For the privier and less tasteful compositions that oughtn't to be shown in a parlor nor to the masses."
	desc_with_canvas = "A painting that oughtn't to be shown to the less open-minded commoners."
	persistence_id = "library_large_private"
