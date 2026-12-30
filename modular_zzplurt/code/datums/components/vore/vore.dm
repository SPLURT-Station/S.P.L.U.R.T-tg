/datum/action/innate/vore_mode
	default_button_position = "EAST-4:22,SOUTH+1:7"

/datum/component/vore
	var/is_slipping = FALSE
	var/slip_vore_cooldown = 0
	var/stumble_vore_cooldown = 0

/datum/component/vore/RegisterWithParent()
	. = ..()
	if(CONFIG_GET(flag/spontaneous_vore_enabled))
		RegisterSignal(parent, COMSIG_MOB_SLIPPED, PROC_REF(on_owner_slipped))
		RegisterSignal(parent, COMSIG_MOVABLE_CROSS, PROC_REF(on_owner_crossed))
		RegisterSignal(parent, COMSIG_MOVABLE_BUMP, PROC_REF(on_owner_bumped))
	RegisterSignal(parent, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(apply_belly_sprite_overlay))
	if(isliving(parent))
		ASSIGN_GAME_VERB(parent, /mob/living, vore_vertical_nom)
		ASSIGN_GAME_VERB(parent, /mob/living, vore_print_healthbars)
		ASSIGN_GAME_VERB(parent, /mob/living, vore_print_classic_healthbar)

/datum/component/vore/UnregisterFromParent()
	UnregisterSignal(parent, list(
		COMSIG_MOB_SLIPPED,
		COMSIG_MOVABLE_CROSS,
		COMSIG_MOVABLE_BUMP,
		COMSIG_ATOM_UPDATE_OVERLAYS,
	))
	if(isliving(parent))
		UNASSIGN_GAME_VERB(parent, /mob/living, vore_vertical_nom)
		UNASSIGN_GAME_VERB(parent, /mob/living, vore_print_healthbars)
		UNASSIGN_GAME_VERB(parent, /mob/living, vore_print_classic_healthbar)
	. = ..()

/datum/component/vore/load_bellies_from_prefs()
	. = ..()
	resolve_autotransfer_targets()

/// Re-links autotransfer_target references (primary + RS secondary) from saved names after load/import
/datum/component/vore/proc/resolve_autotransfer_targets()
	for(var/obj/vore_belly/B as anything in vore_bellies)
		B.autotransfer_target = null
		B.autotransfer_target_secondary = null
		if(B.autotransfer_target_name)
			for(var/obj/vore_belly/candidate as anything in vore_bellies)
				if(candidate != B && candidate.name == B.autotransfer_target_name)
					B.autotransfer_target = candidate
					break
		if(B.autotransfer_target_secondary_name)
			for(var/obj/vore_belly/candidate as anything in vore_bellies)
				if(candidate != B && candidate.name == B.autotransfer_target_secondary_name)
					B.autotransfer_target_secondary = candidate
					break

/// Respects Rogue Star allow_external_feeding on the target pred's selected belly
/datum/component/vore/feed_other_to_other(mob/living/pred, mob/living/prey)
	var/datum/component/vore/pred_comp = istype(pred) ? pred.GetComponent(/datum/component/vore) : null
	if(pred_comp?.selected_belly && !pred_comp.selected_belly.allow_external_feeding)
		to_chat(parent, span_warning("[pred]'s [LOWER_TEXT(pred_comp.selected_belly.name)] does not allow external feeding."))
		return
	return ..()

/// Clears all 5 Rogue Star fullscreen overlay layers and visual healthbar after preview timer expires
/datum/component/vore/reset_vore_fullscreen()
	var/mob/living/living_parent = parent
	if(!istype(living_parent))
		return
	living_parent.clear_fullscreen("vore", 1 SECONDS)
	living_parent.clear_fullscreen("vore_l1", 1 SECONDS)
	living_parent.clear_fullscreen("vore_l2", 1 SECONDS)
	living_parent.clear_fullscreen("vore_nc", 1 SECONDS)
	living_parent.clear_fullscreen("vore_reagents", 1 SECONDS)
	living_parent.clear_fullscreen("vore_healthbar", 1 SECONDS)

/// Safe resizing helper using SPLURT's real /mob/living/update_transform() + current_size
/datum/component/vore/proc/vore_resize_mob(mob/living/target, new_size)
	if(!istype(target) || target.current_size <= 0)
		return FALSE
	var/clamped = clamp(new_size, VORE_MIN_SIZE, VORE_MAX_SIZE)
	var/multiplier = clamped / target.current_size
	if(abs(multiplier - 1) < 0.001)
		return FALSE
	return target.update_transform(multiplier)

/// Renders on-mob belly overlay from Bellies.dmi / Taur_Bellies.dmi when enabled and holding prey
/datum/component/vore/proc/apply_belly_sprite_overlay(datum/source, list/overlays)
	SIGNAL_HANDLER
	var/mob/living/pred = parent
	if(!istype(pred))
		return
	var/datum/vore_preferences/prefs = pred.get_vore_prefs()
	if(!prefs || !prefs.read_preference(/datum/vore_pref/toggle/show_belly_sprite))
		return
	for(var/obj/vore_belly/B as anything in vore_bellies)
		if(!B.belly_sprite_enabled)
			continue
		var/fullness = B.get_fullness()
		if(fullness <= 0)
			continue
		var/list/entry = GLOB.rs_belly_sprite_states[B.belly_sprite_state]
		if(!islist(entry))
			continue
		var/list/stages = entry["stages"]
		var/stage_idx = clamp(CEILING(fullness, 1), 1, LAZYLEN(stages))
		var/mutable_appearance/MA = mutable_appearance(entry["icon"], stages[stage_idx])
		MA.color = B.belly_sprite_color
		overlays += MA

/// Spontaneous vore: Slipvore (Rogue Star slipvore_vr.dm), gated by SPONTANEOUS_VORE_ENABLED
/datum/component/vore/proc/on_owner_slipped(datum/source, knockdown_amount, slipped_on, lube_flags, paralyze, daze, force_drop)
	SIGNAL_HANDLER
	is_slipping = TRUE
	addtimer(CALLBACK(src, PROC_REF(clear_slipping)), 3 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

/datum/component/vore/proc/clear_slipping()
	is_slipping = FALSE

/datum/component/vore/proc/on_owner_crossed(datum/source, atom/movable/crossed)
	SIGNAL_HANDLER
	if(!CONFIG_GET(flag/spontaneous_vore_enabled))
		return
	if(!isliving(crossed))
		return
	var/mob/living/pred = parent
	var/mob/living/prey = crossed
	if(pred == prey || !istype(pred))
		return
	var/datum/component/vore/prey_comp = prey.GetComponent(/datum/component/vore)
	if(!prey_comp)
		return
	if(prey_comp.is_slipping && COOLDOWN_FINISHED(src, slip_vore_cooldown))
		INVOKE_ASYNC(src, PROC_REF(do_spontaneous_vore), prey, /datum/vore_pref/toggle/allow_spont_slipvore, "slips directly into", src, TRUE, prey_comp)
	else if(is_slipping && COOLDOWN_FINISHED(prey_comp, slip_vore_cooldown))
		INVOKE_ASYNC(prey_comp, PROC_REF(do_spontaneous_vore), pred, /datum/vore_pref/toggle/allow_spont_slipvore, "slips directly into", prey_comp, TRUE, src)

/// Spontaneous vore: Stumblevore (Rogue Star stumblevore_vr.dm), gated by SPONTANEOUS_VORE_ENABLED
/datum/component/vore/proc/on_owner_bumped(datum/source, atom/movable/hit_atom)
	SIGNAL_HANDLER
	if(!CONFIG_GET(flag/spontaneous_vore_enabled))
		return
	if(!isliving(hit_atom))
		return
	var/mob/living/stumbling = parent
	var/mob/living/bumped = hit_atom
	if(!istype(stumbling) || stumbling == bumped || stumbling.stat != 0)
		return
	if(stumbling.move_intent != MOVE_INTENT_RUN)
		return
	var/confused = stumbling.has_status_effect(/datum/status_effect/confusion)
	var/blind = stumbling.has_status_effect(/datum/status_effect/grouped/blindness)
	if(!confused && !blind)
		return
	if(!prob(50))
		return
	var/datum/component/vore/bumped_comp = bumped.GetComponent(/datum/component/vore)
	if(!bumped_comp || !COOLDOWN_FINISHED(bumped_comp, stumble_vore_cooldown))
		return
	INVOKE_ASYNC(bumped_comp, PROC_REF(do_spontaneous_vore), stumbling, /datum/vore_pref/toggle/allow_spont_stumblevore, "stumbles headfirst into", bumped_comp, FALSE, null)

/// Runs spontaneous vore asynchronously (may sleep via tgui prompts), then applies cooldowns/reset flags as appropriate.
/datum/component/vore/proc/do_spontaneous_vore(mob/living/prey, pref_type, verb_phrase, datum/component/vore/cooldown_owner, is_slip, datum/component/vore/flag_owner)
	if(!try_spontaneous_vore(prey, pref_type, verb_phrase))
		return
	if(flag_owner)
		flag_owner.is_slipping = FALSE
	if(!cooldown_owner)
		return
	if(is_slip)
		COOLDOWN_START(cooldown_owner, slip_vore_cooldown, 5 SECONDS)
	else
		COOLDOWN_START(cooldown_owner, stumble_vore_cooldown, 5 SECONDS)

/// Shared preference-checked spontaneous vore executor (no raw unconsented forceMove)
/datum/component/vore/proc/try_spontaneous_vore(mob/living/prey, pref_type, verb_phrase = "slides into")
	if(!CONFIG_GET(flag/spontaneous_vore_enabled))
		return FALSE
	var/mob/living/pred = parent
	if(!istype(pred) || !istype(prey) || pred == prey || !selected_belly)
		return FALSE
	var/datum/vore_preferences/pred_prefs = pred.get_vore_prefs()
	var/datum/vore_preferences/prey_prefs = prey.get_vore_prefs()
	if(!pred_prefs || !prey_prefs)
		return FALSE
	if(!pred_prefs.read_preference(pref_type) || !prey_prefs.read_preference(pref_type))
		return FALSE
	if(!check_vore_preferences(pred, pred, prey, assume_active_consent = TRUE))
		return FALSE
	prey.forceMove(selected_belly)
	pred.visible_message(
		span_warning("[prey] [verb_phrase] [pred]'s [LOWER_TEXT(selected_belly.name)]!"),
		pref_to_check = /datum/preference/toggle/erp/vore_enable,
	)
	return TRUE

/// Vertical Nom verb (Rogue Star vertical_nom_vr.dm)
GAME_VERB_DESC(/mob/living, vore_vertical_nom, "Nom from Above", "Pull someone up from an open space below you into your selected belly.", "IC")
	var/datum/component/vore/pred_comp = GetComponent(/datum/component/vore)
	if(!pred_comp || !pred_comp.selected_belly)
		to_chat(src, span_warning("You don't have a belly selected."))
		return
	if(stat || incapacitated)
		to_chat(src, span_warning("You cannot do that right now."))
		return
	var/datum/vore_preferences/pred_prefs = get_vore_prefs()
	if(!pred_prefs || !pred_prefs.read_preference(/datum/vore_pref/toggle/allow_spont_vertical_nom))
		to_chat(src, span_warning("Enable Vertical Nom in your Vore Preferences first."))
		return

	var/list/targets = list()
	for(var/turf/T in range(1, src))
		if(!isopenspaceturf(T))
			continue
		var/turf/below = T
		var/depth = 0
		while(isopenspaceturf(below) && depth < 10)
			below = GET_TURF_BELOW(below)
			depth++
		if(!below)
			continue
		for(var/mob/living/L in below)
			if(L == src)
				continue
			var/datum/vore_preferences/prey_prefs = L.get_vore_prefs()
			if(prey_prefs?.read_preference(/datum/vore_pref/toggle/allow_spont_vertical_nom))
				targets += L

	if(!LAZYLEN(targets))
		to_chat(src, span_notice("No eligible targets found below."))
		return

	var/mob/living/target = tgui_input_list(src, "Select a target below:", "Nom from Above", targets)
	if(!target)
		return
	if(!check_vore_preferences(src, src, target))
		return

	to_chat(target, span_warning("You feel yourself being pulled upward by something..."))
	var/start_loc = target.loc
	if(!do_after(src, 5 SECONDS, src))
		return
	if(target.loc != start_loc)
		to_chat(src, span_notice("They got away."))
		return
	if(target.buckled)
		target.buckled.unbuckle_mob(target)
	target.visible_message(
		span_warning("[target] suddenly disappears upward!"),
		span_danger("You are dragged above and pulled into [src]'s [LOWER_TEXT(pred_comp.selected_belly.name)]!"),
	)
	to_chat(src, span_notice("You snatch [target] into your [LOWER_TEXT(pred_comp.selected_belly.name)]."))
	target.forceMove(pred_comp.selected_belly)

/// Chat healthbar verbs (Rogue Star chat_healthbar.dm)
GAME_VERB(/mob/living, vore_print_healthbars, "Print Prey Healthbars", "IC")
	var/datum/component/vore/comp = GetComponent(/datum/component/vore)
	if(!comp || !LAZYLEN(comp.vore_bellies))
		to_chat(src, span_warning("You don't have any bellies."))
		return
	var/found = FALSE
	for(var/obj/vore_belly/B as anything in comp.vore_bellies)
		if(!LAZYLEN(B.contents))
			continue
		var/announced = FALSE
		for(var/mob/living/L in B.contents)
			if(!announced)
				to_chat(src, span_notice("[B.digest_mode?.name || "Safe"] - Within [B.name]:"))
				announced = TRUE
			L.chat_healthbar(src, TRUE)
			found = TRUE
	if(!found)
		to_chat(src, span_warning("There are no mobs in any of your bellies."))

GAME_VERB(/mob/living, vore_print_classic_healthbar, "Print Classic Vore Healthbar", "IC")
	if(!istype(loc, /obj/vore_belly))
		to_chat(src, span_warning("You aren't inside a belly."))
		return
	chat_healthbar(src, TRUE)
