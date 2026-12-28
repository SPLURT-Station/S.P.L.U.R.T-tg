/obj/vore_belly
	var/list/message_timers = list() // Per-prey message cooldowns for digest modes

	// Extra damage types (Rogue Star)
	var/oxy_damage = 0
	var/tox_damage = 0
	var/clone_damage = 0
	var/nutrition_percent = 100

	// Contamination settings (Rogue Star)
	var/contaminates = FALSE
	var/contamination_color = "green"
	var/contamination_flavor = "Generic"

	// Multi-reagent belly settings (Rogue Star / CHOMPStation)
	var/reagent_chosen = "Water"
	var/list/reagent_choices = list("Water" = /datum/reagent/water, "Acid" = /datum/reagent/toxin/acid)
	var/reagent_mode_flags = 0

	// Fullscreen colorized overlays (Rogue Star)
	var/belly_fullscreen = ""
	var/belly_fullscreen_color = "#823232"
	var/belly_fullscreen_color2 = "#ffffff"
	var/belly_fullscreen_color3 = "#823232"
	var/belly_fullscreen_color4 = "#ffffff"
	var/belly_fullscreen_alpha = 255
	var/colorization_enabled = TRUE

	// Idle belly emotes (Rogue Star)
	var/emote_active = FALSE
	var/emote_time = 60 SECONDS
	var/emote_timer = 0

	// Auto-transfer settings
	var/autotransfer_enabled = FALSE
	var/obj/vore_belly/autotransfer_target = null
	var/autotransfer_delay = 60 SECONDS // How long before transfer
	var/autotransfer_chance = 100 // Percent chance to transfer when timer fires
	var/autotransfer_timer = 0 // Current timer in deciseconds

/obj/vore_belly/process(seconds_per_tick)
	. = ..()
	handle_autotransfer(seconds_per_tick)
	handle_idle_emotes(seconds_per_tick)

/obj/vore_belly/ui_data(mob/user)
	. = ..()

	// Extra damage & nutrition settings (Rogue Star)
	.["oxy_damage"] = oxy_damage
	.["tox_damage"] = tox_damage
	.["clone_damage"] = clone_damage
	.["nutrition_percent"] = nutrition_percent

	// Contamination settings (Rogue Star)
	.["contaminates"] = contaminates
	.["contamination_color"] = contamination_color
	.["contamination_flavor"] = contamination_flavor

	// Fullscreen overlay settings (Rogue Star)
	.["belly_fullscreen"] = belly_fullscreen
	.["belly_fullscreen_color"] = belly_fullscreen_color
	.["belly_fullscreen_color2"] = belly_fullscreen_color2
	.["belly_fullscreen_color3"] = belly_fullscreen_color3
	.["belly_fullscreen_color4"] = belly_fullscreen_color4
	.["belly_fullscreen_alpha"] = belly_fullscreen_alpha
	.["colorization_enabled"] = colorization_enabled
	.["rs_fullscreen_states"] = GLOB.rs_belly_fullscreen_states

	// Idle emote settings (Rogue Star)
	.["emote_active"] = emote_active
	.["emote_time"] = emote_time / 10

	// Auto-transfer settings
	.["autotransfer_enabled"] = autotransfer_enabled
	.["autotransfer_target"] = autotransfer_target ? REF(autotransfer_target) : null
	.["autotransfer_target_name"] = autotransfer_target ? autotransfer_target.name : null
	.["autotransfer_delay"] = autotransfer_delay / 10 // Convert to seconds for display
	.["autotransfer_chance"] = autotransfer_chance

	.["messages"] += list(
		"drain_messages_owner" = drain_messages_owner || GLOB.drain_messages_owner,
		"drain_messages_prey" = drain_messages_prey || GLOB.drain_messages_prey,
		"heal_messages_owner" = heal_messages_owner || GLOB.heal_messages_owner,
		"heal_messages_prey" = heal_messages_prey || GLOB.heal_messages_prey,
	)

/obj/vore_belly/ui_modify_var(var_name, value)
	. = ..()
	switch(var_name)
		// Extra damage & nutrition (Rogue Star)
		if("oxy_damage")
			oxy_damage = clamp(text2num(value) || 0, 0, CONFIG_GET(number/vore_max_brute_damage))
		if("tox_damage")
			tox_damage = clamp(text2num(value) || 0, 0, CONFIG_GET(number/vore_max_brute_damage))
		if("clone_damage")
			clone_damage = clamp(text2num(value) || 0, 0, CONFIG_GET(number/vore_max_brute_damage))
		if("nutrition_percent")
			nutrition_percent = clamp(text2num(value) || 0, 0, 100)
		// Contamination settings (Rogue Star)
		if("contaminates")
			contaminates = !contaminates
		if("contamination_color")
			if(istext(value))
				contamination_color = value
		if("contamination_flavor")
			if(istext(value))
				contamination_flavor = copytext_char(value, 1, 32)
		// Fullscreen colorized overlays (Rogue Star)
		if("belly_fullscreen")
			if(istext(value))
				belly_fullscreen = value
		if("belly_fullscreen_color")
			if(istext(value))
				belly_fullscreen_color = value
		if("belly_fullscreen_color2")
			if(istext(value))
				belly_fullscreen_color2 = value
		if("belly_fullscreen_color3")
			if(istext(value))
				belly_fullscreen_color3 = value
		if("belly_fullscreen_color4")
			if(istext(value))
				belly_fullscreen_color4 = value
		if("belly_fullscreen_alpha")
			belly_fullscreen_alpha = clamp(text2num(value) || 255, 0, 255)
		if("colorization_enabled")
			colorization_enabled = !colorization_enabled
		// Idle emotes (Rogue Star)
		if("emote_active")
			emote_active = !emote_active
			if(!emote_active)
				emote_timer = 0
		if("emote_time")
			var/new_time = tgui_input_number(usr, "Idle emote interval in seconds", "Emote Interval", emote_time / 10, 600, 15)
			if(new_time)
				emote_time = new_time * 10
				emote_timer = 0
		// Auto-transfer settings
		if("autotransfer_enabled")
			autotransfer_enabled = !autotransfer_enabled
			if(!autotransfer_enabled)
				autotransfer_timer = 0
		if("autotransfer_chance")
			var/new_chance = tgui_input_number(usr, "Auto-transfer chance (1-100%)", "Auto-Transfer Chance", autotransfer_chance, 100, 1)
			if(new_chance)
				autotransfer_chance = new_chance
		if("autotransfer_target")
			var/list/belly_choices = list()
			for(var/obj/vore_belly/belly as anything in owner.vore_bellies)
				if(belly != src) // Don't allow transferring to self
					belly_choices[belly.name] = belly
			if(LAZYLEN(belly_choices))
				var/choice = tgui_input_list(usr, "Select target belly for auto-transfer", "Auto-Transfer Target", belly_choices)
				if(choice)
					autotransfer_target = belly_choices[choice]
			else
				to_chat(usr, span_warning("You need at least one other belly to set as a transfer target!"))
		if("autotransfer_delay")
			var/new_delay = tgui_input_number(usr, "Transfer delay in seconds", "Auto-Transfer Delay", autotransfer_delay / 10, 300, 5)
			if(new_delay)
				autotransfer_delay = new_delay * 10 // Convert to deciseconds
				autotransfer_timer = 0 // Reset timer

/obj/vore_belly/show_fullscreen(mob/M)
	if(!M.wants_vore_fullscreen())
		return
	if(belly_fullscreen && (belly_fullscreen in GLOB.rs_belly_fullscreen_states))
		var/atom/movable/screen/fullscreen/carrier/vore/V = M.overlay_fullscreen("vore", /atom/movable/screen/fullscreen/carrier/vore)
		if(V)
			V.icon = colorization_enabled ? 'modular_zzplurt/icons/mob/screen_full_colorized_vore.dmi' : 'modular_zzplurt/icons/mob/screen_full_vore.dmi'
			V.icon_state = belly_fullscreen
			V.alpha = belly_fullscreen_alpha
			if(colorization_enabled)
				V.color = belly_fullscreen_color
		return
	return ..()

/obj/vore_belly/proc/handle_idle_emotes(seconds_per_tick)
	if(!emote_active || !LAZYLEN(contents))
		return
	emote_timer += seconds_per_tick SECONDS
	if(emote_timer < emote_time)
		return
	emote_timer = 0
	for(var/mob/living/L in contents)
		if(L.stat == DEAD)
			continue
		to_chat(L, span_notice(get_struggle_messages_inside(L)))

/// Handle automatic transfer of prey between bellies
/// Note: Transfers prey one at a time to prevent spam and allow gradual movement
/// Timer is belly-wide, not per-prey, meaning all prey transfer on the same schedule
/obj/vore_belly/proc/handle_autotransfer(seconds_per_tick)
	if(!autotransfer_enabled || !autotransfer_target)
		return

	// Make sure target belly still exists and is ours
	if(!istype(autotransfer_target) || autotransfer_target.owner != owner)
		autotransfer_enabled = FALSE
		autotransfer_target = null
		return

	// Don't transfer to ourselves
	if(autotransfer_target == src)
		return

	// Increment timer (convert seconds_per_tick to deciseconds)
	autotransfer_timer += seconds_per_tick SECONDS

	// Check if it's time to transfer
	if(autotransfer_timer >= autotransfer_delay)
		autotransfer_timer = 0

		if(!prob(autotransfer_chance))
			return

		// Transfer first prey in belly (one at a time to prevent spam)
		if(LAZYLEN(contents) > 0)
			var/atom/movable/prey = contents[1]

			// Don't transfer absorbed prey
			if(ismob(prey))
				var/mob/living/L = prey
				if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
					return // Skip this transfer cycle if first prey is absorbed

			// Do the transfer
			var/mob/living/living_parent = owner.parent
			prey.forceMove(autotransfer_target)

			// Messages
			if(ismob(prey))
				to_chat(living_parent, span_notice("You feel [prey] slide from your [name] into your [autotransfer_target.name]."))
				to_chat(prey, span_notice("You slide from [living_parent]'s [name] into their [autotransfer_target.name]!"))

			// Play transfer sound
			if(fancy_sounds && release_sound)
				owner.play_vore_sound(release_sound, "vore_sounds_release_fancy", VORE_SOUND_VOLUME)
			if(autotransfer_target.fancy_sounds && autotransfer_target.insert_sound)
				autotransfer_target.owner.play_vore_sound(autotransfer_target.insert_sound, "vore_sounds_insert_fancy", VORE_SOUND_VOLUME)

			// Show fullscreen for new belly
			if(ismob(prey))
				var/mob/M = prey
				M.clear_fullscreen("vore", FALSE)
				autotransfer_target.show_fullscreen(M)

/// Rogue Star / CHOMPStation extended belly helpers

/obj/vore_belly/proc/contaminate_atom(atom/movable/AM)
	if(!contaminates || !isitem(AM))
		return FALSE
	var/obj/item/I = AM
	I.add_atom_colour(contamination_color, TEMPORARY_COLOUR_PRIORITY)
	to_chat(usr, span_warning("[I] comes out coated in [contamination_flavor] slime."))
	return TRUE

/obj/vore_belly/proc/leave_remains(mob/living/L)
	if(!L || !owner?.parent)
		return FALSE
	var/turf/T = get_turf(owner.parent)
	if(!T)
		return FALSE
	var/obj/item/stack/sheet/bone/B = new /obj/item/stack/sheet/bone(T)
	B.name = "[L.name]'s remains"
	return TRUE

/obj/vore_belly/proc/generate_belly_reagents(amount = 1)
	if(!reagents)
		return FALSE
	var/reagent_type = /datum/reagent/water
	if(contamination_flavor == "Acid")
		reagent_type = /datum/reagent/toxin/acid
	reagents.add_reagent(reagent_type, amount)
	return TRUE

/obj/vore_belly/proc/extract_belly_reagents(obj/item/reagent_containers/container, amount = 10)
	if(!reagents || !istype(container) || !container.reagents)
		return FALSE
	return reagents.trans_to(container, amount)

/obj/vore_belly/proc/spawn_item_in_belly(item_path)
	if(!ispath(item_path, /obj/item))
		return null
	return new item_path(src)

/obj/vore_belly/proc/export_belly_json()
	return json_encode(serialize())

/obj/vore_belly/proc/import_belly_json(json_str)
	if(!istext(json_str) || !length(json_str))
		return FALSE
	var/list/data = json_decode(json_str)
	if(!islist(data))
		return FALSE
	deserialize(data)
	return TRUE

/obj/vore_belly/proc/get_fullness()
	return LAZYLEN(contents)

/obj/vore_belly/Exited(atom/movable/gone, direction)
	. = ..()
	if(contaminates && isitem(gone))
		contaminate_atom(gone)

/obj/vore_belly/digestion_death(mob/living/L)
	if(L && L.vore_can_qdel())
		leave_remains(L)
	return ..()

/obj/vore_belly/ui_modify_var(var_name, value)
	. = ..()
	switch(var_name)
		if("export_belly")
			var/json_out = export_belly_json()
			tgui_alert(usr, json_out, "Belly JSON Export")
		if("import_belly")
			var/json_in = tgui_input_text(usr, "Paste belly JSON to import:", "Belly JSON Import", multiline = TRUE)
			if(json_in)
				if(import_belly_json(json_in))
					to_chat(usr, span_notice("Belly settings imported."))
				else
					to_chat(usr, span_warning("Invalid belly JSON."))
