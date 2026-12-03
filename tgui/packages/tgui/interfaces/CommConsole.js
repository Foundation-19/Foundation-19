import { useBackend, useLocalState } from '../backend';
import { Box, Button, Flex, Input, LabeledList, NoticeBox, ProgressBar, Section, Stack } from '../components';
import { Window } from '../layouts';
import { ProgramExitButtons } from './common/ProgramExitButtons';

// View states, mirroring the DM-side STATE_* defines.
const STATE_DEFAULT = 1;
const STATE_MESSAGELIST = 2;
const STATE_VIEWMESSAGE = 3;
const STATE_STATUSDISPLAY = 4;
const STATE_ALERT_LEVEL = 5;

const STATUS_IMAGES = [
  ['EC Logo', 'default'],
  ['EVA Ban', 'eva_ban'],
  ['Lockdown', 'lockdown'],
  ['Medical', 'medical'],
  ['Biohazard', 'biohazard'],
  ['Radiation', 'radiation'],
  ['Internals', 'internals'],
  ['Evacuation', 'evacuation'],
];

export const CommConsole = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    authenticated,
    isAI,
    net_comms,
    net_syscont,
    have_printer,
    emagged,
    message_line1,
    message_line2,
    state = STATE_DEFAULT,
    boss_short,
    current_security_level_title,
    cannot_change_security_level,
    security_levels = [],
    evac_options = [],
    messages = [],
    message_current,
    message_deletion_allowed,
    cross_enabled,
    comms_channels = [],
    comms_hazard_active,
  } = data;
  const showExit = data && data.PC_showexitprogram;

  const netOk = net_comms && net_syscont;

  return (
    <Window theme="scp_terminal" width={620} height={720} buttons={showExit ? <ProgramExitButtons act={act} /> : undefined}>
      <Window.Content scrollable>
        <Box style={{ background: '#0a0a0c', minHeight: '100%', padding: '10px', fontFamily: '"Consolas", monospace', color: '#c8c8c8' }}>
          <Box style={{ borderBottom: '2px solid #6b0000', paddingBottom: '6px', marginBottom: '10px' }}>
            <Box style={{ color: '#d4a017', letterSpacing: '0.15em', fontWeight: 'bold' }}>COMMUNICATIONS CONSOLE</Box>
            <Box style={{ color: '#6a6a70', fontSize: '9px' }}>
              {boss_short} COMMAND UPLINK — {authenticated ? 'AUTHENTICATED' : 'GUEST'}
            </Box>
          </Box>

          {!netOk ? (
            <NoticeBox danger>SCiPNET connection required for network functions.</NoticeBox>
          ) : null}

          {state === STATE_DEFAULT && (
            <>
              {authenticated ? (
                <Section title="Command">
                  <Stack vertical>
                    <Stack.Item>
                      <Button
                        fluid
                        icon="bullhorn"
                        content="Make an announcement"
                        disabled={isAI || !net_comms}
                        onClick={() => act('announce')} />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        fluid
                        icon="exclamation-triangle"
                        content="Change alert level"
                        disabled={isAI || !net_syscont || !net_comms}
                        onClick={() => act('sw_menu', { target: STATE_ALERT_LEVEL })} />
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        fluid
                        icon="tv"
                        content="Set status display"
                        disabled={!net_syscont}
                        onClick={() => act('sw_menu', { target: STATE_STATUSDISPLAY })} />
                    </Stack.Item>
                  </Stack>
                </Section>
              ) : null}

              {authenticated ? (
                <Section title="Communications" mt={1}>
                  <Stack vertical>
                    {!!cross_enabled && (
                      <Stack.Item>
                        <Button
                          fluid
                          icon="globe"
                          content="Message list"
                          disabled={!net_comms}
                          onClick={() => act('sw_menu', { target: STATE_MESSAGELIST })} />
                      </Stack.Item>
                    )}
                    <Stack.Item>
                      <Button
                        fluid
                        icon="satellite-dish"
                        content="Send message to allied sector"
                        disabled={isAI || !net_comms}
                        onClick={() => act('cross_comms')} />
                    </Stack.Item>
                    <Stack.Item>
                      {emagged ? (
                        <Button
                          fluid
                          icon="mask"
                          color="bad"
                          content="Send an emergency message to [UNKNOWN]"
                          disabled={isAI || !net_comms}
                          onClick={() => act('message', { target: 'emagged' })} />
                      ) : (
                        <Button
                          fluid
                          icon="satellite"
                          content={'Send an emergency message to ' + (boss_short || 'Command')}
                          disabled={isAI || !net_comms}
                          onClick={() => act('message', { target: 'regular' })} />
                      )}
                    </Stack.Item>
                  </Stack>
                </Section>
              ) : null}

              {authenticated ? (
                <Section title="Additional" mt={1}>
                  <Stack vertical>
                    <Stack.Item>
                      <Button fluid icon="door-closed" content="Unbolt saferoom doors" onClick={() => act('unbolt_doors')} />
                    </Stack.Item>
                    <Stack.Item>
                      <Button fluid icon="door-open" content="Bolt saferoom doors" onClick={() => act('bolt_doors')} />
                    </Stack.Item>
                    {evac_options.length === 0 ? (
                      <Stack.Item><Box color="#cc2222">No further options currently available.</Box></Stack.Item>
                    ) : evac_options.map((opt) => (
                      <Stack.Item key={opt.option_target}>
                        <Button
                          fluid
                          color="red"
                          content={opt.option_text}
                          disabled={(opt.needs_syscontrol && !net_syscont) || (!opt.silicon_allowed && isAI)}
                          onClick={() => act('evac', { target: opt.option_target })} />
                      </Stack.Item>
                    ))}
                  </Stack>
                </Section>
              ) : null}

              {comms_channels.length > 0 ? (
                <Section title="Relay Integrity Board" mt={1}>
                  {comms_hazard_active ? (
                    <NoticeBox danger mb={1}>
                      ANOMALOUS SIGNAL CONTAMINATION DETECTED ON COMMAND CHANNEL.
                      <Button
                        ml={1}
                        color="bad"
                        content="CUT RELAY"
                        onClick={() => act('cut_hazard')} />
                    </NoticeBox>
                  ) : null}
                  <LabeledList>
                    {comms_channels.map((ch) => (
                      <LabeledList.Item
                        key={ch.name}
                        label={ch.name}
                        color={ch.degraded ? 'bad' : (ch.rebooting ? 'average' : undefined)}>
                        <Box style={{ display: 'inline-block', width: '45%', verticalAlign: 'middle' }}>
                          <ProgressBar
                            value={ch.rebooting ? 0 : ch.integrity}
                            minValue={0}
                            maxValue={100}
                            color={ch.degraded ? 'bad' : (ch.rebooting ? 'average' : 'good')}>
                            {ch.rebooting ? 'REBOOTING' : ch.integrity + '%'}
                          </ProgressBar>
                        </Box>
                        <Button
                          inline
                          ml={1}
                          content="Reboot"
                          disabled={!authenticated || ch.rebooting || ch.integrity >= 100}
                          onClick={() => act('reboot_channel', { channel: ch.name })} />
                      </LabeledList.Item>
                    ))}
                  </LabeledList>
                </Section>
              ) : null}

              <Section title="Access" mt={1}>
                <Button icon="key" content={authenticated ? 'Log Out' : 'Log In'} onClick={() => act('sw_menu', { target: authenticated ? 0 : 1 })} />
              </Section>
            </>
          )}

          {state === STATE_MESSAGELIST && (
            <Section title="Messages" buttons={
              <Button icon="arrow-left" content="Back" onClick={() => act('sw_menu', { target: STATE_DEFAULT })} />
            }>
              {messages.length === 0 ? (
                <Box color="#6a6a70">There are no messages.</Box>
              ) : messages.map((m) => (
                <Button
                  key={m.id}
                  fluid
                  icon="envelope"
                  content={m.title}
                  onClick={() => act('viewmessage', { target: m.id })} />
              ))}
            </Section>
          )}

          {state === STATE_VIEWMESSAGE && message_current && (
            <Section title={message_current.title} buttons={
              <Button icon="arrow-left" content="Back" onClick={() => act('sw_menu', { target: STATE_MESSAGELIST })} />
            }>
              <Box mb={2} style={{ whiteSpace: 'pre-wrap' }} dangerouslySetInnerHTML={{ __html: message_current.contents }} />
              <Button icon="trash" color="red" content="Delete" disabled={!message_deletion_allowed} onClick={() => act('delmessage')} />
              {!!have_printer && <Button ml={1} icon="print" content="Print" onClick={() => act('printmessage')} />}
            </Section>
          )}

          {state === STATE_STATUSDISPLAY && (
            <Section title="Status Display" buttons={
              <Button icon="arrow-left" content="Back" onClick={() => act('sw_menu', { target: STATE_DEFAULT })} />
            }>
              <LabeledList>
                <LabeledList.Item label="General">
                  <Button content="Clear" icon="trash" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'blank' })} />
                  <Button ml={1} content="Local Time" icon="clock" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'time' })} />
                  <Button ml={1} content="Evacuation ETA" icon="ship" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'shuttle' })} />
                  <Button ml={1} content="Message" icon="gear" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'message' })} />
                </LabeledList.Item>
                <LabeledList.Item label="Line 1">
                  <Input
                    value={message_line1 || ''}
                    onInput={(e, v) => act('line1', { value: v })}
                    style={{ width: '80%' }}
                    disabled={!net_syscont} />
                </LabeledList.Item>
                <LabeledList.Item label="Line 2">
                  <Input
                    value={message_line2 || ''}
                    onInput={(e, v) => act('line2', { value: v })}
                    style={{ width: '80%' }}
                    disabled={!net_syscont} />
                </LabeledList.Item>
                <LabeledList.Item label="Alert">
                  {STATUS_IMAGES.map(([label, image]) => (
                    image === 'default'
                      ? <Button key={image} content={label} icon="image" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'image', image })} />
                      : <Button key={image} ml={0.5} content={label} icon="image" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'image', image })} />
                  ))}
                  <Button ml={0.5} content="Current Security Level" icon="exclamation" disabled={!net_syscont} onClick={() => act('setstatus', { target: 'alert' })} />
                </LabeledList.Item>
                <LabeledList.Item label="Status Border">
                  <Button content="Toggle" icon="border-all" disabled={!net_syscont} onClick={() => act('toggle_alert_border')} />
                </LabeledList.Item>
              </LabeledList>
            </Section>
          )}

          {state === STATE_ALERT_LEVEL && (
            <Section title="Security Level" buttons={
              <Button icon="arrow-left" content="Back" onClick={() => act('sw_menu', { target: STATE_DEFAULT })} />
            }>
              <Box mb={1}>CURRENT: {current_security_level_title}</Box>
              {cannot_change_security_level ? (
                <Box color="#cc2222">The self-destruct mechanism is active! Find a way to deactivate the mechanism, or evacuate.</Box>
              ) : (
                security_levels.map((lvl) => (
                  <Button
                    key={lvl.title}
                    fluid
                    mb={0.5}
                    content={lvl.title}
                    title={lvl.desc}
                    selected={lvl.title === current_security_level_title}
                    color={lvl.title === 'Delta' ? 'bad' : undefined}
                    disabled={!authenticated || !net_syscont || !net_comms || lvl.title === current_security_level_title || isAI}
                    onClick={() => act('setalert', { target: lvl.ref })} />
                ))
              )}
            </Section>
          )}
        </Box>
      </Window.Content>
    </Window>
  );
};
