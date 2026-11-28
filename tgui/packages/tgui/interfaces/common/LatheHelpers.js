import { useLocalState } from '../../backend';
import { Box, Button, Icon, Input, ProgressBar, Section } from '../../components';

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

// Queue rows: name (flexible) | count (fixed) | remove (fixed).
const rowStyle = { display: 'flex', alignItems: 'center', minHeight: '1.9em' };
const nameCell = { flex: '1 1 0', minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' };
const countCell = { flex: '0 0 3.5em', textAlign: 'right', marginRight: '0.5em' };
const actionCell = { flex: '0 0 6.5em', textAlign: 'right' };
const progressCell = { flex: '0 0 10.5em' };

/**
 * Build queue with pause/resume and clear. Back-to-back copies of the same item
 * collapse into one row with a count; its Remove takes the whole row out.
 * A long queue folds after a few rows unless expanded.
 *
 * items: [{ name, onRemove(count) }] in queue order, excluding the item being
 * built, which goes in `current`. onRemove is called on a row's first item
 * with the row's count.
 */
export const LatheQueue = (props, context) => {
  const {
    stateKey, current, currentLabel, progress, onRemoveCurrent,
    items, paused, onTogglePause, onClear, max,
  } = props;
  const [expanded, setExpanded] = useLocalState(context, `${stateKey}_queue_expanded`, false);
  const groups = [];
  for (const item of items || []) {
    const last = groups[groups.length - 1];
    if (last && last.name === item.name) {
      last.count += 1;
    } else {
      groups.push({ ...item, count: 1 });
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
        <>
          <Button
            icon={paused ? 'play' : 'pause'}
            selected={!!paused}
            content={paused ? 'Resume' : 'Pause'}
            onClick={() => onTogglePause()} />
          <Button
            icon="trash"
            content="Clear all"
            disabled={!total}
            onClick={() => onClear()} />
        </>
      )}>
      {!!paused && <Box color="average" mb={0.5}>Paused. Nothing is built until you resume.</Box>}
      {!current && <Box color="label">Queue is empty.</Box>}
      {!!current && (
        <Box style={rowStyle}>
          <Box style={nameCell}>
            <Box inline color="label" mr={1}>{paused ? 'On hold' : (currentLabel || 'Building')}</Box>
            {current}
          </Box>
          {progress ? (
            // Progress spans the count and button columns so the row ends flush.
            <Box style={progressCell}>
              <ProgressBar value={(parseFloat(progress) || 0) / 100}>{progress}</ProgressBar>
            </Box>
          ) : (
            <>
              <Box style={countCell} />
              <Box style={actionCell}>
                {!!onRemoveCurrent && <Button icon="times" content="Remove" onClick={() => onRemoveCurrent()} />}
              </Box>
            </>
          )}
        </Box>
      )}
      {shown.map((group, i) => (
        <Box key={i} style={rowStyle}>
          <Box style={nameCell}>{group.name}</Box>
          <Box color="label" style={countCell}>{group.count > 1 ? `x${group.count}` : ''}</Box>
          <Box style={actionCell}>
            {!!group.onRemove && (
              <Button icon="times" content="Remove" tooltip={group.count > 1 ? `Remove all ${group.count}` : null} onClick={() => group.onRemove(group.count)} />
            )}
          </Box>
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

/**
 * One recipe line in fixed columns so names, costs and order buttons each line
 * up down the list. Unbuildable recipes keep their place as a disabled button.
 */
export const RecipeRow = (props) => {
  const { name, canBuild, costItems, costText, onBuild, extra } = props;
  return (
    <Box style={{ display: 'flex', alignItems: 'center', minHeight: '1.9em' }}>
      <Box style={{ flex: '0 0 38%', minWidth: 0, overflow: 'hidden', marginRight: '0.75em' }}>
        <Button
          fluid
          ellipsis
          className="LatheRecipe"
          content={name}
          disabled={!canBuild}
          tooltip={canBuild ? null : 'Missing materials'}
          onClick={() => onBuild(1)} />
      </Box>
      <Box style={{ flex: '1 1 0', minWidth: 0, fontSize: '0.9em', marginRight: '0.5em' }}>
        <CostList items={costItems} fallback={costText} />
        {extra}
      </Box>
      <Box style={{ flex: '0 0 auto', whiteSpace: 'nowrap' }}>
        <AmountButtons disabled={!canBuild} onBuild={(amount) => onBuild(amount)} />
      </Box>
    </Box>
  );
};
