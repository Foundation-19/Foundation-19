

#define FORENSIC_TYPE_FINGERPRINT "fingerprint"
#define FORENSIC_TYPE_DNA "dna"
#define FORENSIC_TYPE_ANOMALY "anomaly"
#define FORENSIC_TYPE_TRACE "trace"

#define FORENSIC_SCAN_TIER_BASIC 1
#define FORENSIC_SCAN_TIER_ADVANCED 2
#define FORENSIC_SCAN_TIER_EXPERIMENTAL 3

/datum/forensic_holder
	var/list/fingerprints
	var/list/dna_samples
	var/list/anomaly_evidence
	var/list/trace_evidence
	var/list/fibers
	var/list/hiddenprints
	var/atom/owner

/datum/forensic_holder/New(atom/owner)
	src.owner = owner

/datum/forensic_holder/Destroy()
	owner = null
	return ..()

/datum/forensic_holder/proc/add_fingerprint(mob/M)
	if(!isliving(M) || !M.ckey)
		return
	LAZYINITLIST(fingerprints)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		fingerprints[H.ckey] = H.real_name
		add_fibers(H)
	else if(iscarbon(M) && !ishuman(M))
		fingerprints["unknown_carbon_[M.ckey]"] = "unknown_carbon"
	add_hiddenprint(M)

/datum/forensic_holder/proc/add_dna(mob/living/carbon/M)
	if(!istype(M) || !M.dna)
		return
	LAZYINITLIST(dna_samples)
	dna_samples[M.dna.unique_enzymes] = M.real_name

/datum/forensic_holder/proc/add_anomaly(evidence_type, strength, source_id)
	LAZYINITLIST(anomaly_evidence)
	anomaly_evidence += list(list("type" = evidence_type, "strength" = strength, "source_id" = source_id, "time" = world.time))

/datum/forensic_holder/proc/add_trace(evidence_type, details)
	LAZYINITLIST(trace_evidence)
	trace_evidence += list(list("type" = evidence_type, "details" = details, "time" = world.time))

/datum/forensic_holder/proc/add_fiber(fibertext)
	if(!fibertext)
		return
	LAZYINITLIST(fibers)
	fibers[fibertext] = fibertext

/datum/forensic_holder/proc/add_fiber_list(list/fibers_to_add)
	if(!length(fibers_to_add))
		return
	LAZYINITLIST(fibers)
	for(var/fiber in fibers_to_add)
		var/fiber_text = fibers_to_add[fiber] ? fibers_to_add[fiber] : fiber
		fibers[fiber_text] = fiber_text

/datum/forensic_holder/proc/add_fibers(mob/living/carbon/human/suspect)
	if(!istype(suspect))
		return
	var/item_multiplier = istype(owner, /obj/item) ? 1.2 : 1
	var/suit_coverage = 0
	if(istype(suspect.wear_suit, /obj/item/clothing))
		var/obj/item/clothing/C = suspect.wear_suit
		if(prob(10 * item_multiplier))
			add_fiber("Material from \a [C].")
		suit_coverage = C.body_parts_covered
	if(istype(suspect.w_uniform, /obj/item/clothing) && (suspect.w_uniform.body_parts_covered & ~suit_coverage))
		var/obj/item/clothing/C = suspect.w_uniform
		if(prob(15 * item_multiplier))
			add_fiber("Fibers from \a [C].")
	if(istype(suspect.gloves, /obj/item/clothing) && (suspect.gloves.body_parts_covered & ~suit_coverage))
		var/obj/item/clothing/C = suspect.gloves
		if(prob(20 * item_multiplier))
			add_fiber("Material from a pair of [C.name].")

/datum/forensic_holder/proc/add_hiddenprint(mob/suspect)
	if(!isliving(suspect) || !suspect.key)
		return
	LAZYINITLIST(hiddenprints)
	var/has_gloves = ""
	if(ishuman(suspect))
		var/mob/living/carbon/human/H = suspect
		if(H.gloves)
			has_gloves = " (gloves)"
	var/stamp = "[station_time_timestamp()] / [time_stamp()]"
	var/real_name = suspect.real_name ? suspect.real_name : suspect.name
	var/entry = "Real name: [real_name][has_gloves]; Key: [suspect.key]; Ckey: [suspect.ckey]"
	var/ckey_key = suspect.ckey ? suspect.ckey : suspect.key
	if(!hiddenprints[ckey_key])
		hiddenprints[ckey_key] = "First: \[[stamp]\] [entry]"
	else
		var/last_pos = findtext(hiddenprints[ckey_key], "\nLast: ")
		if(last_pos)
			hiddenprints[ckey_key] = copytext(hiddenprints[ckey_key], 1, last_pos)
		hiddenprints[ckey_key] += "\nLast: \[[stamp]\] [entry]"
	if(owner)
		owner.fingerprintslast = suspect.ckey

/datum/forensic_holder/proc/add_hiddenprint_list(list/hiddenprints_to_add)
	if(!length(hiddenprints_to_add))
		return
	LAZYINITLIST(hiddenprints)
	for(var/hidden_print in hiddenprints_to_add)
		var/print_value = hiddenprints_to_add[hidden_print] ? hiddenprints_to_add[hidden_print] : hidden_print
		hiddenprints[hidden_print] = print_value

/datum/forensic_holder/proc/clean()
	LAZYNULL(fingerprints)
	LAZYNULL(dna_samples)
	LAZYNULL(anomaly_evidence)
	LAZYNULL(trace_evidence)
	LAZYNULL(fibers)

// Atom-side convenience hooks. NOTE: the is_blind-style macro trap does
// not apply here (no function-like macro name collisions).
/atom/var/datum/forensic_holder/forensic_holder

/atom/proc/ensure_forensic_holder()
	if(!forensic_holder)
		forensic_holder = new(src)
	return forensic_holder

/atom/proc/add_forensic_fingerprint(mob/M)
	ensure_forensic_holder()
	forensic_holder.add_fingerprint(M)

/atom/proc/add_forensic_dna(mob/living/carbon/M)
	ensure_forensic_holder()
	forensic_holder.add_dna(M)

/atom/proc/add_forensic_anomaly(evidence_type, strength, source_id)
	ensure_forensic_holder()
	forensic_holder.add_anomaly(evidence_type, strength, source_id)

/atom/proc/add_forensic_trace(evidence_type, details)
	ensure_forensic_holder()
	forensic_holder.add_trace(evidence_type, details)

/atom/proc/add_forensic_fiber(fibertext)
	if(!fibertext)
		return
	ensure_forensic_holder()
	forensic_holder.add_fiber(fibertext)

/atom/proc/add_forensic_fiber_list(list/fibers_to_add)
	if(!length(fibers_to_add))
		return
	ensure_forensic_holder()
	forensic_holder.add_fiber_list(fibers_to_add)

/atom/proc/add_forensic_fibers(mob/living/carbon/human/M)
	if(!istype(M))
		return
	ensure_forensic_holder()
	forensic_holder.add_fibers(M)

/atom/proc/add_forensic_hiddenprint(mob/M)
	if(!isliving(M) && !ismob(M))
		return
	ensure_forensic_holder()
	forensic_holder.add_hiddenprint(M)

/atom/proc/add_forensic_hiddenprint_list(list/hiddenprints_to_add)
	if(!length(hiddenprints_to_add))
		return
	ensure_forensic_holder()
	forensic_holder.add_hiddenprint_list(hiddenprints_to_add)

/atom/proc/clean_forensic()
	if(forensic_holder)
		forensic_holder.clean()

/atom/proc/sync_legacy_forensics()
	var/found_any = FALSE
	if(LAZYLEN(suit_fibers))
		add_forensic_fiber_list(suit_fibers)
		found_any = TRUE
	if(LAZYLEN(fingerprintshidden))
		add_forensic_hiddenprint_list(fingerprintshidden)
		found_any = TRUE
	if(LAZYLEN(fingerprints))
		ensure_forensic_holder()
		LAZYINITLIST(forensic_holder.fingerprints)
		for(var/full_print in fingerprints)
			var/print_value = fingerprints[full_print] ? fingerprints[full_print] : full_print
			forensic_holder.fingerprints[full_print] = print_value
		found_any = TRUE
	if(LAZYLEN(blood_DNA))
		ensure_forensic_holder()
		LAZYINITLIST(forensic_holder.dna_samples)
		for(var/blood_key in blood_DNA)
			var/blood_value = blood_DNA[blood_key] ? blood_DNA[blood_key] : blood_key
			forensic_holder.dna_samples[blood_key] = blood_value
		found_any = TRUE
	return found_any

/datum/forensic_scan_result
	var/target_name
	var/scan_tier
	var/list/fingerprints_found
	var/list/dna_found
	var/list/anomalies_found
	var/list/traces_found
	var/list/fibers_found
	var/list/hiddenprints_found

/datum/forensic_scan_result/New(atom/target, tier, datum/forensic_holder/holder)
	target_name = target.name
	scan_tier = tier
	if(holder)
		fingerprints_found = holder.fingerprints ? holder.fingerprints.Copy() : null
		dna_found = holder.dna_samples ? holder.dna_samples.Copy() : null
		anomalies_found = holder.anomaly_evidence ? holder.anomaly_evidence.Copy() : null
		traces_found = holder.trace_evidence ? holder.trace_evidence.Copy() : null
		fibers_found = holder.fibers ? holder.fibers.Copy() : null
		hiddenprints_found = holder.hiddenprints ? holder.hiddenprints.Copy() : null

/datum/forensic_scan_result/proc/format_output(mob/user = null)
	var/list/report = list()
	report += SPAN_NOTICE("<b>Forensic Scan Report -- [target_name]</b>")
	switch(scan_tier)
		if(FORENSIC_SCAN_TIER_BASIC)
			if(LAZYLEN(fingerprints_found))
				report += SPAN_NOTICE("Trace evidence detected: Fingerprints present.")
			else if(LAZYLEN(fibers_found))
				report += SPAN_NOTICE("Trace evidence detected: Fibers present.")
			else if(LAZYLEN(dna_found))
				report += SPAN_NOTICE("Trace evidence detected: DNA present.")
			else if(LAZYLEN(anomalies_found))
				report += SPAN_NOTICE("Trace evidence detected: Anomalous residue present.")
			else if(LAZYLEN(traces_found))
				report += SPAN_NOTICE("Trace evidence detected: Material traces present.")
			else
				report += SPAN_NOTICE("No trace evidence detected.")
		if(FORENSIC_SCAN_TIER_ADVANCED)
			if(LAZYLEN(fingerprints_found))
				report += SPAN_NOTICE("Fingerprints: [length(fingerprints_found)] print(s) found.")
			else
				report += SPAN_NOTICE("Fingerprints: None detected.")
			if(LAZYLEN(fibers_found))
				report += SPAN_NOTICE("Fibers: [length(fibers_found)] sample(s) found.")
			else
				report += SPAN_NOTICE("Fibers: None detected.")
			if(LAZYLEN(dna_found))
				report += SPAN_NOTICE("DNA: [length(dna_found)] sample(s) found.")
			else
				report += SPAN_NOTICE("DNA: None detected.")
			if(LAZYLEN(anomalies_found))
				report += SPAN_WARNING("Anomalous residue: [length(anomalies_found)] source(s) detected.")
			else
				report += SPAN_NOTICE("Anomalous residue: None detected.")
			if(LAZYLEN(traces_found))
				report += SPAN_NOTICE("Trace evidence: [length(traces_found)] trace(s) found.")
			else
				report += SPAN_NOTICE("Trace evidence: None detected.")
		if(FORENSIC_SCAN_TIER_EXPERIMENTAL)
			if(LAZYLEN(fingerprints_found))
				report += SPAN_NOTICE("<b>Fingerprints:</b>")
				for(var/key in fingerprints_found)
					report += SPAN_NOTICE("  - [fingerprints_found[key]] ([key])")
			else
				report += SPAN_NOTICE("Fingerprints: None detected.")
			if(LAZYLEN(fibers_found))
				report += SPAN_NOTICE("<b>Fibers:</b>")
				for(var/fiber in fibers_found)
					report += SPAN_NOTICE("  - [fibers_found[fiber]]")
			else
				report += SPAN_NOTICE("Fibers: None detected.")
			if(LAZYLEN(dna_found))
				report += SPAN_NOTICE("<b>DNA Samples:</b>")
				for(var/enzyme in dna_found)
					report += SPAN_NOTICE("  - [dna_found[enzyme]] ([enzyme])")
			else
				report += SPAN_NOTICE("DNA: None detected.")
			if(LAZYLEN(anomalies_found))
				report += SPAN_WARNING("<b>Anomalous Residue:</b>")
				for(var/list/anomaly in anomalies_found)
					report += SPAN_WARNING("  - Type: [anomaly["type"]] | Strength: [anomaly["strength"]] | Source: [anomaly["source_id"]]")
			else
				report += SPAN_NOTICE("Anomalous residue: None detected.")
			if(LAZYLEN(traces_found))
				report += SPAN_NOTICE("<b>Trace Evidence:</b>")
				for(var/list/trace in traces_found)
					report += SPAN_NOTICE("  - Type: [trace["type"]] | Details: [trace["details"]]")
			else
				report += SPAN_NOTICE("Trace evidence: None detected.")
			if(LAZYLEN(hiddenprints_found))
				if(user?.client?.holder)
					report += SPAN_WARNING("<b>Hidden Prints (Admin):</b>")
					for(var/ckey_key in hiddenprints_found)
						report += SPAN_WARNING("  - [hiddenprints_found[ckey_key]]")
				else
					report += SPAN_NOTICE("Concealed trace signatures: [length(hiddenprints_found)] signature(s) detected.")
	return jointext(report, "\n")
