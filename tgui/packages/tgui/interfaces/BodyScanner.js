import { useBackend } from '../backend';
import { Box, Button, LabeledList, NoticeBox, Section } from '../components';
import { Window } from '../layouts';

export const BodyScanner = (props, context) => {
  const { act, data } = useBackend(context);
  const {
    scanEnabled,
    isCompatible,
    scan,
    html_scan_header,
    html_scan_health,
    html_scan_body,
    printEnabled,
    eraseEnabled,
    pushEnabled,
  } = data;

  return (
    <Window width={600} height={800} resizable>
      <Window.Content scrollable>
        <Section title="Body Scanner">
          <Button
            icon="search"
            content="Scan"
            disabled={!scanEnabled || !isCompatible}
            onClick={() => act('scan')} />
          <Button
            icon="print"
            content="Print"
            disabled={!printEnabled}
            onClick={() => act('print')} />
          <Button
            icon="share"
            content="Send to Displays"
            disabled={!pushEnabled}
            onClick={() => act('push')} />
          <Button
            icon="trash"
            content="Erase"
            disabled={!eraseEnabled}
            onClick={() => act('erase')} />
          {!isCompatible && scanEnabled && (
            <NoticeBox mt={1}>The body scanner cannot scan that lifeform.</NoticeBox>
          )}
        </Section>
        {scan && (
          <Section title="Scan Results">
            {/* The three report fragments form ONE html document: the
                header opens <table class='block'> and never closes it,
                health/body continue with orphan <tr> rows that the parser
                groups into that same table (same behavior as the printed
                paper). Splitting them into separate boxes breaks that
                grouping — hence a single dangerouslySetInnerHTML div. */}
            <div
              className="medscan"
              dangerouslySetInnerHTML={{
                __html:
                  html_scan_header + html_scan_health + html_scan_body,
              }}
            />
          </Section>
        )}
        {!scan && (
          <Section title="Scan Results">
            <Box color="label" textAlign="center" fontSize="16px">
              No scan loaded.
            </Box>
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
