import { useBackend } from '../backend';
import { Box, Button, Flex, Section } from '../components';
import { Window } from '../layouts';

const REQUEST_TYPE_LABELS = {
  request_prayer: 'PRAYER',
  request_centcom: 'CENTCOM',
  request_syndicate: 'SYNDICATE',
  request_nuke: 'NUKE CODE',
  request_fax: 'FAX',
  request_internet_sound: 'INTERNET SOUND',
};

export const RequestManager = (props, context) => {
  const { act, data } = useBackend(context);
  const { requests = [] } = data;

  return (
    <Window title="Request Manager" width={575} height={600}>
      <Window.Content scrollable>
        <Section title="Requests">
          {requests.length === 0 && (
            <Box color="label">No requests have been made this round.</Box>
          )}
          {requests.map((request) => (
            <Box
              key={request.id}
              mb={1}
              p={1}
              style={{ borderBottom: '1px solid #333' }}>
              <Flex align="center" justify="space-between">
                <Flex.Item>
                  <Box bold>
                    {request.owner_name || request.owner_ckey || 'Unknown'}
                    {request.owner === null && ' [DC]'}
                  </Box>
                  <Box color="label">
                    {REQUEST_TYPE_LABELS[request.req_type] || request.req_type}
                    {' - '}
                    {request.timestamp_str}
                  </Box>
                </Flex.Item>
                <Flex.Item>
                  {request.owner !== null && (
                    <>
                      <Button
                        content="PP"
                        onClick={() => act('pp', { id: request.id })}
                      />
                      <Button
                        content="VV"
                        onClick={() => act('vv', { id: request.id })}
                      />
                      <Button
                        content="SMITE"
                        onClick={() => act('smite', { id: request.id })}
                      />
                      <Button
                        content="RPLY"
                        onClick={() => act('rply', { id: request.id })}
                      />
                    </>
                  )}
                  {request.req_type === 'request_fax' && (
                    <Button
                      content="SHOW"
                      onClick={() => act('show', { id: request.id })}
                    />
                  )}
                  <Button.Confirm
                    content="DEL"
                    color="bad"
                    onClick={() => act('delete', { id: request.id })}
                  />
                </Flex.Item>
              </Flex>
              <Box mt={1} style={{ wordBreak: 'break-word' }}>
                {request.message}
              </Box>
            </Box>
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
