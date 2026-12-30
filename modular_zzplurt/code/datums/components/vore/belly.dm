// Modular Rogue Star / CHOMPStation belly system extensions for /obj/vore_belly

// Prebuilt sludge overlays mapped to exact icon_states in modular_zzplurt/icons/effects/sludgeoverlay_vr.dmi
GLOBAL_LIST_INIT(rs_gurgled_overlays, init_rs_gurgled_overlays())

/proc/init_rs_gurgled_overlays()
	var/list/overlays = list()
	for(var/col in GLOB.rs_contamination_colors)
		overlays[col] = mutable_appearance('modular_zzplurt/icons/effects/sludgeoverlay_vr.dmi', col)
	return overlays

/// Real digestion remains (species-specific bones & skulls using bones_vr.dmi)
/obj/item/digestion_remains
	name = "bone"
	desc = "A bleached bone. It's hard to tell what species it came from."
	icon = 'modular_zzplurt/icons/obj/bones_vr.dmi'
	icon_state = "generic-1"
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_SMALL
	var/pred_ckey
	var/pred_name

/obj/item/digestion_remains/Initialize(mapload, mob/living/pred)
	. = ..()
	if(!mapload && pred)
		pred_ckey = pred.ckey
		pred_name = pred.name

/obj/item/digestion_remains/attack_self(mob/user, modifiers)
	if(isliving(user))
		var/mob/living/L = user
		if(L.combat_mode)
			to_chat(user, span_warning("As you squeeze the [name], it crumbles into dust!"))
			qdel(src)
			return TRUE
	return ..()

/obj/item/digestion_remains/organic
	icon_state = "generic-1"

/obj/item/digestion_remains/organic/Initialize(mapload, mob/living/pred)
	. = ..()
	icon_state = pick("generic-1", "generic-2", "generic-3", "generic-4")

/obj/item/digestion_remains/organic/ribcage
	name = "ribcage"
	desc = "A bleached ribcage. It's seen better times."
	icon_state = "ribcage"

/obj/item/digestion_remains/organic/skull
	name = "skull"
	desc = "A bleached skull. Seems like it belonged to a human."
	icon_state = "skull"

/obj/item/digestion_remains/organic/skull/felinid
	desc = "A bleached skull. Seems like it belonged to a felinid."
	icon_state = "skull_taj"

/obj/item/digestion_remains/organic/skull/lizard
	desc = "A bleached skull. Seems like it belonged to a lizardperson."
	icon_state = "skull_unathi"

/obj/item/digestion_remains/organic/skull/vulpkanin
	desc = "A bleached skull. Seems like it belonged to a vulpkanin."
	icon_state = "skull_taj"

/obj/item/digestion_remains/organic/skull/xenohybrid
	desc = "A bleached skull with unusual features."
	icon_state = "skull_xenohybrid"

/obj/item/digestion_remains/organic/horn
	name = "horn"
	desc = "A bleached horn."
	icon_state = "horn"

/obj/item/digestion_remains/synth
	name = "ruined component"
	desc = "A ruined component from some kind of synthetic entity."
	icon_state = "synth-1"

/obj/item/digestion_remains/synth/Initialize(mapload, mob/living/pred)
	. = ..()
	icon_state = pick("synth-1", "synth-2", "synth-3", "synth-4")

/// Real hatchable vore egg using egg_new_vr.dmi and egg_open_vr.dmi
/obj/item/vore_egg
	name = "egg"
	desc = "A smooth, warm egg. Something might be inside."
	icon = 'modular_zzplurt/icons/obj/egg_new_vr.dmi'
	icon_state = "egg"
	w_class = WEIGHT_CLASS_BULKY
	var/egg_open = FALSE
	var/egg_state = "egg"

/obj/item/vore_egg/proc/setup_egg(type_name, custom_name)
	var/state = GLOB.rs_egg_types[type_name]
	if(!state)
		state = "egg"
	egg_state = state
	icon = (state in GLOB.splurt_egg_states) ? 'modular_zzplurt/icons/obj/lewd/egg.dmi' : 'modular_zzplurt/icons/obj/egg_new_vr.dmi'
	icon_state = state
	if(custom_name)
		name = custom_name

/obj/item/vore_egg/proc/hatch(mob/user)
	if(egg_open)
		return FALSE
	egg_open = TRUE
	if(egg_state in GLOB.splurt_egg_states)
		icon = 'modular_zzplurt/icons/obj/lewd/egg.dmi'
		icon_state = "[egg_state]_broken"
	else
		icon = 'modular_zzplurt/icons/obj/egg_open_vr.dmi'
		icon_state = egg_state
	desc = "An opened [name]."
	var/turf/T = get_turf(src)
	for(var/atom/movable/AM as anything in contents)
		AM.forceMove(T)
		if(ismob(AM))
			to_chat(AM, span_notice("You break free of [src]!"))
	visible_message(span_notice("[src] cracks open!"))
	return TRUE

/obj/item/vore_egg/attack_self(mob/user, modifiers)
	if(!egg_open)
		hatch(user)
		return TRUE
	return ..()

/obj/item/vore_egg/container_resist_act(mob/living/user)
	if(user.loc == src)
		to_chat(user, span_notice("You push against the shell of [src]..."))
		if(do_after(user, 3 SECONDS, src))
			if(user.loc == src)
				hatch(user)

/obj/item/vore_egg/Destroy(force)
	var/turf/T = get_turf(src)
	for(var/atom/movable/AM as anything in contents)
		AM.forceMove(T)
	return ..()

/// Item contamination state & cleaning hook (Rogue Star contaminate_vr.dm)
/obj/item
	var/rs_gurgled = FALSE
	var/rs_cleanname
	var/rs_cleandesc
	var/rs_gurgled_color

/obj/item/proc/rs_can_gurgle()
	if(HAS_TRAIT(src, TRAIT_NODROP))
		return FALSE
	if(istype(src, /obj/item/vore_egg) || istype(src, /obj/item/organ) || istype(src, /obj/item/food) || istype(src, /obj/item/digestion_remains))
		return FALSE
	return TRUE

/obj/item/proc/rs_gurgle_contaminate(flavor_cat = "Generic", color_name = "green")
	if(!rs_can_gurgle())
		return FALSE
	if(!(color_name in GLOB.rs_contamination_colors))
		color_name = "green"
	if(!(flavor_cat in GLOB.rs_contamination_flavors))
		flavor_cat = "Generic"
	if(rs_gurgled && rs_gurgled_color != color_name)
		rs_decontaminate()
	if(!rs_gurgled)
		rs_gurgled = TRUE
		rs_gurgled_color = color_name
		var/overlay = GLOB.rs_gurgled_overlays[color_name]
		if(overlay)
			add_overlay(overlay)
		var/list/words = GLOB.rs_contamination_flavors[flavor_cat]
		var/adj = LAZYLEN(words) ? pick(words) : "slimy"
		rs_cleanname = name
		rs_cleandesc = desc
		name = "[adj] [rs_cleanname]"
		desc = "[rs_cleandesc] It seems to be covered in residue and needs a wash."
		RegisterSignal(src, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(rs_on_cleaned))
	return TRUE

/obj/item/proc/rs_decontaminate()
	if(!rs_gurgled)
		return
	rs_gurgled = FALSE
	var/overlay = GLOB.rs_gurgled_overlays[rs_gurgled_color]
	if(overlay)
		cut_overlay(overlay)
	rs_gurgled_color = null
	if(rs_cleanname)
		name = rs_cleanname
		rs_cleanname = null
	if(rs_cleandesc)
		desc = rs_cleandesc
		rs_cleandesc = null
	UnregisterSignal(src, COMSIG_COMPONENT_CLEAN_ACT)

/obj/item/proc/rs_on_cleaned(datum/source, clean_types)
	SIGNAL_HANDLER
	if(!(clean_types & (CLEAN_WASH | CLEAN_SCRUB)))
		return NONE
	rs_decontaminate()
	return COMPONENT_CLEANED

/// Chat healthbar (Rogue Star chat_healthbar.dm)
/mob/living/proc/chat_healthbar(mob/living/receiver, override = FALSE)
	if(!istype(receiver) || !receiver.client)
		return
	if(!override)
		var/datum/vore_preferences/prefs = receiver.get_vore_prefs()
		if(!prefs || !prefs.read_preference(/datum/vore_pref/toggle/vore_health_bars))
			return

	var/percent = 0
	var/label = "Health"
	var/mode = "Hold"
	var/obj/vore_belly/ourbelly = loc
	if(istype(ourbelly))
		mode = ourbelly.return_effective_d_mode(src)

	if(mode == DIGEST_MODE_ABSORB || mode == DIGEST_MODE_DRAIN)
		percent = round(((nutrition - ABSORB_NUTRITION_BARRIER) / 500) * 100)
		label = "Nutrition"
	else if(maxHealth > 0)
		if(ishuman(src))
			percent = round(((health + 100) / (maxHealth + 100)) * 100)
		else
			percent = round((health / maxHealth) * 100)

	var/bar = "!----------!"
	var/clamped = clamp(percent, 0, 100)
	var/filled = round(clamped / 10)
	var/partial = (clamped % 10 >= 5)
	if(percent >= 0)
		var/out = "|"
		for(var/i in 1 to 10)
			if(i <= filled)
				out += "#"
			else if(i == filled + 1 && partial)
				out += "+"
			else
				out += "."
		out += "|"
		bar = out

	var/line = "[bar] [label] ([percent]%) - [name]"
	if(stat == SOFT_CRIT)
		line += " - SOFT CRIT"
	else if(stat == HARD_CRIT)
		line += " - UNCONSCIOUS"
	else if(stat == DEAD)
		line += " - DEAD"

	if(HAS_TRAIT_FROM(src, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
		line = "<font color='#cd45f0'>[line] - ABSORBED</font>"
	else if(mode == DIGEST_MODE_DRAIN)
		line = "<font color='#e49c00'>[line] - Draining</font>"
	else if(mode == DIGEST_MODE_ABSORB)
		line = "<font color='#cd45f0'>[line] - Absorbing</font>"
	else if(percent > 75)
		line = span_green("[line] - [mode]")
	else if(percent > 50)
		line = "<font color='#ff8c00'>[line] - [mode]</font>"
	else
		line = span_danger("[line] - [mode]")

	to_chat(receiver, line)

/// Rogue Star / CHOMPStation belly vars and overrides
/obj/vore_belly
	var/list/message_timers = list()

	// Extra damage & mode settings
	var/oxy_damage = 0
	var/tox_damage = 0
	var/nutrition_percent = 100
	var/selective_preference = "Digest"
	var/shrink_grow_size = 1.0

	// Remains & Egg settings
	var/leave_remains = TRUE
	var/egg_type = "Egg"
	var/egg_name = ""

	// Contamination settings
	var/contaminates = FALSE
	var/contamination_color = "green"
	var/contamination_flavor = "Generic"

	// Reagent / liquid belly settings
	var/reagentbellymode = FALSE
	var/reagent_mode_flags = 0
	var/reagent_chosen = "Water"
	var/list/generated_reagents = list(/datum/reagent/water = 1)
	var/reagent_name = "water"
	var/reagentcolor = "#0064C877"
	var/gen_cost = 1
	var/gen_amount = 1
	var/gen_interval = 0
	var/gen_time = 3
	var/custom_max_volume = 100
	var/custom_reagentcolor = ""
	var/custom_reagentalpha = 0
	var/digest_nutri_gain = 0
	var/liquid_overlay = TRUE
	var/max_liquid_level = 100
	var/mush_overlay = FALSE
	var/mush_color = "#664330"
	var/mush_alpha = 255
	var/max_mush = 500
	var/min_mush = 0
	var/reagent_touches = TRUE

	// Multi-layer fullscreen colorized overlays (Rogue Star)
	var/belly_fullscreen = ""
	var/belly_fullscreen_color = "#823232"
	var/belly_fullscreen_color2 = "#ffffff"
	var/belly_fullscreen_color3 = "#823232"
	var/belly_fullscreen_alpha = 255
	var/colorization_enabled = TRUE

	// On-mob belly sprite overlay (Bellies.dmi / Taur_Bellies.dmi + belly_obj_rs.dm fullness weights)
	var/belly_sprite_enabled = FALSE
	var/belly_sprite_state = "Human (Belly)"
	var/belly_sprite_color = "#ffffff"
	var/affects_vore_sprites = TRUE
	var/count_absorbed_prey_for_sprite = TRUE
	var/absorbed_multiplier = 1
	var/count_liquid_for_sprite = FALSE
	var/liquid_multiplier = 1
	var/count_nutrition_for_sprite = FALSE
	var/nutrition_multiplier = 1
	var/count_items_for_sprite = FALSE
	var/item_multiplier = 1
	var/health_impacts_size = TRUE
	var/size_factor_for_sprite = 1

	// Rogue Star visual vore_healthbar.dmi overlay & RS belly behaviors
	var/belly_healthbar_overlay_theme = ""
	var/belly_healthbar_overlay_color = "#ffffff"
	var/allow_external_feeding = TRUE
	var/escapechance_absorbed = 0
	var/transferlocation_absorb = null
	var/belly_overall_mult = 1
	var/vore_unconcious_eject_chance = 0

	// Idle belly emotes
	var/emote_active = FALSE
	var/emote_time = 60 SECONDS
	var/emote_timer = 0

	// Auto-transfer settings (primary + RS secondary)
	var/autotransfer_enabled = FALSE
	var/obj/vore_belly/autotransfer_target = null
	var/autotransfer_target_name = null
	var/obj/vore_belly/autotransfer_target_secondary = null
	var/autotransfer_target_secondary_name = null
	var/autotransfer_chance_secondary = 0
	var/autotransfer_delay = 60 SECONDS
	var/autotransfer_chance = 100
	var/autotransfer_timer = 0

/obj/vore_belly/Initialize(mapload, datum/component/vore/new_owner)
	. = ..()
	if(!reagents)
		create_reagents(custom_max_volume)

/obj/vore_belly/process(seconds_per_tick)
	. = ..()
	handle_autotransfer(seconds_per_tick)
	handle_idle_emotes(seconds_per_tick)
	HandleBellyReagents(seconds_per_tick)
	handle_unconscious_eject()

/obj/vore_belly/ui_data(mob/user)
	. = ..()

	.["oxy_damage"] = oxy_damage
	.["tox_damage"] = tox_damage
	.["nutrition_percent"] = nutrition_percent
	.["selective_preference"] = selective_preference
	.["shrink_grow_size"] = shrink_grow_size

	.["leave_remains"] = leave_remains
	.["egg_type"] = egg_type
	.["egg_name"] = egg_name

	.["contaminates"] = contaminates
	.["contamination_color"] = contamination_color
	.["contamination_flavor"] = contamination_flavor

	.["reagentbellymode"] = reagentbellymode
	.["reagent_mode_flags"] = reagent_mode_flags
	.["reagent_chosen"] = reagent_chosen
	.["reagent_volume"] = reagents ? round(reagents.total_volume, 0.1) : 0
	.["reagent_max_volume"] = custom_max_volume
	.["custom_max_volume"] = custom_max_volume
	.["custom_reagentcolor"] = custom_reagentcolor
	.["custom_reagentalpha"] = custom_reagentalpha
	.["gen_time"] = gen_time
	.["liquid_overlay"] = liquid_overlay
	.["max_liquid_level"] = max_liquid_level
	.["mush_overlay"] = mush_overlay
	.["mush_color"] = mush_color
	.["mush_alpha"] = mush_alpha
	.["max_mush"] = max_mush
	.["min_mush"] = min_mush
	.["reagent_touches"] = reagent_touches

	.["belly_fullscreen"] = belly_fullscreen
	.["belly_fullscreen_color"] = belly_fullscreen_color
	.["belly_fullscreen_color2"] = belly_fullscreen_color2
	.["belly_fullscreen_color3"] = belly_fullscreen_color3
	.["belly_fullscreen_alpha"] = belly_fullscreen_alpha
	.["colorization_enabled"] = colorization_enabled

	.["belly_sprite_enabled"] = belly_sprite_enabled
	.["belly_sprite_state"] = belly_sprite_state
	.["belly_sprite_color"] = belly_sprite_color
	.["affects_vore_sprites"] = affects_vore_sprites
	.["count_absorbed_prey_for_sprite"] = count_absorbed_prey_for_sprite
	.["absorbed_multiplier"] = absorbed_multiplier
	.["count_liquid_for_sprite"] = count_liquid_for_sprite
	.["liquid_multiplier"] = liquid_multiplier
	.["count_nutrition_for_sprite"] = count_nutrition_for_sprite
	.["nutrition_multiplier"] = nutrition_multiplier
	.["count_items_for_sprite"] = count_items_for_sprite
	.["item_multiplier"] = item_multiplier
	.["health_impacts_size"] = health_impacts_size
	.["size_factor_for_sprite"] = size_factor_for_sprite

	.["belly_healthbar_overlay_theme"] = belly_healthbar_overlay_theme
	.["belly_healthbar_overlay_color"] = belly_healthbar_overlay_color
	.["allow_external_feeding"] = allow_external_feeding
	.["escapechance_absorbed"] = escapechance_absorbed
	.["transferlocation_absorb"] = transferlocation_absorb
	.["belly_overall_mult"] = belly_overall_mult
	.["vore_unconcious_eject_chance"] = vore_unconcious_eject_chance

	.["emote_active"] = emote_active
	.["emote_time"] = emote_time / 10

	.["autotransfer_enabled"] = autotransfer_enabled
	.["autotransfer_target"] = autotransfer_target ? REF(autotransfer_target) : null
	.["autotransfer_target_name"] = autotransfer_target ? autotransfer_target.name : autotransfer_target_name
	.["autotransfer_target_secondary_name"] = autotransfer_target_secondary ? autotransfer_target_secondary.name : autotransfer_target_secondary_name
	.["autotransfer_chance_secondary"] = autotransfer_chance_secondary
	.["autotransfer_delay"] = autotransfer_delay / 10
	.["autotransfer_chance"] = autotransfer_chance

	// Choice lists populated from exact real DMI states and presets (plain string keys for JSON safety)
	var/list/flavor_keys = list()
	for(var/k in GLOB.rs_contamination_flavors)
		flavor_keys += k
	var/list/egg_keys = list()
	for(var/k in GLOB.rs_egg_types)
		egg_keys += k
	var/list/reagent_keys = list()
	for(var/k in GLOB.rs_reagent_presets)
		reagent_keys += k
	var/list/sprite_keys = list()
	for(var/k in GLOB.rs_belly_sprite_states)
		sprite_keys += k

	.["rs_fullscreen_states"] = colorization_enabled ? GLOB.rs_belly_fullscreen_colorized_states : GLOB.rs_belly_fullscreen_states
	.["rs_healthbar_themes"] = GLOB.rs_healthbar_themes
	.["rs_contamination_colors"] = GLOB.rs_contamination_colors
	.["rs_contamination_flavors"] = flavor_keys
	.["rs_egg_types"] = egg_keys
	.["rs_reagent_choices"] = reagent_keys
	.["rs_selective_choices"] = GLOB.rs_selective_choices
	.["rs_belly_sprite_states"] = sprite_keys

	.["messages"] += list(
		"drain_messages_owner" = drain_messages_owner || GLOB.drain_messages_owner,
		"drain_messages_prey" = drain_messages_prey || GLOB.drain_messages_prey,
		"heal_messages_owner" = heal_messages_owner || GLOB.heal_messages_owner,
		"heal_messages_prey" = heal_messages_prey || GLOB.heal_messages_prey,
	)

/// Unified single override (replaces the earlier duplicate ui_modify_var bug)
/obj/vore_belly/ui_modify_var(var_name, value)
	. = ..()
	var/refresh_fullscreen = FALSE
	var/refresh_sprite = FALSE

	switch(var_name)
		// Extra damage & modes
		if("oxy_damage")
			oxy_damage = clamp(text2num(value) || 0, 0, MAX_BRUTE_DAMAGE)
		if("tox_damage")
			tox_damage = clamp(text2num(value) || 0, 0, MAX_BRUTE_DAMAGE)
		if("nutrition_percent")
			nutrition_percent = clamp(text2num(value) || 0, 0, 100)
		if("selective_preference")
			if(istext(value) && (value in GLOB.rs_selective_choices))
				selective_preference = value
		if("shrink_grow_size")
			shrink_grow_size = clamp(text2num(value) || 1, VORE_MIN_SIZE, VORE_MAX_SIZE)

		// Remains & egg settings
		if("leave_remains")
			leave_remains = !leave_remains
		if("egg_type")
			if(istext(value) && (value in GLOB.rs_egg_types))
				egg_type = value
		if("egg_name")
			if(istext(value))
				egg_name = STRIP_HTML_SIMPLE(value, 40)

		// Contamination settings
		if("contaminates")
			contaminates = !contaminates
		if("contamination_color")
			if(istext(value) && (value in GLOB.rs_contamination_colors))
				contamination_color = value
		if("contamination_flavor")
			if(istext(value) && (value in GLOB.rs_contamination_flavors))
				contamination_flavor = value

		// Reagent / liquid belly settings
		if("reagentbellymode")
			reagentbellymode = !reagentbellymode
			refresh_fullscreen = TRUE
		if("toggle_reagent_flag")
			var/flag = text2num(value)
			if(flag in list(REAGENT_MODE_NUTRI, REAGENT_MODE_DIGEST, REAGENT_MODE_ABSORB, REAGENT_MODE_DRAIN))
				reagent_mode_flags ^= flag
		if("reagent_chosen")
			if(istext(value) && (value in GLOB.rs_reagent_presets))
				reagent_chosen = value
				ReagentSwitch()
				refresh_fullscreen = TRUE
		if("custom_max_volume")
			custom_max_volume = clamp(round(text2num(value) || 100), 10, 500)
			if(reagents)
				reagents.maximum_volume = custom_max_volume
			refresh_fullscreen = TRUE
		if("gen_time")
			gen_time = clamp(round(text2num(value) || 3), 1, 60)
		if("liquid_overlay")
			liquid_overlay = !liquid_overlay
			refresh_fullscreen = TRUE
		if("max_liquid_level")
			max_liquid_level = clamp(round(text2num(value) || 100), 10, 100)
			refresh_fullscreen = TRUE
		if("mush_overlay")
			mush_overlay = !mush_overlay
			refresh_fullscreen = TRUE
		if("mush_color")
			var/new_col = tgui_color_picker(usr, "Pick a mush overlay color", "Mush Color", mush_color)
			if(new_col)
				mush_color = new_col
				refresh_fullscreen = TRUE
		if("mush_alpha")
			mush_alpha = clamp(round(text2num(value) || 255), 0, 255)
			refresh_fullscreen = TRUE
		if("max_mush")
			max_mush = clamp(round(text2num(value) || 500), 50, 2000)
			refresh_fullscreen = TRUE
		if("min_mush")
			min_mush = clamp(round(text2num(value) || 0), 0, 100)
			refresh_fullscreen = TRUE
		if("custom_reagentcolor")
			var/new_col = tgui_color_picker(usr, "Pick a custom liquid color (Cancel to reset)", "Reagent Color", custom_reagentcolor || reagentcolor)
			custom_reagentcolor = new_col || ""
			refresh_fullscreen = TRUE
		if("custom_reagentalpha")
			custom_reagentalpha = clamp(round(text2num(value) || 0), 0, 255)
			refresh_fullscreen = TRUE
		if("reagent_touches")
			reagent_touches = !reagent_touches
		if("extract_reagents")
			var/mob/living/pred = owner?.parent
			if(istype(pred))
				var/obj/item/held = pred.get_active_held_item()
				if(!extract_belly_reagents(held, custom_max_volume))
					to_chat(usr, span_warning("Hold a reagent container with room to extract liquids from [name]."))
				else
					to_chat(usr, span_notice("You extract liquids from your [LOWER_TEXT(name)] into [held]."))
					refresh_fullscreen = TRUE

		// Fullscreen colorized multi-layer overlays
		if("belly_fullscreen")
			if(istext(value))
				var/list/valid_states = colorization_enabled ? GLOB.rs_belly_fullscreen_colorized_states : GLOB.rs_belly_fullscreen_states
				if(value == "" || (value in valid_states))
					belly_fullscreen = value
					refresh_fullscreen = TRUE
		if("belly_fullscreen_color")
			var/new_col = tgui_color_picker(usr, "Pick base belly overlay color", "Base Color", belly_fullscreen_color)
			if(new_col)
				belly_fullscreen_color = new_col
				refresh_fullscreen = TRUE
		if("belly_fullscreen_color2")
			var/new_col = tgui_color_picker(usr, "Pick layer 1 overlay color", "Layer 1 Color", belly_fullscreen_color2)
			if(new_col)
				belly_fullscreen_color2 = new_col
				refresh_fullscreen = TRUE
		if("belly_fullscreen_color3")
			var/new_col = tgui_color_picker(usr, "Pick layer 2 overlay color", "Layer 2 Color", belly_fullscreen_color3)
			if(new_col)
				belly_fullscreen_color3 = new_col
				refresh_fullscreen = TRUE
		if("belly_fullscreen_alpha")
			belly_fullscreen_alpha = clamp(round(text2num(value) || 255), 0, 255)
			refresh_fullscreen = TRUE
		if("colorization_enabled")
			colorization_enabled = !colorization_enabled
			var/list/valid_states = colorization_enabled ? GLOB.rs_belly_fullscreen_colorized_states : GLOB.rs_belly_fullscreen_states
			if(belly_fullscreen && !(belly_fullscreen in valid_states))
				belly_fullscreen = ""
			refresh_fullscreen = TRUE

		// On-mob belly sprite & RS fullness weights (belly_obj_rs.dm)
		if("belly_sprite_enabled")
			belly_sprite_enabled = !belly_sprite_enabled
			refresh_sprite = TRUE
		if("belly_sprite_state")
			if(istext(value) && (value in GLOB.rs_belly_sprite_states))
				belly_sprite_state = value
				refresh_sprite = TRUE
		if("belly_sprite_color")
			var/new_col = tgui_color_picker(usr, "Pick on-mob belly sprite color", "Belly Sprite Color", belly_sprite_color)
			if(new_col)
				belly_sprite_color = new_col
				refresh_sprite = TRUE
		if("affects_vore_sprites")
			affects_vore_sprites = !affects_vore_sprites
			refresh_sprite = TRUE
		if("count_absorbed_prey_for_sprite")
			count_absorbed_prey_for_sprite = !count_absorbed_prey_for_sprite
			refresh_sprite = TRUE
		if("absorbed_multiplier")
			absorbed_multiplier = clamp(text2num(value) || 0, 0, 5)
			refresh_sprite = TRUE
		if("count_liquid_for_sprite")
			count_liquid_for_sprite = !count_liquid_for_sprite
			refresh_sprite = TRUE
		if("liquid_multiplier")
			liquid_multiplier = clamp(text2num(value) || 0, 0, 5)
			refresh_sprite = TRUE
		if("count_nutrition_for_sprite")
			count_nutrition_for_sprite = !count_nutrition_for_sprite
			refresh_sprite = TRUE
		if("nutrition_multiplier")
			nutrition_multiplier = clamp(text2num(value) || 0, 0, 5)
			refresh_sprite = TRUE
		if("count_items_for_sprite")
			count_items_for_sprite = !count_items_for_sprite
			refresh_sprite = TRUE
		if("item_multiplier")
			item_multiplier = clamp(text2num(value) || 0, 0, 5)
			refresh_sprite = TRUE
		if("health_impacts_size")
			health_impacts_size = !health_impacts_size
			refresh_sprite = TRUE
		if("size_factor_for_sprite")
			size_factor_for_sprite = clamp(text2num(value) || 1, 0.1, 5)
			refresh_sprite = TRUE

		// Rogue Star visual vore_healthbar.dmi overlay & RS belly behaviors
		if("belly_healthbar_overlay_theme")
			if(istext(value) && (value == "" || (value in GLOB.rs_healthbar_themes)))
				belly_healthbar_overlay_theme = value
				refresh_fullscreen = TRUE
		if("belly_healthbar_overlay_color")
			var/new_col = tgui_color_picker(usr, "Pick belly healthbar overlay color", "Healthbar Color", belly_healthbar_overlay_color)
			if(new_col)
				belly_healthbar_overlay_color = new_col
				refresh_fullscreen = TRUE
		if("allow_external_feeding")
			allow_external_feeding = !allow_external_feeding
		if("escapechance_absorbed")
			escapechance_absorbed = clamp(round(text2num(value) || 0), 0, 100)
		if("belly_overall_mult")
			belly_overall_mult = clamp(text2num(value) || 1, 0.1, 5)
		if("vore_unconcious_eject_chance")
			vore_unconcious_eject_chance = clamp(round(text2num(value) || 0), 0, 100)
		if("transferlocation_absorb")
			var/list/belly_choices = list("None" = "")
			for(var/obj/vore_belly/belly as anything in owner.vore_bellies)
				if(belly != src)
					belly_choices[belly.name] = belly.name
			var/choice = tgui_input_list(usr, "Move prey to which belly when absorbed?", "Absorb Transfer Target", belly_choices)
			if(!isnull(choice))
				transferlocation_absorb = belly_choices[choice] || null

		// Idle emotes
		if("emote_active")
			emote_active = !emote_active
			if(!emote_active)
				emote_timer = 0
		if("emote_time")
			var/new_time = tgui_input_number(usr, "Idle emote interval in seconds", "Emote Interval", emote_time / 10, 600, 15)
			if(new_time)
				emote_time = new_time * 10
				emote_timer = 0

		// Auto-transfer settings (primary + RS secondary)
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
				if(belly != src)
					belly_choices[belly.name] = belly
			if(LAZYLEN(belly_choices))
				var/choice = tgui_input_list(usr, "Select target belly for auto-transfer", "Auto-Transfer Target", belly_choices)
				if(choice)
					autotransfer_target = belly_choices[choice]
					autotransfer_target_name = autotransfer_target.name
			else
				to_chat(usr, span_warning("You need at least one other belly to set as a transfer target!"))
		if("autotransfer_target_secondary")
			var/list/belly_choices = list("None" = null)
			for(var/obj/vore_belly/belly as anything in owner.vore_bellies)
				if(belly != src)
					belly_choices[belly.name] = belly
			var/choice = tgui_input_list(usr, "Select secondary auto-transfer belly", "Secondary Auto-Transfer", belly_choices)
			if(!isnull(choice))
				autotransfer_target_secondary = belly_choices[choice]
				autotransfer_target_secondary_name = autotransfer_target_secondary ? autotransfer_target_secondary.name : null
		if("autotransfer_chance_secondary")
			var/new_chance = tgui_input_number(usr, "Secondary auto-transfer chance (0-100%)", "Secondary Transfer Chance", autotransfer_chance_secondary, 100, 0)
			if(!isnull(new_chance))
				autotransfer_chance_secondary = new_chance
		if("autotransfer_delay")
			var/new_delay = tgui_input_number(usr, "Transfer delay in seconds", "Auto-Transfer Delay", autotransfer_delay / 10, 300, 5)
			if(new_delay)
				autotransfer_delay = new_delay * 10
				autotransfer_timer = 0

		// Single-belly JSON export / import
		if("export_belly")
			var/json_out = export_belly_json()
			tgui_alert(usr, json_out, "Belly JSON Export")
		if("import_belly")
			var/json_in = tgui_input_text(usr, "Paste belly JSON (native or VRDB) to import:", "Belly JSON Import", multiline = TRUE)
			if(json_in)
				if(import_belly_json(json_in))
					owner?.resolve_autotransfer_targets()
					refresh_fullscreen = TRUE
					refresh_sprite = TRUE
					to_chat(usr, span_notice("Belly settings imported."))
				else
					to_chat(usr, span_warning("Invalid belly JSON."))

	if(refresh_fullscreen)
		for(var/mob/living/prey in src)
			clear_vore_fullscreen(prey, FALSE)
			show_fullscreen(prey)

	if(refresh_sprite && isliving(owner?.parent))
		var/mob/living/pred = owner.parent
		pred.update_appearance(UPDATE_OVERLAYS)

/// Clears all 5 Rogue Star fullscreen overlay layers + visual healthbar HUD
/obj/vore_belly/proc/clear_vore_fullscreen(mob/M, animated = 10)
	if(!istype(M))
		return
	M.clear_fullscreen("vore", animated)
	M.clear_fullscreen("vore_l1", animated)
	M.clear_fullscreen("vore_l2", animated)
	M.clear_fullscreen("vore_nc", animated)
	M.clear_fullscreen("vore_reagents", animated)
	M.clear_fullscreen("vore_healthbar", animated)

/// Updates Rogue Star's visual vore_healthbar.dmi HUD overlay for a prey mob
/obj/vore_belly/proc/update_healthbar_hud(mob/M)
	if(!istype(M) || !belly_healthbar_overlay_theme || !(belly_healthbar_overlay_theme in GLOB.rs_healthbar_themes))
		M?.clear_fullscreen("vore_healthbar", FALSE)
		return
	var/atom/movable/screen/fullscreen/carrier/vore/HB = M.overlay_fullscreen("vore_healthbar", /atom/movable/screen/fullscreen/carrier/vore)
	if(!HB)
		return
	HB.icon = 'modular_zzplurt/icons/mob/vore_healthbar.dmi'
	HB.icon_state = "circle"
	HB.screen_loc = "LEFT+1:8,CENTER:0"
	HB.layer = BELLY_HEALTHBAR_LAYER
	HB.cut_overlays()
	var/list/states = icon_states('modular_zzplurt/icons/mob/vore_healthbar.dmi')
	var/under_state = "[belly_healthbar_overlay_theme]_under"
	if(under_state in states)
		var/mutable_appearance/U = mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', under_state)
		U.color = belly_healthbar_overlay_color
		HB.add_overlay(U)
	var/main_state = "[belly_healthbar_overlay_theme]_0"
	if(main_state in states)
		var/mutable_appearance/O = mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', main_state)
		O.color = belly_healthbar_overlay_color
		HB.add_overlay(O)
	var/mode = isliving(M) ? return_effective_d_mode(M) : DIGEST_MODE_SAFE
	if(isliving(M) && HAS_TRAIT_FROM(M, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
		HB.add_overlay(mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', "tag_absorbed"))
	else if(mode == DIGEST_MODE_DIGEST)
		HB.add_overlay(mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', "tag_digesting"))
	else if(mode == DIGEST_MODE_ABSORB)
		HB.add_overlay(mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', "tag_absorbing"))
	else if(mode == DIGEST_MODE_DRAIN)
		HB.add_overlay(mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', "tag_draining"))
	else if(mode == DIGEST_MODE_HEAL)
		HB.add_overlay(mutable_appearance('modular_zzplurt/icons/mob/vore_healthbar.dmi', "tag_healing"))

/// Multi-layer fullscreen overlay renderer (Rogue Star vore_fx)
/obj/vore_belly/show_fullscreen(mob/M)
	if(!istype(M) || !M.wants_vore_fullscreen())
		clear_vore_fullscreen(M, FALSE)
		return
	if(!belly_fullscreen)
		clear_vore_fullscreen(M, FALSE)
		return ..()

	var/list/valid_states = colorization_enabled ? GLOB.rs_belly_fullscreen_colorized_states : GLOB.rs_belly_fullscreen_states
	if(!(belly_fullscreen in valid_states))
		clear_vore_fullscreen(M, FALSE)
		return ..()

	var/atom/movable/screen/fullscreen/carrier/vore/base = M.overlay_fullscreen("vore", /atom/movable/screen/fullscreen/carrier/vore)
	if(base)
		base.icon = colorization_enabled ? 'modular_zzplurt/icons/mob/screen_full_colorized_vore.dmi' : 'modular_zzplurt/icons/mob/screen_full_vore.dmi'
		base.icon_state = belly_fullscreen
		base.alpha = belly_fullscreen_alpha
		base.color = colorization_enabled ? belly_fullscreen_color : "#ffffff"
		base.layer = BELLY_FULLSCREEN_BASE_LAYER

	if(colorization_enabled)
		var/l1 = "[belly_fullscreen]_l1"
		if(l1 in GLOB.rs_belly_fullscreen_overlay_states)
			var/atom/movable/screen/fullscreen/carrier/vore/F2 = M.overlay_fullscreen("vore_l1", /atom/movable/screen/fullscreen/carrier/vore)
			if(F2)
				F2.icon = 'modular_zzplurt/icons/mob/screen_full_colorized_vore_overlays.dmi'
				F2.icon_state = l1
				F2.color = belly_fullscreen_color2
				F2.alpha = belly_fullscreen_alpha
				F2.layer = BELLY_FULLSCREEN_LAYER_1
		else
			M.clear_fullscreen("vore_l1", FALSE)

		var/l2 = "[belly_fullscreen]_l2"
		if(l2 in GLOB.rs_belly_fullscreen_overlay_states)
			var/atom/movable/screen/fullscreen/carrier/vore/F3 = M.overlay_fullscreen("vore_l2", /atom/movable/screen/fullscreen/carrier/vore)
			if(F3)
				F3.icon = 'modular_zzplurt/icons/mob/screen_full_colorized_vore_overlays.dmi'
				F3.icon_state = l2
				F3.color = belly_fullscreen_color3
				F3.alpha = belly_fullscreen_alpha
				F3.layer = BELLY_FULLSCREEN_LAYER_2
		else
			M.clear_fullscreen("vore_l2", FALSE)

		var/nc = "[belly_fullscreen]_nc"
		if(nc in GLOB.rs_belly_fullscreen_overlay_states)
			var/atom/movable/screen/fullscreen/carrier/vore/F4 = M.overlay_fullscreen("vore_nc", /atom/movable/screen/fullscreen/carrier/vore)
			if(F4)
				F4.icon = 'modular_zzplurt/icons/mob/screen_full_colorized_vore_overlays.dmi'
				F4.icon_state = nc
				F4.color = "#ffffff"
				F4.alpha = belly_fullscreen_alpha
				F4.layer = BELLY_FULLSCREEN_LAYER_3
		else
			M.clear_fullscreen("vore_nc", FALSE)
	else
		M.clear_fullscreen("vore_l1", FALSE)
		M.clear_fullscreen("vore_l2", FALSE)
		M.clear_fullscreen("vore_nc", FALSE)

	// Reagent / mush liquid overlay layer using bubbles.dmi
	var/datum/vore_preferences/prefs = M.get_vore_prefs()
	var/wants_liquids = prefs ? prefs.read_preference(/datum/vore_pref/toggle/liquidbelly_visuals) : FALSE
	var/mob/living/pred = owner?.parent
	var/has_mush = (wants_liquids && mush_overlay && istype(pred) && (pred.nutrition > 0 || max_mush == 0 || min_mush > 0))
	var/has_liquid = (wants_liquids && liquid_overlay && reagents && reagents.total_volume > 0)

	if(has_mush || has_liquid)
		var/atom/movable/screen/fullscreen/carrier/vore/F5 = M.overlay_fullscreen("vore_reagents", /atom/movable/screen/fullscreen/carrier/vore)
		if(F5)
			F5.icon = 'modular_zzplurt/icons/mob/bubbles.dmi'
			F5.icon_state = ""
			F5.layer = BELLY_FULLSCREEN_REAGENT_LAYER
			F5.cut_overlays()
			if(has_mush)
				var/mutable_appearance/mush_img = mutable_appearance('modular_zzplurt/icons/mob/bubbles.dmi', "mush")
				mush_img.color = mush_color
				mush_img.alpha = mush_alpha
				var/mush_y = -450 + (450 / max(max_mush, 1) * max(min(max_mush, pred.nutrition), 1))
				mush_img.pixel_y = max(mush_y, -450 + (450 / 100 * min_mush))
				F5.add_overlay(mush_img)
			if(has_liquid)
				var/bub_state = (digest_mode?.name == DIGEST_MODE_SAFE) ? "calm" : "bubbles"
				var/mutable_appearance/liq_img = mutable_appearance('modular_zzplurt/icons/mob/bubbles.dmi', bub_state)
				liq_img.color = custom_reagentcolor || reagentcolor
				liq_img.alpha = custom_reagentalpha ? custom_reagentalpha : clamp(custom_max_volume, belly_fullscreen_alpha, 255)
				liq_img.pixel_y = -450 + min((450 / max(custom_max_volume, 1) * reagents.total_volume), 450 / 100 * max_liquid_level)
				F5.add_overlay(liq_img)
	else
		M.clear_fullscreen("vore_reagents", FALSE)

	update_healthbar_hud(M)

/obj/vore_belly/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(isliving(owner?.parent))
		var/mob/living/pred = owner.parent
		pred.update_appearance(UPDATE_OVERLAYS)

/obj/vore_belly/Exited(atom/movable/gone, direction)
	. = ..()
	if(ismob(gone))
		clear_vore_fullscreen(gone)
	if(contaminates && isitem(gone))
		contaminate_atom(gone)
	if(isliving(owner?.parent))
		var/mob/living/pred = owner.parent
		pred.update_appearance(UPDATE_OVERLAYS)

/obj/vore_belly/digestion_death(mob/living/L)
	if(leave_remains && L && L.vore_can_qdel())
		leave_remains(L)
	return ..()

/// Idle belly emote loop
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

/// Rogue Star escapechance_absorbed support (allows absorbed prey to roll to escape)
/obj/vore_belly/escapable(mob/living/user)
	if(HAS_TRAIT_FROM(user, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
		if(escapechance_absorbed > 0 && prob(escapechance_absorbed))
			return TRUE
		return FALSE
	return ..()

/// Rogue Star transferlocation_absorb support (moves prey to target belly when absorbed)
/obj/vore_belly/absorb(mob/living/L)
	. = ..()
	if(!. || !transferlocation_absorb || !owner)
		return
	for(var/obj/vore_belly/B as anything in owner.vore_bellies)
		if(B != src && B.name == transferlocation_absorb)
			L.forceMove(B)
			to_chat(owner.parent, span_notice("Your absorbed prey [L] shifts into your [LOWER_TEXT(B.name)]."))
			to_chat(L, span_notice("You drift deeper into [owner.parent]'s [LOWER_TEXT(B.name)]."))
			clear_vore_fullscreen(L, FALSE)
			B.show_fullscreen(L)
			break

/// Rogue Star living_rs.dm unconscious eject chance
/obj/vore_belly/proc/handle_unconscious_eject()
	if(vore_unconcious_eject_chance <= 0 || !LAZYLEN(contents))
		return
	for(var/mob/living/L in contents)
		if(L.stat != SOFT_CRIT && L.stat != HARD_CRIT)
			continue
		if(prob(vore_unconcious_eject_chance))
			to_chat(L, span_notice("As you slip into unconsciousness, [owner.parent]'s [LOWER_TEXT(name)] squeezes you back out to safety!"))
			release(L)

/// Auto-transfer with fixed decisecond timer, RS secondary target, AND fixed play_vore_sound() signature
/obj/vore_belly/proc/handle_autotransfer(seconds_per_tick)
	if(!autotransfer_enabled || (!autotransfer_target && !autotransfer_target_secondary))
		return
	if(autotransfer_target && (!istype(autotransfer_target) || autotransfer_target.owner != owner || autotransfer_target == src))
		autotransfer_target = null
	if(autotransfer_target_secondary && (!istype(autotransfer_target_secondary) || autotransfer_target_secondary.owner != owner || autotransfer_target_secondary == src))
		autotransfer_target_secondary = null
	if(!autotransfer_target && !autotransfer_target_secondary)
		autotransfer_enabled = FALSE
		return

	autotransfer_timer += seconds_per_tick SECONDS
	if(autotransfer_timer < autotransfer_delay)
		return
	autotransfer_timer = 0

	if(!LAZYLEN(contents))
		return

	var/obj/vore_belly/dest = null
	if(autotransfer_target_secondary && autotransfer_chance_secondary > 0 && prob(autotransfer_chance_secondary))
		dest = autotransfer_target_secondary
	else if(autotransfer_target && prob(autotransfer_chance))
		dest = autotransfer_target
	if(!dest)
		return

	var/atom/movable/prey = contents[1]
	if(ismob(prey))
		var/mob/living/L = prey
		if(HAS_TRAIT_FROM(L, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE))
			return

	var/mob/living/living_parent = owner.parent
	prey.forceMove(dest)

	if(ismob(prey))
		to_chat(living_parent, span_notice("You feel [prey] slide from your [name] into your [dest.name]."))
		to_chat(prey, span_notice("You slide from [living_parent]'s [name] into their [dest.name]!"))

	owner.play_vore_sound(get_release_sound(), VORE_SOUND_VOLUME)
	dest.owner.play_vore_sound(dest.get_insert_sound(), VORE_SOUND_VOLUME)

	if(ismob(prey))
		var/mob/M = prey
		clear_vore_fullscreen(M, FALSE)
		dest.show_fullscreen(M)

/// Contaminates an item exiting the belly using real sludgeoverlay_vr.dmi & flavor lists
/obj/vore_belly/proc/contaminate_atom(atom/movable/AM)
	if(!contaminates || !isitem(AM))
		return FALSE
	var/obj/item/I = AM
	return I.rs_gurgle_contaminate(contamination_flavor, contamination_color)

/// Leaves species-specific remains from bones_vr.dmi when leave_remains is enabled
/obj/vore_belly/proc/leave_remains(mob/living/L)
	if(!leave_remains || !L || !owner?.parent)
		return FALSE
	var/turf/T = get_turf(owner.parent)
	if(!T)
		return FALSE

	var/mob/living/pred = owner.parent
	var/bone_count = rand(2, 4)

	if(iscyborg(L) || issilicon(L))
		for(var/i in 1 to bone_count)
			var/obj/item/digestion_remains/synth/S = new(T, pred)
			S.name = "[L.name]'s [S.name]"
		return TRUE

	if(!ishuman(L))
		return FALSE

	if(isjellyperson(L) || isslimeperson(L) || isethereal(L))
		return FALSE

	var/mob/living/carbon/human/H = L
	if(prob(20))
		var/obj/item/digestion_remains/organic/ribcage/R = new(T, pred)
		R.name = "[H.name]'s ribcage"
		bone_count--

	for(var/i in 1 to bone_count)
		var/obj/item/digestion_remains/organic/B = new(T, pred)
		B.name = "[H.name]'s bone"

	if(islizard(H) || isunathi(H))
		var/obj/item/digestion_remains/organic/skull/lizard/SK = new(T, pred)
		SK.name = "[H.name]'s skull"
	else if(isfelinid(H) || isvulpkanin(H) || isteshari(H))
		var/obj/item/digestion_remains/organic/skull/felinid/SK = new(T, pred)
		SK.name = "[H.name]'s skull"
	else if(isplasmaman(H) || isskeleton(H))
		var/obj/item/digestion_remains/organic/skull/xenohybrid/SK = new(T, pred)
		SK.name = "[H.name]'s skull"
	else
		var/obj/item/digestion_remains/organic/skull/SK = new(T, pred)
		SK.name = "[H.name]'s skull"
	return TRUE

/// Encases a mob inside a real hatchable /obj/item/vore_egg inside this belly
/obj/vore_belly/proc/encase_in_egg(mob/living/L)
	if(!istype(L))
		return null
	var/obj/item/vore_egg/egg = new(src)
	egg.setup_egg(egg_type, egg_name || "[L.name]'s egg")
	L.forceMove(egg)
	return egg

/// Reagent belly procs (CHOMP / Rogue Star)
/obj/vore_belly/proc/ReagentSwitch()
	var/list/preset = GLOB.rs_reagent_presets[reagent_chosen]
	if(!islist(preset))
		preset = GLOB.rs_reagent_presets["Water"]
	generated_reagents = list()
	generated_reagents[preset["path"]] = preset["amount"]
	reagent_name = preset["name"]
	gen_cost = preset["cost"]
	gen_amount = preset["amount"]
	reagentcolor = preset["color"]

/obj/vore_belly/proc/HandleBellyReagents(seconds_per_tick)
	if(!reagents)
		return
	if(reagentbellymode && (reagent_mode_flags & REAGENT_MODE_NUTRI) && reagents.total_volume < custom_max_volume)
		var/mob/living/pred = owner?.parent
		if(istype(pred) && pred.nutrition >= gen_cost)
			gen_interval += seconds_per_tick
			if(gen_interval >= gen_time)
				gen_interval = 0
				GenerateBellyReagents()
	if(reagent_touches && reagents.total_volume >= 5 && LAZYLEN(contents))
		var/amt = min(reagents.total_volume / max(LAZYLEN(contents), 1), 5)
		if(amt >= 1)
			for(var/mob/living/L in contents)
				if(L.vore_can_digest() && digest_mode?.name == DIGEST_MODE_DIGEST)
					reagents.trans_to(L, amt)

/obj/vore_belly/proc/GenerateBellyReagents()
	var/mob/living/pred = owner?.parent
	if(!istype(pred) || !reagents)
		return
	pred.adjust_nutrition(-gen_cost)
	for(var/reagent_path in generated_reagents)
		reagents.add_reagent(reagent_path, generated_reagents[reagent_path])

/obj/vore_belly/proc/GenerateBellyReagents_digesting()
	if(!reagents)
		return
	var/mob/living/pred = owner?.parent
	if(reagents.total_volume + (digest_nutri_gain * gen_amount) <= custom_max_volume)
		for(var/reagent_path in generated_reagents)
			reagents.add_reagent(reagent_path, generated_reagents[reagent_path] * max(digest_nutri_gain / max(gen_cost, 1), 0.1))
	else if(istype(pred))
		pred.adjust_nutrition(digest_nutri_gain)
	digest_nutri_gain = 0

/obj/vore_belly/proc/GenerateBellyReagents_digested()
	if(!reagents)
		return
	var/room = max(custom_max_volume - reagents.total_volume, 0)
	var/amt = min(25 * gen_amount, room)
	if(amt > 0)
		for(var/reagent_path in generated_reagents)
			reagents.add_reagent(reagent_path, amt)
	digest_nutri_gain = 0

/obj/vore_belly/proc/GenerateBellyReagents_absorbing(seconds_per_tick = 1)
	if(!reagents)
		return
	var/room = max(custom_max_volume - reagents.total_volume, 0)
	var/amt = min(1.5 * gen_amount * seconds_per_tick, room)
	if(amt > 0)
		for(var/reagent_path in generated_reagents)
			reagents.add_reagent(reagent_path, amt)

/obj/vore_belly/proc/GenerateBellyReagents_absorbed()
	if(!reagents)
		return
	var/room = max(custom_max_volume - reagents.total_volume, 0)
	var/amt = min(10 * gen_amount, room)
	if(amt > 0)
		for(var/reagent_path in generated_reagents)
			reagents.add_reagent(reagent_path, amt)

/obj/vore_belly/proc/extract_belly_reagents(obj/item/reagent_containers/container, amount = 10)
	if(!reagents || reagents.total_volume <= 0 || !istype(container) || !container.reagents)
		return FALSE
	return reagents.trans_to(container, amount) > 0

/obj/vore_belly/proc/export_belly_json()
	return json_encode(serialize())

/obj/vore_belly/proc/import_belly_json(json_str)
	if(!istext(json_str) || !length(json_str))
		return FALSE
	var/list/data
	try
		data = json_decode(json_str)
	catch
		return FALSE
	if(!islist(data))
		return FALSE
	if(VORE_BELLY_KEY in data)
		deserialize(data)
		return TRUE
	if(data["name"])
		deserialize_vrdb(data)
		return TRUE
	return FALSE

/// Weighted fullness calculation matching Rogue Star belly_obj_rs.dm
/obj/vore_belly/proc/get_fullness()
	if(!affects_vore_sprites)
		return 0
	var/fullness = 0
	for(var/mob/living/M in src)
		var/absorbed = HAS_TRAIT_FROM(M, TRAIT_RESTRAINED, TRAIT_SOURCE_VORE)
		if(count_absorbed_prey_for_sprite || !absorbed)
			var/add = max(M.current_size, 0.25)
			if(absorbed)
				add *= absorbed_multiplier
			if(health_impacts_size && M.maxHealth > 0)
				add *= clamp(M.health / M.maxHealth, 0.1, 1.5)
			fullness += add
	if(count_liquid_for_sprite && reagents)
		fullness += (reagents.total_volume / 100) * liquid_multiplier
	if(count_nutrition_for_sprite && isliving(owner?.parent))
		var/mob/living/pred = owner.parent
		fullness += (pred.nutrition / 400) * nutrition_multiplier
	if(count_items_for_sprite)
		for(var/obj/item/I in src)
			fullness += (max(I.w_class, 1) * 0.15) * item_multiplier
	return fullness * size_factor_for_sprite
