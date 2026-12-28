//Upstream defines that were undefined
#define ABSORB_NUTRITION_BARRIER 100
#define NUTRITION_PER_DAMAGE 2
#define NUTRITION_PER_KILL 50
#define VORE_SOUND_VOLUME 35
#define PREYLOOP_VOLUME 70
#define TRAIT_SOURCE_VORE "vore"


#define DIGEST_MODE_DRAIN "Drain"
#define DIGEST_MODE_HEAL "Heal"

// SPLURT MODULAR EDIT START - Chomp/Vorestation port: Shrink/Grow/Size Steal/Egg modes
#define DIGEST_MODE_SHRINK "Shrink"
#define DIGEST_MODE_GROW "Grow"
#define DIGEST_MODE_SIZE_STEAL "Size Steal"
#define DIGEST_MODE_EGG "Egg"
// SPLURT MODULAR EDIT END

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

// SPLURT MODULAR EDIT START - Chomp/Vorestation port: Shrink/Grow/Size Steal/Egg modes

/// How much a prey's size changes per belly processing tick in resize modes
#define VORE_RESIZE_STEP 0.01
/// Default target size for the Shrink/Grow/Size Steal modes
#define DEFAULT_SHRINK_GROW_SIZE 0.5
/// How long (in deciseconds) prey gestate in the Egg mode before being laid
#define DEFAULT_EGG_GESTATION 3000
/// Time it takes to crack open a vore egg and release its occupant
#define EGG_HATCH_TIME 5 SECONDS

GLOBAL_LIST_INIT(belly_examine_messages, list(
	"%pred's %belly bulges noticeably with %prey inside.",
	"A visible outline shifts within %pred's %belly, where %prey squirms around.",
	"%pred's %belly jostles and swells as %prey moves inside it.",
	"You can tell something substantial is riding inside %pred's %belly."
))

GLOBAL_LIST_INIT(egg_lay_messages_owner, list(
	"Your %belly gives one final, heaving contraction, and %prey is laid within an egg!",
	"You feel the last of %prey's gestation settle, and an egg rolls out into your hands.",
	"Your %belly shudders, and with a wet sound, an egg containing %prey drops free."
))

GLOBAL_LIST_INIT(egg_lay_messages_prey, list(
	"%pred's %belly clenches around you one last time, and the world shifts as you're laid into an egg!",
	"You're carried along a familiar path and set gently into a shell of your own.",
	"The walls of %pred's %belly push you out one final time, and you settle into an egg."
))

GLOBAL_LIST_INIT(mode_shift_messages_owner, list(
	"Your %belly churns angrily - %prey's struggles have put it into overdrive!",
	"%prey's squirming seems to whet your %belly's appetite."
))

GLOBAL_LIST_INIT(mode_shift_messages_prey, list(
	"The walls of %pred's %belly clamp down around you as their internals ramp up!",
	"Your struggling only seems to excite %pred's %belly!"
))

// SPLURT MODULAR EDIT END
