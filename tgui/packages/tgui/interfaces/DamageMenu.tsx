import { useBackend } from '../backend';
import { Box, Button, Section } from '../components';
import { Window } from '../layouts';

type LimbData = {
  tag: string;
  name: string;
  present: boolean;
  brute: number;
  burn: number;
  germ: number;
  broken: boolean;
  arterial: boolean;
};

type OrganData = {
  tag: string;
  name: string;
  present: boolean;
  damage: number;
  germ: number;
  bruised: boolean;
  broken: boolean;
};

type DamageMenuData = {
  target_name: string;
  target_ckey: string;
  limbs: LimbData[];
  organs: OrganData[];
};

export const DamageMenu = (props, context) => {
  const { act, data } = useBackend<DamageMenuData>(context);
  const limbs = data.limbs || [];
  const organs = data.organs || [];

  return (
    <Window
      theme="scp_terminal"
      title={'Damage Menu | ' + data.target_name}
      width={640}
      height={720}>
      <Window.Content scrollable>
        <Section title="Target">
          <Box bold>{data.target_name}</Box>
          <Box color="label">Ckey: {data.target_ckey || 'None'}</Box>
        </Section>
        <Section title="Limbs">
          {limbs.map((limb) => (
            <Box
              key={limb.tag}
              mb={1}
              p={1}
              style={{ border: '1px solid #1e1e24' }}>
              <Box bold>
                {limb.name}
                {limb.present ? '' : ' (missing)'}
              </Box>
              {limb.present ? (
                <>
                  <Box color="label" mb={1}>
                    Brute: {limb.brute} | Burn: {limb.burn} | Germ:{' '}
                    {limb.germ}
                    {limb.broken ? ' | BROKEN' : ''}
                    {limb.arterial ? ' | ARTERIAL' : ''}
                  </Box>
                  <Button
                    color="red"
                    onClick={() =>
                      act('limb', { tag: limb.tag, action: 'brute' })
                    }>
                    Brute
                  </Button>{' '}
                  <Button
                    color="orange"
                    onClick={() =>
                      act('limb', { tag: limb.tag, action: 'burn' })
                    }>
                    Burn
                  </Button>{' '}
                  <Button
                    onClick={() =>
                      act('limb', { tag: limb.tag, action: 'infection' })
                    }>
                    Infection
                  </Button>{' '}
                  <Button
                    onClick={() =>
                      act('limb', { tag: limb.tag, action: 'shatter' })
                    }>
                    Shatter
                  </Button>{' '}
                  <Button
                    onClick={() =>
                      act('limb', { tag: limb.tag, action: 'arterial' })
                    }>
                    Artery
                  </Button>{' '}
                  <Button
                    color="bad"
                    onClick={() =>
                      act('limb', { tag: limb.tag, action: 'sever' })
                    }>
                    Sever
                  </Button>
                </>
              ) : null}
            </Box>
          ))}
        </Section>
        <Section title="Organs">
          {organs.map((organ) => (
            <Box
              key={organ.tag}
              mb={1}
              p={1}
              style={{ border: '1px solid #1e1e24' }}>
              <Box bold>
                {organ.name}
                {organ.present ? '' : ' (missing)'}
              </Box>
              {organ.present ? (
                <>
                  <Box color="label" mb={1}>
                    Damage: {organ.damage} | Germ: {organ.germ}
                    {organ.bruised ? ' | BRUISED' : ''}
                    {organ.broken ? ' | BROKEN' : ''}
                  </Box>
                  <Button
                    color="red"
                    onClick={() =>
                      act('organ', { tag: organ.tag, action: 'damage' })
                    }>
                    Damage
                  </Button>{' '}
                  <Button
                    onClick={() =>
                      act('organ', { tag: organ.tag, action: 'infection' })
                    }>
                    Infection
                  </Button>{' '}
                  <Button
                    onClick={() =>
                      act('organ', { tag: organ.tag, action: 'bruise' })
                    }>
                    Bruise
                  </Button>{' '}
                  <Button
                    onClick={() =>
                      act('organ', { tag: organ.tag, action: 'break' })
                    }>
                    Break
                  </Button>{' '}
                  <Button
                    color="bad"
                    onClick={() =>
                      act('organ', { tag: organ.tag, action: 'remove' })
                    }>
                    Remove
                  </Button>
                </>
              ) : null}
            </Box>
          ))}
        </Section>
        <Section title="Misc">
          <Button onClick={() => act('misc', { action: 'seizure' })}>
            Seizure
          </Button>{' '}
          <Button color="bad" onClick={() => act('misc', { action: 'kill' })}>
            Kill
          </Button>{' '}
          <Button color="bad" onClick={() => act('misc', { action: 'gib' })}>
            Gib
          </Button>{' '}
          <Button color="bad" onClick={() => act('misc', { action: 'dust' })}>
            Dust
          </Button>
        </Section>
      </Window.Content>
    </Window>
  );
};
