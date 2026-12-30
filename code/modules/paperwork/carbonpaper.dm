/obj/item/paper/carbon
	name = "sheet of paper"
	icon_state = "paper_stack"
	item_state = "paper"
	var/copied = 0
	var/iscopy = 0


/obj/item/paper/carbon/on_update_icon()
	if(iscopy)
		if(info)
			icon_state = "cpaper_words"
			return
		icon_state = "cpaper"
	else if (copied)
		if(info)
			icon_state = "paper_words"
			return
		icon_state = "paper"
	else
		if(info)
			icon_state = "paper_stack_words"
			return
		icon_state = "paper_stack"



/obj/item/paper/carbon/verb/removecopy()
	set name = "Remove carbon-copy"
	set category = "Object"
	set src in usr

	if (copied == 0)
		var/obj/item/paper/carbon/c = src
		var/copycontents = c.info
		var/obj/item/paper/carbon/copy = new /obj/item/paper/carbon (usr.loc)
		copy.language = language
		// <font>
		if(info)
			copycontents = replacetext(copycontents, "<font face=\"[c.deffont]\" color=", "<font face=\"[c.deffont]\" nocolor=")	//state of the art techniques in action
			copycontents = replacetext(copycontents, "<font face=\"[c.crayonfont]\" color=", "<font face=\"[c.crayonfont]\" nocolor=")	//This basically just breaks the existing color tag, which we need to do because the innermost tag takes priority.
			copy.info += copycontents
			copy.info += "</font>"
			copy.SetName("Copy - " + c.name)
			copy.fields = c.fields
			copy.updateinfolinks()
		to_chat(usr, SPAN_NOTICE("You tear off the carbon-copy!"))
		c.copied = 1
		copy.iscopy = 1
		copy.update_icon()
		c.update_icon()
	else
		to_chat(usr, "There are no more carbon copies attached to this paper!")

/obj/item/paper/carbon/cursedform
	name = "Form - Inventory Requisition r10.7.1E"
	desc = "A general request form with a worrying typography. Something about burning it feels tempting and deeply wrong."
	info = {"<font face="Comic Sans MS" color="#DA0000"><b><center><I><B>Form - Inventory Requisition r10.7.1E</I></B></center><center>General Request Form</center><br><center><B>General</B></center><br>Name: \[field\]<br>Department: \[field\]<br>Departmental Rank: \[field\]<br>Organization (if not Foundation): \[field\]<br>Date: \[field\]<br><br><center><B>Requested Item(s)</B></center><br>Requested Item(s): \[field\]<br>Quantity: \[field\]<br>Reason for request: \[field\]<br>Is this replacement equipment?: \[field\]<br>If yes, specify equipment and reason for replacement: \[field\]<br><br><center><B>Authorization</B></center><br>Authorizing Department: \[field\]<br>Authorizing Dept. Head: \[field\]<br><br><center><B>Contact and Delivery</B></center><br>Internal Address of requesting party (do not leave blank): \[field\]<br>Delivery location or department: \[field\]<br><br>Foundation Employee Identification Number: \[field\]<br><U>Signature of Requester and Date</U><br>\[field\]<br><br>Authorizor's Foundation Employee Identification Number: \[field\]<br><U>Authorizing Signature and Date (include authorizing department's stamp below)</U><br>\[field\]<br><br><center><B>Shipping Department Only</B></center><br><center><I>(Do not write below this line)</I></center><br>Foundation Purchasing Approval Code: \[field\]<br>Foundation Employee Identification Number: \[field\]<br>Receiving Shipping Employee: \[field\]<br><U>Signature and Date</U><br>\[field\]</b></font>"}

/obj/item/paper/carbon/cursedform/burnpaper(obj/item/flame/P, mob/user)
	..()
	if(isliving(user))
		var/mob/living/L = user
		L.visible_message(SPAN_DANGER("[L] convulses as the very letters of \the [src] sear themselves into their eyes!"), SPAN_DANGER("You convulse as the very letters of \the [src] sear themselves into your eyes!"))
		L.Weaken(3)
		L.adjustBrainLoss(5)
