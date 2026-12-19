// All processed hepothermia areas
GLOBAL_LIST_INIT(hypothermia_areas, list())
GLOBAL_LIST_INIT(hear_sources, list())



/// -15degC
#define TM15C 258.15
/// -30degC
#define TM30C 243.15
/// -40degC
#define TM40C 233.15
/// -70degC
#define TM70C 203.15
/// -90degC
#define TM90C 183.15
/// -130degC
#define TM130C 143.15
/// -150degC
#define TM150C 123.15



#define AREA_TRAIT_NOWEATHER_EFFECT "area_no_weather_overlay"
#define AREA_TRAIT_SUNLIGHT "area_sunlight"



#define COMSIG_MOB_HEAT_SOURCE_ACT "mob_heat_source"


#define MAJOR_ANNOUNCEMENT_TEXT(string) ("<span class='major_announcement_text'>" + string + "</span>")
#define CHAT_ALERT_COLORED_SPAN(color, string) ("<div class='chat_alert_" + color + "'>" + string + "</div>")
#define CHAT_ALERT_DEFAULT_SPAN(string) ("<div class='chat_alert_default'>" + string + "</div>")

/proc/speaker_announce(message, prefix = "...From the speakers comes: ", sound, color = "default", list/mob/players = GLOB.player_list, encode = TRUE)
	if(!message)
		return

	if(encode)
		message = html_encode(message)

	var/announcement_text = MAJOR_ANNOUNCEMENT_TEXT(prefix + " " + message)
	var/final_announcement = CHAT_ALERT_COLORED_SPAN(color, announcement_text)

	var/sound_to_play = sound ? sound : SSstation.announcer.get_rand_alert_sound()
	dispatch_announcement_to_players(final_announcement, players, sound_to_play)

/mob/proc/dispatch_personal_announcement(message, sound = 'sound/effects/alert.ogg', volume = 50)
	var/header = ANNOUNCEMENT_HEADER(generate_unique_announcement_header("Automated AI Voice"))
	var/text = MAJOR_ANNOUNCEMENT_TEXT(message)
	var/finalized = CHAT_ALERT_DEFAULT_SPAN(jointext(list(header, text), ""))
	dispatch_announcement_to_players(finalized, list(src), should_play_sound = FALSE)
	playsound_local(src, sound, volume)


#undef CHAT_ALERT_COLORED_SPAN
#undef ANNOUNCEMENT_HEADER

// Arctic mutant / corrupted boss AI

/// Turf the mutant spawned on, it guards this area and returns to it
#define BB_ARCTIC_HOME "bb_arctic_home"
/// Assoc list of mob -> world.time when they hurt a packmate nearby
#define BB_ARCTIC_PACK_THREATS "bb_arctic_pack_threats"
/// Ally or turf to fall back to after giving up a chase
#define BB_ARCTIC_REGROUP "bb_arctic_regroup"
/// Who we fled from, the pack gets pointed at them once we regroup
#define BB_ARCTIC_RALLY_TARGET "bb_arctic_rally_target"
/// Assoc list of targets we gave up on, skipped by targeting until we regroup
#define BB_ARCTIC_IGNORED "bb_arctic_ignored"
/// Assoc list of target -> world.time we first got scared of their fire
#define BB_ARCTIC_FEAR_START "bb_arctic_fear_start"
/// world.time until which we hug cover after being shot
#define BB_ARCTIC_COVER_UNTIL "bb_arctic_cover_until"
/// world.time until which we push and ignore incoming fire
#define BB_ARCTIC_PUSH_UNTIL "bb_arctic_push_until"
/// How long being hurt by someone keeps them a priority threat
#define ARCTIC_THREAT_MEMORY (20 SECONDS)
/// Range we check for packmates fighting the same target
#define ARCTIC_FOCUS_RANGE 9
/// How much better a new target must score before we swap
#define ARCTIC_SWAP_MARGIN 3
/// How far from home a mutant chases alone
#define ARCTIC_LEASH_RANGE 10
/// How far from home a mutant chases at all
#define ARCTIC_MAX_CHASE 30
/// Packmates this close count as backup
#define ARCTIC_ALLY_RANGE 6
/// Range heads are counted in for the outnumbered check
#define ARCTIC_ODDS_RANGE 7
/// arctic_stalk modes
#define ARCTIC_STALK_FRONT "front"
#define ARCTIC_STALK_FIRE "fire"
/// How long mutants take cover after getting shot
#define ARCTIC_COVER_TIME (4 SECONDS)
/// How long they then push regardless of fire
#define ARCTIC_PUSH_TIME (6 SECONDS)
/// Items that scare mutants when held lit
#define BB_ARCTIC_FEARED_ITEMS "bb_arctic_feared_items"
/// Distance band mutants keep while stalking (fire, waiting for the front line)
#define BB_ARCTIC_STALK_MIN "bb_arctic_stalk_min"
#define BB_ARCTIC_STALK_MAX "bb_arctic_stalk_max"
/// Cooldown key for the scout's pack call
#define BB_ARCTIC_CALL_COOLDOWN "bb_arctic_call_cd"
/// Shared cooldown between boss abilities
#define BB_MUTANT_BOSS_ABILITY_COOLDOWN "bb_boss_ability_cd"

#define MUTANT_ABILITY_CHARGE "bb_boss_charge"
#define MUTANT_ABILITY_TENTACLE "bb_boss_tentacle"
#define MUTANT_ABILITY_LEAP "bb_boss_leap"
#define MUTANT_ABILITY_BONE "bb_boss_bone"
#define MUTANT_ABILITY_BONE_WAVE "bb_boss_bone_wave"
#define MUTANT_ABILITY_CRUSH_CHARGE "bb_boss_crush_charge"
#define MUTANT_ABILITY_CRUSH_WAVE "bb_boss_crush_wave"
/// Test arena dummies count as hostile players for the outnumbered check
#define TRAIT_ARCTIC_TEST_ENEMY "arctic_test_enemy"
/// Thermal candela beacons needed in one network before their burners light
#define ARCTIC_HEAT_CHAIN 4
/// Trait source for the crash intro lock
#define HYPOTHERMIA_INTRO_TRAIT "hypothermia_intro"
/// Keeps a player from talking, moving, using hands or UIs during the crash intro. Emotes are blocked by signal.
#define HYPOTHERMIA_INTRO_LOCK list(TRAIT_MUTE, TRAIT_EMOTEMUTE, TRAIT_INCAPACITATED, TRAIT_IMMOBILIZED, TRAIT_HANDS_BLOCKED, TRAIT_UI_BLOCKED, TRAIT_PULL_BLOCKED)
/// Climbing out of a crevasse alone, bare-handed and with a pickaxe or climbing hook
#define CREVASSE_CLIMB_TIME (4 MINUTES)
#define CREVASSE_GEAR_CLIMB_TIME (2 MINUTES)
/// Hauling someone else up
#define CREVASSE_RESCUE_TIME (8 SECONDS)
/// How far from the clicked tile a rescuer can reach someone
#define CREVASSE_RESCUE_RANGE 3
/// Chance for an unarmored faller to break a limb, and how much each point of melee armor on it takes off
#define CREVASSE_FRACTURE_CHANCE 85
#define CREVASSE_ARMOR_FACTOR 3
/// How far from a start landmark a player may come down
#define HYPOTHERMIA_LANDING_SPREAD 4
/// How far a lone climber looks for solid ground
#define CREVASSE_EXIT_RANGE 7
