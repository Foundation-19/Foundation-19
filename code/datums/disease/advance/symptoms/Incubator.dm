/datum/symptom/incubator
	name = "Incubator"
	desc = "The virus causes the host to incubate a new lifeform inside their body."
	stealth = -4
	resistance = 3
	stage_speed = -5
	transmittable = -3
	level = 8
	severity = 6
	symptom_delay_min = 60
	symptom_delay_max = 120
	base_message_chance = 30
	var/parasite_chance = 2

/datum/symptom/incubator/Activate(datum/disease/advance/A)
	if(!..())
		return
	var/mob/living/carbon/human/H = A.affected_mob
	if(!istype(H))
		return
	if(A.stage < 5)
		if(prob(base_message_chance))
			to_chat(H, SPAN_WARNING(pick(
				"Your stomach feels unsettled.",
				"You feel a strange flutter in your abdomen.",
				"Something shifts uncomfortably inside you.",
			)))
		return
	if(!prob(parasite_chance))
		return
	var/list/parasite_types = list(
		/obj/item/organ/internal/parasite/nerveworm,
		/obj/item/organ/internal/parasite/heartworm,
		/obj/item/organ/internal/parasite/benign_tumour,
	)
	var/list/available_organs = list()
	for(var/organ_tag in list(BP_CHEST, BP_GROIN, BP_L_ARM, BP_R_ARM))
		var/obj/item/organ/external/E = H.get_organ(organ_tag)
		if(E && !E.is_stump() && !BP_IS_ROBOTIC(E))
			available_organs += E
	if(!length(available_organs))
		return
	H.infest_with_parasite(pick(parasite_types), pick(available_organs))
