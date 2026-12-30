/datum/design/m9x17mm_mag
	name = "9x17mm MP-S5 Magazine (Lethal)"
	desc = "A standard magazine for the MP-S5 VIG, made to hold 30 bullets of 9x17mm."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 18, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 8
	)
	build_path = /obj/item/ammo_box/magazine/mps5
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY

/datum/design/m9x17mm_mag_rubber
	name = "9x17mm Rubber MP-S5 Magazine (Less-Lethal)"
	desc = "A standard magazine for the MP-S5 VIG, made to hold 30 bullets of 9x17mm, this one is full of rubber-capped bullets \
	For use of disabling targets, while also breaking a few ribs. For those officers who have no issue with lawsuits."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 6, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 12
	)
	build_path = /obj/item/ammo_box/magazine/mps5/rubber
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY

/datum/design/m9x17mm_mag_ihdf
	name = "9x17mm Intelligent Dispersal Foam MP-S5 Magazine (Non-Lethal)"
	desc = "A standard magazine for the MP-S5 VIG, made to hold 30 bullets of 9x17mm, this one is full of advanced bullets full of \
	foam-capped bullets that expand the foam on impact, making the impact padded, however hitting them like a beanbag, knocking the air out of them."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 8
	)
	build_path = /obj/item/ammo_box/magazine/mps5/ihdf
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY

/datum/design/m9x17mm_mag_hp
	name = "9x17mm Hollow-Point MP-S5 Magazine (Very Lethal)"
	desc = "A standard magazine for the MP-S5 VIG, made to hold 30 bullets of 9x17mm, this one is full of bullets meant to shred unarmored personnel \
	better, NOT advised for security brutality!"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 12, /datum/material/silver = HALF_SHEET_MATERIAL_AMOUNT * 6, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 8
	)
	build_path = /obj/item/ammo_box/magazine/mps5/hp
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY

/datum/design/m9x17mm_mag_ap
	name = "9x17mm Armor Piercing MP-S5 Magazine (Lethal)"
	desc = "A standard magazine for the MP-S5 VIG, made to hold 30 bullets of 9x17mm, this one is full of bullets that are meant for armored targets, \
	as they ignore as much armor of the target as it can, shredding right through. Nearly useless against unarmored targets though."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 8, /datum/material/titanium = SHEET_MATERIAL_AMOUNT * 8, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 8
	)
	build_path = /obj/item/ammo_box/magazine/mps5/ap
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY


// Handgun Magazine starts hereeeeee!
//Yes this does mean overall we're doing less damage  per magazine. However part of the necesscitie for this changge is that it makes the handgun more solid all rounder rather than something you throw away.
// In an ideal scenario, you want an absolute trust in your firearm or at the very least find it not as much a burden to carry.
/datum/design/m9x17mm_pmag
	name = "9x17mm Handgun Magazine (Lethal)"
	desc = "A standard magazine for all 9mm security pistol, holds 18 rounds of 9x17mm."

	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 3
	)
	build_path = /obj/item/ammo_box/magazine/security
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_pmag_rubber
	name = "9x17mm Rubber Handgun Magazine (Less-Lethal)"
	desc = "A standard magazine for all 9mm security pistol, holds 18 rounds of 9x17mm, this one is full of rubber-capped bullets \
	For use of disabling targets, while also breaking a few ribs. For those officers who have no issue with lawsuits."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 2, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 2
	)
	build_path = /obj/item/ammo_box/magazine/security/splurt_rubber
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_pmag_ihdf
	name = "9x17mm Intelligent Dispersal Foam Handgun Magazine (Non-Lethal)"
	desc = "A standard magazine for all 9mm security pistol, holds 18 rounds of 9x17mm, this one is full of advanced bullets full of \
	foam-capped bullets that expand the foam on impact, making the impact padded, however hitting them like a beanbag, knocking the air out of them."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 2, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 1
	)
	build_path = /obj/item/ammo_box/magazine/security/splurt_ihdf
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_pmag_hp
	name = "9x17mm Hollow-Point Pistol Magazine (Very Lethal)"
	desc = "A standard magazine for all 9mm security pistol, holds 18 rounds of 9x17mm, this one is full of bullets meant to shred unarmored personnel \
	better, NOT advised for security brutality!"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 6, /datum/material/silver = HALF_SHEET_MATERIAL_AMOUNT * 6, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 4
	)
	build_path = /obj/item/ammo_box/magazine/security/splurt_hp
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_pmag_ap
	name = "9x17mm Armor Piercing Pistol Magazine (Lethal)"
	desc = "A standard magazine for all 9mm security pistol, holds 18 rounds of 9x17mm, These cartridges have better armor-piercing capabilities but reduced stopping power \
	Completely worthless if they hit unarmored targets."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/titanium = SHEET_MATERIAL_AMOUNT * 4, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 6
	)
	build_path = /obj/item/ammo_box/magazine/security/splurt_ap
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

// Speedloader

/datum/design/m9x17mm_speedloader
	name = "9x17mm Speedloader (Lethal)"
	desc = "A speedloader for loading 9x17mm rounds into a revolver."

	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/plastic = HALF_SHEET_MATERIAL_AMOUNT * 3
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_speedloader_rubber
	name = "9x17mm Rubber Speedloader (Less-Lethal)"
	desc = "A speedloader for loading 9x17mm rubber rounds into a revolver. Very effective when necessary!"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 2,
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm/rubber
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_speedloader_ihdf
	name = "9x17mm Intelligent Dispersal Foam Speedloader (Non-Lethal)"
	desc = "A speedloader for loading 9x17mm intelligent dispersal foam rounds into a revolver."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 2,
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm/ihdf
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_speedloader_hp
	name = "9x17mm Hollow-Point Speedloader (Very-Lethal)"
	desc = "A speedloader for loading 9x17mm hollow-point rounds into a revolver."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 2, /datum/material/silver = HALF_SHEET_MATERIAL_AMOUNT * 1,
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm/hp
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_speedloader_holo_targetting
	name = "9x17mm Holo-Targetting Speedloader"
	desc = "A speedloader for loading 9x17mm holo-targetting rounds into a revolver. These hits harder than standard load and mark target for easier follow up shot"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 2, /datum/material/silver = HALF_SHEET_MATERIAL_AMOUNT * 1, /datum/material/gold = HALF_SHEET_MATERIAL_AMOUNT * 2,
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm/holo_targetting
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_speedloader_ap
	name = "9x17mm Armor Piercing Speedloader"
	desc = "A speedloader for loading 9x17mm armor-piercing rounds into a revolver."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/titanium = SHEET_MATERIAL_AMOUNT * 4,
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm/ap
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/m9x17mm_speedloader_plus_p
	name = "9x17mm +P Speedloader"
	desc = "A speedloader for loading 9x17mm +P rounds into a revolver"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/titanium = HALF_SHEET_MATERIAL_AMOUNT * 8
	)
	build_path = /obj/item/ammo_box/speedloader/splurt_9mm/plus_p
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

// Misc items
/datum/design/rt45c
	name = ".45 Romulus Heavy Revolver Cartridge (Lethal)"
	desc = "A cartridge for the all pistols chambered in .45 RT, You almost wish they'd make a speedloader of these things."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4
	)
	build_path = /obj/item/ammo_casing/c45rt
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/rt45c_hv
	name = ".45 Romulus High Velocity Revolver Cartridge (Lethal)"
	desc = "A cartridge for the all pistols chambered in .45 RT, High velocity projectile yield higher penetration but has reduced stopping power."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 4, /datum/material/silver = SHEET_MATERIAL_AMOUNT * 4
	)
	build_path = /obj/item/ammo_casing/c45rt/hv
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/rt45c_sl
	name = ".45 Heavy Speedloader (Lethal)"
	desc = "A speed loader for .45 Romulus Technology Cartridges. For when you really need to fulfill a promise."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 6
	)
	build_path = /obj/item/ammo_box/speedloader/c45rt
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

/datum/design/rt45c_slhv
	name = ".45 High Velocity Speedloader (Lethal)"
	desc = "A speed loader for .45 Romulus Technology Cartridges. For when you really need to fulfill a promise"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(
		/datum/material/iron = HALF_SHEET_MATERIAL_AMOUNT * 6, /datum/material/silver = SHEET_MATERIAL_AMOUNT * 6
	)
	build_path = /obj/item/ammo_box/speedloader/c45rt/hv
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
	inherit_materials = DESIGN_DONT_INHERIT_MATS

// Special Weapon Kit

/datum/design/wt458_kit
	name = "WT-458 Conversion Kit (Very Lethal)"
	desc = "Turn your fully automatic rifle PDW into a 3 round burst-firing carbine with dual magazine port."
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 30, /datum/material/iron = SHEET_MATERIAL_AMOUNT * 16, /datum/material/titanium = SHEET_MATERIAL_AMOUNT * 10)
	build_path = /obj/item/weaponcrafting/gunkit/wt458_kit
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_KITS
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY

/datum/design/laser_pistol_upgrade
	name = "Improved Laser Pistol (Lethal)"
	desc = "Improve the performance of your laser pistol by increasing capacity"
	build_type = PROTOLATHE | AWAY_LATHE
	materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT * 6, /datum/material/titanium = SHEET_MATERIAL_AMOUNT * 5, /datum/material/gold = SHEET_MATERIAL_AMOUNT * 2,)
	build_path = /obj/item/weaponcrafting/gunkit/splurt_laser_pistol
	category = list(
		RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_KITS
	)
	departmental_flags = DEPARTMENT_BITFLAG_SECURITY
