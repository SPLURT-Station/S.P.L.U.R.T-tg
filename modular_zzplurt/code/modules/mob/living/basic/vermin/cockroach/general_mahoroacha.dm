/// A damage-adapting roach with modular actions, stomp handling, and custom combat AI.
/mob/living/basic/cockroach/general_mahoroacha
	name = "Divine General Mahoroacha"
	desc = "Eight-Handled Sword Divergent Sila Divine General Mahoroacha is a pale, eyeless cockroach. An ominous eight-spoked golden wheel floats above it. Whatever fails to kill it teaches it."
	icon = 'modular_zzplurt/icons/mob/living/basic/vermin/cockroach/general_mahoroacha.dmi'
	icon_state = "general_mahoroacha"
	icon_living = "general_mahoroacha"
	icon_dead = "general_mahoroacha_dead"
	health = 1000
	maxHealth = 1000
	// Movement uses a delay: divide by 1.1 for 10% more base movement speed.
	speed = 1.25 / 1.1
	gender = NEUTER
	basic_mob_flags = NONE
	gold_core_spawnable = NO_SPAWN
	minion_path = null
	ai_controller = /datum/ai_controller/basic_controller/mahoroacha
	melee_damage_lower = 14
	melee_damage_upper = 17
	armour_penetration = 20
	melee_damage_type = BRUTE
	melee_attack_cooldown = CLICK_CD_MELEE
	obj_damage = 60
	environment_smash = ENVIRONMENT_SMASH_STRUCTURES
	attack_verb_continuous = "pummels"
	attack_verb_simple = "pummel"
	attack_sound = 'sound/items/weapons/punch1.ogg'
	/// Fraction of actual HP damage accumulated since the previous turn to heal.
	var/wheel_heal_fraction = 0.33
	/// Offensive damage is independent of max HP. Defensive thresholds below still use maxHealth.
	var/attack_damage_multiplier = 1
	var/death_bolt_damage = 25
	var/death_bolt_range = 20
	var/death_bolt_cooldown = 3 SECONDS
	var/death_bolt_projectile_type = /obj/projectile/mahoroacha_death_bolt
	var/list/death_bolt_angles = list(0)
	var/charge_hit_damage = 25
	var/charge_cooldown = 15 SECONDS
	var/wheel_cooldown = 30 SECONDS
	var/repulse_cooldown = 20 SECONDS
	var/attraction_cooldown = 15 SECONDS
	var/repulse_action_type = /datum/action/cooldown/spell/aoe/repulse/mahoroacha
	COOLDOWN_DECLARE(death_bolt_timer)
	/// Additive resistance cap. Physiology multiplies incoming damage by (1 - resistance).
	var/adaptation_cap = 0.9
	/// Each exposed type gains at least this much resistance on a turn.
	var/minimum_adaptation_gain = 0.1
	/// Each exposed type gains at most this much resistance on one turn.
	var/maximum_adaptation_gain = 0.3
	/// Exposure equal to 30% of max HP earns the maximum 30-point increase.
	var/damage_for_maximum_gain_fraction = 0.3
	/// Damage categories supported by basic mobs, kept separate before their HP damage becomes brute.
	var/list/adaptation = list(BRUTE = 0, BURN = 0, TOX = 0, OXY = 0, STAMINA = 0)
	var/list/damage_since_turn = list()
	var/hp_damage_since_turn = 0
	/// Stomps form their own channel, independent of ordinary brute resistance.
	var/stomp_adaptation_stage = 0
	var/stomp_since_turn = FALSE
	var/applying_stomp_damage = FALSE
	var/successful_stomps = 0
	/// Same chance as a normal cockroach. Walking, light step, size and airborne checks still apply.
	var/stomp_chance = 50
	var/list/stomp_damage_fractions = list(0.10, 0.07, 0.03)
	/// Base AI exposure threshold; the controller also considers health, spacing and nearby enemies.
	var/ai_wheel_damage_fraction = 0.1
	/// High-priority defense bypasses random AI reviews after this much new HP damage, if ready.
	var/ai_fast_wheel_damage_fraction = 0.1
	var/datum/action/cooldown/mahoroacha_wheel/wheel_action
	var/datum/action/cooldown/spell/aoe/repulse/mahoroacha/repulse_action
	var/datum/action/cooldown/mob_cooldown/charge/mahoroacha/charge_action
	var/datum/action/cooldown/spell/aoe/mahoroacha_attraction/attraction_action

/// A separate multiplier gives exactly double offense without multiplying again for the larger HP pool.
/mob/living/basic/cockroach/general_mahoroacha/ascended
	name = "Ascended Divine General Mahoroacha"
	health = 5000
	maxHealth = 5000
	speed = (1.25 / 1.1) / 1.5
	attack_damage_multiplier = 2
	death_bolt_cooldown = 2 SECONDS
	death_bolt_projectile_type = /obj/projectile/mahoroacha_death_bolt/ascended
	death_bolt_angles = list(-6, 0, 6)
	charge_cooldown = 5 SECONDS
	wheel_cooldown = 5 SECONDS
	repulse_cooldown = 5 SECONDS
	attraction_cooldown = 5 SECONDS
	repulse_action_type = /datum/action/cooldown/spell/aoe/repulse/mahoroacha/ascended

/mob/living/basic/cockroach/general_mahoroacha/Initialize(mapload)
	refresh_combat_damage()
	// Set this before the parent installs atmosphere/temperature requirements.
	enable_modsuit_space_support()
	. = ..()
	if(. == INITIALIZE_HINT_QDEL)
		return
	// Cockroach initialization can apply an Icebox tint; the selected white/gold palette is intentional.
	remove_atom_colour(FIXED_COLOUR_PRIORITY)
	name = initial(name)
	real_name = name
	desc = initial(desc)
	// Space protections are innate; do not inherit the joke nuclear/radiation immunity.
	REMOVE_TRAIT(src, TRAIT_NUKEIMMUNE, INNATE_TRAIT)
	REMOVE_TRAIT(src, TRAIT_RADIMMUNE, INNATE_TRAIT)
	qdel(GetComponent(/datum/component/squashable))
	AddComponent(/datum/component/squashable/mahoroacha, squash_chance = stomp_chance, squash_flags = SQUASHED_ALWAYS_IF_DEAD|SQUASHED_DONT_SQUASH_IN_CONTENTS)
	AddElement(/datum/element/wall_tearer, allow_reinforced = FALSE)
	wheel_action = new(src)
	wheel_action.cooldown_time = wheel_cooldown
	wheel_action.Grant(src)
	repulse_action = new repulse_action_type(src)
	repulse_action.cooldown_time = repulse_cooldown
	repulse_action.Grant(src)
	charge_action = new(src)
	charge_action.cooldown_time = charge_cooldown
	charge_action.Grant(src)
	attraction_action = new(src)
	attraction_action.cooldown_time = attraction_cooldown
	attraction_action.Grant(src)

/mob/living/basic/cockroach/general_mahoroacha/Destroy()
	QDEL_NULL(attraction_action)
	QDEL_NULL(charge_action)
	QDEL_NULL(wheel_action)
	QDEL_NULL(repulse_action)
	return ..()

/mob/living/basic/cockroach/general_mahoroacha/Login()
	. = ..()
	if(client)
		reach_length = 2

/mob/living/basic/cockroach/general_mahoroacha/Logout()
	reach_length = 1
	return ..()

/mob/living/basic/cockroach/general_mahoroacha/melee_attack(atom/target, list/modifiers, ignore_cooldown = FALSE)
	var/allowed_reach = client ? 2 : 1
	var/distance = get_dist(src, target)
	if(!target || distance < 0 || distance > allowed_reach || !target.IsReachableBy(src, allowed_reach))
		return FALSE
	. = ..()
	if(. && !client && istype(ai_controller, /datum/ai_controller/basic_controller/mahoroacha))
		var/datum/ai_controller/basic_controller/mahoroacha/controller = ai_controller
		controller.after_landed_hit(target)
	if(!. || !isliving(target))
		return
	var/mob/living/victim = target
	// Gorilla-style effects with half-duration paralysis: 20% one second; otherwise throw one or two tiles.
	if(prob(20))
		victim.Paralyze(1 SECONDS)
		visible_message(span_danger("[src] knocks [victim] down!"))
	else
		victim.throw_at(get_edge_target_turf(victim, dir), range = rand(1, 2), speed = 7, thrower = src)

/// Set initial variant damage once; ordinary VV edits must persist through subsequent attacks.
/mob/living/basic/cockroach/general_mahoroacha/proc/refresh_combat_damage()
	melee_damage_lower = get_attack_damage(initial(melee_damage_lower))
	melee_damage_upper = get_attack_damage(initial(melee_damage_upper))
	obj_damage = get_attack_damage(initial(obj_damage))

/mob/living/basic/cockroach/general_mahoroacha/proc/get_attack_damage(amount)
	return amount * attack_damage_multiplier

/// Handle close RMB before the wall-tearing element sees an ordinary unarmed attack.
/mob/living/basic/cockroach/general_mahoroacha/UnarmedAttack(atom/target, proximity_flag, list/modifiers)
	if(LAZYACCESS(modifiers, RIGHT_CLICK))
		shoot_death_bolt(target)
		return TRUE
	return ..()

/mob/living/basic/cockroach/general_mahoroacha/ranged_secondary_attack(atom/target, modifiers)
	return shoot_death_bolt(target)

/mob/living/basic/cockroach/general_mahoroacha/proc/shoot_death_bolt(atom/target)
	if(charge_action?.in_progress)
		return FALSE
	if(QDELETED(target) || target == src || !isturf(loc) || stat != STABLE || HAS_TRAIT(src, TRAIT_INCAPACITATED) || HAS_TRAIT(src, TRAIT_PACIFISM) || !can_unarmed_attack())
		return FALSE
	if(!COOLDOWN_FINISHED(src, death_bolt_timer) || get_dist(src, target) > death_bolt_range || !can_see(src, target, death_bolt_range))
		return FALSE
	COOLDOWN_START(src, death_bolt_timer, death_bolt_cooldown)
	face_atom(target)
	playsound(src, 'sound/effects/magic/clockwork/ratvar_attack.ogg', 100, TRUE)
	for(var/angle_offset in death_bolt_angles)
		fire_death_bolt_projectile(target, angle_offset)
	return TRUE

/// Simultaneous angular offsets produce a shotgun pattern, with one sound and one shared firing cooldown.
/mob/living/basic/cockroach/general_mahoroacha/proc/fire_death_bolt_projectile(atom/target, angle_offset = 0)
	var/obj/projectile/mahoroacha_death_bolt/bolt = new death_bolt_projectile_type(get_turf(src))
	bolt.firer = src
	bolt.fired_from = src
	if(!bolt.aim_projectile(target, src, deviation = angle_offset))
		qdel(bolt)
		return null
	bolt.fire()
	return bolt

/// Charge contains sleeps; keep it out of the AI behavior's non-sleeping planning stack.
/mob/living/basic/cockroach/general_mahoroacha/proc/start_divine_charge(atom/target)
	set waitfor = FALSE
	if(!QDELETED(charge_action) && charge_action.IsAvailable())
		charge_action.Trigger(target = target)

/// The Colossus appearance and armor penetration, without its explosion or NPC-dusting hooks.
/obj/projectile/mahoroacha_death_bolt
	name = "death bolt"
	icon_state = "chronobolt"
	damage = 25
	armour_penetration = 100
	speed = 1
	damage_type = BRUTE
	pass_flags = PASSTABLE
	plane = GAME_PLANE
	range = 20
	var/can_damage_objects = FALSE

/obj/projectile/mahoroacha_death_bolt/ascended
	damage = 50
	speed = 2
	can_damage_objects = TRUE

/obj/projectile/mahoroacha_death_bolt/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/parriable_projectile)

/obj/projectile/mahoroacha_death_bolt/fire(fire_angle, atom/direct_target)
	if(istype(firer, /mob/living/basic/cockroach/general_mahoroacha))
		var/mob/living/basic/cockroach/general_mahoroacha/roach = firer
		damage = roach.get_attack_damage(roach.death_bolt_damage)
		range = roach.death_bolt_range
	return ..()

/// Stop on nonliving obstructions before bullet_act, object damage, wall dents or other hit effects.
/obj/projectile/mahoroacha_death_bolt/prehit_pierce(atom/target)
	if(!isliving(target) && !(can_damage_objects && isobj(target)))
		return PROJECTILE_DELETE_WITHOUT_HITTING
	return ..()

/// Ordinary cockroaches ignore explosions entirely. This boss instead takes damage that it can adapt to.
/mob/living/basic/cockroach/general_mahoroacha/ex_act(severity, target, origin)
	if(origin && istype(origin, /datum/spacevine_mutation) && isvineimmune(src))
		return FALSE
	switch(severity)
		if(EXPLODE_DEVASTATE)
			apply_damage(maxHealth * 0.5, BRUTE)
		if(EXPLODE_HEAVY)
			apply_damage(maxHealth * 0.06, BRUTE)
		if(EXPLODE_LIGHT)
			apply_damage(maxHealth * 0.03, BRUTE)
	return TRUE

/// This hook retains the original category even though basic mobs transfer burn/toxin/oxygen into brute loss.
/mob/living/basic/cockroach/general_mahoroacha/on_damage_loss_changed(amount, updating_health, forced, damage_type)
	if(amount > 0 && stat != DEAD)
		if(applying_stomp_damage)
			stomp_since_turn = TRUE
			hp_damage_since_turn += amount
		else if(!forced && (damage_type in adaptation))
			damage_since_turn[damage_type] += amount
			if(damage_type != STAMINA)
				hp_damage_since_turn += amount
	. = ..()

/// React only after all deferred damage is reflected in HP and lethal damage has resolved.
/mob/living/basic/cockroach/general_mahoroacha/updatehealth()
	. = ..()
	if(!QDELETED(src) && stat != DEAD && istype(ai_controller, /datum/ai_controller/basic_controller/mahoroacha))
		var/datum/ai_controller/basic_controller/mahoroacha/controller = ai_controller
		controller.react_to_damage()

/// Resolves a successful stomp without invoking a normal cockroach's instant gib.
/mob/living/basic/cockroach/general_mahoroacha/proc/take_adapting_stomp()
	if(stat == DEAD || HAS_TRAIT(src, TRAIT_GODMODE))
		return
	new /obj/effect/decal/cleanable/insectguts(get_turf(src))
	successful_stomps++
	var/damage = maxHealth * stomp_damage_fractions[stomp_adaptation_stage + 1]
	applying_stomp_damage = TRUE
	// Forced bypasses ordinary brute physiology so stomp remains an independent max-HP fraction.
	adjust_brute_loss(damage, forced = TRUE)
	applying_stomp_damage = FALSE
	Shake(pixelshiftx = 1, pixelshifty = 1, duration = 0.3 SECONDS)
	if(stat != DEAD && istype(ai_controller, /datum/ai_controller/basic_controller/mahoroacha))
		var/datum/ai_controller/basic_controller/mahoroacha/controller = ai_controller
		controller.react_to_stomp()

/// Called only by the wheel action after its availability checks.
/mob/living/basic/cockroach/general_mahoroacha/proc/turn_wheel()
	visible_message(span_boldwarning(span_big("[name]'s wheel turns...")))
	playsound(src, 'sound/effects/heavy_drop1.ogg', 75, FALSE)
	Shake(pixelshiftx = 2, pixelshifty = 1, duration = 1 SECONDS)
	for(var/damage_type in damage_since_turn)
		var/exposure = damage_since_turn[damage_type]
		if(exposure <= 0)
			continue
		var/old_resistance = adaptation[damage_type]
		var/exposure_for_maximum_gain = max(1, maxHealth * damage_for_maximum_gain_fraction)
		var/gain = clamp(exposure / exposure_for_maximum_gain * maximum_adaptation_gain, minimum_adaptation_gain, maximum_adaptation_gain)
		var/new_resistance = min(adaptation_cap, old_resistance + gain)
		adaptation[damage_type] = new_resistance
		// Ratios preserve any independent physiology modifiers rather than overwriting them.
		MODIFY_PHYSIOLOGY(src, damage_type, (1 - new_resistance) / (1 - old_resistance))
	if(stomp_since_turn)
		stomp_adaptation_stage = min(stomp_adaptation_stage + 1, 2)
	var/healing = min(maxHealth - health, hp_damage_since_turn * wheel_heal_fraction)
	// Clear the interval before healing: healing and old wounds must never produce new exposure.
	damage_since_turn.Cut()
	hp_damage_since_turn = 0
	stomp_since_turn = FALSE
	if(healing > 0)
		adjust_brute_loss(-healing)
	show_wheel_healing()

/// Four half-second pulses of the medibeam visual last about three seconds, following our current turf.
/mob/living/basic/cockroach/general_mahoroacha/proc/show_wheel_healing(pulses_left = 4)
	if(QDELETED(src) || stat == DEAD || !isturf(loc))
		return
	new /obj/effect/temp_visual/heal(get_turf(src), COLOR_PALE_GREEN)
	if(pulses_left > 1)
		addtimer(CALLBACK(src, PROC_REF(show_wheel_healing), pulses_left - 1), 0.5 SECONDS)

/mob/living/basic/cockroach/general_mahoroacha/examine(mob/user)
	. = ..()
	. += span_notice("Its wheel has adapted to stomping [stomp_adaptation_stage] time(s).")
	for(var/damage_type in adaptation)
		if(adaptation[damage_type] > 0)
			. += span_notice("[capitalize(damage_type)] resistance: [round(adaptation[damage_type] * 100, 0.1)]%.")

/// Keep the base component's movement, size, chance and careful-step checks; change only the successful stomp.
/datum/component/squashable/mahoroacha/Squish(mob/living/target)
	var/mob/living/basic/cockroach/general_mahoroacha/roach = target
	if(!istype(roach))
		return
	if(roach.stat == DEAD)
		roach.gib(DROP_ALL_REMAINS)
		return
	roach.take_adapting_stomp()

/// Stomps bypass weapon attack signals, so relay a successful stomp to this roach's retaliation logic.
/datum/component/squashable/mahoroacha/on_entered(turf/source_turf, atom/movable/crossing_movable)
	set waitfor = FALSE
	var/mob/living/basic/cockroach/general_mahoroacha/roach = parent
	if(istype(crossing_movable.throwing, /datum/thrownthing/mahoroacha_attraction) && crossing_movable.throwing.get_thrower() == roach)
		return
	var/previous_stomps = roach.successful_stomps
	. = ..()
	if(!QDELETED(roach) && roach.stat != DEAD && roach.successful_stomps > previous_stomps && isliving(crossing_movable))
		SEND_SIGNAL(roach, COMSIG_ATOM_WAS_ATTACKED, crossing_movable, ATTACKER_DAMAGING_ATTACK, get_dir(roach, crossing_movable))

/datum/action/cooldown/mahoroacha_wheel
	name = "Turn the Wheel"
	desc = "Heal 33% of HP damage suffered since the last turn and adapt to damage categories encountered. Resistance caps at 90%."
	button_icon = 'modular_zzplurt/icons/mob/living/basic/vermin/cockroach/general_mahoroacha.dmi'
	button_icon_state = "general_mahoroacha_halo"
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_INCAPACITATED
	cooldown_time = 30 SECONDS

/datum/action/cooldown/mahoroacha_wheel/New(Target)
	. = ..()
	var/static/icon/centered_halo
	if(!centered_halo)
		centered_halo = icon(initial(button_icon))
		// The 10x7 halo occupies x=10..19, y=1..7 in its 32x32 frame (top-left origin).
		// Shift its bounds to x=11..20, y=13..19: centered to the nearest whole pixel.
		centered_halo.Shift(EAST, 1)
		centered_halo.Shift(SOUTH, 12)
	button_icon = centered_halo

/datum/action/cooldown/mahoroacha_wheel/IsAvailable(feedback = FALSE)
	if(!..())
		return FALSE
	var/mob/living/basic/cockroach/general_mahoroacha/roach = owner
	return istype(roach) && (length(roach.damage_since_turn) || roach.stomp_since_turn)

/datum/action/cooldown/mahoroacha_wheel/Activate(atom/target)
	if(!IsAvailable())
		return FALSE
	StartCooldown()
	var/mob/living/basic/cockroach/general_mahoroacha/roach = owner
	roach.turn_wheel()
	return TRUE

/datum/action/cooldown/spell/aoe/repulse/mahoroacha
	name = "Quaking Repulse"
	desc = "Shake the nearby ground and repel nearby creatures and loose objects."
	button_icon_state = "repulse"
	sound = 'sound/effects/magic/clockwork/narsie_attack.ogg'
	spell_requirements = NONE
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_INCAPACITATED
	invocation_type = INVOCATION_NONE
	antimagic_flags = NONE
	aoe_radius = 3
	max_throw = 5
	cooldown_time = 20 SECONDS
	/// Preserve native direct damage separately from throw-collision damage.
	var/same_tile_damage = 5
	var/nearby_damage = 0

/datum/action/cooldown/spell/aoe/repulse/mahoroacha/cast(atom/cast_on)
	// The earthquake event uses this same animation. It does not change turf type, air or integrity.
	for(var/turf/ground in view(aoe_radius, cast_on))
		ground.Shake(pixelshiftx = 0.5, pixelshifty = 0.5, duration = 1 SECONDS)
	return ..()

/datum/action/cooldown/spell/aoe/repulse/mahoroacha/ascended
	desc = "Shake a wider area, repel nearby creatures and loose objects, and deal 15 brute to affected targets."
	aoe_radius = 6
	cooldown_time = 5 SECONDS
	same_tile_damage = 15
	nearby_damage = 15

/// Native Repulse throws, with half-duration paralysis and protection for every roach subtype.
/datum/action/cooldown/spell/aoe/repulse/mahoroacha/cast_on_thing_in_aoe(atom/movable/victim, atom/caster)
	if(istype(victim, /mob/living/basic/cockroach))
		return
	if(ismob(victim))
		var/mob/victim_mob = victim
		if(victim_mob.can_block_magic(antimagic_flags))
			return
	var/dist_from_caster = get_dist(victim, caster)
	if(isliving(victim))
		var/mob/living/living_victim = victim
		if(dist_from_caster == 0)
			living_victim.Paralyze(5 SECONDS)
			living_victim.adjust_brute_loss(same_tile_damage)
			to_chat(victim, span_userdanger("You're slammed into the floor by [caster]!"))
			return
		if(nearby_damage)
			living_victim.adjust_brute_loss(nearby_damage)
	else if(isobj(victim) && nearby_damage)
		var/obj/object_victim = victim
		object_victim.take_damage(nearby_damage, BRUTE, MELEE)
	if(QDELETED(victim) || dist_from_caster == 0)
		return
	if(sparkle_path)
		new sparkle_path(get_turf(victim), get_dir(caster, victim))
	if(isliving(victim))
		var/mob/living/living_victim = victim
		living_victim.Paralyze(2 SECONDS)
		to_chat(victim, span_userdanger("You're thrown back by [caster]!"))
	var/turf/throwtarget = get_edge_target_turf(caster, get_dir(caster, get_step_away(victim, caster)))
	victim.safe_throw_at(
		target = throwtarget,
		range = clamp((max_throw - (clamp(dist_from_caster - 2, 0, dist_from_caster))), 3, max_throw),
		speed = 1,
		thrower = ismob(caster) ? caster : null,
		force = repulse_force,
	)

/// A physical attraction using Void Pull's visual without its collision-bypassing movement or paralysis.
/datum/action/cooldown/spell/aoe/mahoroacha_attraction
	name = "Gravitic Attraction"
	desc = "Pull nearby creatures toward you, dealing brute damage and briefly knocking them down."
	button_icon = 'icons/mob/actions/actions_ecult.dmi'
	button_icon_state = "voidpull"
	sound = 'sound/items/weapons/wave.ogg'
	school = SCHOOL_FORBIDDEN
	spell_requirements = NONE
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_INCAPACITATED
	invocation_type = INVOCATION_NONE
	antimagic_flags = NONE
	aoe_radius = 6
	cooldown_time = 15 SECONDS
	var/pull_damage = 10
	var/pull_range = 6
	var/pull_force = MOVE_FORCE_EXTREMELY_STRONG
	var/knockdown_time = 1.5 SECONDS

/datum/action/cooldown/spell/aoe/mahoroacha_attraction/IsAvailable(feedback = FALSE)
	if(!..())
		return FALSE
	var/mob/living/basic/cockroach/general_mahoroacha/roach = owner
	return istype(roach) && isturf(roach.loc) && !roach.charge_action?.in_progress

/datum/action/cooldown/spell/aoe/mahoroacha_attraction/cast(atom/cast_on)
	new /obj/effect/temp_visual/voidin(get_turf(cast_on))
	return ..()

/// Share eligibility between collection and application, which can happen at different points in the cast.
/datum/action/cooldown/spell/aoe/mahoroacha_attraction/proc/can_affect_victim(mob/living/victim, atom/caster)
	return !QDELETED(victim) && victim != caster && !istype(victim, /mob/living/basic/cockroach) && victim.stat != DEAD && !victim.anchored && isturf(victim.loc)

/datum/action/cooldown/spell/aoe/mahoroacha_attraction/get_things_to_cast_on(atom/center)
	var/list/victims = list()
	for(var/mob/living/victim in view(aoe_radius, center))
		if(!can_affect_victim(victim, owner))
			continue
		victims += victim
	return victims

/datum/action/cooldown/spell/aoe/mahoroacha_attraction/cast_on_thing_in_aoe(mob/living/victim, atom/caster)
	if(!can_affect_victim(victim, caster))
		return
	var/mob/living/basic/cockroach/general_mahoroacha/roach = owner
	victim.apply_damage(roach.get_attack_damage(pull_damage), BRUTE)
	if(QDELETED(victim) || victim.stat == DEAD)
		return
	victim.Knockdown(knockdown_time)
	if(get_dist(victim, caster) <= 1 || victim.move_resist == INFINITY || pull_force < victim.move_resist * MOVE_FORCE_THROW_RATIO)
		return
	var/turf/landing_turf = get_step_towards(get_turf(caster), victim)
	victim.throw_at(
		target = landing_turf,
		range = pull_range,
		speed = 1,
		thrower = roach,
		spin = FALSE,
		force = pull_force,
		gentle = TRUE,
		throw_type_path = /datum/thrownthing/mahoroacha_attraction,
	)

/// Stop beside the caster before collision: density alone would still allow bump-triggered squashing.
/datum/thrownthing/mahoroacha_attraction
	var/finishing = FALSE

/datum/thrownthing/mahoroacha_attraction/New(thrownthing, target, init_dir, maxrange, speed, thrower, diagonals_first, force, gentle, callback, target_zone)
	. = ..()
	// Player momentum must not extend the ability's configured maximum.
	var/mob/living/basic/cockroach/general_mahoroacha/caster = thrower
	if(istype(caster) && !QDELETED(caster.attraction_action))
		src.maxrange = min(src.maxrange, caster.attraction_action.pull_range)
	RegisterSignal(thrownthing, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(stop_before_overlap))
	if(thrower)
		RegisterSignal(thrower, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(stop_before_overlap))

/datum/thrownthing/mahoroacha_attraction/Destroy()
	if(thrownthing)
		UnregisterSignal(thrownthing, COMSIG_MOVABLE_PRE_MOVE)
	var/atom/caster = get_thrower()
	if(caster)
		UnregisterSignal(caster, COMSIG_MOVABLE_PRE_MOVE)
	return ..()

/datum/thrownthing/mahoroacha_attraction/proc/stop_before_overlap(atom/movable/source, atom/new_loc)
	SIGNAL_HANDLER
	if(QDELETED(thrownthing) || (thrownthing.throwing != src && !finishing))
		return
	var/atom/caster = get_thrower()
	if(source == thrownthing)
		if(dist_travelled >= maxrange || get_turf(source) == target_turf || (caster && get_turf(new_loc) == get_turf(caster)))
			return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
	else if(source == caster && get_turf(new_loc) == get_turf(thrownthing))
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/datum/thrownthing/mahoroacha_attraction/finalize(hit = FALSE, target)
	set waitfor = FALSE
	var/atom/movable/victim = thrownthing
	finishing = TRUE
	. = ..()
	// Stop residual zero-G drift as well as the throw itself.
	if(!QDELETED(victim))
		GLOB.move_manager.stop_looping(victim, SSnewtonian_movement)

/// Rust Charge's movement settings, using the ordinary charge parent with no rust-specific hooks.
/datum/action/cooldown/mob_cooldown/charge/mahoroacha
	name = "Divine Charge"
	desc = "Rush toward a chosen position, striking creatures along your path."
	charge_distance = 10
	charge_damage = 25
	cooldown_time = 15 SECONDS
	charge_past = 0
	destroy_objects = FALSE
	var/in_progress = FALSE
	var/list/charged_targets = list()

/datum/action/cooldown/mob_cooldown/charge/mahoroacha/IsAvailable(feedback = FALSE)
	return !in_progress && ..()

/datum/action/cooldown/mob_cooldown/charge/mahoroacha/Activate(atom/target_atom)
	var/mob/living/basic/cockroach/general_mahoroacha/charger = owner
	if(!istype(charger) || !IsAvailable() || QDELETED(target_atom) || !isturf(charger.loc))
		return FALSE
	var/distance = get_dist(charger, target_atom)
	if(distance <= 0 || distance > charge_distance || !can_see(charger, target_atom, charge_distance))
		return FALSE
	in_progress = TRUE
	charged_targets.Cut()
	charge_damage = charger.get_attack_damage(charger.charge_hit_damage)
	// Suspend the normal AI movement loop so it cannot compete with the charge loop.
	ADD_TRAIT(charger, TRAIT_AI_PAUSED, REF(src))
	. = ..()
	if(QDELETED(src))
		return .
	in_progress = FALSE
	charged_targets.Cut()
	if(!QDELETED(charger))
		REMOVE_TRAIT(charger, TRAIT_AI_PAUSED, REF(src))
	return .

/datum/action/cooldown/mob_cooldown/charge/mahoroacha/Destroy()
	if(owner)
		if(in_progress)
			GLOB.move_manager.stop_looping(owner)
			if(owner in charging)
				charge_end(owner)
			if(!QDELETED(owner))
				enable_cooldown_actions()
		REMOVE_TRAIT(owner, TRAIT_AI_PAUSED, REF(src))
	charged_targets.Cut()
	return ..()

/// A roach normally passes through mobs, so Bump alone would miss its charge contacts.
/datum/action/cooldown/mob_cooldown/charge/mahoroacha/on_moved(atom/source)
	set waitfor = FALSE
	. = ..()
	if(!in_progress)
		return .
	var/mob/living/charger = source
	for(var/mob/living/victim in get_turf(charger))
		try_hit_target(charger, victim)
	return .

/datum/action/cooldown/mob_cooldown/charge/mahoroacha/can_hit_target(atom/movable/source, atom/target)
	if(!isliving(target) || target == source || istype(target, /mob/living/basic/cockroach))
		return FALSE
	var/mob/living/victim = target
	return victim.stat != DEAD && !charged_targets[REF(target)]

/datum/action/cooldown/mob_cooldown/charge/mahoroacha/hit_target(atom/movable/source, mob/living/target, damage_dealt)
	charged_targets[REF(target)] = TRUE
	var/mob/living/basic/cockroach/general_mahoroacha/charger = source
	if(istype(charger))
		damage_dealt = charger.get_attack_damage(charger.charge_hit_damage)
	return ..(source, target, damage_dealt)

/// Reuse the game's melee, obstacle avoidance and agile movement. Only tactical decisions are custom.
/datum/ai_controller/basic_controller/mahoroacha
	behavior_tree_json = null
	behavior_nodes = list(/datum/bt_node/composite/parallel/mahoroacha)
	ai_movement = /datum/ai_movement/basic_avoidance
	blackboard = list(BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic, BB_TARGET_MINIMUM_STAT = STABLE)
	var/vision_range = 7
	var/alternative_range = 4
	/// Known attackers can be answered at bolt range without acquiring all distant bystanders.
	var/retaliation_range = 20
	var/retaliation_chance = 55
	var/retaliation_failures = 0
	var/max_failed_retaliation_rolls = 2
	var/switch_chance = 65
	var/attack_pause_min = 1.4 SECONDS
	var/attack_pause_max = 2.2 SECONDS
	var/target_memory_until = 0
	var/next_target_review = 0
	var/chase_expires = 0
	var/stuck_expires = 0
	var/aggro_locked_until = 0
	var/next_ability_review = 0
	var/next_retaliation_roll = 0
	var/retaliate_at = 0
	var/retaliation_expires = 0
	var/datum/weakref/pending_attacker
	var/datum/weakref/retaliation_target
	var/turf/last_position
	var/path_blocked = FALSE

/datum/ai_controller/basic_controller/mahoroacha/TryPossessPawn(atom/new_pawn)
	if(!istype(new_pawn, /mob/living/basic/cockroach/general_mahoroacha))
		return AI_CONTROLLER_INCOMPATIBLE
	return ..()

/datum/ai_controller/basic_controller/mahoroacha/PossessPawn(atom/new_pawn)
	. = ..()
	pawn.AddElement(/datum/element/relay_attackers)
	RegisterSignal(pawn, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_attacked))
	RegisterSignal(pawn, COMSIG_MOB_AI_MOVEMENT_FAILED, PROC_REF(on_path_failed))

/datum/ai_controller/basic_controller/mahoroacha/UnpossessPawn(destroy)
	if(pawn)
		UnregisterSignal(pawn, list(COMSIG_ATOM_WAS_ATTACKED, COMSIG_MOB_AI_MOVEMENT_FAILED))
	pending_attacker = null
	retaliation_target = null
	retaliation_failures = 0
	last_position = null
	return ..()

/// Queue a chance-based, delayed reaction. Rapid-fire attacks cannot continually postpone the same reaction.
/datum/ai_controller/basic_controller/mahoroacha/proc/on_attacked(mob/living/source, atom/attacker, attack_flags, direction)
	SIGNAL_HANDLER
	if(source.client || QDELETED(attacker) || attacker == source || attacker == blackboard[BB_CURRENT_TARGET] || pending_attacker || world.time < next_retaliation_roll)
		return
	if(!(attack_flags & (ATTACKER_DAMAGING_ATTACK | ATTACKER_STAMINA_ATTACK)))
		return
	if(!can_target(attacker, search_range = retaliation_range))
		return
	next_retaliation_roll = world.time + rand(1 SECONDS, 2 SECONDS)
	if(!prob(retaliation_chance))
		retaliation_failures++
		if(retaliation_failures <= max_failed_retaliation_rolls)
			return
	retaliation_failures = 0
	pending_attacker = WEAKREF(attacker)
	retaliate_at = world.time + rand(0.8 SECONDS, 2.5 SECONDS)
	retaliation_expires = world.time + 8 SECONDS

/datum/ai_controller/basic_controller/mahoroacha/proc/on_path_failed(atom/source)
	SIGNAL_HANDLER
	if(path_blocked)
		return
	path_blocked = TRUE
	next_target_review = min(next_target_review, world.time + rand(0.8 SECONDS, 2 SECONDS))

/datum/ai_controller/basic_controller/mahoroacha/proc/can_target(atom/target, allow_unseen = FALSE, search_range = null)
	if(QDELETED(target) || target == pawn)
		return FALSE
	if(isliving(target))
		var/mob/living/living_target = target
		if(IS_UNCONSCIOUS_OR_CRIT(living_target))
			return FALSE
	var/strategy_type = allow_unseen ? /datum/targeting_strategy/basic/mahoroacha_memory : /datum/targeting_strategy/basic
	var/datum/targeting_strategy/strategy = GET_TARGETING_STRATEGY(strategy_type)
	if(isnull(search_range))
		search_range = target == retaliation_target?.resolve() ? retaliation_range : vision_range
	return strategy.is_valid_target(pawn, target, search_range, src)

/// Prefer direct walking access, but never reject every alternative because a click-reach probe failed.
/datum/ai_controller/basic_controller/mahoroacha/proc/choose_target(atom/excluding, search_range, prefer_reachable = TRUE)
	var/list/choices = list()
	var/list/reachable_choices = list()
	for(var/mob/living/candidate in view(search_range, pawn))
		if(candidate == excluding || !can_target(candidate) || HAS_TRAIT(candidate, TRAIT_INCAPACITATED))
			continue
		choices[candidate] = max(1, vision_range + 1 - get_dist(pawn, candidate))
		if(prefer_reachable && candidate.IsReachableBy(pawn, search_range))
			reachable_choices[candidate] = choices[candidate]
	if(length(reachable_choices))
		return pick_weight(reachable_choices)
	return length(choices) ? pick_weight(choices) : null

/datum/ai_controller/basic_controller/mahoroacha/proc/adopt_target(atom/target, retaliating = FALSE)
	if(target == blackboard[BB_CURRENT_TARGET])
		return
	retaliation_target = (retaliating && target) ? WEAKREF(target) : null
	ai_movement.stop_moving_towards(src)
	clear_blackboard_key(BB_CURRENT_TARGET_HIDING_LOCATION)
	clear_blackboard_key(BB_BASIC_MOB_MELEE_COOLDOWN_TIMER)
	if(target)
		set_blackboard_key(BB_CURRENT_TARGET, target)
	else
		clear_blackboard_key(BB_CURRENT_TARGET)
	last_position = get_turf(pawn)
	target_memory_until = world.time + 12 SECONDS
	path_blocked = FALSE
	stuck_expires = world.time + rand(3 SECONDS, 5 SECONDS)
	chase_expires = world.time + rand(8 SECONDS, 14 SECONDS)
	aggro_locked_until = world.time + rand(2 SECONDS, 4 SECONDS)
	next_target_review = world.time + rand(2 SECONDS, 4 SECONDS)

/// Give the victim time to react; native agile movement backs us off while this melee cooldown runs.
/datum/ai_controller/basic_controller/mahoroacha/proc/after_landed_hit(atom/target)
	var/mob/living/roach = pawn
	roach.changeNext_move(rand(attack_pause_min, attack_pause_max))
	if(isliving(target))
		chase_expires = world.time + rand(8 SECONDS, 14 SECONDS)
		stuck_expires = world.time + rand(3 SECONDS, 5 SECONDS)

/// Damage hooks run outside ordinary AI planning, so respect possession, pauses and incapacity here too.
/datum/ai_controller/basic_controller/mahoroacha/proc/can_react()
	var/mob/living/roach = pawn
	return !QDELETED(roach) && !roach.client && !forced_off && able_to_run && ai_status != AI_STATUS_OFF && roach.stat == STABLE && isturf(roach.loc)

/// Bypass random reviews after a significant burst, including the very first spin. Never revive a lethal hit.
/datum/ai_controller/basic_controller/mahoroacha/proc/react_to_damage()
	if(!can_react())
		return FALSE
	var/mob/living/basic/cockroach/general_mahoroacha/roach = pawn
	if(QDELETED(roach.wheel_action) || roach.hp_damage_since_turn < roach.maxHealth * roach.ai_fast_wheel_damage_fraction || !roach.wheel_action.IsAvailable())
		return FALSE
	if(!roach.wheel_action.Trigger())
		return FALSE
	pause_after_ability(roach)
	return TRUE

/// A successful stomp is an immediate defensive opportunity rather than a random ability review.
/datum/ai_controller/basic_controller/mahoroacha/proc/react_to_stomp()
	if(!can_react())
		return FALSE
	var/mob/living/basic/cockroach/general_mahoroacha/roach = pawn
	if(QDELETED(roach.repulse_action) || !roach.repulse_action.IsAvailable() || !roach.repulse_action.Trigger())
		return FALSE
	pause_after_ability(roach)
	return TRUE

/datum/ai_controller/basic_controller/mahoroacha/proc/consider_tactics()
	var/mob/living/basic/cockroach/general_mahoroacha/roach = pawn
	if(QDELETED(roach) || roach.client || forced_off || !able_to_run || !isturf(roach.loc))
		return
	if(react_to_damage())
		return
	var/atom/target = blackboard[BB_CURRENT_TARGET]
	if(can_target(target))
		target_memory_until = world.time + 12 SECONDS
	else if(world.time >= target_memory_until || !can_target(target, allow_unseen = TRUE))
		adopt_target(choose_target(null, vision_range, prefer_reachable = FALSE))
		target = blackboard[BB_CURRENT_TARGET]
	if(pending_attacker && world.time >= retaliate_at && world.time >= aggro_locked_until)
		var/atom/attacker = pending_attacker.resolve()
		pending_attacker = null
		if(world.time <= retaliation_expires && can_target(attacker, search_range = retaliation_range))
			adopt_target(attacker, retaliating = TRUE)
			target = blackboard[BB_CURRENT_TARGET]
	if(!QDELETED(target))
		var/turf/position = get_turf(roach)
		if(position != last_position)
			last_position = position
			stuck_expires = world.time + rand(3 SECONDS, 5 SECONDS)
		if(world.time >= next_target_review && world.time >= aggro_locked_until)
			next_target_review = world.time + rand(2 SECONDS, 4 SECONDS)
			var/incapacitated_target = isliving(target) && HAS_TRAIT(target, TRAIT_INCAPACITATED)
			var/pursuit_expired = world.time >= chase_expires
			if(path_blocked || world.time >= stuck_expires || pursuit_expired || incapacitated_target)
				if(pursuit_expired || prob(incapacitated_target ? 90 : switch_chance))
					var/atom/alternative = choose_target(target, alternative_range)
					if(!alternative)
						alternative = choose_target(target, vision_range)
					if(alternative)
						adopt_target(alternative)
						target = alternative
				path_blocked = FALSE
				stuck_expires = world.time + rand(3 SECONDS, 5 SECONDS)
				if(world.time >= chase_expires)
					chase_expires = world.time + rand(6 SECONDS, 10 SECONDS)
	consider_abilities(roach, target)

/// Readiness alone is insufficient: wait for a randomized review and a useful tactical opportunity.
/datum/ai_controller/basic_controller/mahoroacha/proc/consider_abilities(mob/living/basic/cockroach/general_mahoroacha/roach, atom/target)
	if(!next_ability_review)
		next_ability_review = world.time + rand(1.5 SECONDS, 3 SECONDS)
		return
	if(world.time < next_ability_review)
		return
	next_ability_review = world.time + rand(1.5 SECONDS, 3 SECONDS)
	var/nearby_enemies = 0
	for(var/mob/living/enemy in view(2, roach))
		if(can_target(enemy) && !HAS_TRAIT(enemy, TRAIT_INCAPACITATED))
			nearby_enemies++
	var/target_distance = QDELETED(target) ? INFINITY : get_dist(roach, target)
	var/critical_health = roach.health <= roach.maxHealth * 0.3
	var/exposure_threshold = roach.maxHealth * roach.ai_wheel_damage_fraction
	var/needs_wheel = roach.hp_damage_since_turn >= 2 * exposure_threshold || (roach.hp_damage_since_turn > 0 && roach.health <= roach.maxHealth * 0.6) || roach.stomp_since_turn || roach.get_stamina_loss() >= exposure_threshold
	if(needs_wheel && (target_distance >= 2 || nearby_enemies >= 2 || critical_health) && roach.wheel_action.IsAvailable() && prob(critical_health ? 85 : 55))
		if(roach.wheel_action.Trigger())
			pause_after_ability(roach)
			return
	var/needs_repulse = nearby_enemies >= 2 || (nearby_enemies && (target_distance == 0 || roach.health <= roach.maxHealth * 0.6 || path_blocked))
	if(needs_repulse && roach.repulse_action.IsAvailable() && prob(nearby_enemies >= 2 ? 65 : 40))
		if(roach.repulse_action.Trigger())
			pause_after_ability(roach)
			return
	if(target_distance < 2 || world.time < roach.next_move || is_disabled_target(target) || !can_target(target))
		return
	if(target_distance <= roach.attraction_action.aoe_radius && roach.attraction_action.IsAvailable() && prob(55))
		if(roach.attraction_action.Trigger())
			pause_after_ability(roach)
			return
	if(!QDELETED(roach.charge_action) && target_distance >= 3 && target_distance <= roach.charge_action.charge_distance && roach.charge_action.IsAvailable() && prob(40))
		next_ability_review = world.time + rand(3 SECONDS, 5 SECONDS)
		roach.start_divine_charge(target)
		return
	if(target_distance >= 3 && target_distance <= roach.death_bolt_range && prob(70))
		roach.shoot_death_bolt(target)

/// Knockdown alone is allowed; unconsciousness, critical condition and incapacitation are not.
/datum/ai_controller/basic_controller/mahoroacha/proc/is_disabled_target(mob/living/target)
	return istype(target) && (IS_UNCONSCIOUS_OR_CRIT(target) || HAS_TRAIT(target, TRAIT_INCAPACITATED))

/datum/ai_controller/basic_controller/mahoroacha/proc/pause_after_ability(mob/living/roach)
	next_ability_review = world.time + rand(3 SECONDS, 5 SECONDS)
	if(roach.next_move < world.time + 0.3 SECONDS)
		roach.changeNext_move(0.3 SECONDS)

/// Memory is only used to retain an already-seen target briefly through a closing door, never to acquire one.
/datum/targeting_strategy/basic/mahoroacha_memory
	ignore_sight = TRUE

/// A DM-declared tree avoids adding a .bt.json.
/datum/bt_node/composite/parallel/mahoroacha
	repeat_secondary = TRUE
	children_typepaths = list(
		/datum/bt_node/ai_behavior/mahoroacha_tactics,
		/datum/bt_node/ai_behavior/attack_obstructions/mahoroacha,
		/datum/bt_node/ai_behavior/basic_melee_attack/mahoroacha,
		/datum/bt_node/ai_behavior/agile_melee_movement/mahoroacha,
	)

/datum/bt_node/ai_behavior/mahoroacha_tactics
	time_between_perform = 1 SECONDS

/datum/bt_node/ai_behavior/mahoroacha_tactics/perform(seconds_per_tick, datum/ai_controller/controller)
	var/datum/ai_controller/basic_controller/mahoroacha/roach_controller = controller
	INVOKE_ASYNC(roach_controller, TYPE_PROC_REF(/datum/ai_controller/basic_controller/mahoroacha, consider_tactics))
	return AI_BEHAVIOR_DELAY

/// Use the native obstruction attack on doors/windows and the gorilla element on ordinary walls.
/datum/bt_node/ai_behavior/attack_obstructions/mahoroacha
	target_key = BB_CURRENT_TARGET
	can_attack_turfs = TRUE

/datum/bt_node/ai_behavior/attack_obstructions/mahoroacha/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/roach = controller.pawn
	if(world.time < roach.next_move)
		return AI_BEHAVIOR_FAILED
	return ..()

/// Do not repeatedly hit a victim who is still disabled by our previous attack.
/datum/bt_node/ai_behavior/basic_melee_attack/mahoroacha
	target_key = BB_CURRENT_TARGET
	hiding_location_key = BB_CURRENT_TARGET_HIDING_LOCATION

/datum/bt_node/ai_behavior/basic_melee_attack/mahoroacha/perform(seconds_per_tick, datum/ai_controller/controller)
	var/datum/ai_controller/basic_controller/mahoroacha/roach_controller = controller
	if(roach_controller.is_disabled_target(controller.blackboard[target_key]))
		return AI_BEHAVIOR_FAILED
	return ..()

/datum/bt_node/ai_behavior/agile_melee_movement/mahoroacha
	target_key = BB_CURRENT_TARGET
	standoff_min = 2
	standoff_max = 3
	jitter_chance = 10
	wait_after_attack = 0.3 SECONDS

/datum/bt_node/ai_behavior/agile_melee_movement/mahoroacha/can_swing(mob/pawn)
	var/datum/ai_controller/basic_controller/mahoroacha/roach_controller = owning_controller
	if(roach_controller.is_disabled_target(owning_controller.blackboard[target_key]))
		return FALSE
	return ..()
