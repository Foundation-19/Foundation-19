import { useBackend } from '../backend';
import { Box, Button, Flex, Section } from '../components';
import { Window } from '../layouts';

type MulticamViewport = {
  id: number;
  x: number;
  y: number;
  z: number;
  width: number;
  height: number;
  area: string;
  signal: number;
  image?: string | null;
  can_shrink: number;
  can_grow: number;
};

type MulticamData = {
  multicam_allowed?: number;
  max_viewports?: number;
  can_add?: number;
  viewports?: MulticamViewport[];
};

const C = {
  bg: '#08080a',
  panel: '#0c0c10',
  border: '#1e1e24',
  borderRed: '#6b0000',
  green: '#44ff44',
  red: '#cc2222',
  amber: '#d4a017',
  text: '#b0b0b0',
  textBright: '#e0e0e8',
  textDim: '#555560',
  mono: '"Consolas", "Courier New", "Lucida Console", monospace',
};

export const AiMulticam = (props, context) => {
  const { act, data } = useBackend<MulticamData>(context);
  const viewports = Array.isArray(data.viewports) ? data.viewports : [];
  const maxViewports = data.max_viewports || 6;
  const canAdd = !!data.can_add;
  return (
    <Window theme="scp_terminal" width={780} height={680}>
      <Window.Content scrollable>
        <Box
          style={{
            background: C.bg,
            minHeight: '100%',
            fontFamily: C.mono,
            color: C.text,
          }}>
          <Box
            style={{
              borderBottom: '2px solid ' + C.borderRed,
              padding: '10px 14px 8px',
              background: 'linear-gradient(180deg, #0e0000 0%, #08080a 100%)',
            }}>
            <Box
              style={{
                fontSize: '14px',
                fontWeight: 'bold',
                color: C.amber,
                letterSpacing: '0.18em',
              }}>
              A.I.C. MULTICAMERA ARRAY
            </Box>
            <Box
              style={{
                fontSize: '11px',
                color: C.textDim,
                letterSpacing: '0.12em',
                marginTop: '2px',
              }}>
              {viewports.length} / {maxViewports} FEEDS ACTIVE
            </Box>
            <Box mt={1}>
              <Button
                icon="plus"
                content="NEW FEED"
                disabled={!canAdd}
                onClick={() => act('add_viewport')}
                style={{
                  fontFamily: C.mono,
                  fontSize: '10px',
                  letterSpacing: '0.1em',
                  border: '1px solid ' + C.borderRed,
                  borderRadius: 0,
                  color: C.textBright,
                  background: 'rgba(139,0,0,0.2)',
                  padding: '3px 10px',
                }}
              />
              <Button
                ml={1}
                icon="sync"
                content="REFRESH ALL"
                disabled={!viewports.length}
                onClick={() => act('refresh_all')}
                style={{
                  fontFamily: C.mono,
                  fontSize: '10px',
                  letterSpacing: '0.1em',
                  border: '1px solid ' + C.borderRed,
                  borderRadius: 0,
                  color: C.textBright,
                  background: 'rgba(139,0,0,0.2)',
                  padding: '3px 10px',
                }}
              />
            </Box>
          </Box>
          {viewports.length === 0 ? (
            <Section title="CAMERA FEEDS" style={{ background: 'transparent', margin: '14px' }}>
              <Box style={{ color: C.textDim, fontStyle: 'italic', fontSize: '11px' }}>
                No camera feeds assigned. Select NEW FEED to snapshot your current eye position.
              </Box>
            </Section>
          ) : (
            <Box
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fill, minmax(320px, 1fr))',
                gap: '10px',
                padding: '14px',
              }}>
              {viewports.map((vp, index) => {
                const hasSignal = !!vp.signal;
                const hasImage = !!vp.image;
                return (
                  <Box
                    key={vp.id}
                    style={{
                      border: '1px solid ' + C.border,
                      background: C.panel,
                      padding: '8px',
                    }}>
                    <Flex align="flex-start" justify="space-between">
                      <Flex.Item>
                        <Box
                          style={{
                            color: C.amber,
                            fontSize: '11px',
                            fontWeight: 'bold',
                            letterSpacing: '0.08em',
                          }}>
                          FEED {index + 1}: {(vp.area || 'UNKNOWN').toUpperCase()}
                        </Box>
                        <Box style={{ color: C.textDim, fontSize: '10px' }}>
                          POS ({vp.x}, {vp.y}, {vp.z}) // {vp.width}x{vp.height}
                        </Box>
                      </Flex.Item>
                      <Flex.Item>
                        <Box
                          style={{
                            color: hasSignal ? C.green : C.red,
                            fontSize: '10px',
                            letterSpacing: '0.1em',
                          }}>
                          {hasSignal ? 'SIGNAL' : 'NO COVERAGE'}
                        </Box>
                      </Flex.Item>
                    </Flex>
                    <Box
                      style={{
                        position: 'relative',
                        marginTop: '6px',
                        marginBottom: '6px',
                        border: '1px solid ' + C.border,
                        background: '#000',
                        minHeight: hasImage ? 0 : '120px',
                      }}>
                      {hasImage ? (
                        <img
                          src={'data:image/png;base64,' + vp.image}
                          alt={'Feed ' + vp.id}
                          style={{
                            display: 'block',
                            width: '100%',
                            height: 'auto',
                            imageRendering: 'pixelated',
                          }}
                        />
                      ) : (
                        <Box
                          style={{
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            minHeight: '120px',
                            color: C.textDim,
                            fontSize: '10px',
                            letterSpacing: '0.12em',
                          }}>
                          ACQUIRING FEED...
                        </Box>
                      )}
                      {hasImage && !hasSignal && (
                        <Box
                          style={{
                            position: 'absolute',
                            top: 0,
                            left: 0,
                            right: 0,
                            bottom: 0,
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            background: 'rgba(0,0,0,0.55)',
                            color: C.red,
                            fontSize: '10px',
                            letterSpacing: '0.12em',
                          }}>
                          NO CAMERA COVERAGE
                        </Box>
                      )}
                    </Box>
                    <Flex wrap spacing={0.5}>
                      <Flex.Item>
                        <Button
                          content="JUMP"
                          onClick={() => act('jump_viewport', { id: vp.id })}
                        />
                      </Flex.Item>
                      <Flex.Item>
                        <Button
                          content="RETARGET"
                          onClick={() => act('retarget_viewport', { id: vp.id })}
                        />
                      </Flex.Item>
                      <Flex.Item>
                        <Button
                          icon="minus"
                          disabled={!vp.can_shrink}
                          onClick={() => act('resize_viewport', { id: vp.id, delta: -1 })}
                        />
                      </Flex.Item>
                      <Flex.Item>
                        <Button
                          icon="plus"
                          disabled={!vp.can_grow}
                          onClick={() => act('resize_viewport', { id: vp.id, delta: 1 })}
                        />
                      </Flex.Item>
                      <Flex.Item>
                        <Button
                          content="REFRESH"
                          onClick={() => act('refresh_viewport', { id: vp.id })}
                        />
                      </Flex.Item>
                      <Flex.Item>
                        <Button
                          color="bad"
                          icon="times"
                          onClick={() => act('close_viewport', { id: vp.id })}
                        />
                      </Flex.Item>
                    </Flex>
                  </Box>
                );
              })}
            </Box>
          )}
          <Box
            style={{
              borderTop: '1px solid ' + C.border,
              padding: '4px 14px',
              background: C.panel,
              color: C.textDim,
              fontSize: '10px',
              letterSpacing: '0.1em',
            }}>
            SCP FOUNDATION | A.I.C. SURVEILLANCE | FEEDS REFRESH IN ROTATION | JUMP MOVES EYE TO FEED
          </Box>
        </Box>
      </Window.Content>
    </Window>
  );
};
