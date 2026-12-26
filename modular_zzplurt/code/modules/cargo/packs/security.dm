/datum/supply_pack/security/armory/mps5
	name = "Security Submachine Gun Crate"
	desc = "The best thing you can buy for when you love automatics. \
		Contains three MP-S5 VIG's."
	cost = CARGO_CRATE_VALUE * 23
	contains = list(/obj/item/gun/ballistic/automatic/mps5 = 3,
					/obj/item/ammo_box/magazine/mps5 = 9)
	crate_name = "mps5 submachine guns crate"

/datum/supply_pack/security/armory/sec_glock //We override the name and such so people arent confused
	name = "'Ladon' Service Pistol Crate"
	desc = "Contains three 'Ladon' service pistols pre-loaded with lethal rounds. Additional ammo sold seperately. Nanotrasen reminds you that the other weapons are for friends, and not for going guns akimbo."
	cost = CARGO_CRATE_VALUE * 6
	contains = list(/obj/item/gun/ballistic/automatic/pistol/sec_glock = 3) //maybe a guncase instead?
	crate_name = "'Ladon' service pistol crate"
	access_view = ACCESS_WEAPONS

/datum/supply_pack/security/armory/sec_glock_ammo	//OVERRIDEN WITH NEW AMMO PACK
	access_view = FALSE
	access = FALSE
	access_any = FALSE

/datum/supply_pack/security/sec_glock_ammo
	name = "'Ladon' Service Pistol Ammo Crate"
	desc = "Contains 4 magazines with lethal rounds for the 'Ladon' service pistol."
	cost = CARGO_CRATE_VALUE * 3
	contains = list(/obj/item/ammo_box/magazine/security = 4)
	crate_name = "'Ladon' service pistol ammo crate"
	access_view = ACCESS_WEAPONS

/datum/supply_pack/goody/murphy_single
	name = "'Ladon' Service Pistol Single-Pack"
	desc = "A rugged, law-enforcement-grade service pistol, previously known as the GP-9 it still serves the same purpose but now with integrated recoil dampener."

/datum/supply_pack/goody/murphy_ammo
	name = "'Ladon' Service Pistol Magazine Single-Pack"
	desc = "Full magazine with an extra-robust ejection spring. Fits into the 'Ladon' Service Pistol."
	cost = PAYCHECK_COMMAND * 1
	contains = list(/obj/item/ammo_box/magazine/security = 1)
	access_view = ACCESS_WEAPONS

/datum/supply_pack/goody/protector_revolver_single
	desc = "A single 'Protector' revolver. Uses 'Security 9mm' ammo, sold separately"
	cost = PAYCHECK_COMMAND * 5

/datum/supply_pack/goody/protector_revolver_single
	desc = "A pack of speedloaders for the 'Protector' revolver."
	cost = PAYCHECK_CREW * 1
	contains = list(/obj/item/ammo_box/speedloader/splurt_9mm = 3)
