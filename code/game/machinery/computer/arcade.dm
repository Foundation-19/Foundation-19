/obj/machinery/computer/arcade
	name = "random arcade"
	desc = "A random arcade machine."
	icon_state = "arcade"
	icon_keyboard = null
	icon_screen = "invaders"
	machine_desc = "A simple arcade machine used for entertainment."
	var/random = TRUE
	var/list/prizes = list(	/obj/item/storage/box/snappops										= 200,
							/obj/item/toy/blink															= 200,
							/obj/item/clothing/under/syndicate/tacticool								= 200,
							/obj/item/toy/sword															= 200,
							/obj/item/gun/projectile/revolver/capgun								= 200,
							/obj/item/toy/crossbow														= 200,
							/obj/item/storage/fancy/crayons										= 200,
							/obj/item/toy/spinningtoy													= 200,
							/obj/item/toy/prize/powerloader												= 100,
							/obj/item/toy/prize/fireripley												= 100,
							/obj/item/toy/prize/deathripley												= 100,
							/obj/item/toy/prize/gygax													= 100,
							/obj/item/toy/prize/durand													= 100,
							/obj/item/toy/prize/honk													= 100,
							/obj/item/toy/prize/marauder												= 100,
							/obj/item/toy/prize/seraph													= 100,
							/obj/item/toy/prize/mauler													= 100,
							/obj/item/toy/prize/odysseus												= 100,
							/obj/item/toy/prize/phazon													= 100,
							/obj/item/reagent_containers/spray/waterflower						= 100,
							/obj/random/action_figure													= 100,
							/obj/random/plushie															= 100,
							/obj/item/toy/cultsword														= 100,
							/obj/item/storage/box/large/foam_gun									= 100,
							/obj/item/storage/box/large/foam_gun/burst							= 50,
							/obj/item/storage/box/large/foam_gun/revolver						= 25,
							/obj/item/storage/box/large/foam_gun/revolver/tampered				= 1
							)

/obj/machinery/computer/arcade/Initialize()
	. = ..()
	// If it's a generic arcade machine, pick a random arcade
	// circuit board for it and make the new machine
	if(random)
		var/obj/item/stock_parts/circuitboard/arcade/A = pick(subtypesof(/obj/item/stock_parts/circuitboard/arcade))
		var/path = initial(A.build_path)
		new path(loc)
		return INITIALIZE_HINT_QDEL

/obj/machinery/computer/arcade/interface_interact(user)
	tgui_interact(user)
	return TRUE

/obj/machinery/computer/arcade/proc/prizevend()
	var/prizeselect = pickweight(prizes)
	new prizeselect(get_turf(src))

/obj/machinery/computer/arcade/emp_act(severity)
	if(stat & (NOPOWER|BROKEN))
		..(severity)
		return
	var/empprize = null
	var/num_of_prizes = 0
	switch(severity)
		if(1)
			num_of_prizes = rand(1,4)
		if(2)
			num_of_prizes = rand(0,2)
	for(num_of_prizes; num_of_prizes > 0; num_of_prizes--)
		empprize = pickweight(prizes)
		new empprize(src.loc)

	..(severity)

///////////////////
//  BATTLE HERE  //
///////////////////

/obj/machinery/computer/arcade/battle
	name = "arcade machine"
	desc = "Does not support Pinball."
	icon_state = "arcade"
	random = FALSE
	machine_name = "battle arcade machine"
	var/enemy_name = "Space Villian"
	var/temp = "Winners don't use space drugs" //Temporary message, for attack messages, etc
	var/player_hp = 30 //Player health/attack points
	var/player_mp = 10
	var/enemy_hp = 45 //Enemy health/attack points
	var/enemy_mp = 20
	var/gameover = 0
	var/blocked = 0 //Player cannot attack/heal while set
	var/turtle = 0

/obj/machinery/computer/arcade/battle/Initialize()
	. = ..()
	SetupGame()

/obj/machinery/computer/arcade/battle/proc/SetupGame()
	var/name_action
	var/name_part1
	var/name_part2

	name_action = pick("Defeat ", "Annihilate ", "Save ", "Strike ", "Stop ", "Destroy ", "Robust ", "Romance ", "Pwn ", "Own ", "Ban ")

	name_part1 = pick("the Automatic ", "Farmer ", "Lord ", "Professor ", "the Cuban ", "the Evil ", "the Dread King ", "the Space ", "Lord ", "the Great ", "Duke ", "General ")
	name_part2 = pick("Melonoid", "Murdertron", "Sorcerer", "Ruin", "Jeff", "Ectoplasm", "Crushulon", "Uhangoid", "Vhakoid", "Peteoid", "slime", "Griefer", "ERPer", "Lizard Man", "Unicorn", "Bloopers")

	src.enemy_name = replacetext((name_part1 + name_part2), "the ", "")
	src.SetName((name_action + name_part1 + name_part2))


/obj/machinery/computer/arcade/battle/tgui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ArcadeGame", "Arcade")
		ui.open()

/obj/machinery/computer/arcade/battle/tgui_data(mob/user)
	var/list/data = list()
	data["enemy_name"] = enemy_name
	data["temp"] = temp
	data["player_hp"] = player_hp
	data["player_mp"] = player_mp
	data["enemy_hp"] = enemy_hp
	data["enemy_mp"] = enemy_mp
	data["gameover"] = gameover
	data["blocked"] = blocked
	return data

/obj/machinery/computer/arcade/battle/CanUseTopic(mob/user, datum/topic_state/state, href_list)
	if((blocked || gameover) && href_list && (href_list["attack"] || href_list["heal"] || href_list["charge"]))
		return min(..(), STATUS_UPDATE)
	return ..()

/obj/machinery/computer/arcade/battle/tgui_act(action, list/params, datum/tgui/ui, datum/tgui_state/state)
	if(..())
		return TRUE
	if((blocked || gameover) && (action == "attack" || action == "heal" || action == "charge"))
		return TRUE
	var/mob/user = usr
	switch(action)
		if("attack")
			blocked = 1
			var/attackamt = rand(2,6)
			temp = "You attack for [attackamt] damage!"
			if(turtle > 0)
				turtle--
			enemy_hp -= attackamt

			SStgui.update_uis(src)
			spawn(10)
				arcade_action(user)
			return TRUE

		if("heal")
			blocked = 1
			var/pointamt = rand(1,3)
			var/healamt = rand(6,8)
			temp = "You use [pointamt] magic to heal for [healamt] damage!"
			turtle++

			player_mp -= pointamt
			player_hp += healamt
			blocked = 1

			SStgui.update_uis(src)
			spawn(10)
				arcade_action(user)
			return TRUE

		if("charge")
			blocked = 1
			var/chargeamt = rand(4,7)
			temp = "You regain [chargeamt] points"
			player_mp += chargeamt
			if(turtle > 0)
				turtle--

			SStgui.update_uis(src)
			spawn(10)
				arcade_action(user)
			return TRUE

		if("newgame") //Reset everything
			temp = "New Round"
			player_hp = 30
			player_mp = 10
			enemy_hp = 45
			enemy_mp = 20
			gameover = 0
			turtle = 0
			if(emagged)
				emagged = FALSE
				SetupGame()
			return TRUE
	return FALSE

/obj/machinery/computer/arcade/battle/proc/arcade_action(user)
	if ((src.enemy_mp <= 0) || (src.enemy_hp <= 0))
		if(!gameover)
			src.gameover = 1
			src.temp = "[src.enemy_name] has fallen! Rejoice!"

			if(emagged)
				SSstatistics.add_field("arcade_win_emagged")
				new /obj/effect/spawner/newbomb/timer/syndicate(src.loc)
				new /obj/item/clothing/head/collectable/petehat(src.loc)
				log_and_message_staff("has outbombed Cuban Pete and been awarded a bomb.")
				SetupGame()
				emagged = FALSE
			else
				SSstatistics.add_field("arcade_win_normal")
				src.prizevend()

	else if (emagged && (turtle >= 4))
		var/boomamt = rand(5,10)
		src.temp = "[src.enemy_name] throws a bomb, exploding you for [boomamt] damage!"
		src.player_hp -= boomamt

	else if ((src.enemy_mp <= 5) && (prob(70)))
		var/stealamt = rand(2,3)
		src.temp = "[src.enemy_name] steals [stealamt] of your power!"
		src.player_mp -= stealamt
		interface_interact(user)

		if (src.player_mp <= 0)
			src.gameover = 1
			sleep(10)
			src.temp = "You have been drained! GAME OVER"
			if(emagged)
				SSstatistics.add_field("arcade_loss_mana_emagged")
				explode()
			else
				SSstatistics.add_field("arcade_loss_mana_normal")

	else if ((src.enemy_hp <= 10) && (src.enemy_mp > 4))
		src.temp = "[src.enemy_name] heals for 4 health!"
		src.enemy_hp += 4
		src.enemy_mp -= 4

	else
		var/attackamt = rand(3,6)
		src.temp = "[src.enemy_name] attacks for [attackamt] damage!"
		src.player_hp -= attackamt

	if ((src.player_mp <= 0) || (src.player_hp <= 0))
		src.gameover = 1
		src.temp = "You have been crushed! GAME OVER"
		if(emagged)
			SSstatistics.add_field("arcade_loss_hp_emagged")
			explode()
		else
			SSstatistics.add_field("arcade_loss_hp_normal")

	SStgui.update_uis(src)
	src.blocked = 0

/obj/machinery/computer/arcade/proc/explode()
	explosion(loc, 0, 1, 2, 3)
	qdel(src)

/obj/machinery/computer/arcade/battle/emag_act(charges, mob/user)
	if(!emagged)
		temp = "If you die in the game, you die for real!"
		player_hp = 30
		player_mp = 10
		enemy_hp = 45
		enemy_mp = 20
		gameover = 0
		blocked = 0
		emagged = TRUE

		enemy_name = "Cuban Pete"
		name = "Outbomb Cuban Pete"

		attack_hand(user)
		return 1

// Slot machine

#define SLOT_MACHINE_SPIN_PRICE 5
#define SLOT_MACHINE_SMALL_PRIZE 400
#define SLOT_MACHINE_BIG_PRIZE 1000
#define SLOT_MACHINE_JACKPOT 10000
#define SLOT_MACHINE_SPIN_TIME 65
#define SLOT_MACHINE_SEVEN "<font color='red'>7</font>"

/obj/machinery/computer/slot_machine
	name = "slot machine"
	desc = "Gambling for the antisocial."
	icon = 'icons/obj/computer.dmi'
	icon_state = "computer"
	icon_keyboard = null
	icon_screen = "entertainment"
	density = TRUE
	construct_state = null
	uncreated_component_parts = list(/obj/item/stock_parts/power/apc)
	stat_immune = NOSCREEN | NOINPUT

	var/money = 3000
	var/plays = 0
	var/working = FALSE
	var/balance = 0
	var/jackpots = 0
	var/spin_timer_id
	var/reel_spinning = FALSE
	var/next_money_tick = 0
	var/static/list/coin_values = list(
		/obj/item/material/coin/iron = 1,
		/obj/item/material/coin/silver = 10,
		/obj/item/material/coin/gold = 25,
		/obj/item/material/coin/diamond = 100,
		/obj/item/material/coin/platinum = 50,
		/obj/item/material/coin/uranium = 20,
		/obj/item/material/coin/phoron = 50
	)
	var/list/reels = list(
		list("", "", ""),
		list("", "", ""),
		list("", "", ""),
		list("", "", ""),
		list("", "", "")
	)
	var/list/symbols = list(
		SLOT_MACHINE_SEVEN = 1,
		"<font color='orange'>&</font>" = 2,
		"<font color='yellow'>@</font>" = 2,
		"<font color='green'>$</font>" = 2,
		"<font color='blue'>?</font>" = 2,
		"<font color='grey'>#</font>" = 2,
		"<font color='white'>!</font>" = 2,
		"<font color='fuchsia'>%</font>" = 2
	)

/obj/machinery/computer/slot_machine/Initialize()
	. = ..()
	jackpots = rand(1, 4)
	plays = rand(75, 200)
	randomize_reels()
	update_icon()

/obj/machinery/computer/slot_machine/Destroy()
	if(spin_timer_id)
		deltimer(spin_timer_id)
		spin_timer_id = null
	if(balance > 0)
		give_payout(balance)
		balance = 0
	return ..()

/obj/machinery/computer/slot_machine/Process()
	if(stat & (NOPOWER | BROKEN))
		return
	if(world.time >= next_money_tick)
		next_money_tick = world.time + 10
		money += 1
	return

/obj/machinery/computer/slot_machine/interface_interact(mob/user)
	return interact_menu(user)

/obj/machinery/computer/slot_machine/proc/interact_menu(mob/user)
	if(!user || !user.client)
		return FALSE
	var/list/actions = list("Play ([SLOT_MACHINE_SPIN_PRICE] credits)")
	if(balance > 0)
		actions += "Refund [balance] credits"
	var/choice = tgui_input_list(user, "Slot Machine", "Choose an action", actions)
	if(!choice)
		return FALSE
	if(choice == actions[1])
		return spin(user)
	if(balance > 0)
		var/refund = balance
		balance = 0
		give_payout(refund)
		update_icon()
	return TRUE

/obj/machinery/computer/slot_machine/attackby(obj/item/I, mob/user)
	if(!I)
		return ..()
	if(istype(I, /obj/item/spacecash))
		var/obj/item/spacecash/C = I
		if(C.worth <= 0)
			return TRUE
		var/worth = C.worth
		if(user && !user.unEquip(I, src))
			return TRUE
		qdel(C)
		balance += worth
		if(user)
			to_chat(user, SPAN_NOTICE("You insert [worth] credits into \the [src]."))
		playsound(src, 'sounds/items/drop/coin.ogg', 40, TRUE)
		return TRUE
	if(istype(I, /obj/item/material/coin))
		var/obj/item/material/coin/C = I
		var/value = get_coin_credit_value(C)
		if(value <= 0)
			return TRUE
		var/coin_name = C.name
		if(user && !user.unEquip(I, src))
			return TRUE
		qdel(C)
		balance += value
		if(user)
			to_chat(user, SPAN_NOTICE("You insert \the [coin_name] into \the [src]'s slot."))
		playsound(src, 'sounds/items/drop/coin.ogg', 40, TRUE)
		return TRUE
	return ..()

/obj/machinery/computer/slot_machine/emag_act(remaining_charges, mob/user, emag_source)
	if(emagged)
		return FALSE
	emagged = TRUE
	visible_message(SPAN_WARNING("\The [src] shudders and its payout settings change."))
	playsound(src, 'sounds/machines/buzz-two.ogg', 50, TRUE)
	return TRUE

/obj/machinery/computer/slot_machine/emp_act(severity)
	. = ..()
	if(stat & (NOPOWER | BROKEN))
		return
	if(prob(15 * severity))
		return
	if(prob(1))
		emagged = TRUE
	var/severity_ascending = 4 - severity
	money = max(rand(money - (200 * severity_ascending), money + (200 * severity_ascending)), 0)
	balance = max(rand(balance - (50 * severity_ascending), balance + (50 * severity_ascending)), 0)
	if(prob(50))
		spin(null)

/obj/machinery/computer/slot_machine/proc/get_coin_credit_value(obj/item/material/coin/C)
	if(!istype(C))
		return 0
	for(var/coin_type in coin_values)
		if(istype(C, coin_type))
			return coin_values[coin_type]
	return 0

/obj/machinery/computer/slot_machine/proc/spin(mob/user)
	if(!can_spin(user))
		return FALSE
	var/the_name = user ? user.real_name : "Exaybachay"
	if(user)
		user.visible_message(
			SPAN_NOTICE("[user] pulls the lever and the slot machine starts spinning!"),
			SPAN_NOTICE("You pull the lever and the slot machine starts spinning!")
		)
	balance -= SLOT_MACHINE_SPIN_PRICE
	money += SLOT_MACHINE_SPIN_PRICE
	plays += 1
	working = TRUE
	reel_spinning = TRUE
	randomize_reels()
	update_icon()
	if(spin_timer_id)
		deltimer(spin_timer_id)
	spin_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_spin), user, the_name), SLOT_MACHINE_SPIN_TIME, TIMER_STOPPABLE)
	return TRUE

/obj/machinery/computer/slot_machine/proc/can_spin(mob/user)
	if(stat & NOPOWER)
		if(user)
			to_chat(user, SPAN_WARNING("The slot machine has no power!"))
		return FALSE
	if(stat & BROKEN)
		if(user)
			to_chat(user, SPAN_WARNING("The slot machine is broken!"))
		return FALSE
	if(working)
		if(user)
			to_chat(user, SPAN_WARNING("You need to wait until the machine stops spinning before you can play again!"))
		return FALSE
	if(balance < SLOT_MACHINE_SPIN_PRICE)
		if(user)
			to_chat(user, SPAN_WARNING("Insufficient money to play!"))
		return FALSE
	return TRUE

/obj/machinery/computer/slot_machine/proc/toggle_reel_spin(value)
	reel_spinning = value ? TRUE : FALSE

/obj/machinery/computer/slot_machine/proc/randomize_reels()
	for(var/list/reel in reels)
		reel[3] = reel[2]
		reel[2] = reel[1]
		reel[1] = pick(symbols)

/obj/machinery/computer/slot_machine/proc/finish_spin(mob/user, the_name)
	if(!working && !reel_spinning)
		return FALSE
	if(spin_timer_id)
		deltimer(spin_timer_id)
		spin_timer_id = null
	reel_spinning = FALSE
	working = FALSE
	give_prizes(the_name, user)
	update_icon()
	return TRUE

/obj/machinery/computer/slot_machine/proc/give_prizes(usrname, mob/user)
	var/linelength = get_lines()
	var/jackpot_line = "[SLOT_MACHINE_SEVEN][SLOT_MACHINE_SEVEN][SLOT_MACHINE_SEVEN][SLOT_MACHINE_SEVEN][SLOT_MACHINE_SEVEN]"
	if(reels[1][2] + reels[2][2] + reels[3][2] + reels[4][2] + reels[5][2] == jackpot_line)
		var/paid = give_money(SLOT_MACHINE_JACKPOT)
		visible_message(SPAN_BOLD("\The [src] says, 'JACKPOT! You win [paid] credits!'"))
		priority_announce("Congratulations to [user ? user.real_name : usrname] for winning the jackpot at the slot machine in [get_area(src)]!")
		jackpots += 1
	else if(linelength == 5)
		visible_message(SPAN_BOLD("\The [src] says, 'Big Winner! You win a thousand credits!'"))
		give_money(SLOT_MACHINE_BIG_PRIZE)
	else if(linelength == 4)
		visible_message(SPAN_BOLD("\The [src] says, 'Winner! You win four hundred credits!'"))
		give_money(SLOT_MACHINE_SMALL_PRIZE)
	else if(linelength == 3)
		if(user)
			to_chat(user, SPAN_NOTICE("You win three free games!"))
		balance += SLOT_MACHINE_SPIN_PRICE * 4
		money = max(money - SLOT_MACHINE_SPIN_PRICE * 4, 0)
	else if(user)
		to_chat(user, SPAN_WARNING("No luck!"))

/obj/machinery/computer/slot_machine/proc/get_lines()
	var/amountthesame = 0
	for(var/i in 1 to 3)
		var/inputtext = reels[1][i] + reels[2][i] + reels[3][i] + reels[4][i] + reels[5][i]
		for(var/symbol in symbols)
			var/j = 3
			var/symboltext = symbol + symbol + symbol
			while(j <= 5)
				if(findtext(inputtext, symboltext))
					amountthesame = max(j, amountthesame)
				j++
				symboltext += symbol
			if(amountthesame)
				break
	return amountthesame

/obj/machinery/computer/slot_machine/proc/give_money(amount)
	var/payout = min(money, amount)
	money = max(money - amount, 0)
	if(payout > 0)
		give_payout(payout)
	return payout

/obj/machinery/computer/slot_machine/proc/give_payout(amount)
	if(amount <= 0)
		return 0
	var/turf/drop_turf = drop_location()
	if(!drop_turf)
		drop_turf = get_turf(src)
	if(!drop_turf)
		return amount
	var/obj/item/spacecash/bundle/payout = new /obj/item/spacecash/bundle(drop_turf)
	payout.worth = amount
	payout.update_icon()
	if(emagged)
		var/mob/living/target = locate() in range(2, src)
		if(target)
			payout.throw_at(target, 3, 10)
	playsound(src, 'sounds/items/drop/coin.ogg', 40, TRUE)
	return 0

#undef SLOT_MACHINE_SPIN_PRICE
#undef SLOT_MACHINE_SMALL_PRIZE
#undef SLOT_MACHINE_BIG_PRIZE
#undef SLOT_MACHINE_JACKPOT
#undef SLOT_MACHINE_SPIN_TIME
#undef SLOT_MACHINE_SEVEN

// Roulette table

#define ROULETTE_SINGLES_PAYOUT 36
#define ROULETTE_SIMPLE_PAYOUT 2
#define ROULETTE_DOZ_COL_PAYOUT 3

#define ROULETTE_BET_ODD "odd"
#define ROULETTE_BET_EVEN "even"
#define ROULETTE_BET_1TO18 "s1-18"
#define ROULETTE_BET_19TO36 "s19-36"
#define ROULETTE_BET_1TO12 "s1-12"
#define ROULETTE_BET_13TO24 "s13-24"
#define ROULETTE_BET_25TO36 "s25-36"
#define ROULETTE_BET_2TO1_FIRST "s1st col"
#define ROULETTE_BET_2TO1_SECOND "s2nd col"
#define ROULETTE_BET_2TO1_THIRD "s3rd col"
#define ROULETTE_BET_BLACK "black"
#define ROULETTE_BET_RED "red"
#define ROULETTE_JACKPOT_AMOUNT 1000

/obj/machinery/roulette
	name = "Roulette Table"
	desc = "A computerized roulette table. Swipe your ID to play or register yourself as owner!"
	icon = 'icons/obj/machines/roulette.dmi'
	icon_state = "idle"
	density = TRUE
	anchored = FALSE
	obj_flags = OBJ_FLAG_ANCHORABLE
	var/static/list/numbers = list(
		"0" = "green",
		"1" = "red", "3" = "red", "5" = "red", "7" = "red", "9" = "red",
		"12" = "red", "14" = "red", "16" = "red", "18" = "red", "19" = "red",
		"21" = "red", "23" = "red", "25" = "red", "27" = "red", "30" = "red",
		"32" = "red", "34" = "red", "36" = "red",
		"2" = "black", "4" = "black", "6" = "black", "8" = "black", "10" = "black",
		"11" = "black", "13" = "black", "15" = "black", "17" = "black", "20" = "black",
		"22" = "black", "24" = "black", "26" = "black", "28" = "black", "29" = "black",
		"31" = "black", "33" = "black", "35" = "black"
	)
	var/chosen_bet_amount = 10
	var/chosen_bet_type = "0"
	var/last_anti_spam = 0
	var/anti_spam_cooldown = 20
	var/obj/item/card/id/my_card
	var/datum/money_account/house_account
	var/playing = FALSE
	var/locked = FALSE
	var/drop_dir = SOUTH
	var/last_spin = 13
	var/last_win = FALSE
	var/last_payout = 0
	var/last_color = null
	var/last_rolled_number = null
	var/last_was_jackpot = FALSE
	var/play_timer_id

/obj/machinery/roulette/Initialize()
	. = ..()
	set_max_health(500)
	update_icon()

/obj/machinery/roulette/Destroy()
	if(play_timer_id)
		deltimer(play_timer_id)
		play_timer_id = null
	my_card = null
	house_account = null
	return ..()

/obj/machinery/roulette/handle_death_change(new_death_state)
	. = ..()
	if(new_death_state)
		prize_theft(0.05)

/obj/machinery/roulette/interface_interact(mob/user)
	if(stat & MAINT)
		return FALSE
	if(!user || !user.client)
		return FALSE
	bet_menu(user)
	return TRUE

/obj/machinery/roulette/proc/bet_menu(mob/user)
	var/list/bet_labels = list(
		"Single number (0-36)",
		"Odd",
		"Even",
		"1-18",
		"19-36",
		"Red",
		"Black",
		"1st dozen (1-12)",
		"2nd dozen (13-24)",
		"3rd dozen (25-36)",
		"1st column",
		"2nd column",
		"3rd column"
	)
	var/choice = tgui_input_list(user, "Choose a bet type", "Roulette", bet_labels)
	if(!choice)
		return FALSE
	switch(choice)
		if("Single number (0-36)")
			var/number = tgui_input_number(user, "Choose a number (0-36)", "Roulette", text2num(chosen_bet_type) || 0, 36, 0)
			if(isnull(number))
				return FALSE
			chosen_bet_type = "[number]"
		if("Odd")
			chosen_bet_type = ROULETTE_BET_ODD
		if("Even")
			chosen_bet_type = ROULETTE_BET_EVEN
		if("1-18")
			chosen_bet_type = ROULETTE_BET_1TO18
		if("19-36")
			chosen_bet_type = ROULETTE_BET_19TO36
		if("Red")
			chosen_bet_type = ROULETTE_BET_RED
		if("Black")
			chosen_bet_type = ROULETTE_BET_BLACK
		if("1st dozen (1-12)")
			chosen_bet_type = ROULETTE_BET_1TO12
		if("2nd dozen (13-24)")
			chosen_bet_type = ROULETTE_BET_13TO24
		if("3rd dozen (25-36)")
			chosen_bet_type = ROULETTE_BET_25TO36
		if("1st column")
			chosen_bet_type = ROULETTE_BET_2TO1_FIRST
		if("2nd column")
			chosen_bet_type = ROULETTE_BET_2TO1_SECOND
		if("3rd column")
			chosen_bet_type = ROULETTE_BET_2TO1_THIRD
	var/amount = tgui_input_number(user, "Choose a bet amount (10-500)", "Roulette", chosen_bet_amount, 500, 10)
	if(!isnull(amount))
		chosen_bet_amount = Clamp(round(amount), 10, 500)
	to_chat(user, SPAN_NOTICE("Bet set to [chosen_bet_amount] credits on [chosen_bet_type]. Swipe your ID card to spin."))
	return TRUE

/obj/machinery/roulette/attackby(obj/item/W, mob/user)
	if(!W)
		return ..()
	var/obj/item/card/id/C = W.GetIdCard()
	if(C)
		if(playing)
			to_chat(user, SPAN_WARNING("\The [src] is already spinning."))
			return TRUE
		if(stat & MAINT || locked)
			to_chat(user, SPAN_NOTICE("The machine appears to be disabled."))
			return TRUE
		var/datum/money_account/player_account = C.associated_account_number ? get_account(C.associated_account_number) : null
		if(!player_account)
			to_chat(user, SPAN_WARNING("That ID card has no linked account."))
			return TRUE
		if(!house_account)
			my_card = C
			link_house_account(player_account, user, null)
			return TRUE
		playsound(src, 'sounds/machines/click.ogg', 50, TRUE)
		return start_play(user, player_account, chosen_bet_type, chosen_bet_amount)
	if(isWrench(W) && user && user.a_intent != I_HURT && !playing)
		wrench_floor_bolts(user)
		return TRUE
	if(isWelder(W) && user && user.a_intent != I_HURT && !playing)
		handle_welder_act(user, W)
		return TRUE
	return ..()

/obj/machinery/roulette/proc/handle_welder_act(mob/user, obj/item/W)
	if(!isWelder(W))
		return FALSE
	var/obj/item/weldingtool/welder = W
	if(!welder.isOn())
		to_chat(user, SPAN_WARNING("\The [W] needs to be lit before working on \the [src]."))
		return TRUE
	if(stat & MAINT)
		to_chat(user, SPAN_NOTICE("You start re-attaching the top section of \the [src]..."))
		if(do_after(user, 3 SECONDS, src, bonus_percentage = 25) && welder.isOn())
			to_chat(user, SPAN_NOTICE("You re-attach the top section of \the [src]."))
			stat &= ~MAINT
			icon_state = "idle"
			update_icon()
	else
		to_chat(user, SPAN_NOTICE("You start welding the top section from \the [src]..."))
		if(do_after(user, 3 SECONDS, src, bonus_percentage = 25) && welder.isOn())
			to_chat(user, SPAN_NOTICE("You removed the top section of \the [src]."))
			stat |= MAINT
			icon_state = "open"
			update_icon()
	return TRUE

/obj/machinery/roulette/proc/link_house_account(datum/money_account/account, mob/user, new_name)
	if(!account)
		return FALSE
	house_account = account
	if(user && user.client)
		var/input_name = tgui_input_text(user, "Name of your roulette wheel", "Roulette Customization", "Roulette Machine", MAX_NAME_LEN)
		if(input_name)
			new_name = input_name
	if(new_name)
		name = new_name
	desc = "Owned by [account.owner_name], draws directly from account #[account.account_number]."
	if(user)
		to_chat(user, SPAN_NOTICE("You link the wheel to your account."))
	update_icon()
	return TRUE

/obj/machinery/roulette/proc/start_play(mob/user, datum/money_account/player_account, bet_type, bet_amount)
	if(playing || locked || stat & MAINT)
		return FALSE
	if(last_anti_spam > world.time)
		return FALSE
	if(!house_account || house_account.suspended)
		if(user)
			to_chat(user, SPAN_WARNING("The roulette table has no active owner account."))
		return FALSE
	if(!player_account || player_account.suspended)
		return FALSE
	if(isnull(bet_type))
		return FALSE
	var/amount = Clamp(round(bet_amount), 10, 500)
	if(player_account.money < amount)
		if(user)
			to_chat(user, SPAN_WARNING("You do not have the funds to play! Lower your bet or get more money."))
		playsound(src, 'sounds/machines/buzz-two.ogg', 30, TRUE)
		return FALSE
	var/potential_payout = amount * get_payout_multiplier(bet_type)
	if(!check_house_funds(potential_payout))
		return FALSE
	last_anti_spam = world.time + anti_spam_cooldown
	chosen_bet_type = bet_type
	chosen_bet_amount = amount
	playing = TRUE
	icon_state = "rolling"
	update_icon()
	playsound(src, 'sounds/machines/chime.ogg', 50, TRUE)
	if(play_timer_id)
		deltimer(play_timer_id)
	play_timer_id = addtimer(CALLBACK(src, PROC_REF(resolve_play), user, player_account, bet_type, amount), 4, TIMER_STOPPABLE)
	return TRUE

/obj/machinery/roulette/proc/resolve_play(mob/user, datum/money_account/player_account, bet_type, bet_amount)
	play_timer_id = null
	playing = FALSE
	play_bet(user, player_account, bet_type, bet_amount)
	update_icon()
	return TRUE

/obj/machinery/roulette/proc/play_bet(mob/user, datum/money_account/player_account, bet_type, bet_amount, rolled_number = null)
	if(!house_account)
		if(user)
			to_chat(user, SPAN_WARNING("This roulette table has no registered owner account."))
		return FALSE
	if(!player_account || player_account.suspended || house_account.suspended)
		return FALSE
	if(isnull(bet_type))
		return FALSE
	var/amount = Clamp(round(bet_amount), 10, 500)
	if(player_account.money < amount)
		if(user)
			to_chat(user, SPAN_WARNING("Insufficient funds for that bet."))
		return FALSE
	var/potential_payout = amount * get_payout_multiplier(bet_type)
	if(!check_house_funds(potential_payout))
		return FALSE
	if(!player_account.transfer(house_account, amount, "Roulette bet"))
		if(user)
			to_chat(user, SPAN_WARNING("The bet transaction failed."))
		return FALSE
	var/rolled = isnull(rolled_number) ? rand(0, 36) : Clamp(round(rolled_number), 0, 36)
	var/is_winner = check_win(bet_type, rolled)
	last_spin = rolled
	last_color = numbers["[rolled]"]
	last_rolled_number = rolled
	last_win = is_winner
	last_payout = 0
	last_was_jackpot = FALSE
	if(is_winner)
		var/payout = min(potential_payout, house_account.money)
		if(payout > 0)
			last_payout = dispense_prize(payout)
		last_was_jackpot = (last_payout >= ROULETTE_JACKPOT_AMOUNT)
		playsound(src, 'sounds/machines/synth_yes.ogg', 50, TRUE)
		visible_message(SPAN_NOTICE("\The [src] announces: The result is [rolled] [last_color]. You have won [last_payout] credits!"))
	else
		playsound(src, 'sounds/machines/synth_no.ogg', 50, TRUE)
		visible_message(SPAN_NOTICE("\The [src] announces: The result is [rolled] [last_color]. You lost!"))
	update_icon()
	return TRUE

/obj/machinery/roulette/proc/get_payout_multiplier(bet_type)
	if(!isnull(text2num(bet_type)))
		return ROULETTE_SINGLES_PAYOUT
	if(bet_type in list(
		ROULETTE_BET_2TO1_FIRST,
		ROULETTE_BET_2TO1_SECOND,
		ROULETTE_BET_2TO1_THIRD,
		ROULETTE_BET_1TO12,
		ROULETTE_BET_13TO24,
		ROULETTE_BET_25TO36
	))
		return ROULETTE_DOZ_COL_PAYOUT
	return ROULETTE_SIMPLE_PAYOUT

/obj/machinery/roulette/proc/dispense_prize(payout)
	if(!payout || payout <= 0 || !house_account)
		return 0
	var/actual = min(payout, house_account.money)
	if(actual <= 0)
		return 0
	var/turf/drop_loc = get_step(src, drop_dir)
	if(!drop_loc)
		drop_loc = get_turf(src)
	if(!drop_loc)
		return 0
	if(!house_account.withdraw(actual, "Roulette payout", "roulette"))
		return 0
	var/obj/item/spacecash/bundle/cash = new /obj/item/spacecash/bundle(drop_loc)
	cash.worth = actual
	cash.update_icon()
	playsound(cash, 'sounds/items/drop/coin.ogg', 40, TRUE)
	return actual

/obj/machinery/roulette/proc/prize_theft(percentage)
	if(locked || !house_account)
		return FALSE
	locked = TRUE
	var/stolen_cash = round(house_account.money * percentage)
	if(stolen_cash > 0)
		dispense_prize(stolen_cash)
	return stolen_cash

/obj/machinery/roulette/proc/check_house_funds(payout)
	if(house_account && house_account.money >= payout)
		return TRUE
	visible_message(SPAN_WARNING("\The [src] reports: The owner account cannot cover the potential prize."))
	playsound(src, 'sounds/machines/buzz-two.ogg', 30, TRUE)
	return FALSE

/obj/machinery/roulette/proc/check_win(bet_type, rolled_number)
	var/actual_bet_number = text2num(bet_type)
	if(!isnull(actual_bet_number))
		return rolled_number == actual_bet_number
	switch(bet_type)
		if(ROULETTE_BET_ODD)
			return IsOdd(rolled_number)
		if(ROULETTE_BET_EVEN)
			return IsEven(rolled_number) && rolled_number != 0
		if(ROULETTE_BET_1TO18)
			return rolled_number >= 1 && rolled_number <= 18
		if(ROULETTE_BET_19TO36)
			return rolled_number > 18
		if(ROULETTE_BET_BLACK)
			return numbers["[rolled_number]"] == "black"
		if(ROULETTE_BET_RED)
			return numbers["[rolled_number]"] == "red"
		if(ROULETTE_BET_1TO12)
			return rolled_number >= 1 && rolled_number <= 12
		if(ROULETTE_BET_13TO24)
			return rolled_number >= 13 && rolled_number <= 24
		if(ROULETTE_BET_25TO36)
			return rolled_number >= 25 && rolled_number <= 36
		if(ROULETTE_BET_2TO1_FIRST)
			return rolled_number in list(1, 4, 7, 10, 13, 16, 19, 22, 25, 28, 31, 34)
		if(ROULETTE_BET_2TO1_SECOND)
			return rolled_number in list(2, 5, 8, 11, 14, 17, 20, 23, 26, 29, 32, 35)
		if(ROULETTE_BET_2TO1_THIRD)
			return rolled_number in list(3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 33, 36)
	return FALSE

/obj/machinery/roulette/on_update_icon()
	cut_overlays()
	if(stat & MAINT)
		icon_state = "open"
		return
	if(playing)
		icon_state = "rolling"
		add_overlay(image(icon, "random_numbers"))
		return
	icon_state = "idle"
	if(!isnull(last_rolled_number) && last_color)
		if(last_was_jackpot)
			add_overlay(image(icon, "jackpot"))
		else
			add_overlay(image(icon, last_color))
		var/numberright = last_rolled_number % 10
		var/numberleft = round((last_rolled_number - numberright) / 10)
		var/shift_amount = 2
		if(numberleft != 0)
			var/image/number1 = image(icon, "[numberleft]")
			number1.pixel_x = -shift_amount
			add_overlay(number1)
		else
			shift_amount = 0
		var/image/number2 = image(icon, "[numberright]")
		number2.pixel_x = shift_amount
		add_overlay(number2)

#undef ROULETTE_SINGLES_PAYOUT
#undef ROULETTE_SIMPLE_PAYOUT
#undef ROULETTE_DOZ_COL_PAYOUT
#undef ROULETTE_BET_ODD
#undef ROULETTE_BET_EVEN
#undef ROULETTE_BET_1TO18
#undef ROULETTE_BET_19TO36
#undef ROULETTE_BET_1TO12
#undef ROULETTE_BET_13TO24
#undef ROULETTE_BET_25TO36
#undef ROULETTE_BET_2TO1_FIRST
#undef ROULETTE_BET_2TO1_SECOND
#undef ROULETTE_BET_2TO1_THIRD
#undef ROULETTE_BET_BLACK
#undef ROULETTE_BET_RED
#undef ROULETTE_JACKPOT_AMOUNT
