/datum/st_stat/pooled/permanent_willpower
	name = "Permanent Willpower"
	description = "A character's inner drive and competence at overcoming unfavorable odds. Used for Rolls."
	subcategory = STAT_SUBCATEGORY_WILLPOWER
	freebie_point_cost = FREEBIE_COST_WILLPOWER
	stat_flags = AFFECTS_STATS
	temporary_pool = /datum/st_stat/pooled/temporary_willpower

/datum/st_stat/pooled/temporary_willpower
	name = "Temporary Willpower"
	subcategory = STAT_SUBCATEGORY_WILLPOWER
	description = "A character's inner drive and competence at overcoming unfavorable odds. Used for spendature."
	editable = FALSE
	permanent_pool = /datum/st_stat/pooled/permanent_willpower

/datum/st_stat/pooled/gnosis
	name = "Permanent Gnosis"
	subcategory = STAT_SUBCATEGORY_GNOSIS
	freebie_point_cost = FREEBIE_COST_GNOSIS
	temporary_pool = /datum/st_stat/pooled/temporary_gnosis

/datum/st_stat/pooled/gnosis/can_see_stat(mob/owner)
	if(!get_werewolf_splat(owner))
		return FALSE
	return TRUE


/datum/st_stat/pooled/temporary_gnosis
	name = "Temporary Gnosis"
	subcategory = STAT_SUBCATEGORY_GNOSIS
	editable = FALSE
	temporary_pool = /datum/st_stat/pooled/temporary_gnosis

/datum/st_stat/pooled/temporary_gnosis/can_see_stat(mob/owner)
	if(!get_werewolf_splat(owner))
		return FALSE
	return TRUE


/datum/st_stat/pooled/rage
	name = "Permanent Rage"
	subcategory = STAT_SUBCATEGORY_RAGE
	freebie_point_cost = FREEBIE_COST_RAGE
	temporary_pool = /datum/st_stat/pooled/temporary_rage

/datum/st_stat/pooled/rage/can_see_stat(mob/owner)
	if(!get_werewolf_splat(owner))
		return FALSE
	return TRUE


/datum/st_stat/pooled/temporary_rage
	name = "Temporary Rage"
	subcategory = STAT_SUBCATEGORY_RAGE
	editable = FALSE
	permanent_pool = /datum/st_stat/pooled/temporary_rage

/datum/st_stat/pooled/temporary_rage/can_see_stat(mob/owner)
	if(!get_werewolf_splat(owner))
		return FALSE
	return TRUE


/// Prompts the user to burn an amount of willpower then returns the amount spent.
/mob/living/proc/prompt_burn_willpower(amount = 1)
	if(st_get_stat(STAT_TEMPORARY_WILLPOWER) < amount)
		return 0
	var/choices = list(
		"Burn Willpower" = image(icon = 'modular_darkpack/modules/storyteller_stats/icons/assets.dmi', icon_state = "willpower"),
		"No" = image(icon = 'icons/hud/radial.dmi', icon_state = "radial_no"),
	)

	var/chosen_option = show_radial_menu(src, src, choices, radius = 36, tooltips = TRUE)
	if(chosen_option == "Burn Willpower")
		st_change_stat(STAT_TEMPORARY_WILLPOWER, -amount)
		to_chat(src, span_warning("You burn [amount] willpower."))
		return amount

	return 0
