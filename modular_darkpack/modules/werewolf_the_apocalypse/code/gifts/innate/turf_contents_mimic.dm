/// Basically exists to compile a list of appearances to display to all status displays
/obj/effect/abstract/turf_contents_mimic
	#warn for testing
	// mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = parent_type::appearance_flags | KEEP_TOGETHER
	vis_flags = VIS_INHERIT_PLANE|VIS_INHERIT_LAYER
	dir = NORTH
	/// Tracks the turf we are recording
	VAR_PRIVATE/turf/copy_turf
	/// Tracks who we're displaying
	VAR_FINAL/list/atom/displaying = list()

/obj/effect/abstract/turf_contents_mimic/Initialize(mapload)
	. = ..()
	setup(get_step(get_turf(src), SOUTH))

/obj/effect/abstract/turf_contents_mimic/Destroy()
	for(var/thing in displaying)
		remove_from_display(thing)
	return ..()

/obj/effect/abstract/turf_contents_mimic/proc/setup(turf/new_turf)
	copy_turf = new_turf

	RegisterSignal(copy_turf, COMSIG_ATOM_ENTERED, PROC_REF(turf_entered))
	RegisterSignal(copy_turf, COMSIG_ATOM_EXITED, PROC_REF(turf_exited))

	for(var/atom/existing in copy_turf)
		turf_entered(copy_turf, existing)

	add_to_display(copy_turf)

/obj/effect/abstract/turf_contents_mimic/proc/turf_entered(datum/source, atom/movable/entered)
	SIGNAL_HANDLER
	add_to_display(entered)

/obj/effect/abstract/turf_contents_mimic/proc/turf_exited(datum/source, atom/movable/exited)
	SIGNAL_HANDLER
	remove_from_display(exited)

/obj/effect/abstract/turf_contents_mimic/proc/add_to_display(atom/thing)
	if(displaying[thing])
		return

	displaying[thing] = new /obj/effect/abstract/turf_contents_mimic_appearance_holder(src, thing)
	RegisterSignals(thing, list(
		COMSIG_ATOM_POST_DIR_CHANGE,
		COMSIG_ATOM_UPDATED_ICON,
		COMSIG_CARBON_APPLY_OVERLAY,
		COMSIG_CARBON_REMOVE_OVERLAY,
		COMSIG_LIVING_POST_UPDATE_TRANSFORM,
		COMSIG_LIVING_CHAT_INDICATOR_UPDATED,
		COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE,
	), PROC_REF(thing_changed))
	RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(remove_from_display))
	vis_contents += displaying[thing]

/obj/effect/abstract/turf_contents_mimic/proc/remove_from_display(atom/movable/thing)
	SIGNAL_HANDLER

	if(!displaying[thing])
		return

	UnregisterSignal(thing, list(
		COMSIG_ATOM_POST_DIR_CHANGE,
		COMSIG_ATOM_UPDATED_ICON,
		COMSIG_CARBON_APPLY_OVERLAY,
		COMSIG_CARBON_REMOVE_OVERLAY,
		COMSIG_LIVING_POST_UPDATE_TRANSFORM,
		COMSIG_LIVING_CHAT_INDICATOR_UPDATED,
		COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZE,
		COMSIG_QDELETING,
	))
	vis_contents -= displaying[thing]
	qdel(displaying[thing])
	displaying -= thing

/obj/effect/abstract/turf_contents_mimic/proc/thing_changed(atom/source)
	SIGNAL_HANDLER

	var/obj/effect/abstract/turf_contents_mimic_appearance_holder/holder = displaying[source]
	holder.copy_appearance(source)

/obj/effect/abstract/turf_contents_mimic/proc/can_copy(atom/thing)
	return TRUE

/obj/effect/abstract/turf_contents_mimic/camera
	pixel_y = -8

/obj/effect/abstract/turf_contents_mimic/camera/can_copy(atom/thing)
	. = ..()
	if(HAS_TRAIT(thing, TRAIT_GREENSCREEN))
		return FALSE

/// Basically exists to hold an appearance that we can slot into vis_contents
/obj/effect/abstract/turf_contents_mimic_appearance_holder
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/abstract/turf_contents_mimic_appearance_holder/Initialize(mapload, atom/to_copy)
	. = ..()
	if(istype(to_copy))
		copy_appearance(to_copy)

/obj/effect/abstract/turf_contents_mimic_appearance_holder/proc/copy_appearance(atom/from)
	var/mutable_appearance/copy = copy_appearance_filter_overlays(from.appearance)
	// if they have keep apart overlays we NEED to manually propogate the mask
	for(var/mutable_appearance/subcopy as anything in list() + copy.underlays + copy.overlays)
		if(subcopy.appearance_flags & KEEP_APART)
			subcopy.filters |= loc.filters // where loc = the display
	appearance = copy
	var/display_dir = ISDIAGONALDIR(loc.dir) ? EWCOMPONENT(loc.dir) : loc.dir
	var/from_dir = ISDIAGONALDIR(from.dir) ? EWCOMPONENT(from.dir) : from.dir
	switch(display_dir)
		if(NORTH)
			pass() // it just works
		if(EAST)
			dir = turn(from_dir, 90)
		if(SOUTH)
			dir = turn(from_dir, 180)
		if(WEST)
			dir = turn(from_dir, 270)

	pixel_y = from.pixel_y
	pixel_x = from.pixel_x

	// appearance copies these so we need to manually set them
	vis_flags |= VIS_INHERIT_PLANE|VIS_INHERIT_LAYER|VIS_INHERIT_ID // is vis_inherit recursive?
