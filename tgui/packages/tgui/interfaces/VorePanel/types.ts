import type { BooleanLike } from 'tgui-core/react';

export type Prey = {
  name: string;
  ref: string;
  appearance: string;
  absorbed: BooleanLike;
};

export enum DigestMode {
  Safe = 'Safe',
  Digest = 'Digest',
  Absorb = 'Absorb',
  Unabsorbed = 'Unabsorb',
  // SPLURT MODULAR EDIT START - Add Drain/Heal and Rogue Star digest modes
  Drain = 'Drain',
  Heal = 'Heal',
  Selective = 'Selective',
  Numbing = 'Numbing',
  Steal = 'Steal',
  Shrink = 'Shrink',
  Grow = 'Grow',
  SizeSteal = 'Size Steal',
  Egg = 'Egg',
  // SPLURT MODULAR EDIT END
}

export const REAGENT_MODE_NUTRI = 1 << 0;
export const REAGENT_MODE_DIGEST = 1 << 1;
export const REAGENT_MODE_ABSORB = 1 << 2;
export const REAGENT_MODE_DRAIN = 1 << 3;

export type Belly = {
  index: number;
  name: string;
  desc: string;
  ref: string;
  contents: Prey[];
  digest_mode: DigestMode;
  burn_damage: number;
  brute_damage: number;
  oxy_damage?: number;
  tox_damage?: number;
  nutrition_percent?: number;
  selective_preference?: string;
  shrink_grow_size?: number;
  leave_remains?: BooleanLike;
  egg_type?: string;
  egg_name?: string;
  contaminates?: BooleanLike;
  contamination_color?: string;
  contamination_flavor?: string;
  reagentbellymode?: BooleanLike;
  reagent_mode_flags?: number;
  reagent_chosen?: string;
  reagent_volume?: number;
  reagent_max_volume?: number;
  custom_max_volume?: number;
  custom_reagentcolor?: string;
  custom_reagentalpha?: number;
  gen_time?: number;
  liquid_overlay?: BooleanLike;
  max_liquid_level?: number;
  mush_overlay?: BooleanLike;
  mush_color?: string;
  mush_alpha?: number;
  max_mush?: number;
  min_mush?: number;
  reagent_touches?: BooleanLike;
  belly_fullscreen?: string;
  belly_fullscreen_color?: string;
  belly_fullscreen_color2?: string;
  belly_fullscreen_color3?: string;
  belly_fullscreen_alpha?: number;
  colorization_enabled?: BooleanLike;
  belly_sprite_enabled?: BooleanLike;
  belly_sprite_state?: string;
  belly_sprite_color?: string;
  affects_vore_sprites?: BooleanLike;
  count_absorbed_prey_for_sprite?: BooleanLike;
  absorbed_multiplier?: number;
  count_liquid_for_sprite?: BooleanLike;
  liquid_multiplier?: number;
  count_nutrition_for_sprite?: BooleanLike;
  nutrition_multiplier?: number;
  count_items_for_sprite?: BooleanLike;
  item_multiplier?: number;
  health_impacts_size?: BooleanLike;
  size_factor_for_sprite?: number;
  belly_healthbar_overlay_theme?: string;
  belly_healthbar_overlay_color?: string;
  allow_external_feeding?: BooleanLike;
  escapechance_absorbed?: number;
  transferlocation_absorb?: string | null;
  belly_overall_mult?: number;
  vore_unconcious_eject_chance?: number;
  emote_active?: BooleanLike;
  emote_time?: number;
  autotransfer_enabled?: BooleanLike;
  autotransfer_target?: string | null;
  autotransfer_target_name?: string | null;
  autotransfer_target_secondary_name?: string | null;
  autotransfer_chance_secondary?: number;
  autotransfer_delay?: number;
  autotransfer_chance?: number;
  rs_fullscreen_states?: string[];
  rs_healthbar_themes?: string[];
  rs_contamination_colors?: string[];
  rs_contamination_flavors?: string[];
  rs_egg_types?: string[];
  rs_reagent_choices?: string[];
  rs_selective_choices?: string[];
  rs_belly_sprite_states?: string[];
  can_taste: BooleanLike;
  insert_verb: string;
  release_verb: string;
  muffles_radio: BooleanLike;
  escape_chance: number;
  escape_time: number;
  overlay_path: string | null;
  overlay_color: string;
  fancy_sounds: BooleanLike;
  insert_sound: string;
  release_sound: string;
  is_wet: BooleanLike;
  wet_loop: BooleanLike;
  messages: { [key: string]: string[] };
};

export type PreyBellyView = Omit<Belly, 'index' | 'ref'> & {
  owner_name: string;
};

export type FullscreenOverlay = {
  path: string;
  name: string;
  icon: string;
  icon_state: string;
  recolorable: BooleanLike;
};

export type Data = {
  max_bellies: number;
  max_prey: number;
  max_verb_length: number;
  max_vore_message_length: number;
  min_vore_message_length: number;
  max_burn_damage: number;
  max_brute_damage: number;
  max_escape_time: number;
  min_escape_time: number;
  selected_belly: number;
  bellies: Belly[];
  preferences: { [key: string]: any };
  current_slot: string;
  inside: PreyBellyView | null;
  character_slots: string[] | null;
  vore_slots: { [key: string]: number } | null;
  lookup_table: { [key: string]: number } | null;
  available_overlays: FullscreenOverlay[];
  not_our_owner: BooleanLike;
};

export const digestModeToPreyMode = {
  [DigestMode.Safe]: { text: 'being held.', color: 'good' },
  [DigestMode.Digest]: { text: 'being digested.', color: 'bad' },
  [DigestMode.Absorb]: { text: 'being absorbed.', color: 'purple' },
  [DigestMode.Unabsorbed]: { text: 'being reformed.', color: 'good' },
  // SPLURT MODULAR EDIT START - Add Drain/Heal and Rogue Star digest mode text
  [DigestMode.Drain]: {
    text: 'having their nutrition drained.',
    color: 'warning',
  },
  [DigestMode.Heal]: { text: 'being healed.', color: 'good' },
  [DigestMode.Selective]: { text: 'being selectively processed.', color: 'bad' },
  [DigestMode.Numbing]: { text: 'being numbed.', color: 'purple' },
  [DigestMode.Steal]: { text: 'having their energy stolen.', color: 'warning' },
  [DigestMode.Shrink]: { text: 'being shrunk.', color: 'warning' },
  [DigestMode.Grow]: { text: 'being grown.', color: 'good' },
  [DigestMode.SizeSteal]: { text: 'having their size drained.', color: 'warning' },
  [DigestMode.Egg]: { text: 'being encased in an egg.', color: 'good' },
  // SPLURT MODULAR EDIT END
};

export const bellyKeyToText = {
  digest_messages_pred: 'Digest Messages (Owner)',
  digest_messages_prey: 'Digest Messages (Prey)',
  absorb_messages_owner: 'Absorb Messages (Owner)',
  absorb_messages_prey: 'Absorb Messages (Prey)',
  unabsorb_messages_owner: 'Unabsorb Messages (Owner)',
  unabsorb_messages_prey: 'Unabsorb Messages (Prey)',
  // SPLURT MODULAR EDIT START - Add Drain/Heal message labels
  drain_messages_owner: 'Drain Messages (Owner)',
  drain_messages_prey: 'Drain Messages (Prey)',
  heal_messages_owner: 'Heal Messages (Owner)',
  heal_messages_prey: 'Heal Messages (Prey)',
  // SPLURT MODULAR EDIT END
  struggle_messages_outside: 'Struggle Messages (Outside)',
  struggle_messages_inside: 'Struggle Messages (Inside)',
  absorbed_struggle_messages_outside: 'Absorbed Struggle Messages (Outside)',
  absorbed_struggle_messages_inside: 'Absorbed Struggle Messages (Inside)',
  escape_attempt_messages_owner: 'Escape Attempt Messages (Owner)',
  escape_attempt_messages_prey: 'Escape Attempt Messages (Prey)',
  escape_messages_owner: 'Escape Messages (Owner)',
  escape_messages_prey: 'Escape Messages (Prey)',
  escape_messages_outside: 'Escape Messages (Outside)',
  escape_fail_messages_owner: 'Escape Fail Messages (Owner)',
  escape_fail_messages_prey: 'Escape Fail Messages (Prey)',
};
