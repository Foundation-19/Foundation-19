import { useLocalState } from '../../backend';
import { Box, Button, Icon, Input, Section } from '../../components';

/**
 * A recipe's ingredients, with the ones the machine is short of in red.
 * `items` is a list of { name, amount, missing } from the server; falls back
 * to the plain cost string when a machine doesn't send the breakdown.
 */
export const CostList = (props) => {
  const { items, fallback } = props;
  if (!items || !items.length) {
    return <Box inline color="label">{fallback}</Box>;
  }
  return (
    <Box inline color="label">
      {items.map((item, i) => (
        <span key={item.name}>
          {i > 0 && ', '}
          {item.missing ? (
            <span className="LatheCost--missing" style={{ color: '#d33', fontWeight: 'bold' }}>
              {item.amount} {item.name}
            </span>
          ) : `${item.amount} ${item.name}`}
        </span>
      ))}
    </Box>
  );
};

/** Search field for recipe lists. */
export const RecipeSearch = (props) => {
  const { value, onChange } = props;
  return (
    <Box mb={1} style={{ display: 'flex', alignItems: 'center' }}>
      <Icon name="search" mr={1} color="label" />
      <Input
        fluid
        placeholder="Search recipes..."
        value={value}
        onInput={(e, v) => onChange(v)}
        style={{ flex: '1 1 0' }} />
      {!!value && (
        <Button ml={1} icon="times" tooltip="Clear search" onClick={() => onChange('')} />
      )}
    </Box>
  );
};

/** Case-insensitive name match; an empty search matches everything. */
export const matchesSearch = (name, search) =>
  !search || String(name).toLowerCase().includes(search.trim().toLowerCase());

/**
 * Navigation buttons (back / sub-menus) stand apart from the recipe buttons.
 * The LatheNav class is styled in the terminal theme; `color` covers the others.
 */
export const NavButton = (props) => {
  const { className, ...rest } = props;
  return <Button color="average" className={className ? `LatheNav ${className}` : 'LatheNav'} {...rest} />;
};

export const BackButton = (props) => (
  <NavButton icon="arrow-left" {...props} />
);

/** Bulk order buttons next to a recipe: queue 5, 10 or 25 at once. */
export const BUILD_AMOUNTS = [5, 10, 25];

export const AmountButtons = (props) => {
  const { onBuild, disabled } = props;
  return (
    <>
      {BUILD_AMOUNTS.map((amount) => (
        <Button
          key={amount}
          ml={0.5}
          content={`${amount}x`}
          disabled={disabled}
          tooltip={`Queue ${amount}`}
          onClick={() => onBuild(amount)} />
      ))}
    </>
  );
};

// Rows shown before a long queue folds away behind a "show all" toggle.
const QUEUE_FOLD_AT = 5;

/**
 * Build queue with pause/resume. Back-to-back copies of the same item collapse
 * into one "x N" row (its remove button takes one off the end), and a long
 * queue folds after a few rows unless expanded.
 *
 * items: [{ name, count?, onRemove? }] in queue order, excluding the item
 * currently being built, which goes in `current`.
 */
export const LatheQueue = (props, context) => {
  const { stateKey, current, currentLabel, progress, onRemoveCurrent, items, paused, onTogglePause, max } = props;
  const [expanded, setExpanded] = useLocalState(context, `${stateKey}_queue_expanded`, false);
  const groups = [];
  for (const item of items || []) {
    const last = groups[groups.length - 1];
    if (last && last.name === item.name) {
      last.count += item.count || 1;
      last.onRemove = item.onRemove || last.onRemove;
    } else {
      groups.push({ ...item, count: item.count || 1 });
    }
  }
  const total = (items || []).length + (current ? 1 : 0);
  const folded = !expanded && groups.length > QUEUE_FOLD_AT;
  const shown = folded ? groups.slice(0, QUEUE_FOLD_AT) : groups;
  const hiddenCount = groups.slice(QUEUE_FOLD_AT).reduce((n, g) => n + g.count, 0);
  return (
    <Section
      title={`Queue (${total}${max ? `/${max}` : ''})`}
      buttons={(
        <Button
          icon={paused ? 'play' : 'pause'}
          color={paused ? 'good' : undefined}
          selected={!!paused}
          content={paused ? 'Resume' : 'Pause'}
          onClick={() => onTogglePause()} />
      )}>
      {!!paused && <Box color="average" mb={0.5}>Paused. The queue is held until you resume.</Box>}
      {current ? (
        <Box mb={0.5} style={{ display: 'flex', alignItems: 'center' }}>
          <Box style={{ flex: '1 1 0' }}>
            <Box inline color={paused ? 'label' : 'good'}>{paused ? 'On hold:' : (currentLabel || 'Building:')}</Box>
            <Box inline ml={1} bold>{current}</Box>
            {!!progress && <Box inline ml={1} color="label">{progress}</Box>}
          </Box>
          {!!onRemoveCurrent && <Button icon="times" content="Remove" onClick={() => onRemoveCurrent()} />}
        </Box>
      ) : (
        <Box color="label">Queue is empty.</Box>
      )}
      {shown.map((group, i) => (
        <Box key={i} mb={0.25} style={{ display: 'flex', alignItems: 'center' }}>
          <Box style={{ flex: '1 1 0' }}>
            {group.name}
            {group.count > 1 && <Box inline ml={1} color="label">x{group.count}</Box>}
          </Box>
          {!!group.onRemove && (
            <Button
              icon="times"
              content={group.count > 1 ? 'Remove 1' : 'Remove'}
              onClick={() => group.onRemove()} />
          )}
        </Box>
      ))}
      {groups.length > QUEUE_FOLD_AT && (
        <Button
          mt={0.5}
          icon={folded ? 'chevron-down' : 'chevron-up'}
          content={folded ? `Show all (${hiddenCount} more)` : 'Show less'}
          onClick={() => setExpanded(!expanded)} />
      )}
    </Section>
  );
};
