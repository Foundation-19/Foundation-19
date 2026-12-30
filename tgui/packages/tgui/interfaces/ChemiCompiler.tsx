import { useBackend, useLocalState } from '../backend';
import { Button, Section, Stack, TextArea } from '../components';
import { Window } from '../layouts';

type ChemiCompilerButton = {
  button: boolean;
  cbf: boolean;
};

type ChemiCompilerData = {
  reservoirs: (string | null)[];
  buttons: ChemiCompilerButton[];
  inputValue: string;
  loadTimestamp: number;
  sx: number | string;
  tx: number | string;
  ax: number | string;
};

const SIDEBAR_WIDTH = 18;

export const ChemiCompiler = (props, context) => {
  const { act, data } = useBackend<ChemiCompilerData>(context);
  const inputKey = `chemicompiler_input_${data.loadTimestamp || 0}`;
  const [localInput, setLocalInput] = useLocalState<string>(
    context,
    inputKey,
    data.inputValue || ''
  );
  const reservoirs = data.reservoirs || [];
  const buttons = data.buttons || [];

  return (
    <Window
      title="ChemiCompiler"
      width={620}
      height={520}>
      <Window.Content>
        <Stack fill>
          <Stack.Item grow>
            <Section fill>
              <TextArea
                fluid
                value={localInput}
                height="100%"
                fontFamily="Consolas, monospace"
                fontSize="13px"
                onInput={(e, value) => {
                  setLocalInput(value);
                  act('updateInputValue', { value });
                }}
              />
            </Section>
          </Stack.Item>
          <Stack.Item basis={SIDEBAR_WIDTH} textAlign="center">
            <Section title="Reservoirs">
              <Stack wrap justify="center">
                {reservoirs.map((reservoir, index) => (
                  <Stack.Item key={index} m={0.2}>
                    <Button
                      onClick={() => act('reservoir', { index })}
                      width={8}
                      ellipsis>
                      {reservoir || `None (${index + 1})`}
                    </Button>
                  </Stack.Item>
                ))}
              </Stack>
            </Section>
            <Section title="Memory">
              <Stack justify="space-around">
                <Stack.Item grow>sx: {data.sx}</Stack.Item>
                <Stack.Item grow>tx: {data.tx}</Stack.Item>
                <Stack.Item grow>ax: {data.ax}</Stack.Item>
              </Stack>
              <Stack wrap justify="space-around" mt={1}>
                {buttons.map((button, index) => (
                  <Stack.Item key={index} m={0.2}>
                    <Button
                      onClick={() => act('save', { index })}
                      color="blue"
                      content="S"
                    />
                    <Button
                      onClick={() => act('load', { index })}
                      color="yellow"
                      disabled={!button.button}
                      content="L"
                    />
                    <Button
                      onClick={() => act('run', { index })}
                      color="green"
                      disabled={!button.cbf}
                      content="R"
                    />
                  </Stack.Item>
                ))}
              </Stack>
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
