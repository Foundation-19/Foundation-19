import { useBackend, useLocalState } from '../backend';
import { Box, Button, Dropdown, Input, Section, TextArea } from '../components';
import { Window } from '../layouts';

const C = {
  bg: '#0a0a0c',
  border: '#2a2a30',
  borderRed: '#6b0000',
  amber: '#c2960e',
  text: '#c8c8c8',
  textDim: '#7a7a80',
  mono: 'Consolas, monospace',
};

const term = (extra) => ({
  fontFamily: C.mono,
  ...extra,
});

export const CommandReport = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    command_name,
    custom_name,
    command_name_presets = [],
    report_content,
    played_sound,
    announcer_sounds = [],
    announce_contents,
  } = data;
  const [soundFilter, setSoundFilter] = useLocalState(context, 'sound_filter', '');

  return (
    <Window theme="scp_terminal" width={340} height={520}>
      <Window.Content scrollable>
        <Box style={{ background: C.bg, fontFamily: C.mono, fontSize: '12px', color: C.text, minHeight: '100%', padding: '10px' }}>
          <Box style={{ borderBottom: `2px solid ${C.borderRed}`, paddingBottom: '6px', marginBottom: '10px' }}>
            <Box style={{ color: C.amber, letterSpacing: '0.15em', fontWeight: 'bold' }}>COMMAND BROADCAST CONSOLE</Box>
            <Box style={{ color: C.textDim, fontSize: '9px', letterSpacing: '0.1em' }}>PRIORITY TRANSMISSION COMPOSER</Box>
          </Box>

          <Section
            title="Sender Identity"
            style={term({ border: `1px solid ${C.border}` })}>
            <Dropdown
              width="100%"
              selected={command_name}
              options={command_name_presets}
              onSelected={(value) => act('update_command_name', { updated_name: value })}
              style={term({ fontSize: '11px' })} />
            {!!custom_name && (
              <Box mt={1}>
                <Input
                  width="100%"
                  value={command_name === 'Custom Sender Name' ? '' : command_name}
                  placeholder="Enter sender name..."
                  onChange={(e, value) =>
                    act('update_command_name', {
                      updated_name: value || 'Custom Sender Name',
                    })}
                  style={term({ fontSize: '11px' })} />
              </Box>
            )}
          </Section>

          <Section
            title="Announcement Sound"
            style={term({ border: `1px solid ${C.border}`, marginTop: '8px' })}>
            <Box mb={1}>
              <Input
                fluid
                placeholder="Filter sounds..."
                value={soundFilter}
                onInput={(e, v) => setSoundFilter(v)}
                style={term({ fontSize: '11px' })} />
            </Box>
            <Box maxHeight="120px" overflowY="auto">
              {announcer_sounds
                .filter((s) => !soundFilter || s.toLowerCase().includes(soundFilter.toLowerCase()))
                .map((s) => (
                  <Button
                    key={s}
                    fluid
                    content={s}
                    color={s === played_sound ? 'good' : undefined}
                    onClick={() => act('set_report_sound', { picked_sound: s })}
                    style={term({ fontSize: '10px', textAlign: 'left' })} />
                ))}
            </Box>
          </Section>

          <Section
            title="Report Text"
            style={term({ border: `1px solid ${C.border}`, marginTop: '8px' })}>
            <TextArea
              height="180px"
              mb={1}
              value={report_content}
              onChange={(e, value) => act('update_report_contents', { updated_contents: value })}
              style={term({ fontSize: '11px' })} />
            <Button.Checkbox
              fluid
              checked={announce_contents}
              onClick={() => act('toggle_announce')}
              style={term({ fontSize: '11px' })}>
              {announce_contents
                ? 'Crew hears full contents'
                : 'Classified — consoles only'}
            </Button.Checkbox>
            <Button.Confirm
              fluid
              icon="satellite-dish"
              color="good"
              textAlign="center"
              content="Transmit Report"
              disabled={!report_content}
              onClick={() => act('submit_report')}
              style={term({ marginTop: '6px' })} />
          </Section>
        </Box>
      </Window.Content>
    </Window>
  );
};
