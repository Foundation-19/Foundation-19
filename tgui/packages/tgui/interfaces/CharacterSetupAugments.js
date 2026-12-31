import { useBackend, useLocalState } from '../backend';
import { Box } from '../components';
import { C, term, TermBox, TermHeader, TermValue, TermButton, GearTweaks } from './CharacterSetupShared';

/* inferno ignores camelCase style keys, so this page writes them the css way */

/* laid out like the in-game target doll; the character faces the player */
const DIAGRAM = [
  [null, 'head', null],
  ['r_arm', 'chest', 'l_arm'],
  ['r_hand', null, 'l_hand'],
  ['r_leg', null, 'l_leg'],
];

const LIMB_STATES = {
  cyborg: 'PROSTHETIC',
  amputated: 'MISSING',
};

const fillsLimb = (augment, limb) => limb.slots.some((slot) => augment.slots.includes(slot.tag));

const LimbCell = ({ limb, augments, open, onClick }) => {
  if (!limb) return <Box style={{ width: '130px', margin: '2px' }} />;
  const fitted = augments.filter((a) => a.selected && fillsLimb(a, limb));
  const trouble = fitted.some((a) => a.problem || a.shared_with || a.wrong_job);
  const edge = trouble ? C.redBright : fitted.length ? C.amber : C.border;
  return (
    <Box
      onClick={onClick}
      style={term({
        width: '130px',
        margin: '2px',
        padding: '4px 6px',
        cursor: 'pointer',
        'text-align': 'center',
        'font-size': '10px',
        'text-transform': 'uppercase',
        background: open ? 'rgba(139,0,0,0.25)' : 'transparent',
        border: `1px solid ${edge}`,
        color: open ? C.textBright : C.textDim,
      })}
    >
      {open ? '▸ ' : ''}{limb.name} {fitted.length}/{limb.slots.length}
      <Box style={{ 'font-size': '8px', color: limb.state === 'amputated' ? C.redBright : C.textDim }}>
        {LIMB_STATES[limb.state] || 'FLESH'}
      </Box>
    </Box>
  );
};

const AugmentNote = ({ color, children }) => (
  <Box style={{ 'font-size': '10px', color: color || C.textDim, 'margin-left': '16px' }}>{children}</Box>
);

const AugmentEntry = ({ augment, pointsLeft, act }) => {
  const tooExpensive = !augment.selected && augment.cost > pointsLeft;
  return (
    <Box style={{ 'margin-bottom': '6px', 'border-bottom': `1px solid ${C.border}`, 'padding-bottom': '4px' }}>
      <Box style={{ display: 'flex', 'align-items': 'center', gap: '8px', 'margin-bottom': '2px' }}>
        <TermButton
          selected={augment.selected}
          color="green"
          onClick={() => act('toggle_gear', { gear_ref: augment.ref })}
        >
          {augment.name}
        </TermButton>
        <TermValue color={tooExpensive ? C.redBright : C.textDim}>{augment.cost}pt</TermValue>
      </Box>
      <AugmentNote>{augment.description}</AugmentNote>
      {tooExpensive ? <AugmentNote color={C.redBright}>Not enough points left</AugmentNote> : null}
      {augment.problem ? <AugmentNote color={C.redBright}>{augment.problem}</AugmentNote> : null}
      {augment.shared_with ? (
        <AugmentNote color={augment.selected ? C.redBright : C.amber}>
          Same slot as {augment.shared_with}; only the first one your job allows gets installed
        </AugmentNote>
      ) : null}
      {augment.wrong_job ? <AugmentNote color={C.redBright}>None of your chosen jobs can take this</AugmentNote> : null}
      {augment.allowed_jobs && augment.wrong_job ? (
        <AugmentNote>Allowed: {augment.allowed_jobs.join(', ')}</AugmentNote>
      ) : null}
      <GearTweaks gear={augment} act={act} />
    </Box>
  );
};

export const AugmentsPage = (props, context) => {
  const { act, data } = useBackend(context);
  const [openLimb, setOpenLimb] = useLocalState(context, 'augmentLimb', 'head');
  const d = data.tab_data?.Cybernetics;
  if (!d) return null;
  const limbs = d.limbs || [];
  const augments = d.augments || [];
  const limb = limbs.find((l) => l.limb === openLimb) || limbs[0];
  return (
    <TermBox>
      <TermHeader>CYBERNETIC AUGMENTATION</TermHeader>
      <Box style={{ display: 'flex', gap: '8px', 'margin-bottom': '8px' }}>
        <TermButton onClick={() => act('prev_slot')}>{'<'}</TermButton>
        <TermValue bold color={C.amber}>SLOT {d.gear_slot} — {d.total_cost}/{d.max_gear_cost} PTS</TermValue>
        <TermButton onClick={() => act('next_slot')}>{'>'}</TermButton>
      </Box>
      <Box style={{ 'font-size': '10px', color: C.textDim, 'margin-bottom': '8px' }}>POINTS ARE SHARED WITH THE EQUIP TAB</Box>
      {DIAGRAM.map((row, ri) => (
        <Box key={ri} style={{ display: 'flex', 'justify-content': 'center' }}>
          {row.map((key, ci) => (
            <LimbCell
              key={ci}
              limb={limbs.find((l) => l.limb === key)}
              augments={augments}
              open={!!key && !!limb && key === limb.limb}
              onClick={() => setOpenLimb(key)}
            />
          ))}
        </Box>
      ))}
      <Box style={{ 'border-top': `1px solid ${C.borderRed}`, margin: '10px 0' }} />
      {limb ? limb.slots.map((slot) => {
        const options = augments.filter((a) => a.slots.includes(slot.tag));
        return (
          <TermBox key={slot.tag} style={{ 'margin-bottom': '8px' }}>
            <TermHeader style={{ color: C.amber }}>{`${limb.name}: ${slot.name}`.toUpperCase()}</TermHeader>
            {options.length ? options.map((a) => (
              <AugmentEntry key={a.name} augment={a} pointsLeft={d.max_gear_cost - d.total_cost} act={act} />
            )) : <Box style={term({ 'font-size': '10px', color: C.textDim, 'font-style': 'italic' })}>NOTHING AVAILABLE</Box>}
          </TermBox>
        );
      }) : null}
    </TermBox>
  );
};
