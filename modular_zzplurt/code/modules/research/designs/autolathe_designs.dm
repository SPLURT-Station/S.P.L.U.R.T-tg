/datum/design/splurt_surplus_c45rt
	name = ".45 Romulus Heavy Revolver Cartridge (Lethal)"
	build_type = AUTOLATHE
	materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 1
	)
	build_path = /obj/item/ammo_casing/c45rt
	category = list(
		RND_CATEGORY_HACKED, RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO,
	)
	inherit_materials = DESIGN_DONT_INHERIT_MATS
//nSurplus in the sense that you are procuring it the non-standard way.
