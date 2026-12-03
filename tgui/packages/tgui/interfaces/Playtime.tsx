import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section, Stack } from '../components';
import { Window } from '../layouts';

type PlaytimeRow = {
  name: string;
  minutes: number;
  hours: number;
};

type PlaytimeData = {
  error?: string;
  categories?: PlaytimeRow[];
  jobs?: PlaytimeRow[];
  total_minutes?: number;
};

const fmt = (minutes: number) => {
  const m = Math.round(minutes || 0);
  if (m < 60) {
    return `${m}m`;
  }
  return `${Math.round(m / 60)}h ${m % 60}m`;
};

export const Playtime = (props, context) => {
  const { act, data } = useBackend<PlaytimeData>(context);
  const { error, categories = [], jobs = [], total_minutes = 0 } = data;
  return (
    <Window width={420} height={560}>
      <Window.Content scrollable>
        {!!error && <NoticeBox danger>{error}</NoticeBox>}
        {(!error) && (
          <Stack fill vertical>
            <Stack.Item>
              <Section
                title="Total Living Time"
                buttons={
                  <Button icon="sync" onClick={() => act('refresh')}>
                    Refresh
                  </Button>
                }
              >
                <Box bold fontSize={1.4}>
                  {fmt(total_minutes)}
                </Box>
              </Section>
            </Stack.Item>
            <Stack.Item>
              <Section title="Categories">
                {categories.length === 0 && (
                  <Box color="label">No tracked categories yet.</Box>
                )}
                {categories.length > 0 && (
                  <LabeledList>
                    {categories.map((row) => (
                      <LabeledList.Item key={row.name} label={row.name}>
                        {fmt(row.minutes)}
                      </LabeledList.Item>
                    ))}
                  </LabeledList>
                )}
              </Section>
            </Stack.Item>
            <Stack.Item grow>
              <Section title="Jobs" fill>
                {jobs.length === 0 && (
                  <Box color="label">No job playtime tracked yet.</Box>
                )}
                {jobs.length > 0 && (
                  <LabeledList>
                    {jobs.map((row) => (
                      <LabeledList.Item key={row.name} label={row.name}>
                        {fmt(row.minutes)}
                      </LabeledList.Item>
                    ))}
                  </LabeledList>
                )}
              </Section>
            </Stack.Item>
          </Stack>
        )}
      </Window.Content>
    </Window>
  );
};
