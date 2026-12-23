/datum/bt_node/ai_behavior/human_react_annoyed
	var/annoyer_key = BB_CURRENT_ANNOYER

/datum/bt_node/ai_behavior/human_react_annoyed/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/living_pawn = controller.pawn
	if(!controller.blackboard_key_exists(annoyer_key) || HAS_TRAIT(living_pawn, TRAIT_THINKING_IN_CHARACTER))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

	var/mob/living/annoyer = astype(controller.blackboard[annoyer_key])
	controller.clear_blackboard_key(annoyer_key)
	if(annoyer)
		addtimer(CALLBACK(living_pawn, TYPE_PROC_REF(/mob, face_atom), annoyer), rand(0.3 SECONDS, 0.7 SECONDS))

	var/phrase = "Wow."
	var/mob/living/carbon/human/npc/npc_pawn = astype(living_pawn)
	if(npc_pawn?.socialrole)
		phrase = npc_pawn.socialrole.get_annoyed_phrase(npc_pawn)

	if(!living_pawn.realistic_say(phrase, stop_moving = FALSE, source = REF(src)))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
