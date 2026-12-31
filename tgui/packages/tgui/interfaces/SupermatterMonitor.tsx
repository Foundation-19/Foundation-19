import { round } from 'common/math';
import { toTitleCase } from 'common/string';
import { useBackend } from '../backend';
import {
  AnimatedNumber,
  Box,
  Button,
  Flex,
  LabeledList,
  ProgressBar,
  Section,
} from '../components';
import { Window } from '../layouts';

type SupermatterEntry = {
  area_name: string;
  integrity: number;
  uid: number;
};

type SupermatterMonitorData = {
  active: boolean;
  supermatters?: SupermatterEntry[];
  SM_area?: string;
  SM_integrity?: number;
  SM_power?: number;
  SM_ambienttemp?: number;
  SM_ambientpressure?: number;
  SM_EPR?: number;
  SM_gas_O2?: number;
  SM_gas_CO2?: number;
  SM_gas_N2?: number;
  SM_gas_PH?: number;
  SM_gas_N2O?: number;
};

export const SupermatterMonitor = (props, context) => {
  return (
    <Window width={600} height={400} resizable>
      <Window.Content scrollable>
        <SupermatterMonitorContent />
      </Window.Content>
    </Window>
  );
};

export const SupermatterMonitorContent = (props, context) => {
  const { data } = useBackend<SupermatterMonitorData>(context);
  if (data.active) {
    return <SupermatterMonitorActive />;
  }
  return <SupermatterMonitorList />;
};

const SupermatterMonitorList = (props, context) => {
  const { act, data } = useBackend<SupermatterMonitorData>(context);
  const { supermatters = [] } = data;

  return (
    <Section
      title="Supermatter Crystals Detected"
      buttons={
        <Button content="Refresh" icon="sync" onClick={() => act('refresh')} />
      }>
      {supermatters.length === 0 ? (
        <Box color="average">No supermatter crystals detected.</Box>
      ) : (
        <Flex wrap="wrap">
          {supermatters.map((sm, index) => (
            <Flex.Item basis="49%" grow={index % 2} key={sm.uid}>
              <Section title={`${sm.area_name} (#${sm.uid})`}>
                <LabeledList>
                  <LabeledList.Item label="Integrity">
                    {sm.integrity}%
                  </LabeledList.Item>
                  <LabeledList.Item label="Options">
                    <Button
                      icon="eye"
                      content="View Details"
                      onClick={() => act('set', { set: sm.uid })}
                    />
                  </LabeledList.Item>
                </LabeledList>
              </Section>
            </Flex.Item>
          ))}
        </Flex>
      )}
    </Section>
  );
};

const SupermatterMonitorActive = (props, context) => {
  const { act, data } = useBackend<SupermatterMonitorData>(context);
  const {
    SM_area = 'Unknown',
    SM_integrity = 0,
    SM_power = 0,
    SM_ambienttemp = 0,
    SM_ambientpressure = 0,
    SM_EPR = 0,
    SM_gas_O2 = 0,
    SM_gas_CO2 = 0,
    SM_gas_N2 = 0,
    SM_gas_PH = 0,
    SM_gas_N2O = 0,
  } = data;

  return (
    <Section
      title={toTitleCase(SM_area)}
      buttons={
        <Button
          icon="arrow-left"
          content="Return to Menu"
          onClick={() => act('clear')}
        />
      }>
      <LabeledList>
        <LabeledList.Item label="Core Integrity">
          <ProgressBar
            animated
            value={SM_integrity}
            minValue={0}
            maxValue={100}
            ranges={{
              good: [100, 100],
              average: [50, 100],
              bad: [-Infinity, 50],
            }}
          />
        </LabeledList.Item>
        <LabeledList.Item label="Relative EER">
          <Box
            color={
              (SM_power > 300 && 'bad') ||
              (SM_power > 150 && 'average') ||
              'good'
            }>
            <AnimatedNumber
              format={(value) => round(value, 2) + ' MeV/cm3'}
              value={SM_power}
            />
          </Box>
        </LabeledList.Item>
        <LabeledList.Item label="Temperature">
          <Box
            color={
              (SM_ambienttemp > 5000 && 'bad') ||
              (SM_ambienttemp > 4000 && 'average') ||
              'good'
            }>
            <AnimatedNumber
              format={(value) => round(value, 2) + ' K'}
              value={SM_ambienttemp}
            />
          </Box>
        </LabeledList.Item>
        <LabeledList.Item label="Pressure">
          <Box
            color={
              (SM_ambientpressure > 10000 && 'bad') ||
              (SM_ambientpressure > 5000 && 'average') ||
              'good'
            }>
            <AnimatedNumber
              format={(value) => round(value, 2) + ' kPa'}
              value={SM_ambientpressure}
            />
          </Box>
        </LabeledList.Item>
        <LabeledList.Item label="Chamber EPR">
          <Box
            color={
              (SM_EPR > 4 && 'bad') || (SM_EPR > 1 && 'average') || 'good'
            }>
            <AnimatedNumber
              format={(value) => String(round(value, 2))}
              value={SM_EPR}
            />
          </Box>
        </LabeledList.Item>
        <LabeledList.Item label="Gas Composition">
          <LabeledList>
            <LabeledList.Item label="O2">
              <AnimatedNumber value={SM_gas_O2} />%
            </LabeledList.Item>
            <LabeledList.Item label="CO2">
              <AnimatedNumber value={SM_gas_CO2} />%
            </LabeledList.Item>
            <LabeledList.Item label="N2">
              <AnimatedNumber value={SM_gas_N2} />%
            </LabeledList.Item>
            <LabeledList.Item label="PH">
              <AnimatedNumber value={SM_gas_PH} />%
            </LabeledList.Item>
            <LabeledList.Item label="N2O">
              <AnimatedNumber value={SM_gas_N2O} />%
            </LabeledList.Item>
          </LabeledList>
        </LabeledList.Item>
      </LabeledList>
    </Section>
  );
};
