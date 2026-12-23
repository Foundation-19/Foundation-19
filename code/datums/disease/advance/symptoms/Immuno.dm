/datum/symptom/immuno
	name = "Immunological Rejection"
	desc = "The virus causes the host's immune system to reject its own organs."
	stealth = -1
	resistance = 3
	stage_speed = -2
	transmittable = -1
	level = 8
	severity = 6
	symptom_delay_min = 30
	symptom_delay_max = 45

/datum/symptom/immuno/proc/reject_organ(mob/living/carbon/human/H, organ_tag, damage)
	var/obj/item/organ/internal/O = H.internal_organs_by_name[organ_tag]
	if(!O || BP_IS_ROBOTIC(O))
		return
	O.germ_level += rand(1, 3)
	O.take_internal_damage(damage, silent = TRUE)

/datum/symptom/immuno/Activate(datum/disease/advance/A)
	if(!..())
		return
	var/mob/living/carbon/human/H = A.affected_mob
	if(!istype(H) || A.stage < 2)
		return
	reject_organ(H, BP_STOMACH, 1)
	reject_organ(H, BP_APPENDIX, 1)
	if(A.stage >= 3)
		reject_organ(H, BP_KIDNEYS, 1)
	if(A.stage >= 4)
		var/vital_chance = A.stage >= 5 ? 20 : 5
		if(prob(vital_chance))
			reject_organ(H, BP_HEART, 0.5)
		if(prob(vital_chance))
			reject_organ(H, BP_LUNGS, 0.5)
