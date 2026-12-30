/datum/codex_entry/bodyscanner
	associated_paths = list(/obj/machinery/bodyscanner)
	entry_text = "The advanced scanner detects and reports internal injuries such as bone fractures, internal bleeding, and organ damage. \
	This is useful if you are about to perform surgery.<br>\
	Click your target with Grab intent, then click on the scanner to place them in it. Click the red terminal to operate. \
	Right-click the scanner and click 'Eject Occupant' to remove them. You can enter the scanner yourself in a similar way, using the 'Enter Body Scanner' verb."

/datum/codex_entry/cryocell
	associated_paths = list(/obj/machinery/atmospherics/unary/cryo_cell)
	entry_text = "The cryogenic chamber, or 'cryo', treats most damage types, most notably genetic damage. It also stabilizes patients \
	in critical condition by placing them in stasis, so they can be treated at a later time.<br>\
	In order for it to work, it must be loaded with chemicals, and the temperature of the solution must reach a certain point. \
	Additionally, it requires a supply of pure oxygen, provided by <span codexlink='gas canisters'>canisters</span> that are attached. \
	The most commonly used chemicals in the chambers are <span codexlink='cryoxadone (chemical)'>Cryoxadone</span> and <span codexlink='clonexadone (chemical)'>Clonexadone</span>. \
	Clonexadone is more effective in treating all damage, including Genetic damage, but is otherwise functionally identical.<br>\
	Activating the freezer nearby, and setting it to a temperature setting below 150, is recommended before operation! \
	Further, any clothing the patient is wearing that act as an insulator will reduce its effectiveness, and should be removed.<br>\
	Clicking the tube with a beaker full of chemicals in hand will place it in its storage to distribute when it is activated.<br>\
	Click your target with Grab intent, then click on the tube, with an empty hand, to place them in it. Click the tube again to open the menu. \
	Press the button on the menu to activate it. Once they have reached 100 health, right-click the cell and click 'Eject Occupant' to remove them. \
	Once finished, remember to turn it off to prevent wasting power and chemicals."

/datum/codex_entry/optable
	associated_paths = list(/obj/machinery/optable)
	entry_text = "Click your target with Grab intent, then click on the operating table with an empty hand, to place them on it.<br>\
	Click on the table after that to enable knockout function."

/datum/codex_entry/vitals_monitor
	associated_paths = list(/obj/machinery/vitals_monitor)
	entry_text = "Click and drag the vitals monitor onto your target to attach them. Doing the same action again will detatch them.<br>\
	Click and drag the vitals monitor onto an operating table to connect it to the table. \
	This will forward all patient info from the <span codexlink='Operating Table'>OR table</span> to the vitals monitor.<br>\
	The vitals monitor will continue reporting information as long as whatever it is attached to remains adjacent to it."

/datum/codex_entry/operating
	associated_paths = list(/obj/machinery/computer/operating)
	entry_text = "This console gives information on the status of the patient on the adjacent <span codexlink='Operating Table'>operating table</span>, \
	notably their consciousness."

/datum/codex_entry/sleeper
	associated_paths = list(/obj/machinery/sleeper)
	entry_text = "The sleeper allows you to clean the blood by means of dialysis, and to administer medication in a controlled environment.<br>\
	Click your target with Grab intent, then click on the sleeper to place them in it. Click the green console, with an empty hand, to open the menu. \
	Click 'Start Dialysis' to begin filtering unwanted chemicals from the occupant's blood. \
	The beaker contained will begin to fill with their contaminated blood, and will need to be emptied when full.<br>\
	There's similar function for ingested reagents, 'Stomach Pump'.<br>\
	You can also inject common medicines directly into their bloodstream.<br>\
	Right-click the cell and click 'Eject Occupant' to remove them.  You can enter the cell yourself by right clicking and selecting 'Enter Sleeper'. \
	Note that you cannot control the sleeper while inside of it."

/datum/codex_entry/cryobag
	associated_paths = list(/obj/item/bodybag/cryobag, /obj/structure/closet/body_bag/cryobag)
	entry_text = "This stasis bag will preserve the occupant, stopping most forms of harm from occuring, \
	such as from oxygen deprivation, irradiation, shock, and chemicals inside the occupant, at least until the bag is opened again.<br>\
	Stasis bags can only be used once, and are rather costly, so use them well. \
	They are ideal for situations where someone may die before being able to bring them back to safety, or if they are in a hostile enviroment, \
	such as in a vacuum or in a toxins leak, as the bag will protect the occupant from most outside enviromental hazards. \
	If you open a bag by mistake, closing the bag with no occupant will not use up the bag, and you can pick it back up.<br>\
	You can use a health analyzer to scan the occupant's vitals without opening the bag by clicking the occupied bag with the analyzer."

/datum/codex_entry/ambu_bag
	associated_paths = list(/obj/item/bag_valve_mask)
	entry_text = "Breathes for a patient who can't. Click them on help intent to start squeezing, and click again to stop. Their mouth has to be uncovered. You can't use it on yourself.<br>\
	While the heart is stopped it only helps together with CPR or an auto-compressor; it then slows brain damage more than either does alone. \
	Hold it in your other hand while starting CPR to do both yourself, which takes Basic <span codexlink='medicine (skill)'>Medicine</span> and two good arms.<br>\
	Attach a small gas tank for better air, or an anaesthetic mix to put someone under. Without a tank it uses room air. \
	Below Trained <span codexlink='medicine (skill)'>Medicine</span> the mask sometimes leaks and the squeeze is wasted. \
	Chemicals poured into it go in with each squeeze. Use it in hand to take the tank off or empty it.<br>"

/datum/codex_entry/iv_catheter
	associated_paths = list(/obj/item/iv_catheter)
	entry_text = "Aim at an arm and click the patient to put it in. After that, IV lines plug into it without a needle, and syringes aimed at that arm work five times faster and don't need any training.<br>\
	It takes Basic <span codexlink='medicine (skill)'>Medicine</span>, but anyone can try on somebody else's arm while a tourniquet is on it. \
	Putting one in your own arm always takes Basic <span codexlink='medicine (skill)'>Medicine</span> and twice as long, and only works on the arm opposite the hand you're using.<br>\
	Walking away from an IV, or taking it off without Basic <span codexlink='medicine (skill)'>Medicine</span>, rips it out. The newer it is, the worse it bleeds. \
	Tape or gauze keeps it in. Rolled down sleeves hide it.<br>"

/datum/codex_entry/tourniquet
	associated_paths = list(/obj/item/tourniquet)
	entry_text = "Aim at an arm or a leg to tighten it on. It cuts bleeding from that limb by four fifths, stops most cut arteries until surgery, and makes veins easier to find. \
	Without Basic <span codexlink='medicine (skill)'>Medicine</span> it goes on loose and only halves the bleeding. \
	On a leg it slows walking. The limb starts to hurt after ten minutes. Take it off with 'Remove Catheter or Tourniquet' in the Object tab.<br>"

/datum/codex_entry/autopump
	associated_paths = list(/obj/item/auto_cpr/)
	entry_text = "This automatic pump will help a patient whose heart is stopped, much like CPR, when put in the patient's suit slot.<br>\
	There are several things to keep in mind when using it. \
	First off, you need Basic <span codexlink='medicine (skill)'>Medicine</span> AND <span codexlink='anatomy (skill)'>Anatomy</span> skills to align it properly, otherwise it'll hurt the patient. \
	It will only provide some circulation, you need to fix blood volume and oxygen supply issues for it to be useful. \
	It performs worse than manual CPR by a skilled user and will NOT restart the heart. It's advantage is automatic nature.<br>"
