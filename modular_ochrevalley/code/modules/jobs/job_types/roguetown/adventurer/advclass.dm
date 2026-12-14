/datum/advclass
	var/list/custom_title_options

/datum/advclass/New()
	..()
	if(!custom_title_options)
		custom_title_options = list()
	custom_title_options |= list(name)
	if(CTAG_ADVENTURER in category_tags)
		custom_title_options |= list(
			"Sellsword",
			"Wanderer",
			"Adventurer",
			"Drifter",
			"Explorer",
			"Traveler",
			"Misfit",
			"Scoundrel",
			"Knave",
			"Good-for-Nothing",
			"Pilgrim",
			"Scholar",
			)
	if(CTAG_TRADER in category_tags)
		custom_title_options |= list(
			"Peddler",
			"Trader",
			"Barterer"
			)

/datum/advclass/proc/choose_title(mob/living/carbon/human/H)
	if(!H?.client)
		return FALSE
	var/list/title_options = sortList(custom_title_options)
	if(length(title_options) < 2)
		to_chat(H, span_warning("I do not have any titles to choose from."))
		return FALSE
	var/default_title = (H.adaptive_name_title && H.adaptive_name_title != name) ? H.adaptive_name_title : title_options[1]
	var/title_choice = tgui_input_list(H, "Which title should I use?", "Job Title", null|title_options, default_title)
	if(!title_choice)
		return FALSE
	H.adaptive_name_title = title_choice
	H.advjob = title_choice
	to_chat(H, span_notice("I will be known as [H.advjob]."))
	return TRUE

/datum/advclass/proc/choose_job_title()
	set name = "Choose Job Title"
	set category = "IC"

	if(!ishuman(usr))
		return
	var/mob/living/carbon/human/H = usr
	if(world.time < H.next_homesteader_title_change)
		to_chat(H, span_warning("I must wait [round((H.next_homesteader_title_change - world.time)/600, 1)] minutes before changing my title again."))
		return
	var/datum/advclass/class = H.mind.picked_advclass
	if(class.choose_title(H))
		H.next_homesteader_title_change = world.time + HOMESTEADER_TITLE_COOLDOWN

/datum/outfit/job/roguetown/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	. = ..()
	add_verb(H, /datum/advclass/proc/choose_job_title)
