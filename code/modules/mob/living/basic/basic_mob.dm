/mob/living/simple_animal/basic
	ai_holder_type = null
	ai_controller_type = /datum/ai_controller/wanderer
	icon = 'icons/mob/simple_animal/animal.dmi'
	health = 20
	maxHealth = 20

/mob/living/simple_animal/basic/controller_demo
	name = "controller test construct"
	desc = "A test construct driven by the behavior-tree AI controller rather than ai_holder."
	icon = 'icons/mob/simple_animal/critter.dmi'
	icon_state = "otherthing"
	icon_living = "otherthing"
	icon_dead = "otherthing-dead"
	health = 100
	maxHealth = 100
	natural_weapon = /obj/item/natural_weapon/bite/strong
	faction = "hostile"
	ai_controller_type = /datum/ai_controller/basic_hostile

/mob/living/simple_animal/basic/controller_demo_prey
	name = "controller test prey"
	desc = "A test prey construct that flees nearby hostiles using the behavior-tree AI controller."
	icon = 'icons/mob/simple_animal/critter.dmi'
	icon_state = "otherthing"
	icon_living = "otherthing"
	icon_dead = "otherthing-dead"
	health = 30
	maxHealth = 30
	faction = "prey"
	ai_controller_type = /datum/ai_controller/basic_skittish

/mob/living/simple_animal/basic/controller_demo_coward
	name = "controller test coward"
	desc = "A test construct that fights while healthy and flees when badly hurt."
	icon = 'icons/mob/simple_animal/critter.dmi'
	icon_state = "otherthing"
	icon_living = "otherthing"
	icon_dead = "otherthing-dead"
	health = 60
	maxHealth = 60
	natural_weapon = /obj/item/natural_weapon/bite
	faction = "hostile"
	ai_controller_type = /datum/ai_controller/basic_coward

/mob/living/simple_animal/basic/controller_demo_guard
	name = "controller test guard"
	desc = "A test construct that guards its post and returns to it after chasing threats."
	icon = 'icons/mob/simple_animal/critter.dmi'
	icon_state = "otherthing"
	icon_living = "otherthing"
	icon_dead = "otherthing-dead"
	health = 80
	maxHealth = 80
	natural_weapon = /obj/item/natural_weapon/bite/strong
	faction = "hostile"
	ai_controller_type = /datum/ai_controller/basic_guard

/mob/living/simple_animal/basic/controller_demo_retaliate
	name = "controller test sentry"
	desc = "A test construct that only fights back when attacked, then returns to idling."
	icon = 'icons/mob/simple_animal/critter.dmi'
	icon_state = "otherthing"
	icon_living = "otherthing"
	icon_dead = "otherthing-dead"
	health = 70
	maxHealth = 70
	natural_weapon = /obj/item/natural_weapon/bite
	faction = "hostile"
	ai_controller_type = /datum/ai_controller/basic_retaliate
