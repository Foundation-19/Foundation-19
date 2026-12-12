// RANDOM IDS FOR MAPPED BLAST DOORS
//
// The IDs mappers give blast doors can be read in the public map files, so anyone could type them into a blast door
// chip and open a containment door. Once the map has loaded, every mapped blast door ID is swapped for a random one,
// together with the buttons (and any other radio parts) that share it, so the IDs are different every round.
// The only way to learn one is in game, from an open door's maintenance panel or a button's transmitter.

// Original mapped ID -> this round's random ID.
GLOBAL_LIST_EMPTY(blast_door_random_ids)
// This round's random IDs, so a door already given one is skipped.
GLOBAL_LIST_EMPTY(blast_door_random_id_set)
// IDs that code looks up by name, which must keep them.
GLOBAL_LIST_INIT(blast_door_fixed_ids, list("ASSAULT0", "ASSAULT1", "ASSAULT2", "ASSAULT3"))

/proc/new_blast_door_random_id()
	do
		. = "bd-[num2hex(rand(0x1000, 0xFFFF))][num2hex(rand(0x1000, 0xFFFF))]"
	while(GLOB.blast_door_random_id_set[.])

// Returns this round's random ID for a mapped ID, making one if needed.
/proc/get_blast_door_random_id(original)
	. = GLOB.blast_door_random_ids[original]
	if(!.)
		. = new_blast_door_random_id()
		GLOB.blast_door_random_ids[original] = .
		GLOB.blast_door_random_id_set[.] = TRUE

// Swaps every mapped blast door ID that has not been swapped yet, along with everything else using it.
// Runs once per map load batch (the first door to late-initialize does the work; the rest find their ID already swapped).
/proc/randomize_mapped_blast_door_ids()
	var/list/swaps = list()
	for(var/obj/machinery/door/blast/door in SSmachines.machinery)
		if(!door.map_placed || !istext(door.id_tag) || GLOB.blast_door_random_id_set[door.id_tag] || (door.id_tag in GLOB.blast_door_fixed_ids))
			continue
		swaps[door.id_tag] = get_blast_door_random_id(door.id_tag)
	if(!length(swaps))
		return
	for(var/obj/machinery/machine in SSmachines.machinery)
		apply_blast_door_random_id(machine, swaps)

// Moves a machine's radio parts from mapped IDs to random ones, and the machine's own ID too if it is a blast door or
// a button whose radio uses it (special buttons such as crematorium switches use their ID for other things and keep it).
// swaps is original ID -> random ID.
/proc/apply_blast_door_random_id(obj/machinery/machine, list/swaps)
	// IDs can be numbers (crematorium switches); indexing a list with a number reads by position, so only look up text.
	var/original = istext(machine.id_tag) ? machine.id_tag : null
	var/swapped = original && swaps[original]
	var/radio_swapped = FALSE
	for(var/obj/item/stock_parts/radio/radio in machine.component_parts)
		if(!istext(radio.id_tag))
			continue
		if(swaps[radio.id_tag])
			radio_swapped |= (radio.id_tag == original)
			radio.id_tag = swaps[radio.id_tag]
		else if(swapped && findtext(radio.id_tag, original, 1, length(original) + 1) == 1)
			// Presets can append a suffix to the machine's ID; keep the suffix.
			radio.id_tag = "[swapped][copytext(radio.id_tag, length(original) + 1)]"
			radio_swapped = TRUE
	if(swapped && (istype(machine, /obj/machinery/door/blast) || (radio_swapped && istype(machine, /obj/machinery/button))))
		machine.id_tag = swapped

/obj/machinery/door/blast/LateInitialize()
	..()
	if(map_placed && istext(id_tag) && !GLOB.blast_door_random_id_set[id_tag] && !(id_tag in GLOB.blast_door_fixed_ids))
		randomize_mapped_blast_door_ids()

