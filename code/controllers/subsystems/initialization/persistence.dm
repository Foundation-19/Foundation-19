SUBSYSTEM_DEF(persistence)
	name = "Persistence"
	init_order = SS_INIT_MISC_LATE
	flags = SS_NO_FIRE | SS_NEEDS_SHUTDOWN
	var/list/tracking_values = list()
	var/list/persistence_datums = list()

/datum/controller/subsystem/persistence/Initialize()
	. = ..()
	for(var/thing in subtypesof(/datum/persistent))
		var/datum/persistent/P = new thing
		persistence_datums[thing] = P
		P.Initialize()

/datum/controller/subsystem/persistence/Shutdown()
	for(var/thing in persistence_datums)
		var/datum/persistent/P = persistence_datums[thing]
		P.Shutdown()

/datum/controller/subsystem/persistence/proc/track_value(atom/value, track_type)

	var/turf/T = get_turf(value)
	if(!T)
		return

	var/area/A = get_area(T)
	if(!A || (A.area_flags & AREA_FLAG_IS_NOT_PERSISTENT))
		return

	if(!(T.z in GLOB.using_map.station_levels) || !initialized)
		return

	if(!tracking_values[track_type])
		tracking_values[track_type] = list()
	tracking_values[track_type] += value

/datum/controller/subsystem/persistence/proc/forget_value(atom/value, track_type)
	if(tracking_values[track_type])
		tracking_values[track_type] -= value

/datum/controller/subsystem/persistence/proc/show_info(mob/user)

	if(!check_rights(R_ADMIN|R_MOD, C = user))
		return

	var/list/dat = list("<table width = '100%'>")
	var/can_modify = check_rights(R_ADMIN, 0, user)
	for(var/thing in persistence_datums)
		var/datum/persistent/P = persistence_datums[thing]
		if(P.has_admin_data)
			dat += P.GetAdminSummary(user, can_modify)
	dat += "</table>"
	var/datum/browser/popup = new(user, "admin_persistence", "Persistence Data")
	popup.set_content(jointext(dat, null))
	popup.open()

// ---------------------------------------------------------------------------
// Persistent paintings gallery
// ---------------------------------------------------------------------------

#define PAINTINGS_DATA_FORMAT_VERSION 2
#define PAINTING_DATA_FILE "data/paintings.json"
#define PAINTING_IMAGE_DIR "data/paintings/images/"

/// Only returns paintings with 23x23 or 24x24 sizes fitting AI display icon.
#define PAINTINGS_FILTER_AI_PORTRAIT (1<<0)
/// Search mode for the title of the painting
#define PAINTINGS_FILTER_SEARCH_TITLE (1<<1)
/// Ditto but for the creator's name
#define PAINTINGS_FILTER_SEARCH_CREATOR (1<<2)

#define PAINTING_PATRONAGE_OK_FRAME 150
#define PAINTING_PATRONAGE_NICE_FRAME 375
#define PAINTING_PATRONAGE_GREAT_FRAME 750
#define PAINTING_PATRONAGE_EXCELLENT_FRAME 1500
#define PAINTING_PATRONAGE_AMAZING_FRAME 3000
#define PAINTING_PATRONAGE_SUPERB_FRAME 6000
#define PAINTING_PATRONAGE_LEGENDARY_FRAME 12000

/proc/ensure_painting_image_dir()
	if(!fexists(PAINTING_IMAGE_DIR))
		rustg_file_write("paintings", "[PAINTING_IMAGE_DIR].keep")

/datum/painting
	/// md5 of the png file, also the filename.
	var/md5
	/// Title
	var/title
	/// Author's ckey
	var/creator_ckey
	/// Author's name
	var/creator_name
	/// Timestamp when painting was made (finalized ?)
	var/creation_date
	/// Round if when the painting was made
	var/creation_round_id
	/// List of this painting string tags if any
	var/list/tags
	/// Patron ckey
	var/patron_ckey
	/// Patron name
	var/patron_name
	/// The appearance of the frame overlay that appears when the painting is framed.
	var/frame_type = "simple"
	/// Amount paid by last patron for this painting
	var/credit_value = 0
	/// painting width
	var/width
	/// painting height
	var/height
	/// short painting medium description
	var/medium
	/// Was the painting loaded from json or created this round
	var/loaded_from_json = FALSE

/datum/painting/proc/load_from_json(list/json_data)
	md5 = json_data["md5"]
	title = json_data["title"]
	creator_ckey = json_data["creator_ckey"]
	creator_name = json_data["creator_name"]
	creation_date = json_data["creation_date"]
	creation_round_id = json_data["creation_round_id"]
	tags = json_data["tags"]
	patron_ckey = json_data["patron_ckey"]
	patron_name = json_data["patron_name"]
	credit_value = json_data["credit_value"]
	width = json_data["width"]
	height = json_data["height"]
	medium = json_data["medium"]
	frame_type = json_data["frame_type"]
	loaded_from_json = TRUE

/datum/painting/proc/to_json()
	var/list/new_data = list()
	new_data["md5"] = md5
	new_data["title"] = title
	new_data["creator_ckey"] = creator_ckey
	new_data["creator_name"] = creator_name
	new_data["creation_date"] = creation_date
	new_data["creation_round_id"] = creation_round_id
	new_data["tags"] = tags
	new_data["patron_ckey"] = patron_ckey
	new_data["patron_name"] = patron_name
	new_data["credit_value"] = credit_value
	new_data["width"] = width
	new_data["height"] = height
	new_data["medium"] = medium
	new_data["frame_type"] = frame_type
	return new_data

SUBSYSTEM_DEF(persistent_paintings)
	name = "Persistent Paintings"
	init_order = SS_INIT_MISC_LATE
	flags = SS_NO_FIRE | SS_NEEDS_SHUTDOWN

	/// A list of painting frames that this controls
	var/list/obj/structure/sign/painting/painting_frames = list()
	/// Hashes of paintings deleted this round
	var/list/deleted_paintings_md5s = list()

	/// A list of /datum/paintings saved or ready to be saved this round.
	var/list/paintings = list()

	/// The list of available frame reskins (they are purely cosmetic) and the associated patronage amount required for them.
	var/list/frame_types_by_patronage_tier = list(
		"simple" = 0,
		"iron" = PAINTING_PATRONAGE_OK_FRAME,
		"bamboo" = PAINTING_PATRONAGE_OK_FRAME,
		"bones" = PAINTING_PATRONAGE_OK_FRAME,
		"bronze" = PAINTING_PATRONAGE_NICE_FRAME,
		"clown" = PAINTING_PATRONAGE_NICE_FRAME,
		"frog" = PAINTING_PATRONAGE_NICE_FRAME,
		"silver" = PAINTING_PATRONAGE_GREAT_FRAME,
		"necropolis" = PAINTING_PATRONAGE_GREAT_FRAME,
		"gold" = PAINTING_PATRONAGE_EXCELLENT_FRAME,
		"diamond" = PAINTING_PATRONAGE_AMAZING_FRAME,
		"rainbow" = PAINTING_PATRONAGE_SUPERB_FRAME,
		"supermatter" = PAINTING_PATRONAGE_LEGENDARY_FRAME
	)

	/// A list of paintings' data for paintings that are currently stored in the library.
	var/list/cached_painting_data = list()
	/// A list of paintings' data for paintings that are currently stored in the library, with admin metadata
	var/list/admin_painting_data = list()

/datum/controller/subsystem/persistent_paintings/Initialize()
	ensure_painting_image_dir()
	var/json_file = PAINTING_DATA_FILE
	if(fexists(json_file))
		var/raw_text = file2text(json_file)
		if(raw_text)
			var/list/raw_data = json_decode(raw_text)
			if(islist(raw_data))
				raw_data = update_format(raw_data)
				if(islist(raw_data) && islist(raw_data["paintings"]))
					for(var/list/painting_data in raw_data["paintings"])
						var/datum/painting/loaded_painting = new
						loaded_painting.load_from_json(painting_data)
						paintings += loaded_painting

	for(var/obj/structure/sign/painting/painting_frame in painting_frames)
		if(!QDELETED(painting_frame))
			painting_frame.load_persistent()

	cache_paintings()
	return ..()

/datum/controller/subsystem/persistent_paintings/Shutdown()
	save_paintings()

/datum/controller/subsystem/persistent_paintings/proc/cache_paintings()
	cached_painting_data = list()
	admin_painting_data = list()

	for(var/datum/painting/painting in paintings)
		cached_painting_data += list(list(
			"title" = painting.title,
			"creator" = painting.creator_name,
			"md5" = painting.md5,
			"ref" = REF(painting),
			"width" = painting.width,
			"height" = painting.height,
			"ratio" = painting.width / max(painting.height, 1),
		))

		var/list/pdata = painting.to_json()
		pdata["ref"] = REF(painting)
		admin_painting_data += pdata

/datum/controller/subsystem/persistent_paintings/proc/painting_ui_data(filter = 0, admin = FALSE, search_text)
	var/searching = filter & (PAINTINGS_FILTER_SEARCH_TITLE|PAINTINGS_FILTER_SEARCH_CREATOR) && search_text
	if(!searching)
		return admin ? admin_painting_data : cached_painting_data

	var/list/filtered_paintings = list()
	var/list/searched_paintings = admin ? admin_painting_data : cached_painting_data

	for(var/painting in searched_paintings)
		if(filter & PAINTINGS_FILTER_AI_PORTRAIT && ((painting["width"] != 24 && painting["width"] != 23) || (painting["height"] != 24 && painting["height"] != 23)))
			continue
		if(searching)
			var/haystack_text = ""
			if(filter & PAINTINGS_FILTER_SEARCH_TITLE)
				haystack_text = painting["title"]
			else if(filter & PAINTINGS_FILTER_SEARCH_CREATOR)
				haystack_text = painting["creator"]
			if(!findtext(haystack_text, search_text))
				continue
		filtered_paintings += painting
	return filtered_paintings

/// Returns paintings with given tag.
/datum/controller/subsystem/persistent_paintings/proc/get_paintings_with_tag(tag_name)
	. = list()
	for(var/datum/painting/painting in paintings)
		if(!painting.tags || !(tag_name in painting.tags))
			continue
		. += painting

/// Updates paintings data format to latest if necessary
/datum/controller/subsystem/persistent_paintings/proc/update_format(list/current_data)
	if(current_data["version"] && current_data["version"] == PAINTINGS_DATA_FORMAT_VERSION)
		return current_data

	var/version = current_data["version"] || 0
	if(version < 1)
		current_data = migrate_to_version_1(current_data)
	if(version < 2)
		current_data = migrate_to_version_2(current_data)

	return current_data

/datum/controller/subsystem/persistent_paintings/proc/migrate_to_version_1(list/current_data)
	if(fexists(PAINTING_DATA_FILE))
		fcopy(PAINTING_DATA_FILE, "data/paintings_migration_backup_0.json")
	var/list/result = list()
	result["version"] = 1
	var/list/data = list()
	for(var/category in current_data)
		for(var/old_data in current_data[category])
			var/duplicate_found = FALSE
			for(var/list/entry in data)
				if(entry["md5"] == old_data["md5"])
					entry["tags"] |= category
					duplicate_found = TRUE
					break
			if(duplicate_found)
				continue
			var/old_png_path = "data/paintings/[category]/[old_data["md5"]].png"
			var/new_png_path = "[PAINTING_IMAGE_DIR][old_data["md5"]].png"
			if(fexists(old_png_path))
				fcopy(old_png_path, new_png_path)
				fdel(old_png_path)
			var/icon/painting_icon = icon(file(new_png_path))
			var/width = painting_icon ? painting_icon.Width() : 0
			var/height = painting_icon ? painting_icon.Height() : 0
			var/list/new_data = list()
			new_data["md5"] = old_data["md5"]
			new_data["title"] = old_data["title"] || "Untitled Artwork"
			new_data["creator_ckey"] = old_data["ckey"] || ""
			new_data["creator_name"] = "Anonymous"
			new_data["creation_date"] = time2text(world.realtime)
			new_data["creation_round_id"] = game_id
			new_data["tags"] = list(category, "Migrated from version 0")
			new_data["patron_ckey"] = ""
			new_data["patron_name"] = ""
			new_data["credit_value"] = 0
			new_data["width"] = width
			new_data["height"] = height
			new_data["medium"] = "Spraypaint on canvas"
			data += list(new_data)
	result["paintings"] = data
	var/f = file(PAINTING_DATA_FILE)
	fdel(f)
	f << json_encode(result)
	return result

/datum/controller/subsystem/persistent_paintings/proc/migrate_to_version_2(list/current_data)
	if(fexists(PAINTING_DATA_FILE))
		fcopy(PAINTING_DATA_FILE, "data/paintings_migration_backup_1.json")
	current_data["version"] = 2
	for(var/painting_data in current_data["paintings"])
		painting_data["tags"] |= "Migrated from version 1"
		var/credit_value = painting_data["credit_value"]
		var/list/possible_frame_types = get_available_frames(credit_value, only_current_tier = TRUE)
		painting_data["frame_type"] = pick(possible_frame_types) || "simple"
	return current_data

/**
 * returns a list of cosmetic frames which patronage tier values are are within credit_value.
 * If only_current_tier is TRUE, the list will be populated only by the ones from the highest tier.
 */
/datum/controller/subsystem/persistent_paintings/proc/get_available_frames(credit_value, only_current_tier = FALSE)
	var/list/frame_candidates = list()
	var/current_tier_patronage = 0
	for(var/frametype in frame_types_by_patronage_tier)
		var/required_patronage = frame_types_by_patronage_tier[frametype]
		if(credit_value >= required_patronage)
			if(only_current_tier && current_tier_patronage < required_patronage)
				current_tier_patronage = required_patronage
				frame_candidates.Cut()
			frame_candidates += frametype
	return frame_candidates

/// Saves all persistent paintings
/datum/controller/subsystem/persistent_paintings/proc/save_paintings()
	for(var/obj/structure/sign/painting/painting_frame in painting_frames)
		if(!QDELETED(painting_frame))
			painting_frame.save_persistent()

	save_to_file()

/// Saves all currently tracked painting data to file
/datum/controller/subsystem/persistent_paintings/proc/save_to_file()
	var/json_file = PAINTING_DATA_FILE
	var/list/collated_data = list()
	if(fexists(json_file))
		var/list/old_raw = json_decode(file2text(json_file))
		if(islist(old_raw) && islist(old_raw["paintings"]))
			for(var/list/painting_data in old_raw["paintings"])
				collated_data[painting_data["md5"]] = painting_data

	var/list/painting_data = list()
	for(var/datum/painting/painting in paintings)
		collated_data[painting.md5] = painting.to_json()

	collated_data -= deleted_paintings_md5s

	for(var/key in collated_data)
		painting_data += list(collated_data[key])

	var/list/all_data = list("version" = PAINTINGS_DATA_FORMAT_VERSION)
	all_data["paintings"] = painting_data
	var/payload = json_encode(all_data)
	var/f = file(json_file)
	fdel(f)
	f << payload

#undef PAINTINGS_DATA_FORMAT_VERSION
#undef PAINTING_DATA_FILE
#undef PAINTING_IMAGE_DIR
#undef PAINTINGS_FILTER_AI_PORTRAIT
#undef PAINTINGS_FILTER_SEARCH_TITLE
#undef PAINTINGS_FILTER_SEARCH_CREATOR
#undef PAINTING_PATRONAGE_OK_FRAME
#undef PAINTING_PATRONAGE_NICE_FRAME
#undef PAINTING_PATRONAGE_GREAT_FRAME
#undef PAINTING_PATRONAGE_EXCELLENT_FRAME
#undef PAINTING_PATRONAGE_AMAZING_FRAME
#undef PAINTING_PATRONAGE_SUPERB_FRAME
#undef PAINTING_PATRONAGE_LEGENDARY_FRAME
