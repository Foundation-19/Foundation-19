import { Box, Button, Icon, Input } from '../../components';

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
