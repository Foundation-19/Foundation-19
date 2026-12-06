import { useBackend } from '../backend';
import { Box, Button, NoticeBox, Section, Table } from '../components';
import { Window } from '../layouts';

export const SeedStorage = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    piles,
    show_stats,
    show_temperature,
    show_light,
    show_soil,
    show_pressure,
  } = data;

  return (
    <Window width={840} height={540} resizable>
      <Window.Content scrollable>
        {!piles || !piles.length ? (
          <NoticeBox info>Seed storage is empty.</NoticeBox>
        ) : (
          <Section>
            <Table>
              <Table.Row header>
                <Table.Cell>Amount</Table.Cell>
                <Table.Cell>Name</Table.Cell>
                <Table.Cell>Variety</Table.Cell>
                {show_stats && <Table.Cell>E</Table.Cell>}
                {show_stats && <Table.Cell>Y</Table.Cell>}
                {show_stats && <Table.Cell>M</Table.Cell>}
                {show_stats && <Table.Cell>Pr</Table.Cell>}
                {show_stats && <Table.Cell>Pt</Table.Cell>}
                {show_stats && <Table.Cell>Harvest</Table.Cell>}
                {show_temperature && <Table.Cell>Temp</Table.Cell>}
                {show_light && <Table.Cell>Light</Table.Cell>}
                {show_soil && <Table.Cell>Nutri</Table.Cell>}
                {show_soil && <Table.Cell>Water</Table.Cell>}
                <Table.Cell>Notes</Table.Cell>
                <Table.Cell />
              </Table.Row>
              {piles.map((pile) => (
                <Table.Row key={pile.id} className="candystripe">
                  <Table.Cell bold>{pile.amount}</Table.Cell>
                  <Table.Cell>{pile.name}</Table.Cell>
                  <Table.Cell color="label">#{pile.variety}</Table.Cell>
                  {show_stats && (
                    <Table.Cell collapsing>
                      <Box textAlign="center" width="300px">
                        {pile.stats[0]} / {pile.stats[1]} / {pile.stats[2]} /{' '}
                        {pile.stats[3]} / {pile.stats[4]} — {pile.stats[5]}
                      </Box>
                    </Table.Cell>
                  )}
                  {show_temperature && <Table.Cell>{pile.temp}</Table.Cell>}
                  {show_light && <Table.Cell>{pile.light}</Table.Cell>}
                  {show_soil && <Table.Cell>{pile.nutri}</Table.Cell>}
                  {show_soil && <Table.Cell>{pile.water}</Table.Cell>}
                  <Table.Cell color="label">{pile.notes}</Table.Cell>
                  <Table.Cell collapsing>
                    <Button
                      content="Vend"
                      onClick={() => act('vend', { id: pile.id })} />
                    <Button
                      color="red"
                      content="Purge"
                      onClick={() => act('purge', { id: pile.id })} />
                  </Table.Cell>
                </Table.Row>
              ))}
            </Table>
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
