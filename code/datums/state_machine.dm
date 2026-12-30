/// List and procs for caching state machine instances.
GLOBAL_LIST_INIT(state_machines, list())

/proc/get_state_machine(datum/holder, base_type)
	if(istype(holder) && base_type && holder.has_state_machine)
		var/list/machines = GLOB.state_machines[REF(holder)]
		return islist(machines) && machines[base_type]

/proc/add_state_machine(datum/holder, base_type, fsm_type)
	if(istype(holder) && base_type)
		var/holder_ref = REF(holder)
		var/list/machines = GLOB.state_machines[holder_ref]
		if(!islist(machines))
			machines = list()
			GLOB.state_machines[holder_ref] = machines
		if(!machines[base_type])
			if(!fsm_type)
				fsm_type = base_type
			var/datum/state_machine/machine = new fsm_type(holder)
			machines[base_type] = machine
			holder.has_state_machine = TRUE
			return machine

/proc/remove_state_machine(datum/holder, base_type)
	if(istype(holder) && base_type && holder.has_state_machine)
		var/holder_ref = REF(holder)
		var/list/machines = GLOB.state_machines[holder_ref]
		if(length(machines))
			machines -= base_type
			if(!length(machines))
				GLOB.state_machines -= holder_ref
				holder.has_state_machine = FALSE
			return TRUE
	return FALSE

// An individual state, defined as a decl so state definitions are shared.
// On a directed graph, these would be the nodes themselves, connected to each other by unidirectional arrows.
/decl/state
	// Transition decl types, which get turned into refs to those types.
	// Note that the order DOES matter, as decls earlier in the list have higher priority
	// if more than one becomes 'open'.
	var/list/transitions = null

/decl/state/Initialize()
	. = ..()
	for(var/i in 1 to LAZYLEN(transitions))
		var/decl/state_transition/new_transition = GET_DECL(transitions[i])
		new_transition.from += src
		transitions[i] = new_transition

// Returns a list of transitions that a FSM could switch to.
// Note that `holder` is NOT the FSM, but instead the thing the FSM is attached to.
/decl/state/proc/get_open_transitions(datum/holder)
	for(var/decl/state_transition/transition as anything in transitions)
		if(transition.is_open(holder))
			LAZYADD(., transition)

// Stub for child states to modify the holder when switched to.
// Again, `holder` is not the FSM.
/decl/state/proc/entered_state(datum/holder)
	return

// Another stub for when leaving a state.
/decl/state/proc/exited_state(datum/holder)
	return

// Used to connect states together so the FSM knows what state to switch to, and on what conditions.
// On a directed graph, these would be the arrows connecting the nodes representing states.
/decl/state_transition
	var/list/from = null
	var/decl/state/target = null

// Called by one or more state decls acting as nodes in a directed graph.
/decl/state_transition/Initialize()
	. = ..()
	LAZYINITLIST(from)
	if(ispath(target))
		target = GET_DECL(target)

// Tells the FSM if it should or should not be allowed to transfer to the target state.
/decl/state_transition/proc/is_open(datum/holder)
	return FALSE

// This contains the current state of the FSM and should be held by whatever the FSM is controlling.
// Unlike the individual states and their transitions, the state machine objects are not decls.
/datum/state_machine
	var/weakref/holder_ref
	var/base_type = /datum/state_machine
	var/expected_type = /datum
	var/decl/state/current_state = null // Acts both as a ref to the current state and holds which state it will default to on init.

/datum/state_machine/New(datum/_holder)
	..()
	if(!istype(_holder))
		stack_trace("Non-datum holder supplied to [type] New().")
	else
		holder_ref = weakref(_holder)
	set_state(current_state)

/datum/state_machine/Destroy()
	current_state = null
	return ..()

// Resets back to our initial state.
/datum/state_machine/proc/reset()
	var/datum/holder_instance = get_holder()
	if(istype(current_state))
		current_state.exited_state(holder_instance)
	current_state = initial(current_state)
	if(ispath(current_state, /decl/state))
		current_state = GET_DECL(current_state)
		current_state.entered_state(holder_instance)
	else
		current_state = null
	return current_state

// Retrieve and validate our holder instance from the cached weakref.
/datum/state_machine/proc/get_holder()
	var/datum/holder = holder_ref?.resolve()
	if(istype(holder) && !QDELETED(holder))
		return holder

// Makes the FSM enter a new state, if it can, based on its current state, that state's transitions, and the holder's status.
// Call it in the holder's `Process()`, or whenever you need to.
/datum/state_machine/proc/evaluate()
	var/datum/holder_instance = get_holder()
	if(!istype(current_state))
		return
	var/list/options = current_state.get_open_transitions(holder_instance)
	if(LAZYLEN(options))
		var/decl/state_transition/choice = choose_transition(options)
		handle_next_transition(holder_instance, choice)

// Decides which transition to walk into, to the next state.
// By default it chooses the first one on the list.
/datum/state_machine/proc/choose_transition(list/valid_transitions)
	return valid_transitions[1]

/// Handles changing the state, based on the state_transition chosen in `evaluate()`.
/datum/state_machine/proc/handle_next_transition(datum/holder_instance, decl/state_transition/chosen_transition)
	current_state.exited_state(holder_instance)
	current_state = chosen_transition.target
	current_state.entered_state(holder_instance)

// Forces the FSM to switch to a specific state, no matter what.
// Use responsibly.
/datum/state_machine/proc/set_state(new_state_type)
	var/datum/holder_instance = get_holder()
	if(istype(current_state))
		current_state.exited_state(holder_instance)
	if(ispath(new_state_type))
		current_state = GET_DECL(new_state_type)
	else // need to include null here, so we can't do an istype
		current_state = new_state_type
	if(istype(current_state))
		current_state.entered_state(holder_instance)
		return current_state
