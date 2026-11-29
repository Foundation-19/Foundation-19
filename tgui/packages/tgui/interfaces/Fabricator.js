import { useBackend, useLocalState } from '../backend';
import { Box, Button, LabeledList, Section, ProgressBar } from '../components';
import { Window } from '../layouts';
import { LatheQueue, matchesSearch, RecipeRow, RecipeSearch } from './common/LatheHelpers';

export const Fabricator = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    functional,
    material_storage,
    current_build,
    build_queue,
    build_options,
    paused,
    max_queue,
  } = data;
  const [search, setSearch] = useLocalState(context, 'fabricator_search', '');
  // Recipes come once in static data; what's missing is worked out here from the
  // live material counts, so updates only carry materials and the queue.
  const stored = {};
  for (const mat of material_storage || []) {
    stored[mat.eject_key] = mat.stored;
  }
  const options = (build_options || [])
    .filter(option => matchesSearch(option.name, search))
    .map(option => {
      const costList = (option.cost_list || []).map(item => ({
        ...item,
        missing: (stored[item.name] || 0) < item.amount,
      }));
      return { ...option, cost_list: costList, unavailable: costList.some(item => item.missing) };
    });
  // Stacks come out as one pile, so the pile size is part of the order's name.
  const orderName = order => (order.multiplier > 1 ? `${order.name} (${order.multiplier})` : order.name);
  const queueItems = (build_queue || [])
    .filter(order => !!order.reference)
    .map(order => ({
      name: orderName(order),
      onRemove: () => act('cancel', { reference: order.reference }),
    }));
  const building = current_build && current_build.multiplier !== '-';
  return (
    <Window width={560} height={600} resizable>
      <Window.Content scrollable>
        {!functional && <Box color="bad">Fabricator is non-functional.</Box>}
        {!!functional && (
          <>
            <Section title="Materials">
              <LabeledList>
                {(material_storage || []).map(mat => (
                  <LabeledList.Item key={mat.name} label={mat.name}>
                    <ProgressBar value={mat.stored / mat.max}>
                      {mat.stored} / {mat.max}
                    </ProgressBar>
                    <Button ml={1} content={mat.eject_label} onClick={() => act('eject', { eject_key: mat.eject_key })} />
                  </LabeledList.Item>
                ))}
              </LabeledList>
            </Section>
            <LatheQueue
              stateKey="fabricator"
              current={building ? orderName(current_build) : null}
              progress={building ? current_build.progress : null}
              items={queueItems}
              paused={paused}
              max={max_queue}
              onTogglePause={() => act('pause')}
              onClear={() => act('clear_queue')} />
            <Section title="Build Options">
              <RecipeSearch value={search} onChange={setSearch} />
              {options.length === 0 && <Box color="label">No recipes match.</Box>}
              {options.map(option => (
                <RecipeRow
                  key={option.reference}
                  name={option.name}
                  canBuild={!option.unavailable}
                  costItems={option.cost_list}
                  costText={option.cost}
                  onBuild={amount => act('build', { reference: option.reference, amount })} />
              ))}
            </Section>
          </>
        )}
      </Window.Content>
    </Window>
  );
};
