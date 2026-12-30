// Re-declared locally because modular_zubbers undefs its own copy in z_undefs.dm
#define VORE_DB_REPO "bubber_vore"
#define VORE_DB_VERSION "1.0"
#define VORE_BELLY_KEY "version"
#define VORE_BELLY_VERSION "1.0"
#define ABSORB_NUTRITION_BARRIER 100
#define NUTRITION_PER_DAMAGE 2
#define NUTRITION_PER_KILL 50
#define VORE_SOUND_VOLUME 35
#define PREYLOOP_VOLUME 70
#define TRAIT_SOURCE_VORE "vore"
#define DIGESTION_NOISE_COOLDOWN 10 SECONDS
#define PREF_TRINARY_NEVER 0
#define PREF_TRINARY_PROMPT 1
#define PREF_TRINARY_ALWAYS 2
#define MAX_PREY CONFIG_GET(number/vore_max_prey)
#define MAX_BRUTE_DAMAGE CONFIG_GET(number/vore_max_brute_damage)
#define MAX_BURN_DAMAGE CONFIG_GET(number/vore_max_burn_damage)
#define MIN_ESCAPE_TIME CONFIG_GET(number/vore_min_escape_time)
#define DEFAULT_ESCAPE_TIME CONFIG_GET(number/vore_default_escape_time)
#define MAX_ESCAPE_TIME CONFIG_GET(number/vore_max_escape_time)
#define MAX_VERB_LENGTH CONFIG_GET(number/vore_max_verb_length)
#define MAX_VORE_MESSAGE_LENGTH CONFIG_GET(number/vore_max_message_length)
#define MIN_VORE_MESSAGE_LENGTH CONFIG_GET(number/vore_min_message_length)
#define MATRYOSHKA_BANNED CONFIG_GET(flag/vore_matryoshka_banned)
#define NO_DEAD CONFIG_GET(flag/vore_no_dead)
#define REQUIRES_PLAYER CONFIG_GET(flag/vore_requires_player)

#define DIGEST_MODE_SAFE "Safe"
#define DIGEST_MODE_DIGEST "Digest"
#define DIGEST_MODE_ABSORB "Absorb"
#define DIGEST_MODE_UNABSORB "Unabsorb"
#define DIGEST_MODE_DRAIN "Drain"
#define DIGEST_MODE_HEAL "Heal"
#define DIGEST_MODE_SELECTIVE "Selective"
#define DIGEST_MODE_NUMB "Numbing"
#define DIGEST_MODE_STEAL "Steal"
#define DIGEST_MODE_SHRINK "Shrink"
#define DIGEST_MODE_GROW "Grow"
#define DIGEST_MODE_SIZE_STEAL "Size Steal"
#define DIGEST_MODE_EGG "Egg"

// Reagent belly mode bitflags (CHOMP / Rogue Star)
#define REAGENT_MODE_NUTRI (1<<0)
#define REAGENT_MODE_DIGEST (1<<1)
#define REAGENT_MODE_ABSORB (1<<2)
#define REAGENT_MODE_DRAIN (1<<3)

// Fullscreen overlay layer stack (above base FULLSCREEN_LAYER = 2)
#define BELLY_FULLSCREEN_BASE_LAYER 2.0
#define BELLY_FULLSCREEN_LAYER_1 2.1
#define BELLY_FULLSCREEN_LAYER_2 2.2
#define BELLY_FULLSCREEN_LAYER_3 2.3
#define BELLY_FULLSCREEN_REAGENT_LAYER 2.4
#define BELLY_HEALTHBAR_LAYER 2.5

// Rogue Star visual vore_healthbar.dmi themes (code/rs_ui/rs_ui.dm)
GLOBAL_LIST_INIT(rs_healthbar_themes, list(
	"Inside",
	"Stomach",
	"Churn",
	"Tight",
	"Mouth",
	"Tube",
	"Tunnel",
	"Womb",
	"Between",
	"Pocket",
	"Hand",
	"Fist",
	"D-Pet",
))

// Safe bounds for vore resizing via /mob/living/update_transform()
#define VORE_MIN_SIZE 0.25
#define VORE_MAX_SIZE 2.0

// Exact icon_states in modular_zzplurt/icons/mob/screen_full_colorized_vore.dmi
GLOBAL_LIST_INIT(rs_belly_fullscreen_colorized_states, list(
	"dark",
	"base",
	"a_kind_of_tumby",
	"a_kind_of_tumby_b",
	"a_kind_of_coils",
	"a_kind_of_coils_tight",
	"a_kind_of_vines",
	"a_synth_flesh_mono",
	"a_synth_flesh_mono_hole",
	"a_anim_belly",
	"multi_layer_test_tummy",
	"yet_another_tumby",
	"another_tumby",
	"a_tumby",
	"da_tumby",
	"gematically_angular",
	"entrance_to_a_tumby",
	"passage_to_a_tumby",
	"destination_tumby",
	"destination_tumby_fluidless",
	"post_tumby_passage",
	"post_tumby_passage_fluidless",
	"not_quite_tumby",
	"could_it_be_a_tumby",
	"anibelly",
	"totally_mawful",
	"further_mawful",
	"robot",
	"beak",
	"squeeze",
	"semitrans",
))

// Exact icon_states in modular_zzplurt/icons/mob/screen_full_vore.dmi
GLOBAL_LIST_INIT(rs_belly_fullscreen_states, list(
	"dark",
	"base",
	"brown_internals",
	"a_tumby",
	"another_tumby",
	"da_tumby",
	"yet_another_tumby",
	"synth_tumby",
	"you_know_what_this_is",
	"you_know_what_this_is_b",
	"a_kind_of_tumby",
	"a_kind_of_tumby_b",
	"a_kind_of_coils",
	"a_kind_of_coils_tight",
	"a_kind_of_vines",
	"a_synth_flesh_mono",
	"a_synth_flesh_mono_hole",
	"a_anim_belly",
	"a_bright_tumby",
	"multi_layer_test_tummy",
	"gematically_angular",
	"entrance_to_a_tumby",
	"passage_to_a_tumby",
	"destination_tumby",
	"destination_tumby_fluidless",
	"post_tumby_passage",
	"post_tumby_passage_fluidless",
	"not_quite_tumby",
	"could_it_be_a_tumby",
	"anibelly",
	"totally_mawful",
	"further_mawful",
	"robot",
	"beak",
	"squeeze",
	"semitrans",
))

// Exact icon_states in modular_zzplurt/icons/mob/screen_full_colorized_vore_overlays.dmi
GLOBAL_LIST_INIT(rs_belly_fullscreen_overlay_states, list(
	"multi_layer_test_tummy_nc",
	"yet_another_tumby_nc",
	"another_tumby_nc",
	"a_tumby_nc",
	"da_tumby_nc",
	"gematically_angular_nc",
	"entrance_to_a_tumby_l1",
	"entrance_to_a_tumby_l2",
	"entrance_to_a_tumby_nc",
	"passage_to_a_tumby_l1",
	"passage_to_a_tumby_nc",
	"destination_tumby_l1",
	"destination_tumby_nc",
	"destination_tumby_fluidless_nc",
	"post_tumby_passage_l1",
	"post_tumby_passage_nc",
	"post_tumby_passage_fluidless_nc",
	"not_quite_tumby_nc",
	"could_it_be_a_tumby_l1",
	"could_it_be_a_tumby_l1_nc",
	"totally_mawful_nc",
	"further_mawful_nc",
	"robot_l1",
	"robot_l2",
	"beak_l1",
	"beak_l2",
	"beak_nc",
	"semitrans_nc",
))

// Exact icon_states in modular_zzplurt/icons/effects/sludgeoverlay_vr.dmi
GLOBAL_LIST_INIT(rs_contamination_colors, list(
	"green",
	"white",
	"black",
	"grey",
	"yellow",
	"red",
	"blue",
	"orange",
	"purple",
	"lime",
	"brown",
	"darkred",
	"cyan",
	"beige",
	"pink",
))

// Contamination flavor word lists (Rogue Star)
GLOBAL_LIST_INIT(rs_contamination_flavors, list(
	"Generic" = list("acrid", "bedraggled", "begrimed", "churned", "contaminated", "cruddy", "damp", "digested", "dirty", "drenched", "drippy", "filthy", "foul", "funky", "gloppy", "gooey", "grimy", "gunky", "icky", "juicy", "messy", "mucky", "mushy", "nasty", "noxious", "oozing", "pungent", "putrid", "saucy", "slimy", "sloppy", "sloshed", "sludgy", "smeary", "smelly", "soaked", "soggy", "soiled", "sopping", "squashy", "squishy", "stained", "sticky", "stinky", "tainted"),
	"Acrid" = list("acrid", "caustic", "churned", "chymous", "digested", "discolored", "drippy", "foul", "gloppy", "gooey", "grimy", "mucky", "mushy", "noxious", "oozing", "pungent", "putrid", "slimy", "sloppy", "sludgy", "slushy", "soupy", "stained", "sticky", "tainted"),
	"Dirty" = list("bedraggled", "begrimed", "besmirched", "blemished", "contaminated", "cruddy", "dirty", "discolored", "filthy", "grimy", "grubby", "gunky", "messy", "mucky", "smeary", "smudgy", "soiled", "stained", "tainted", "tarnished", "unclean"),
	"Musky" = list("drenched", "drippy", "funky", "gooey", "juicy", "messy", "musky", "raunchy", "saucy", "slimy", "sloppy", "slushy", "smeary", "smelly", "soggy", "squishy", "sticky", "tainted"),
	"Smelly" = list("filthy", "foul", "funky", "malodorous", "nasty", "noxious", "pungent", "putrescent", "putrid", "rancid", "reeking", "smelly", "stenchy", "stinky", "whiffy"),
	"Slimy" = list("slimy", "sloppy", "drippy", "glistening", "dripping", "gunky", "slimed", "mucky", "viscous", "dank", "glutinous", "syrupy", "slippery", "gelatinous"),
	"Wet" = list("damp", "drenched", "drippy", "gloppy", "gooey", "juicy", "oozing", "slimy", "slobbery", "sloppy", "sloshed", "sludgy", "slushy", "soaked", "soggy", "sopping", "squashy", "squishy", "sticky"),
))

// Exact icon_states in modular_zzplurt/icons/obj/egg_new_vr.dmi and egg_open_vr.dmi
GLOBAL_LIST_INIT(rs_egg_types, list(
	"Egg" = "egg",
	"Unathi" = "egg_unathi",
	"Tajara" = "egg_tajaran",
	"Akula" = "egg_akula",
	"Skrell" = "egg_skrell",
	"Sergal" = "egg_sergal",
	"Nevrean" = "egg_nevrean",
	"Human" = "egg_human",
	"Slime" = "egg_slime",
	"Unique" = "egg_unique",
	"Xenochimera" = "egg_scree",
	"Xenomorph" = "egg_xenomorph",
	"Chocolate" = "egg_chocolate",
	"Boney" = "egg_pellet",
	"Slime Glob" = "egg_slimeglob",
	"Chicken" = "egg_chicken",
	"Synthetic" = "egg_synthetic",
	"Bluespace Floppy" = "egg_floppy",
	"Bluespace Compressed File" = "egg_file",
	"Bluespace CD" = "egg_cd",
	"Escape Pod" = "egg_escapepod",
	"Cooking Error" = "egg_badrecipe",
	"Web Cocoon" = "egg_cocoon",
	"Honeycomb" = "egg_honeycomb",
	"Bug Cocoon" = "egg_bugcocoon",
	"Rock" = "egg_rock",
	"Yellow" = "egg_yellow",
	"Blue" = "egg_blue",
	"Green" = "egg_green",
	"Orange" = "egg_orange",
	"Purple" = "egg_purple",
	"Red" = "egg_red",
	"Rainbow" = "egg_rainbow",
	"Spotted Pink" = "egg_pinkspots",
	// SPLURT pregnancy egg sprites (modular_zzplurt/icons/obj/lewd/egg.dmi)
	"Spider Cluster" = "egg_spidercluster",
	"Dragon" = "egg_dragon",
	"Corrupted Demon" = "egg_corrupteddemon",
	"Holy" = "egg_holy",
	"Fish" = "egg_fish",
	"Insectoid" = "egg_insectoid",
	"Ashwalker" = "egg_ashwalker",
	"Void" = "egg_void",
	"Polychrome" = "egg_polychrome",
	"Ratvar" = "egg_ratvar",
	"Hybrid" = "egg_hybrid",
))

GLOBAL_LIST_INIT(splurt_egg_states, list(
	"egg_spidercluster",
	"egg_dragon",
	"egg_corrupteddemon",
	"egg_holy",
	"egg_fish",
	"egg_insectoid",
	"egg_ashwalker",
	"egg_void",
	"egg_polychrome",
	"egg_ratvar",
	"egg_hybrid",
))

// Reagent presets mapped to real /tg/station reagent paths
GLOBAL_LIST_INIT(rs_reagent_presets, list(
	"Water" = list("path" = /datum/reagent/water, "name" = "water", "cost" = 1, "amount" = 1, "color" = "#0064C877"),
	"Milk" = list("path" = /datum/reagent/consumable/milk, "name" = "milk", "cost" = 15, "amount" = 1, "color" = "#DFDFDF"),
	"Cream" = list("path" = /datum/reagent/consumable/cream, "name" = "cream", "cost" = 15, "amount" = 1, "color" = "#DFD7AF"),
	"Honey" = list("path" = /datum/reagent/consumable/honey, "name" = "honey", "cost" = 15, "amount" = 1, "color" = "#FFFF00"),
	"Cherry Jelly" = list("path" = /datum/reagent/consumable/cherryjelly, "name" = "cherry jelly", "cost" = 10, "amount" = 1, "color" = "#801E28"),
	"Digestive Acid" = list("path" = /datum/reagent/toxin/acid, "name" = "digestive acid", "cost" = 1, "amount" = 1, "color" = "#664330"),
	"Space Cleaner" = list("path" = /datum/reagent/space_cleaner, "name" = "space cleaner", "cost" = 10, "amount" = 1, "color" = "#A5F0EE"),
	"Lube" = list("path" = /datum/reagent/lube, "name" = "lube", "cost" = 10, "amount" = 1, "color" = "#009CA8"),
	"Nutriment" = list("path" = /datum/reagent/consumable/nutriment, "name" = "nutriment", "cost" = 10, "amount" = 1, "color" = "#664330"),
	"Multiver" = list("path" = /datum/reagent/medicine/c2/multiver, "name" = "multiver", "cost" = 10, "amount" = 1, "color" = "#8040FF"),
))

// On-mob belly sprite base prefixes in Bellies.dmi / Taur_Bellies.dmi
GLOBAL_LIST_INIT(rs_belly_sprite_states, list(
	"Human (Belly)" = list("icon" = 'modular_zzplurt/icons/mob/Bellies.dmi', "stages" = list("HBelly1", "HBelly2", "HBelly3")),
	"Human (Torso)" = list("icon" = 'modular_zzplurt/icons/mob/Bellies.dmi', "stages" = list("TBelly1", "TBelly2", "TBelly3")),
	"Human (Lower)" = list("icon" = 'modular_zzplurt/icons/mob/Bellies.dmi', "stages" = list("LHBelly1", "LBelly2", "LBelly3")),
	"Taur (Normal)" = list("icon" = 'modular_zzplurt/icons/mob/Taur_Bellies.dmi', "stages" = list("TaurN-Belly-1", "TaurN-Belly-2", "TaurN-Belly-3")),
	"Taur (Equine)" = list("icon" = 'modular_zzplurt/icons/mob/Taur_Bellies.dmi', "stages" = list("TaurE-Belly-1", "TaurE-Belly-2", "TaurE-Belly-3")),
	"Taur (Sect/Drone)" = list("icon" = 'modular_zzplurt/icons/mob/Taur_Bellies.dmi', "stages" = list("TaurSectDrone-Belly-1", "TaurSectDrone-Belly-2", "TaurSectDrone-Belly-3")),
	"Taur (Big Leggy)" = list("icon" = 'modular_zzplurt/icons/mob/Taur_Bellies.dmi', "stages" = list("Taurbigleggy-Belly-1 idle", "Taurbigleggy-Belly-2 idle", "Taurbigleggy-Belly-3 idle")),
	"Taur (CKT)" = list("icon" = 'modular_zzplurt/icons/mob/Taur_Bellies.dmi', "stages" = list("TaurCKT-Belly-1 idle", "TaurCKT-Belly-2 idle", "TaurCKT-Belly-3 idle")),
))

GLOBAL_LIST_INIT(rs_selective_choices, list("Default", "Digest", "Absorb", "Drain"))

GLOBAL_LIST_INIT(drain_messages_owner, list(
	"You feel %prey's energy flowing into you as your %belly drains them.",
	"Your %belly hungrily saps %prey's strength, feeding you their essence.",
	"You feel reinvigorated as your %belly draws sustenance from %prey without harming them.",
	"Your %belly gently pulls nutrition from %prey, leaving them tired but whole."
))

GLOBAL_LIST_INIT(drain_messages_prey, list(
	"You feel your energy flowing into %pred as their %belly drains you.",
	"%pred's %belly hungrily saps your strength, feeding them your essence.",
	"You feel tired as %pred's %belly draws sustenance from you without causing pain.",
	"%pred's %belly gently pulls nutrition from you, leaving you exhausted but unharmed."
))

GLOBAL_LIST_INIT(heal_messages_owner, list(
	"Your %belly gently surrounds %prey in soothing warmth, mending their wounds.",
	"You feel your %belly's comforting embrace healing %prey's injuries.",
	"Your %belly pulses with restorative energy, closing %prey's wounds.",
	"You sense your %belly working to repair the damage to %prey's body."
))

GLOBAL_LIST_INIT(heal_messages_prey, list(
	"%pred's %belly gently surrounds you in soothing warmth, mending your wounds.",
	"You feel %pred's %belly's comforting embrace healing your injuries.",
	"%pred's %belly pulses with restorative energy, closing your wounds.",
	"You sense %pred's %belly working to repair the damage to your body."
))

GLOBAL_LIST_INIT(numb_messages_prey, list(
	"A soothing numbness spreads through you inside %pred's %belly.",
	"%pred's %belly relaxes your muscles, making it hard to keep moving.",
	"Warm waves inside %pred's %belly dull your senses and sap your stamina."
))
