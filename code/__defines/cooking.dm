// Cooking system defines

// Appliance bitflags: which machines a recipe/container belongs to
#define MIX			(1<<0)
#define FRYER		(1<<1)
#define OVEN		(1<<2)
#define SKILLET		(1<<3)
#define SAUCEPAN	(1<<4)
#define POT			(1<<5)
#define GRILL		(1<<6)
#define MICROWAVE	(1<<7)

// Recipe check results
#define COOK_CHECK_FAIL		-1
#define COOK_CHECK_EXTRA	0
#define COOK_CHECK_EXACT	1

// Cooking container content states
#define CONTAINER_EMPTY	0
#define CONTAINER_SINGLE	1
#define CONTAINER_MANY	2

// Extra sound range for kitchen looping sounds
#define SHORT_RANGE_SOUND_EXTRARANGE	2

// Empty-list helper used all over the cooking code
#define isemptylist(L) (length(L) == 0)

// use_check flag: skip adjacency requirement
#define USE_ALLOW_NON_ADJACENT (1<<0)

// Insertion results for appliance can_insert
#define CANNOT_INSERT	0
#define CAN_INSERT		1
#define INSERT_GRABBED	2

// How recipes handle reagent differences between ingredients and results
#define RECIPE_REAGENT_REPLACE	0 //Reagents in the ingredients are discarded; only compiletime result reagents are used
#define RECIPE_REAGENT_MAX		1 //Result will contain the max of each reagent between the two pools
#define RECIPE_REAGENT_MIN		2 //As above, but the minimum, ignoring zero values
#define RECIPE_REAGENT_SUM		3 //The entire quantity of the ingredients are added to the result
