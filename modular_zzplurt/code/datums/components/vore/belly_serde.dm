/obj/vore_belly/serialize()
	. = ..()
	.["oxy_damage"] = oxy_damage
	.["tox_damage"] = tox_damage
	.["clone_damage"] = clone_damage
	.["nutrition_percent"] = nutrition_percent
	.["contaminates"] = contaminates
	.["contamination_color"] = contamination_color
	.["contamination_flavor"] = contamination_flavor
	.["belly_fullscreen"] = belly_fullscreen
	.["belly_fullscreen_color"] = belly_fullscreen_color
	.["belly_fullscreen_color2"] = belly_fullscreen_color2
	.["belly_fullscreen_color3"] = belly_fullscreen_color3
	.["belly_fullscreen_color4"] = belly_fullscreen_color4
	.["belly_fullscreen_alpha"] = belly_fullscreen_alpha
	.["colorization_enabled"] = colorization_enabled
	.["emote_active"] = emote_active
	.["emote_time"] = emote_time
	.["autotransfer_enabled"] = autotransfer_enabled
	.["autotransfer_delay"] = autotransfer_delay
	.["autotransfer_chance"] = autotransfer_chance
	// Note: autotransfer_target is not serialized, it's set by name/index after load

/obj/vore_belly/deserialize(list/data)
	. = ..()
	oxy_damage = sanitize_integer(data["oxy_damage"], 0, CONFIG_GET(number/vore_max_brute_damage), 0)
	tox_damage = sanitize_integer(data["tox_damage"], 0, CONFIG_GET(number/vore_max_brute_damage), 0)
	clone_damage = sanitize_integer(data["clone_damage"], 0, CONFIG_GET(number/vore_max_brute_damage), 0)
	nutrition_percent = sanitize_integer(data["nutrition_percent"], 0, 100, 100)
	contaminates = sanitize_integer(data["contaminates"], FALSE, TRUE, FALSE)
	if(istext(data["contamination_color"]))
		contamination_color = data["contamination_color"]
	if(istext(data["contamination_flavor"]))
		contamination_flavor = copytext_char(data["contamination_flavor"], 1, 32)
	if(istext(data["belly_fullscreen"]))
		belly_fullscreen = data["belly_fullscreen"]
	if(istext(data["belly_fullscreen_color"]))
		belly_fullscreen_color = data["belly_fullscreen_color"]
	if(istext(data["belly_fullscreen_color2"]))
		belly_fullscreen_color2 = data["belly_fullscreen_color2"]
	if(istext(data["belly_fullscreen_color3"]))
		belly_fullscreen_color3 = data["belly_fullscreen_color3"]
	if(istext(data["belly_fullscreen_color4"]))
		belly_fullscreen_color4 = data["belly_fullscreen_color4"]
	belly_fullscreen_alpha = sanitize_integer(data["belly_fullscreen_alpha"], 0, 255, 255)
	colorization_enabled = sanitize_integer(data["colorization_enabled"], FALSE, TRUE, TRUE)
	emote_active = sanitize_integer(data["emote_active"], FALSE, TRUE, FALSE)
	emote_time = sanitize_integer(data["emote_time"], 150, 6000, 600)
	autotransfer_enabled = sanitize_integer(data["autotransfer_enabled"], FALSE, TRUE, FALSE)
	autotransfer_delay = sanitize_integer(data["autotransfer_delay"], 10, 3000, 600) // 1 second to 5 minutes, default 60 seconds
	autotransfer_chance = sanitize_integer(data["autotransfer_chance"], 1, 100, 100)
