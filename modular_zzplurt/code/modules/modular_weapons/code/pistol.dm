#define COMPANY_ROMSYN "It has <b>[span_red("Sword of Romulus")]</b> stamped onto it."

//Pistol as in anything that is compact and fired one handed
/obj/item/gun/ballistic/revolver/rom_rhino
	name = "\improper 'Rhino' Revolver"

	desc = "A ceremonial revolver issued to Romulus Federation's officers. Ceremonial does not mean props. As these revolver are fully functional and chambered in uncommon .45 RT"
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballistic_40x32.dmi'
	fire_delay = 5
	icon_state = "rhino"
	w_class = WEIGHT_CLASS_NORMAL
	accepted_magazine_type = /obj/item/ammo_box/magazine/internal/cylinder/romtech45
	fire_sound = 'modular_zzplurt/sound/items/weapons/gun/gunshot_strong.ogg'
	can_modify_ammo = TRUE
	initial_caliber = CALIBER_45RT
	initial_fire_sound = 'modular_zzplurt/sound/items/weapons/gun/gunshot_strong.ogg'
//Taken from https://github.com/ParadiseSS13/Paradise/blob/51e176654c3d86d61707689c9ab218edd36153c3/sound/weapons/gunshots/gunshot_strong.ogg
//No attribution available for authorship
	alternative_caliber = CALIBER_38
	alternative_fire_sound = 'sound/items/weapons/gun/revolver/shot_alt.ogg'
	alternative_ammo_misfires = FALSE

/obj/item/gun/ballistic/revolver/rhino/add_seclight_point()
	// The revolver's light comes attached but is unremovable.
	AddComponent(/datum/component/seclite_attachable, \
		starting_light = new /obj/item/flashlight/seclite(src), \
		is_light_removable = FALSE, \
		light_overlay_icon = 'modular_zubbers/icons/obj/weapons/guns/ballistic.dmi', \
		light_overlay = "niimpocketrevolver_light")

/obj/item/gun/ballistic/revolver/rhino/give_manufacturer_examine()
	AddElement(/datum/element/manufacturer_examine, COMPANY_ROMSYN)

/obj/item/gun/ballistic/revolver/rom_rhino/examine(mob/user)
	. = ..()
	. += "This revolver can also use .38 rounds by applying wrench to the barrel should you lack access to ammunition bench."

/obj/item/gun/ballistic/revolver/protector_revolver
	fire_delay = 0
	initial_caliber = CALIBER_9X17MM

/obj/item/ammo_box/magazine/internal/cylinder/sec9mm
	max_ammo = 8
	ammo_type = /obj/item/ammo_casing/c9x17mm
	caliber = CALIBER_9X17MM

//Hey, so if you ever read this and wondered, Why this rework? Well, because I couldn't stand the idea of someone who can go on and crush other people's dreams.
// When me and anne worked together on all sorts of PR, primarily anything that involve sec balances. We remind ourselves who are we coding for
//I think there's nothing more harmful than the clique that lead to the murphy becoming a thing, even more so it was allowed to exist in this state for so long.
/obj/item/gun/ballistic/automatic/pistol/sec_glock
	name = "\improper 'Ladon' Security Pistol"
	desc = "A well built all rounder standard sidearm of Nanotrasen station security force chambered in 9x17mm. It comes with a revolutionary quick-reload system. Now in high capacity and with 2-round bursts!"
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballistic_40x32.dmi'
	icon_state = "ladon"
	accepted_magazine_type = /obj/item/ammo_box/magazine/security
	fire_sound = 'modular_zubbers/sound/weapons/gun/lock/shot.ogg'
	fire_delay = 0
	burst_delay = 4
	burst_size = 2
	suppressor_x_offset = 5
	can_suppress = TRUE
	actions_types = list(/datum/action/item_action/toggle_firemode)

/obj/item/gun/ballistic/automatic/pistol/sec_glock/add_seclight_point()
	// The revolver's light comes attached but is unremovable.
	AddComponent(/datum/component/seclite_attachable, \
		light_overlay_icon = 'modular_zzplurt/icons/obj/weapons/guns/ballistic_40x32.dmi', \
		light_overlay = "niimpocketrevolver_light")

//This is because we're already overriding other bits anyway,  so i'm not feeling like touching that unless cato does.
/obj/item/gun/ballistic/automatic/pistol/sec_glock/smart
	icon = 'modular_zzplurt/icons/obj/weapons/guns/ballistic_40x32.dmi'
	projectile_damage_multiplier = 1
	burst_delay = 0
	burst_size = 1
	actions_types = list()

/*
Kali Note
I should note that during testing the gun could honest to god have it's fire delay as low as 0
And it would still not be kinda eh. main issue is caused by server ticklag
The differences now is that this actually scales with the round tech
as opposed to "I literally do not have anything else and I cannot melee it" I don't like that
Because the majority of the antagonist ran on this server can be shoved down or stunned.
Which make the murphy paradoxically awful for security
Because it make them do things they shouldn't while also being a gun that is objectively worse than nothing.
This is neither, this is actually better than nothing. While being balanced around mid to late round antagonist with the weaker starting ammo (That you switch out to HP or AP)
Less Damage, more Ammo. It keeps armour actually relevant for antagonist, HP ammo for simple mob and unarmoured target. AP Ammo for mid to late round against armoured thraet (But with notably less damage per hit)
This is fair and nice.
*/

/obj/item/gun/ballistic/automatic/pistol/m1911/gold
	name = "Gold-Trimmed M1911"
	desc = "A classic .460 ceres handgun with a small magazine capacity. Now much more expensive for those antique collectors!"
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/company_and_or_faction_based/romulus_technology/pistol.dmi'
	icon_state = "m1911"

/obj/item/gun/ballistic/automatic/pistol/m1911/gold/give_manufacturer_examine()
	AddElement(/datum/element/manufacturer_examine, COMPANY_NANOTRASEN)

/obj/item/gun/ballistic/automatic/pistol/m45a5
	name = "M45A5 \"Goliath\" Heavy Service Pistol"
	desc = "A large-frame, semi-automatic sidearm chambered in .460 Rowland, the M45A5 \"Goliath\" is built for sheer stopping power. \
		Its reinforced construction and high-pressure recoil system give it a profile reminiscent of old Desert Eagle-pattern pistols, delivering \
		immense force at the cost of heavy recoil and limited practicality. Reliable and brutally effective, it excels at close-range to mid-range \
		engagements where power matters more than finesse."
	icon = 'modular_skyrat/modules/modular_weapons/icons/obj/company_and_or_faction_based/romulus_technology/pistol.dmi'
	icon_state = "m45a5"
	w_class = WEIGHT_CLASS_NORMAL
	accepted_magazine_type = /obj/item/ammo_box/magazine/m45a5
	can_suppress = FALSE
	special_mags = TRUE
	recoil = 2.5
	fire_delay = 1 SECONDS
	force = 10
	fire_sound = 'modular_skyrat/modules/modular_weapons/sounds/pistol_heavy.ogg'

/obj/item/gun/ballistic/automatic/pistol/m45a5/give_manufacturer_examine()
	AddElement(/datum/element/manufacturer_examine, COMPANY_ROMTECH)

/obj/item/gun/ballistic/automatic/pistol/m45a5/examine(mob/user)
	. = ..()
	. += span_notice("You can <b>examine closer</b> to learn a little more about this weapon.")

/obj/item/gun/ballistic/automatic/pistol/m45a5/examine_more(mob/user)
	. = ..()

	. += "Originally designed by Romulus Technology during the early stages of the NRI-Sol Border War, the M45A5 was born out of necessity \
		rather than ambition. Trade embargoes and tightening restrictions left the Romulus Federation cut off from traditional weapons suppliers, \
		forcing rapid domestic development. \
		<br>\
		<br>\
		Drawing from an advanced Sol-based design, the pistol was pushed into production with little time for \
		refinement, simple in appearance, but devastatingly effective in practice. Despite its unassuming profile, the weapon quickly became more than \
		just a tool of war. As the newly formed Romulus National Army adopted it en masse, the M45A5 grew into a symbol of resistance and self-reliance. \
		Older NRI-pattern weapons, once standard issue, came to represent an era of foreign dependence and political pressure, one the Federation was \
		eager to leave behind. \
		<br>\
		<br>\
		To those who carried it, the Goliath was never just a sidearm. It was a reminder of hardship, of independence hard-won, \
		and of a future no longer dictated by outside powers. Weapons cannot bring back what was lost, but in the hands of the Romulus people, this one \
		ensured there was still something left to protect."

	return .

/obj/item/gun/ballistic/automatic/pistol/viceroy
	name = "\improper NTX-12 \"Viceroy\" Executive Pistol"
	desc = "A premium sidearm issued exclusively to high-ranking Nanotrasen executives, \
		the NTX-12 \"Viceroy\" is designed for both personal defense and quiet authority, \
		the Viceroy combines compact ergonomics with reinforced internal systems capable of \
		handling its unusually powerful round. Chambered in 9x19mm. Its angular slide \
		and dense barrel assembly reflect its purpose: controlled, decisive force in the hands \
		of those who command it. A polished polymer grip with embedded smart-sensor nodes ensures \
		user-specific recoil compensation, making it both secure and effortless to wield."
	icon = 'modular_zzplurt/icons/obj/guns/48x32_nt_guns.dmi'
	icon_state = "viceroy"
	w_class = WEIGHT_CLASS_NORMAL
	accepted_magazine_type = /obj/item/ammo_box/magazine/viceroy
	can_suppress = FALSE
	recoil = 0.25
	fire_delay = 0.2 // fuck if I know if this changes anything.
	fire_sound = 'modular_skyrat/modules/modular_weapons/sounds/pistol_light.ogg'
	rack_sound = 'sound/items/weapons/gun/pistol/rack.ogg'
	lock_back_sound = 'sound/items/weapons/gun/pistol/slide_lock.ogg'
	bolt_drop_sound = 'sound/items/weapons/gun/pistol/slide_drop.ogg'

/obj/item/gun/ballistic/automatic/pistol/viceroy/give_manufacturer_examine()
	AddElement(/datum/element/manufacturer_examine, COMPANY_NANOTRASEN)

/obj/item/gun/ballistic/automatic/pistol/viceroy/examine(mob/user)
	. = ..()
	. += span_notice("You can <b>examine closer</b> to learn a little more about this weapon.")

/obj/item/gun/ballistic/automatic/pistol/viceroy/examine_more(mob/user)
	. = ..()

	. += "The NTX-12 \"Viceroy\" was commissioned following a series of high-profile security \
	breaches targeting Nanotrasen's upper management aboard deep-space installations. Standard-issue \
	sidearms were deemed insufficient, not due to lack of lethality, but due to a failure in presence. \
	Executives needed something that was not only effective, but symbolic. In which the Viceroy was manufactured."

	return .

#undef COMPANY_ROMSYN
