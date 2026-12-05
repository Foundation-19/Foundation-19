import { useBackend, useLocalState } from '../backend';
import { Box, Button, Flex, LabeledList, ProgressBar, Section, Tabs } from '../components';
import { Window } from '../layouts';
import { LatheQueue, matchesSearch, RecipeRow, RecipeSearch } from './common/LatheHelpers';

export const RoboticsFabricator = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    current,
    queue,
    buildable,
    category,
    categories,
    manufacturers,
    manufacturer,
    materials,
    maxres,
    sync,
    builtperc,
    busy,
    paused,
    max_queue,
  } = data;

  const [selectedCategory, setSelectedCategory] = useLocalState(context, 'selectedCategory', category);
  const [search, setSearch] = useLocalState(context, 'exofab_search', '');
  // A search looks through every category, so you don't have to know where a part lives.
  // Designs come once in static data; what's missing is worked out here from the
  // live material counts (same test as the server's can_build: stored <= cost).
  const stored = {};
  for (const mat of materials || []) {
    stored[mat.mat] = mat.amt;
  }
  const shown = (buildable || [])
    .filter(d => (search
      ? matchesSearch(d.name, search)
      : d.category === selectedCategory))
    .map(d => ({
      ...d,
      cost_list: (d.cost_list || []).map(item => ({ ...item, missing: (stored[item.name] || 0) <= item.amount })),
    }));

  return (
    <Window width={800} height={600} resizable>
      <Window.Content scrollable>
        <Flex direction="row" wrap="wrap" m={-0.5}>
          <Flex.Item basis="60%" grow={1} m={0.5}>
            <Section title="Exosuit Fabricator">
              {current && (
                <LabeledList>
                  <LabeledList.Item label="Building">
                    {current}
                  </LabeledList.Item>
                  <LabeledList.Item label="Progress">
                    <ProgressBar value={builtperc / 100} content={builtperc + "%"} />
                  </LabeledList.Item>
                </LabeledList>
              )}
              {!current && (
                <Box color="label">No item being built.</Box>
              )}
              <Box mt={1}>
                <Button
                  icon="sync"
                  content="Sync Research"
                  onClick={() => act('sync')} />
              </Box>
              {sync && (
                <Box mt={1} color="label">{sync}</Box>
              )}
            </Section>
            <LatheQueue
              stateKey="exofab"
              current={current}
              currentLabel={!busy ? 'Waiting' : null}
              progress={busy && builtperc !== undefined ? `${builtperc}%` : null}
              onRemoveCurrent={current && !busy ? () => act('remove', { remove: 1 }) : null}
              items={(queue || []).map((name, i) => ({ name, onRemove: () => act('remove', { remove: i + 2 }) }))}
              paused={paused}
              max={max_queue}
              onTogglePause={() => act('pause')}
              onClear={() => act('clear_queue')} />
          </Flex.Item>
          <Flex.Item basis="35%" grow={1} m={0.5}>
            <Section title="Materials">
              {materials && materials.map((mat, i) => (
                <Box key={i} mb={1}>
                  <Flex align="center" justify="space-between">
                    <Flex.Item grow={1}>
                      {mat.mat}: {mat.amt}
                    </Flex.Item>
                    <Flex.Item>
                      <Button
                        icon="eject"
                        content="Eject"
                        disabled={mat.amt <= 0}
                        onClick={() => act('eject', {
                          eject: mat.mat,
                          amount: 50,
                        })} />
                      <Button
                        icon="eject"
                        content="All"
                        disabled={mat.amt <= 0}
                        onClick={() => act('eject', {
                          eject: mat.mat,
                          amount: -1,
                        })} />
                    </Flex.Item>
                  </Flex>
                </Box>
              ))}
            </Section>
            {manufacturers && (
              <Section title="Manufacturer">
                {manufacturers.map((m, i) => (
                  <Button
                    key={i}
                    content={m.company}
                    selected={manufacturer === m.id}
                    onClick={() => act('manufacturer', { manufacturer: m.id })} />
                ))}
              </Section>
            )}
          </Flex.Item>
        </Flex>
        <Section title="Designs">
          <Tabs>
            {categories && categories.map((cat, i) => (
              <Tabs.Tab
                key={i}
                selected={!search && selectedCategory === cat}
                onClick={() => {
                  setSelectedCategory(cat);
                  setSearch('');
                  act('category', { category: cat });
                }}>
                {cat}
              </Tabs.Tab>
            ))}
          </Tabs>
          <RecipeSearch value={search} onChange={setSearch} />
          {shown.length === 0 && (
            <Box color="label">{search ? 'No designs match.' : 'No designs in this category.'}</Box>
          )}
          {shown.map(design => (
            <RecipeRow
              key={design.id}
              name={design.name}
              note={search ? `(${design.category})` : null}
              canBuild={!(design.cost_list || []).some(item => item.missing)}
              costItems={design.cost_list}
              costText={design.resourses}
              extra={<Box inline ml={0.5}>| {design.time}</Box>}
              onBuild={amount => act('build', { build: design.id, amount })} />
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
