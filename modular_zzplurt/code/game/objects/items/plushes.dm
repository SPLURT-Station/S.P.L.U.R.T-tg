
/obj/item/toy/plush/Initialize(mapload)
	. = ..()
	if(plappable)
		create_storage(max_slots = 1, max_specific_storage = WEIGHT_CLASS_SMALL, canhold = list(/obj/item/clothing/sextoy/dildo, /obj/item/clothing/sextoy/fleshlight, /obj/item/clothing/sextoy/portal_fleshlight))

/obj/item/toy/plush/examine(mob/user)
	. = ..()
	if(!plappable)
		return
	if(locate(/obj/item/clothing/sextoy/dildo) in src)
		. += span_notice("There is a wet dildo attached to it!")
	else if(locate(/obj/item/clothing/sextoy/fleshlight) in src)
		. += span_notice("There is a wet fleshlight inserted in it!")
	else if(locate(/obj/item/clothing/sextoy/portal_fleshlight) in src)
		. += span_notice("There is real portal fleshlight inserted in it!")
	else
		. += span_notice("It looks like there's a slot for a sex toy.")

/obj/item/toy/plush/attack(mob/living/target, mob/living/user, params)
	if(!istype(target) || !plappable)
		return ..()

	var/obj/item/clothing/sextoy/foundToy = locate(/obj/item/clothing/sextoy) in src
	if(foundToy)
		foundToy.attack(target, user, params)
		src.GetComponent(/datum/component/squeak)?.play_squeak()
	else
		return ..()

/obj/item/toy/plush/chaotic_toaster
	name = "Chaotic toaster"
	desc = "You arent sure if this plushie want a hug, or harvest your organs, or both"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "chaotic_toaster"
	worn_icon_state = "chaotic_toaster"
	attack_verb_simple = list("beep", "boop", "ping")
	attack_verb_continuous = list("beeps", "boops", "pings")
	squeak_override = list('modular_zzplurt/sound/machines/beep.ogg' = 1)

/obj/item/toy/plush/Synth
	name = "Synth plushie"
	desc = "An adorable stuffed toy that resembles a very happy synth."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plushie_synth"
	worn_icon_state = "plushie_synth"

/obj/item/toy/plush/mal0
	name = "Mal0 plushie"
	desc = "An adorable stuffed toy that resembles something you download on your pda."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plushie_mal0"
	worn_icon_state = "plushie_mal0"

/obj/item/toy/plush/nobl
	name = "Nobl plushie"
	desc = "It seems to be a small canine, not necessarily latex like you would suspect for some reason, but extremely squishy."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "nobl_plush"
	worn_icon_state = "nobl_plush"
	squeak_override = list('modular_zzplurt/sound/misc/dog_toy.ogg' = 1)
	plappable = FALSE //You can fuck this one already

/obj/item/toy/plush/foth
	name = "Foth Plushie"
	desc = "A plushie mixed between a fox and a moth, seemingly representing a magical being with a funny tophat."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "foth_plush"
	worn_icon_state = "foth_plush"
	squeak_override = list('modular_zzplurt/sound/misc/fox_squeak.ogg' = 1, 'modular_zzplurt/sound/misc/fox_squeak1.ogg' = 1, 'modular_zzplurt/sound/misc/fox_squeak2.ogg' = 1)

/obj/item/toy/plush/braixen
	name = "Braixen Plushie"
	desc = "A plushie resembling a whimsical short yellow creature"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "braixen"
	worn_icon_state = "braixen"

/obj/item/toy/plush/ethanol_shark
	name = "Ethanol shark plushie"
	desc = "Like a fine drink, when the good times are there, he was there to make them better."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "leo_oxto"
	worn_icon_state = "leo_oxto"
	squeak_override = list('modular_zzplurt/sound/voice/raptor_purr.ogg' = 1)

/obj/item/toy/plush/thomas_plush
	name = "Thomas The Tank Engine Plushie"
	desc = "A plushie resembling Thomas, an anthropomorphised steam Locomotive."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "thomas_plush"
	worn_icon_state = "thomas_plush"
	squeak_override	= list('modular_zzplurt/sound/misc/thomas_whistle_movie.ogg' = 1)

/obj/item/toy/plush/ollie
	name = "Foxcoon Plushie"
	desc = "A strange foxcoon plushie with a huge, floofy tail and a strange odor..."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "ollie_plush"
	worn_icon_state = "ollie_plush"
	squeak_override = list('modular_zzplurt/sound/voice/farts/fart9.ogg' = 1)

/obj/item/toy/plush/artificer_kobold
	name = "Artificer Kobold"
	desc = "A lifesized recreation of a kobold from a popular tabletop roleplaying game, additional accessories such as hat and rifle not included. Wait, what do you mean you've seen it? It's brand new!"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "artificer_kobold"
	worn_icon_state = "artificer_kobold"
	squeak_override = list('modular_zubbers/code/modules/emotes/sound/voice/yip.ogg' = 1)

/obj/item/toy/plush/mossy
	name = "Ethereal Skulldog Plushie"
	desc = "It's a marketable plushie of our glorious leader, There seems to be some extra padding on the rear area..."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plushie_mossy"
	worn_icon_state = "plushie_mossy"
	attack_verb_simple = list("lick", "nuzzle", "hump", "bark")
	attack_verb_continuous = list("licks", "nuzzles", "humps", "barks")
	squeak_override = list('modular_zzplurt/sound/voice/bork.ogg' = 1, 'modular_skyrat/modules/emotes/sound/voice/bark1.ogg' = 1, 'modular_skyrat/modules/emotes/sound/voice/bark2.ogg' = 1)

/obj/item/toy/plush/panic
	name = "Tired Raccoon Plushie"
	desc = "He doesn't want to be here. Tired, exhausted, and hailing from maints. \
		The plushie has a camcorder stuck in it's stuffing... You can't take it out."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plushie_panic"
	worn_icon_state = "plushie_panic"
	attack_verb_simple = list("record", "clip", "examine")
	attack_verb_continuous = list("records", "clips", "examines")
	squeak_override = list('modular_skyrat/modules/emotes/sound/voice/wurble.ogg' = 1, 'modular_skyrat/modules/emotes/sound/voice/warbles.ogg' = 10)

/obj/item/toy/plush/tree_ferret
	name = "Tree Ferret Plushie"
	desc = "This plush will always put on a smile to make your day as bright as the sun. \
		Hugging him makes you feel warm and fuzzy. Comes with plush chemical vials to fix your non emotional traumas too!"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plushie_sels"
	worn_icon_state = "plushie_sels"
	attack_verb_simple = list("hug", "cackle at", "health analyze")
	attack_verb_continuous = list("hugs", "cackles at", "health analyzes")
	squeak_override = list('sound/effects/bush/crunchybushwhack1.ogg' = 1)

/obj/item/toy/plush/plush_bro
	name = "Homeboy Plush"
	desc = "A rosey-colored bro. A depiction of an absolute homeboy, This fox figurine sports massive boots, a big tail, and it's own eyepatch!"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plush_bro"
	worn_icon_state = "plush_bro"
	attack_verb_simple = list("beast")
	attack_verb_continuous = list("beasts")
	squeak_override = list('modular_zzplurt/sound/voice/gachi/woop.ogg' = 1)

/obj/item/toy/plush/toaste_plushy
	name = "Marketable Toaste Plushie"
	desc = "Oh God. A particularly marketable and mischievous-looking plushie of a... Fox? Dog? ...Cat? You can't really tell..."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "toaste_plush"
	gender = MALE
	squeak_override = list('modular_skyrat/modules/emotes/sound/voice/bark2.ogg' = 1)
	plappable = FALSE // Doesn't want

/obj/item/toy/plush/glitchy_protogen
	name = "Glitchy Protogen Plush"
	desc = "A plushie of a glitchy protogen, It's lights appear to flicker once in awhile."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "glitchy_protogen"
	worn_icon_state = "glitchy_protogen"
	plappable = FALSE // Can already plap

/obj/item/toy/plush/glitchy_protogen/Initialize(mapload)
	. = ..()
	register_context()

/obj/item/toy/plush/glitchy_protogen/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_ALT_LMB] = "Transform into a dildo"
	return CONTEXTUAL_SCREENTIP_SET

/obj/item/toy/plush/glitchy_protogen/click_alt(mob/user)
	user.put_in_hands(new /obj/item/clothing/sextoy/dildo/glitchy_protogen(loc))
	qdel(src)
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/sextoy/dildo/glitchy_protogen
	name = "Glitchy Protogen Dildo"
	desc = "A dildo of a glitchy protogen, It's lights appear to flicker once in awhile."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "glitchy_protogen_dildo"
	base_icon_state = "glitchy_protogen_dildo"
	inhand_icon_state = null
	worn_icon_state = "glitchy_protogen_dildo"
	change_sprite = FALSE

/obj/item/clothing/sextoy/dildo/glitchy_protogen/Initialize(mapload)
	. = ..()
	register_context()

/obj/item/clothing/sextoy/dildo/glitchy_protogen/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	. = ..()
	context[SCREENTIP_CONTEXT_ALT_LMB] = "Transform into a plushie"
	return CONTEXTUAL_SCREENTIP_SET

/obj/item/clothing/sextoy/dildo/glitchy_protogen/click_alt(mob/user)
	user.put_in_hands(new /obj/item/toy/plush/glitchy_protogen(loc))
	qdel(src)
	return CLICK_ACTION_SUCCESS

/obj/item/toy/plush/incuboi
	name = "Incuboi Plushie"
	desc = "There's a sickening aura of judgement surrounding this soft, oddly warm plushie.  Looks to be made from expensive material."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "plushie_sindri"
	worn_icon_state = "plushie_sindri"
	attack_verb_simple = list("corrupt", "scoff at", "drain", "tempt", "judge")
	attack_verb_continuous = list("corrupt", "scoff at", "drain", "tempt", "judge")
	squeak_override = list('modular_zzplurt/sound/voice/male_sigh.ogg' = 1)
	resistance_flags = FIRE_PROOF | LAVA_PROOF

/obj/item/toy/plush/red_mut
	name = "\improper Marketable Mutt Plushie"
	desc = "This plushie looks like someone who's been on station... How the heck did this thing even get made?"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "redmut"
	gender = MALE
	squeak_override = list('modular_zzplurt/sound/voice/bork.ogg' = 1, 'modular_skyrat/modules/emotes/sound/voice/bark1.ogg' = 1, 'modular_skyrat/modules/emotes/sound/voice/bark2.ogg' = 1)

/obj/item/toy/plush/fentalynn
	name = "\improper Yapping Fox Plushie"
	desc = "With the consequences of Fenlynn deciding to fuck with the <b>Wizard Federation</b> having caught up with her, she has suffered the wrath of Plaucifico the Flaccid, having been polymorphed into a marketable plushie."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "fentalynn"
	attack_verb_simple = list("beat", "bully", "assault", "harass", "abuse", "yap")
	attack_verb_continuous = list("beats", "bullies", "assaults", "harasses", "abuses", "yaps")
	squeak_override = list('modular_zzplurt/sound/voice/yap.ogg' = 19, 'modular_skyrat/modules/alerts/sound/security_levels/delta.ogg' = 1)
	plappable = FALSE // Doesn't want

/obj/item/toy/plush/doctoraddy
	name = "Doctor Addy Plushie"
	desc = "The crudely drawn cardboard hospital ID says that she's A Real Doctor™, but holding the plushie doesn't inspire confidence. A velcro pouch on the bottom contains a baggie full of cheese."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "doctoraddy"
	attack_verb_simple = list("perform", "heal", "cheese")
	attack_verb_continuous = list("performs", "heals", "cheeses")
	squeak_override = list('modular_zzplurt/sound/voice/yip.ogg' = 19, 'modular_zubbers/sound/alerts/violet.ogg' = 1)

/obj/item/toy/plush/fuckassrabit
	name = "\improper Wabbit of Gier"
	desc = "You get the unbridled sense of superiority and vanity from this plushie"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "dumbrabbit"
	gender = MALE
	squeak_override = list('modular_zzplurt/sound/items/donorplushsound.ogg' = 1)

/obj/item/toy/plush/zenplush
	name = "\improper Fluffy plushie"
	desc = "A warm fluffy plushie, it seems very cuddleable"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "zenplush"
	gender = FEMALE
	squeak_override = list('modular_zzplurt/sound/items/donorawoo.ogg' = 1)

/obj/item/toy/plush/novaplush
	name = "\improper Marketable Nova Plushie"
	desc = "even when I am not here, I will always be here."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "novaplush"
	gender = FEMALE
	squeak_override = list('modular_zubbers/sound/emotes/sound_voice_mar.ogg' = 1)

/obj/item/toy/plush/aurumplush
	name = "Gilded Synth"
	desc = "A regal-looking synth that walks on all four, you can't tell if this plushie is made of real gold or painted that way.. It comes with built-in LED's!"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "aurumplush"
	attack_verb_simple = list("beep", "boop", "ping")
	attack_verb_continuous = list("beeps", "boops", "pings")
	squeak_override = list('modular_zzplurt/sound/machines/beep.ogg' = 1)

/obj/item/toy/plush/hatesplush
	name = "Stunningly fat tailed plushie"
	desc = "Plushie of a dark lizard with very big tail. It holds a soft RPD in hand"
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "hatesplush"
	attack_verb_simple = list("claw", "hiss", "tail slap")
	attack_verb_continuous = list("claws", "hisses", "tail slaps")
	squeak_override = list('sound/effects/gas_hissing.ogg' = 10, 'sound/effects/valve_opening.ogg' = 10, 'sound/items/weapons/egloves.ogg' = 10, 'sound/machines/hypertorus/loops/hypertorus_nominal.ogg' = 1 )
	plappable = FALSE // Doesn't want

/obj/item/toy/plush/lemiplush
	name = "Lemi Plushie"
	desc = "A terrific, soft plushie depicting a blue teshari with a blank stare. It smells faintly of chicken nuggets and yells out when squeezed. Quite the creature."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "lemiplush"
	attack_verb_simple = list("squeak", "yip", "scream")
	attack_verb_continuous = list("squeaks", "yips", "screams")
	squeak_override = list('modular_zubbers/sound/emotes/screams/slug_scream.ogg' = 1)

/obj/item/toy/plush/sampleplush
	name = "Sample Plush Golden Retriever"
	desc = "A plush golden retriever filled with stuffing. The fur is rather soft to the touch."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "sampleplush"
	attack_verb_simple = list("bark", "woof", "smacks")
	attack_verb_continuous = list("barks", "woofs", "smacks")
	squeak_override = list('modular_zzplurt/sound/misc/bonk.ogg' = 1)

/obj/item/toy/plush/jamletplush
	name = "\improper Republic Jamlet Commander"
	desc = "Despite being from the far reaches of the galaxy, this thing--this CREATURE--has made it here somehow. Made by Iriadni Industries, it's a plushie that mimics a republic hero! What hero? I dunno... It's probably a jamn?- Jammy?- JAMLET! It's oddly weighted in the head..."
	icon = 'modular_zzplurt/icons/obj/plushes.dmi'
	icon_state = "jammer"
	lefthand_file = 'modular_zzplurt/icons/mob/inhands/misc/plushes_lefthand.dmi'
	righthand_file = 'modular_zzplurt/icons/mob/inhands/misc/plushes_righthand.dmi'
	inhand_icon_state = "jammer"
	gender = FEMALE
	attack_verb_simple = list("commend", "salute", "honor")
	attack_verb_continuous = list("commends", "salutes", "honors")
	squeak_override = list('modular_skyrat/modules/mounted_machine_gun/sound/cock_bolt.ogg' = 1)
