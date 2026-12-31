/datum/playingcard
	var/name = "playing card"
	var/card_icon = "card_back"
	var/back_icon = "card_back"
	var/desc = "A regular old playing card."

/datum/playingcard/proc/card_image(concealed, deck_icon)
	return image(deck_icon, concealed ? back_icon : card_icon)

/obj/item/deck
	w_class = ITEM_SIZE_SMALL
	icon = 'icons/obj/playing_cards.dmi'
	var/list/cards = list()

/obj/item/deck/holder
	name = "card box"
	desc = "A small leather case to show how classy you are compared to everyone else."
	icon_state = "card_holder"

/obj/item/deck/cards
	name = "deck of cards"
	desc = "A simple deck of playing cards."
	icon_state = "deck"

/obj/item/deck/cards/New()
	..()

	var/datum/playingcard/P
	for(var/suit in list("spades","clubs","diamonds","hearts"))

		var/colour
		if(suit == "spades" || suit == "clubs")
			colour = "black_"
		else
			colour = "red_"

		for(var/number in list("ace","two","three","four","five","six","seven","eight","nine","ten"))
			P = new()
			P.name = "[number] of [suit]"
			P.card_icon = "[colour]num"
			P.back_icon = "card_back"
			cards += P

		for(var/number in list("jack","queen","king"))
			P = new()
			P.name = "[number] of [suit]"
			P.card_icon = "[colour]col"
			P.back_icon = "card_back"
			cards += P


	for(var/i = 0,i<2,i++)
		P = new()
		P.name = "joker"
		P.card_icon = "joker"
		cards += P

/obj/item/deck/attackby(obj/O, mob/user)
	if(istype(O,/obj/item/hand))
		var/obj/item/hand/H = O
		for(var/datum/playingcard/P in H.cards)
			cards += P
		qdel(O)
		to_chat(user, "You place your cards on the bottom of \the [src].")
		return
	..()

/obj/item/deck/verb/draw_card()

	set category = "Object"
	set name = "Draw"
	set desc = "Draw a card from a deck."
	set src in view(1)

	if(usr.stat || !Adjacent(usr)) return

	if(!istype(usr,/mob/living/carbon))
		return

	var/mob/living/carbon/user = usr

	if(!cards.len)
		to_chat(usr, "There are no cards in the deck.")
		return

	var/obj/item/hand/H
	if(user.l_hand && istype(user.l_hand,/obj/item/hand))
		H = user.l_hand
	else if(user.r_hand && istype(user.r_hand,/obj/item/hand))
		H = user.r_hand
	else
		H = new(get_turf(src))
		user.put_in_hands(H)

	if(!H || !user) return

	var/datum/playingcard/P = cards[1]
	H.cards += P
	cards -= P
	H.update_icon()
	user.visible_message("\The [user] draws a card.", "You draw a card.")
	to_chat(user, "It's the [P].")

/obj/item/deck/verb/deal_card()

	set category = "Object"
	set name = "Deal"
	set desc = "Deal a card from a deck."
	set src in view(1)

	if(usr.stat || !Adjacent(usr)) return

	if(!cards.len)
		to_chat(usr, "There are no cards in the deck.")
		return

	var/list/players = list()
	for(var/mob/living/player in viewers(3))
		if(!player.stat)
			players += player
	//players -= usr

	var/mob/living/M = input("Who do you wish to deal a card?") as null|anything in players
	if(!usr || !src || !M) return

	deal_at(usr, M)

/obj/item/deck/proc/deal_at(mob/user, mob/target)
	var/obj/item/hand/H = new(get_step(user, user.dir))

	H.cards += cards[1]
	cards -= cards[1]
	H.concealed = 1
	H.update_icon()
	if(user==target)
		user.visible_message("\The [user] deals a card to \himself.", "You deal a card to yourself.")
	else
		user.visible_message(
			"\The [user] deals a card to \the [target].",
			"You deal a card to \the [target].",
			exclude_mobs = list(target)
		)
		target.show_message("\The [user] deals a card to you.", VISIBLE_MESSAGE)
	H.throw_at(get_step(target,target.dir),10,1,user)

/obj/item/hand/attackby(obj/O, mob/user)
	if(istype(O,/obj/item/hand))
		var/obj/item/hand/H = O
		for(var/datum/playingcard/P in cards)
			H.cards += P
		H.concealed = src.concealed
		qdel(src)
		H.update_icon()
		return
	..()

/obj/item/deck/attack_self(mob/user)

	cards = shuffle(cards)
	user.visible_message("\The [user] shuffles [src].", "You shuffle [src].")

/obj/item/deck/MouseDrop(atom/over)
	if(!usr || !over) return
	if(!Adjacent(usr) || !over.Adjacent(usr)) return // should stop you from dragging through windows

	if(!ishuman(over) || !(over in viewers(3))) return

	if(!cards.len)
		to_chat(usr, "There are no cards in the deck.")
		return

	deal_at(usr, over)

/obj/item/pack
	name = "card pack"
	desc = "For those with disposible income."

	icon_state = "card_pack"
	icon = 'icons/obj/playing_cards.dmi'
	w_class = ITEM_SIZE_TINY
	var/list/cards = list()

/obj/item/pack/Initialize()
	. = ..()
	SetupCards()

/obj/item/pack/proc/SetupCards()
	return

/obj/item/pack/attack_self(mob/user)
	user.visible_message("[user] rips open \the [src]!", "You rip open \the [src]!")
	var/obj/item/hand/H = new()

	H.cards += cards
	cards.Cut();
	qdel(src)

	H.update_icon()
	user.put_in_active_hand(H)

/obj/item/hand
	name = "hand of cards"
	desc = "Some playing cards."
	icon = 'icons/obj/playing_cards.dmi'
	icon_state = "empty"
	w_class = ITEM_SIZE_TINY

	var/concealed = 0
	var/list/datum/playingcard/cards = list()

/obj/item/hand/attack_self(mob/user)
	concealed = !concealed
	update_icon()
	user.visible_message("\The [user] [concealed ? "conceals" : "reveals"] their hand.", "You [concealed ? "conceal" : "reveal"] your hand.")

/obj/item/hand/attack_hand(mob/user)
	if(src.loc == user)
		// build the list of cards in the hand
		var/list/to_discard = list()
		for(var/datum/playingcard/P in cards)
			to_discard[P.name] = P
		var/discarding = null
		//don't prompt if only 1 card
		if(to_discard.len == 1)
			discarding = to_discard[1]
		else
			discarding = input(user, "Which card do you wish to take?") as null|anything in to_discard
		if(!discarding || !to_discard[discarding] || !CanPhysicallyInteract(user)) return

		var/datum/playingcard/card = to_discard[discarding]
		var/obj/item/hand/new_hand = new(src.loc)
		new_hand.cards += card
		cards -= card
		new_hand.concealed = 0
		new_hand.update_icon()
		src.update_icon()

		if(!cards.len)
			qdel(src)

		user.put_in_hands(new_hand)
	else
		. = ..()

/obj/item/hand/examine(mob/user)
	. = ..()
	if((!concealed || src.loc == user) && cards.len)
		to_chat(user, "It contains: ")
		for(var/datum/playingcard/P in cards)
			to_chat(user, "The [P.name].")

/obj/item/hand/on_update_icon(direction = 0)
	if(!cards.len)
		qdel(src)
		return
	else if(cards.len > 1)
		name = "hand of cards"
		desc = "Some playing cards."
	else if(concealed)
		name = "single playing card"
		desc = "An unknown playing card, concealed."
	else
		var/datum/playingcard/P = cards[1]
		name = "[P.name]"
		desc = "[P.desc]"

	cut_overlays()

	if(cards.len == 1)
		var/datum/playingcard/P = cards[1]
		var/image/I = P.card_image(concealed, src.icon)
		I.pixel_x += (-5+rand(10))
		I.pixel_y += (-5+rand(10))
		add_overlay(I)
		return

	var/offset = Floor(20/cards.len)

	var/matrix/M = matrix()
	if(direction)
		switch(direction)
			if(NORTH)
				M.Translate( 0,  0)
			if(SOUTH)
				M.Translate( 0,  4)
			if(WEST)
				M.Turn(90)
				M.Translate( 3,  0)
			if(EAST)
				M.Turn(90)
				M.Translate(-2,  0)
	var/i = 0
	for(var/datum/playingcard/P in cards)
		var/image/I = P.card_image(concealed, src.icon)
		//I.pixel_x = origin+(offset*i)
		switch(direction)
			if(SOUTH)
				I.pixel_x = 8-(offset*i)
			if(WEST)
				I.pixel_y = -6+(offset*i)
			if(EAST)
				I.pixel_y = 8-(offset*i)
			else
				I.pixel_x = -7+(offset*i)
		I.transform = M
		add_overlay(I)
		i++

/obj/item/hand/dropped(mob/user)
	..()
	if(locate(/obj/structure/table, loc))
		src.update_icon(user.dir)
	else
		update_icon()

/obj/item/hand/pickup(mob/user)
	src.update_icon()

/*** A special thing that steals a card from a deck, probably lost in maint somewhere. ***/
/obj/item/hand/missing_card
	name = "missing playing card"

/obj/item/hand/missing_card/Initialize()
	. = ..()
	var/list/deck_list = list()
	for(var/obj/item/deck/D in world)
		if(isturf(D.loc))		//Decks hiding in inventories are safe. Respect the sanctity of loadout items.
			deck_list += D

	if(deck_list.len)
		var/obj/item/deck/the_deck = pick(deck_list)
		var/datum/playingcard/the_card = length(the_deck.cards) ? pick(the_deck.cards) : null

		if(the_card)
			cards += the_card
			the_deck.cards -= the_card
			concealed = pick(0,1)	//Maybe up, maybe down.
	update_icon()	//Automatically qdels if no card can be found.


/datum/battle_monsters
	var/name = "ERROR"
	var/icon_state
	var/id
	var/description = ""
	var/special_effects = ""
	var/tip = "" //A tip for the card.
	var/elements = BATTLE_MONSTERS_ELEMENT_NONE
	var/attack_type = BATTLE_MONSTERS_ATTACKTYPE_NONE
	var/defense_type = BATTLE_MONSTERS_DEFENSETYPE_NONE
	var/rarity = 1 //Relative chance of choosing this attribute
	var/rarity_score = 0

	var/power_add = 0
	var/power_mul = 1

	var/attack_add = 0
	var/attack_mul = 1

	var/defense_add = 0
	var/defense_mul = 1

//General Rules for special effects:
//Fire: Teamwork.
//Energy: Can attack on the first turn or do things during the opponent's turn.
//Water: After attack.
//Ice: Benifits when defending.
//Earth: Elements against the opponent.
//Stone: Alchemy Gimmick

/datum/battle_monsters/element
	name = "neutral" //The name of the element
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL //Their general element.
	//Note, values are normalized at the end of generation.
	rarity = 1 //Relative rarity multiplier. Use for whether or not this card is picked for generation.
	description = "%THEYRE neutral." //Description to add.
	special_effects = "" //The special effects this element has, if any.
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_NONE //The attack flags of the monster. This is basically a general indicator of the weapon it uses.
	defense_type = BATTLE_MONSTERS_ATTACKTYPE_NONE //The defense flags of the monster. This is basically a general indicator of what the monster is made out of. Not to be confused with their element.
	rarity_score = 0 //Rarity score to add to this card.
	//1 or lower means common, 2 means uncommon, 3 means rare, 4 or higher means legendary.
	//Uncommon or higher rarities should be used sparringly, and only to cards that are super noteable.

/datum/battle_monsters/element/fire
	name = "Firebrand"
	id = "fire"
	icon_state = "fire"
	elements = BATTLE_MONSTERS_ELEMENT_FIRE
	attack_add = 0.25
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	description = "Great balls of %ELEMENT_AND circles around them and their %WEAPON_AND. Firebrands are vikings who hail from the North, who grew a dedication to mastering fire after countless harsh winters."
	rarity = BATTLE_MONSTERS_RARITY_COMMON

/datum/battle_monsters/element/fire/lava
	name = "Fireborn"
	id = "lava"
	icon_state = "fireborn"
	description = "They're covered head to toe in a firey blaze. These types of %SPECIESs are born from magic %ELEMENT_AND of dark wizards and witches. They make excellent spellcasters."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SPELLCASTER
	special_effects = "Element Spell Immune: %NAME is immune to all %ELEMENT_OR based spell and trap cards if another revealed fire element monster is on the same side of the field."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/fire/molten
	name = "Molten"
	id = "molten"
	icon_state = "magma"
	description = "Liquid %ELEMENT_AND drips from their eyes and %WEAPON_AND. It is clear that %NAME came from the depths of below the earth."
	special_effects = "Element Monster Immune: %NAME is immune to all %ELEMENT_OR based monster attacks if another revealed fire element monster is on the same side of the field."
	tip = "%NAME can still be attacked, however the attacker's special effects will be nullified and the attack will be considered a draw if %NAME lost battle calculation."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	defense_add = 0.25
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/fire/candle
	name = "Candle Wax"
	id = "wax"
	icon_state = "candle"
	elements = BATTLE_MONSTERS_ELEMENT_FIRE | BATTLE_MONSTERS_ELEMENT_DARK
	description = "They are covered entirely with dark burning wax, a telltale sign of the unholy Candle Wax Cult."
	special_effects = "Waxing Power: %NAME passively gains <b>100</b> attack points for every other revealed %ELEMENT_OR type monster on your side of the field."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	defense_add = 0.25
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/fire/burned
	name = "Burned"
	id = "burned"
	icon_state = "burned"
	elements = BATTLE_MONSTERS_ELEMENT_FIRE | BATTLE_MONSTERS_ELEMENT_DARK
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SPELLCASTER
	description = "Visible scorch marks and bandages appear all over their body from centuries of using %ELEMENT_AND. This %SPECIES is clearly a veteran of using the magical arts."
	special_effects = "Battle Reminder: If a %ELEMENT_OR type monster is sent to a graveyard, the card's owner can choose to reveal and send one fire element monster from the owner's hand to the graveyard in it's place."
	tip = "The chosen monster card sent in the other person's place will have it's special effects triggered as if it was revealed on the field."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/fire/scorching_blade
	name = "Scorching Blade"
	id = "scorching_blade"
	icon_state = "scorching_blade"
	elements = BATTLE_MONSTERS_ELEMENT_FIRE | BATTLE_MONSTERS_ELEMENT_STONE
	description = "A giant, %ELEMENT_AND katana adorns their hip. The blade itself looks extremely unstable and pulsates with strange magic every now and then. Warriors of the east looking to improve their mastery of fire usually look to perform the Scorching Blade ritual."
	special_effects = "Revenge: If %NAME is sent to a graveyard, the card's owner can choose to send one non-%ELEMENT_OR based monster on the field to the graveyard as well."
	tip = "If you know what you're doing, you can also send one of your own monsters to the graveyard with it."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/fire/burning_sun_god
	name = "Burning Sun God"
	id = "burning_sun_god"
	icon_state = "burning_sun_god"
	description = "Upon closer examination, various %ELEMENT_AND symbols are etched across their body. A slightly visible shadow of The Burning Sun God Ra'Kan is cast behind them. It's clear that the god is using them as a vessel for it's bidding."
	special_effects = "Godly Protection: %ELEMENT_OR monsters cannot attack or be attacked by %NAME."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GOD
	tip = "%NAME can still be affected by traps or spells."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 5
	rarity = BATTLE_MONSTERS_RARITY_LEGENDARY
	rarity_score = 3

/datum/battle_monsters/element/energy
	name = "Energy"
	id = "energy"
	icon_state = "energy"
	elements = BATTLE_MONSTERS_ELEMENT_ENERGY
	attack_add = 0.25
	description = "Magical lighting flickers in the background, each strike hitting their %WEAPON_AND with %ELEMENT_AND."
	rarity = BATTLE_MONSTERS_RARITY_COMMON

/datum/battle_monsters/element/energy/thunder
	name = "Thunderchild"
	id = "thunder"
	icon_state = "thunder"
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	attack_add = 1000
	description = "A symbol on their forehead indicates that they are a %SPECIES thunderchild. Children born of Bleus tend to show a god-like control over energy elements, such as lightning."
	special_effects = "Charge: %NAME can attack as soon as it's revealed, regardless of other penalties. If Charge is used, %NAME is sent to the graveyard."
	tip = "Remember that 'played' is not the same as 'revealed', a card is considered 'played' when it's put into the field from the owner's hand."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GOD
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/energy/powered
	name = "Cybernetic"
	id = "powered"
	icon_state = "powered"
	description = "Upon closer examination, it seems that they have advanced cybernetics. It is unknown where these cybernetics came from, or when, for that matter."
	special_effects = "Null Field: When %NAME is visible, all the opponent's special effects are nullified during the opponent's turn."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	rarity = BATTLE_MONSTERS_RARITY_RARE
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_MACHINE
	rarity_score = 1

/datum/battle_monsters/element/energy/dragonslayer
	name = "Dragonslayer"
	id = "dragonslayer"
	icon_state = "dragonslayer"
	description = "They're wearing a dragonscale cape, and dragon skull shoulderpads. Dragonslayers can commonly be seen in the mountains hunting dragons for their prized bones and scales."
	special_effects = "Dragonslayer: When %NAME is summoned, the card's owner can choose to send a dragon to the graveyard as long as the dragon's attack points does not exceed %NAME's attack points."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/energy/dragoncult
	name = "Dragoncult"
	id = "dragoncult"
	icon_state = "dragoncult"
	description = "They're painted with various symbols belonging to the secretive Dragoncult, an ancient organization that serves the dragons."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	special_effects = "Dragon Protection: As long as %NAME is visible, all allied Dragons are immune to spells."
	elements = BATTLE_MONSTERS_ELEMENT_ENERGY | BATTLE_MONSTERS_ELEMENT_FIRE
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/energy/dragongod
	name = "Dragon God"
	id = "dragon_god"
	icon_state = "dragon_god"
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GOD | BATTLE_MONSTERS_DEFENSETYPE_GIANT_DRAGON
	elements = BATTLE_MONSTERS_ELEMENT_ENERGY
	description = "Their %ELEMENT_AND wings are absolutely massive, and their massive snout exhales deadly %ELEMENT_AND. This being is a common god among dragons, and it is theorized that one of the many breeds of dragons came from %NAME."
	special_effects = "Godly Protection: %ELEMENT_OR monsters cannot attack or be attacked by %NAME.<br>Wingspan: When %NAME is summoned, all non-flying monsters on the field are sent to the graveyard."
	tip = "%NAME can still be affected by traps or spells.<br>%NAME can also send friendly units to the graveyard."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 5
	rarity = BATTLE_MONSTERS_RARITY_LEGENDARY
	rarity_score = 3

/datum/battle_monsters/element/water
	name = "Water"
	id = "water"
	icon_state = "water"
	description = "Their %WEAPON_AND is coated with magical shifting water."
	elements = BATTLE_MONSTERS_ELEMENT_WATER
	rarity = BATTLE_MONSTERS_RARITY_COMMON

/datum/battle_monsters/element/water/morphing
	name = "Morphling"
	id = "morphling"
	icon_state = "water2"
	description = "Upon closer examination, it appears that they can morph into various shapes using the magic of %ELEMENT_AND. Morphlings can common be seen near rivers, lakes, or streams harrassing travelers who dare to take a drink from the protected waters."
	special_effects = "Morph: %NAME is automatically switched to defense mode if they attack, and automatically switched to attack mode if they succesfully defend from an attack. %NAME cannot be switched to attack mode or defense mode manually."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/water/raincloud
	name = "Rain"
	id = "rain"
	icon_state = "raincloud"
	description = "Depressing rainclouds hover above them. Such rainclouds are usually caused by a curse given by witches for the penalty of being too sad."
	special_effects = "Dark Rainclouds: %NAME is immune to all non %ELEMENT_OR based trap and spell cards as long as %NAME attacked on the owner's previous turn."
	power_mul = 0.75
	attack_add = 0.5
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/water/trench_pirate
	name = "Trench"
	id = "trench_pirate"
	description = "They're covered entirely with seaweed and barnacles, with an eyepatch and a bandana complimenting their monsterous shape. Rumor has it that Trench beings were shipwrecked sailors whose bodies sunk into marine trenches into the hells below."
	special_effects = "Changing Tides: %NAME cannot be attack or be attacked by non %ELEMENT_OR based monster cards as long as %NAME attacked on the owner's previous turn."
	elements = BATTLE_MONSTERS_ELEMENT_WATER | BATTLE_MONSTERS_ELEMENT_DARK
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/water/typhoon_god
	name = "Typhoon Lord"
	id = "typhoon_lord"
	description = "Their lower body resembles much of a fish, with massive tidal waves surging from under them. %NAME commonly sends typoons to villages near the waters that threaten the local sealife in the area."
	special_effects = "Tidal Wave: When %NAME is summoned, all non water element monsters, traps, and spells on the field are sent to the graveyard."
	elements = BATTLE_MONSTERS_ELEMENT_WATER
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 4
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 2

/datum/battle_monsters/element/ice
	name = "Ice"
	id = "ice"
	icon_state = "ice"
	description = "They seem well equipped to deal with the harsh, icy weather on the Plains of Narbask."
	elements = BATTLE_MONSTERS_ELEMENT_ICE
	defense_add = 1
	rarity = BATTLE_MONSTERS_RARITY_COMMON

/datum/battle_monsters/element/ice/defender
	name = "Igloo Defender"
	id = "igloo"
	icon_state = "igloo"
	description = "They stand silently outside an igloo in a freezing blizzard with a sturdy grip on their %WEAPON_AND. They seem unbothered by the cold."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SHIELD
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	special_effects = "Master Defender: As long as %NAME is visible, its owner cannot be attacked by monsters. "
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/ice/yeti
	name = "Yeti"
	id = "yeti"
	icon_state = "white"
	description = "They're covered head to toe in white, absorbant magical fur. Their %WEAPON_AND is ferocious, especially for a %SPECIES."
	special_effects = "Spell Absorbtion: As long as %NAME is visible, it's owner cannot be affected by traps or spells."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_CREATURE
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/ice/frostlord
	name = "Frostlord"
	id = "frostlord"
	icon_state = "ice"
	description = "They're wearing a large crown made entirely out of ice and diamonds, and a royal cape made out magical yeti fur. Frostlords gain their title by defeating a yeti in combat by wrestling it to death."
	special_effects = "Royal Decree: As long as there are 2 other frost element monsters on the same side of the field, %NAME cannot be sent to the graveyard.<br>Spell Immunity: %NAME cannot be affected by traps or spells."
	elements = BATTLE_MONSTERS_ELEMENT_ICE
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	rarity = BATTLE_MONSTERS_RARITY_RARE

/datum/battle_monsters/element/ice/frost_guardian
	name = "Frost Guardian"
	id = "frostguardian"
	icon_state = "ice"
	description = "They're wearing incredibly bulky armor, made entirely out of ice. Their still posture compliments the age-long growing of the icicles forming on their %WEAPON_AND."
	special_effects = "Best Defense: As long as %NAME is on the field, its owner cannot lose life points from monster battles."
	attack_mul = 0
	elements = BATTLE_MONSTERS_ELEMENT_ICE
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 3
	rarity = BATTLE_MONSTERS_RARITY_RARE

/datum/battle_monsters/element/ice/blizzard_god
	name = "Blizzard God"
	id = "blizzard_god"
	icon_state = "frost_god"
	description = "Their general %SPECIES-like figure is clouded in a massive %ELEMENT_AND storm. All that come close to seeing it's true form usually perish from frostbite."
	special_effects = "Godly Protection: As long as a frost element monster other than %NAME is on the field, %NAME cannot be attacked by monsters or spells."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GOD
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 5
	rarity = BATTLE_MONSTERS_RARITY_LEGENDARY
	rarity_score = 3

/datum/battle_monsters/element/earth
	name = "Earth"
	id = "earth"
	icon_state = "earth"
	description = "Earthen roots shift around them with small flowers budding from it's branches, signifying a oneness with nature."
	elements = BATTLE_MONSTERS_ELEMENT_EARTH
	rarity = BATTLE_MONSTERS_RARITY_COMMON

/datum/battle_monsters/element/earth/treant
	name = "Treant"
	id = "treant"
	icon_state = "treant"
	description = "They seem to be made out of living mystical wood."
	special_effects = "Exploit Water: If there is a water monster on the opposing side of the field, %NAME gains <b>500</b> defense points."
	defense_mul = 1.25
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/earth/bonfire
	name = "Bonfire"
	id = "bonfire"
	icon_state = "bonfire"
	elements = BATTLE_MONSTERS_ELEMENT_EARTH | BATTLE_MONSTERS_ELEMENT_FIRE
	description = "They seem to be made out of burning driftwood."
	special_effects = "Exploit Fire: If there is a fire monster on the opposing side of the field, %NAME gains <b>500</b> attack points."
	defense_mul = 1.25
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON

/datum/battle_monsters/element/earth/fairy
	name = "Fairy"
	id = "fairy"
	icon_state = "fairy"
	elements = BATTLE_MONSTERS_ELEMENT_EARTH | BATTLE_MONSTERS_ELEMENT_LIGHT
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_FLYING
	description = "They are quite tiny, and have little pixie wings growing out of their back and extra long claws."
	special_effects = "Exploit Dark: If there is a dark monster on the opposing side of the field, all %ELEMENT_AND monsters gain <b>500</b> defense points for as long as %NAME is visible."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	power_mul = 0.5
	defense_mul = 0.5
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/earth/forest_god
	name = "Forest God"
	id = "frost_god"
	icon_state = "earth_god"
	elements = BATTLE_MONSTERS_ELEMENT_EARTH | BATTLE_MONSTERS_ELEMENT_WATER | BATTLE_MONSTERS_ELEMENT_STONE
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GOD | BATTLE_MONSTERS_DEFENSETYPE_COLOSSUS
	description = "They have roots for feet and massive tree trunks for arms. Their overall size rivals those of the greatest manmade structures on earth, and as such, their %WEAPON_AND must match their size."
	special_effects = "Revenge of the Earth: When a %ELEMENT_OR element is sent to the graveyard, the card responsible will also be sent to the graveyard."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 5
	defense_mul = 2
	rarity = BATTLE_MONSTERS_RARITY_LEGENDARY
	rarity_score = 3

/datum/battle_monsters/element/stone
	name = "Stone"
	id = "stone"
	icon_state = "stone"
	description = "They're made out of rock."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	elements = BATTLE_MONSTERS_ELEMENT_STONE
	rarity = BATTLE_MONSTERS_RARITY_COMMON

/datum/battle_monsters/element/stone/uranium
	name = "Uranium"
	id = "uranium"
	icon_state = "uranium"
	description = "They're made out of pure uranium."
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2
	special_effects = "EMP: If an Iron prefixed monster exists on the field when this card is played, send this card and all energy element monsters on the field to the graveyard."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/element/stone/iron
	name = "Iron"
	id = "iron"
	icon_state = "iron"
	description = "They're made out of dense iron. A perfect protector of mankind."
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	defense_mul = 1.5
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/stone/steel
	name = "Steel"
	id = "steel"
	icon_state = "steel"
	description = "They're made out of sturdy steel."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 3

/datum/battle_monsters/element/stone/aluminium
	name = "Aluminium"
	id = "aluminium"
	icon_state = "alum"
	description = "They're made out of incredibly lightweight metal."
	defense_mul = 0.25
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/stone/potassium
	name = "Potassium"
	id = "potassium"
	icon_state = "potas"
	description = "They're made entirely out of bananas, for some reason. Even their %WEAPON_AND is a banana. Everything is bananas."
	special_effects = "Explosion: If a visble water element monster exists on the field when this card is revealed, send this card and all monsters with under <1000> defense points on the field to the graveyard.<br>Flash: If a visible Potassium prefixed monster is on the field when this card is revealed, the opponent's turn is skipped and %NAME is sent to the graveyard."
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 2

/datum/battle_monsters/element/dark
	name = "Dark"
	id = "dark"
	icon_state = "dark"
	description = "A strange evil, shadowy aura embraces them and all those around it."
	elements = BATTLE_MONSTERS_ELEMENT_DARK
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	attack_mul = 1.25
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 1

/datum/battle_monsters/element/dark/vampire
	name = "Vampire"
	id = "vampire"
	icon_state = "vampire"
	description = "They're incredibly pale and have two large snake-like fangs."
	special_effects = "Leech: If %NAME attacks the opponent, the owner of the card gains 1 lifepoint as long as the owner's lifepoints are less than 5."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/dark/cultist
	name = "Cultist"
	id = "cultist"
	icon_state = "cultist"
	description = "They're wearing dark, mysterious robes."
	special_effects = "Summoning: If 6 monsters with a cultist prefix exist on your side of the field at once when %NAME is played or revealed, you win the game."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/dark/demon
	name = "Demon"
	id = "demon"
	icon_state = "demon"
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_FLYING | BATTLE_MONSTERS_DEFENSETYPE_REPTILE | BATTLE_MONSTERS_DEFENSETYPE_DEMON
	description = "They have the head of a goat and hooved feet, with a menacing reptilian tail growing above their behind and dark wings for flight."
	special_effects = "Sacrifice: %NAME can sacrifice a non-light element type monster on the same side of the field to attack again."
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 2
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/dark/devil //SPRITE NEEDED
	name = "Devil"
	id = "devil"
	icon_state = "demon"
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_FLYING | BATTLE_MONSTERS_DEFENSETYPE_REPTILE | BATTLE_MONSTERS_DEFENSETYPE_DEMON | BATTLE_MONSTERS_DEFENSETYPE_GIANT
	description = "Two boned horns sprout out of their forehead, and two dark demon wings sprout from their back."
	special_effects = "Bargain: When %NAME is played, the card's owner can choose to sacrifice 2 of their lifepoints to remove 1 lifepoint from their opponent."
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 2
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/dark/unholy //SPRITE NEEDED
	name = "Unholy"
	id = "unholy"
	description = "A dark, unholy aura shrouds their true shape and figure."
	special_effects = "Unholy Barrier: As long as %NAME is in play, all monsters and players are immune to light element spells, traps, and special effects."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/light
	name = "Light"
	id = "light"
	icon_state = "light"
	description = "A holy aura shapes around their beauty."
	elements = BATTLE_MONSTERS_ELEMENT_LIGHT
	defense_mul = 1.25
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/light/angel //SPRITE NEEDED
	name = "Guardian Angel"
	id = "angel"
	description = "A halo floats above them, and feathery white wings sprout from their back."
	special_effects = "Sacrifice: If a friendly monster loses a battle, %NAME can be sent to the graveyard instead."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_FLYING
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/light/undying //SPRITE NEEDED
	name = "Undying"
	id = "undying"
	description = "Various scars are scattered across their body. Each scar seems to glow distinctly with holy energy."
	special_effects = "Reborn: If %NAME is defeated in battle, go to the original owner's hand instead of the graveyard."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/element/light/holy //SPRITE NEEDED
	name = "Holy"
	id = "holy"
	description = "Their body seems to have an angelic glow."
	special_effects = "Holy Barrier: As long as %NAME is in play, all monsters and players are immune to dark element spells, traps, and special effects."
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1
	power_add = BATTLE_MONSTERS_POWER_UPGRADE * 2

/datum/battle_monsters/monster
	name = "monster" //The base name of the card. In the end it will look something like "dark monster, the great"
	power_add = 500 //Their base power. Power is basically how strong the card in respect to it's defense and attack points.
	defense_mul = 1 //Their defense point multiplier, or BDM
	attack_mul = 1 //Their attack point multiplier, or BAM.
	//Note: Values are normalized based on the highest multiplier. A BDM of 2 and a BAM of 1 is equal to a BDM of 1 and a BAM of 0.5.
	//BDM of 0.75 and a BDA of 0.25 with a monster of 1000 BP means the monster will have 750 defense points and 250 attack points.
	rarity = 1 //Relative rarity multiplier. Use for whether or not this card is picked for generation.
	//For reference, 1 is common, 0.5 is uncommon, 0.25 is rare, and anything below it is ultra rare.
	description = "a fat beast" //The description of this monster. It should make sense when put before "The card depicts"
	special_effects = "" //The special effects a monster has, if any.
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_NONE //The attack flags of the monster. This is basically a general indicator of the weapon it uses.
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_NONE //The defense flags of the monster. This is basically a general indicator of what the monster is made out of. Not to be confused with their element.
	rarity_score = 0 //Rarity score to add to this card.
	//1 or lower means common, 2 means uncommon, 3 means rare, 4 or higher means legendary.
	//Uncommon or higher rarities should be used sparringly, and only to cards that are super noteable.

/datum/battle_monsters/monster/human
	name = "Human"
	id = "human_male"
	icon_state = "human"
	power_add = BATTLE_MONSTERS_POWER_PETTY
	defense_add = 1
	attack_add = 1
	description = "a typical male %SPECIES inhabitant of Great Kingdom of Garoosh. While not a trained fighter, all %SPECIESs are quick thinkers and know how to fight when it matters with their %WEAPON_AND."
	special_effects = ""
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_HUMAN
	rarity = BATTLE_MONSTERS_RARITY_COMMON
	rarity_score = -1

/datum/battle_monsters/monster/human/female
	name = "Human"
	id = "human_female"
	icon_state = "human"
	power_add = BATTLE_MONSTERS_POWER_PETTY
	defense_add = 1
	attack_add = 0.75
	description = "a typical female %SPECIES inhabitant of Great Kingdom of Garoosh. While not a trained fighter, all %SPECIESs are quick thinkers and know how to fight when it matters with their %WEAPON_AND."
	special_effects = ""
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_HUMAN
	rarity = BATTLE_MONSTERS_RARITY_COMMON
	rarity_score = -1
/datum/battle_monsters/monster/human/mage
	name = "Apprentice Mage"
	id = "mage"
	icon_state = "staff"
	power_add = BATTLE_MONSTERS_POWER_LESSER
	defense_add = 1
	attack_add = 3
	description = "a young and eager-looking male %SPECIES mage from the mysterious and secluded Gautem Islands. They appear to be reading from a book, while their %WEAPON_AND hovers around them."
	special_effects = "Tutor: %NAME temporarily gains <b>250</b> bonus attack points if a visible spellcaster with more attack points than %NAME is on your side of the field."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SPELLCASTER
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 0

/datum/battle_monsters/monster/human/sage
	name = "Wise Sage"
	id = "sage"
	icon_state = "staff"
	power_add = BATTLE_MONSTERS_POWER_LESSER
	defense_add = 1
	attack_add = 2
	description = "an mysterious looking male %SPECIES, dressed in %ELEMENT_AND robes. A %WEAPON_AND seems to be holstered on their back, with a magic crystal ball hovering above their hands."
	special_effects = "Elemental Defense: %NAME temporarily gains <b>500</b> bonus defense points when defending against another %ELEMENT_OR type monster."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SPELLCASTER
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 0

/datum/battle_monsters/monster/human/wizard
	name = "Wizard"
	id = "wizard"
	icon_state = "staff"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 1
	attack_add = 2
	description = "an elderly, long-bearded male %SPECIES, dressed in typical wizard garb. They hold a %WEAPON_AND proudly, and their beard humorously tangles around it."
	special_effects = "Elemental Spell Immune: %NAME is immune to %ELEMENT_AND based spell cards."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SPELLCASTER
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/monster/human/warrior
	name = "Barbarian"
	id = "warrior"
	icon_state = "human"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 2
	attack_add = 1
	description = "a buff male %SPECIES barbarian wearing a simple fur loincloth and a chest full of hair. They seem to be in possession of a %WEAPON_AND."
	special_effects = "%SPECIES_C Kinship: %NAME gains <b>300</b> attack points if there is another visible %SPECIES on the same side of the field."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 0

/datum/battle_monsters/monster/human/amazon_warrior
	name = "Amazon Warrior"
	id = "amazon_warrior"
	icon_state = "human"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 2
	attack_add = 1
	description = "a male %SPECIES %NAME dressed in leopard skin. They proudly wield a giant %WEAPON_AND."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLUB
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 0

/datum/battle_monsters/monster/human/amazon_prime
	name = "Amazon Prime"
	id = "amazon_prime"
	icon_state = "human"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 2
	attack_add = 1
	description = "a female %SPECIES %NAME dressed in leopard skin. They're one of the many queen guards of the Amazonian Kingdom."
	special_effects = "Free Shipping: A trap or spell card can be played from the card owner's hand during their opponent's turn, as long as %NAME is visible."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLUB
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/monster/human/knight
	name = "Knight"
	id = "knight"
	icon_state = "human_knight"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 4
	attack_add = 1
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	description = "a proud male %SPECIES %NAME dorned in heavy %ELEMENT_AND armor and wielding a decorative %WEAPON_AND. They're sworn to protect the Great Kingdom of Garoosh from Barbarians."
	special_effects = "%SPECIES_C Protection: As long as %NAME is visible, all other %SPECIES monsters are attack immune."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	rarity_score = 0

/datum/battle_monsters/monster/human/king
	name = "King"
	id = "king"
	icon_state = "king"
	power_add = BATTLE_MONSTERS_POWER_GREATER
	defense_add = 1
	attack_add = 10
	description = "a fat %SPECIES King sitting atop a %ELEMENT_AND throne, with a %WEAPON_AND spread out across a gold chessboard. Their equally golden crown is quite large for their small head."
	special_effects = "Selfish Protection: %NAME cannot be attacked if other monsters exist on the same side of the field."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_ARMY
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 1

/datum/battle_monsters/monster/human/queen
	name = "Queen"
	id = "queen"
	icon_state = "king"
	power_add = BATTLE_MONSTERS_POWER_GREATER
	defense_add = 1
	attack_add = 5
	description = "a %SPECIES female adorned in a %ELEMENT_AND robe. An equally tight-fitting crown sits atop her head."
	special_effects = "Pacifying Aurora: %NAME cannot be attacked by %SPECIES monsters."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_ARMY
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 1

/datum/battle_monsters/monster/dragon
	name = "Dragon"
	id = "dragon"
	icon_state = "dragon"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 2
	attack_add = 1
	description = "an adult male %SPECIES wielding %WEAPON_AND in each hand. %NAME such as these commonly inhabit the snowy mountains of the North."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_FERALDRAGON
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/monster/dragon_giant
	name = "Giant Dragon"
	id = "dragon_giant"
	icon_state = "dragon"
	power_add = BATTLE_MONSTERS_POWER_GREATER
	defense_add = 4
	attack_add = 1
	description = "an incredibly rare female %SPECIES of the %ELEMENT_AND vairety. Female %NAME are exceptionally rare among %SPECIESs, as they usually only show themselves every 1000 years."
	special_effects = "Sweeping Strike: %NAME can attack up to two targets per turn as long as the combined defense points of both targets does not exceed <b>1000</b>."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GIANT_DRAGON
	rarity = BATTLE_MONSTERS_RARITY_MYTHICAL
	rarity_score = 2

/datum/battle_monsters/monster/dragon/hybrid
	name = "Dragoness"
	id = "dragon_hybrid"
	icon_state = "dragon"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 2
	attack_add = 1
	description = "a feminine shaped %SPECIES. %NAME usually stalks careless human climbers for a quick and easy meal using their deadly %WEAPON_AND."
	special_effects = "Pacifying Aurora: %NAME cannot be attacked by %SPECIES monsters."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_DRAGONHYBRID
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/monster/dragon/drake
	name = "Drake"
	id = "drake"
	icon_state = "dragon"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 4
	attack_mul = 0.25
	elements = BATTLE_MONSTERS_ELEMENT_FIRE
	description = "a skinny dark-scaled male %SPECIES bard warrior that prefers to rhyme than to attack with their %WEAPON_AND."
	special_effects = "Hotline Bling: All %ELEMENT_OR element monsters receive an additional <b>200</b> attack points."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_DRAGONHYBRID
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/monster/giant
	name = "Giant"
	id = "giant"
	icon_state = "giant"
	power_add = BATTLE_MONSTERS_POWER_COMMON
	defense_add = 1
	attack_add = 1
	description = "a hulking, unintellgent bipedal %SPECIES that can commonly be seen roaming the hillside searching for horses to herd and eat. It is theorized that %NAME are failed biological experiments of wizards from an older age."
	special_effects = "Crush: %NAME can send 1 creature type to the graveyard when summoned."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_GIANT
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLUB
	rarity = BATTLE_MONSTERS_RARITY_RARE
	rarity_score = 1

/datum/battle_monsters/monster/lizard
	name = "Lizardman"
	id = "lizardman"
	icon_state = "lizard"
	power_add = BATTLE_MONSTERS_POWER_PETTY
	defense_add = 1
	attack_add = 1.5
	description = "a well-built muscled bipedal male %SPECIES citizen of the marshes of Ka'best. %NAME enjoy hunting for sport, and do so proudly with their %WEAPON_AND."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_LIZARDMAN
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS | BATTLE_MONSTERS_ATTACKTYPE_CLUB
	rarity = BATTLE_MONSTERS_RARITY_COMMON
	rarity_score = 0

/datum/battle_monsters/monster/lizard/female
	name = "Lizardwoman"
	id = "lizardwoman"
	attack_add = 1.75
	description = "a well-built muscled bipedal female %SPECIES citizen of the marshes of Ka'best. %NAME enjoy hunting for sport, and do so proudly with their %WEAPON_AND."

/datum/battle_monsters/monster/catbeast
	name = "Catbeast"
	id = "catman"
	icon_state = "cat"
	power_add = BATTLE_MONSTERS_POWER_PETTY
	defense_add = 1
	attack_add = 1.5
	description = "a furred bipedal male %SPECIES citizen of the plains of Old Jargo. %NAME ocassionally hunt small creatures with their %WEAPON_AND."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_CATMAN
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS | BATTLE_MONSTERS_ATTACKTYPE_TEETH
	rarity = BATTLE_MONSTERS_RARITY_COMMON
	rarity_score = 0

/datum/battle_monsters/monster/catbeast/female
	name = "Catbeastess"
	id = "catwoman"
	description = "a furred bipedal female %SPECIES citizen of the plains of Old Jargo. %NAME ocassionally hunt small creatures with their %WEAPON_AND."

/datum/battle_monsters/monster/antman
	name = "Ant Patron"
	id = "antman"
	icon_state = "ant"
	power_add = BATTLE_MONSTERS_POWER_LESSER
	defense_add = 1
	attack_add = 1.50
	description = "a quadruped chitin male %SPECIES citizen of the hills of Kalakest. Despite being a peaceful race, %NAME can be seen wielding %WEAPON_AND to defend their nests from foolish raiders looking to steal from their valuable eggs."
	defense_type = BATTLE_MONSTERS_DEFENSETYPE_ANTMAN
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS | BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN
	rarity = BATTLE_MONSTERS_RARITY_COMMON
	rarity_score = 0

/datum/battle_monsters/monster/antman/female
	name = "Ant Matron"
	id = "antwoman"
	icon_state = "ant"
	power_add = BATTLE_MONSTERS_POWER_LESSER
	defense_add = 1.50
	attack_add = 1
	description = "a quadruped chitin female %SPECIES citizen of the hills of Kalakest. Despite being a peaceful race, %NAME can be seen wielding %WEAPON_AND to defend their nests from foolish raiders looking to steal from their valuable eggs. The females make excellent defenders because of this."
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_CLAWS | BATTLE_MONSTERS_ATTACKTYPE_SWORDSMAN | BATTLE_MONSTERS_ATTACKTYPE_SHIELD
	rarity = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_score = 1

/datum/battle_monsters/spell
	name = "oh no" //The name of the spell
	id = "spell_error"
	icon_state = "magic"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL //Their general element.
	rarity = 0 //Relative rarity multiplier. Use for whether or not this card is picked for generation.
	description = "%THEYRE neutral." //Description to add.
	special_effects = "" //The special effects this element has, if any.
	rarity_score = 0 //Rarity score to add to this card.

/datum/battle_monsters/spell/destroy_trap
	name = "Creature's Revenge"
	id = "destroy_trap"
	icon_state = "pit"
	elements = BATTLE_MONSTERS_ELEMENT_EARTH
	rarity = 1
	description = "a wolf grinning slying as a hunter falls head first into a pit of spikes. Gruesome."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: The chosen trap card is sent to the graveyard."
	tip = "Can be used on facedown cards with an unknown card type. However, if you get the card type wrong, then the spell is wasted."
	rarity_score = 1

/datum/battle_monsters/spell/destroy_spell
	name = "Fireball Accident"
	id = "destroy_spell"
	icon_state = "wood_fire"
	elements = BATTLE_MONSTERS_ELEMENT_FIRE
	rarity = 1
	description = "an apprentice casting a fireball, and accidentally hitting a bunch of important spell tomes, as the dismay of the nearby wizard."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: The chosen spell card is sent to the graveyard."
	tip = "Can be used on facedown cards with an unknown card type. However, if you get the card type wrong, then the spell is wasted."
	rarity_score = 1

/datum/battle_monsters/spell/destroy_monster
	name = "Smite"
	id = "destroy_monster"
	icon_state = "from_above"
	elements = BATTLE_MONSTERS_ELEMENT_LIGHT | BATTLE_MONSTERS_ELEMENT_DARK
	rarity = 1
	description = "an incredibly angry bearded god pointing savagely at a very confused human villager."
	special_effects = "TRIGGER: When activated. Single use.<br>EFFECT: The chosen monster is sent to the graveyard."
	tip = "Can be used on facedown cards with an unknown card type. However, if you get the card type wrong, then the spell is wasted."
	rarity_score = 1

/datum/battle_monsters/spell/destroy_facedown
	name = "Guard's Stone Bludgeon"
	id = "destroy_facedown"
	icon_state = "stick"
	elements = BATTLE_MONSTERS_ELEMENT_STONE
	rarity = 1
	description = "a violet king's guard blugenoning an unknown assassin-like figure in the shadow."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: The chosen face down card is revealed and sent to the graveyard."
	tip = "Beware that any cards with a reveal acitvation will be triggered when this card is revealed."
	rarity_score = 1

/datum/battle_monsters/spell/draw3
	name = "Aces in the Boot"
	id = "draw3"
	icon_state = "boot"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL
	rarity = 1
	description = "a guard playing some card game with his fellow men in the barracks. You can see them reaching down to their boot, where three aces hide."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: Draw 3 cards."
	rarity_score = 1

/datum/battle_monsters/spell/draw6
	name = "Card of Sharing"
	id = "draw6"
	icon_state = "gay"
	elements = BATTLE_MONSTERS_ELEMENT_LIGHT
	rarity = 1
	description = "rainbows, ponies, flowers, and cudly teddy bears. In other words, a world of filthy communism."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: Each player draws until they are holding 6 cards."
	rarity_score = 1

/datum/battle_monsters/spell/restore1
	name = "Potion of Restore Health"
	id = "restore1"
	icon_state = "potion_red"
	elements = BATTLE_MONSTERS_ELEMENT_LIGHT
	rarity = 1
	description = "a shiny glass potion, filled to the brim with glowing red liquid."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: Restore health by 1 point, if under 5."
	rarity_score = 1

/datum/battle_monsters/spell/damage1
	name = "Potion of Damage Health"
	id = "damage1"
	icon_state = "potion_blue"
	elements = BATTLE_MONSTERS_ELEMENT_DARK
	rarity = 1
	description = "a shiny glass potion, filled to the brim with glowing blue liquid."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: Damage the opponent's health by one point, if over 1,."
	rarity_score = 1

/datum/battle_monsters/spell/polymerization
	name = "Fuse"
	id = "fuse"
	icon_state = "swap"
	elements = BATTLE_MONSTERS_ELEMENT_ENERGY
	rarity = 1
	description = "two monsters chasing eachother, eventually becoming one giant blur."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: Fuse the special effects of two monsters together, and reveal both cards. Fused monsters cannot attack on the turn they are fused."
	rarity_score = 1

/datum/battle_monsters/spell/darkness
	name = "Summon Darkness"
	id = "narsie"
	icon_state = "narsie"
	elements = BATTLE_MONSTERS_ELEMENT_DARK
	rarity = 1
	description = "some strange and otherwordly being."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: The summoner draws 1 chosen dark element monster to the field from their graveyard or supply deck, and then shuffles the chosen deck."
	rarity_score = 1

/datum/battle_monsters/spell/prank
	name = "Clown Prank"
	id = "prank"
	icon_state = "clown"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL
	rarity = 1
	description = "an incredibly overjoyed clown. Honk."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: If the opponent has more cards on the field than in their hand, the opponent must discard their entire hand."
	rarity_score = 1

/datum/battle_monsters/title
	name = "the Monster"
	elements = 0 //Elements to add, if any.
	rarity = 1 //Relative rarity multiplier. Use for whether or not this card is picked for generation.
	defense_mul = 1 //The added multipler for the monster's defense points.
	attack_mul = 1 //The added multiplier for the monsters' attack points.
	description = "" //Basically, why do they have this title?
	special_effects = ""// The special effects of this title
	attack_type = BATTLE_MONSTERS_ATTACKTYPE_NONE //The attack type flags added.
	defense_type = BATTLE_MONSTERS_ATTACKTYPE_NONE //The defense type flags added.

/datum/battle_monsters/title/none
	name = ""
	id = "no_title"
	description = ""
	rarity = 0

/datum/battle_monsters/title/great
	name = "the Great"
	id = "great"
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	defense_mul = 1.1
	power_mul = 1.1
	description = "%NAME is known for their extensive adventuring exploits in the Great Kingdom of Al'Karbaro. Rumor has it that their trusty %WEAPON_AND was discovered in a secret underground cave that held the secrets to %ELEMENT_AND."
	rarity = 0.5
	rarity_score = 1

/datum/battle_monsters/title/powerful
	name = "the Powerful"
	id = "powerful"
	attack_mul = 1.25
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	power_mul = 1.25
	description = "%NAME is feared upon by most lesser beings, and with good reason. A single stroke of their %WEAPON_AND is known to destroy the very souls of those unlucky enough to even witness it's power over %ELEMENT_AND."
	special_effects = "Absolute Power: %NAME cannot be attacked by monsters with 4 or lower stars."
	rarity = 0.5
	rarity_score = 1

/datum/battle_monsters/title/wise
	name = "the Wise"
	id = "wise"
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	power_mul = 1.1
	description = "Kings and philopshers all around the Kingdom send their servants to seek out %NAME for their sagely advice on %ELEMENT_AND. Their knowledge of such magic rivals even the greatest of the Old Wizards."
	special_effects = "Elemental Defense: %NAME temporarily gains <b>800</b> bonus defense points when defending against another %ELEMENT_OR type monster."
	rarity = 0.5
	rarity_score = 1

/datum/battle_monsters/title/elemental
	name = "Master of Elements"
	id = "master"
	power_add = BATTLE_MONSTERS_POWER_UPGRADE
	power_mul = 1.1
	attack_mul = 0.25
	description = "To master one element takes decades of work, to master all 8 takes several lifetimes of constant dedication. It is no doubt that %NAME is old enough to have the time to study all elements, or is powerful enough to manipulate time itself."
	special_effects = "Neutral Restriction: %NAME can only be attacked by monsters with a neutral element."
	elements = BATTLE_MONSTERS_ELEMENT_ALL
	rarity = 0.5
	rarity_score = 1

//Super secret trap porn file
//Don't kinkshame

/datum/battle_monsters/trap
	name = "oh no" //The name of the trap
	id = "trap_error"
	icon_state = "stop"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL //Their general element.
	rarity = 0 //Relative rarity multiplier. Use for whether or not this card is picked for generation.
	description = "%THEYRE neutral." //Description to add.
	special_effects = "" //The special effects this element has, if any.
	rarity_score = 1 //Rarity score to add to this card.

/datum/battle_monsters/trap/block_spell
	name = "Spellblock"
	id = "block_spell"
	icon_state = "block_spell"
	elements = BATTLE_MONSTERS_ELEMENT_ICE
	rarity = 1
	description = "a magical ice shield deflecting a red death beam."
	special_effects = "TRIGGER: When the opponent plays a spell card. Single use.<br>EFFECT: The spell card played has its effect nullified and sent to the graveyard."
	rarity_score = 1

/datum/battle_monsters/trap/block_trap
	name = "Reverse Trap"
	id = "block_trap"
	icon_state = "trap"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL
	rarity = 1
	description = "a feminine looking male tinkering with a bear trap. A sly expression rests on their face."
	special_effects = "TRIGGER: When the opponent reveals a trap card. Single use.<br>EFFECT: The trap card revealed has its effect nullified and sent to the graveyard."
	rarity_score = 1

/datum/battle_monsters/trap/block_attack
	name = "Stop Attack"
	id = "block_attack"
	elements = BATTLE_MONSTERS_ELEMENT_STONE
	icon_state = "stop"
	rarity = 1
	description = "a basic 'Do not enter' sign."
	special_effects = "TRIGGER: When the opponent attacks a monster. Single use.<br>EFFECT: The attack is nullified and the monster that attacked cannot attack for the rest of the turn."
	rarity_score = 1

/datum/battle_monsters/trap/reflect_spell
	name = "Reflect Spell"
	id = "reflect_spell"
	icon_state = "reflect_spell"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL
	rarity = 1
	description = "a red laser beam being reflected by a blue shield."
	special_effects = "TRIGGER: When the opponent plays a spell card. Single use.<br>EFFECT: The spell card's effect is instead applied to the chosen target, and sent to the graveyard."
	rarity_score = 1

/datum/battle_monsters/trap/slip
	name = "Banana Slip"
	id = "slip"
	icon_state = "banana"
	elements = BATTLE_MONSTERS_ELEMENT_NEUTRAL
	rarity = 1
	description = "a banana peel, and an unsuspecting foot about to step on it."
	special_effects = "TRIGGER: When revealed. Single use.<br>EFFECT: If the opponent draws a card, it is sent to the graveyard."
	rarity_score = 1


/**********************Battle Monsters Card Game**************************/

/obj/item/battle_monsters
	icon = 'icons/obj/battle_monsters/card.dmi'
	icon_state = ""
	var/facedown = TRUE
	var/rotated = FALSE

/obj/item/battle_monsters/dropped(mob/user)
	dir = user?.dir ? user.dir : NORTH
	if(rotated)
		dir = turn(dir, 90)
	update_icon()
	. = ..()

/obj/item/battle_monsters/pickup(mob/user)
	dir = NORTH
	if(rotated)
		dir = turn(dir, 90)
	update_icon()
	. = ..()

/obj/item/battle_monsters/AltClick(mob/user)
	RotateCard(user)
	return TRUE

/obj/item/battle_monsters/CtrlClick(mob/user)
	attack_self(user)
	return TRUE

/obj/item/battle_monsters/proc/RotateCard(mob/user)
	rotated = !rotated
	if(user)
		if(rotated)
			if(src.loc == user)
				to_chat(user, SPAN_NOTICE("You prepare \the [name] to be played horizontally."))
				dir = turn(NORTH, 90)
			else
				dir = turn(user.dir, 90)
				user.visible_message(
					SPAN_NOTICE("\The [user] adjusts the orientation of \the [src] horizontally."),
					SPAN_NOTICE("You adjust the orientation of \the [src] horizontally."))
		else
			if(src.loc == user)
				to_chat(user, SPAN_NOTICE("You prepare \the [name] to be played vertically."))
				dir = NORTH
			else
				dir = user.dir
				user.visible_message(
					SPAN_NOTICE("\The [user] adjusts the orientation of \the [src] vertically."),
					SPAN_NOTICE("You adjust the orientation of \the [src] vertically."))
	update_icon()

/obj/item/battle_monsters/card
	name = "battle monsters card"
	desc = "A battle monster's card."
	var/card_type = BATTLE_MONSTERS_CARDTYPE_MONSTER
	var/datum/battle_monsters/element/prefix_datum
	var/datum/battle_monsters/monster/root_datum
	var/datum/battle_monsters/title/suffix_datum
	var/datum/battle_monsters/spell/spell_datum
	var/datum/battle_monsters/trap/trap_datum
	w_class = ITEM_SIZE_TINY

/obj/item/battle_monsters/card/examine(mob/user, distance)
	. = ..()
	if(facedown && src.loc != user)
		to_chat(user, SPAN_NOTICE("You can't examine \the [src] while it's face down!"))
		return .
	if(trap_datum)
		SSbattle_monsters.ExamineTrapCard(user, trap_datum)
	else if(spell_datum)
		SSbattle_monsters.ExamineSpellCard(user, spell_datum)
	else
		SSbattle_monsters.ExamineMonsterCard(user, prefix_datum, root_datum, suffix_datum)
	return .

/obj/item/battle_monsters/card/Initialize(mapload, prefix, root, title, trap, spell)
	. = ..()
	Generate_Card(prefix, root, title, trap, spell)

/obj/item/battle_monsters/card/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/battle_monsters/card) && attacking_item != src)
		var/obj/item/battle_monsters/card/adding_card = attacking_item
		make_deck(user, adding_card)
		return TRUE
	return ..()

/obj/item/battle_monsters/card/resolve_attackby(atom/A, mob/user, click_params)
	if(istype(A, /obj/structure/table) || istype(A, /obj/structure/dueling_table))
		user.visible_message(
			SPAN_NOTICE("\The [user] plays \the [src]!"),
			SPAN_NOTICE("You play \the [src]!"))
		return ..(A, user, click_params)
	return ..()

/obj/item/battle_monsters/card/attack_self(mob/user)
	flip_card(user)
	return TRUE

/obj/item/battle_monsters/card/proc/make_deck(mob/user, obj/item/battle_monsters/card/adding_card)
	var/obj/item/battle_monsters/deck/new_deck = new(src.loc)
	if(src.loc == user)
		user.drop_from_inventory(src)
		new_deck.icon_state = "hand"
		user.put_in_inactive_hand(new_deck)
		to_chat(user, SPAN_NOTICE("You combine \the [src] and \the [adding_card] to form a hand."))
	else
		new_deck.dir = dir
		new_deck.pixel_x = pixel_x
		new_deck.pixel_y = pixel_y
		new_deck.layer = max(layer, new_deck.layer)
		user.visible_message(
			SPAN_NOTICE("\The [user] combines \the [src] and \the [adding_card] to form a deck."),
			SPAN_NOTICE("You combine \the [src] and \the [adding_card] to form a deck."))
	new_deck.add_card(user, src)
	new_deck.add_card(user, adding_card)

/obj/item/battle_monsters/card/proc/flip_card(mob/user)
	facedown = !facedown
	if(src.loc == user)
		if(!facedown)
			to_chat(user, SPAN_NOTICE("You reveal \the [name] to yourself, preparing to play it face up."))
		else
			to_chat(user, SPAN_NOTICE("You prepare \the [name] to be played face down."))
	else
		if(!facedown)
			user.visible_message(
				SPAN_NOTICE("\The [user] flips the card face up and reveals \the [name]."),
				SPAN_NOTICE("You flip the card face up and reveal \the [name]."))
		else
			user.visible_message(
				SPAN_NOTICE("\The [user] flips \the [name] face down."),
				SPAN_NOTICE("You flip \the [name] face down."))
	update_icon()

/obj/item/battle_monsters/card/proc/Generate_Card(prefix, root, title, trap, spell)
	if(trap)
		trap_datum = SSbattle_monsters.FindMatchingTrap(trap, TRUE)
		update_icon()
		return
	if(spell)
		spell_datum = SSbattle_monsters.FindMatchingSpell(spell, TRUE)
		update_icon()
		return
	if(prefix)
		prefix_datum = SSbattle_monsters.FindMatchingPrefix(prefix, TRUE)
	else
		prefix_datum = SSbattle_monsters.GetRandomPrefix()
	if(root)
		root_datum = SSbattle_monsters.FindMatchingRoot(root, TRUE)
	else
		root_datum = SSbattle_monsters.GetRandomRoot()
	var/rarity_score = prefix_datum.rarity_score + root_datum.rarity_score
	if(title)
		suffix_datum = SSbattle_monsters.FindMatchingSuffix(title, TRUE)
	else if(rarity_score >= 3)
		suffix_datum = SSbattle_monsters.GetRandomSuffix()
	else
		suffix_datum = SSbattle_monsters.FindMatchingSuffix("no_title", TRUE)
	update_icon()

/obj/item/battle_monsters/card/on_update_icon()
	cut_overlays()
	if(facedown)
		icon_state = "back"
	else
		var/rounded_rarity_score
		if(trap_datum)
			rounded_rarity_score = trap_datum.rarity_score
		else if(spell_datum)
			rounded_rarity_score = spell_datum.rarity_score
		else
			rounded_rarity_score = prefix_datum.rarity_score + root_datum.rarity_score + suffix_datum.rarity_score
		rounded_rarity_score = min(max(round(rounded_rarity_score, 1), 1), 4)
		icon_state = "front_r_[rounded_rarity_score]"
		add_overlay("front_label")
		if(trap_datum && trap_datum.icon_state)
			add_overlay(trap_datum.icon_state)
		if(spell_datum && spell_datum.icon_state)
			add_overlay(spell_datum.icon_state)
		if(prefix_datum && prefix_datum.icon_state)
			add_overlay(prefix_datum.icon_state)
		if(root_datum && root_datum.icon_state)
			add_overlay(root_datum.icon_state)
		if(suffix_datum && suffix_datum.icon_state)
			add_overlay(suffix_datum.icon_state)
		if(rounded_rarity_score >= 2)
			add_overlay("rarity_animation")
	var/matrix/M = matrix()
	switch(dir)
		if(NORTH)
			M.Turn(0)
		if(SOUTH)
			M.Turn(180)
		if(WEST)
			M.Turn(270)
		if(EAST)
			M.Turn(90)
	transform = M

/obj/item/battle_monsters/deck
	name = "battle monsters deck"
	icon_state = "stack"
	w_class = ITEM_SIZE_SMALL
	var/list/stored_card_names = list()
	var/deck_size = 52

/obj/item/battle_monsters/deck/Initialize()
	. = ..()
	update_icon()

/obj/item/battle_monsters/deck/on_update_icon()
	if(icon_state == "hand")
		name = "hand of [stored_card_names.len] battlemonster cards"
	else
		name = "deck of [stored_card_names.len] battlemonster cards"

/obj/item/battle_monsters/deck/proc/get_top_card()
	return stored_card_names[stored_card_names.len]

/obj/item/battle_monsters/deck/proc/get_bottom_card()
	return stored_card_names[1]

/obj/item/battle_monsters/deck/proc/add_card(user, obj/item/battle_monsters/card/added_card)
	if(added_card.spell_datum)
		stored_card_names += "spell_type,[added_card.spell_datum.id],no_title"
	else if(added_card.trap_datum)
		stored_card_names += "trap_type,[added_card.trap_datum.id],no_title"
	else
		stored_card_names += "[added_card.prefix_datum.id],[added_card.root_datum.id],[added_card.suffix_datum.id]"
	qdel(added_card)
	update_icon()

/obj/item/battle_monsters/deck/proc/take_card(mob/user)
	if(icon_state == "stack")
		user.visible_message(
			SPAN_NOTICE("\The [user] draws a card from their [src]."),
			SPAN_NOTICE("You draw a card from your [src]."))
	else
		user.visible_message(
			SPAN_NOTICE("\The [user] takes a card from their hand."),
			SPAN_NOTICE("You take a card from your hand."))
	take_specific_card(user, get_top_card())

/obj/item/battle_monsters/deck/proc/take_specific_card(mob/user, card_id)
	if(!card_id)
		return
	if(card_id in stored_card_names)
		var/obj/item/battle_monsters/card/new_card = SSbattle_monsters.CreateCard(card_id, src.loc)
		if(!user.get_active_hand())
			user.put_in_active_hand(new_card)
		else if(!user.get_inactive_hand())
			user.put_in_inactive_hand(new_card)
		else
			to_chat(user, SPAN_NOTICE("Your hands are full!"))
			return
		new_card.pickup(user)
		stored_card_names -= card_id
	if(stored_card_names.len <= 0)
		qdel(src)
		return
	update_icon()

/obj/item/battle_monsters/deck/verb/toggle_mode()
	set category = "Object"
	set name = "Change Deck Type"
	set src in view(1)
	if(usr.stat || usr.restrained())
		return
	if(icon_state == "hand")
		usr.visible_message(
			SPAN_NOTICE("\The [usr] turns their hand into a stack of cards."),
			SPAN_NOTICE("You turn your hand into a stack of cards."))
		icon_state = "stack"
	else
		usr.visible_message(
			SPAN_NOTICE("\The [usr] turns their stack of cards into a hand."),
			SPAN_NOTICE("You turn your stack of cards into a hand."))
		icon_state = "hand"
	update_icon()

/obj/item/battle_monsters/deck/verb/shuffle_deck()
	set category = "Object"
	set name = "Shuffle Deck"
	set src in view(1)
	if(usr.stat || usr.restrained())
		return
	usr.visible_message(
		SPAN_NOTICE("\The [usr] shuffles \the [src]."),
		SPAN_NOTICE("You shuffle \the [src]."))
	playsound(src.loc, 'sounds/items/cards/cardshuffle.ogg', 100, 1, -4)
	stored_card_names = shuffle(stored_card_names)

/obj/item/battle_monsters/deck/attack_hand(mob/user)
	if(isturf(src.loc))
		take_card(user)
	else
		return ..()

/obj/item/battle_monsters/deck/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/battle_monsters/card) && attacking_item != src)
		var/obj/item/battle_monsters/card/adding_card = attacking_item
		add_card(user, adding_card)
		return TRUE
	if(istype(attacking_item, /obj/item/battle_monsters/deck) && attacking_item != src)
		var/obj/item/battle_monsters/deck/added_deck = attacking_item
		stored_card_names += added_deck.stored_card_names
		user.visible_message(
			SPAN_NOTICE("\The [user] combines two decks together."),
			SPAN_NOTICE("You combine two decks together."))
		qdel(added_deck)
		update_icon()
		return TRUE
	return ..()

/obj/item/battle_monsters/deck/attack_self(mob/user)
	if(user != src.loc)
		to_chat(user, SPAN_NOTICE("You'll have to pick up \the [src] to examine the cards!"))
		return
	if(icon_state != "hand")
		user.visible_message(
			SPAN_NOTICE("\The [user] begins searching through \the [src]..."),
			SPAN_NOTICE("You begin searching through your deck..."))
		if(!do_after(user, 5 + stored_card_names.len, src))
			user.visible_message(
				SPAN_NOTICE("\The [user] stops and thinks better of it."),
				SPAN_NOTICE("You stop and think better of it."))
			return
	BrowseDeck(user)

/obj/item/battle_monsters/deck/proc/BrowseDeck(mob/user)
	var/browse_data = ""
	for(var/cardname in stored_card_names)
		var/list/splitstring = splittext(cardname, ",")
		var/formatted_data
		if(splitstring[1] == "spell_type")
			formatted_data = SSbattle_monsters.FormatSpellText(SSbattle_monsters.GetSpellFormatting(), SSbattle_monsters.FindMatchingSpell(splitstring[2]))
		else if(splitstring[1] == "trap_type")
			formatted_data = SSbattle_monsters.FormatSpellText(SSbattle_monsters.GetTrapFormatting(), SSbattle_monsters.FindMatchingTrap(splitstring[2]))
		else
			var/datum/battle_monsters/element/prefix_datum = SSbattle_monsters.FindMatchingPrefix(splitstring[1])
			var/datum/battle_monsters/monster/root_datum = SSbattle_monsters.FindMatchingRoot(splitstring[2])
			var/datum/battle_monsters/title/suffix_datum = SSbattle_monsters.FindMatchingSuffix(splitstring[3])
			formatted_data = SSbattle_monsters.FormatMonsterText(SSbattle_monsters.GetMonsterFormatting(), prefix_datum, root_datum, suffix_datum)
		browse_data = "[formatted_data]<br><a href='byond://?src=[REF(src)];selection=[cardname]'>Draw Card</a><br><hr>[browse_data]"
	show_browser(user, HTML_SKELETON(browse_data), "window=battlemonsters_hand")

/obj/item/battle_monsters/deck/Topic(href, href_list)
	if(..())
		return 1
	if(href_list["selection"])
		take_specific_card(usr, href_list["selection"])
		BrowseDeck(usr)

/obj/item/battle_monsters/wrapped
	name = "battle monsters starterpack"
	desc = "A battle monsters 52 card deck starterpack. Contains 52 basic cards and a lifetime of sadness."
	icon_state = "pack1"
	w_class = ITEM_SIZE_SMALL
	var/contained_cards = 52
	var/rarity_max = BATTLE_MONSTERS_RARITY_COMMON
	var/rarity_min = BATTLE_MONSTERS_RARITY_UNCOMMON

/obj/item/battle_monsters/wrapped/proc/GenerateCards(mob/user, obj/item/battle_monsters/deck/generated_deck)
	var/list/deck_data = list()
	for(var/i = 1, i <= contained_cards, i++)
		CHECK_TICK
		if(prob(25))
			if(prob(50))
				var/datum/battle_monsters/selected_trap = SSbattle_monsters.GetRandomTrap()
				deck_data += "trap_type,[selected_trap.id],no_title"
			else
				var/datum/battle_monsters/selected_spell = SSbattle_monsters.GetRandomSpell()
				deck_data += "spell_type,[selected_spell.id],no_title"
			continue
		var/datum/battle_monsters/selected_prefix = SSbattle_monsters.GetRandomPrefix_Filtered(rarity_min, rarity_max)
		var/datum/battle_monsters/selected_root = SSbattle_monsters.GetRandomRoot_Filtered(rarity_min, rarity_max)
		var/datum/battle_monsters/selected_suffix = SSbattle_monsters.GetRandomSuffix_Filtered(rarity_min, rarity_max)
		deck_data += "[selected_prefix.id],[selected_root.id],[(selected_prefix.rarity_score + selected_root.rarity_score) >= 3 ? selected_suffix.id : "no_title"]"
	generated_deck.stored_card_names = deck_data

/obj/item/battle_monsters/wrapped/attack_self(mob/user)
	user.visible_message(
		SPAN_NOTICE("\The [user] unwraps \the [src]."),
		SPAN_NOTICE("You unwrap \the [src]."))
	var/obj/item/battle_monsters/deck/generated_deck = new(get_turf(src))
	GenerateCards(user, generated_deck)
	user.drop_from_inventory(src)
	user.put_in_active_hand(generated_deck)
	generated_deck.update_icon()
	qdel(src)

/obj/item/battle_monsters/wrapped/basic
	name = "battle monsters basic booster pack"
	desc = "A pack of 7 basic battle monster cards, merely to prod the imagination."
	icon_state = "pack2"
	contained_cards = 7
	rarity_max = BATTLE_MONSTERS_RARITY_COMMON
	rarity_min = BATTLE_MONSTERS_RARITY_COMMON

/obj/item/battle_monsters/wrapped/pro
	name = "battle monsters booster pack"
	desc = "A pack of 15 rare battle monster cards, with a chance of having legendary cards."
	icon_state = "pack2"
	contained_cards = 15
	rarity_max = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_min = BATTLE_MONSTERS_RARITY_LEGENDARY

/obj/item/battle_monsters/wrapped/rare
	name = "battle monsters rare booster pack"
	desc = "A pack of 15 ultra-rare battle monster cards."
	icon_state = "pack2"
	contained_cards = 15
	rarity_max = BATTLE_MONSTERS_RARITY_RARE
	rarity_min = BATTLE_MONSTERS_RARITY_LEGENDARY

/obj/item/battle_monsters/wrapped/legendary
	name = "battle monsters legendary booster pack"
	desc = "A pack of 8 legendary battle monster cards."
	icon_state = "pack2"
	contained_cards = 8
	rarity_max = BATTLE_MONSTERS_RARITY_LEGENDARY
	rarity_min = BATTLE_MONSTERS_RARITY_LEGENDARY

/obj/item/battle_monsters/wrapped/species
	name = "battle monsters human boosterpack"
	desc = "A battle monsters 15 card boosterpack, containing exclusively human monsters."
	contained_cards = 15
	var/list/species = list(
		"human_male" = 1,
		"human_female" = 1,
		"mage" = 0.5,
		"sage" = 0.5,
		"wizard" = 0.25,
		"warrior" = 0.5,
		"amazon_warrior" = 0.5,
		"knight" = 0.5,
		"king" = 0.1,
		"queen" = 0.1
	)
	rarity_max = BATTLE_MONSTERS_RARITY_UNCOMMON
	rarity_min = BATTLE_MONSTERS_RARITY_RARE

/obj/item/battle_monsters/wrapped/species/GenerateCards(mob/user, obj/item/battle_monsters/deck/generated_deck)
	var/list/deck_data = list()
	for(var/i = 1, i <= contained_cards, i++)
		CHECK_TICK
		var/datum/battle_monsters/selected_prefix = SSbattle_monsters.GetRandomPrefix_Filtered(rarity_min, rarity_max)
		var/datum/battle_monsters/selected_root = SSbattle_monsters.FindMatchingRoot(pickweight(species))
		var/datum/battle_monsters/selected_suffix = SSbattle_monsters.GetRandomSuffix_Filtered(rarity_min, rarity_max)
		deck_data += "[selected_prefix.id],[selected_root.id],[(selected_prefix.rarity_score + selected_root.rarity_score) >= 3 ? selected_suffix.id : "no_title"]"
	generated_deck.stored_card_names = deck_data

/obj/item/battle_monsters/wrapped/species/lizard
	name = "battle monsters reptilian boosterpack"
	desc = "A battle monsters 15 card boosterpack, containing exclusively reptilian monsters."
	species = list(
		"dragon" = 0.5,
		"dragon_hybrid" = 0.25,
		"dragon_giant" = 0.25,
		"drake" = 0.5,
		"lizardman" = 1,
		"lizardwoman" = 1
	)

/obj/item/battle_monsters/wrapped/species/cat
	name = "battle monsters feline boosterpack"
	desc = "A battle monsters 15 card boosterpack, containing exclusively feline monsters."
	species = list(
		"catman" = 1,
		"catwoman" = 1
	)

/obj/item/battle_monsters/wrapped/species/ant
	name = "battle monsters insect boosterpack"
	desc = "A battle monsters 15 card boosterpack, containing exclusively insect monsters."
	species = list(
		"antman" = 1,
		"antwoman" = 0.25
	)

/obj/structure/dueling_table
	name = "dueling table"
	icon = 'icons/obj/battle_monsters/furniture.dmi'
	anchored = TRUE
	density = TRUE

/obj/structure/dueling_table/no_collide
	density = FALSE

/obj/structure/dueling_table/no_collide/above_layer
	layer = ABOVE_HUMAN_LAYER

/obj/effect/decal/battlemonsters_logo
	name = "battlemonsters logo"
	icon = 'icons/obj/battle_monsters/logo.dmi'
	icon_state = "logo"
	anchored = TRUE
	density = FALSE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/structure/dueling_table/attackby(obj/item/attacking_item, mob/user, params)
	if(!istype(attacking_item, /obj/item/battle_monsters))
		return ..()
	var/turf/table_turf = get_turf(src)
	if(!table_turf)
		return TRUE
	user.drop_from_inventory(attacking_item, table_turf)
	if(params)
		var/list/mouse_control = params2list(params)
		var/mouse_x = text2num(mouse_control["icon-x"])
		var/mouse_y = text2num(mouse_control["icon-y"])
		if(!isnull(mouse_x) && !isnull(mouse_y))
			var/cell_size = world.icon_size / 8
			var/cell_x = max(0, min(7, round(mouse_x / cell_size)))
			var/cell_y = max(0, min(7, round(mouse_y / cell_size)))
			attacking_item.pixel_x = round(cell_size * (0.5 + cell_x)) - 16
			attacking_item.pixel_y = round(cell_size * (0.5 + cell_y)) - 16
	attacking_item.layer = src.layer + 0.1
	attacking_item.update_icon()
	return TRUE
