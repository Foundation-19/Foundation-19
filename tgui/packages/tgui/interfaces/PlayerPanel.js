import { Fragment } from 'inferno';

import { round } from '../../common/math';
import { useBackend, useLocalState } from '../backend';
import {
  Box,
  Button,
  Divider,
  Input,
  Section,
  Slider,
  Stack,
  Tabs,
} from '../components';
import { Window } from '../layouts';

const PAGES = [
  {
    title: 'General',
    component: () => GeneralActions,
    color: 'green',
    icon: 'tools',
  },
  {
    title: 'Punish',
    component: () => PunishmentActions,
    color: 'red',
    icon: 'gavel',
  },
  {
    title: 'Physical',
    component: () => PhysicalActions,
    color: 'red',
    icon: 'bolt',
    canAccess: (data) => {
      return !!data.is_human;
    },
  },
  {
    title: 'Transform',
    component: () => TransformActions,
    color: 'orange',
    icon: 'exchange-alt',
    canAccess: (data) => {
      return hasPermission(data, 'mob_transform');
    },
  },
  {
    title: 'Fun',
    component: () => FunActions,
    color: 'blue',
    icon: 'laugh',
    canAccess: (data) => {
      return hasPermission(data, 'fun');
    },
  },
  {
    title: 'Languages',
    component: () => LanguageActions,
    color: 'blue',
    icon: 'exchange-alt',
    canAccess: (data) => {
      return hasPermission(data, 'toggle_language');
    },
  },
  {
    title: 'DNA',
    component: () => DNAActions,
    color: 'blue',
    icon: 'exchange-alt',
    canAccess: (data) => {
      return data.dna_blocks && hasPermission(data, 'dna_switch');
    },
  },
  {
    title: 'Psionics',
    component: () => PsionicsActions,
    color: 'blue',
    icon: 'exchange-alt',
    canAccess: (data) => {
      return data.can_have_psionics && hasPermission(data, '_psionics');
    },
  },
  {
    title: 'Playtime',
    component: () => PlaytimeActions,
    color: 'blue',
    icon: 'clock',
  },
];

const hasPermission = (data, action) => {
  if (!(action in data.glob_pp_actions)) return false;

  const action_data = data.glob_pp_actions[action];
  return !!(action_data.permissions_required & data.current_permissions);
};

export const PlayerPanel = (props, context) => {
  const { act, data } = useBackend(context);
  const [pageIndex, setPageIndex] = useLocalState(context, 'pageIndex', 0);
  const [canModifyCkey, setModifyCkey] = useLocalState(
    context,
    'canModifyCkey',
    false,
  );
  const PageComponent = PAGES[pageIndex].component();
  const {
    mob_name,
    mob_type,
    mob_key,
    mob_ckey,
    client_rank,
    has_client,
    inactivity_time,
  } = data;

  return (
    <Window
      title={`${mob_name} Player Panel`}
      width={600}
      height={540}
      theme="admin"
    >
      <Window.Content scrollable>
        <Section md={1}>
          <Stack>
            <Stack.Item width="90px" color="label">
              Name:
            </Stack.Item>
            <Stack.Item grow={1} align="right">
              {(!!hasPermission(data, 'set_name') && (
                <Input
                  width={25}
                  value={mob_name}
                  onChange={(e, value) => act('set_name', { name: value })}
                />
              )) ||
                mob_name}
            </Stack.Item>
          </Stack>
          <Stack mt={1}>
            <Stack.Item width="90px" color="label">
              Mob Type:
            </Stack.Item>
            <Stack.Item grow={1} align="right">
              {mob_type}
            </Stack.Item>
            <Stack.Item align="right">
              <Button
                icon="window-restore"
                content="View Variables"
                disabled={!hasPermission(data, 'access_variables')}
                onClick={() => act('access_variables')}
              />
            </Stack.Item>
          </Stack>
          <Stack mt={1}>
            <Stack.Item width="90px" color="label">
              Client:
            </Stack.Item>
            <Stack.Item grow={1} align="left">
              {((canModifyCkey || !mob_key) &&
                hasPermission(data, 'set_ckey') && (
                  <Input
                    value={mob_ckey}
                    onChange={(e, value) => act('set_ckey', { ckey: value })}
                  />
                )) || <Box inline>{mob_key}</Box>}
            </Stack.Item>
            {!!mob_ckey && (
              <Stack.Item align="right">
                {!!hasPermission(data, 'set_name') && (
                  <Button
                    ml={1}
                    icon={canModifyCkey ? 'lock-open' : 'lock'}
                    content={canModifyCkey ? 'Unlocked' : 'Locked'}
                    onClick={() => setModifyCkey(!canModifyCkey)}
                    color={canModifyCkey ? 'average' : 'good'}
                  />
                )}
                {has_client && (
                  <Fragment>
                    <Button
                      ml={1}
                      icon="comment-dots"
                      disabled={!hasPermission(data, 'private_message')}
                      onClick={() => act('private_message')}
                      content="Private Message"
                    />
                    <Button
                      ml={1}
                      icon="phone-alt"
                      disabled={!hasPermission(data, 'narrate_message')}
                      onClick={() => act('narrate_message')}
                      content="Narrate Message"
                    />
                  </Fragment>
                )}
              </Stack.Item>
            )}
          </Stack>
          <Stack mt={1}>
            <Stack.Item width="90px" color="label">
              Inactivity time:
            </Stack.Item>
            <Stack.Item grow={1} align="left">
              {has_client ? (
                <Box>{round(inactivity_time / 600, 1)} minutes</Box>
              ) : (
                <Box>Logged Out</Box>
              )}
            </Stack.Item>
          </Stack>
          {client_rank && (
            <Stack mt={1}>
              <Stack.Item width="90px" color="label">
                Rank:
              </Stack.Item>
              <Stack.Item grow={1} align="left">
                <Button
                  icon="window-restore"
                  content={client_rank}
                  disabled={!hasPermission(data, 'change_perms')}
                  onClick={() => act('change_perms')}
                />
              </Stack.Item>
              <Stack.Item align="right">
                <Button
                  ml={1}
                  icon="exclamation-triangle"
                  disabled={!hasPermission(data, 'alert_message')}
                  onClick={() => act('alert_message')}
                  content="Alert Message"
                />
              </Stack.Item>
            </Stack>
          )}
        </Section>
        <Stack grow>
          <Stack.Item>
            <Section fitted>
              <Tabs vertical>
                {PAGES.map((page, i) => {
                  if (page.canAccess && !page.canAccess(data)) {
                    return;
                  }

                  return (
                    <Tabs.Tab
                      key={i}
                      color={page.color}
                      selected={i === pageIndex}
                      icon={page.icon}
                      onClick={() => setPageIndex(i)}
                    >
                      {page.title}
                    </Tabs.Tab>
                  );
                })}
              </Tabs>
            </Section>
          </Stack.Item>
          <Stack.Item position="relative" grow basis={0} ml={1}>
            <PageComponent />
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const GeneralActions = (props, context) => {
  const { act, data } = useBackend(context);

  const { mob_sleeping } = data;
  return (
    <Section fill>
      <Section level={2} title="Damage">
        <Stack align="right" grow={1}>
          <Button
            width="100%"
            icon="first-aid"
            color="green"
            content="Rejuvenate"
            disabled={!hasPermission(data, 'mob_rejuvenate')}
            onClick={() => act('mob_rejuvenate')}
          />
          <Button.Confirm
            width="100%"
            icon="skull"
            color="average"
            content="Kill"
            confirmColor="average"
            disabled={!hasPermission(data, 'mob_kill')}
            onClick={() => act('mob_kill')}
          >
            Kill
          </Button.Confirm>
          <Button.Confirm
            width="100%"
            height="100%" // weird ass bug here, so height set to 100%
            icon="skull-crossbones"
            color="bad"
            confirmColor="bad"
            disabled={!hasPermission(data, 'mob_gib')}
            onClick={() => act('mob_gib')}
          >
            Gib
          </Button.Confirm>
        </Stack>
      </Section>

      <Section level={2} title="Teleportation">
        <Stack align="right" grow={1}>
          <Button.Confirm
            width="100%"
            icon="reply"
            disabled={!hasPermission(data, 'mob_bring')}
            onClick={() => act('mob_bring')}
          >
            Bring
          </Button.Confirm>
          <Button.Confirm
            width="100%"
            disabled={!hasPermission(data, 'jump_to')}
            onClick={() => act('mob_follow')}
          >
            Follow
          </Button.Confirm>
          <Button.Confirm
            width="100%"
            icon="transporter"
            disabled={!hasPermission(data, 'send_to')}
            onClick={() => act('send_to')}
          >
            Send To
          </Button.Confirm>
          <Button
            width="100%"
            height="100%"
            icon="share"
            content="Jump To"
            disabled={!hasPermission(data, 'jump_to')}
            onClick={() => act('jump_to')}
          />
        </Stack>
      </Section>

      <Section level={2} title="Logs">
        <Stack align="right" grow={1}>
          <Button
            width="100%"
            content="Say"
            disabled={!hasPermission(data, 'check_logs')}
            onClick={() => act('check_logs', { log_type: 'say' })}
          />
          <Button
            width="100%"
            content="Emote"
            disabled={!hasPermission(data, 'check_logs')}
            onClick={() => act('check_logs', { log_type: 'emote' })}
          />
          <Button
            width="100%"
            content="OOC"
            disabled={!hasPermission(data, 'check_logs')}
            onClick={() => act('check_logs', { log_type: 'ooc' })}
          />
          <Button
            width="100%"
            content="DSay"
            disabled={!hasPermission(data, 'check_logs')}
            onClick={() => act('check_logs', { log_type: 'dsay' })}
          />
          <Button
            width="100%"
            content="Interact"
            disabled={!hasPermission(data, 'check_logs')}
            onClick={() => act('check_logs', { log_type: 'interact' })}
          />
        </Stack>
      </Section>

      <Section level={2} title="Miscellaneous">
        <Stack align="right" grow={1}>
          <Button.Checkbox
            width="100%"
            content="Toggle Sleeping"
            checked={mob_sleeping > 500}
            color={mob_sleeping > 500 ? 'good' : 'bad'}
            disabled={!hasPermission(data, 'mob_sleep')}
            onClick={() =>
              act('mob_sleep', { sleep: mob_sleeping > 500 ? false : true })
            }
          />
          <Button
            width="100%"
            height="100%"
            content="Send Back to Lobby"
            icon="history"
            disabled={!hasPermission(data, 'send_to_lobby')}
            onClick={() => act('send_to_lobby')}
          />
          <Button
            width="100%"
            height="100%"
            content="Traitor Panel"
            icon="chess-pawn"
            disabled={!hasPermission(data, 'traitor_panel')}
            onClick={() => act('traitor_panel')}
          />
        </Stack>
        {hasPermission(data, 'mob_force_emote') && (
          <Stack align="right" grow={1} mt={2}>
            <Stack.Item width="100px" align="left" color="label">
              Force Say:
            </Stack.Item>
            <Stack.Item align="right" grow={1}>
              <Input
                width="100%"
                grow={1}
                onEnter={(e, value) => act('mob_force_say', { to_say: value })}
              />
            </Stack.Item>
          </Stack>
        )}
        {hasPermission(data, 'mob_force_emote') && (
          <Stack align="right" grow={1} mt={2}>
            <Stack.Item width="100px" align="left" color="label">
              Force Emote:
            </Stack.Item>
            <Stack.Item align="right" grow={1}>
              <Input
                width="100%"
                grow={1}
                onEnter={(e, value) =>
                  act('mob_force_emote', { to_emote: value })
                }
              />
            </Stack.Item>
          </Stack>
        )}
      </Section>
    </Section>
  );
};

const PunishmentActions = (props, context) => {
  const { act, data } = useBackend(context);
  const { glob_mute_bits, client_muted, staff_warn, has_client } = data;
  return (
    <Section fill>
      <Section level={2} title="Banishment">
        <Stack align="right" grow={1}>
          <Button.Confirm
            width="100%"
            icon="gavel"
            color="red"
            content="Ban"
            disabled={!hasPermission(data, 'mob_ban')}
            onClick={() => act('mob_ban')}
          >
            Ban
          </Button.Confirm>
          <Button
            width="100%"
            height="100%"
            icon="ban"
            color="red"
            content="Job-ban"
            disabled={!hasPermission(data, 'mob_jobban')}
            onClick={() => act('mob_jobban')}
          />
          <Button
            width="100%"
            height="100%"
            icon="ban"
            color="red"
            content="Warn"
            disabled={!hasPermission(data, 'mob_warn')}
            onClick={() => act('mob_warn')}
          />
        </Stack>
      </Section>

      <Section level={2} title="Record-keeping">
        <Stack align="right" grow={1}>
          <Button
            width="100%"
            icon="clipboard-list"
            color="average"
            content="Check Notes"
            disabled={!hasPermission(data, 'show_notes')}
            onClick={() => act('show_notes')}
          />
          <Button.Checkbox
            width="100%"
            icon="clipboard-list"
            color="average"
            checked={staff_warn}
            content={staff_warn ? 'Remove from Watchlist' : 'Add to Watchlist'}
            disabled={!hasPermission(data, 'watchlist') || !has_client}
            onClick={() => act('watchlist')}
          />
        </Stack>
      </Section>

      <Section level={2} title="Mute">
        <Stack align="right" grow={1}>
          {glob_mute_bits.map((bit, i) => {
            const isMuted = client_muted && client_muted & bit.bitflag;
            return (
              <Button.Checkbox
                key={i}
                width="100%"
                height="100%"
                checked={isMuted}
                color={isMuted ? 'good' : 'bad'}
                content={bit.name}
                disabled={!hasPermission(data, 'mob_mute')}
                onClick={() =>
                  act('mob_mute', {
                    mute_flag: !isMuted
                      ? client_muted | bit.bitflag
                      : client_muted & ~bit.bitflag,
                  })
                }
              />
            );
          })}
        </Stack>
      </Section>
    </Section>
  );
};

const TransformActions = (props, context) => {
  const { act, data } = useBackend(context);
  const { glob_pp_transformables } = data;
  return (
    <Section fill>
      {Object.keys(glob_pp_transformables).map((element, i) => (
        <Section level={2} title={element} key={i}>
          <Stack align="right" grow={1}>
            {glob_pp_transformables[element].map((option, optionIndex) => (
              <Button.Confirm
                key={optionIndex}
                width="100%"
                height="100%"
                icon={option.icon}
                color={option.color}
                disabled={!hasPermission(data, 'mob_transform')}
                onClick={() => act('mob_transform', { key: option.key })}
              >
                {option.name}
              </Button.Confirm>
            ))}
          </Stack>
        </Section>
      ))}
    </Section>
  );
};

const FunActions = (props, context) => {
  const { act, data } = useBackend(context);
  const { glob_span } = data;
  const [getSpanSetting, setSpanSetting] = useLocalState(
    context,
    'span_setting',
    glob_span[0].span,
  );

  const [lockExplode, setLockExplode] = useLocalState(
    context,
    'explode_lock_toggle',
    true,
  );
  const [expPower, setExpPower] = useLocalState(context, 'exp_power', 50);
  const [falloff, setFalloff] = useLocalState(context, 'falloff', 75);
  return (
    <Section fill>
      {hasPermission(data, 'mob_narrate') && (
        <Section level={2} title="Narrate">
          <Stack align="right" grow={1}>
            {glob_span.map((spanData, i) => (
              <Button.Checkbox
                content={spanData.name}
                key={i}
                checked={getSpanSetting === spanData.span}
                onClick={() => setSpanSetting(spanData.span)}
                height="100%"
              />
            ))}
          </Stack>
          <Stack align="right" grow={1} mt={2}>
            <Stack.Item width="100px" align="left" color="label">
              Narrate:
            </Stack.Item>
            <Stack.Item align="right" grow={1}>
              <Input
                width="100%"
                grow={1}
                onEnter={(e, value) =>
                  act('mob_narrate', {
                    to_narrate: `<span class='${getSpanSetting}'>${value}</span>`,
                  })
                }
              />
            </Stack.Item>
          </Stack>
        </Section>
      )}

      {hasPermission(data, 'mob_explode') && (
        <Section
          title="Explosion"
          level={2}
          buttons={
            <Button
              ml={1}
              icon={lockExplode ? 'lock' : 'lock-open'}
              content={lockExplode ? 'Locked' : 'Unlocked'}
              onClick={() => setLockExplode(!lockExplode)}
              color={lockExplode ? 'good' : 'bad'}
            />
          }
        >
          <Button
            width="100%"
            height="100%"
            color="red"
            disabled={lockExplode}
            onClick={() => act('mob_explode')}
          >
            <Box height="100%" pt={2} pb={2} textAlign="center">
              Detonate
            </Box>
          </Button>
        </Section>
      )}
    </Section>
  );
};

const PhysicalActions = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    is_human,
    glob_limbs,
    mob_speed,
    mob_status_flags,
    glob_status_flags,
  } = data;

  const limbs = Object.keys(glob_limbs);
  const limb_flags = limbs.map((_, i) => 1 << i);

  const [delimbOption, setDelimbOption] = useLocalState(
    context,
    'delimb_flags',
    0,
  );
  return (
    <Section fill>
      <Section level={2} title="Status Flags">
        {Object.keys(glob_status_flags).map((val, i) => (
          <Button.Checkbox
            key={i}
            content={val}
            disabled={!hasPermission(data, 'set_status_flags')}
            color={mob_status_flags & glob_status_flags[val] ? 'good' : 'bad'}
            checked={mob_status_flags & glob_status_flags[val]}
            onClick={() =>
              act('set_status_flags', {
                status_flags:
                  mob_status_flags & glob_status_flags[val]
                    ? mob_status_flags & ~glob_status_flags[val]
                    : mob_status_flags | glob_status_flags[val],
              })
            }
          />
        ))}
      </Section>
      {!!is_human && (
        <Section
          level={2}
          title="Limbs"
          buttons={
            <Stack align="right" grow={1}>
              {limbs.map((val, index) => (
                <Button.Checkbox
                  key={index}
                  content={val}
                  height="100%"
                  textAlign="center"
                  checked={delimbOption & limb_flags[index]}
                  onClick={() =>
                    setDelimbOption(
                      delimbOption & limb_flags[index]
                        ? delimbOption & ~limb_flags[index]
                        : delimbOption | limb_flags[index],
                    )
                  }
                />
              ))}
            </Stack>
          }
        >
          <Stack align="right" grow={1}>
            <Button.Confirm
              width="100%"
              icon="unlink"
              color="red"
              disabled={!hasPermission(data, 'mob_delimb')}
              onClick={() =>
                act('mob_delimb', {
                  limbs: limb_flags.map(
                    (val, index) =>
                      !!(delimbOption & val) && glob_limbs[limbs[index]],
                  ),
                })
              }
            >
              Delimb
            </Button.Confirm>
            <Button.Confirm
              width="100%"
              height="100%"
              icon="link"
              color="green"
              disabled={!hasPermission(data, 'mob_relimb')}
              onClick={() =>
                act('mob_relimb', {
                  limbs: limb_flags.map(
                    (val, index) =>
                      !!(delimbOption & val) && glob_limbs[limbs[index]],
                  ),
                })
              }
            >
              Relimb
            </Button.Confirm>
          </Stack>
        </Section>
      )}
      {hasPermission(data, 'damage_menu') && (
        <Section level={2} title="Damage Menu">
          <Button icon="medkit" color="red" onClick={() => act('damage_menu')}>
            Open Damage Menu
          </Button>
        </Section>
      )}
      <Section level={2} title="Game">
        <Stack mt={1}>
          {hasPermission(data, 'set_speed') && (
            <Slider
              minValue={-10}
              maxValue={10}
              value={-mob_speed}
              stepPixelSize={6}
              step={0.25}
              onChange={(e, value) => act('set_speed', { speed: -value })}
              unit="Mob Speed"
            />
          )}
        </Stack>
      </Section>
    </Section>
  );
};

const LanguageActions = (props, context) => {
  const { act, data } = useBackend(context);
  const { languages, mob_languages } = data;
  return (
    <Section fill>
      <Stack wrap fill>
        {languages.map((language, i) => (
          <Stack.Item key={language}>
            <Button.Checkbox
              checked={mob_languages.includes(language)}
              onClick={() =>
                act('toggle_language', { language_name: language })
              }
            >
              {language}
            </Button.Checkbox>
          </Stack.Item>
        ))}
      </Stack>
    </Section>
  );
};

const DNAActions = (props, context) => {
  const { act, data } = useBackend(context);
  const { glob_dna_blocks, dna_blocks } = data;
  return (
    <Section fill>
      <Stack vertical justify="space-evenly">
        <Stack fill>
          <Stack.Item grow={0.25}>Block Number</Stack.Item>
          <Stack.Item grow>| Block Name</Stack.Item>
        </Stack>
        <Divider />
        {glob_dna_blocks.map((dna, i) => (
          <Stack fill key={dna}>
            {dna && (
              <Fragment>
                <Stack.Item grow={0.25}>{i + 1}</Stack.Item>
                <Stack.Item grow>
                  |{' '}
                  <Button.Checkbox
                    checked={dna_blocks[i]}
                    onClick={() =>
                      act('dna_switch', { block_to_toggle: i + 1 })
                    }
                  >
                    {dna}
                  </Button.Checkbox>
                </Stack.Item>
              </Fragment>
            )}
          </Stack>
        ))}
      </Stack>
    </Section>
  );
};

const PsionicsActions = (props, context) => {
  const { act, data } = useBackend(context);
  const { has_psy, psy, glob_psionics_faculty, glob_psionics_ranks } = data;
  return (
    <Section fill title="Psionics">
      <Button disabled={!has_psy} onClick={() => act('remove_psionics')}>
        Remove Psionics
      </Button>
      <Button disabled={!has_psy} onClick={() => act('toggle_psi_latencies')}>
        Toggle Latencies
      </Button>
      <Stack vertical>
        {glob_psionics_faculty &&
          glob_psionics_faculty.map((faculty, i) => (
            <Stack.Item key={faculty}>
              <Box>{faculty}:</Box>
              {glob_psionics_ranks &&
                glob_psionics_ranks.map((rank, e) => (
                  <Button
                    selected={e === psy[faculty] - 1}
                    key={rank}
                    onClick={() =>
                      act('set_psi_faculty_rank', {
                        psi_faculty: faculty,
                        psi_faculty_rank: e + 1,
                      })
                    }
                  >
                    {rank}
                  </Button>
                ))}
            </Stack.Item>
          ))}
      </Stack>
    </Section>
  );
};

const PlaytimeActions = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    playtime_names = [],
    playtime_times = [],
    current_job,
    current_jobtime,
  } = data;
  return (
    <Section fill>
      <Section level={2} title="Current Job">
        <Stack fill>
          <Stack.Item grow>{current_job}</Stack.Item>
          {' : '}
          <Stack.Item grow={1.5}>{current_jobtime} Minutes</Stack.Item>
        </Stack>
      </Section>
      <Section level={2} title="Total Playtime">
        <Stack vertical justify="space-evenly">
          {playtime_names.map((playtime, index) => (
            <Stack fill key={playtime}>
              {playtime && (
                <Fragment>
                  <Stack.Item grow>{playtime}</Stack.Item>
                  {' : '}
                  <Stack.Item grow={1.5}>
                    {playtime_times[index]} Minutes
                  </Stack.Item>
                </Fragment>
              )}
            </Stack>
          ))}
        </Stack>
      </Section>
    </Section>
  );
};
