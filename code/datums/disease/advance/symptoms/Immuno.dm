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

/datum/symptom/immuno/proc/start_organ_rejection(mob/living/carbon/human/H, organ_tag)
	var/obj/item/organ/O = H.internal_organs_by_name[organ_tag]
	if(!O || O.rejecting || BP_IS_ROBOTIC(O))
		return FALSE
	O.rejecting = 1
	return TRUE

/datum/symptom/immuno/Activate(datum/disease/advance/A)
	if(!..())
		return
	var/mob/living/carbon/human/H = A.affected_mob
	if(!istype(H))
		return

	switch(A.stage)
		if(2)
			start_organ_rejection(H, BP_STOMACH)
			start_organ_rejection(H, BP_APPENDIX)
		if(3)
			start_organ_rejection(H, BP_KIDNEYS)
		if(4)
			if(prob(5))
				start_organ_rejection(H, BP_HEART)
			if(prob(5))
				start_organ_rejection(H, BP_LUNGS)
		if(5)
			if(prob(20))
				start_organ_rejection(H, BP_HEART)
			if(prob(20))
				start_organ_rejection(H, BP_LUNGS)
