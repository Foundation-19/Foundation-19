import { useBackend, useLocalState } from '../backend';
import { Box, Button, LabeledList, NoticeBox, ProgressBar, Tabs } from '../components';
import { Window } from '../layouts';

const C = {
  bg: '#0a0a0c',
  panel: '#111114',
  border: '#2a2a30',
  amber: '#c2960e',
  text: '#c8c8c8',
  dim: '#7a7a80',
  mono: 'Consolas, monospace',
};

const tagColor = (tag) => {
  switch (tag) {
    case 'POINTS': return '#44ff44';
    case 'TECH': return '#4a9eff';
    case 'BONUS': return '#44ff44';
    case 'PROJECT': return C.amber;
    case 'TEAM': return C.text;
    case 'SAFETY': return '#cc2222';
    default: return C.dim;
  }
};

const Panel = (props) => {
  const { title, children } = props;

  return (
    <Box
      style={{
        background: C.panel,
        border: '1px solid ' + C.border,
        padding: '8px',
        marginBottom: '8px',
      }}>
      <Box
        style={{
          color: C.amber,
          letterSpacing: '0.1em',
          fontWeight: 'bold',
          marginBottom: '6px',
        }}>
        {title}
      </Box>
      {children}
    </Box>
  );
};

const ResearchOffline = () => (
  <NoticeBox danger>
    Research systems offline.
  </NoticeBox>
);

export const ResearchLab = (props, context) => {
  const { act, data } = useBackend(context);
  const [tab, setTab] = useLocalState(context, 'tab', 'tree');
  const director = data.director || {};
  const nextSteps = Array.isArray(data.next_steps) ? data.next_steps : [];

  return (
    <Window theme="scp_terminal" width={760} height={680}>
      <Window.Content scrollable>
        <Box
          style={{
            background: C.bg,
            minHeight: '100%',
            padding: '10px',
            fontFamily: C.mono,
            color: C.text,
          }}>
          <Box
            style={{
              borderBottom: '2px solid ' + C.border,
              paddingBottom: '6px',
              marginBottom: '10px',
            }}>
            <Box
              style={{
                color: C.amber,
                letterSpacing: '0.15em',
                fontWeight: 'bold',
                fontSize: '14px',
              }}>
              RESEARCH LABORATORY
            </Box>
            <Box style={{ color: C.dim, fontSize: '9px', letterSpacing: '0.1em' }}>
              SCP FOUNDATION SITE RESEARCH NETWORK
            </Box>
          </Box>
          <Panel title="SITE RESEARCH STATUS">
            <LabeledList>
              <LabeledList.Item label="SITE POOL">
                <Box style={{ color: C.amber }}>{director.pool || 0}</Box>
              </LabeledList.Item>
              <LabeledList.Item label="TOTAL EARNED">
                {director.total_earned || 0}
              </LabeledList.Item>
              <LabeledList.Item label="SAFETY RATING">
                {director.safety_rating || 0}%
              </LabeledList.Item>
              <LabeledList.Item label="RESEARCH MULTIPLIER">
                +{director.research_multiplier || 0}%
              </LabeledList.Item>
              <LabeledList.Item label="SANITY RESISTANCE">
                {director.sanity_resist || 0}%
              </LabeledList.Item>
              <LabeledList.Item label="CONTAINMENT FLOOR">
                {director.containment_floor || 0}%
              </LabeledList.Item>
              <LabeledList.Item label="SAFETY RECOVERY">
                <Box style={{ color: C.dim }}>Resets to 100 each round; safe procedures restore it.</Box>
              </LabeledList.Item>
            </LabeledList>
            {(director.active_buffs || []).length > 0 && (
              <Box mt={1}>
                <Box style={{ color: C.amber }}>ACTIVE PROJECT BUFFS:</Box>
                {(director.active_buffs || []).map((buff) => (
                  <Box key={buff.id} style={{ color: '#44ff44', fontSize: '10px' }}>
                    {buff.display || `${buff.name}: +${buff.amount} ${buff.stat} (${buff.seconds_left}s left)`}
                  </Box>
                ))}
              </Box>
            )}
          </Panel>
          <Panel title="NEXT STEPS">
            {nextSteps.length === 0 ? (
              <Box style={{ color: C.dim }}>No immediate research actions available.</Box>
            ) : (
              nextSteps.map((step, i) => (
                <Box key={i} mb={0.5}>
                  <Box inline style={{ color: step.kind === 'breach' ? '#cc2222' : step.kind === 'cross_interaction' ? C.amber : C.text }}>{step.text}</Box>
                  {step.designation ? (
                    <Button
                      ml={0.5}
                      icon="arrow-right"
                      content="Open"
                      onClick={() => {
                        act('PRG_select_scp', { designation: step.designation });
                        setTab('scps');
                      }} />
                  ) : null}
                </Box>
              ))
            )}
          </Panel>
          <Tabs>
            <Tabs.Tab selected={tab === 'tree'} onClick={() => setTab('tree')}>
              TREE
            </Tabs.Tab>
            <Tabs.Tab selected={tab === 'projects'} onClick={() => setTab('projects')}>
              PROJECTS
            </Tabs.Tab>
            <Tabs.Tab selected={tab === 'teams'} onClick={() => setTab('teams')}>
              TEAMS
            </Tabs.Tab>
            <Tabs.Tab selected={tab === 'log'} onClick={() => setTab('log')}>
              LOG
            </Tabs.Tab>
            <Tabs.Tab selected={tab === 'scps'} onClick={() => setTab('scps')}>
              SCPs
            </Tabs.Tab>
            <Tabs.Tab selected={tab === 'progress'} onClick={() => setTab('progress')}>
              PROGRESSION
            </Tabs.Tab>
            <Tabs.Tab selected={tab === 'interactions'} onClick={() => setTab('interactions')}>
              INTERACTIONS
            </Tabs.Tab>
          </Tabs>
          <Box mt={1}>
            {tab === 'tree' && <TreeTab />}
            {tab === 'projects' && <ProjectsTab />}
            {tab === 'teams' && <TeamsTab />}
            {tab === 'log' && <LogTab />}
            {tab === 'scps' && <ScpsTab />}
            {tab === 'progress' && <ProgressionTab />}
            {tab === 'interactions' && <InteractionsTab />}
          </Box>
        </Box>
      </Window.Content>
    </Window>
  );
};

const WEB_CARD_W = 118;
const WEB_CARD_H = 54;

const webNodeFill = (node) => {
  switch (node.state) {
    case 'unlocked': return 'rgba(20,80,20,0.85)';
    case 'available': return 'rgba(90,70,10,0.85)';
    case 'hidden_insight': return 'rgba(40,40,55,0.9)';
    default: return 'rgba(30,30,34,0.85)';
  }
};

const webNodeStroke = (node) => {
  switch (node.state) {
    case 'unlocked': return '#4db84d';
    case 'available': return '#d4a017';
    case 'hidden_insight': return '#666680';
    default: return '#3a3a42';
  }
};

const categoryColor = (category) => {
  switch (category) {
    case 'Containment': return '#c06060';
    case 'Medical': return '#60b0c0';
    case 'Engineering': return '#c0a050';
    case 'Cognitive': return '#a070c0';
    case 'Analytical': return '#60a0c8';
    default: return '#c0c080';
  }
};

const TreeTab = (props, context) => {
  const { act, data } = useBackend(context);
  const director = data.director || {};
  const nodes = director.tech_nodes || [];
  const [selectedId, setSelectedId] = useLocalState(context, 'lab_web_selected', '');
  const [categoryFilter, setCategoryFilter] = useLocalState(context, 'lab_web_filter', 'All');

  if (!director.tech_nodes) {
    return <ResearchOffline />;
  }

  const pool = director.pool || 0;
  const catalog = director.catalog || [];
  const selected = nodes.find((n) => n.id === selectedId);
  const categories = ['All', 'Containment', 'Medical', 'Engineering', 'Cognitive', 'Analytical', 'Insight'];

  let maxX = 400;
  let maxY = 400;
  nodes.forEach((n) => {
    if (n.x + WEB_CARD_W > maxX) maxX = n.x + WEB_CARD_W + 20;
    if (n.y + WEB_CARD_H > maxY) maxY = n.y + WEB_CARD_H + 20;
  });

  const nodeById = {};
  nodes.forEach((n) => { nodeById[n.id] = n; });

  const highlightIds = {};
  if (selected && selected.state !== 'unlocked') {
    highlightIds[selected.id] = true;
    (selected.missing_prereqs || []).forEach((m) => {
      highlightIds[m.id] = true;
    });
  }

  const nodeMatchesFilter = (n) =>
    categoryFilter === 'All' || n.category === categoryFilter || n.state === 'hidden_insight';

  return (
    <Box>
      <Box mb={1}>
        {categories.map((cat) => (
          <Button
            key={cat}
            selected={categoryFilter === cat}
            content={cat}
            mb={0.5}
            onClick={() => setCategoryFilter(cat)} />
        ))}
      </Box>
      <Box
        overflowX="auto"
        overflowY="auto"
        maxHeight={460}
        style={{ border: '1px solid ' + C.border, background: C.bg }}>
        <svg width={maxX} height={maxY} style={{ display: 'block' }}>
          {nodes.map((n) =>
            (n.prerequisite_branches || []).map((branch, bi) =>
              branch.map((pid, pi) => {
                const p = nodeById[pid];
                if (!p || !nodeMatchesFilter(n) || !nodeMatchesFilter(p)) {
                  return null;
                }
                const x1 = p.x + WEB_CARD_W;
                const y1 = p.y + WEB_CARD_H / 2;
                const x2 = n.x;
                const y2 = n.y + WEB_CARD_H / 2;
                const active = p.unlocked && n.unlocked;
                const highlighted = selectedId === n.id || (selected && highlightIds[n.id] && p.unlocked);
                const stroke = active ? '#4db84d' : (highlighted ? '#d4a017' : '#333340');
                const mx = (x1 + x2) / 2;
                return (
                  <path
                    key={`edge-${n.id}-${bi}-${pi}`}
                    d={`M ${x1} ${y1} C ${mx} ${y1}, ${mx} ${y2}, ${x2} ${y2}`}
                    stroke={stroke}
                    strokeWidth={highlighted ? 2 : 1}
                    fill="none"
                    opacity={highlighted ? 0.95 : 0.5} />
                );
              })
            )
          )}
          {nodes.filter(nodeMatchesFilter).map((n) => {
            const isSel = n.id === selectedId;
            const highlighted = highlightIds[n.id];
            return (
              <g
                key={n.id}
                onClick={() => setSelectedId(isSel ? '' : n.id)}
                style={{ cursor: 'pointer' }}>
                <rect
                  x={n.x}
                  y={n.y}
                  width={WEB_CARD_W}
                  height={WEB_CARD_H}
                  rx={4}
                  fill={webNodeFill(n)}
                  stroke={isSel ? '#ffffff' : highlighted ? '#d4a017' : webNodeStroke(n)}
                  strokeWidth={isSel ? 2.5 : highlighted ? 2 : 1} />
                <rect
                  x={n.x}
                  y={n.y}
                  width={4}
                  height={WEB_CARD_H}
                  fill={categoryColor(n.category)} />
                <text
                  x={n.x + 10}
                  y={n.y + 18}
                  fill={n.state === 'hidden_insight' ? '#8888a0' : C.text}
                  fontSize={n.state === 'hidden_insight' ? 9 : 10}
                  fontWeight="bold"
                  fontFamily="Consolas, monospace">
                  {n.name.length > 17 ? n.name.slice(0, 16) + '…' : n.name}
                </text>
                <text
                  x={n.x + 10}
                  y={n.y + 34}
                  fill={n.state === 'available' ? '#d4a017' : C.dim}
                  fontSize={9}
                  fontFamily="Consolas, monospace">
                  {n.state === 'hidden_insight' ? '??? pts' : `${n.cost} pts`}
                </text>
                <text
                  x={n.x + 10}
                  y={n.y + 46}
                  fill={n.state === 'unlocked' ? '#4db84d' : n.state === 'available' ? '#d4a017' : C.dim}
                  fontSize={8}
                  fontFamily="Consolas, monospace">
                  {n.state === 'unlocked' ? 'UNLOCKED'
                    : n.state === 'available' ? 'AVAILABLE'
                    : n.state === 'hidden_insight' ? 'UNDISCOVERED'
                    : 'BLOCKED'}
                </text>
              </g>
            );
          })}
        </svg>
      </Box>
      <Panel title="NODE DETAIL">
        {!selected && (
          <Box style={{ color: C.dim }}>
            Click a node in the web to inspect it. Green = unlocked, amber = purchasable now, grey = blocked, UNDISCOVERED = field work required.
          </Box>
        )}
        {selected && (
          <Box>
            <Box style={{ color: categoryColor(selected.category), fontWeight: 'bold' }} mb={0.5}>
              {selected.category} — {selected.node_type === 'insight' ? 'INSIGHT' : selected.node_type === 'countermeasure' ? 'COUNTERMEASURE' : 'CAPABILITY'}
            </Box>
            <Box mb={1} style={{ color: C.text }}>{selected.description}</Box>
            {selected.node_type === 'insight' && (
              <Box mb={1} style={{ color: C.dim }}>
                DISCOVERY PROGRESS: {selected.progress_current || 0} / {selected.progress_target || 1}
              </Box>
            )}
            {selected.decayed && !selected.unlocked && (
              <Box mb={1} style={{ color: '#cc4444' }}>
                DEGRADED BY SITE INSTABILITY - RE-PURCHASE AT HALF COST.
              </Box>
            )}
            {(selected.prerequisite_branches || []).length > 0 && (
              <Box mb={1}>
                <Box style={{ color: C.amber, marginBottom: '2px' }}>PREREQUISITES (ANY PATH):</Box>
                {(selected.missing_prereqs || []).length === 0 ? (
                  <Box style={{ color: '#44ff44' }}>All satisfied.</Box>
                ) : (
                  (selected.missing_prereqs || []).map((m, i) => (
                    <Box key={i} style={{ color: '#cc4444' }}>MISSING: {m.name}</Box>
                  ))
                )}
              </Box>
            )}
            {selected.points_shortfall > 0 && (
              <Box style={{ color: '#cc4444' }} mb={1}>POOL SHORTFALL: {selected.points_shortfall} pts</Box>
            )}
            {selected.cm_block && (
              <Box style={{ color: '#cc4444' }} mb={1}>
                REQUIRES SCP-{selected.cm_block.scp} RESEARCH TIER {selected.cm_block.tier} (CURRENT: {selected.cm_block.current})
              </Box>
            )}
            {selected.insight_hint && selected.node_type === 'insight' && (
              <Box style={{ color: C.amber }} mb={1}>
                HOW TO DISCOVER: {selected.insight_hint}
              </Box>
            )}
            <Box mb={1} style={{ color: C.text }}>COST: {selected.cost} pts (POOL: {pool})</Box>
            <Button
              icon="unlock"
              content={selected.unlocked ? 'Unlocked' : 'Unlock'}
              disabled={selected.unlocked || selected.state !== 'available'}
              selected={selected.state === 'available'}
              onClick={() => act('PRG_unlock_node', { node_id: selected.id })} />
          </Box>
        )}
      </Panel>
      <Panel title="DISCOVERY TRACKER">
        {nodes.filter((n) => n.node_type === 'insight').map((node) => (
          <Box key={node.id} mb={0.5}>
            <Box inline style={{ color: node.unlocked ? '#44ff44' : node.insight_discovered ? C.amber : C.dim }}>
              {node.insight_discovered ? node.name : 'UNRESEARCHED PHENOMENON'}
            </Box>
            <Box inline style={{ color: C.dim }} ml={0.5}>
              {node.insight_discovered
                ? (node.unlocked ? '(researched)' : '(ready to research)')
                : `${node.progress_current || 0}/${node.progress_target || 1}`}
            </Box>
            {!node.insight_discovered && node.insight_hint ? (
              <Box style={{ color: C.dim, fontSize: '10px' }}>{node.insight_hint}</Box>
            ) : null}
          </Box>
        ))}
      </Panel>
      <Panel title="RESEARCH CATALOG">
        {catalog.length === 0 ? (
          <Box style={{ color: C.dim }}>No catalog items unlocked.</Box>
        ) : (
          catalog.map((item, i) => (
            <Box key={i} mb={0.5}>
              <Button
                icon="print"
                content="Fabricate"
                mr={0.5}
                onClick={() => act('PRG_fabricate_catalog', { type: item.type })} />
              <Box inline style={{ color: C.text }}>{item.name}</Box>
            </Box>
          ))
        )}
      </Panel>
    </Box>
  );
};

const ProjectsTab = (props, context) => {
  const { act, data } = useBackend(context);
  const [teamChoice, setTeamChoice] = useLocalState(context, 'lab_project_team_choice', '');
  const director = data.director || {};
  const currentCkey = data.user_ckey || data.ckey || null;

  if (!director.tech_nodes) {
    return <ResearchOffline />;
  }

  const projects = director.projects || [];
  const templates = director.project_templates || [];
  const myTeams = (director.teams || []).filter((team) => (team.members_raw || []).includes(currentCkey));

  const statusColor = (status) => {
    switch (status) {
      case 'proposed': return C.amber;
      case 'active': return '#44ff44';
      case 'completed': return '#4a9eff';
      case 'revoked': return '#cc2222';
      default: return C.dim;
    }
  };

  return (
    <Box>
      <Panel title="PROJECT TEMPLATES">
        <Box style={{ color: C.dim, fontSize: '10px' }} mb={1}>
          Launch a templated project; contributors are credited automatically and completion pays the listed reward. Select an anomaly first for targeted templates.
        </Box>
        {templates.map((template) => (
          <Box key={template.id} mb={1} style={{ borderBottom: '1px solid ' + C.border, paddingBottom: '4px' }}>
            <Box style={{ color: C.text, fontWeight: 'bold' }}>
              {template.title} <Box inline style={{ color: C.dim }}>({template.focus}, {template.required_points} pts)</Box>
            </Box>
            <Box style={{ color: C.dim, fontSize: '10px' }}>{template.description}</Box>
            <Box style={{ color: C.amber, fontSize: '10px' }}>
              Reward: {template.reward_text}{template.requires_target ? ' - requires selected anomaly' : ''}
            </Box>
            <Button
              mt={0.5}
              icon="rocket"
              content="Launch"
              color="good"
              onClick={() => act('PRG_create_project_template', { template_id: template.id, team_id: teamChoice || null })} />
          </Box>
        ))}
      </Panel>
      {myTeams.length > 0 && (
        <Box mb={1}>
          <Box style={{ color: C.dim, fontSize: '10px' }}>PROJECT TEAM LINK:</Box>
          <Button content="Auto" selected={!teamChoice} mr={0.5} onClick={() => setTeamChoice('')} />
          {myTeams.map((team) => (
            <Button
              key={team.id}
              content={team.name}
              selected={teamChoice === team.id}
              mr={0.5}
              onClick={() => setTeamChoice(team.id)} />
          ))}
        </Box>
      )}
      <Box mb={1}>
        <Button
          icon="plus"
          content="File Custom Project"
          color="good"
          mr={0.5}
          onClick={() => act('PRG_create_project', { team_id: teamChoice || null })} />
      </Box>
      {projects.length === 0 ? (
        <Box style={{ color: C.dim }}>No research projects on file.</Box>
      ) : (
        projects.map((project) => (
          <Panel key={project.id} title={'PROJECT #' + project.id}>
            <Box style={{ color: C.text, fontWeight: 'bold' }}>{project.title}</Box>
            <Box
              style={{
                color: statusColor(project.status),
                fontSize: '10px',
                letterSpacing: '0.1em',
              }}>
              {String(project.status).toUpperCase()}
            </Box>
            <Box style={{ color: C.dim, fontSize: '10px', marginTop: '4px' }}>
              {project.description || 'No description.'}
            </Box>
            <LabeledList>
              <LabeledList.Item label="TARGETS">
                {(project.scp_targets && project.scp_targets.length)
                  ? project.scp_targets.map((designation) => `SCP-${designation}`).join(', ')
                  : 'Any SCP'}
              </LabeledList.Item>
              {project.focus ? (
                <LabeledList.Item label="FOCUS">{project.focus}</LabeledList.Item>
              ) : null}
              {project.team_name ? (
                <LabeledList.Item label="TEAM">{project.team_name} (+10% project XP)</LabeledList.Item>
              ) : null}
              <LabeledList.Item label="REWARD">{project.reward_text}</LabeledList.Item>
              <LabeledList.Item label="PROPOSED BY">
                {project.proposed_by || 'Unknown'}
              </LabeledList.Item>
              {project.approved_by ? (
                <LabeledList.Item label="APPROVED BY">
                  {project.approved_by}
                </LabeledList.Item>
              ) : null}
              <LabeledList.Item label="PROGRESS">
                <ProgressBar
                  value={project.contributed_points}
                  minValue={0}
                  maxValue={Math.max(project.required_points || 0, 1)}
                  color="blue">
                  {project.contributed_points} / {project.required_points}
                </ProgressBar>
              </LabeledList.Item>
              <LabeledList.Item label="CONTRIBUTORS">
                {(project.contributors && project.contributors.length)
                  ? project.contributors.join(', ')
                  : 'None yet'}
              </LabeledList.Item>
              {(project.contributor_credit || []).length > 0 ? (
                <LabeledList.Item label="CONTRIBUTION">
                  {project.contributor_credit.map((c) => `${c.name} (${c.points} pts)`).join(', ')}
                </LabeledList.Item>
              ) : null}
            </LabeledList>
            <Box mt={1}>
              {/* Join/leave: open to ALL researchers on open projects */}
              {(project.status === 'proposed' || project.status === 'active') ? (
                (project.contributors_raw || []).includes(currentCkey) ? (
                  <Button
                    icon="sign-out"
                    content="Leave Project"
                    mr={0.5}
                    onClick={() => act('PRG_leave_project', { project_id: String(project.id) })} />
                ) : (
                  <Button
                    icon="sign-in"
                    content="Join Project"
                    color="good"
                    mr={0.5}
                    onClick={() => act('PRG_join_project', { project_id: String(project.id) })} />
                )
              ) : null}
              {project.status === 'proposed' ? (
                <Box>
                  <Button
                    icon="check"
                    content="Approve"
                    color="good"
                    mr={0.5}
                    onClick={() => act('PRG_approve_project', { project_id: String(project.id) })} />
                  <Button
                    icon="ban"
                    content="Revoke"
                    color="bad"
                    mr={0.5}
                    onClick={() => act('PRG_revoke_project', { project_id: String(project.id) })} />
                </Box>
              ) : null}
              {project.status === 'active' ? (
                <Button
                  icon="ban"
                  content="Revoke"
                  color="bad"
                  mr={0.5}
                  onClick={() => act('PRG_revoke_project', { project_id: String(project.id) })} />
              ) : null}
            </Box>
          </Panel>
        ))
      )}
    </Box>
  );
};

const TeamsTab = (props, context) => {
  const { act, data } = useBackend(context);
  const director = data.director || {};

  if (!director.tech_nodes) {
    return <ResearchOffline />;
  }

          const teams = director.teams || [];
          const currentCkey = data.user_ckey || data.ckey || null;
          const isLeader = (team) => currentCkey && team.leader_ckey === currentCkey;

  return (
    <Box>
      <Box mb={1}>
        <Button
          icon="users"
          content="Form New Team"
          color="good"
          mr={0.5}
          onClick={() => act('PRG_create_team', {})} />
      </Box>
      <Box style={{ color: C.dim, fontSize: '10px' }} mb={1}>
        Team projects automatically add members as contributors and grant +10% project XP to team members.
      </Box>
      {teams.length === 0 ? (
        <Box style={{ color: C.dim }}>No research teams formed.</Box>
      ) : (
        teams.map((team) => {
          const members = team.members || [];
          const membersRaw = team.members_raw || [];
          const joinRequests = team.join_requests || [];
          const isMember = currentCkey ? membersRaw.includes(currentCkey) : false;
          return (
            <Panel key={team.id} title={'TEAM ' + team.id}>
              <Box style={{ color: C.text, fontWeight: 'bold' }}>{team.name}</Box>
              <Box style={{ color: C.dim, fontSize: '10px' }}>
                LEADER: {team.leader || 'UNASSIGNED'}
              </Box>
              <Box style={{ color: C.dim, fontSize: '10px' }}>
                MEMBERS ({members.length}): {members.length ? members.join(', ') : 'NONE'}
              </Box>
              {joinRequests.length > 0 ? (
                <Box mt={1}>
                  <Box style={{ color: C.amber, fontSize: '10px', letterSpacing: '0.1em' }}>
                    JOIN REQUESTS
                  </Box>
                  {joinRequests.map((name, idx) => (
                    <Box key={name} mb={0.5}>
                      <Box inline style={{ color: C.text, marginRight: '4px' }}>{name}</Box>
                      <Button
                        icon="check"
                        content="Approve"
                        color="good"
                        mr={0.5}
                        onClick={() => act('PRG_approve_join', { team_id: team.id, ckey: (team.join_requests_raw || [])[idx] })} />
                      <Button
                        icon="times"
                        content="Deny"
                        color="bad"
                        mr={0.5}
                        onClick={() => act('PRG_deny_join', { team_id: team.id, ckey: (team.join_requests_raw || [])[idx] })} />
                    </Box>
                  ))}
                </Box>
              ) : null}
              {isLeader(team) && (
                <Box mt={1}>
                  <Button
                    icon="user-plus"
                    content="Invite Member"
                    mr={0.5}
                    onClick={() => act('PRG_invite_member', { team_id: team.id })} />
                </Box>
              )}
              {isLeader(team) && membersRaw.length > 1 && (
                <Box mt={1}>
                  <Box style={{ color: C.amber, fontSize: '10px', letterSpacing: '0.1em' }}>
                    MEMBERS
                  </Box>
                  {membersRaw.map((mckey, idx) => (
                    mckey === team.leader_ckey ? (
                      <Box key={mckey} mb={0.5}>
                        <Box inline style={{ color: C.text, marginRight: '4px' }}>{members[idx] || mckey}</Box>
                        <Box inline style={{ color: C.amber, fontSize: '10px' }}>(LEADER)</Box>
                      </Box>
                    ) : (
                      <Box key={mckey} mb={0.5}>
                        <Box inline style={{ color: C.text, marginRight: '4px' }}>{members[idx] || mckey}</Box>
                        <Button
                          icon="times"
                          content="Kick"
                          color="bad"
                          onClick={() => act('PRG_kick_member', { team_id: team.id, ckey: mckey })} />
                      </Box>
                    )
                  ))}
                </Box>
              )}
              {!isMember ? (
                <Box mt={1}>
                  <Button
                    icon="user-plus"
                    content="Request Join"
                    mr={0.5}
                    onClick={() => act('PRG_request_join', { team_id: team.id })} />
                </Box>
              ) : null}
            </Panel>
          );
        })
      )}
    </Box>
  );
};

const LogTab = (props, context) => {
  const { data } = useBackend(context);
  const director = data.director || {};
  const researchLog = director.research_log || [];
  const achievements = director.achievements || [];
  const recentLog = researchLog.slice(-40);

  return (
    <Box>
      <Panel title="RESEARCH LOG">
        {recentLog.length === 0 ? (
          <Box style={{ color: C.dim }}>No research activity logged.</Box>
        ) : (
          recentLog.map((entry, i) => (
            <Box key={i} mb={0.5} style={{ fontSize: '10px' }}>
              <Box inline style={{ color: tagColor(entry.tag), fontWeight: 'bold' }}>
                [{entry.tag}]
              </Box>
              <Box inline style={{ color: C.text, marginLeft: '4px' }}>{entry.text}</Box>
              <Box inline style={{ color: C.dim, marginLeft: '4px' }}>{entry.time}</Box>
            </Box>
          ))
        )}
      </Panel>
      <Panel title="ACHIEVEMENTS">
        {achievements.length === 0 ? (
          <Box style={{ color: C.dim }}>No achievements recorded.</Box>
        ) : (
          achievements.map((achievement, i) => (
            <Box key={i} mb={0.5} style={{ fontSize: '10px' }}>
              <Box inline style={{ color: C.amber }}>{achievement.name}</Box>
              <Box inline style={{ color: C.dim, marginLeft: '4px' }}>
                {achievement.type} — {achievement.by} — {achievement.time}
              </Box>
            </Box>
          ))
        )}
      </Panel>
    </Box>
  );
};

const ProgressionTab = (props, context) => {
  const { act, data } = useBackend(context);
  const prog = data.progression || {};
  const options = prog.spec_options || [];

  if (!data.progression) {
    return <ResearchOffline />;
  }

  return (
    <Box>
      <Panel title="RESEARCHER RECORD">
        <LabeledList>
          <LabeledList.Item label="RANK">{prog.rank || 'Research Assistant'}</LabeledList.Item>
          <LabeledList.Item label="LEVEL">{prog.level || 1}</LabeledList.Item>
          <LabeledList.Item label="EXPERIENCE">
            <ProgressBar
              value={prog.xp || 0}
              minValue={0}
              maxValue={Math.max(prog.next_level_xp || 1, prog.xp || 0, 1)}
              color="good">
              {prog.max_level ? `${prog.xp} XP (MAX)` : `${prog.xp} / ${prog.next_level_xp} XP`}
            </ProgressBar>
          </LabeledList.Item>
          <LabeledList.Item label="TESTS RUN">{prog.tests_completed || 0}</LabeledList.Item>
          <LabeledList.Item label="POINTS CONTRIBUTED">{prog.points_contributed || 0}</LabeledList.Item>
          <LabeledList.Item label="FIRST CONTACTS">{prog.first_contacts || 0}</LabeledList.Item>
          <LabeledList.Item label="DISCOVERIES">{prog.discoveries || 0}</LabeledList.Item>
          <LabeledList.Item label="SPECIALIZATION">
            <Box style={{ color: C.amber }}>{prog.specialization_name || 'Unassigned'}</Box>
          </LabeledList.Item>
          <LabeledList.Item label="SPECIALIZATION LOCK">
            <Box style={{ color: prog.round_active ? C.amber : C.dim }}>
              {prog.round_active ? 'Locked until next round (research started).' : 'Change freely before starting research.'}
            </Box>
          </LabeledList.Item>
        </LabeledList>
      </Panel>
      <Panel title="SPECIALIZATIONS">
        {options.length === 0 ? (
          <Box style={{ color: C.dim }}>No specializations available.</Box>
        ) : (
          options.map((opt) => {
            const selected = opt.id === prog.specialization;
            return (
              <Box key={opt.id} mb={1}>
                <Box style={{ color: selected ? '#44ff44' : C.amber, fontWeight: 'bold' }}>
                  {opt.name}
                </Box>
                <Box style={{ color: C.dim, fontSize: '10px' }}>{opt.description}</Box>
                <Box style={{ color: C.text, fontSize: '10px', marginTop: '2px' }}>
                  BONUS: {opt.bonus_text}
                </Box>
                <Button
                  icon="check"
                  content={selected ? 'Selected' : 'Select'}
                  selected={selected}
                  disabled={selected}
                  mt={0.5}
                  onClick={() => act('PRG_select_specialization', { specialization: opt.id })} />
              </Box>
            );
          })
        )}
      </Panel>
    </Box>
  );
};

const ScpsTab = (props, context) => {
  const { act, data } = useBackend(context);
  const scpList = data.scp_list || [];
  const detail = data.scp_detail;
  const selected = data.selected_scp;
  const open_request = data.open_request;
  const experiments = Array.isArray(data.experiments) ? data.experiments : [];
  const active_experiments = Array.isArray(data.active_experiments) ? data.active_experiments : [];
  const codex_entry = data.codex_entry;
  const codex_progress = data.codex_progress;
  const countermeasure = data.countermeasure;

  return (
    <Box>
      {detail ? (
        <Panel title={'SCP-' + detail.designation + ' :: ' + detail.name}>
          <LabeledList>
            <LabeledList.Item label="CLASSIFICATION">
              {detail.classification}
            </LabeledList.Item>
            <LabeledList.Item label="CONTAINMENT">
              <Box
                style={{
                  color: detail.containment_status === 'Breached'
                    ? '#cc2222'
                    : detail.containment_status === 'Contained'
                      ? '#44ff44'
                      : C.amber,
                }}>
                {detail.containment_status}
              </Box>
            </LabeledList.Item>
            <LabeledList.Item label="RATING">
              {detail.containment_rating}
            </LabeledList.Item>
            <LabeledList.Item label="TIMES BREACHED">
              {detail.times_breached}
            </LabeledList.Item>
            {detail.research_points !== undefined ? (
              <LabeledList.Item label="RESEARCH POINTS">
                <ProgressBar
                  value={detail.research_points}
                  minValue={0}
                  maxValue={detail.next_threshold || detail.research_points || 1}
                  color="blue">
                  {detail.research_points} / {detail.next_threshold || 'MAX'}
                </ProgressBar>
              </LabeledList.Item>
            ) : null}
          </LabeledList>
          <Box mt={1}>
            <Button
              icon="times"
              content="Clear"
              mr={0.5}
              onClick={() => act('PRG_clear_selection')} />
          </Box>
        </Panel>
      ) : null}
      {detail && (
        <Panel title="PROCEDURES">
          <Box style={{ color: C.dim, fontSize: '10px' }} mb={1}>
            Timed procedures. Stay with the anomaly while the procedure runs; some require a Class-D subject, an anomalous object scanner in hand, or another anomaly nearby.
          </Box>
          {active_experiments.length > 0 && (
            <Box mb={1}>
              {active_experiments.map((run) => (
                <Box key={run.id} mb={1}>
                  <Box inline style={{ color: C.text }}>
                    {run.name} — stage {run.step}/{run.steps} ({run.researcher})
                  </Box>
                  <Button
                    ml={0.5}
                    icon="times"
                    color="bad"
                    content="Abort"
                    onClick={() => act('PRG_abort_experiment')} />
                  <ProgressBar value={run.progress} minValue={0} maxValue={100} color="blue">
                    {run.progress}%
                  </ProgressBar>
                </Box>
              ))}
            </Box>
          )}
          {experiments.length === 0 ? (
            <Box style={{ color: C.dim }}>No procedures available for this anomaly.</Box>
          ) : (
            experiments.map((exp) => (
              <Box key={exp.id} mb={1} style={{ borderBottom: '1px solid ' + C.border, paddingBottom: '4px' }}>
                <Box style={{ color: C.text, fontWeight: 'bold' }}>{exp.name}</Box>
                <Box style={{ color: C.dim, fontSize: '10px' }}>{exp.description}</Box>
                <Box style={{ color: C.dim, fontSize: '10px' }}>
                  {exp.required_tier} tier — {exp.risk} risk — {exp.points} pts — {exp.duration}s
                  {exp.subject_required ? ' — needs Class-D' : ''}
                  {exp.requires_scanner ? ' — needs anomalous scanner in hand' : ''}
                  {exp.requires_second_scp ? ' — needs another anomaly within 8 tiles' : ''}
                </Box>
                {!exp.can_start && exp.reasons && exp.reasons.length > 0 && (
                  <Box style={{ color: '#cc4444', fontSize: '10px' }}>{exp.reasons.join(' ')}</Box>
                )}
                <Button
                  mt={0.5}
                  icon="flask"
                  content="Start"
                  color="good"
                  disabled={!exp.can_start}
                  onClick={() => act('PRG_start_experiment', { experiment_id: exp.id })} />
              </Box>
            ))
          )}
        </Panel>
      )}
      {detail && codex_entry && (
        <Panel title="PERSONAL CODEX">
          <LabeledList>
            <LabeledList.Item label="ANOMALY">
              <Box style={{ color: codex_entry.unlock_state > 0 ? C.amber : C.dim }}>{codex_entry.name}</Box>
            </LabeledList.Item>
            <LabeledList.Item label="CLASS">
              {codex_entry.unlock_state > 0 ? codex_entry.classification : 'UNKNOWN'}
            </LabeledList.Item>
            <LabeledList.Item label="SUMMARY">
              <Box style={{ color: codex_entry.unlock_state >= 2 ? C.text : C.dim }}>{codex_entry.description}</Box>
            </LabeledList.Item>
            <LabeledList.Item label="CONTAINMENT">
              <Box style={{ color: codex_entry.unlock_state >= 3 ? C.text : C.dim }}>{codex_entry.containment_procedures}</Box>
            </LabeledList.Item>
          </LabeledList>
          {codex_entry.next_unlock ? (
            <Box style={{ color: C.dim, fontSize: '10px', marginTop: '4px' }}>
              NEXT UNLOCK: {codex_entry.next_unlock}
            </Box>
          ) : null}
          {codex_progress ? (
            <Box style={{ color: C.dim, fontSize: '10px' }}>
              ARCHIVE: {codex_progress.unlocked}/{codex_progress.total} entries unlocked
            </Box>
          ) : null}
        </Panel>
      )}
      {detail && countermeasure && (
        <Panel title="COUNTERMEASURES">
          <Box style={{ color: C.text }}>{countermeasure.name}</Box>
          <Box style={{ color: countermeasure.unlocked ? '#44ff44' : C.amber }}>
            {countermeasure.unlocked ? 'UNLOCKED' : `LOCKED - REQUIRES TIER ${countermeasure.required_tier}`}
          </Box>
          {countermeasure.unlocked ? (
            <Button
              mt={0.5}
              icon="print"
              content="Fabricate"
              color="good"
              onClick={() => act('PRG_fabricate_countermeasure')} />
          ) : null}
        </Panel>
      )}
      {detail && (
        <Panel title="D-CLASS REQUEST">
          {open_request ? (
            <Box>
              <Box style={{ color: C.text }} mb={0.5}>
                REQUEST #{open_request.id}: {open_request.status} — {open_request.risk} RISK — {open_request.minutes_left}m LEFT
              </Box>
              <Button
                icon="times"
                content="Cancel Request"
                color="danger"
                onClick={() => act('PRG_cancel_dclass')} />
            </Box>
          ) : (
            <Box>
              <Box style={{ color: C.dim }} mb={0.5}>
                FILE A REQUEST FOR SECURITY TO ESCORT A CLASS-D SUBJECT TO THIS CHAMBER.
              </Box>
              <Button
                icon="user-plus"
                content="Request D-Class (High Risk)"
                color="warning"
                mr={0.5}
                onClick={() => act('PRG_request_dclass', { risk: 'high' })} />
              <Button
                icon="user-shield"
                content="Request D-Class (Extreme Risk)"
                color="danger"
                onClick={() => act('PRG_request_dclass', { risk: 'extreme' })} />
            </Box>
          )}
        </Panel>
      )}
      <Panel title="SITE ANOMALIES">
        {scpList.length === 0 ? (
          <Box style={{ color: C.dim }}>No anomalies registered.</Box>
        ) : (
          scpList.map((scp) => (
            <Box key={scp.designation} mb={0.5}>
              <Button
                selected={selected === scp.designation}
                color={scp.containment_status === 'Breached'
                  ? 'bad'
                  : scp.containment_status === 'Contained'
                    ? 'good'
                    : undefined}
                mr={0.5}
                onClick={() => act('PRG_select_scp', { designation: scp.designation })}>
                SCP-{scp.designation}
              </Button>
              <Box inline style={{ color: C.text }}>
                {scp.name} ({scp.classification}) — {scp.containment_status} — Lv {scp.research_level}
              </Box>
            </Box>
          ))
        )}
      </Panel>
    </Box>
  );
};

const InteractionsTab = (props, context) => {
  const { data } = useBackend(context);
  const interactions = Array.isArray(data.interactions) ? data.interactions : [];
  const discovered_count = data.discovered_count || 0;
  const total_count = data.total_count || 0;

  return (
    <Panel title={'CROSS-ANOMALY INTERACTION REGISTRY - ' + discovered_count + '/' + total_count + ' DISCOVERED'}>
      <Box style={{ color: C.dim, fontSize: '10px', marginBottom: '6px' }}>
        Raise research on both anomalies to the required tiers, then scan them or run a Cross-Anomaly Trial to discover undocumented pairings.
      </Box>
      {interactions.length === 0 ? (
        <Box style={{ color: C.dim }}>No cross-anomaly interactions registered.</Box>
      ) : (
        interactions.map((I) => (
          <Box
            key={I.id}
            mb={1}
            p={0.5}
            style={{ border: '1px solid ' + C.border }}>
            <Box bold>
              <span style={{ color: I.discovered ? '#44ff44' : '#cc4444' }}>
                {I.discovered ? 'DISCOVERED' : 'UNKNOWN'}
              </span>
              {' '}{I.name}
              {I.discovered ? (' — SCP-' + I.scp1 + ' × SCP-' + I.scp2) : ''}
              {' '}
              <span style={{ color: C.dim }}>(Tier {I.tier})</span>
            </Box>
            {I.discovered ? (
              <>
                <Box mt={0.5} style={{ color: C.text, fontSize: '10px' }}>{I.description}</Box>
                <Box mt={0.5} style={{ color: C.dim, fontSize: '9px' }}>
                  Triggers: {I.trigger_count} | Req. research: L{I.req1}/L{I.req2}
                  {I.discovered_by ? (' | Found by: ' + I.discovered_by) : ''}
                </Box>
              </>
            ) : (
              <Box mt={0.5} style={{ color: C.dim, fontSize: '9px' }}>
                Undocumented interaction. Raise research on both anomalies to discover.
              </Box>
            )}
          </Box>
        ))
      )}
    </Panel>
  );
};
