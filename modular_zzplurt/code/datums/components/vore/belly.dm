/obj/vore_belly
	var/list/message_timers = list() // Per-prey message cooldowns for digest modes

	// Auto-transfer settings
	var/autotransfer_enabled = FALSE
	var/obj/vore_belly/autotransfer_target = null
	var/autotransfer_delay = 60 SECONDS // How long before transfer
	var/autotransfer_timer = 0 // Current timer for each prey

	// SPLURT MODULAR EDIT START - Chomp/Vorestation port
	// Per-prey egg gestation timers
	var/list/egg_timers = list()
	// Target size for the Shrink/Grow/Size Steal modes
	var/shrink_grow_size = DEFAULT_SHRINK_GROW_SIZE
	// Egg mode settings
	var/egg_name = null
	var/egg_type = /obj/item/storage/vore_egg
	var/egg_gestation = DEFAULT_EGG_GESTATION
	// Struggle mode transition chances (Chomp/Vorestation style): a prey that
	// fails to escape may shift the belly into digest/absorb mode, or get
	// transferred to the auto-transfer target belly.
	var/digest_chance = 0
	var/absorb_chance = 0
	var/transfer_chance = 0
	// If false, bystanders can't hear prey struggling
	var/public_struggle = TRUE
	// Custom examine messages shown when this belly is bulging with prey
	var/list/examine_messages
	// SPLURT MODULAR EDIT END

/obj/vore_belly/process(seconds_per_tick)
	. = ..()
	handle_autotransfer(seconds_per_tick)

/obj/vore_belly/ui_data(mob/user)
	. = ..()

	// Auto-transfer settings
	.["autotransfer_enabled"] = autotransfer_enabled
	.["autotransfer_target"] = autotransfer_target ? REF(autotransfer_target) : null
	.["autotransfer_target_name"] = autotransfer_target ? autotransfer_target.name : null
	.["autotransfer_delay"] = autotransfer_delay / 10 // Convert to seconds for display

	// SPLURT MODULAR EDIT START - Chomp/Vorestation port
	// Shrink/Grow/Size Steal settings
	.["shrink_grow_size"] = shrink_grow_size
	// Egg mode settings
	.["egg_name"] = egg_name
	.["egg_gestation"] = egg_gestation / 10 // Convert to seconds for display
	// Struggle transition chances
	.["digest_chance"] = digest_chance
	.["absorb_chance"] = absorb_chance
	.["transfer_chance"] = transfer_chance
	.["public_struggle"] = public_struggle
	// SPLURT MODULAR EDIT END

	.["messages"] += list(
		"drain_messages_owner" = drain_messages_owner || GLOB.drain_messages_owner,
		"drain_messages_prey" = drain_messages_prey || GLOB.drain_messages_prey,
		"heal_messages_owner" = heal_messages_owner || GLOB.heal_messages_owner,
		"heal_messages_prey" = heal_messages_prey || GLOB.heal_messages_prey,
	)

/obj/vore_belly/ui_modify_var(var_name, value)
	. = ..()
	switch(var_name)
		// Auto-transfer settings
		if("autotransfer_enabled")
			autotransfer_enabled = !autotransfer_enabled
			if(!autotransfer_enabled)
				autotransfer_timer = 0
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

		// SPLURT MODULAR EDIT START - Chomp/Vorestation port
		// Shrink/Grow/Size Steal settings
		if("shrink_grow_size")
			shrink_grow_size = clamp(value, RESIZE_TINY, RESIZE_MACRO)
		// Egg mode settings
		if("egg_name")
			egg_name = STRIP_HTML_SIMPLE(value, MAX_NAME_LEN)
			if(!egg_name)
				egg_name = null
		if("egg_gestation")
			egg_gestation = clamp(value * 10, 300, 36000) // 30 seconds to 1 hour
		// Struggle transition chances
		if("digest_chance")
			digest_chance = clamp(value, 0, 100)
		if("absorb_chance")
			absorb_chance = clamp(value, 0, 100)
		if("transfer_chance")
			transfer_chance = clamp(value, 0, 100)
		if("public_struggle")
			public_struggle = !public_struggle
		// SPLURT MODULAR EDIT END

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

	// Increment timer
	autotransfer_timer += seconds_per_tick

	// Check if it's time to transfer
	if(autotransfer_timer >= autotransfer_delay)
		autotransfer_timer = 0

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

///////////////////////////// SPLURT MODULAR EDIT START /////////////////////////////
// Chomp/Vorestation port: egg gestation, struggle transitions, examine messages
///////////////////////////// SPLURT MODULAR EDIT END ///////////////////////////////

/// Accumulates gestation time for each prey in an Egg-mode belly and lays them
/// once the belly's gestation timer is up. Driven by /datum/digest_mode/egg.
/obj/vore_belly/proc/handle_egg_gestation(seconds_per_tick)
	if(!LAZYLEN(contents))
		return

	// Snapshot the contents: lay_egg() forceMoves prey out mid-loop
	for(var/mob/living/L as anything in contents.Copy())
		if(!L || L.loc != src) // already gone (deleted, transferred, etc)
			continue
		// Absorbed prey can't be laid
		if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			continue
		// Respect the prey's egg preference
		if(!L.vore_can_egg())
			continue

		egg_timers[REF(L)] += seconds_per_tick
		if(egg_timers[REF(L)] >= egg_gestation)
			egg_timers -= REF(L)
			lay_egg(L)

/// Gestation complete: move the prey out of the belly and into a fresh egg
/// at the owner's feet. Ported (in simplified form) from Vorestation's egg
/// digest mode and Chomp's put_in_egg.
/obj/vore_belly/proc/lay_egg(mob/living/L)
	var/mob/living/living_parent = owner.parent

	var/obj/item/storage/vore_egg/EGG = new egg_type(get_turf(living_parent))
	if(!istype(EGG))
		qdel(EGG)
		return

	EGG.egg_name = egg_name
	if(egg_name)
		EGG.name = egg_name

	// Moving the prey out of the belly cleans up their traits in /Exited
	L.forceMove(EGG)

	// Personalize the description after Entered() sets the base one
	EGG.desc = initial(EGG.desc) + " You can feel [L] moving inside. It smells faintly of [living_parent]."

	to_chat(living_parent, span_notice(get_egg_messages_owner(L)))
	to_chat(L, span_notice(get_egg_messages_prey(L)))
	living_parent.visible_message(span_warning("[living_parent] lays an egg!"))

	living_parent.log_message("laid [key_name(L)] as an egg.", LOG_ATTACK)
	L.log_message("was laid as an egg by [key_name(living_parent)].", LOG_VICTIM)

/// Chomp/Vorestation-style struggle transitions: when prey fails to break out
/// of a belly, the belly may roll to shift into a more aggressive mode, or to
/// shunt the prey into the auto-transfer target belly. First success wins.
/// Called from /obj/vore_belly/container_resist_act.
/obj/vore_belly/proc/handle_struggle_transition(mob/living/prey, mob/living/living_parent)
	// Transfer first - the prey gets sloshingly relocated
	if(prob(transfer_chance) && autotransfer_enabled && istype(autotransfer_target) && autotransfer_target != src && autotransfer_target.owner == owner)
		to_chat(living_parent, span_warning("You feel [prey] slip from your [LOWER_TEXT(name)] into your [LOWER_TEXT(autotransfer_target.name)]."))
		to_chat(prey, span_warning("You're sloshed from [living_parent]'s [LOWER_TEXT(name)] into their [LOWER_TEXT(autotransfer_target.name)]!"))
		prey.forceMove(autotransfer_target)
		return TRUE

	// Then digestion
	if(prob(digest_chance))
		digest_mode = GLOB.digest_modes[DIGEST_MODE_DIGEST]
		to_chat(living_parent, span_warning(get_mode_shift_messages_owner(prey)))
		to_chat(prey, span_warning(get_mode_shift_messages_prey(prey)))
		return TRUE

	// Finally absorption
	if(prob(absorb_chance))
		digest_mode = GLOB.digest_modes[DIGEST_MODE_ABSORB]
		to_chat(living_parent, span_warning(get_mode_shift_messages_owner(prey)))
		to_chat(prey, span_warning(get_mode_shift_messages_prey(prey)))
		absorb(prey)
		return TRUE

	return FALSE

/// Returns an examine message for bystanders looking at a belly with prey in
/// it, or null. Ported from Chomp's belly examine messages.
/obj/vore_belly/proc/get_examine_msg(mob/user)
	if(!LAZYLEN(contents))
		return null
	var/list/raw_messages = examine_messages || GLOB.belly_examine_messages
	if(!LAZYLEN(raw_messages))
		return null
	var/prey_to_show = contents[1]
	if(LAZYLEN(contents) > 1)
		prey_to_show = english_list(contents)
	return span_warning(format_message(pick(raw_messages), prey_to_show))

///////////////////////////// SPLURT MODULAR EDIT END ///////////////////////////////
