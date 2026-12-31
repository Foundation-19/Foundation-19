GLOBAL_LIST_EMPTY(tips_by_category)

/datum/tip
	var/category = "Baseline"
	var/list/messages = list(
		"Your round's tests will never fail if you never write any."
	)

/datum/tip/generic
	category = "Generic"
	messages = list(
		"You can catch thrown items by toggling throw mode with an empty hand active.",
		"You can climb onto a table by dragging yourself onto one.",
		"You can drag other players onto yourself to open the strip menu, letting you remove their equipment or force them to wear something.",
		"The resist button will let you resist out of handcuffs, being buckled to a chair or bed, out of locked lockers and more. Whenever you're stuck, try resisting!",
		"You can move an item out of the way by dragging it and then clicking on an adjacent tile with an empty hand.",
		"Holding alt and left clicking a tile will let you see its contents in the top right window pane, which is much faster than right clicking.",
		"You can grab someone by clicking on them with the grab intent, then upgrade the grab by clicking on the grab button in your active hand.",
		"You can use . (period) instead of : to speak into a radio.",
		"Use the Toggle Compass verb to show or hide a directional compass on your HUD.",
		"As a ghost, you can double click on people, bots, or SCPs to follow them.",
		"If a round goes badly, leave your salt behind when it ends and try again next shift.",
		"This is a game that is constantly being developed for. Expect things to be added, removed, fixed, and broken over time.",
		"Sometimes admins will do stuff. Roll with it.",
		"Plenty of things that aren't traditionally considered weapons can still be used to slowly brutalize someone, get creative!",
		"Toolboxes do more damage if they are full of things, but their contents will spill when you use them as a weapon.",
		"Switching to another weapon is always faster than reloading.",
		"You can spray a fire extinguisher or fire a gun while floating through space to change your direction. Simply fire opposite to where you want to go.",
		"Use the T hotkey or the Say verb to talk over your headset. Check your headset's channel settings with the radio UI.",
		"Alt-clicking machinery and equipment often reveals extra details or opens its interface."
	)

/datum/tip/meme
	category = "Meme"
	messages = list(
		"Occasionally the tip of the round might lie to you. Don't panic, this is normal.",
		"To defeat your enemy, click on them until they go horizontal.",
		"Just like real life, the entropy of the site can only increase with time. If things aren't on fire yet, just wait.",
		"Just the tip?",
		"See no evil, hear no evil, speak no evil.",
		"This game is older than many of the people playing it.",
		"Do not go gentle into that good night.",
		"Some people are unable to read text on a game where half of it is based on text.",
		"There is no escape.",
		"If you say the Q-word, anything bad that happens this shift is your fault.",
		"Remember, live wires want to hold hands with you.",
		"Remember, you can touch grass in real life.",
		"Spacemen can't move diagonally but most animals can. Blame the slow decline of the numpad.",
		"Your sprite represents your hitbox, so that fancy long coat makes you easier to hit. The sacrifices we make for style.",
		"DEATH IS IMMINENT!"
	)

/datum/tip/command
	category = "Command"
	messages = list(
		"Communicate with your department over the command channel and keep your crew informed during a containment breach.",
		"Your ID card's access determines which departmental channels your headset can use.",
		"You can write a custom announcement using the station announcement console.",
		"Emergency response teams can be requested through the Command and Communications console or the emergency response console.",
		"Keep a cool head during a breach: evacuating civilians and sealing the zone saves more lives than charging in alone.",
		"Department heads can use command headsets to coordinate with security, medical, engineering and research at once.",
		"Remember to check the SCP database and research console for containment status before approving an experiment."
	)

/datum/tip/medical
	category = "Medical"
	messages = list(
		"Use a health analyzer on a patient to see their damage before choosing a treatment.",
		"Bleeding can be stopped with bandages or surgical intervention; arterial bleeds will kill quickly if left untreated.",
		"You can examine a patient's body parts on the health HUD to find broken bones and internal bleeding.",
		"Surgery requires proper tools, an operating table and an anesthetic or the patient will feel everything.",
		"Keep an eye on the crew monitor console to spot injured personnel across the site and dispatch medical teams.",
		"Splints can keep a broken limb from getting worse while you prepare proper treatment.",
		"Stasis beds can hold a critically injured patient while you prepare reagents and surgery.",
		"Amnestics are stored in the dispensers near the containment and medical areas. Use them to treat exposure to cognitohazards."
	)

/datum/tip/research
	category = "Research"
	messages = list(
		"Use the SCP database to review research tiers and unlock new containment procedures.",
		"Procedures take time to run and require the correct tools and staff. Plan experiments before starting them.",
		"Cross-anomaly trials need a second anomaly nearby; check the experiment requirements in the research console.",
		"Safe experiments earn more insight than reckless ones, and a high safety rating keeps the site running.",
		"Handle anomalies with appropriate protective gear. Cognitohazards can affect anyone who looks at them without shielding.",
		"If an experiment goes wrong, abort it early rather than letting it escalate.",
		"Research consoles accept biological sample vials collected with a sample kit for additional analysis."
	)

/datum/tip/engineering
	category = "Engineering"
	messages = list(
		"Check the power monitor before and after repairs to see which APCs are drawing power.",
		"Firelocks, doors and containment shutters can be controlled locally or from the zone's control consoles.",
		"Sparking wires start fires. Use insulated gloves and turn off the power before you work.",
		"Maintenance tunnels connect most of the site. A well-placed airlock or welded door can slow a breach.",
		"Keep the engine and atmospherics balanced; a power failure during a breach can disable containment systems.",
		"If air is leaking, find the breached wall or window and seal it with a shutter or hull patch before repressurizing."
	)

/datum/tip/security
	category = "Security"
	messages = list(
		"Use non-lethal tools first when dealing with unarmed personnel and Class-D riots.",
		"Lockdowns and blast doors can contain a breach long enough for MTF to arrive.",
		"Handcuffs and restraints can be applied to suspects by upgrading your grab and using help intent on them.",
		"Check the security cameras and crew monitor before moving into an unlit corridor.",
		"MTF squads have their own command verbs to set formations, objectives and engagement protocols.",
		"During a containment breach, secure the perimeter and wait for orders before entering the zone."
	)

/datum/tip/operations
	category = "Operations"
	messages = list(
		"Supply requests can be prepared and approved from a supply console or cargo terminal.",
		"Check the site manifest and supply contracts to see what the site needs this shift.",
		"Class-D personnel are valuable test subjects and workers, but they can also be a security risk. Handle them cautiously.",
		"You can attach labels and paperwork to crates to keep logistics organized.",
		"The supply shuttle can be called back if you forgot to request something before it left."
	)

/datum/tip/service
	category = "Service"
	messages = list(
		"Keep the crew fed and hydrated; hungry, thirsty personnel work slower and heal worse.",
		"Clean up messes and blood spills as Goonchem and cleaners can only do so much on their own.",
		"Use the kitchen machines to cook meals and the bar to mix drinks for roleplay and morale.",
		"You can use the beekeeping crate in hydroponics to set up an apiary, and a bee net to catch escaped swarms.",
		"Water and smoke will calm an angry bee swarm, while fire will make short work of it."
	)

/datum/tip/antagonist
	category = "Antagonist"
	messages = list(
		"Read your role's objectives carefully before making a move; you don't always need to kill.",
		"Antagonists can use the radio channels to mislead or coordinate, but lies only work if they're believable.",
		"You can hide contraband in lockers, maintenance, or the trash if security is searching the department.",
		"If you get caught, you can try to talk your way out, or wait for an opportunity to escape.",
		"Antagonists are expected to give the crew a good story, not just rack up kills."
	)

/datum/tip/anomalies
	category = "Anomalies"
	messages = list(
		"SCP containment units are rated for specific anomalies; never assume an unlocked cell means the SCP is safe.",
		"Use the recontainment controls and containment devices before resorting to brute force.",
		"SCPs have different behaviours and weaknesses. Read the codex entry and research notes before engaging.",
		"Some SCPs can phase through walls, possess people, or corrupt machinery. Keep their containment zone sealed.",
		"Containment stress rises during experiments and breaches; keeping the facility powered and staffed calms it.",
		"Report anomalous activity over the science or security channel so the right team can respond."
	)

/proc/populate_tip_list()
	GLOB.tips_by_category = list()
	for(var/tip_type in subtypesof(/datum/tip))
		var/datum/tip/tip_datum = new tip_type()
		GLOB.tips_by_category[tip_datum.category] = tip_datum

/proc/get_random_tip()
	if(!length(GLOB.tips_by_category))
		populate_tip_list()
	var/list/categories = GLOB.tips_by_category
	if(!length(categories))
		return null
	var/chosen_category = pick(categories)
	var/datum/tip/tip_datum = categories[chosen_category]
	if(!length(tip_datum.messages))
		return null
	return pick(tip_datum.messages)
