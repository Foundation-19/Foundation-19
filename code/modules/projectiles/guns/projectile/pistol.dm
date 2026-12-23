/obj/item/gun/projectile/pistol
	icon = 'icons/obj/gun.dmi'
	name = "MK3 Prologue"
	desc = "A somewhat outdated 9mm pistol of the SCP Foundation, based on the Makarov."
	icon_state = "pistol"
	caliber = "9mm"
	silenced = FALSE
	magazine_type = /obj/item/ammo_magazine/scp
	allowed_magazines = /obj/item/ammo_magazine/scp
	accuracy_power = 7
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2, TECH_ESOTERIC = 2)
	fire_delay = 5 //making it pretty shit
	load_method = MAGAZINE
	w_class = ITEM_SIZE_NORMAL
	var/empty_icon = TRUE  //If it should change icon when empty
	var/ammo_indicator = FALSE

/obj/item/gun/projectile/pistol/on_update_icon()
	..()
	if(empty_icon)
		if(ammo_magazine && ammo_magazine.stored_ammo.len)
			icon_state = initial(icon_state)
		else
			icon_state = "[initial(icon_state)]-e"
	if(ammo_indicator)
		if(!ammo_magazine || !LAZYLEN(ammo_magazine.stored_ammo))
			add_overlay(image(icon, "ammo_bad"))
		else if(LAZYLEN(ammo_magazine.stored_ammo) <= 0.5 * ammo_magazine.max_ammo)
			add_overlay(image(icon, "ammo_warn"))
			return
		else
			add_overlay(image(icon, "ammo_ok"))

/obj/item/gun/projectile/pistol/military
	name = "GOC Glock pistol"
	desc = "Standard issue pistol for GOC personnel. Chambered in 10mm."
	magazine_type = /obj/item/ammo_magazine/pistol/double
	allowed_magazines = /obj/item/ammo_magazine/pistol/double
	icon = 'icons/obj/guns/military_pistol.dmi'
	icon_state = "military"
	item_state = "secgundark"
	caliber = "10mm"
	safety_icon = "safety"
	origin_tech = list(TECH_COMBAT = 3, TECH_MATERIAL = 2)
	fire_delay = 7
	ammo_indicator = TRUE

/obj/item/gun/projectile/pistol/military/alt
	name = "surplus pistol"
	desc = "The HelTek Optimus, recalled after demand for it died down due to its infamous usage in many terror strikes across the USA. Some gun shops still sell it a cheap price as surplus, illegaly of course."
	icon = 'icons/obj/guns/military_pistol2.dmi'
	icon_state = "military-alt"
	safety_icon = "safety"
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 2, TECH_ESOTERIC = 8)
	fire_delay = 8

/obj/item/gun/projectile/pistol/sec
	name = "pistol"
	desc = "The NT Mk58 is a cheap, ubiquitous sidearm, produced by a Lockheed Martin subsidiary. Pretty much every military organization uses these to some degree."
	icon = 'icons/obj/guns/pistol.dmi'
	icon_state = "secguncomp"
	safety_icon = "safety"
	magazine_type = /obj/item/ammo_magazine/pistol/rubber
	accuracy = -1
	fire_delay = 6
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)

/obj/item/gun/projectile/pistol/sec/lethal
	magazine_type = /obj/item/ammo_magazine/pistol

/obj/item/gun/projectile/pistol/magnum_pistol
	name = "magnum pistol"
	desc = "The HelTek Magnus, a robust handgun that uses high-caliber ammo."
	icon = 'icons/obj/guns/magnum_pistol.dmi'
	icon_state = "magnum"
	item_state = "magnum"
	safety_icon = "safety"
	force = 9
	caliber = CALIBER_PISTOL_MAGNUM
	fire_delay = 12
	screen_shake = 2
	magazine_type = /obj/item/ammo_magazine/magnum
	allowed_magazines = /obj/item/ammo_magazine/magnum
	mag_insert_sound = 'sounds/weapons/guns/interaction/hpistol_magin.ogg'
	mag_remove_sound = 'sounds/weapons/guns/interaction/hpistol_magout.ogg'
	accuracy = 2
	one_hand_penalty = 2
	bulk = 3
	ammo_indicator = TRUE

/obj/item/gun/projectile/pistol/throwback
	name = "pistol"
	desc = "A product of one of thousands of illegal workshops from around Eastern Europe. These guns are usually found in hands of terrorists and criminals."
	icon = 'icons/obj/guns/pistol_throwback.dmi'
	icon_state = "pistol1"
	magazine_type = /obj/item/ammo_magazine/pistol/throwback
	accuracy_power = 5
	one_hand_penalty = 2
	fire_delay = 7
	caliber = CALIBER_PISTOL_ANTIQUE
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)
	var/base_icon = "pistol1"

/obj/item/gun/projectile/pistol/throwback/Initialize()
	. = ..()
	base_icon = "pistol[rand(1,4)]"
	update_icon()

/obj/item/gun/projectile/pistol/throwback/on_update_icon()
	..()
	if(ammo_magazine && ammo_magazine.stored_ammo.len)
		icon_state = base_icon
	else
		icon_state = "[base_icon]-e"

/obj/item/gun/projectile/pistol/gyropistol
	name = "gyrojet pistol"
	desc = "A bulky pistol designed to fire self propelled rounds."
	icon = 'icons/obj/guns/gyropistol.dmi'
	icon_state = "gyropistol"
	max_shells = 8
	caliber = CALIBER_GYROJET
	origin_tech = list(TECH_COMBAT = 3)
	magazine_type = /obj/item/ammo_magazine/gyrojet
	allowed_magazines = /obj/item/ammo_magazine/gyrojet
	handle_casings = CLEAR_CASINGS	//the projectile is the casing
	fire_delay = 25
	auto_eject = 1
	auto_eject_sound = 'sounds/weapons/smg_empty_alarm.ogg'
	mag_insert_sound = 'sounds/weapons/guns/interaction/hpistol_magin.ogg'
	mag_remove_sound = 'sounds/weapons/guns/interaction/hpistol_magout.ogg'
	empty_icon = FALSE

/obj/item/gun/projectile/pistol/gyropistol/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "gyropistolloaded"
	else
		icon_state = "gyropistol"

/obj/item/gun/projectile/pistol/holdout
	name = "holdout pistol"
	desc = "The Lumoco Arms P3 Whisper. A small, easily concealable gun."
	icon = 'icons/obj/guns/holdout_pistol.dmi'
	icon_state = "pistol"
	item_state = null
	w_class = ITEM_SIZE_SMALL
	caliber = CALIBER_PISTOL_SMALL
	fire_delay = 4
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2, TECH_ESOTERIC = 2)
	magazine_type = /obj/item/ammo_magazine/pistol/small
	allowed_magazines = /obj/item/ammo_magazine/pistol/small
	var/obj/item/silencer/silencer
	item_flags = ITEM_FLAG_CAN_HIDE_IN_SHOES

/obj/item/gun/projectile/pistol/holdout/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		if(silenced)
			if(user.l_hand != src && user.r_hand != src)
				..()
				return
			if (silencer)
				to_chat(user, SPAN_NOTICE("You unscrew \the [silencer] from \the [src]."))
				user.put_in_hands(silencer)
				silencer = null
			silenced = FALSE
			w_class = initial(w_class)
			update_icon()
			return
	..()

/obj/item/gun/projectile/pistol/holdout/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/silencer))
		if(user.l_hand != src && user.r_hand != src)	//if we're not in his hands
			to_chat(user, SPAN_WARNING("You'll need \the [src] in your hands to do that."))
			return
		if (silenced)
			to_chat(user, SPAN_WARNING("\The [src] is already silenced."))
			return
		if(!user.unEquip(I, src))
			return//put the silencer into the gun
		to_chat(user, SPAN_NOTICE("You screw \the [I] onto \the [src]."))
		silenced = TRUE
		silencer = I
		w_class = ITEM_SIZE_NORMAL
		update_icon()
		return
	..()

/obj/item/gun/projectile/pistol/holdout/on_update_icon()
	..()
	if(silenced)
		icon_state = "pistol-silencer"
	else
		icon_state = "pistol"
	if(!(ammo_magazine && ammo_magazine.stored_ammo.len))
		icon_state = "[icon_state]-e"

/obj/item/silencer
	name = "silencer"
	desc = "A silencer."
	icon = 'icons/obj/guns/holdout_pistol.dmi'
	icon_state = "silencer"
	w_class = ITEM_SIZE_SMALL

/obj/item/gun/projectile/pistol/fsp17
	name = "FSP-17"
	desc = "An older-generation Foundation service pistol formerly issued to security personnel across Foundation facilities. Known for its simple construction \
		and dependable operation, the FSP-17 remained in service for many years before being phased out in favor of more modern weaponry. Although no longer in \
		active production, substantial quantities remain in Foundation storage as surplus and reserve equipment. Chambered in 9x19mm."
	icon = 'icons/obj/gun.dmi'
	icon_state = "fsp17"
	item_state = "fsp"
	caliber = CALIBER_9MM
	magazine_type = /obj/item/ammo_magazine/fsp17
	allowed_magazines = list(/obj/item/ammo_magazine/fsp17, /obj/item/ammo_magazine/fsp17/rubber, /obj/item/ammo_magazine/fsp17/ap, /obj/item/ammo_magazine/fsp17/hp)
	accuracy = -0.4
	randomized_fire_sound = FALSE
	pickup_sound = 'sounds/items/equip/FSP_equip.ogg'
	fire_sound = 'sounds/weapons/gunshot/FSP.ogg'
	fire_delay = 4
	origin_tech = list(TECH_COMBAT = 1, TECH_MATERIAL = 1)

/obj/item/gun/projectile/pistol/fsp17/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "[initial(icon_state)][length(ammo_magazine.stored_ammo) ? "" : "-0"]"
	else
		icon_state = "[initial(icon_state)]-empty"

/obj/item/gun/projectile/pistol/fsp17/rubber
	magazine_type = /obj/item/ammo_magazine/fsp17/rubber

/obj/item/gun/projectile/pistol/fsp52
	name = "FSP-52"
	desc = "The modern successor to the aging FSP-17, the FSP-52 is a redesigned service pistol intended to meet the demands of contemporary Foundation \
		security operations. Featuring improved ergonomics, updated internal mechanisms, and support for modern tactical attachments, it offers greater \
		versatility and reliability than its predecessor. It has since become the standard sidearm across Foundation security detachments, this comes \
		with a heavy underbarrel laser attachment. Chambered in 9x25mm."
	icon = 'icons/obj/gun.dmi'
	icon_state = "fsp52"
	item_state = "fsp"
	caliber = CALIBER_9MM_NEW
	magazine_type = /obj/item/ammo_magazine/fsp52
	allowed_magazines = list(/obj/item/ammo_magazine/fsp52, /obj/item/ammo_magazine/fsp52/rubber, /obj/item/ammo_magazine/fsp52/ap, /obj/item/ammo_magazine/fsp52/hp)
	accuracy = 0
	randomized_fire_sound = FALSE
	pickup_sound = 'sounds/items/equip/FSP_equip.ogg'
	fire_sound = 'sounds/weapons/gunshot/FSP.ogg'
	fire_delay = 2
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 1)

/obj/item/gun/projectile/pistol/fsp52/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "[initial(icon_state)][length(ammo_magazine.stored_ammo) ? "" : "-0"]"
	else
		icon_state = "[initial(icon_state)]-empty"

/obj/item/gun/projectile/pistol/fsp52/rubber
	magazine_type = /obj/item/ammo_magazine/fsp52/rubber

/obj/item/gun/projectile/pistol/fcp14
	name = "FCP-14"
	desc = "A specialized suppressed sidearm developed for Foundation personnel assigned to covert operations and discreet field deployments. The FCP-14 is \
		designed around a compact, subdued profile, incorporating an integrated suppression system and a lightweight construction intended to minimize its \
		visual and acoustic signature. Unlike standard Foundation service pistols, the weapon is issued exclusively to authorized covert operatives, \
		intelligence personnel, and specialized field teams. Its limited distribution and specialized purpose have made it a relatively uncommon sight outside \
		of classified Foundation operations. Chambered in .45 ACP."
	icon = 'icons/obj/gun_wide.dmi'
	icon_state = "fcp14"
	item_state = "fsp"
	caliber = CALIBER_45
	magazine_type = /obj/item/ammo_magazine/fcp14
	allowed_magazines = list(/obj/item/ammo_magazine/fcp14, /obj/item/ammo_magazine/fcp14/rubber, /obj/item/ammo_magazine/fcp14/ap, /obj/item/ammo_magazine/fcp14/hp)
	accuracy = -0.5
	randomized_fire_sound = FALSE
	pickup_sound = 'sounds/items/equip/FSP_equip.ogg'
	fire_sound = 'sounds/weapons/gunshot/FCP.ogg'
	fire_delay = 3
	origin_tech = list(TECH_COMBAT = 4, TECH_MATERIAL = 2)

/obj/item/gun/projectile/pistol/fcp14/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "[initial(icon_state)][length(ammo_magazine.stored_ammo) ? "" : "-0"]"
	else
		icon_state = "[initial(icon_state)]-empty"

/obj/item/gun/projectile/pistol/fcp14/rubber
	magazine_type = /obj/item/ammo_magazine/fcp14/rubber

/obj/item/gun/projectile/pistol/vostok11
	name = "Vostok-11"
	desc = "An aging semi-automatic service pistol of foreign manufacture, the Vostok-11 is a relatively simple and inexpensive handgun originally designed \
		or military and police use. Its compact construction, uncomplicated operating mechanism, and modest dimensions have made it a common sight among \
		civilian owners, private security groups, and poorly equipped armed organizations. Though considerably outdated by modern standards, its straightforward \
		design and widespread availability have allowed it to remain in circulation long after newer pistols have replaced it in official service. Chambered in .380 ACP."
	icon = 'icons/obj/gun.dmi'
	icon_state = "vostok11"
	item_state = "fsp"
	caliber = CALIBER_380
	magazine_type = /obj/item/ammo_magazine/vostok11
	allowed_magazines = list(/obj/item/ammo_magazine/vostok11, /obj/item/ammo_magazine/vostok11/rubber, /obj/item/ammo_magazine/vostok11/ap, /obj/item/ammo_magazine/vostok11/hp)
	accuracy = -1
	randomized_fire_sound = FALSE
	pickup_sound = 'sounds/items/equip/FSP_equip.ogg'
	fire_sound = 'sounds/weapons/gunshot/FCP.ogg'
	fire_delay = 3.5
	origin_tech = list(TECH_COMBAT = 2, TECH_MATERIAL = 2)

/obj/item/gun/projectile/pistol/vostok11/on_update_icon()
	..()
	if(ammo_magazine)
		icon_state = "[initial(icon_state)][length(ammo_magazine.stored_ammo) ? "" : "-0"]"
	else
		icon_state = "[initial(icon_state)]-empty"

/obj/item/gun/projectile/pistol/vostok11/rubber
	magazine_type = /obj/item/ammo_magazine/vostok11/rubber

/obj/item/gun/projectile/pistol/vostok11/hollow_point
	magazine_type = /obj/item/ammo_magazine/vostok11/hp

/obj/item/gun/projectile/pistol/vostok11/armor_piercing
	magazine_type = /obj/item/ammo_magazine/vostok11/ap
