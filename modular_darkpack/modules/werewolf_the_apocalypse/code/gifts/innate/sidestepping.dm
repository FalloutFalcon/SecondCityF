/datum/action/cooldown/power/gift/sidestep
	name = "Sidestep"
	#warn do
	desc = ""
	button_icon_state = ""
	rage_cost = 1
	check_flags = AB_CHECK_CONSCIOUS
	innate_ability = TRUE

/datum/action/cooldown/power/gift/sidestep/Activate(atom/target)
	. = ..()

	new /obj/effect/umbral_hole(get_turf(owner))

/obj/effect/umbral_hole
	name = "umbral hole"
	icon = 'modular_darkpack/modules/werewolf_the_apocalypse/icons/gifts/sidestep.dmi'
	icon_state = "umbral_hole_full"
	var/atom/exit_location
	var/list/falling_effects = list()

/obj/effect/umbral_hole/Initialize(mapload)
	. = ..()
	exit_location = get_safe_random_station_turf()
	// QDEL_IN(src, 15 SECONDS)

	var/static/list/loc_connections = list(
		COMSIG_ATOM_ABSTRACT_ENTERED = PROC_REF(consume),
	)
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/effect/umbral_hole/proc/consume(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	SIGNAL_HANDLER
	sink_atom(arrived)

/obj/effect/umbral_hole/proc/sink_atom(atom/movable/sinking)
	if(istype(sinking))
		if(sinking.movement_type & FLYING)
			return TRUE

	if(sinking in contents) // Already being sunk
		return

	if(QDELING(src))
		return

	falling_effects += new /obj/effect/umbra_falling_down(get_turf(src), sinking, src)

/obj/effect/umbral_hole/Destroy(force)
	. = ..()
	QDEL_LIST(falling_effects)

/obj/effect/umbra_falling_down
	appearance_flags = parent_type::appearance_flags | KEEP_TOGETHER
	var/obj/effect/umbral_hole/owner
	/// Time in which to animate emerging from the ground
	var/animate_time = 0.5 SECONDS
	var/effect_icon = 'modular_darkpack/modules/werewolf_the_apocalypse/icons/gifts/sidestep_mask.dmi'
	var/effect_iconstate = "umbral_hole_alpha"

/obj/effect/umbra_falling_down/Initialize(mapload, atom/movable/thing, owner)
	. = ..()
	if(QDELETED(thing))
		return INITIALIZE_HINT_QDEL
	src.owner = owner
	thing.forceMove(src)
	setup(thing)

/obj/effect/umbra_falling_down/proc/setup(atom/movable/sinking)
	vis_contents += sinking
	animate(sinking, pixel_y = -32, time = animate_time, flags = ANIMATION_PARALLEL | ANIMATION_RELATIVE)

	add_filter("alpha_mask", 2, alpha_mask_filter(icon = icon(effect_icon, effect_iconstate), y = -32, flags = MASK_INVERSE))
	addtimer(CALLBACK(src, PROC_REF(release), sinking), animate_time + 0.5 SECONDS, TIMER_DELETE_ME)

/obj/effect/umbra_falling_down/proc/release(atom/movable/sinking)
	if(!QDELETED(sinking))
		sinking.pixel_y = 0
		sinking.forceMove(owner.exit_location)
	owner.falling_effects -= src
	qdel(src)

/obj/effect/umbra_falling_down/Destroy(force)
	for(var/atom/movable/thing in contents)
		thing.forceMove(owner.exit_location)
	. = ..()
