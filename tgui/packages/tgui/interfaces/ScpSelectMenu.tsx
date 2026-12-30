import { useBackend, useLocalState } from '../backend';
import { Box, Button, Icon, Input, Section, Stack } from '../components';
import { Window } from '../layouts';

const CLASS_COLORS = {
  safe: '#35d035',
  euclid: '#f0a020',
  keter: '#ff5b5b',
  thaumiel: '#5aa7ff',
};

const CLASS_ORDER = ['safe', 'euclid', 'keter', 'thaumiel'];

// Derive a lowercase class key from the server's classification string
const classKey = (classification: string) => {
  const lower = String(classification || '').toLowerCase();
  for (let key of CLASS_ORDER) {
    if (lower.includes(key)) {
      return key;
    }
  }
  return 'safe';
};

type ScpData = {
  designation: string;
  name: string;
  classification: string;
  roleplay: boolean;
  locked: boolean;
  lock_reasons: string[];
  admin_override: boolean;
  ref: string;
  occupied: boolean;
};

type ScpMenuData = {
  scps?: ScpData[];
  player_count?: number;
};

const ScpCard = (props: { scp: ScpData }, context) => {
  const { act } = useBackend(context);
  const { scp } = props;
  const key = classKey(scp.classification);
  const color = CLASS_COLORS[key] || '#c8c8c8';
  const locked = scp.locked;

  return (
    <Box mb={1} style={{ borderBottom: '1px solid #2a2a30', paddingBottom: '6px' }}>
      <Stack align="center">
        <Stack.Item basis="50%" grow={1}>
          <Stack vertical>
            <Stack.Item>
              <Box bold style={{ color }}>
                SCP-{scp.designation}
                <Box inline ml={1} color="label" fontSize="0.85em">
                  {String(scp.classification).toUpperCase()}
                  {scp.roleplay ? ' | RP' : ''}
                </Box>
                {scp.admin_override && (
                  <Box inline ml={1} color="yellow" fontSize="0.8em">
                    | ADMIN OVERRIDE
                  </Box>
                )}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Box fontSize="0.85em" color="label">
                {scp.name}
              </Box>
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item basis="34%">
          {locked ? (
            <Box fontSize="0.8em" color="bad" style={{ whiteSpace: 'pre-line' }}>
              <Icon name="lock" mr={1} />
              {scp.lock_reasons.join('\n')}
            </Box>
          ) : scp.admin_override ? (
            <Box fontSize="0.8em" color="yellow">
              <Icon name="unlock-alt" mr={1} />
              Admin override active
            </Box>
          ) : (
            <Box fontSize="0.8em" color="good">
              <Icon name="lock-open" mr={1} />
              Available
            </Box>
          )}
        </Stack.Item>
        <Stack.Item basis="12%">
          <Button
            fluid
            icon="skull"
            disabled={locked}
            content="Take"
            tooltip={locked ? 'Requirements not met' : undefined}
            tooltipPosition="left"
            onClick={() => act('attempt_possession', { ref: scp.ref })}
          />
        </Stack.Item>
      </Stack>
    </Box>
  );
};

export const ScpSelectMenu = (props, context) => {
  const { act, data } = useBackend<ScpMenuData>(context);
  const scps = data.scps || [];
  const playerCount = data.player_count || 0;

  const [filter, setFilter] = useLocalState<string>(context, 'scp_filter', '');
  const [showLocked, setShowLocked] = useLocalState<boolean>(context, 'scp_show_locked', true);
  const [collapsed, setCollapsed] = useLocalState<Record<string, boolean>>(
    context,
    'scp_collapsed',
    {}
  );

  const filtered = scps.filter((scp) => {
    if (!showLocked && scp.locked) {
      return false;
    }
    if (filter) {
      const haystack = ('SCP-' + scp.designation + ' ' + scp.name + ' ' + scp.classification).toLowerCase();
      if (!haystack.includes(filter.toLowerCase())) {
        return false;
      }
    }
    return true;
  });

  // Group by classification for sectioned display
  const grouped: Record<string, ScpData[]> = {};
  for (let scp of filtered) {
    const key = classKey(scp.classification);
    if (!grouped[key]) {
      grouped[key] = [];
    }
    grouped[key].push(scp);
  }

  const availableCount = scps.filter((s) => !s.locked).length;

  return (
    <Window width={560} height={640} theme="scp_terminal">
      <Window.Content scrollable>
        <Section
          title="Become an SCP"
          buttons={
            <Box>
              <Box inline color="label" mr={1}>
                {availableCount}/{scps.length} available | {playerCount} players joined
              </Box>
              <Button
                icon="refresh"
                tooltip="Refresh list"
                onClick={() => act('refresh')} />
            </Box>
          }>
          <Stack mb={1}>
            <Stack.Item grow>
              <Input
                fluid
                placeholder="Search by number, name or class..."
                value={filter}
                onInput={(e, v) => setFilter(v)}
              />
            </Stack.Item>
            <Stack.Item ml={1}>
              <Button
                icon={showLocked ? 'lock-open' : 'lock'}
                selected={showLocked}
                content={showLocked ? 'Show locked' : 'Hide locked'}
                onClick={() => setShowLocked(!showLocked)}
              />
            </Stack.Item>
          </Stack>
          {!scps.length && (
            <Box color="label" textAlign="center">
              No playable SCPs exist in this round.
            </Box>
          )}
          {CLASS_ORDER.map((key) => {
            const group = grouped[key];
            if (!group || !group.length) {
              return null;
            }
            const isCollapsed = collapsed[key];
            return (
              <Section
                key={key}
                title={key.toUpperCase()}
                buttons={
                  <Button
                    icon={isCollapsed ? 'chevron-down' : 'chevron-up'}
                    color="transparent"
                    onClick={() =>
                      setCollapsed({ ...collapsed, [key]: !isCollapsed })
                    }
                  />
                }>
                {!isCollapsed &&
                  group.map((scp) => <ScpCard key={scp.ref} scp={scp} />)}
              </Section>
            );
          })}
          {scps.length > 0 && filtered.length === 0 && (
            <Box color="label" textAlign="center">
              No SCPs match your filter.
            </Box>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
