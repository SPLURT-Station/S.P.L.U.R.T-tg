/obj/vore_belly/serialize()
	. = ..()
	.["autotransfer_enabled"] = autotransfer_enabled
	.["autotransfer_delay"] = autotransfer_delay
	// Note: autotransfer_target is not serialized, it's set by name/index after load

/obj/vore_belly/deserialize(list/data)
	. = ..()
	autotransfer_enabled = sanitize_integer(data["autotransfer_enabled"], FALSE, TRUE, FALSE)
	autotransfer_delay = sanitize_integer(data["autotransfer_delay"], 10, 3000, 600) // 1 second to 5 minutes, default 60 seconds

// SPLURT MODULAR EDIT START - Chomp/Vorestation port
/obj/vore_belly/serialize()
	. = ..()
	.["shrink_grow_size"] = shrink_grow_size
	.["egg_name"] = egg_name
	.["egg_type"] = "[egg_type]"
	.["egg_gestation"] = egg_gestation
	.["digest_chance"] = digest_chance
	.["absorb_chance"] = absorb_chance
	.["transfer_chance"] = transfer_chance
	.["public_struggle"] = public_struggle
	.["examine_messages"] = examine_messages

/obj/vore_belly/deserialize(list/data)
	. = ..()
	if(isnum(data["shrink_grow_size"]))
		shrink_grow_size = clamp(data["shrink_grow_size"], RESIZE_TINY, RESIZE_MACRO)
	if(istext(data["egg_name"]))
		egg_name = length(data["egg_name"]) <= MAX_NAME_LEN ? data["egg_name"] : null
	if(istext(data["egg_type"]))
		var/egg_path = text2path(data["egg_type"])
		if(ispath(egg_path, /obj/item/storage/vore_egg))
			egg_type = egg_path
	if(isnum(data["egg_gestation"]))
		egg_gestation = clamp(data["egg_gestation"], 300, 36000)
	digest_chance = sanitize_integer(data["digest_chance"], 0, 100, 0)
	absorb_chance = sanitize_integer(data["absorb_chance"], 0, 100, 0)
	transfer_chance = sanitize_integer(data["transfer_chance"], 0, 100, 0)
	public_struggle = sanitize_integer(data["public_struggle"], FALSE, TRUE, TRUE)
	if(islist(data["examine_messages"]))
		examine_messages = data["examine_messages"]
// SPLURT MODULAR EDIT END
