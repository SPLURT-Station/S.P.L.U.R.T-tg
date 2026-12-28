/datum/action/innate/vore_mode
	default_button_position = "EAST-4:22,SOUTH+1:7"

/// Rogue Star spontaneous vore helpers (slipvore, stumblevore, vertical nom)
/datum/component/vore/proc/try_slipvore(mob/living/target)
	if(!target || !parent || target == parent)
		return FALSE
	if(!LAZYLEN(vore_bellies))
		return FALSE
	var/obj/vore_belly/B = vore_bellies[1]
	if(!istype(B))
		return FALSE
	target.forceMove(B)
	B.show_fullscreen(target)
	return TRUE

/datum/component/vore/proc/try_stumblevore(mob/living/target)
	return try_slipvore(target)

/datum/component/vore/proc/try_vertical_nom(mob/living/target)
	return try_slipvore(target)

/datum/component/vore/proc/on_stumble_bump(datum/source, atom/movable/hit_atom)
	SIGNAL_HANDLER
	if(!isliving(hit_atom))
		return
	var/mob/living/pred = parent
	if(!istype(pred) || pred.stat != 0)
		return
	try_stumblevore(hit_atom)

/// Side module helpers (Rogue Star: resizing & weight)
/datum/component/vore/proc/set_belly_weight(new_weight)
	var/mob/living/L = parent
	if(!istype(L))
		return FALSE
	L.adjust_nutrition(new_weight)
	return TRUE

/datum/component/vore/proc/adjust_size_scale(multiplier = 1)
	var/mob/living/L = parent
	if(!istype(L) || multiplier <= 0)
		return FALSE
	L.transform = L.transform.Scale(multiplier)
	return TRUE

/// On-mob belly overlay helper (Rogue Star Bellies.dmi / Taur_Bellies.dmi)
/datum/component/vore/proc/get_belly_overlay_icon(taur = FALSE)
	return taur ? 'modular_zzplurt/icons/mob/Taur_Bellies.dmi' : 'modular_zzplurt/icons/mob/Bellies.dmi'
