// Shared defines for the SCP containment activity system (chamber
// upkeep, resources, stress). Included before the system files so the
// RESOURCE_* / CONTAINMENT_* macros are visible regardless of dme
// sort order.

#define CONTAINMENT_STATE_SECURE 0
#define CONTAINMENT_STATE_STABLE 1
#define CONTAINMENT_STATE_DEGRADING 2
#define CONTAINMENT_STATE_CRITICAL 3
#define CONTAINMENT_STATE_BREACHED 4

#define RESOURCE_TENSION "tension"
#define RESOURCE_CORROSION "corrosion"
#define RESOURCE_HACK_PROGRESS "hack_progress"
#define RESOURCE_ADAPTATION "adaptation"
#define RESOURCE_INFECTION "infection"
#define RESOURCE_FUEL "fuel"
#define RESOURCE_VOICE_DATA "voice_data"
#define RESOURCE_OFFSPRING "offspring"
#define RESOURCE_VISIBILITY "visibility"
#define RESOURCE_HUNGER "hunger"

#define CONTAINMENT_STRESS_NONE 0
#define CONTAINMENT_STRESS_LOW 1
#define CONTAINMENT_STRESS_MODERATE 2
#define CONTAINMENT_STRESS_HIGH 3
#define CONTAINMENT_STRESS_CRITICAL 4
#define CONTAINMENT_STRESS_BREACH 5

#define WORK_TYPE_OBSERVATION "observation"
#define WORK_TYPE_INTERACTION "interaction"
#define WORK_TYPE_REPRESSION "repression"
#define WORK_TYPE_INSIGHT "insight"
#define WORK_TYPE_ATTACHMENT "attachment"
#define WORK_TYPE_INSTINCT "instinct"

#define STRESS_DECAY_BASE 0.05
#define STRESS_GAIN_BASE 0.1
