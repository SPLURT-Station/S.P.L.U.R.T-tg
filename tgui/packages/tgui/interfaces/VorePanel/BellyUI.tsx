import type React from 'react';
import { useEffect, useState } from 'react';
import { useBackend, useSharedState } from 'tgui/backend';
import {
  Box,
  Button,
  Collapsible,
  ColorBox,
  Dropdown,
  FitText,
  Flex,
  Icon,
  Input,
  LabeledList,
  NumberInput,
  Section,
  Stack,
  TextArea,
} from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';

import { AppearanceDisplay, BellyFullscreenIcon } from './AppearanceDisplay';
import * as types from './types';

export const BelliesList = (props) => {
  const { act, data } = useBackend<types.Data>();

  const [selectedBelly, setSelectedBelly] = useState<number>(1);

  const { bellies } = data;

  return (
    <Box height="90%">
      <Stack fill>
        <Stack.Item>
          <Section fill scrollable width={15} p={0} m={0}>
            <Stack vertical ml={1} fill>
              {bellies.map((belly) => (
                <>
                  <Stack.Item key={belly.index}>
                    <Stack>
                      <Stack.Item>
                        <Button.Checkbox
                          checked={belly.index === data.selected_belly}
                          selected={0}
                          onClick={() =>
                            act('select_belly', { ref: belly.ref })
                          }
                          ml={-2}
                          mr={-2}
                        />
                      </Stack.Item>
                      <Stack.Item grow>
                        <Button
                          color={
                            selectedBelly === belly.index
                              ? 'good'
                              : belly.digest_mode === types.DigestMode.Digest
                                ? 'bad'
                                : 'transparent'
                          }
                          selected={selectedBelly === belly.index}
                          onClick={() => setSelectedBelly(belly.index)}
                          textAlign="center"
                          fluid
                        >
                          <FitText maxFontSize={12} maxWidth={100}>
                            {belly.name}
                          </FitText>
                        </Button>
                      </Stack.Item>
                    </Stack>
                  </Stack.Item>
                  <Stack.Divider ml={-2} pt={0.4} mt={0} mb={-1} />
                </>
              ))}
              <Stack.Item>
                <Button
                  color="good"
                  icon="plus"
                  onClick={() => act('create_belly')}
                  fluid
                  disabled={data.bellies.length >= data.max_bellies}
                  textAlign="center"
                  ml={-2}
                >
                  Add Belly{' '}
                  {data.bellies.length >= data.max_bellies &&
                    `(Max: ${data.max_bellies})`}
                </Button>
              </Stack.Item>
            </Stack>
          </Section>
        </Stack.Item>
        <Stack.Divider ml={0} mr={0} />
        <Stack.Item grow>
          <BellyUI
            key={selectedBelly}
            selectedBelly={selectedBelly}
            setSelectedBelly={setSelectedBelly}
          />
        </Stack.Item>
      </Stack>
    </Box>
  );
};

export const BellyUI = (props: {
  selectedBelly: number | null;
  setSelectedBelly: React.Dispatch<React.SetStateAction<number>>;
}) => {
  const { act, data } = useBackend<types.Data>();
  const { selectedBelly, setSelectedBelly } = props;

  const belly = data.bellies.find((v) => v.index === selectedBelly);

  if (!belly) {
    return (
      <Section mt={0} fill>
        No Belly Selected
      </Section>
    );
  }

  // Little niceity, this makes it so that it whatever tab the user was last
  // looking at opens automatically when they switch back to this belly
  const [selectedTab, setSelectedTab] = useSharedState(
    `bellyTab-${belly.name}`,
    0,
  );
  const [editing, setEditing] = useState(false);

  return (
    <Section
      mt={0}
      fill
      scrollable
      title={
        editing ? (
          <Input
            value={belly.name}
            onChange={(value) =>
              act('edit_belly', { ref: belly.ref, var: 'name', value })
            }
          />
        ) : (
          belly.name
        )
      }
      buttons={
        <>
          <Button
            color="transparent"
            selected={selectedTab === 0}
            onClick={() => {
              setSelectedTab(0);
              setEditing(false);
            }}
          >
            Contents
          </Button>
          <Button
            color="transparent"
            selected={selectedTab === 1}
            onClick={() => {
              setSelectedTab(1);
              setEditing(false);
            }}
          >
            Messages
          </Button>
          <Button
            color="transparent"
            selected={selectedTab === 2}
            onClick={() => {
              setSelectedTab(2);
              setEditing(false);
            }}
          >
            Settings
          </Button>
          <Button
            color="transparent"
            selected={selectedTab === 3}
            onClick={() => {
              setSelectedTab(3);
              setEditing(false);
            }}
          >
            Visuals
          </Button>
        </>
      }
    >
      {selectedTab === 0 && <BellyContents contents={belly.contents} />}
      {selectedTab === 1 && (
        <BellyMessages belly_ref={belly.ref} messages={belly.messages} />
      )}
      {selectedTab === 2 && (
        <LabeledList>
          <LabeledList.Item label="Options" verticalAlign="top">
            <Stack align="center" justify="flex-end">
              <Stack.Item>
                <Button
                  disabled={belly.index === data.bellies.length}
                  onClick={() => {
                    act('move_belly', { dir: 'down', ref: belly.ref });
                    setSelectedBelly(belly.index + 1); // this will keep our belly selected
                  }}
                  tooltip="Move belly down in the list"
                >
                  <Icon name="arrow-down" />
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button
                  disabled={belly.index === 1}
                  onClick={() => {
                    act('move_belly', { dir: 'up', ref: belly.ref });
                    setSelectedBelly(belly.index - 1); // this will keep our belly selected
                  }}
                  tooltip="Move belly up in the list"
                >
                  <Icon name="arrow-up" />
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="upload"
                  tooltip="Import single belly JSON (native or VRDB)"
                  onClick={() =>
                    act('edit_belly', { ref: belly.ref, var: 'import_belly' })
                  }
                >
                  Import
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="download"
                  tooltip="Export this belly as JSON"
                  onClick={() =>
                    act('edit_belly', { ref: belly.ref, var: 'export_belly' })
                  }
                >
                  Export
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button
                  icon="pencil"
                  selected={editing}
                  onClick={() => setEditing(!editing)}
                >
                  Edit
                </Button>
              </Stack.Item>
              <Stack.Item>
                <Button.Confirm
                  color="bad"
                  icon="trash"
                  onClick={() => {
                    act('delete_belly', { ref: belly.ref });
                    setSelectedBelly(1);
                  }}
                >
                  Delete
                </Button.Confirm>
              </Stack.Item>
            </Stack>
          </LabeledList.Item>
          <LabeledList.Item
            label="Description"
            tooltip="The following text replacements are available: %pred - Your name | %prey - Prey's name | %belly - Belly name | %count - Prey count"
            verticalAlign="top"
          >
            {editing ? (
              <TextArea
                value={belly.desc}
                height={10}
                className={'VorePanel__AdvancedTextArea'}
                onChange={(value) =>
                  act('edit_belly', { ref: belly.ref, var: 'desc', value })
                }
              />
            ) : (
              <Box
                height={10}
                p={1}
                style={{
                  border: '1px solid #6992c2',
                  borderRadius: '0.16em',
                  overflow: 'auto',
                  overflowX: 'hidden',
                  overflowY: 'scroll',
                }}
                preserveWhitespace
              >
                {belly.desc}
              </Box>
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Belly Mode" verticalAlign="top">
            {editing ? (
              <Dropdown
                color={
                  belly.digest_mode === types.DigestMode.Digest
                    ? 'bad'
                    : 'default'
                }
                options={Object.values(types.DigestMode)}
                selected={belly.digest_mode}
                onSelected={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'digest_mode',
                    value,
                  })
                }
              />
            ) : (
              <Box
                inline
                color={
                  belly.digest_mode === types.DigestMode.Digest
                    ? 'bad'
                    : 'default'
                }
              >
                {belly.digest_mode}
              </Box>
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Burn Damage">
            {editing ? (
              <NumberInput
                value={belly.burn_damage}
                minValue={0}
                maxValue={data.max_burn_damage}
                step={0.1}
                format={(val) => toFixed(val, 2)}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'burn_damage',
                    value,
                  })
                }
              />
            ) : (
              toFixed(belly.burn_damage, 2)
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Brute Damage">
            {editing ? (
              <NumberInput
                value={belly.brute_damage}
                minValue={0}
                maxValue={data.max_brute_damage}
                step={0.1}
                format={(val) => toFixed(val, 2)}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'brute_damage',
                    value,
                  })
                }
              />
            ) : (
              toFixed(belly.brute_damage, 2)
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Oxy Damage">
            {editing ? (
              <NumberInput
                value={belly.oxy_damage ?? 0}
                minValue={0}
                maxValue={data.max_brute_damage}
                step={0.1}
                format={(val) => toFixed(val, 2)}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'oxy_damage',
                    value,
                  })
                }
              />
            ) : (
              toFixed(belly.oxy_damage ?? 0, 2)
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Tox Damage">
            {editing ? (
              <NumberInput
                value={belly.tox_damage ?? 0}
                minValue={0}
                maxValue={data.max_brute_damage}
                step={0.1}
                format={(val) => toFixed(val, 2)}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'tox_damage',
                    value,
                  })
                }
              />
            ) : (
              toFixed(belly.tox_damage ?? 0, 2)
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Nutrition Gain %">
            {editing ? (
              <NumberInput
                value={belly.nutrition_percent ?? 100}
                minValue={0}
                maxValue={100}
                step={5}
                format={(val) => `${val}%`}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'nutrition_percent',
                    value,
                  })
                }
              />
            ) : (
              `${belly.nutrition_percent ?? 100}%`
            )}
          </LabeledList.Item>
          {belly.digest_mode === types.DigestMode.Selective && (
            <LabeledList.Item label="Selective Default">
              {editing ? (
                <Dropdown
                  options={
                    belly.rs_selective_choices ?? [
                      'Default',
                      'Digest',
                      'Absorb',
                      'Drain',
                    ]
                  }
                  selected={belly.selective_preference ?? 'Digest'}
                  onSelected={(value) =>
                    act('edit_belly', {
                      ref: belly.ref,
                      var: 'selective_preference',
                      value,
                    })
                  }
                />
              ) : (
                (belly.selective_preference ?? 'Digest')
              )}
            </LabeledList.Item>
          )}
          {(belly.digest_mode === types.DigestMode.Shrink ||
            belly.digest_mode === types.DigestMode.Grow ||
            belly.digest_mode === types.DigestMode.SizeSteal) && (
            <LabeledList.Item label="Target Size">
              {editing ? (
                <NumberInput
                  value={belly.shrink_grow_size ?? 1}
                  minValue={0.25}
                  maxValue={2}
                  step={0.05}
                  format={(val) => `${toFixed(val, 2)}x`}
                  onChange={(value) =>
                    act('edit_belly', {
                      ref: belly.ref,
                      var: 'shrink_grow_size',
                      value,
                    })
                  }
                />
              ) : (
                `${toFixed(belly.shrink_grow_size ?? 1, 2)}x`
              )}
            </LabeledList.Item>
          )}
          {belly.digest_mode === types.DigestMode.Egg && (
            <>
              <LabeledList.Item label="Egg Type">
                {editing ? (
                  <Dropdown
                    options={belly.rs_egg_types ?? ['Egg']}
                    selected={belly.egg_type ?? 'Egg'}
                    onSelected={(value) =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'egg_type',
                        value,
                      })
                    }
                  />
                ) : (
                  (belly.egg_type ?? 'Egg')
                )}
              </LabeledList.Item>
              <LabeledList.Item label="Egg Name">
                {editing ? (
                  <Input
                    value={belly.egg_name ?? ''}
                    placeholder="Default (<prey>'s egg)"
                    onChange={(value) =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'egg_name',
                        value,
                      })
                    }
                  />
                ) : (
                  belly.egg_name || 'Default'
                )}
              </LabeledList.Item>
            </>
          )}
          <LabeledList.Item label="Leave Remains">
            {editing ? (
              <Button
                icon={belly.leave_remains ? 'toggle-on' : 'toggle-off'}
                selected={belly.leave_remains}
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'leave_remains' })
                }
              >
                {belly.leave_remains ? 'Yes' : 'No'}
              </Button>
            ) : belly.leave_remains ? (
              'Yes'
            ) : (
              'No'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Contaminates">
            {editing ? (
              <Button
                icon={belly.contaminates ? 'toggle-on' : 'toggle-off'}
                selected={belly.contaminates}
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'contaminates' })
                }
              >
                {belly.contaminates ? 'Yes' : 'No'}
              </Button>
            ) : belly.contaminates ? (
              'Yes'
            ) : (
              'No'
            )}
          </LabeledList.Item>
          {Boolean(belly.contaminates) && (
            <>
              <LabeledList.Item label="Contamination Color">
                {editing ? (
                  <Dropdown
                    options={belly.rs_contamination_colors ?? ['green']}
                    selected={belly.contamination_color ?? 'green'}
                    onSelected={(value) =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'contamination_color',
                        value,
                      })
                    }
                  />
                ) : (
                  (belly.contamination_color ?? 'green')
                )}
              </LabeledList.Item>
              <LabeledList.Item label="Contamination Flavor">
                {editing ? (
                  <Dropdown
                    options={belly.rs_contamination_flavors ?? ['Generic']}
                    selected={belly.contamination_flavor ?? 'Generic'}
                    onSelected={(value) =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'contamination_flavor',
                        value,
                      })
                    }
                  />
                ) : (
                  (belly.contamination_flavor ?? 'Generic')
                )}
              </LabeledList.Item>
            </>
          )}
          <LabeledList.Item label="Idle Emotes">
            {editing ? (
              <Button
                icon={belly.emote_active ? 'toggle-on' : 'toggle-off'}
                selected={belly.emote_active}
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'emote_active' })
                }
              >
                {belly.emote_active ? 'On' : 'Off'}
              </Button>
            ) : belly.emote_active ? (
              `On (${belly.emote_time ?? 60}s)`
            ) : (
              'Off'
            )}
          </LabeledList.Item>
          {Boolean(belly.emote_active) && editing && (
            <LabeledList.Item label="Emote Interval">
              <Button
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'emote_time' })
                }
              >
                {`${belly.emote_time ?? 60} seconds`}
              </Button>
            </LabeledList.Item>
          )}
          <LabeledList.Item label="Auto-Transfer">
            {editing ? (
              <Stack align="center" wrap>
                <Stack.Item>
                  <Button
                    icon={belly.autotransfer_enabled ? 'toggle-on' : 'toggle-off'}
                    selected={belly.autotransfer_enabled}
                    onClick={() =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'autotransfer_enabled',
                      })
                    }
                  >
                    {belly.autotransfer_enabled ? 'On' : 'Off'}
                  </Button>
                </Stack.Item>
                {Boolean(belly.autotransfer_enabled) && (
                  <>
                    <Stack.Item>
                      <Button
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'autotransfer_target',
                          })
                        }
                      >
                        {belly.autotransfer_target_name || 'Set Target'}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'autotransfer_delay',
                          })
                        }
                      >
                        {`${belly.autotransfer_delay ?? 60}s`}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'autotransfer_chance',
                          })
                        }
                      >
                        {`${belly.autotransfer_chance ?? 100}%`}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        tooltip="Secondary auto-transfer target (Rogue Star)"
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'autotransfer_target_secondary',
                          })
                        }
                      >
                        {`2nd: ${belly.autotransfer_target_secondary_name || 'None'}`}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        tooltip="Secondary auto-transfer chance %"
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'autotransfer_chance_secondary',
                          })
                        }
                      >
                        {`2nd %: ${belly.autotransfer_chance_secondary ?? 0}%`}
                      </Button>
                    </Stack.Item>
                  </>
                )}
              </Stack>
            ) : belly.autotransfer_enabled ? (
              `${belly.autotransfer_target_name || 'No target'} (${belly.autotransfer_delay ?? 60}s, ${belly.autotransfer_chance ?? 100}%)`
            ) : (
              'Off'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="RS Belly Options">
            <Collapsible title="External Feeding, Absorbed Escape & Multipliers">
              <LabeledList>
                <LabeledList.Item label="Allow External Feeding">
                  {editing ? (
                    <Button
                      icon={
                        belly.allow_external_feeding
                          ? 'toggle-on'
                          : 'toggle-off'
                      }
                      selected={belly.allow_external_feeding}
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'allow_external_feeding',
                        })
                      }
                    >
                      {belly.allow_external_feeding ? 'Yes' : 'No'}
                    </Button>
                  ) : belly.allow_external_feeding ? (
                    'Yes'
                  ) : (
                    'No'
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Overall Damage Mult">
                  {editing ? (
                    <NumberInput
                      value={belly.belly_overall_mult ?? 1}
                      minValue={0.1}
                      maxValue={5}
                      step={0.1}
                      format={(v) => `${toFixed(v, 2)}x`}
                      onChange={(value) =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'belly_overall_mult',
                          value,
                        })
                      }
                    />
                  ) : (
                    `${toFixed(belly.belly_overall_mult ?? 1, 2)}x`
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Absorbed Escape %">
                  {editing ? (
                    <NumberInput
                      value={belly.escapechance_absorbed ?? 0}
                      minValue={0}
                      maxValue={100}
                      step={5}
                      format={(v) => `${v}%`}
                      onChange={(value) =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'escapechance_absorbed',
                          value,
                        })
                      }
                    />
                  ) : (
                    `${belly.escapechance_absorbed ?? 0}%`
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Absorb Transfer Target">
                  {editing ? (
                    <Button
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'transferlocation_absorb',
                        })
                      }
                    >
                      {belly.transferlocation_absorb || 'None'}
                    </Button>
                  ) : (
                    belly.transferlocation_absorb || 'None'
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Unconscious Eject %">
                  {editing ? (
                    <NumberInput
                      value={belly.vore_unconcious_eject_chance ?? 0}
                      minValue={0}
                      maxValue={100}
                      step={5}
                      format={(v) => `${v}%`}
                      onChange={(value) =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'vore_unconcious_eject_chance',
                          value,
                        })
                      }
                    />
                  ) : (
                    `${belly.vore_unconcious_eject_chance ?? 0}%`
                  )}
                </LabeledList.Item>
              </LabeledList>
            </Collapsible>
          </LabeledList.Item>
          <LabeledList.Item label="Sprite Fullness Weights">
            <Collapsible title="Configure Rogue Star Fullness Weights">
              <LabeledList>
                <LabeledList.Item label="Affects Belly Sprite">
                  <Button
                    disabled={!editing}
                    selected={belly.affects_vore_sprites}
                    onClick={() =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'affects_vore_sprites',
                      })
                    }
                  >
                    {belly.affects_vore_sprites ? 'Yes' : 'No'}
                  </Button>
                </LabeledList.Item>
                <LabeledList.Item label="Health Impacts Size">
                  <Button
                    disabled={!editing}
                    selected={belly.health_impacts_size}
                    onClick={() =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'health_impacts_size',
                      })
                    }
                  >
                    {belly.health_impacts_size ? 'Yes' : 'No'}
                  </Button>
                </LabeledList.Item>
                <LabeledList.Item label="Size Factor">
                  <NumberInput
                    value={belly.size_factor_for_sprite ?? 1}
                    minValue={0.1}
                    maxValue={5}
                    step={0.1}
                    format={(v) => `${toFixed(v, 2)}x`}
                    onChange={(value) =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'size_factor_for_sprite',
                        value,
                      })
                    }
                  />
                </LabeledList.Item>
                <LabeledList.Item label="Count Absorbed">
                  <Stack align="center">
                    <Stack.Item>
                      <Button
                        disabled={!editing}
                        selected={belly.count_absorbed_prey_for_sprite}
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'count_absorbed_prey_for_sprite',
                          })
                        }
                      >
                        {belly.count_absorbed_prey_for_sprite ? 'Yes' : 'No'}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <NumberInput
                        value={belly.absorbed_multiplier ?? 1}
                        minValue={0}
                        maxValue={5}
                        step={0.1}
                        format={(v) => `${toFixed(v, 1)}x`}
                        onChange={(value) =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'absorbed_multiplier',
                            value,
                          })
                        }
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Count Liquids">
                  <Stack align="center">
                    <Stack.Item>
                      <Button
                        disabled={!editing}
                        selected={belly.count_liquid_for_sprite}
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'count_liquid_for_sprite',
                          })
                        }
                      >
                        {belly.count_liquid_for_sprite ? 'Yes' : 'No'}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <NumberInput
                        value={belly.liquid_multiplier ?? 1}
                        minValue={0}
                        maxValue={5}
                        step={0.1}
                        format={(v) => `${toFixed(v, 1)}x`}
                        onChange={(value) =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'liquid_multiplier',
                            value,
                          })
                        }
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Count Nutrition">
                  <Stack align="center">
                    <Stack.Item>
                      <Button
                        disabled={!editing}
                        selected={belly.count_nutrition_for_sprite}
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'count_nutrition_for_sprite',
                          })
                        }
                      >
                        {belly.count_nutrition_for_sprite ? 'Yes' : 'No'}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <NumberInput
                        value={belly.nutrition_multiplier ?? 1}
                        minValue={0}
                        maxValue={5}
                        step={0.1}
                        format={(v) => `${toFixed(v, 1)}x`}
                        onChange={(value) =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'nutrition_multiplier',
                            value,
                          })
                        }
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Count Items">
                  <Stack align="center">
                    <Stack.Item>
                      <Button
                        disabled={!editing}
                        selected={belly.count_items_for_sprite}
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'count_items_for_sprite',
                          })
                        }
                      >
                        {belly.count_items_for_sprite ? 'Yes' : 'No'}
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <NumberInput
                        value={belly.item_multiplier ?? 1}
                        minValue={0}
                        maxValue={5}
                        step={0.1}
                        format={(v) => `${toFixed(v, 1)}x`}
                        onChange={(value) =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'item_multiplier',
                            value,
                          })
                        }
                      />
                    </Stack.Item>
                  </Stack>
                </LabeledList.Item>
              </LabeledList>
            </Collapsible>
          </LabeledList.Item>
          <LabeledList.Item label="On-Mob Belly Sprite">
            {editing ? (
              <Stack align="center">
                <Stack.Item>
                  <Button
                    icon={
                      belly.belly_sprite_enabled ? 'toggle-on' : 'toggle-off'
                    }
                    selected={belly.belly_sprite_enabled}
                    onClick={() =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'belly_sprite_enabled',
                      })
                    }
                  >
                    {belly.belly_sprite_enabled ? 'On' : 'Off'}
                  </Button>
                </Stack.Item>
                {Boolean(belly.belly_sprite_enabled) && (
                  <>
                    <Stack.Item>
                      <Dropdown
                        options={belly.rs_belly_sprite_states ?? []}
                        selected={belly.belly_sprite_state ?? 'Human (Belly)'}
                        onSelected={(value) =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'belly_sprite_state',
                            value,
                          })
                        }
                      />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        color="transparent"
                        onClick={() =>
                          act('edit_belly', {
                            ref: belly.ref,
                            var: 'belly_sprite_color',
                          })
                        }
                      >
                        <ColorBox
                          color={belly.belly_sprite_color ?? '#ffffff'}
                        />
                      </Button>
                    </Stack.Item>
                  </>
                )}
              </Stack>
            ) : belly.belly_sprite_enabled ? (
              belly.belly_sprite_state || 'On'
            ) : (
              'Off'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Liquids / Reagents">
            <Collapsible
              title={`${belly.reagent_chosen ?? 'Water'} (${belly.reagent_volume ?? 0} / ${belly.reagent_max_volume ?? 100}u)`}
            >
              <LabeledList>
                <LabeledList.Item label="Enable Reagent Belly">
                  {editing ? (
                    <Button
                      icon={belly.reagentbellymode ? 'toggle-on' : 'toggle-off'}
                      selected={belly.reagentbellymode}
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'reagentbellymode',
                        })
                      }
                    >
                      {belly.reagentbellymode ? 'On' : 'Off'}
                    </Button>
                  ) : belly.reagentbellymode ? (
                    'On'
                  ) : (
                    'Off'
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Generation Flags">
                  <Stack wrap>
                    {[
                      { label: 'Produce', flag: types.REAGENT_MODE_NUTRI },
                      { label: 'Digest', flag: types.REAGENT_MODE_DIGEST },
                      { label: 'Absorb', flag: types.REAGENT_MODE_ABSORB },
                      { label: 'Drain', flag: types.REAGENT_MODE_DRAIN },
                    ].map(({ label, flag }) => (
                      <Stack.Item key={label}>
                        <Button
                          selected={Boolean(
                            (belly.reagent_mode_flags ?? 0) & flag,
                          )}
                          disabled={!editing}
                          onClick={() =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'toggle_reagent_flag',
                              value: flag,
                            })
                          }
                        >
                          {label}
                        </Button>
                      </Stack.Item>
                    ))}
                  </Stack>
                </LabeledList.Item>
                <LabeledList.Item label="Reagent">
                  {editing ? (
                    <Dropdown
                      options={belly.rs_reagent_choices ?? ['Water']}
                      selected={belly.reagent_chosen ?? 'Water'}
                      onSelected={(value) =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'reagent_chosen',
                          value,
                        })
                      }
                    />
                  ) : (
                    (belly.reagent_chosen ?? 'Water')
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Max Volume">
                  {editing ? (
                    <NumberInput
                      value={belly.custom_max_volume ?? 100}
                      minValue={10}
                      maxValue={500}
                      step={10}
                      format={(v) => `${v}u`}
                      onChange={(value) =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'custom_max_volume',
                          value,
                        })
                      }
                    />
                  ) : (
                    `${belly.custom_max_volume ?? 100}u`
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Gen Interval">
                  {editing ? (
                    <NumberInput
                      value={belly.gen_time ?? 3}
                      minValue={1}
                      maxValue={60}
                      step={1}
                      format={(v) => `${v}s`}
                      onChange={(value) =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'gen_time',
                          value,
                        })
                      }
                    />
                  ) : (
                    `${belly.gen_time ?? 3}s`
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Extract">
                  <Button
                    icon="flask"
                    disabled={!belly.reagent_volume}
                    onClick={() =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'extract_reagents',
                      })
                    }
                  >
                    To Held Container
                  </Button>
                </LabeledList.Item>
                <LabeledList.Item label="Touches Contents">
                  {editing ? (
                    <Button
                      icon={belly.reagent_touches ? 'toggle-on' : 'toggle-off'}
                      selected={belly.reagent_touches}
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'reagent_touches',
                        })
                      }
                    >
                      {belly.reagent_touches ? 'Yes' : 'No'}
                    </Button>
                  ) : belly.reagent_touches ? (
                    'Yes'
                  ) : (
                    'No'
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Liquid Overlay">
                  {editing ? (
                    <Stack align="center">
                      <Stack.Item>
                        <Button
                          icon={
                            belly.liquid_overlay ? 'toggle-on' : 'toggle-off'
                          }
                          selected={belly.liquid_overlay}
                          onClick={() =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'liquid_overlay',
                            })
                          }
                        >
                          {belly.liquid_overlay ? 'On' : 'Off'}
                        </Button>
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          color="transparent"
                          onClick={() =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'custom_reagentcolor',
                            })
                          }
                          tooltip="Custom liquid color (Cancel to reset)"
                        >
                          <ColorBox
                            color={belly.custom_reagentcolor || '#0064c8'}
                          />
                        </Button>
                      </Stack.Item>
                      <Stack.Item>
                        <NumberInput
                          value={belly.max_liquid_level ?? 100}
                          minValue={10}
                          maxValue={100}
                          step={5}
                          format={(v) => `${v}%`}
                          onChange={(value) =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'max_liquid_level',
                              value,
                            })
                          }
                        />
                      </Stack.Item>
                    </Stack>
                  ) : belly.liquid_overlay ? (
                    `On (${belly.max_liquid_level ?? 100}%)`
                  ) : (
                    'Off'
                  )}
                </LabeledList.Item>
                <LabeledList.Item label="Mush Overlay">
                  {editing ? (
                    <Stack align="center">
                      <Stack.Item>
                        <Button
                          icon={belly.mush_overlay ? 'toggle-on' : 'toggle-off'}
                          selected={belly.mush_overlay}
                          onClick={() =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'mush_overlay',
                            })
                          }
                        >
                          {belly.mush_overlay ? 'On' : 'Off'}
                        </Button>
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          color="transparent"
                          onClick={() =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'mush_color',
                            })
                          }
                        >
                          <ColorBox color={belly.mush_color ?? '#664330'} />
                        </Button>
                      </Stack.Item>
                      <Stack.Item>
                        <NumberInput
                          value={belly.mush_alpha ?? 255}
                          minValue={0}
                          maxValue={255}
                          step={5}
                          onChange={(value) =>
                            act('edit_belly', {
                              ref: belly.ref,
                              var: 'mush_alpha',
                              value,
                            })
                          }
                        />
                      </Stack.Item>
                    </Stack>
                  ) : belly.mush_overlay ? (
                    'On'
                  ) : (
                    'Off'
                  )}
                </LabeledList.Item>
              </LabeledList>
            </Collapsible>
          </LabeledList.Item>
          <LabeledList.Item label="Muffle Radio">
            {editing ? (
              <Button
                icon={belly.muffles_radio ? 'toggle-on' : 'toggle-off'}
                selected={belly.muffles_radio}
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'muffles_radio' })
                }
              >
                {belly.muffles_radio ? 'Yes' : 'No'}
              </Button>
            ) : belly.muffles_radio ? (
              'Yes'
            ) : (
              'No'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Chance To Escape">
            {editing ? (
              <NumberInput
                value={belly.escape_chance}
                minValue={0}
                maxValue={100}
                step={1}
                format={(v) => `${v}%`}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'escape_chance',
                    value,
                  })
                }
              />
            ) : (
              `${belly.escape_chance}%`
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Time To Escape">
            {editing ? (
              <NumberInput
                value={belly.escape_time / 10}
                minValue={data.min_escape_time / 10}
                maxValue={data.max_escape_time / 10}
                step={1}
                format={(v) => `${v} seconds`}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'escape_time',
                    value: value * 10,
                  })
                }
              />
            ) : (
              `${belly.escape_time / 10} seconds`
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Can Taste">
            {editing ? (
              <Button
                icon={belly.can_taste ? 'toggle-on' : 'toggle-off'}
                selected={belly.can_taste}
                onClick={() =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'can_taste',
                    value: '',
                  })
                }
              >
                {belly.can_taste ? 'Yes' : 'No'}
              </Button>
            ) : belly.can_taste ? (
              'Yes'
            ) : (
              'No'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Insertion Verb">
            {editing ? (
              <Input
                value={belly.insert_verb}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'insert_verb',
                    value,
                  })
                }
                maxLength={data.max_verb_length}
              />
            ) : (
              belly.insert_verb
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Release Verb">
            {editing ? (
              <Input
                value={belly.release_verb}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'release_verb',
                    value,
                  })
                }
              />
            ) : (
              belly.release_verb
            )}
          </LabeledList.Item>
          <LabeledList.Divider />
          <LabeledList.Item label="Fancy Sounds">
            {editing ? (
              <Button
                icon={belly.fancy_sounds ? 'toggle-on' : 'toggle-off'}
                selected={belly.fancy_sounds}
                onClick={() =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'fancy_sounds',
                    value: '',
                  })
                }
              >
                {belly.fancy_sounds ? 'Yes' : 'No'}
              </Button>
            ) : belly.fancy_sounds ? (
              'On'
            ) : (
              'Off'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Fleshy Belly">
            {editing ? (
              <Button
                icon={belly.is_wet ? 'toggle-on' : 'toggle-off'}
                selected={belly.is_wet}
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'is_wet' })
                }
              >
                {belly.is_wet ? 'Yes' : 'No'}
              </Button>
            ) : belly.is_wet ? (
              'Yes'
            ) : (
              'No'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Internal Sound Loop">
            {editing ? (
              <Button
                icon={belly.wet_loop ? 'toggle-on' : 'toggle-off'}
                selected={belly.wet_loop}
                onClick={() =>
                  act('edit_belly', { ref: belly.ref, var: 'wet_loop' })
                }
              >
                {belly.wet_loop ? 'Yes' : 'No'}
              </Button>
            ) : belly.wet_loop ? (
              'Yes'
            ) : (
              'No'
            )}
          </LabeledList.Item>
          <LabeledList.Item label="Insertion Sound">
            {editing ? (
              <Button
                icon="pencil"
                onClick={() =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'insert_sound',
                    value: '',
                  })
                }
              >
                {belly.insert_sound}
              </Button>
            ) : (
              belly.insert_sound
            )}
            <Button
              ml={1}
              onClick={() =>
                act('test_sound', { ref: belly.ref, sound: 'insert_sound' })
              }
            >
              <Icon name="volume-up" />
            </Button>
          </LabeledList.Item>
          <LabeledList.Item label="Release Sound">
            {editing ? (
              <Button
                icon="pencil"
                onClick={() =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'release_sound',
                    value: '',
                  })
                }
              >
                {belly.release_sound}
              </Button>
            ) : (
              belly.release_sound
            )}
            <Button
              ml={1}
              onClick={() =>
                act('test_sound', { ref: belly.ref, sound: 'release_sound' })
              }
            >
              <Icon name="volume-up" />
            </Button>
          </LabeledList.Item>
        </LabeledList>
      )}
      {selectedTab === 3 && <BellyVisuals belly={belly} />}
    </Section>
  );
};

export const BellyContents = (props: { contents: types.Prey[] }) => {
  const { act } = useBackend();
  const { contents } = props;

  return contents.length ? (
    <Flex wrap="wrap" justify="center" align="center">
      {contents.map((prey) => (
        <Flex.Item key={prey.name} basis="33%">
          <Stack vertical align="center" justify="center">
            <Stack.Item>
              <Button
                width="64px"
                height="64px"
                style={{ verticalAlign: 'middle' }}
                onClick={() => act('click_prey', { ref: prey.ref })}
                color={prey.absorbed ? 'purple' : ''}
              >
                <AppearanceDisplay iconSrc={prey.appearance} />
              </Button>
            </Stack.Item>
            <Stack.Item>{prey.name}</Stack.Item>
          </Stack>
        </Flex.Item>
      ))}
    </Flex>
  ) : (
    'Nothing is inside this belly.'
  );
};

const BellyMessages = (
  props: Pick<types.Belly, 'messages'> & { belly_ref: string },
) => {
  const { act } = useBackend();
  const { messages, belly_ref } = props;

  return (
    <>
      {Object.entries(messages).map(([key, values]) => (
        <BellyMessageSection
          key={key}
          belly_ref={belly_ref}
          message_key={key}
          values={values}
        />
      ))}
    </>
  );
};

const BellyMessageSection = (props: {
  belly_ref: string;
  message_key: string;
  values: string[];
}) => {
  const { act, data } = useBackend<types.Data>();
  const { belly_ref, message_key, values } = props;

  const [bellyValues, setBellyValues] = useState(values);
  const [hasChanges, setHasChanges] = useState(false);

  // Conditional synchronization on next reactive value change
  // Allows us to effectively "fetch" data from the game at will
  const [dueRefresh, setDueRefresh] = useState(false);
  useEffect(() => {
    if (dueRefresh) {
      setBellyValues(values);
      setDueRefresh(false);
    }
  }, [values]);

  return (
    <Section
      title={types.bellyKeyToText[message_key] || `Unknown key ${message_key}`}
      buttons={
        <>
          {dueRefresh && <Icon name="spinner" spin mr={2} />}
          <Button
            disabled={!hasChanges}
            tooltip="Save Changes"
            onClick={() => {
              act('edit_belly', {
                ref: belly_ref,
                var: message_key,
                value: bellyValues,
              });
              setHasChanges(false);
              setDueRefresh(true);
            }}
          >
            <Icon name="save" />
          </Button>
          <Button
            color={hasChanges ? 'bad' : ''}
            disabled={!hasChanges}
            tooltip="Discard Changes"
            onClick={() => {
              setBellyValues(values);
              setHasChanges(false);
            }}
          >
            <Icon name="undo" />
          </Button>
          <Button
            disabled={hasChanges}
            color="bad"
            tooltip="Reset all descriptions."
            onClick={() => {
              act('edit_belly', {
                ref: belly_ref,
                var: message_key,
                value: [],
              });
              setHasChanges(false);
              setDueRefresh(true);
            }}
          >
            <Icon name="trash" />
          </Button>
        </>
      }
    >
      {bellyValues.map((v, i) => (
        <Stack key={v}>
          <Stack.Item grow>
            <Input
              value={v}
              fluid
              maxLength={data.max_vore_message_length}
              onChange={(val) => {
                setBellyValues(
                  bellyValues.map((oldVal, index) => {
                    if (index === i) {
                      return val;
                    } else {
                      return oldVal;
                    }
                  }),
                );
                setHasChanges(true);
              }}
            />
          </Stack.Item>
          <Stack.Item>
            <Button
              color="bad"
              disabled={bellyValues.length === 1}
              onClick={() => {
                setBellyValues(
                  bellyValues.filter((_val, index) => index !== i),
                );
                setHasChanges(true);
              }}
            >
              <Icon name="trash" />
            </Button>
          </Stack.Item>
        </Stack>
      ))}
      <Input
        disabled={bellyValues.length >= 10}
        placeholder={
          bellyValues.length >= 10
            ? 'Description Limit (10) Reached'
            : 'Add New Message'
        }
        fluid
        maxLength={data.max_vore_message_length}
        onEnter={(val) => {
          setBellyValues([...bellyValues, val]);
          setHasChanges(true);
        }}
        selfClear
      />
    </Section>
  );
};

const BellyVisuals = (props: { belly: types.Belly }) => {
  const { act, data } = useBackend<types.Data>();
  const { belly } = props;
  const { available_overlays } = data;

  return (
    <Stack fill wrap m={0}>
      <Box
        position="fixed"
        left={17}
        bottom={1.8}
        pl={1}
        pr={1}
        pt={0.5}
        pb={0.5}
        style={{
          zIndex: 100,
          backgroundColor: 'rgba(0, 0, 0, 0.8)',
          borderRadius: '5px',
        }}
      >
        <Stack align="center">
          <Stack.Item>
            <Button
              color="transparent"
              onClick={() =>
                act('edit_belly', {
                  ref: belly.ref,
                  var: 'overlay_color',
                })
              }
            >
              <ColorBox fontSize={2} color={belly.overlay_color} />
            </Button>
          </Stack.Item>
          <Stack.Item>
            <Button
              icon="eye"
              onClick={() =>
                act('test_fullscreen', {
                  ref: belly.ref,
                })
              }
            >
              Test Overlay
            </Button>
          </Stack.Item>
        </Stack>
      </Box>
      <Stack.Item basis="100%" mb={1} ml={0}>
        <Section title="Rogue Star Multi-Layer Fullscreen">
          <LabeledList>
            <LabeledList.Item label="Overlay State">
              <Dropdown
                options={['', ...(belly.rs_fullscreen_states ?? [])]}
                selected={belly.belly_fullscreen ?? ''}
                onSelected={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'belly_fullscreen',
                    value,
                  })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label="Colorization">
              <Button
                icon={belly.colorization_enabled ? 'toggle-on' : 'toggle-off'}
                selected={belly.colorization_enabled}
                onClick={() =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'colorization_enabled',
                  })
                }
              >
                {belly.colorization_enabled ? 'Colorized' : 'Classic'}
              </Button>
            </LabeledList.Item>
            {Boolean(belly.colorization_enabled) && (
              <LabeledList.Item label="Layer Colors">
                <Stack align="center">
                  <Stack.Item>
                    <Button
                      color="transparent"
                      tooltip="Base layer color"
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'belly_fullscreen_color',
                        })
                      }
                    >
                      <ColorBox
                        color={belly.belly_fullscreen_color ?? '#823232'}
                      />{' '}
                      Base
                    </Button>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      color="transparent"
                      tooltip="Layer 1 overlay color (_l1)"
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'belly_fullscreen_color2',
                        })
                      }
                    >
                      <ColorBox
                        color={belly.belly_fullscreen_color2 ?? '#ffffff'}
                      />{' '}
                      Layer 1
                    </Button>
                  </Stack.Item>
                  <Stack.Item>
                    <Button
                      color="transparent"
                      tooltip="Layer 2 overlay color (_l2)"
                      onClick={() =>
                        act('edit_belly', {
                          ref: belly.ref,
                          var: 'belly_fullscreen_color3',
                        })
                      }
                    >
                      <ColorBox
                        color={belly.belly_fullscreen_color3 ?? '#823232'}
                      />{' '}
                      Layer 2
                    </Button>
                  </Stack.Item>
                </Stack>
              </LabeledList.Item>
            )}
            <LabeledList.Item label="Alpha">
              <NumberInput
                value={belly.belly_fullscreen_alpha ?? 255}
                minValue={0}
                maxValue={255}
                step={5}
                onChange={(value) =>
                  act('edit_belly', {
                    ref: belly.ref,
                    var: 'belly_fullscreen_alpha',
                    value,
                  })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label="Healthbar HUD Theme">
              <Stack align="center">
                <Stack.Item>
                  <Dropdown
                    options={['', ...(belly.rs_healthbar_themes ?? [])]}
                    selected={belly.belly_healthbar_overlay_theme ?? ''}
                    onSelected={(value) =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'belly_healthbar_overlay_theme',
                        value,
                      })
                    }
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    color="transparent"
                    tooltip="Healthbar overlay color"
                    onClick={() =>
                      act('edit_belly', {
                        ref: belly.ref,
                        var: 'belly_healthbar_overlay_color',
                      })
                    }
                  >
                    <ColorBox
                      color={belly.belly_healthbar_overlay_color ?? '#ffffff'}
                    />
                  </Button>
                </Stack.Item>
              </Stack>
            </LabeledList.Item>
          </LabeledList>
        </Section>
      </Stack.Item>
      <Stack.Item basis="100%" mb={1} ml={0}>
        <Button
          fluid
          selected={belly.overlay_path === null && !belly.belly_fullscreen}
          onClick={() => {
            act('edit_belly', {
              ref: belly.ref,
              var: 'overlay_path',
              value: null,
            });
            act('edit_belly', {
              ref: belly.ref,
              var: 'belly_fullscreen',
              value: '',
            });
          }}
          icon="eye-slash"
        >
          No Overlay
        </Button>
      </Stack.Item>
      {available_overlays.map((overlay) => (
        <Stack.Item key={overlay.path} basis="50%" m={0}>
          <Button
            pt={1}
            color="transparent"
            selected={overlay.path === belly.overlay_path}
            onClick={() =>
              act('edit_belly', {
                ref: belly.ref,
                var: 'overlay_path',
                value: overlay.path,
              })
            }
            tooltip={overlay.name}
          >
            <BellyFullscreenIcon
              icon={overlay.icon}
              icon_state={overlay.icon_state}
              color={belly.overlay_color}
              recolorable={overlay.recolorable}
            />
          </Button>
        </Stack.Item>
      ))}
    </Stack>
  );
};
