/obj/vore_belly/serialize()
	. = ..()
	// Extra damage & nutrition settings
	.["oxy_damage"] = oxy_damage
	.["tox_damage"] = tox_damage
	.["nutrition_percent"] = nutrition_percent
	.["selective_preference"] = selective_preference
	.["shrink_grow_size"] = shrink_grow_size

	// Remains & egg settings
	.["leave_remains"] = leave_remains
	.["egg_type"] = egg_type
	.["egg_name"] = egg_name

	// Contamination settings
	.["contaminates"] = contaminates
	.["contamination_color"] = contamination_color
	.["contamination_flavor"] = contamination_flavor

	// Reagent / liquid belly settings
	.["reagentbellymode"] = reagentbellymode
	.["reagent_mode_flags"] = reagent_mode_flags
	.["reagent_chosen"] = reagent_chosen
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

	// Fullscreen multi-layer overlay settings (Rogue Star)
	.["belly_fullscreen"] = belly_fullscreen
	.["belly_fullscreen_color"] = belly_fullscreen_color
	.["belly_fullscreen_color2"] = belly_fullscreen_color2
	.["belly_fullscreen_color3"] = belly_fullscreen_color3
	.["belly_fullscreen_alpha"] = belly_fullscreen_alpha
	.["colorization_enabled"] = colorization_enabled

	// On-mob belly sprite & RS fullness weight settings (belly_obj_rs.dm)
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

	// Rogue Star visual healthbar & RS belly behaviors
	.["belly_healthbar_overlay_theme"] = belly_healthbar_overlay_theme
	.["belly_healthbar_overlay_color"] = belly_healthbar_overlay_color
	.["allow_external_feeding"] = allow_external_feeding
	.["escapechance_absorbed"] = escapechance_absorbed
	.["transferlocation_absorb"] = transferlocation_absorb
	.["belly_overall_mult"] = belly_overall_mult
	.["vore_unconcious_eject_chance"] = vore_unconcious_eject_chance

	// Idle belly emotes
	.["emote_active"] = emote_active
	.["emote_time"] = emote_time

	// Auto-transfer settings (primary + RS secondary)
	.["autotransfer_enabled"] = autotransfer_enabled
	.["autotransfer_delay"] = autotransfer_delay
	.["autotransfer_chance"] = autotransfer_chance
	.["autotransfer_target_name"] = autotransfer_target ? autotransfer_target.name : autotransfer_target_name
	.["autotransfer_chance_secondary"] = autotransfer_chance_secondary
	.["autotransfer_target_secondary_name"] = autotransfer_target_secondary ? autotransfer_target_secondary.name : autotransfer_target_secondary_name

/obj/vore_belly/deserialize(list/data)
	. = ..()
	if(!(VORE_BELLY_KEY in data))
		return // handled by deserialize_vrdb() via parent

	oxy_damage = sanitize_integer(data["oxy_damage"], 0, MAX_BRUTE_DAMAGE, 0)
	tox_damage = sanitize_integer(data["tox_damage"], 0, MAX_BRUTE_DAMAGE, 0)
	nutrition_percent = sanitize_integer(data["nutrition_percent"], 0, 100, 100)
	if(istext(data["selective_preference"]) && (data["selective_preference"] in GLOB.rs_selective_choices))
		selective_preference = data["selective_preference"]
	if(isnum(data["shrink_grow_size"]))
		shrink_grow_size = clamp(data["shrink_grow_size"], VORE_MIN_SIZE, VORE_MAX_SIZE)

	leave_remains = isnum(data["leave_remains"]) ? !!data["leave_remains"] : TRUE
	if(istext(data["egg_type"]) && (data["egg_type"] in GLOB.rs_egg_types))
		egg_type = data["egg_type"]
	if(istext(data["egg_name"]))
		egg_name = STRIP_HTML_SIMPLE(data["egg_name"], 40)

	contaminates = isnum(data["contaminates"]) ? !!data["contaminates"] : FALSE
	if(istext(data["contamination_color"]) && (data["contamination_color"] in GLOB.rs_contamination_colors))
		contamination_color = data["contamination_color"]
	if(istext(data["contamination_flavor"]) && (data["contamination_flavor"] in GLOB.rs_contamination_flavors))
		contamination_flavor = data["contamination_flavor"]

	reagentbellymode = isnum(data["reagentbellymode"]) ? !!data["reagentbellymode"] : FALSE
	if(isnum(data["reagent_mode_flags"]))
		reagent_mode_flags = data["reagent_mode_flags"] & (REAGENT_MODE_NUTRI | REAGENT_MODE_DIGEST | REAGENT_MODE_ABSORB | REAGENT_MODE_DRAIN)
	if(istext(data["reagent_chosen"]) && (data["reagent_chosen"] in GLOB.rs_reagent_presets))
		reagent_chosen = data["reagent_chosen"]
		ReagentSwitch()
	custom_max_volume = sanitize_integer(data["custom_max_volume"], 10, 500, 100)
	if(reagents)
		reagents.maximum_volume = custom_max_volume
	if(istext(data["custom_reagentcolor"]))
		custom_reagentcolor = sanitize_hexcolor(data["custom_reagentcolor"], default = "")
	if(isnum(data["custom_reagentalpha"]))
		custom_reagentalpha = clamp(round(data["custom_reagentalpha"]), 0, 255)
	gen_time = sanitize_integer(data["gen_time"], 1, 60, 3)
	liquid_overlay = isnum(data["liquid_overlay"]) ? !!data["liquid_overlay"] : TRUE
	max_liquid_level = sanitize_integer(data["max_liquid_level"], 10, 100, 100)
	mush_overlay = isnum(data["mush_overlay"]) ? !!data["mush_overlay"] : FALSE
	mush_color = sanitize_hexcolor(data["mush_color"], default = "#664330")
	mush_alpha = sanitize_integer(data["mush_alpha"], 0, 255, 255)
	max_mush = sanitize_integer(data["max_mush"], 50, 2000, 500)
	min_mush = sanitize_integer(data["min_mush"], 0, 100, 0)
	reagent_touches = isnum(data["reagent_touches"]) ? !!data["reagent_touches"] : TRUE

	colorization_enabled = isnum(data["colorization_enabled"]) ? !!data["colorization_enabled"] : TRUE
	if(istext(data["belly_fullscreen"]))
		var/list/valid_states = colorization_enabled ? GLOB.rs_belly_fullscreen_colorized_states : GLOB.rs_belly_fullscreen_states
		if(data["belly_fullscreen"] == "" || (data["belly_fullscreen"] in valid_states))
			belly_fullscreen = data["belly_fullscreen"]
	belly_fullscreen_color = sanitize_hexcolor(data["belly_fullscreen_color"], default = "#823232")
	belly_fullscreen_color2 = sanitize_hexcolor(data["belly_fullscreen_color2"], default = "#ffffff")
	belly_fullscreen_color3 = sanitize_hexcolor(data["belly_fullscreen_color3"], default = "#823232")
	belly_fullscreen_alpha = sanitize_integer(data["belly_fullscreen_alpha"], 0, 255, 255)

	belly_sprite_enabled = isnum(data["belly_sprite_enabled"]) ? !!data["belly_sprite_enabled"] : FALSE
	if(istext(data["belly_sprite_state"]) && (data["belly_sprite_state"] in GLOB.rs_belly_sprite_states))
		belly_sprite_state = data["belly_sprite_state"]
	belly_sprite_color = sanitize_hexcolor(data["belly_sprite_color"], default = "#ffffff")
	affects_vore_sprites = isnum(data["affects_vore_sprites"]) ? !!data["affects_vore_sprites"] : TRUE
	count_absorbed_prey_for_sprite = isnum(data["count_absorbed_prey_for_sprite"]) ? !!data["count_absorbed_prey_for_sprite"] : TRUE
	if(isnum(data["absorbed_multiplier"]))
		absorbed_multiplier = clamp(data["absorbed_multiplier"], 0, 5)
	count_liquid_for_sprite = isnum(data["count_liquid_for_sprite"]) ? !!data["count_liquid_for_sprite"] : FALSE
	if(isnum(data["liquid_multiplier"]))
		liquid_multiplier = clamp(data["liquid_multiplier"], 0, 5)
	count_nutrition_for_sprite = isnum(data["count_nutrition_for_sprite"]) ? !!data["count_nutrition_for_sprite"] : FALSE
	if(isnum(data["nutrition_multiplier"]))
		nutrition_multiplier = clamp(data["nutrition_multiplier"], 0, 5)
	count_items_for_sprite = isnum(data["count_items_for_sprite"]) ? !!data["count_items_for_sprite"] : FALSE
	if(isnum(data["item_multiplier"]))
		item_multiplier = clamp(data["item_multiplier"], 0, 5)
	health_impacts_size = isnum(data["health_impacts_size"]) ? !!data["health_impacts_size"] : TRUE
	if(isnum(data["size_factor_for_sprite"]))
		size_factor_for_sprite = clamp(data["size_factor_for_sprite"], 0.1, 5)

	if(istext(data["belly_healthbar_overlay_theme"]))
		if(data["belly_healthbar_overlay_theme"] == "" || (data["belly_healthbar_overlay_theme"] in GLOB.rs_healthbar_themes))
			belly_healthbar_overlay_theme = data["belly_healthbar_overlay_theme"]
	belly_healthbar_overlay_color = sanitize_hexcolor(data["belly_healthbar_overlay_color"], default = "#ffffff")
	allow_external_feeding = isnum(data["allow_external_feeding"]) ? !!data["allow_external_feeding"] : TRUE
	escapechance_absorbed = sanitize_integer(data["escapechance_absorbed"], 0, 100, 0)
	if(istext(data["transferlocation_absorb"]))
		transferlocation_absorb = permissive_sanitize_name(data["transferlocation_absorb"])
	if(isnum(data["belly_overall_mult"]))
		belly_overall_mult = clamp(data["belly_overall_mult"], 0.1, 5)
	vore_unconcious_eject_chance = sanitize_integer(data["vore_unconcious_eject_chance"], 0, 100, 0)

	emote_active = isnum(data["emote_active"]) ? !!data["emote_active"] : FALSE
	emote_time = sanitize_integer(data["emote_time"], 150, 6000, 600)

	autotransfer_enabled = isnum(data["autotransfer_enabled"]) ? !!data["autotransfer_enabled"] : FALSE
	autotransfer_delay = sanitize_integer(data["autotransfer_delay"], 10, 3000, 600)
	autotransfer_chance = sanitize_integer(data["autotransfer_chance"], 1, 100, 100)
	if(istext(data["autotransfer_target_name"]))
		autotransfer_target_name = permissive_sanitize_name(data["autotransfer_target_name"])
	autotransfer_chance_secondary = sanitize_integer(data["autotransfer_chance_secondary"], 0, 100, 0)
	if(istext(data["autotransfer_target_secondary_name"]))
		autotransfer_target_secondary_name = permissive_sanitize_name(data["autotransfer_target_secondary_name"])

/// Imports Rogue Star / VOREStation VRDB belly fields in addition to base bubber mapping
/obj/vore_belly/deserialize_vrdb(list/data)
	. = ..()
	if(isnum(data["digest_brute"]))
		brute_damage = clamp(data["digest_brute"], 0, MAX_BRUTE_DAMAGE)
	if(isnum(data["digest_burn"]))
		burn_damage = clamp(data["digest_burn"], 0, MAX_BURN_DAMAGE)
	if(isnum(data["digest_oxy"]))
		oxy_damage = clamp(data["digest_oxy"], 0, MAX_BRUTE_DAMAGE)
	if(isnum(data["digest_tox"]))
		tox_damage = clamp(data["digest_tox"], 0, MAX_BRUTE_DAMAGE)
	if(isnum(data["nutrition_percent"]))
		nutrition_percent = clamp(data["nutrition_percent"], 0, 100)
	if(istext(data["selective_preference"]) && (data["selective_preference"] in GLOB.rs_selective_choices))
		selective_preference = data["selective_preference"]
	if(isnum(data["shrink_grow_size"]))
		shrink_grow_size = clamp(data["shrink_grow_size"], VORE_MIN_SIZE, VORE_MAX_SIZE)

	if(isnum(data["contaminates"]))
		contaminates = !!data["contaminates"]
	if(istext(data["contamination_color"]) && (data["contamination_color"] in GLOB.rs_contamination_colors))
		contamination_color = data["contamination_color"]
	if(istext(data["contamination_flavor"]) && (data["contamination_flavor"] in GLOB.rs_contamination_flavors))
		contamination_flavor = data["contamination_flavor"]

	if(isnum(data["leave_remains"]))
		leave_remains = !!data["leave_remains"]
	if(istext(data["egg_type"]) && (data["egg_type"] in GLOB.rs_egg_types))
		egg_type = data["egg_type"]
	if(istext(data["egg_name"]))
		egg_name = STRIP_HTML_SIMPLE(data["egg_name"], 40)

	if(isnum(data["colorization_enabled"]))
		colorization_enabled = !!data["colorization_enabled"]
	if(istext(data["belly_fullscreen"]))
		var/list/valid_states = colorization_enabled ? GLOB.rs_belly_fullscreen_colorized_states : GLOB.rs_belly_fullscreen_states
		if(data["belly_fullscreen"] in valid_states)
			belly_fullscreen = data["belly_fullscreen"]
	if(istext(data["belly_fullscreen_color"]))
		belly_fullscreen_color = sanitize_hexcolor(data["belly_fullscreen_color"], default = "#823232")
	if(istext(data["belly_fullscreen_color2"]))
		belly_fullscreen_color2 = sanitize_hexcolor(data["belly_fullscreen_color2"], default = "#ffffff")
	if(istext(data["belly_fullscreen_color_secondary"]))
		belly_fullscreen_color2 = sanitize_hexcolor(data["belly_fullscreen_color_secondary"], default = belly_fullscreen_color2)
	if(istext(data["belly_fullscreen_color3"]))
		belly_fullscreen_color3 = sanitize_hexcolor(data["belly_fullscreen_color3"], default = "#823232")
	if(istext(data["belly_fullscreen_color_trinary"]))
		belly_fullscreen_color3 = sanitize_hexcolor(data["belly_fullscreen_color_trinary"], default = belly_fullscreen_color3)
	if(isnum(data["belly_fullscreen_alpha"]))
		belly_fullscreen_alpha = clamp(round(data["belly_fullscreen_alpha"]), 0, 255)

	if(isnum(data["emote_active"]))
		emote_active = !!data["emote_active"]
	if(isnum(data["emote_time"]))
		emote_time = clamp(round(data["emote_time"] * 10), 150, 6000)

	if(isnum(data["autotransfer_enabled"]))
		autotransfer_enabled = !!data["autotransfer_enabled"]
	if(isnum(data["autotransferwait"]))
		autotransfer_delay = clamp(round(data["autotransferwait"]), 10, 3000)
		autotransfer_enabled = TRUE
	if(isnum(data["autotransferchance"]))
		autotransfer_chance = clamp(round(data["autotransferchance"]), 1, 100)
	if(istext(data["autotransferlocation"]))
		autotransfer_target_name = permissive_sanitize_name(data["autotransferlocation"])
	if(isnum(data["autotransferchance_secondary"]))
		autotransfer_chance_secondary = clamp(round(data["autotransferchance_secondary"]), 0, 100)
	if(istext(data["autotransferlocation_secondary"]))
		autotransfer_target_secondary_name = permissive_sanitize_name(data["autotransferlocation_secondary"])
	if(istext(data["transferlocation_absorb"]))
		transferlocation_absorb = permissive_sanitize_name(data["transferlocation_absorb"])
	if(isnum(data["allow_external_feeding"]))
		allow_external_feeding = !!data["allow_external_feeding"]
	if(isnum(data["escapechance_absorbed"]))
		escapechance_absorbed = clamp(round(data["escapechance_absorbed"]), 0, 100)
	if(isnum(data["belly_overall_mult"]))
		belly_overall_mult = clamp(data["belly_overall_mult"], 0.1, 5)
	if(istext(data["belly_healthbar_overlay_theme"]) && (data["belly_healthbar_overlay_theme"] in GLOB.rs_healthbar_themes))
		belly_healthbar_overlay_theme = data["belly_healthbar_overlay_theme"]
	if(istext(data["belly_healthbar_overlay_color"]))
		belly_healthbar_overlay_color = sanitize_hexcolor(data["belly_healthbar_overlay_color"], default = "#ffffff")
	if(isnum(data["affects_vore_sprites"]))
		affects_vore_sprites = !!data["affects_vore_sprites"]
	if(isnum(data["count_absorbed_prey_for_sprite"]))
		count_absorbed_prey_for_sprite = !!data["count_absorbed_prey_for_sprite"]
	if(isnum(data["count_liquid_for_sprite"]))
		count_liquid_for_sprite = !!data["count_liquid_for_sprite"]
	if(isnum(data["count_nutrition_for_sprite"]))
		count_nutrition_for_sprite = !!data["count_nutrition_for_sprite"]
	if(isnum(data["count_items_for_sprite"]))
		count_items_for_sprite = !!data["count_items_for_sprite"]
	if(isnum(data["health_impacts_size"]))
		health_impacts_size = !!data["health_impacts_size"]
	if(isnum(data["size_factor_for_sprite"]))
		size_factor_for_sprite = clamp(data["size_factor_for_sprite"], 0.1, 5)

	if(isnum(data["reagentbellymode"]))
		reagentbellymode = !!data["reagentbellymode"]
	if(isnum(data["reagent_mode_flags"]))
		reagent_mode_flags = data["reagent_mode_flags"] & (REAGENT_MODE_NUTRI | REAGENT_MODE_DIGEST | REAGENT_MODE_ABSORB | REAGENT_MODE_DRAIN)
	if(istext(data["reagent_chosen"]) && (data["reagent_chosen"] in GLOB.rs_reagent_presets))
		reagent_chosen = data["reagent_chosen"]
		ReagentSwitch()
	if(isnum(data["custom_max_volume"]))
		custom_max_volume = clamp(round(data["custom_max_volume"]), 10, 500)
		if(reagents)
			reagents.maximum_volume = custom_max_volume
	if(istext(data["custom_reagentcolor"]))
		custom_reagentcolor = sanitize_hexcolor(data["custom_reagentcolor"], default = "")
	if(isnum(data["custom_reagentalpha"]))
		custom_reagentalpha = clamp(round(data["custom_reagentalpha"]), 0, 255)
	if(isnum(data["liquid_overlay"]))
		liquid_overlay = !!data["liquid_overlay"]
	if(isnum(data["max_liquid_level"]))
		max_liquid_level = clamp(round(data["max_liquid_level"]), 10, 100)
	if(isnum(data["mush_overlay"]))
		mush_overlay = !!data["mush_overlay"]
	if(istext(data["mush_color"]))
		mush_color = sanitize_hexcolor(data["mush_color"], default = "#664330")
	if(isnum(data["mush_alpha"]))
		mush_alpha = clamp(round(data["mush_alpha"]), 0, 255)
	if(isnum(data["max_mush"]))
		max_mush = clamp(round(data["max_mush"]), 50, 2000)
	if(isnum(data["min_mush"]))
		min_mush = clamp(round(data["min_mush"]), 0, 100)
	if(isnum(data["reagent_touches"]))
		reagent_touches = !!data["reagent_touches"]
