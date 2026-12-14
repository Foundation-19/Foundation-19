/datum/admins/proc/DB_staffwarn_record(ckey, reason)
	if(!check_rights((R_ADMIN|R_MOD), 0)) return
	if(!istext(reason)) return
	_DB_staffwarn_record(ckey, reason)

/proc/_DB_staffwarn_record(ckey, reason)
	if(usr && !check_rights((R_ADMIN|R_MOD), 0))
		return
	var/dbreason = sql_sanitize_text(reason)
	var/dbckey = sql_sanitize_text(ckey)

	if(!SSdbcore.Connect())
		to_chat(usr,SPAN_CLASS("error","Failed adding StaffWarn: Database connection error!"))
		return

	var/datum/db_query/query = SSdbcore.NewQuery("SELECT id FROM erro_player WHERE ckey = '[dbckey]'")
	query.Execute()
	var/playerid = -1
	if(query.NextRow())
		playerid = query.item[1]
	if(playerid == -1)
		to_chat(usr,FONT_COLORED("red","You've attempted to set staffwarn on [ckey], but they haven't been seen yet. Staffwarn can only be set on existing players."))
		qdel(query)
		return
	query = SSdbcore.NewQuery("UPDATE erro_player SET staffwarn='[dbreason]' WHERE id=[playerid]")
	query.Execute()
	to_chat(usr,SPAN_NOTICE("StaffWarn saved to database."))
	qdel(query)

/datum/admins/proc/DB_staffwarn_remove(ckey)
	if(!check_rights((R_ADMIN|R_MOD), 0)) return
	var/dbckey = sql_sanitize_text(ckey)

	if(!SSdbcore.Connect())
		to_chat(usr,SPAN_CLASS("error","Failed removing StaffWarn: Database connection error!"))
		return 0

	var/datum/db_query/query = SSdbcore.NewQuery("UPDATE erro_player SET staffwarn=NULL WHERE ckey='[dbckey]'")
	query.Execute()
	if(query.affected != 1)
		to_chat(usr,SPAN_CLASS("error","StaffWarn unable to be removed from database!"))
		qdel(query)
		return 0
	to_chat(usr,SPAN_NOTICE("StaffWarn removed from database."))
	qdel(query)
	return 1

/datum/admins/proc/DB_ban_record(bantype, mob/banned_mob, duration = -1, reason, job = "", rounds = 0, banckey = null, banip = null, bancid = null)
	if(!src || !src.owner)
		return
	_DB_ban_record(src.owner.ckey, src.owner.computer_id, src.owner.address, bantype, banned_mob, duration, reason, job, rounds, banckey, banip, bancid)

//Either pass the mob you wish to ban in the 'banned_mob' attribute, or the banckey, banip and bancid variables. If both are passed, the mob takes priority! If a mob is not passed, banckey is the minimum that needs to be passed! banip and bancid are optional.
/proc/_DB_ban_record(a_ckey, a_computerid, a_ip, bantype, mob/banned_mob, duration = -1, reason, job = "", rounds = 0, banckey = null, banip = null, bancid = null)

	if(usr)
		if(!check_rights(R_MOD,0) && !check_rights(R_BAN))	return

	if(!SSdbcore.Connect())
		return 0

	var/serverip = "[world.internet_address]:[world.port]"
	var/bantype_pass = 0
	var/bantype_str
	switch(bantype)
		if(BANTYPE_PERMA)
			bantype_str = "PERMABAN"
			duration = -1
			bantype_pass = 1
		if(BANTYPE_TEMP)
			bantype_str = "TEMPBAN"
			bantype_pass = 1
		if(BANTYPE_JOB_PERMA)
			bantype_str = "JOB_PERMABAN"
			duration = -1
			bantype_pass = 1
		if(BANTYPE_JOB_TEMP)
			bantype_str = "JOB_TEMPBAN"
			bantype_pass = 1
	if( !bantype_pass ) return 0
	if( !istext(reason) ) return 0
	if( !isnum(duration) ) return 0

	var/ckey
	var/computerid
	var/ip

	if(ismob(banned_mob))
		ckey = LAST_CKEY(banned_mob)
		computerid = banned_mob.computer_id
		ip = banned_mob.lastKnownIP
		if(banned_mob.client)
			computerid = banned_mob.client.computer_id
			ip = banned_mob.client.address
		if (bantype == BANTYPE_PERMA || bantype == BANTYPE_TEMP)
			banned_mob.ckey = null
	else if(banckey)
		ckey = ckey(banckey)
		computerid = bancid
		ip = banip
		for (var/mob/M in SSmobs.mob_list)
			if (M.ckey == ckey)
				M.ckey = null
				break

	var/who
	for(var/client/C in GLOB.clients)
		if(!who)
			who = "[C]"
		else
			who += ", [C]"

	var/adminwho
	for(var/client/C in GLOB.admins)
		if(!adminwho)
			adminwho = "[C]"
		else
			adminwho += ", [C]"

	reason = sql_sanitize_text(reason)

	var/sql = "INSERT INTO erro_ban (`id`,`bantime`,`serverip`,`bantype`,`reason`,`job`,`duration`,`rounds`,`expiration_time`,`ckey`,`computerid`,`ip`,`a_ckey`,`a_computerid`,`a_ip`,`who`,`adminwho`,`edits`,`unbanned`,`unbanned_datetime`,`unbanned_ckey`,`unbanned_computerid`,`unbanned_ip`) VALUES (null, Now(), '[serverip]', '[bantype_str]', '[reason]', '[job]', [(duration)?"[duration]":"0"], [(rounds)?"[rounds]":"0"], Now() + INTERVAL [(duration>0) ? duration : 0] MINUTE, '[ckey]', '[computerid]', '[ip]', '[a_ckey]', '[a_computerid]', '[a_ip]', '[who]', '[adminwho]', '', null, null, null, null, null)"
	var/datum/db_query/query_insert = SSdbcore.NewQuery(sql)
	query_insert.Execute()
	var/setter = a_ckey
	if(usr)
		to_chat(usr, SPAN_NOTICE("Ban saved to database."))
		setter = key_name_admin(usr)
	message_staff("[setter] has added a [bantype_str] for [ckey] [(job)?"([job])":""] [(duration > 0)?"([minutes_to_readable(duration)])":""] with the reason: \"[reason]\" to the ban database.",1)
	qdel(query_insert)
	return 1



/datum/admins/proc/DB_ban_unban(ckey, bantype, job = "")

	if(!check_rights(R_BAN))	return

	var/bantype_str
	if(bantype)
		var/bantype_pass = 0
		switch(bantype)
			if(BANTYPE_PERMA)
				bantype_str = "PERMABAN"
				bantype_pass = 1
			if(BANTYPE_TEMP)
				bantype_str = "TEMPBAN"
				bantype_pass = 1
			if(BANTYPE_JOB_PERMA)
				bantype_str = "JOB_PERMABAN"
				bantype_pass = 1
			if(BANTYPE_JOB_TEMP)
				bantype_str = "JOB_TEMPBAN"
				bantype_pass = 1
			if(BANTYPE_ANY_FULLBAN)
				bantype_str = "ANY"
				bantype_pass = 1
		if( !bantype_pass ) return

	var/bantype_sql
	if(bantype_str == "ANY")
		bantype_sql = "(bantype = 'PERMABAN' OR (bantype = 'TEMPBAN' AND expiration_time > Now() ) )"
	else
		bantype_sql = "bantype = '[bantype_str]'"

	var/sql = "SELECT id FROM erro_ban WHERE ckey = '[ckey]' AND [bantype_sql] AND (unbanned is null OR unbanned = false)"
	if(job)
		sql += " AND job = '[job]'"

	if(!SSdbcore.Connect())
		return

	var/ban_id
	var/ban_number = 0 //failsafe

	var/datum/db_query/query = SSdbcore.NewQuery(sql)
	query.Execute()
	while(query.NextRow())
		ban_id = query.item[1]
		ban_number++;

	if(ban_number == 0)
		to_chat(usr, SPAN_WARNING("Database update failed due to no bans fitting the search criteria. If this is not a legacy ban you should contact the database admin."))
		qdel(query)
		return

	if(ban_number > 1)
		to_chat(usr, SPAN_WARNING("Database update failed due to multiple bans fitting the search criteria. Note down the ckey, job and current time and contact the database admin."))
		qdel(query)
		return

	if(istext(ban_id))
		ban_id = text2num(ban_id)
	if(!isnum(ban_id))
		to_chat(usr, SPAN_WARNING("Database update failed due to a ban ID mismatch. Contact the database admin."))
		qdel(query)
		return

	DB_ban_unban_by_id(ban_id)
	qdel(query)

/datum/admins/proc/DB_ban_edit(banid = null, param = null)

	if(!check_rights(R_BAN))	return

	if(!isnum(banid) || !istext(param))
		to_chat(usr, "Cancelled")
		return

	var/datum/db_query/query = SSdbcore.NewQuery("SELECT ckey, duration, reason FROM erro_ban WHERE id = [banid]")
	query.Execute()

	var/eckey = usr.ckey	//Editing admin ckey
	var/pckey				//(banned) Player ckey
	var/duration			//Old duration
	var/reason				//Old reason

	if(query.NextRow())
		pckey = query.item[1]
		duration = query.item[2]
		reason = query.item[3]
	else
		to_chat(usr, "Invalid ban id. Contact the database admin")
		qdel(query)
		return

	qdel(query)
	reason = sql_sanitize_text(reason)
	var/value

	switch(param)
		if("reason")
			if(!value)
				value = sanitize(input("Insert the new reason for [pckey]'s ban", "New Reason", "[reason]", null) as null|text)
				value = sql_sanitize_text(value)
				if(!value)
					to_chat(usr, "Cancelled")
					return

			var/datum/db_query/update_query = SSdbcore.NewQuery("UPDATE erro_ban SET reason = '[value]', edits = CONCAT(edits,'- [eckey] changed ban reason from <cite><b>\\\"[reason]\\\"</b></cite> to <cite><b>\\\"[value]\\\"</b></cite><BR>') WHERE id = [banid]")
			update_query.Execute()
			message_staff("[key_name_admin(usr)] has edited a ban for [pckey]'s reason from [reason] to [value]",1)
			qdel(update_query)
		if("duration")
			if(!value)
				value = input("Insert the new duration (in minutes) for [pckey]'s ban", "New Duration", "[duration]", null) as null|num
				if(!isnum(value) || !value)
					to_chat(usr, "Cancelled")
					return

			var/datum/db_query/update_query = SSdbcore.NewQuery("UPDATE erro_ban SET duration = [value], edits = CONCAT(edits,'- [eckey] changed ban duration from [duration] to [value]<br>'), expiration_time = DATE_ADD(bantime, INTERVAL [value] MINUTE) WHERE id = [banid]")
			message_staff("[key_name_admin(usr)] has edited a ban for [pckey]'s duration from [duration] to [value]",1)
			update_query.Execute()
			qdel(update_query)
		if("unban")
			if(alert("Unban [pckey]?", "Unban?", "Yes", "No") == "Yes")
				DB_ban_unban_by_id(banid)
				return
			else
				to_chat(usr, "Cancelled")
				return
		else
			to_chat(usr, "Cancelled")
			return

/datum/admins/proc/DB_ban_unban_by_id(id)

	if(!check_rights(R_BAN))	return

	var/sql = "SELECT ckey FROM erro_ban WHERE id = [id]"

	if(!SSdbcore.Connect())
		return

	var/ban_number = 0 //failsafe

	var/pckey
	var/datum/db_query/query = SSdbcore.NewQuery(sql)
	query.Execute()
	while(query.NextRow())
		pckey = query.item[1]
		ban_number++;

	qdel(query)
	if(ban_number == 0)
		to_chat(usr, SPAN_WARNING("Database update failed due to a ban id not being present in the database."))
		return

	if(ban_number > 1)
		to_chat(usr, SPAN_WARNING("Database update failed due to multiple bans having the same ID. Contact the database admin."))
		return

	if(!src.owner || !istype(src.owner, /client))
		return

	var/unban_ckey = src.owner:ckey
	var/unban_computerid = src.owner:computer_id
	var/unban_ip = src.owner:address

	var/sql_update = "UPDATE erro_ban SET unbanned = 1, unbanned_datetime = Now(), unbanned_ckey = '[unban_ckey]', unbanned_computerid = '[unban_computerid]', unbanned_ip = '[unban_ip]' WHERE id = [id]"
	message_staff("[key_name_admin(usr)] has lifted [pckey]'s ban.",1)

	var/datum/db_query/query_update = SSdbcore.NewQuery(sql_update)
	query_update.Execute()
	qdel(query_update)


/client/proc/DB_ban_panel()
	set category = "Admin"
	set name = "Banning Panel"
	set desc = "Edit admin permissions"

	if(!holder)
		return

	holder.DB_ban_panel()


/datum/admins/proc/DB_ban_panel(playerckey = null, adminckey = null, playerip = null, playercid = null, dbbantype = null, match = null)
	if(!usr.client)
		return

	if(!check_rights(R_BAN))	return

	if(!SSdbcore.Connect())
		to_chat(usr, SPAN_WARNING("Failed to establish database connection"))
		return

	var/output = "<!doctype html><html lang=\"en\"><head><meta http-equiv=\"X-UA-Compatible\" content=\"IE=edge\"><meta charset=\"utf-8\"><title>Ban panel</title><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><link rel=\"stylesheet\" href=\"https://stackpath.bootstrapcdn.com/bootstrap/4.3.1/css/bootstrap.min.css\"><link href=\"css/bootstrap-ie8.css\" rel=\"stylesheet\"><script src=\"https://cdn.jsdelivr.net/g/html5shiv@3.7.3\"></script><style>label{font-size: 16px;}h3{font-size: 20px;}</style></head>"

	output += "<div class=\"container\"><h3>Add custom ban <small class=\"text-muted\"> use only when you can't ban through any other method</small></h3>"
	output += "<form method='GET' action='?src=\ref[src]'>"
	output += "<input type='hidden' name='src' value='\ref[src]'>"
	output += "<table width='100%'><tr>"
	output += "<td width='50%'><div class=\"form-group\"><label for=\"dbbanaddtype\">Ban type</label>"
	output += "<select name='dbbanaddtype' class=\"form-control form-control-sm\" id=\"dbbanaddtype\">"
	output += "<option value=''>--</option>"
	output += "<option value='[BANTYPE_PERMA]'>PERMABAN</option>"
	output += "<option value='[BANTYPE_TEMP]'>TEMPBAN</option>"
	output += "<option value='[BANTYPE_JOB_PERMA]'>JOB PERMABAN</option>"
	output += "<option value='[BANTYPE_JOB_TEMP]'>JOB TEMPBAN</option>"
	output += "</select></div></td>"
	output += "<td width='50%'><div class=\"form-group\"><label for=\"dbbanaddckey\">Ckey</label><input type='text' name='dbbanaddckey'class=\"form-control form-control-sm\" id=\"dbbanaddckey\"></div></td></tr>"
	output += "<tr><td width='50%'><div class=\"form-group\"><label for=\"dbbanaddip\">IP</label><input type='text' name='dbbanaddip'class=\"form-control form-control-sm\" id=\"dbbanaddip\"></div></td>"
	output += "<td width='50%'><div class=\"form-group\"><label for=\"dbbanaddcid\">CID</label><input type='text' name='dbbanaddcid'class=\"form-control form-control-sm\" id=\"dbbanaddcid\"></div></td></tr>"
	output += "<tr><td width='50%'><div class=\"form-group\"><label for=\"dbbaddduration\">Duration</label><input type='text'name='dbbaddduration' class=\"form-control form-control-sm\" id=\"dbbaddduration\"></div></td>"
	output += "<td width='50%'><div class=\"form-group\"><label for=\"dbbanaddjob\">Ban job</label><select name='dbbanaddjob'class=\"form-control form-control-sm\" id=\"dbbanaddjob\">"
	output += "<option value=''>--</option>"

	for(var/j in SSjobs.distinct_job_titles)
		output += "<option value='[j]'>[j]</option>"
	var/list/bantypes = list("Safe SCP","Non-Safe SCP","traitor","changeling","operative","revolutionary","cultist","wizard") //For legacy bans.
	var/list/all_antag_types = GLOB.all_antag_types_
	for(var/antag_type in all_antag_types) // Grab other bans.
		var/datum/antagonist/antag = all_antag_types[antag_type]
		bantypes |= antag.id
	for(var/j in bantypes)
		output += "<option value='[j]'>[j]</option>"
	output += "</select></div></td></tr></table>"

	output += "<div class=\"form-group\"><label for=\"dbbanreason\">Reason</label><textarea name='dbbanreason' cols='50' class=\"form-control\" id=\"dbbanreason\" rows=\"3\"></textarea><br>"
	output += "<div class=\"row\"><div class=\"col-lg-3\"><input type='submit' class=\"btn btn-danger\" value='Add ban'></div></div></div></form>"
	output += "<form method='GET' action='?src=\ref[src]'>"
	output += "<table width='90%'><tr><td colspan='2' align='left'><h3>Search<small class=\"text-muted\"> this search shows only last 100 bans</small>"
	output += "<input type='hidden' name='src' value='\ref[src]'>"
	output += "</h3></td></tr>"
	output += "<tr><td width='50%'><div class=\"form-group\"><label for=\"dbsearchbantype\">Ban type</label>"
	output += "<select name='dbsearchbantype' class=\"form-control form-control-sm\" id=\"dbsearchbantype\"><option value=''>--</option>"
	output += "<option value='[BANTYPE_PERMA]'>PERMABAN</option>"
	output += "<option value='[BANTYPE_TEMP]'>TEMPBAN</option>"
	output += "<option value='[BANTYPE_JOB_PERMA]'>JOB PERMABAN</option>"
	output += "<option value='[BANTYPE_JOB_TEMP]'>JOB TEMPBAN</option>"
	output += "</select></div></td>"
	output += "<td width='50%'><div class=\"form-group\"><label for=\"dbsearchckey\">Ckey</label><input type='text' name='dbsearchckey'class=\"form-control form-control-sm\" id=\"dbsearchckey\"></div></td></tr>"
	output += "<tr><td width='50%'><div class=\"form-group\"><label for=\"dbsearchip\">IP</label><input type='text' name='dbsearchip'class=\"form-control form-control-sm\" id=\"dbsearchip\"></div></td>"
	output += "<td width='50%'><div class=\"form-group\"><label for=\"dbsearchcid\">CID</label><input type='text' name='dbsearchcid'class=\"form-control form-control-sm\" id=\"dbsearchcid\"></div></td></tr>"
	output += "<tr><td width='50%'><div class=\"form-group\"><label for=\"dbsearchadmin\">Admin ckey</label><input type='text'name='dbsearchadmin' class=\"form-control form-control-sm\" id=\"dbsearchadmin\"></div></td>"
	output += "<td class=\"col-lg-6\"><div class=\"custom-control custom-switch\" style=\"padding-top: 0.7rem;\">"
	output += "<input type=\"checkbox\" id=\"dbmatch\" value='0' name='dbmatch'>"
	output += "<labelclass=\"custom-control-label\" for=\"dbmatch\">Match (min. 3 characters for key or ip. 7 for cid)</label></div></td></tr></table>"
	output += "<div class=\"form-group\"><input type='submit' class=\"btn btn-primary\" value='Search'></div></table></form>"
	output += "<p><small>Please note that all jobban bans or unbans are in-effect the following round</small></p></div>"

	if(adminckey || playerckey || playerip || playercid || dbbantype)

		adminckey = ckey(adminckey)
		playerckey = ckey(playerckey)
		playerip = sql_sanitize_text(playerip)
		playercid = sql_sanitize_text(playercid)

		if(adminckey || playerckey || playerip || playercid || dbbantype)

			var/blcolor = "#ffeeee" //banned light
			var/bdcolor = "#ffdddd" //banned dark
			var/ulcolor = "#eeffee" //unbanned light
			var/udcolor = "#ddffdd" //unbanned dark
			var/alcolor = "#eeeeff" // auto-unbanned light
			var/adcolor = "#ddddff" // auto-unbanned dark

			output += "<table width='90%' bgcolor='#e3e3e3' cellpadding='5' cellspacing='0' align='center'>"
			output += "<tr>"
			output += "<th width='25%'><b>TYPE</b></th>"
			output += "<th width='20%'><b>CKEY</b></th>"
			output += "<th width='20%'><b>TIME APPLIED</b></th>"
			output += "<th width='20%'><b>ADMIN</b></th>"
			output += "<th width='15%'><b>OPTIONS</b></th>"
			output += "</tr>"

			var/adminsearch = ""
			var/playersearch = ""
			var/ipsearch = ""
			var/cidsearch = ""
			var/bantypesearch = ""

			if(!match)
				if(adminckey)
					adminsearch = "AND a_ckey = '[adminckey]' "
				if(playerckey)
					playersearch = "AND ckey = '[playerckey]' "
				if(playerip)
					ipsearch  = "AND ip = '[playerip]' "
				if(playercid)
					cidsearch  = "AND computerid = '[playercid]' "
			else
				if(adminckey && length(adminckey) >= 3)
					adminsearch = "AND a_ckey LIKE '[adminckey]%' "
				if(playerckey && length(playerckey) >= 3)
					playersearch = "AND ckey LIKE '[playerckey]%' "
				if(playerip && length(playerip) >= 3)
					ipsearch  = "AND ip LIKE '[playerip]%' "
				if(playercid && length(playercid) >= 7)
					cidsearch  = "AND computerid LIKE '[playercid]%' "

			if(dbbantype)
				bantypesearch = "AND bantype = "

				switch(dbbantype)
					if(BANTYPE_TEMP)
						bantypesearch += "'TEMPBAN' "
					if(BANTYPE_JOB_PERMA)
						bantypesearch += "'JOB_PERMABAN' "
					if(BANTYPE_JOB_TEMP)
						bantypesearch += "'JOB_TEMPBAN' "
					else
						bantypesearch += "'PERMABAN' "

			var/datum/db_query/select_query = SSdbcore.NewQuery("SELECT id, bantime, bantype, reason, job, duration, expiration_time, ckey, a_ckey, unbanned, unbanned_ckey, unbanned_datetime, edits, ip, computerid FROM erro_ban WHERE 1 [playersearch] [adminsearch] [ipsearch] [cidsearch] [bantypesearch] ORDER BY bantime DESC LIMIT 100")
			select_query.Execute()

			var/now = time2text(world.realtime, "YYYY-MM-DD hh:mm:ss") // MUST BE the same format as SQL gives us the dates in, and MUST be least to most specific (i.e. year, month, day not day, month, year)

			while(select_query.NextRow())
				var/banid = select_query.item[1]
				var/bantime = select_query.item[2]
				var/bantype  = select_query.item[3]
				var/reason = select_query.item[4]
				var/job = select_query.item[5]
				var/duration = select_query.item[6]
				var/expiration = select_query.item[7]
				var/ckey = select_query.item[8]
				var/ackey = select_query.item[9]
				var/unbanned = select_query.item[10]
				var/unbanckey = select_query.item[11]
				var/unbantime = select_query.item[12]
				var/edits = select_query.item[13]
				var/ip = select_query.item[14]
				var/cid = select_query.item[15]

				// true if this ban has expired
				var/auto = (bantype in list("TEMPBAN", "JOB_TEMPBAN")) && now > expiration // oh how I love ISO 8601 (ish) date strings

				var/lcolor = blcolor
				var/dcolor = bdcolor
				if(unbanned)
					lcolor = ulcolor
					dcolor = udcolor
				else if(auto)
					lcolor = alcolor
					dcolor = adcolor

				var/typedesc =""
				switch(bantype)
					if("PERMABAN")
						typedesc = FONT_COLORED("red","<b>PERMABAN</b>")
					if("TEMPBAN")
						typedesc = "<b>TEMPBAN</b><br><font size='2'>([minutes_to_readable(duration)]) [(unbanned || auto) ? "" : "(<a href=\"byond://?src=\ref[src];dbbanedit=duration;dbbanid=[banid]\">Edit</a>)"]<br>Expires [expiration]</font>"
					if("JOB_PERMABAN")
						typedesc = "<b>JOBBAN</b><br><font size='2'>([job])</font>"
					if("JOB_TEMPBAN")
						typedesc = "<b>TEMP JOBBAN</b><br><font size='2'>([job])<br>([minutes_to_readable(duration)]<br>Expires [expiration]</font>"

				output += "<tr bgcolor='[dcolor]'>"
				output += "<td align='center'>[typedesc]</td>"
				output += "<td align='center'><b>[ckey]</b></td>"
				output += "<td align='center'>[bantime]</td>"
				output += "<td align='center'><b>[ackey]</b></td>"
				output += "<td align='center'>[(unbanned || auto) ? "" : "<b><a href=\"byond://?src=\ref[src];dbbanedit=unban;dbbanid=[banid]\">Unban</a></b>"]</td>"
				output += "</tr>"
				output += "<tr bgcolor='[dcolor]'>"
				output += "<td align='center' colspan='2' bgcolor=''><b>IP:</b> [ip]</td>"
				output += "<td align='center' colspan='3' bgcolor=''><b>CID:</b> [cid]</td>"
				output += "</tr>"
				output += "<tr bgcolor='[lcolor]'>"
				output += "<td align='center' colspan='5'><b>Reason: [(unbanned || auto) ? "" : "(<a href=\"byond://?src=\ref[src];dbbanedit=reason;dbbanid=[banid]\">Edit</a>)"]</b> <cite>\"[reason]\"</cite></td>"
				output += "</tr>"
				if(edits)
					output += "<tr bgcolor='[dcolor]'>"
					output += "<td align='center' colspan='5'><b>EDITS</b></td>"
					output += "</tr>"
					output += "<tr bgcolor='[lcolor]'>"
					output += "<td align='center' colspan='5'><font size='2'>[edits]</font></td>"
					output += "</tr>"
				if(unbanned)
					output += "<tr bgcolor='[dcolor]'>"
					output += "<td align='center' colspan='5' bgcolor=''><b>UNBANNED by admin [unbanckey] on [unbantime]</b></td>"
					output += "</tr>"
				else if(auto)
					output += "<tr bgcolor='[dcolor]'>"
					output += "<td align='center' colspan='5' bgcolor=''><b>EXPIRED at [expiration]</b></td>"
					output += "</tr>"
				output += "<tr>"
				output += "<td colspan='5' bgcolor='white'>&nbsp</td>"
				output += "</tr>"

			output += "</table></div>"
			qdel(select_query)

	show_browser(usr, output,"window=lookupbans;size=900x700")

/client/proc/cmd_admin_import_legacy_bans()
	set category = "Special Verbs"
	set name = "Import Legacy Bans to DB"
	set desc = "One-time: copy bans from data/banlist.bdb and data/job_full.ban into erro_ban."

	if(!check_rights(R_SERVER))
		return
	if(!SSdbcore.Connect())
		to_chat(src, SPAN_CLASS("error", "No database connection; cannot import legacy bans."))
		return
	var/confirm = alert(usr, "Import legacy bans from data/banlist.bdb and data/job_full.ban into erro_ban? This is a one-time migration; do not run it twice.", "Import Legacy Bans", "Import", "Cancel")
	if(confirm != "Import")
		return

	var/list/existing = list()
	var/datum/db_query/Q = SSdbcore.NewQuery("SELECT ckey, bantype, ip, computerid, job FROM erro_ban")
	if(!Q.Execute())
		to_chat(src, SPAN_CLASS("error", "Could not read erro_ban (missing table or DB error): [SSdbcore.ErrorMsg()]"))
		qdel(Q)
		return
	while(Q.NextRow())
		var/exjob = Q.item[5] ? "[Q.item[5]]" : ""
		existing["[Q.item[1]]|[Q.item[2]]|[Q.item[3]]|[Q.item[4]]|[exjob]"] = TRUE
	qdel(Q)

	var/imported_full = 0
	var/skipped_full = 0
	var/expired_full = 0
	var/imported_job = 0
	var/skipped_job = 0

	try
		var/savefile/B = new("data/banlist.bdb")
		B.cd = "/base"
		var/list/folders = B.dir.Copy()
		for(var/folder in folders)
			B.cd = "/base/[folder]"
			var/bkey_raw = B["key"]
			if(!bkey_raw)
				skipped_full++
				continue
			var/bid_raw = B["id"]
			var/bip_raw = B["ip"]
			var/breason_raw = B["reason"]
			var/bby_raw = B["bannedby"]
			var/bip = bip_raw ? "[bip_raw]" : ""
			var/breason = breason_raw ? "[breason_raw]" : ""
			var/bby = bby_raw ? "[bby_raw]" : ""
			var/bcid = bid_raw ? "[bid_raw]" : ""
			var/ck = ckey("[bkey_raw]")
			var/btemp = B["temp"]
			var/bminutes = B["minutes"]
			var/bantype_str = "PERMABAN"
			var/duration = -1
			if(btemp)
				if(!isnum(bminutes))
					expired_full++
					continue
				var/remaining = round(bminutes - (world.realtime / 10) / 60)
				if(remaining <= 0)
					expired_full++
					continue
				bantype_str = "TEMPBAN"
				duration = remaining
			var/dedup = "[ck]|[bantype_str]|[bip]|[bcid]|"
			if(existing[dedup])
				skipped_full++
				continue
			existing[dedup] = TRUE
			var/exp_string = (duration > 0) ? "Now() + INTERVAL [duration] MINUTE" : "Now()"
			var/ackey = ckey(bby)
			if(!ackey)
				ackey = "legacy_import"
			var/sql = "INSERT INTO erro_ban (`bantime`,`serverip`,`bantype`,`reason`,`job`,`duration`,`rounds`,`expiration_time`,`ckey`,`computerid`,`ip`,`a_ckey`,`a_computerid`,`a_ip`,`who`,`adminwho`,`edits`,`unbanned`) VALUES (Now(), '', '[bantype_str]', '[sql_sanitize_text(breason)]', null, [duration], 0, [exp_string], '[ck]', '[sql_sanitize_text(bcid)]', '[sql_sanitize_text(bip)]', '[ackey]', '', '', '', 'legacy import', '', null)"
			var/datum/db_query/IQ = SSdbcore.NewQuery(sql)
			if(IQ.Execute())
				imported_full++
			qdel(IQ)
	catch(var/exception/e)
		to_chat(src, SPAN_CLASS("error", "Failed reading data/banlist.bdb: [e]"))

	try
		var/savefile/J = new("data/job_full.ban")
		var/list/joblist = list()
		from_save(J["keys[0]"], joblist)
		if(islist(joblist))
			for(var/entry in joblist)
				var/estr = "[entry]"
				var/dash = findtext(estr, " - ")
				if(!dash)
					skipped_job++
					continue
				var/jck = ckey(copytext(estr, 1, dash))
				var/rest = copytext(estr, dash + 3)
				var/hash = findtext(rest, " ## ")
				var/jobtitle = hash ? copytext(rest, 1, hash) : rest
				var/jreason = hash ? copytext(rest, hash + 4) : ""
				if(!jck || !jobtitle)
					skipped_job++
					continue
				var/job_sql = istext(jobtitle) ? "'[sql_sanitize_text(jobtitle)]'" : "null"
				var/dedup = "[jck]|JOB_PERMABAN|||[jobtitle]"
				if(existing[dedup])
					skipped_job++
					continue
				existing[dedup] = TRUE
				var/sql = "INSERT INTO erro_ban (`bantime`,`serverip`,`bantype`,`reason`,`job`,`duration`,`rounds`,`expiration_time`,`ckey`,`computerid`,`ip`,`a_ckey`,`a_computerid`,`a_ip`,`who`,`adminwho`,`edits`,`unbanned`) VALUES (Now(), '', 'JOB_PERMABAN', '[sql_sanitize_text(jreason)]', [job_sql], -1, 0, Now(), '[jck]', '', '', 'legacy_import', '', '', '', 'legacy import', '', null)"
				var/datum/db_query/JQ = SSdbcore.NewQuery(sql)
				if(JQ.Execute())
					imported_job++
				qdel(JQ)
	catch(var/exception/e2)
		to_chat(src, SPAN_CLASS("error", "Failed reading data/job_full.ban: [e2]"))

	to_chat(src, SPAN_NOTICE("Legacy ban import complete: [imported_full] full bans ([skipped_full] skipped, [expired_full] expired), [imported_job] job bans ([skipped_job] skipped)."))
	log_and_message_staff("imported legacy bans into erro_ban: [imported_full] full ([skipped_full] skipped, [expired_full] expired), [imported_job] job ([skipped_job] skipped).")
