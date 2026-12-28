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
		user.visible_message("[user] opens a book titled \"[src.title]\" and begins reading intently.")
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
		user.visible_message(SPAN_NOTICE("You open up the book and show it to [M]. "), \
			SPAN_NOTICE(" [user] opens up a book and shows it to [M]. "))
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
			SPAN_NOTICE("You hear smacking.")
		)
	else if(L in M.languages)
		M.visible_message(
			SPAN_DANGER("[user] beats \the [M] over the head with \the [src]!"),
			SPAN_DANGER("[user] beats you over the head with \the [src]!"),
			SPAN_NOTICE("You hear smacking.")
		)
	else
		M.visible_message(
			SPAN_NOTICE("[user] teaches \the [M] by beating \the [M] over the head with \the [src]!"),
			SPAN_NOTICE("As [user] hits you with \the [src], [flavour_text]."),
			SPAN_NOTICE("You hear smacking.")
		)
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
