import { useBackend } from '../backend';
import { Button, LabeledList, Section } from '../components';
import { NtosWindow } from '../layouts';

type Cell = {
  scp_id: string;
  tier: number;
  breach_reduction: number;
  integrity_bonus: number;
};

type ContainmentUpgradesData = {
  PC_device_theme?: string;
  cells: Cell[];
  upgrades: string[];
};

export const ContainmentUpgrades = (props, context) => {
  const { act, data } = useBackend<ContainmentUpgradesData>(context);
  const { PC_device_theme, cells = [], upgrades = [] } = data;

  return (
    <NtosWindow resizable theme={PC_device_theme} width={620} height={560}>
      <NtosWindow.Content scrollable>
        {cells.length === 0 ? (
          <Section title="Containment Cells">
            <LabeledList>
              <LabeledList.Item label="None">No SCPs present.</LabeledList.Item>
            </LabeledList>
          </Section>
        ) : (
          cells.map((c) => (
            <Section key={c.scp_id} title={`SCP-${c.scp_id}`}>
              <LabeledList>
                <LabeledList.Item label="Tier">{c.tier}</LabeledList.Item>
                <LabeledList.Item label="Breach Reduction">{c.breach_reduction}%</LabeledList.Item>
                <LabeledList.Item label="Integrity Bonus">{c.integrity_bonus}%</LabeledList.Item>
                <LabeledList.Item label="Install">
                  {upgrades.map((u) => (
                    <Button key={u} content={u} onClick={() => act('install', { scp_id: c.scp_id, upgrade: u })} />
                  ))}
                </LabeledList.Item>
              </LabeledList>
            </Section>
          ))
        )}
      </NtosWindow.Content>
    </NtosWindow>
  );
};
