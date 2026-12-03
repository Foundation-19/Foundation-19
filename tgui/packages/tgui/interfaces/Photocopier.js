import { useBackend, useLocalState } from '../backend';
import { Button, Box, Dropdown, Flex, ProgressBar, Section, LabeledList, Input } from '../components';
import { Window } from '../layouts';

const C = {
  bg: '#0a0a0c',
  panel: '#111114',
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

export const Photocopier = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    has_item,
    item_name,
    copies = 1,
    max_copies = 10,
    toner = 0,
    max_toner = 60,
    can_copy,
    is_silicon,
    blanks = [],
    blank_categories = [],
    blank_category,
    forms_exist = true,
    typed_forms = [],
  } = data;
  const [blankFilter, setBlankFilter] = useLocalState(context, 'blank_filter', '');

  const visibleBlanks = blanks.filter((b) => {
    if (blank_category && b.category !== blank_category) {
      return false;
    }
    if (blankFilter) {
      const hay = (b.code + ' ' + b.name).toLowerCase();
      if (!hay.includes(blankFilter.toLowerCase())) {
        return false;
      }
    }
    return true;
  });

  return (
    <Window theme="scp_terminal" width={420} height={720}>
      <Window.Content scrollable>
        <Box style={{ background: C.bg, fontFamily: C.mono, fontSize: '12px', color: C.text, minHeight: '100%', padding: '10px' }}>
          <Box style={{ borderBottom: `2px solid ${C.borderRed}`, paddingBottom: '6px', marginBottom: '10px' }}>
            <Box style={{ color: C.amber, letterSpacing: '0.15em', fontWeight: 'bold' }}>PHOTOCOPIER — DOCUMENT REPRODUCTION UNIT</Box>
            <Box style={{ color: C.textDim, fontSize: '9px', letterSpacing: '0.1em' }}>SCiPNET OFFICE HARDWARE v2.3</Box>
          </Box>

          <Section title="Document Feed" style={term({ border: `1px solid ${C.border}` })}>
            {has_item ? (
              <LabeledList>
                <LabeledList.Item label="Loaded">
                  <Box style={{ color: C.text }}>{item_name}</Box>
                </LabeledList.Item>
                <LabeledList.Item label="Controls">
                  <Flex mt={1}>
                    <Flex.Item mr={1}>
                      <Button
                        icon="eject"
                        content="Remove"
                        onClick={() => act('remove')} />
                    </Flex.Item>
                    <Flex.Item mr={1}>
                      <Button
                        icon="minus"
                        content="-"
                        disabled={copies <= 1}
                        onClick={() => act('min')} />
                    </Flex.Item>
                    <Flex.Item mr={1}>
                      <Button content={copies} onClick={() => act('copy')} color={can_copy ? 'good' : undefined} disabled={!can_copy} />
                    </Flex.Item>
                    <Flex.Item mr={1}>
                      <Button
                        icon="plus"
                        content="+"
                        disabled={copies >= max_copies}
                        onClick={() => act('add')} />
                    </Flex.Item>
                  </Flex>
                </LabeledList.Item>
                <LabeledList.Item label="Copy">
                  <Button
                    icon="copy"
                    content={can_copy ? `Run ${copies} cop${copies === 1 ? 'y' : 'ies'}` : 'Out of toner'}
                    color={can_copy ? 'good' : 'bad'}
                    disabled={!can_copy}
                    onClick={() => act('copy')} />
                </LabeledList.Item>
              </LabeledList>
            ) : (
              <Box style={term({ color: C.textDim })}>Please insert something to copy.</Box>
            )}
          </Section>

          {is_silicon && (
            <Section title="Silicon Access">
              <Button
                icon="camera"
                content="Print photo from database"
                disabled={toner < 5}
                onClick={() => act('aipic')} />
            </Section>
          )}

          {forms_exist && blank_categories.length > 0 && (
            <Section
              title="Form Blanks"
              style={term({ border: `1px solid ${C.border}`, marginTop: '8px' })}>
              <Box style={term({ color: C.textDim, fontSize: '10px', marginBottom: '6px' })}>
                DEPARTMENT FORMS — 1 TONER UNIT EACH
              </Box>
              <Dropdown
                width="100%"
                selected={blank_category}
                options={blank_categories}
                onSelected={(value) => act('choose_blank_category', { category: value })}
                style={term({ fontSize: '11px' })} />
              <Box mt={1} mb={1}>
                <Input
                  fluid
                  placeholder="Filter forms..."
                  value={blankFilter}
                  onInput={(e, v) => setBlankFilter(v)}
                  style={term({ fontSize: '11px' })} />
              </Box>
              <Box>
                {visibleBlanks.map((b) => (
                  <Box key={b.code} mb={1}>
                    <Button
                      fluid
                      disabled={toner <= 0}
                      onClick={() => act('print_blank', { code: b.code })}
                      style={term({ fontSize: '11px', textAlign: 'left' })}>
                      <Box style={{ color: C.amber }}>{b.code}</Box>
                      <Box style={{ color: C.textDim, fontSize: '9px' }}>{b.name}</Box>
                    </Button>
                  </Box>
                ))}
                {visibleBlanks.length === 0 && (
                  <Box style={term({ color: C.textDim, textAlign: 'center' })}>
                    No forms match this category/filter.
                  </Box>
                )}
              </Box>
            </Section>
          )}

          {typed_forms.length > 0 && (
            <Section
              title="Document Templates"
              style={term({ border: `1px solid ${C.border}`, marginTop: '8px' })}>
              <Box style={term({ color: C.textDim, fontSize: '10px', marginBottom: '6px' })}>
                PRE-FORMATTED DOCUMENTS — 1 TONER UNIT EACH
              </Box>
              <Box>
                {typed_forms.map((f) => (
                  <Box key={f.name} mb={1}>
                    <Button
                      fluid
                      disabled={toner <= 0}
                      onClick={() => act('print_typed_form', { name: f.name })}
                      style={term({ fontSize: '11px', textAlign: 'left' })}>
                      {f.name}
                    </Button>
                  </Box>
                ))}
              </Box>
            </Section>
          )}

          <Section title="Toner" style={term({ border: `1px solid ${C.border}` })}>
            <ProgressBar
              value={toner}
              minValue={0}
              maxValue={max_toner}
              ranges={{
                good: [40, 60],
                average: [16, 40],
                bad: [0, 16],
              }}>
              {toner} / {max_toner} units
            </ProgressBar>
            {toner === 0 ? (
              <Box style={term({ color: '#cc2222', marginTop: '6px' })}>
                TONER DEPLETED — INSERT NEW CARTRIDGE
              </Box>
            ) : null}
          </Section>
        </Box>
      </Window.Content>
    </Window>
  );
};
