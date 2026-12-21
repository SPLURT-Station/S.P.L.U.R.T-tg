/datum/uplink_item/dangerous/rom_rhino
	name = "Romulus Heavy Revolver"
	desc = "A rare reproduction of the romulus R-10 service revolver.\
			Ballistic blooming make it less effective than other revolver and handgun but nevertheless.\
			When your budget is tight. This is still a capable workhouse."
	item = /obj/item/storage/toolbox/guncase/skyrat/pistol/security/splurt/rhino
	cost = 12
	purchasable_from = ~(UPLINK_ALL_SYNDIE_OPS | UPLINK_SPY)

/datum/uplink_item/ammo/rom_rhino
	name = ".45 RT Heavy  Speed Loader"
	desc = "A speed loader that contains six .45 RT rounds; only usable with the Romulus Heavy Revolver. \
			Remember your promise."
	item = /obj/item/ammo_box/speedloader/c45rt
	cost = 2
	purchasable_from = ~(UPLINK_ALL_SYNDIE_OPS | UPLINK_SPY)
	uplink_item_flags = SYNDIE_TRIPS_CONTRABAND

/datum/uplink_item/ammo/rom_rhino_hv
	name = ".45 RT High Velocity Speed Loader"
	desc = "A speed loader that contains six .45 RT rounds; only usable with the Romulus Heavy Revolver. \
			This high velocity load is designed for defeating armour."
	item = /obj/item/ammo_box/speedloader/c45rt/hv
	cost = 2
	purchasable_from = ~(UPLINK_ALL_SYNDIE_OPS | UPLINK_SPY)
	uplink_item_flags = SYNDIE_TRIPS_CONTRABAND
