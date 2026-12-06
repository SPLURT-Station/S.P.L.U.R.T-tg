/// Small flame on the beacon's lamp head (sprite top is ~12px above its center).
/// The bonfire particle is a 3x4px dot, so keep scale near 1 and spawn several or nothing shows.
/particles/bonfire/candela_tip
	width = 32
	height = 64
	count = 100
	spawning = 3
	lifespan = 0.6 SECONDS
	fade = 0.3 SECONDS
	position = generator(GEN_BOX, list(-0.5, 11, 0), list(0.5, 13, 0), NORMAL_RAND)
	// The bonfire's tilt and spin swing the off-center dot sideways
	rotation = 0
	spin = 0
	gravity = list(0, 0.4)
	scale = generator(GEN_VECTOR, list(0.7, 0.7), list(1.3, 1.3), NORMAL_RAND)

/datum/design/thermal_beacon
	name = "Thermal Navigation Beacon"
	build_type = AUTOLATHE
	// A quarter sheet each, four make a lit chain
	materials = list(/datum/material/iron = SMALL_MATERIAL_AMOUNT * 2.5)
	build_path = /obj/item/stack/candela_beacon/heat
	category = list(
		RND_CATEGORY_INITIAL,
		RND_CATEGORY_TOOLS + RND_SUBCATEGORY_TOOLS_MISC,
	)

/obj/item/stack/candela_beacon/heat
	name = "thermal navigation beacon"
	singular_name = "thermal navigation beacon"
	desc = "A \"Candela\" beacon with a small burner in its tip. The burners only light once four or more are linked into the same network, then they throw off real heat. They can't be picked back up once planted."
	merge_type = /obj/item/stack/candela_beacon/heat
	deployable_type = /obj/structure/candela_beacon/heat

/// What the survival dispensers hand out, enough for one lit chain
/obj/item/stack/candela_beacon/heat/four
	amount = ARCTIC_HEAT_CHAIN

/obj/structure/candela_beacon/heat
	name = "thermal navigation beacon"
	desc = "A \"Candela\" beacon with a small burner in its tip. It only lights once four or more are linked into the same network. Once planted it can't be recovered, taking it down destroys it."
	stack_type = null
	/// Doubles as our lit flag
	var/obj/effect/abstract/particle_holder/particle_effect

/obj/structure/candela_beacon/heat/on_network_changed(datum/source, datum/mining_beacon_network/old_network, datum/mining_beacon_network/new_network)
	. = ..()
	if(old_network)
		UnregisterSignal(old_network, COMSIG_CANDELA_NETWORK_NODES_CHANGED)
	if(new_network)
		RegisterSignal(new_network, COMSIG_CANDELA_NETWORK_NODES_CHANGED, PROC_REF(update_burner))
	update_burner(new_network)

/// Lights or puts out the burner depending on how many thermal beacons share our network
/obj/structure/candela_beacon/heat/proc/update_burner(datum/mining_beacon_network/network)
	SIGNAL_HANDLER
	var/chain = 0
	for(var/datum/component/candela_node/other as anything in network?.linked_nodes)
		if(istype(other.parent, /obj/structure/candela_beacon/heat))
			chain++
	var/lit = chain >= ARCTIC_HEAT_CHAIN
	if(lit == !isnull(particle_effect))
		return
	if(lit)
		AddComponent(/datum/component/heat_source, \
			_heat_output = 2, \
			_heat_power = (2 KILO JOULES), \
			_range = 2, \
			_target_temperature = (T0C + 25))
		particle_effect = new(src, /particles/bonfire/candela_tip)
		set_light_color(LIGHT_COLOR_FIRE)
		playsound(src, 'sound/items/tools/welderactivate.ogg', 30, TRUE)
		return
	qdel(GetComponent(/datum/component/heat_source))
	QDEL_NULL(particle_effect)
	set_light_color(LIGHT_COLOR_MINING)
