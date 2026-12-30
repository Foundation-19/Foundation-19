// Holiday calendar. Dates are checked against real-world time so the site observes Earth holidays.
#define HOLIDAY_MONDAY 1
#define HOLIDAY_TUESDAY 2
#define HOLIDAY_WEDNESDAY 3
#define HOLIDAY_THURSDAY 4
#define HOLIDAY_FRIDAY 5
#define HOLIDAY_SATURDAY 6
#define HOLIDAY_SUNDAY 7

GLOBAL_LIST_EMPTY(holiday_catalog)
GLOBAL_VAR_INIT(current_holiday, null)
var/global/Holiday = null
var/global/holiday_forced = FALSE

/datum/holiday
	abstract_type = /datum/holiday
	var/name = "Holiday"
	/// Day of begin_month the holiday starts on.
	var/begin_day = 1
	/// Month (1-12) the holiday starts on.
	var/begin_month = 1
	/// Day of end_month the holiday ends on. Zero means a single-day holiday.
	var/end_day = 0
	/// Month (1-12) the holiday ends on. Zero means same as begin_month.
	var/end_month = 0
	/// Forces this holiday to always be considered active.
	var/always_celebrate = FALSE
	/// Reserved for holidays whose dates shift by year.
	var/year_offset = 0

/datum/holiday/proc/shouldCelebrate(dd, mm, yyyy, ddd)
	if(always_celebrate)
		return TRUE
	var/start_day = begin_day
	var/start_month = begin_month
	var/finish_day = end_day || begin_day
	var/finish_month = end_month || begin_month
	if(finish_month > start_month)
		if(mm == finish_month)
			return dd <= finish_day
		if(mm == start_month)
			return dd >= start_day
		return mm > start_month && mm < finish_month
	if(finish_month == start_month)
		return mm == start_month && dd >= start_day && dd <= finish_day
	if(mm >= start_month)
		if(mm == start_month)
			return dd >= start_day
		return TRUE
	if(mm <= finish_month)
		if(mm == finish_month)
			return dd <= finish_day
		return TRUE
	return FALSE

/datum/holiday/proc/celebrate()
	return

/datum/holiday/proc/greet()
	return "Have a happy [name]!"

/// Returns 1 = Monday through 7 = Sunday for the supplied Gregorian date.
/proc/holiday_weekday_index(year, month, day)
	var/list/month_offsets = list(0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4)
	var/y = year
	if(month < 3)
		y -= 1
	var/dow = (y + round(y / 4) - round(y / 100) + round(y / 400) + month_offsets[month] + day) % 7
	return dow == 0 ? HOLIDAY_SUNDAY : dow

/proc/holiday_first_weekday(year, month)
	return holiday_weekday_index(year, month, 1)

/proc/holiday_list()
	RETURN_TYPE(/list)
	if(!length(GLOB.holiday_catalog))
		for(var/type in subtypesof(/datum/holiday))
			var/datum/holiday/prototype = type
			if(initial(prototype.abstract_type) == type)
				continue
			GLOB.holiday_catalog += new type()
	return GLOB.holiday_catalog

/proc/find_holiday_by_name(holiday_name)
	RETURN_TYPE(/datum/holiday)
	if(!holiday_name)
		return null
	for(var/datum/holiday/H in holiday_list())
		if(lowertext(H.name) == lowertext(holiday_name))
			return H
	return null

/proc/get_current_holiday(dd, mm, yyyy)
	RETURN_TYPE(/datum/holiday)
	var/ddd = holiday_weekday_index(yyyy, mm, dd)
	for(var/datum/holiday/H in holiday_list())
		if(H.shouldCelebrate(dd, mm, yyyy, ddd))
			return H
	return null

/proc/Get_Holiday(force = FALSE)
	RETURN_TYPE(/datum/holiday)
	if(!force && holiday_forced)
		return GLOB.current_holiday
	var/yyyy = text2num(time2text(world.realtime, "YYYY"))
	var/mm = text2num(time2text(world.realtime, "MM"))
	var/dd = text2num(time2text(world.realtime, "DD"))
	var/datum/holiday/previous = GLOB.current_holiday
	var/datum/holiday/H = get_current_holiday(dd, mm, yyyy)
	GLOB.current_holiday = H
	Holiday = H ? H.name : null
	if(H && H != previous)
		H.celebrate()
	return H

/proc/Holiday_Game_Start()
	if(!Holiday)
		return
	var/datum/holiday/H = GLOB.current_holiday
	var/greeting = H ? H.greet() : "Have a happy [Holiday]!"
	to_world(SPAN_NOTICE("<b>[greeting]</b>"))

/hook/startup/proc/updateHoliday()
	Get_Holiday()
	return 1

/hook/roundstart/proc/holiday_round_start()
	if(!holiday_forced)
		Get_Holiday()
	Holiday_Game_Start()
	return 1

// Allows staff to force-set the active holiday.
/client/proc/Set_Holiday(T as text|null)
	set name = ".Set Holiday"
	set category = "Fun"
	set desc = "Force-set the Holiday variable to make the game think it's a certain day."
	if(!check_rights(R_SERVER))
		return
	Holiday = T
	holiday_forced = !isnull(T)
	if(T)
		var/datum/holiday/H = find_holiday_by_name(T)
		GLOB.current_holiday = H
		if(H)
			H.celebrate()
	else
		GLOB.current_holiday = null
		Get_Holiday(TRUE)
	world.update_status()
	Holiday_Game_Start()
	message_staff(SPAN_NOTICE("ADMIN: Event: [key_name(src)] force-set Holiday to \"[Holiday]\""))
	log_admin("[key_name(src)] force-set Holiday to \"[Holiday]\"")

/datum/holiday/nth_week
	abstract_type = /datum/holiday/nth_week
	var/begin_week = 1
	var/begin_weekday = HOLIDAY_MONDAY
	var/end_week = 0
	var/end_weekday = 0

/datum/holiday/nth_week/shouldCelebrate(dd, mm, yyyy, ddd)
	if(!end_month)
		end_month = begin_month
	if(!end_week)
		end_week = begin_week
	if(!end_weekday)
		end_weekday = begin_weekday
	begin_day = 1 + ((begin_weekday - holiday_first_weekday(yyyy, begin_month) + 7) % 7) + (begin_week - 1) * 7
	end_day = 1 + ((end_weekday - holiday_first_weekday(yyyy, end_month) + 7) % 7) + (end_week - 1) * 7
	return ..(dd, mm, yyyy, ddd)

/datum/holiday/friday_13
	name = "Friday the 13th"
	begin_month = 1
	begin_day = 13

/datum/holiday/friday_13/shouldCelebrate(dd, mm, yyyy, ddd)
	return dd == 13 && ddd == HOLIDAY_FRIDAY

/datum/holiday/new_years
	name = "New Year's Day"
	begin_month = 1
	begin_day = 1

/datum/holiday/groundhog
	name = "Groundhog Day"
	begin_month = 2
	begin_day = 2

/datum/holiday/valentines
	name = "Valentine's Day"
	begin_month = 2
	begin_day = 13
	end_day = 15

/datum/holiday/pi_day
	name = "Pi Day"
	begin_month = 3
	begin_day = 14

/datum/holiday/st_patricks
	name = "St. Patrick's Day"
	begin_month = 3
	begin_day = 17

/datum/holiday/april_fools
	name = "April Fool's Day"
	begin_month = 4
	begin_day = 1

/datum/holiday/earth_day
	name = "Earth Day"
	begin_month = 4
	begin_day = 22

/datum/holiday/labour_day
	name = "Labour Day"
	begin_month = 5
	begin_day = 1

/datum/holiday/doctors_day
	name = "Doctor's Day"
	begin_month = 7
	begin_day = 1

/datum/holiday/ufo_day
	name = "UFO Day"
	begin_month = 7
	begin_day = 2

/datum/holiday/writers_day
	name = "Writer's Day"
	begin_month = 7
	begin_day = 8

/datum/holiday/friendship_day
	name = "Friendship Day"
	begin_month = 7
	begin_day = 30

/datum/holiday/beer_day
	name = "Beer Day"
	begin_month = 8
	begin_day = 5

/datum/holiday/pirate_day
	name = "Talk-Like-a-Pirate Day"
	begin_month = 9
	begin_day = 19

/datum/holiday/animals_day
	name = "Animal's Day"
	begin_month = 10
	begin_day = 4

/datum/holiday/bosses_day
	name = "Boss' Day"
	begin_month = 10
	begin_day = 16

/datum/holiday/halloween
	name = "Halloween"
	begin_month = 10
	begin_day = 31

/datum/holiday/halloween/greet()
	return "Happy Halloween!"

/datum/holiday/vegan_day
	name = "Vegan Day"
	begin_month = 11
	begin_day = 1

/datum/holiday/kindness_day
	name = "Kindness Day"
	begin_month = 11
	begin_day = 13

/datum/holiday/flowers_day
	name = "Flowers Day"
	begin_month = 11
	begin_day = 19

/datum/holiday/human_rights
	name = "Human-Rights Day"
	begin_month = 12
	begin_day = 10

/datum/holiday/christmas_eve
	name = "Christmas Eve"
	begin_month = 12
	begin_day = 24

/datum/holiday/christmas
	name = "Christmas"
	begin_month = 12
	begin_day = 25

/datum/holiday/christmas/greet()
	return "Merry Christmas!"

/datum/holiday/boxing_day
	name = "Boxing Day"
	begin_month = 12
	begin_day = 26

/datum/holiday/new_years_eve
	name = "New Year's Eve"
	begin_month = 12
	begin_day = 31

/datum/holiday/nth_week/thanksgiving
	name = "Thanksgiving"
	begin_month = 11
	begin_week = 4
	begin_weekday = HOLIDAY_THURSDAY

/datum/holiday/nth_week/mothers_day
	name = "Mother's Day"
	begin_month = 5
	begin_week = 2
	begin_weekday = HOLIDAY_SUNDAY

/datum/holiday/nth_week/fathers_day
	name = "Father's Day"
	begin_month = 6
	begin_week = 3
	begin_weekday = HOLIDAY_SUNDAY

#undef HOLIDAY_MONDAY
#undef HOLIDAY_TUESDAY
#undef HOLIDAY_WEDNESDAY
#undef HOLIDAY_THURSDAY
#undef HOLIDAY_FRIDAY
#undef HOLIDAY_SATURDAY
#undef HOLIDAY_SUNDAY
