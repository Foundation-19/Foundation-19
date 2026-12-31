#define ENFORCER_DEBTOR_COUNT 2

GLOBAL_DATUM_INIT(enforcers, /datum/antagonist/enforcer, new)

/datum/antagonist/enforcer
	id = MODE_ENFORCER
	role_text = "Enforcer"
	role_text_plural = "Enforcers"
	antaghud_indicator = "hud_renegade"
	whitelisted_jobs = list(/datum/job/classd)
	flags = ANTAG_RANDSPAWN | ANTAG_VOTABLE
	skill_setter = null
	hard_cap = 1
	hard_cap_round = 1
	initial_spawn_target = 1
	antag_text = "You are a semi-tagonist! While you have goals of your own, you aren't inherently an opposing force of your own. \
		Further RP and try to make sure other players have <i>fun</i>! \
		Leaning on a debtor is fine; killing or maiming one over a debt is not. \
		If you are confused or at a loss, always adminhelp, and before taking extreme actions, please try to also contact the administration! \
		Think through your actions and make the roleplay immersive! \
		<b>Please remember all rules aside from those without explicit exceptions apply to you.</b>"
	welcome_text = "You are an Enforcer! Other D-class owe you from deals made before this shift. \
		Collect what you're owed, by persuasion or pressure, and keep your reputation in the cells."

/datum/antagonist/enforcer/create_objectives(datum/mind/enforcer_mind)
	if(!..())
		return

	var/list/debtors = list()
	for(var/i in 1 to ENFORCER_DEBTOR_COUNT)
		var/datum/objective/dclass_target/debt/debt_objective = new
		debt_objective.owner = enforcer_mind
		if(!debt_objective.find_target(debtors))
			qdel(debt_objective)
			break
		debtors += debt_objective.target
		enforcer_mind.objectives += debt_objective
		debt_objective.notify_debtor()

	if(!length(debtors))
		// Nobody is left to owe anything, so the enforcer still gets a goal.
		var/datum/objective/survive/survive_objective = new
		survive_objective.owner = enforcer_mind
		enforcer_mind.objectives += survive_objective

#undef ENFORCER_DEBTOR_COUNT
