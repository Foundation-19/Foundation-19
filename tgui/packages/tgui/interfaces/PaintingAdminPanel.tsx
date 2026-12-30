import { useBackend, useLocalState } from '../backend';
import { Box, Button, LabeledList, Section } from '../components';
import { Window } from '../layouts';

type PaintingAdminPanelData = {
  paintings: PaintingData[];
};

type PaintingData = {
  creation_date: Date | null;
  creation_round_id: number | null;
  creator_ckey: string;
  creator_name: string | null;
  credit_value: number;
  height: number;
  md5: string;
  medium: string | null;
  patron_ckey: string | null;
  patron_name: string | null;
  ref: string;
  tags: string[] | null;
  title: string;
  width: number;
};

export const PaintingAdminPanel = (props, context) => {
  const { act, data } = useBackend<PaintingAdminPanelData>(context);
  const [chosenPaintingRef, setChosenPaintingRef] = useLocalState<
    string | null
  >(context, 'chosenPainting', null);
  const paintings = data.paintings || [];
  const chosenPainting = paintings.find((p) => p.ref === chosenPaintingRef);
  return (
    <Window
      title="Painting Admin Panel"
      width={800}
      height={600}>
      <Window.Content scrollable>
        {chosenPainting && (
          <Section
            title="Painting Information"
            buttons={
              <Button onClick={() => setChosenPaintingRef(null)}>Close</Button>
            }>
            <LabeledList>
              <LabeledList.Item label="md5" content={chosenPainting.md5} />
              <LabeledList.Item label="title">
                <Box inline style={{ wordBreak: 'break-all' }}>
                  {chosenPainting.title}
                </Box>
                <Button
                  onClick={() => act('rename', { ref: chosenPainting.ref })}
                  icon="edit"
                />
              </LabeledList.Item>
              <LabeledList.Item
                label="creator ckey"
                content={chosenPainting.creator_ckey}
              />
              <LabeledList.Item label="creator name">
                <Box inline>{chosenPainting.creator_name}</Box>
                <Button
                  onClick={() =>
                    act('rename_author', { ref: chosenPainting.ref })
                  }
                  icon="edit"
                />
              </LabeledList.Item>
              <LabeledList.Item
                label="creation date"
                content={chosenPainting.creation_date}
              />
              <LabeledList.Item
                label="creation round id"
                content={chosenPainting.creation_round_id}
              />
              <LabeledList.Item
                label="medium"
                content={chosenPainting.medium}
              />
              <LabeledList.Item label="tags">
                {chosenPainting.tags?.map((tag) => (
                  <Button
                    key={tag}
                    color="red"
                    icon="minus-circle"
                    iconPosition="right"
                    content={tag}
                    onClick={() =>
                      act('remove_tag', { tag, ref: chosenPainting.ref })
                    }
                  />
                ))}
                <Button
                  color="green"
                  icon="plus-circle"
                  onClick={() => act('add_tag', { ref: chosenPainting.ref })}
                />
              </LabeledList.Item>
              <LabeledList.Item
                label="patron ckey"
                content={chosenPainting.patron_ckey}
              />
              <LabeledList.Item
                label="patron name"
                content={chosenPainting.patron_name}
              />
              <LabeledList.Item
                label="credit value"
                content={chosenPainting.credit_value}
              />
              <LabeledList.Item label="width" content={chosenPainting.width} />
              <LabeledList.Item
                label="height"
                content={chosenPainting.height}
              />
            </LabeledList>
            <Section title="Actions">
              <Button.Confirm
                onClick={() => {
                  setChosenPaintingRef(null);
                  act('delete', { ref: chosenPainting.ref });
                }}>
                Delete
              </Button.Confirm>
              <Button
                onClick={() => act('dumpit', { ref: chosenPainting.ref })}>
                Reset Patronage
              </Button>
            </Section>
          </Section>
        )}
        {!chosenPainting && (
          <Section title="Paintings">
            {paintings.length === 0 && (
              <Box color="label">No persistent paintings found.</Box>
            )}
            {paintings.map((painting) => (
              <Box
                key={painting.ref}
                mb={1}
                p={1}
                backgroundColor="black"
                style={{ borderBottom: '1px solid #333' }}>
                <Box inline width="40%" style={{ wordBreak: 'break-all' }}>
                  {painting.title}
                </Box>
                <Box inline width="25%" ml={2}>
                  {painting.creator_ckey}
                </Box>
                <Box inline ml={2}>
                  <Button onClick={() => setChosenPaintingRef(painting.ref)}>
                    Edit
                  </Button>
                </Box>
              </Box>
            ))}
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
