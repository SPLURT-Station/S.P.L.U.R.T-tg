// MP-S5 VIG MAGAZINES
/obj/item/ammo_box/magazine/mps5
	name = "\improper MP-S5 magazine (9x17mm)"
	desc = "A 9x17mm magazine for the MP-S5 VIG, contains 30 bullets."
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballisticmags.dmi'
	icon_state = "smg9x17mm"
	base_icon_state = "smg9x17mm"
	ammo_type = /obj/item/ammo_casing/c9x17mm
	multiple_sprites = AMMO_BOX_FULL_EMPTY
	multiple_sprite_use_base = TRUE
	caliber = CALIBER_9X17MM
	max_ammo = 30
	multitype = FALSE
	custom_materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 9,
		/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 4,
	)

/obj/item/ammo_box/magazine/mps5/ap
	name = "\improper MP-S5 magazine (9x17mm AP)"
	icon_state = "smg9x17mmAP"
	base_icon_state = "smg9x17mmAP"
	ammo_type = /obj/item/ammo_casing/c9x17mm/ap
	custom_materials = list(
		/datum/material/titanium = SHEET_MATERIAL_AMOUNT * 8,
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 4,
		/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 4,
	)

/obj/item/ammo_box/magazine/mps5/hp
	name = "\improper MP-S5 magazine (9x17mm HP)"
	icon_state = "smg9x17mmHP"
	base_icon_state = "smg9x17mmHP"
	ammo_type = /obj/item/ammo_casing/c9x17mm/hp
	custom_materials = list(
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 6,
		/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 4,
		/datum/material/silver = SHEET_MATERIAL_AMOUNT * 3,
	)

/obj/item/ammo_box/magazine/mps5/ihdf
	name = "\improper MP-S5 magazine (9x17mm Intelligent Dispersal Foam)"
	icon_state = "smg9x17mmDF"
	base_icon_state = "smg9x17mmDF"
	ammo_type = /obj/item/ammo_casing/c9x17mm/ihdf
	custom_materials = list(
		/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 4,
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 2,
	)

/obj/item/ammo_box/magazine/mps5/rubber
	name = "\improper MP-S5 magazine (9x17mm Rubber)"
	icon_state = "smg9x17mmR"
	base_icon_state = "smg9x17mmR"
	ammo_type = /obj/item/ammo_casing/c9x17mm/rubber
	custom_materials = list(
		/datum/material/plastic = SHEET_MATERIAL_AMOUNT * 6,
		/datum/material/iron = SHEET_MATERIAL_AMOUNT * 3,
	)

// M45A5 MAGAZINES

/obj/item/ammo_box/magazine/m45a5
	name = "\improper M45A5 pistol magazine (.460 Rowland)"
	desc = "A magazine for the M45A5 chambered in .460 Rowland, holds ten rounds."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/company_and_or_faction_based/romulus_technology/ammo.dmi'
	icon_state = "rowlandmodular"
	base_icon_state = "rowlandmodular"
	ammo_type = /obj/item/ammo_casing/c460rowland
	multiple_sprites = AMMO_BOX_FULL_EMPTY
	multiple_sprite_use_base = TRUE
	caliber = CALIBER_460ROWLAND
	max_ammo = 10
	multitype = FALSE

/obj/item/ammo_box/magazine/m45a5/ap
	name = "\improper M45A5 pistol magazine (.460 Rowland AP)"
	ammo_type = /obj/item/ammo_casing/c460rowland/ap

// VICEROY MAGAZINES

/obj/item/ammo_box/magazine/viceroy
	name = "NTX-12 pistol magazine (9x19mm)"
	desc = "A standard 9x19mm magazine for the NTX-12 \"Viceroy\", contains 12 bullets."
	icon = 'modular_zzplurt/icons/obj/guns/ammo.dmi'
	icon_state = "viceroy_mag"
	base_icon_state = "viceroy_mag"
	ammo_type = /obj/item/ammo_casing/c9x19mm
	multiple_sprites = AMMO_BOX_FULL_EMPTY
	multiple_sprite_use_base = TRUE
	caliber = CALIBER_9X19MM
	max_ammo = 12
	multitype = FALSE

// MP-S5 VIG CASINGS

/obj/item/ammo_casing/c9x17mm
	name = "9x17mm bullet casing"
	desc = "A 9x17mm bullet casing."
	projectile_type = /obj/projectile/bullet/c9x17mm
	caliber = CALIBER_9X17MM

/obj/item/ammo_casing/c9x17mm/ap
	name = "9x17mm armor-piercing bullet casing"
	desc = parent_type::desc + "This one fires an armor-piercing projectile."
	projectile_type = /obj/projectile/bullet/c9x17mm/ap
	custom_materials = AMMO_MATS_AP
	advanced_print_req = TRUE

/obj/item/ammo_casing/c9x17mm/hp
	name = "9x17mm hollow-point bullet casing"
	desc = parent_type::desc + "This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/projectile/bullet/c9x17mm/hp
	advanced_print_req = TRUE

/obj/item/ammo_casing/c9x17mm/ihdf
	name = "9x17mm IHDF casing"
	desc = parent_type::desc + "This one fires a bullet of 'Intelligent High-Impact Dispersal Foam', which is best compared to a riot-grade foam dart."
	projectile_type = /obj/projectile/bullet/c9x17mm/ihdf
	harmful = FALSE

/obj/item/ammo_casing/c9x17mm/rubber
	name = "9x17mm rubber casing"
	desc = parent_type::desc + "This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/projectile/bullet/c9x17mm/rubber
	harmful = FALSE

/obj/item/ammo_casing/c9x17mm/holo_targetting
	name = "9x17mm Holo-Targetting casing"
	desc = parent_type::desc + "This one fires a bullet of 'Holo-Targetting Smart Munition'."
	projectile_type = /obj/projectile/bullet/c9x17mm/ht
	advanced_print_req = TRUE

/obj/item/ammo_casing/c9x17mm/plus_p
	name = "9x17mm +P casing"
	desc = parent_type::desc + "This one has improved manufacturing standard, increasing overall stopping power and reliability'."
	projectile_type = /obj/projectile/bullet/c9x17mm/plus_p
	advanced_print_req = TRUE

// M45A5 CASINGS

/obj/item/ammo_casing/c460rowland
	name = ".460 Rowland bullet casing"
	desc = "A .460 Rowland bullet casing."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/company_and_or_faction_based/romulus_technology/ammo.dmi'
	icon_state = "sl-casing"
	projectile_type = /obj/projectile/bullet/c460rowland
	caliber = CALIBER_460ROWLAND
	advanced_print_req = TRUE

/obj/item/ammo_casing/c460rowland/ap
	name = ".460 Rowland armor-piercing bullet casing"
	desc = "A .460 Rowland bullet casing. This one fires an armor-piercing projectile."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/company_and_or_faction_based/romulus_technology/ammo.dmi'
	icon_state = "sr-casing"
	projectile_type = /obj/projectile/bullet/c460rowland/ap
	custom_materials = AMMO_MATS_AP
	advanced_print_req = TRUE

// VICEROY CASINGS
/obj/item/ammo_casing/c9x19mm
	name = "9x19mm bullet casing"
	desc = "A 9x19mm bullet casing."
	caliber = CALIBER_9X19MM
	projectile_type = /obj/projectile/bullet/c9x19mm
	newtonian_force = 0.6

/obj/item/ammo_casing/c9x19mm/ap
	name = "9x19mm armor-piercing bullet casing"
	desc = "A 9x19mm bullet casing. This one fires an armor-piercing projectile."
	projectile_type = /obj/projectile/bullet/c9x19mm/ap
	custom_materials = AMMO_MATS_AP
	advanced_print_req = TRUE

/obj/item/ammo_casing/c9x19mm/hp
	name = "9x19mm hollow-point bullet casing"
	desc = "A 9x19mm bullet casing. This one fires a hollow-point projectile. Very lethal to unarmored opponents."
	projectile_type = /obj/projectile/bullet/c9x19mm/hp
	advanced_print_req = TRUE

/obj/item/ammo_casing/c9x19mm/ihdf
	name = "9x19mm IHDF bullet casing"
	desc = "A 9x19mm bullet casing. This one fires a bullet of 'Intelligent High-Impact Dispersal Foam', which is best compared to a riot-grade foam dart."
	projectile_type = /obj/projectile/bullet/c9x19mm/ihdf
	harmful = FALSE

/obj/item/ammo_casing/c9x19mm/rubber
	name = "9x19mm rubber bullet casing"
	desc = "A 9x19mm bullet casing. This less than lethal round sure hurts to get shot by, but causes little physical harm."
	projectile_type = /obj/projectile/bullet/c9x19mm/rubber
	harmful = FALSE

// MP-S5 VIG PROJECTILES
/obj/projectile/bullet/c9x17mm
	name = "9x17mm bullet"
	damage = 16
	wound_bonus = -5
	exposed_wound_bonus = 5
	embed_falloff_tile = -3

/obj/projectile/bullet/c9x17mm/ap
	name = "9x17mm armor-piercing bullet"
	damage = 13
	armour_penetration = 35
	embed_type = null
	shrapnel_type = null

/obj/projectile/bullet/c9x17mm/hp
	name = "9x17mm fragmenting bullet"
	damage = 26
	weak_against_armour = TRUE

/obj/projectile/bullet/c9x17mm/ihdf
	name = "9x17mm IHDF bullet"
	damage = 9
	damage_type = STAMINA
	embed_type = /datum/embedding/bullet/c9x17mm_ihdf

/datum/embedding/bullet/c9x17mm_ihdf
	embed_chance = 20
	fall_chance = 4
	jostle_chance = 2
	pain_mult = 3
	pain_stam_pct = 1
	ignore_throwspeed_threshold = TRUE
	jostle_pain_mult = 4
	rip_time = 1 SECONDS

/obj/projectile/bullet/c9x17mm/rubber
	name = "9x17mm rubber bullet"
	icon_state = "pellet"
	damage = 7
	stamina = 16
	ricochets_max = 3
	ricochet_incidence_leeway = 0
	ricochet_chance = 150
	ricochet_decay_damage = 0.9
	shrapnel_type = null
	sharpness = NONE
	embed_type = null

/obj/projectile/bullet/c9x17mm/rubber/better
	name = "9x17mm rubber bullet"
	icon_state = "pellet"
	damage = 7
	stamina = 28
	ricochets_max = 4

/obj/projectile/bullet/c9x17mm/plus_p
	name = "9x17mm +P bullet"
	damage = 25
	wound_bonus = 0
	exposed_wound_bonus = 5

/obj/projectile/bullet/c9x17mm/ht
	name = "9x17mm holo-targetting bullet"
	damage = 20
	wound_bonus = -15

/obj/projectile/bullet/c9x17mm/ht/on_hit(atom/target, blocked, pierce_hit)
	. = ..()
	if(!isliving(target))
		return
	var/mob/living/designated_target = target
	designated_target.apply_status_effect(/datum/status_effect/designated_target)

//Special Override
/obj/item/ammo_casing/c9x19mm/rubber/ready_proj(atom/target, mob/living/user, quiet, zone_override = "", atom/fired_from)
	if(istype(fired_from, /obj/item/gun/ballistic/revolver/protector_revolver))
		QDEL_NULL(loaded_projectile)
		loaded_projectile = new /obj/projectile/bullet/c9x17mm/rubber/better(src)
	return ..()

/obj/item/ammo_casing/c9x19mm/ihdf/ready_proj(atom/target, mob/living/user, quiet, zone_override = "", atom/fired_from)
	if(istype(fired_from, /obj/item/gun/ballistic/revolver/protector_revolver))
		QDEL_NULL(loaded_projectile)
		loaded_projectile = new /obj/projectile/bullet/c9x17mm/rubber/better(src)
	return ..()
// Bubber Related Ammo Override
/obj/item/ammo_casing/c9x17mm/ready_proj(atom/target, mob/living/user, quiet, zone_override = "", atom/fired_from)
	if(istype(fired_from, /obj/item/gun/ballistic/automatic/pistol/sec_glock/smart))
		QDEL_NULL(loaded_projectile)
		loaded_projectile = new /obj/projectile/bullet/security/smart(src)
	return ..()

/obj/item/ammo_box/magazine/security
	name = "pistol magazine (9x17mm)"
	ammo_type = /obj/item/ammo_casing/c9x17mm
	caliber = CALIBER_9X17MM
	max_ammo = 18
	multitype = FALSE
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballisticmags.dmi'
	base_icon_state = "hpistol"
	icon_state = "hpistol"

/obj/item/ammo_box/magazine/security/update_icon_state()
	. = ..()
	icon_state = "[base_icon_state]-[round(ammo_count(), 2)]"

//In the rare edgecase fuckery bubber decides to add more ammo for the pistol, these exists to make it easier to override or remove
/obj/item/ammo_box/magazine/security/splurt_ap
	name = "pistol magazine (9x17mm Armour Piercing)"
	ammo_type = /obj/item/ammo_casing/c9x17mm/ap
	ammo_band_color = "#f8f8f8"
	ammo_band_icon = "+hpistol_ammo_band"

/obj/item/ammo_box/magazine/security/splurt_hp
	name = "pistol magazine (9x17mm Hollow Point)"
	ammo_type = /obj/item/ammo_casing/c9x17mm/hp
	ammo_band_color = "#df0a14"
	ammo_band_icon = "+hpistol_ammo_band"

/obj/item/ammo_box/magazine/security/splurt_rubber
	name = "pistol magazine (9x17mm Rubber)"
	ammo_type = /obj/item/ammo_casing/c9x17mm/rubber
	ammo_band_color = "#5c70da"
	ammo_band_icon = "+hpistol_ammo_band"

/obj/item/ammo_box/magazine/security/splurt_ihdf
	name = "pistol magazine (9x17mm Intelligent Dispersal Foam)"
	ammo_type = /obj/item/ammo_casing/c9x17mm/ihdf
	ammo_band_color = "#7c50a1"
	ammo_band_icon = "+hpistol_ammo_band"

//Holo targetting, override Rocket Eject
/obj/item/ammo_box/magazine/security/rocket
	name = "pistol magazine (9x17mm Holo Targetting)"
	desc = "Contains specialised holo-targetting round that burns on impact.  With a small charge inside that sparks on ejection, this one has less room for ammo and a lethal velocity to it's ejections."
	ammo_type = /obj/item/ammo_casing/c9x17mm/holo_targetting
	max_ammo = 14
	base_icon_state = "hpistol_ht"
	murphy_eject_sound = 'sound/items/weapons/gun/general/rocket_launch.ogg'
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballisticmags.dmi'
	ammo_band_icon = "+hpistol_ammo_band"
	ammo_band_color = "#aa6300"

// .45 RT

/obj/item/ammo_box/magazine/internal/cylinder/romtech45
	ammo_type = /obj/item/ammo_casing/c45rt
	caliber = CALIBER_45RT
	max_ammo = 6

//speedloader
//THESE ONE ARE HERE BECAUSE MY  FUCKING SANITY  IS NOT HERE AS I MAKE THIS PR FOR FAR LONGER THAN I SHOULD BE DOING!!!
/obj/item/ammo_box/speedloader/splurt_9mm
	name = "speed loader (9x17mm)"
	desc = "So you have a perfectly viable caliber, and you want to use it in a revolver, better yet. You decided that you also want a speedloader for it. Mahdi you are mad man."
	icon = 'modular_zzplurt/icons/obj/weapons/guns/misc_ammo.dmi'
	multiple_sprites = AMMO_BOX_PER_BULLET
	ammo_box_multiload = (AMMO_BOX_MULTILOAD_IN | AMMO_BOX_MULTILOAD_OUT_LOADED)
	icon_state = "sl9mm"
	ammo_type = /obj/item/ammo_casing/c9x17mm
	max_ammo = 8
	caliber = CALIBER_9X17MM
	ammo_band_icon = "+sl9mm_ammo_band"
	ammo_band_color = null

/obj/item/ammo_box/speedloader/splurt_9mm/ihdf
	name = "speed loader (9x17mm Intelligent Dispersal Foam)"
	desc = "High velocity dispersal foam that causes no actual harm but transfer almost 100% of the kinetic energy into the body in a very efficient manner."
	ammo_type = /obj/item/ammo_casing/c9x17mm/ihdf
	ammo_band_color = "#7c50a1"

/obj/item/ammo_box/speedloader/splurt_9mm/ap
	name = "speed loader (9x17mm Armour Piercing)"
	desc = "This might hurt, well. if you are shooting it up close anyway."
	ammo_type = /obj/item/ammo_casing/c9x17mm/ap
	ammo_band_color = "#f8f8f8"

/obj/item/ammo_box/speedloader/splurt_9mm/hp
	name = "speed loader (9x17mm Hollow Point)"
	desc = "Will definitely kill something. Probably."
	ammo_type = /obj/item/ammo_casing/c9x17mm/hp
	ammo_band_color = "#df0a14"

/obj/item/ammo_box/speedloader/splurt_9mm/rubber
	name = "speed loader (9x17mm Rubber)"
	desc = "Less-Lethal rubber, these will still cause harm but are very unlikely to kill."
	ammo_type = /obj/item/ammo_casing/c9x17mm/rubber
	ammo_band_color = "#5c70da"

/obj/item/ammo_box/speedloader/splurt_9mm/holo_targetting
	name = "speed loader (9x17mm Holo Targetting)"
	desc = "Holo Targetting munition designed for supporting teammate, these actually hits pretty hard."
	ammo_type = /obj/item/ammo_casing/c9x17mm/holo_targetting
	ammo_band_color = "#aa6300"

/obj/item/ammo_box/speedloader/splurt_9mm/plus_p
	name = "speed loader (9x17mm +P)"
	desc = "Improved manufacturing standard, increasing overall stopping power and reliability at all range."
	ammo_type = /obj/item/ammo_casing/c9x17mm/plus_p
	ammo_band_color = "#aa6300"

//these are only obtainable via illegal tech or traitor uplink
/obj/item/ammo_box/speedloader/c45rt
	name = "speed loader (.45 RT)"
	desc = "Designed to quickly reload six-chamber .45 Romulus Technology revolver."
	icon = 'modular_zzplurt/icons/obj/weapons/guns/misc_ammo.dmi'
	icon_state = "45"
	base_icon_state = "45"
	ammo_type = /obj/item/ammo_casing/c45rt
	max_ammo = 6
	caliber = CALIBER_45RT
	ammo_band_icon = "+45_ammo_band"
	ammo_band_color = null
	custom_materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT * 3)

/obj/item/ammo_box/speedloader/c45rt/hv
	name = "speed loader (.45 RT High Velocity)"
	ammo_type = /obj/item/ammo_casing/c45rt/hv
	ammo_band_color = COLOR_AMMO_TRUESTRIKE

/obj/item/ammo_box/speedloader/c45rt/update_icon_state()
	. = ..()
	icon_state = "[base_icon_state]-base"

/obj/item/ammo_box/speedloader/c45rt/update_overlays()
	. = ..()
	if(!LAZYLEN(stored_ammo))
		return
	for(var/inserted_ammo in 1 to stored_ammo.len)
		var/obj/item/ammo_casing/c45rt/boolet = stored_ammo[inserted_ammo]
		. += "45-[boolet::lead_or_nuh]-[inserted_ammo]"

/obj/item/ammo_casing/c45rt
	name = ".45 RT heavy revolver bullet"
	desc = "A rimmed cartridge with a solid steel core, incredible stopping power"
	icon = 'modular_zzplurt/icons/obj/weapons/guns/misc_ammo.dmi'
	icon_state = "magnum"
	caliber = CALIBER_45RT
	projectile_type = /obj/projectile/bullet/c45rt
	var/lead_or_nuh = "lead"

/obj/item/ammo_casing/c45rt/hv
	name = ".45 RT high velocity bullet"
	desc = "A rimmed cartridge with more propellant and a shaped armour piercing cap, less stopping power"
	icon_state = "magnum_hv"
	projectile_type = /obj/projectile/bullet/c45rt/hv
	lead_or_nuh = "nuh"

/obj/projectile/bullet/c45rt
	name = "heavy .45 revolver bullet"
	damage = 30
	wound_bonus = -25
	stamina = 9

/obj/projectile/bullet/c45rt/hv
	name = "high velocity .45 revolver bullet"
	damage = 25
	armour_penetration = 30
	speed = 1.6
	stamina = 0

// M45A5 PROJECTILES

/obj/projectile/bullet/c460rowland
	name = ".460 Rowland bullet"
	damage = 40
	stamina = 15 //knock the winds outta ya
	wound_bonus = -5
	stamina_falloff_tile = 0.3

/obj/projectile/bullet/c460rowland/ap
	name = ".460 Rowland armor-piercing bullet"
	damage = 30
	wound_bonus = -25
	armour_penetration = 40
	damage_falloff_tile = 0
	stamina_falloff_tile = 0
	embed_type = null
	shrapnel_type = null

// VICEROY PROJECTILES
/obj/projectile/bullet/c9x19mm
	name = "9x19mm bullet"
	damage = 20
	embed_type = /datum/embedding/bullet/c9x19mm

/datum/embedding/bullet/c9x19mm
	embed_chance = 10
	fall_chance = 4
	jostle_chance = 3
	ignore_throwspeed_threshold = TRUE
	pain_stam_pct = 0.3
	pain_mult = 4
	jostle_pain_mult = 5
	rip_time = 1 SECONDS

/obj/projectile/bullet/c9x19mm/ap
	name = "9x19mm armor-piercing bullet"
	damage = 17
	armour_penetration = 40
	embed_type = null
	shrapnel_type = null

/obj/projectile/bullet/c9x19mm/hp
	name = "9x19mm fragmenting bullet"
	damage = 30
	weak_against_armour = TRUE

/obj/projectile/bullet/c9x19mm/ihdf
	name = "9x19mm IHDF bullet"
	damage = 13
	damage_type = STAMINA
	embed_type = /datum/embedding/bullet/c9x19mm_ihdf

/datum/embedding/bullet/c9x19mm_ihdf
	embed_chance = 25
	fall_chance = 3
	jostle_chance = 3
	pain_mult = 4
	pain_stam_pct = 2
	ignore_throwspeed_threshold = TRUE
	jostle_pain_mult = 5
	rip_time = 1 SECONDS

/obj/projectile/bullet/c9x19mm/rubber
	name = "9x19mm rubber bullet"
	icon_state = "pellet"
	damage = 8
	stamina = 25
	wound_bonus = -20
	ricochets_max = 3
	ricochet_incidence_leeway = 0
	ricochet_chance = 150
	ricochet_decay_damage = 0.9
	shrapnel_type = null
	sharpness = NONE
	embed_type = null

//WT550 4.6x30mm Override
/obj/projectile/bullet/c46x30mm
	wound_bonus = 0
	armour_penetration = 10

/obj/projectile/bullet/c46x30mm/ap
	armour_penetration = 45

// PRIVATE SECURITY AR AMMO CODE

/obj/item/ammo_box/magazine/c68
	name = "Bulwark rifle magazine (6.8mm Caseless)"
	desc = "A magazine loaded with 6.8mm caseless rounds, specifically used for modern Nanotrasen rifles."
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballisticmags.dmi'
	icon_state = "ar68mm"
	base_icon_state = "ar68mm"
	ammo_type = /obj/item/ammo_casing/c68
	multiple_sprites = AMMO_BOX_FULL_EMPTY
	multiple_sprite_use_base = TRUE
	caliber = CALIBER_68MM
	max_ammo = 30
	multitype = FALSE

/obj/item/ammo_casing/c68
	name = "6.8mm caseless round"
	desc = "A high-velocity caseless round used in modern Nanotrasen rifles."
	icon_state = "223-casing"
	caliber = CALIBER_68MM
	projectile_type = /obj/projectile/bullet/c68
	advanced_print_req = TRUE

/obj/item/ammo_casing/c68/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/caseless)

/obj/projectile/bullet/c68
	name = "6.8mm caseless bullet"
	damage = 27
	armour_penetration = 20
	wound_bonus = -15
	wound_falloff_tile = 0

//Rigid Storage and things that we probably should less-shitcode
//Why care for balance in ERP server? Because the average players aren't good
/obj/item/storage/pouch/extended_casing_pouch
	name = "large revolver casing pouch"
	desc = "A large pouch with straps for holding loose revolver casing and nothing else.."
	icon = 'modular_zzplurt/icons/obj/weapons/guns/misc_ammo.dmi'
	icon_state = "reloadpouch"

/obj/item/storage/pouch/extended_casing_pouch/Initialize(mapload)
	. = ..()
	atom_storage.max_specific_storage = WEIGHT_CLASS_SMALL
	atom_storage.max_total_storage = 24
	atom_storage.max_slots = 24
	atom_storage.numerical_stacking = FALSE
	atom_storage.can_hold = typecacheof(list( /obj/item/ammo_casing/c357, /obj/item/ammo_casing/c38, /obj/item/ammo_casing/c45rt))
