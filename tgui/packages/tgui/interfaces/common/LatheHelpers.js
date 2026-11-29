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

/** Order amounts offered next to every recipe, after the single Build. */
export const BUILD_AMOUNTS = [5, 10, 25];

/**
 * One connected button group: [ BUILD | 5X | 10X | 25X ]. Build is the
 * primary action; the bulk amounts are quieter until hovered. The whole group
 * dims together when the recipe can't be built.
 */
export const BuildGroup = (props) => {
  const { onBuild, disabled } = props;
  return (
    <Box className={disabled ? 'LatheSeg LatheSeg--disabled' : 'LatheSeg'}>
      <Button
        className="LatheSeg__primary"
        content="Build"
        disabled={disabled}
        onClick={() => onBuild(1)} />
      {BUILD_AMOUNTS.map((amount) => (
        <Button
          key={amount}
          className="LatheSeg__more"
          content={`${amount}x`}
          disabled={disabled}
          tooltip={disabled ? null : `Queue ${amount}`}
          onClick={() => onBuild(amount)} />
      ))}
    </Box>
  );
};

// Rows shown before a long queue folds away behind a "show all" toggle.
const QUEUE_FOLD_AT = 5;

// Queue rows are three fixed columns: position | name | status or remove.
// Fixed widths keep every name starting at the same place and every right-hand
// item ending at the same edge. Rows are striped (theme candystripe).
const rowStyle = { display: 'flex', alignItems: 'center', minHeight: '1.9em', padding: '0 0.4em' };
const countCell = { flex: '0 0 3em', display: 'flex' };
const gapCell = { flex: '0 0 0.75em' };
const nameCell = { flex: '1 1 0', minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' };
const endCell = { flex: '0 0 7em', display: 'flex' };
// Right-aligns a cell's content: a growing spacer, then the content.
const Right = (props) => (
  <>
    <Box style={{ flex: '1 1 0' }} />
    <Box>{props.children}</Box>
  </>
);

// Thin progress line under the item being built.
const ProgressLine = (props) => (
  <div className="LatheProgress">
    <div className="LatheProgress__fill" style={{ width: `${Math.max(0, Math.min(100, props.percent))}%` }} />
  </div>
);

/**
 * Build queue with pause/resume and clear. One row per queued item, numbered
 * in build order, each with its own Remove. A long queue folds after a few
 * rows unless expanded.
 *
 * items: [{ name, onRemove() }] in queue order, excluding the item being
 * built, which goes in `current`.
 */
export const LatheQueue = (props, context) => {
  const {
    stateKey, current, currentLabel, progress, onRemoveCurrent,
    items, paused, onTogglePause, onClear, max,
  } = props;
  const [expanded, setExpanded] = useLocalState(context, `${stateKey}_queue_expanded`, false);
  const rows = items || [];
  const total = (items || []).length + (current ? 1 : 0);
  const folded = !expanded && rows.length > QUEUE_FOLD_AT;
  const shown = folded ? rows.slice(0, QUEUE_FOLD_AT) : rows;
  const hiddenCount = rows.length - shown.length;
  // Positions count the item being built as #1.
  const offset = current ? 2 : 1;
  return (
    <Section
      title={`Queue (${total}${max ? `/${max}` : ''})`}
      buttons={(
        <>
          <Button
            width="7em"
            textAlign="center"
            icon={paused ? 'play' : 'pause'}
            selected={!!paused}
            content={paused ? 'Resume' : 'Pause'}
            onClick={() => onTogglePause()} />
          <Button
            width="7em"
            textAlign="center"
            icon="trash"
            content="Clear all"
            disabled={!total}
            onClick={() => onClear()} />
        </>
      )}>
      {!!paused && <Box color="average" mb={0.5}>Paused. Nothing is built until you resume.</Box>}
      {!current && <Box color="label">Queue is empty.</Box>}
      {!!current && (
        <Box mb={0.25}>
          <Box style={rowStyle}>
            <Box color="label" style={countCell}><Right>1.</Right></Box>
            <Box style={gapCell} />
            <Box style={nameCell}>{current}</Box>
            <Box style={endCell}>
              <Right>
                {onRemoveCurrent
                  ? <Button width="6.5em" textAlign="center" icon="times" content="Remove" onClick={() => onRemoveCurrent()} />
                  : (
                    // A tag the size of the Remove buttons, so the column stays even.
                    <Box className="LatheStatus">{paused ? 'On hold' : (currentLabel || 'Building')}</Box>
                  )}
              </Right>
            </Box>
          </Box>
          {!!progress && <ProgressLine percent={parseFloat(progress) || 0} />}
        </Box>
      )}
      <Box>
        {shown.map((item, i) => (
          <Box key={i} className="candystripe" style={rowStyle}>
            <Box color="label" style={countCell}><Right>{i + offset}.</Right></Box>
            <Box style={gapCell} />
            <Box style={nameCell}>{item.name}</Box>
            <Box style={endCell}>
              <Right>
                {!!item.onRemove && (
                  <Button width="6.5em" textAlign="center" icon="times" content="Remove" onClick={() => item.onRemove()} />
                )}
              </Right>
            </Box>
          </Box>
        ))}
      </Box>
      {rows.length > QUEUE_FOLD_AT && (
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
 * One recipe: name on the first line, cost (and anything in `extra`, such as
 * build time) on the second, and the build group on the right. Recipes you
 * can't afford keep their place with a dimmed name and build group.
 */
export const RecipeRow = (props) => {
  const { name, note, canBuild, costItems, costText, extra, onBuild } = props;
  return (
    <Box className="candystripe" style={{ display: 'flex', alignItems: 'center', minHeight: '2.6em', padding: '0.15em 0.4em' }}>
      <Box style={{ flex: '1 1 0', minWidth: 0 }}>
        <Box bold={canBuild} color={canBuild ? null : 'label'}>
          {name}
          {!!note && <Box inline ml={1} color="label" bold={false}>{note}</Box>}
        </Box>
        <Box style={{ fontSize: '0.9em' }}>
          <CostList items={costItems} fallback={costText} />
          {extra}
        </Box>
      </Box>
      <Box style={{ flex: '0 0 0.75em' }} />
      <Box style={{ flex: '0 0 auto' }}>
        <BuildGroup disabled={!canBuild} onBuild={(amount) => onBuild(amount)} />
      </Box>
    </Box>
  );
};
