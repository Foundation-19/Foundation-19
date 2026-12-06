import { useBackend, useLocalState } from '../backend';
import { Box, Button } from '../components';
import { Window } from '../layouts';
import { ProgramExitButtons } from './common/ProgramExitButtons';

// Same palette as the lobby terminal / character setup.
const C = {
  bg: '#0a0a0c',
  panel: '#101013',
  panelAlt: '#141418',
  border: '#2a2a31',
  borderLit: '#3c3c46',
  redLine: '#5a1010',
  redBright: '#cc2222',
  amber: '#e0a030',
  text: '#c9c9cf',
  textHi: '#ffffff',
  textDim: '#7a7a85',
  good: '#3ddc3d',
  mono: '"Consolas", "Courier New", monospace',
};

// Department colours. Matched by substring so "Research" / "Science" and
// similar names both work; anything unknown cycles through the fallbacks.
const DEPT_COLORS = [
  ['command', C.amber],
  ['security', '#d46a6a'],
  ['research', '#7ab8d4'],
  ['science', '#7ab8d4'],
  ['medical', '#d4a0a0'],
  ['engineering', '#d4b87a'],
  ['service', '#a0c8a0'],
  ['civilian', '#a0c8a0'],
  ['supply', '#c8a07a'],
  ['logistics', '#c8a07a'],
  ['silicon', '#a0a0e0'],
];
const FALLBACK_COLORS = ['#7ab8d4', '#d4a0a0', '#a0c8a0', '#c8a07a', '#a0a0e0', '#d4b87a'];

const deptColor = (name, index) => {
  const n = String(name).toLowerCase();
  for (let i = 0; i < DEPT_COLORS.length; i++) {
    if (n.indexOf(DEPT_COLORS[i][0]) !== -1) {
      return DEPT_COLORS[i][1];
    }
  }
  return FALLBACK_COLORS[index % FALLBACK_COLORS.length];
};

// --- Data -----------------------------------------------------------------
// The backend may send either a structured `manifest` list
// ([{ name, members: [{ name, rank, active }] }]) or the legacy
// `crew_manifest` HTML table. Normalise both into the structured form.

const parseManifestHtml = (html) => {
  if (!html || typeof DOMParser === 'undefined') {
    return null;
  }
  try {
    const doc = new DOMParser().parseFromString('<div>' + html + '</div>', 'text/html');
    const rows = doc.getElementsByTagName('tr');
    const depts = [];
    let cur = null;
    for (let i = 0; i < rows.length; i++) {
      const ths = rows[i].getElementsByTagName('th');
      const tds = rows[i].getElementsByTagName('td');
      if (ths.length === 1 && tds.length === 0) {
        // Department header row.
        cur = { name: ths[0].textContent.trim(), members: [] };
        depts.push(cur);
      } else if (tds.length >= 2) {
        if (!cur) {
          cur = { name: 'Crew', members: [] };
          depts.push(cur);
        }
        const status = tds[2] ? tds[2].textContent.trim() : '';
        cur.members.push({
          name: tds[0].textContent.trim(),
          rank: tds[1].textContent.trim(),
          active: !status || !/inactive|ssd|away|offline/i.test(status),
        });
      }
    }
    const total = depts.reduce((n, d) => n + d.members.length, 0);
    return total ? depts : null;
  } catch (e) {
    return null;
  }
};

const normalizeManifest = (data) => {
  if (data.manifest && data.manifest.length) {
    return data.manifest.map((d) => ({
      name: String(d.name),
      members: (d.members || []).map((m) => ({
        name: String(m.name),
        rank: String(m.rank || ''),
        active: m.active === undefined ? true : !!m.active,
      })),
    }));
  }
  return parseManifestHtml(data.crew_manifest);
};

// --- Small pieces ---------------------------------------------------------

const Highlight = (props) => {
  const { text, q } = props;
  const i = q ? text.toLowerCase().indexOf(q) : -1;
  if (i < 0) {
    return <span>{text}</span>;
  }
  return (
    <span>
      {text.slice(0, i)}
      <span style={{ color: C.bg, background: C.amber }}>
        {text.slice(i, i + q.length)}
      </span>
      {text.slice(i + q.length)}
    </span>
  );
};

const Chip = (props) => {
  const { label, count, color, selected, onClick } = props;
  return (
    <div
      onClick={onClick}
      style={{
        display: 'inline-block',
        cursor: 'pointer',
        padding: '2px 8px',
        margin: '0 4px 4px 0',
        fontSize: '10px',
        letterSpacing: '0.06em',
        textTransform: 'uppercase',
        color: selected ? C.textHi : C.textDim,
        background: selected ? 'rgba(255,255,255,0.07)' : 'transparent',
        border: '1px solid ' + (selected ? color : C.border),
        borderLeft: '3px solid ' + color,
      }}>
      {label}
      {count !== undefined ? (
        <span style={{ color: color, marginLeft: '6px' }}>{count}</span>
      ) : null}
    </div>
  );
};

// Focus the search box when the window opens.
const bindSearch = (el) => {
  if (el) {
    el.focus();
  }
};

// --- Window ---------------------------------------------------------------

export const CrewManifest = (props, context) => {
  const { act, data } = useBackend(context);
  const showExit = data && data.PC_showexitprogram;

  const [query, setQuery] = useLocalState(context, 'cm.query', '');
  const [selDept, setSelDept] = useLocalState(context, 'cm.dept', '');
  const [activeOnly, setActiveOnly] = useLocalState(context, 'cm.activeOnly', false);
  const [collapsed, setCollapsed] = useLocalState(context, 'cm.collapsed', {});

  const depts = normalizeManifest(data || {});
  const q = query.trim().toLowerCase();

  let body;
  if (!depts) {
    if (data && data.crew_manifest) {
      // Unrecognised HTML layout: show it as-is rather than nothing.
      body = (
        <Box style={{ padding: '10px' }}>
          <Box dangerouslySetInnerHTML={{ __html: data.crew_manifest }} />
        </Box>
      );
    } else {
      body = (
        <Box style={{ padding: '30px 10px', textAlign: 'center', color: C.textDim }}>
          <Box style={{ fontSize: '12px', color: C.amber }}>NO CREW RECORDS ON FILE</Box>
          <Box mt={1} style={{ fontSize: '10px' }}>
            The roster fills in once the crew is assigned and spawned.
          </Box>
        </Box>
      );
    }
  } else {
    const total = depts.reduce((n, d) => n + d.members.length, 0);
    const activeTotal = depts.reduce(
      (n, d) => n + d.members.filter((m) => m.active).length, 0);

    // Apply filters; keep each department's original colour index.
    const visible = [];
    depts.forEach((d, i) => {
      if (selDept && d.name !== selDept) {
        return;
      }
      const members = d.members.filter((m) => (
        (!activeOnly || m.active)
        && (!q || (m.name + ' ' + m.rank).toLowerCase().indexOf(q) !== -1)
      ));
      visible.push({ name: d.name, color: deptColor(d.name, i), members: members });
    });
    const shown = visible.reduce((n, d) => n + d.members.length, 0);
    const filtering = !!(q || selDept || activeOnly);

    const toggleDept = (name) => {
      setCollapsed(Object.assign({}, collapsed, { [name]: !collapsed[name] }));
    };
    const setAllCollapsed = (value) => {
      const next = {};
      depts.forEach((d) => {
        next[d.name] = value;
      });
      setCollapsed(next);
    };
    const clearFilters = () => {
      setQuery('');
      setSelDept('');
      setActiveOnly(false);
    };

    body = (
      <Box>
        {/* Header */}
        <Box style={{
          display: 'flex',
          alignItems: 'flex-end',
          justifyContent: 'space-between',
          padding: '10px 10px 8px',
          borderBottom: '2px solid ' + C.redLine,
        }}>
          <Box>
            <Box style={{ color: C.amber, letterSpacing: '0.15em', fontWeight: 'bold' }}>
              CREW MANIFEST
            </Box>
            <Box style={{ color: C.textDim, fontSize: '9px' }}>
              SCP FOUNDATION — SITE-53 PERSONNEL ROSTER
            </Box>
            <Box style={{ color: C.textDim, fontSize: '9px' }}>
              LIVE FEED | CLASSIFIED
            </Box>
          </Box>
          <Box style={{ textAlign: 'right' }}>
            <Box style={{ fontSize: '20px', color: C.good, lineHeight: '1' }}>
              {activeTotal}
              <span style={{ fontSize: '11px', color: C.textDim }}> / {total}</span>
            </Box>
            <Box style={{ fontSize: '9px', color: C.textDim, letterSpacing: '0.1em' }}>
              ACTIVE / ON FILE
            </Box>
          </Box>
        </Box>

        {/* Toolbar: sticks to the top while the list scrolls */}
        <Box style={{
          position: 'sticky',
          top: 0,
          zIndex: 5,
          padding: '8px 10px 4px',
          background: C.bg,
          borderBottom: '1px solid ' + C.border,
        }}>
          <div style={{ display: 'flex', alignItems: 'center', marginBottom: '6px' }}>
            <span style={{ color: C.amber, marginRight: '6px', fontSize: '11px' }}>SEARCH &gt;</span>
            <input
              ref={bindSearch}
              type="text"
              value={query}
              placeholder="name or rank..."
              autocomplete="off"
              onInput={(e) => setQuery(e.target.value)}
              style={{
                flex: '1 1 auto',
                minWidth: 0,
                padding: '3px 6px',
                background: C.panel,
                border: '1px solid ' + C.borderLit,
                outline: 'none',
                color: C.textHi,
                caretColor: C.amber,
                fontFamily: C.mono,
                fontSize: '11px',
              }} />
            {query ? (
              <span style={{ marginLeft: '6px' }}>
                <Button content="x" onClick={() => setQuery('')} />
              </span>
            ) : null}
          </div>

          {/* Department chips */}
          <Box>
            <Chip
              label="All"
              count={total}
              color={C.textDim}
              selected={!selDept}
              onClick={() => setSelDept('')} />
            {depts.map((d, i) => (
              <Chip
                key={d.name}
                label={d.name}
                count={d.members.length}
                color={deptColor(d.name, i)}
                selected={selDept === d.name}
                onClick={() => setSelDept(selDept === d.name ? '' : d.name)} />
            ))}
          </Box>

          {/* Distribution bar: one segment per department */}
          <div style={{ display: 'flex', height: '5px', margin: '2px 0 6px', background: C.panel }}>
            {depts.map((d, i) => (
              <div
                key={d.name}
                title={d.name + ': ' + d.members.length}
                style={{
                  flex: d.members.length + ' 1 0%',
                  background: deptColor(d.name, i),
                  opacity: selDept && selDept !== d.name ? 0.25 : 1,
                }} />
            ))}
          </div>

          {/* Secondary controls + result count */}
          <div style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            fontSize: '10px',
            color: C.textDim,
            paddingBottom: '2px',
          }}>
            <span>
              SHOWING <span style={{ color: C.amber }}>{shown}</span> OF {total}
            </span>
            <span>
              <Button
                content="Active only"
                selected={activeOnly}
                onClick={() => setActiveOnly(!activeOnly)} />
              <Button content="Collapse all" onClick={() => setAllCollapsed(true)} />
              <Button content="Expand all" onClick={() => setAllCollapsed(false)} />
              {filtering ? (
                <Button content="Reset" color="bad" onClick={clearFilters} />
              ) : null}
            </span>
          </div>
        </Box>

        {/* Roster */}
        <Box style={{ padding: '8px 10px 14px' }}>
          {shown === 0 ? (
            <Box style={{ padding: '24px 0', textAlign: 'center', color: C.textDim }}>
              <Box style={{ color: C.amber, fontSize: '12px' }}>NO MATCHING PERSONNEL</Box>
              <Box mt={1} style={{ fontSize: '10px' }}>
                Try a different search, or clear the filters.
              </Box>
              <Box mt={2}>
                <Button content="Clear filters" onClick={clearFilters} />
              </Box>
            </Box>
          ) : null}
          {visible.map((d) => {
            if (!d.members.length) {
              return null;
            }
            // A search always expands everything so matches are never hidden.
            const isCollapsed = !q && !!collapsed[d.name];
            const activeCount = d.members.filter((m) => m.active).length;
            return (
              <Box key={d.name} mb={2}>
                <div
                  onClick={() => toggleDept(d.name)}
                  style={{
                    display: 'flex',
                    alignItems: 'center',
                    cursor: 'pointer',
                    padding: '4px 6px',
                    background: C.panelAlt,
                    borderLeft: '3px solid ' + d.color,
                    borderBottom: '1px solid ' + C.border,
                  }}>
                  <span style={{ color: d.color, width: '14px', fontSize: '10px' }}>
                    {isCollapsed ? '▸' : '▾'}
                  </span>
                  <span style={{
                    color: d.color,
                    fontSize: '11px',
                    fontWeight: 'bold',
                    letterSpacing: '0.1em',
                    textTransform: 'uppercase',
                    flex: '1 1 auto',
                  }}>
                    {d.name}
                  </span>
                  <span style={{ fontSize: '10px', color: C.textDim }}>
                    <span style={{ color: C.good }}>{activeCount}</span>
                    {' / '}{d.members.length}
                  </span>
                </div>
                {isCollapsed ? null : d.members.map((m, mi) => (
                  <div
                    key={mi}
                    style={{
                      display: 'flex',
                      alignItems: 'center',
                      fontSize: '11px',
                      padding: '2px 6px 2px 20px',
                      background: mi % 2 ? 'rgba(255,255,255,0.025)' : 'transparent',
                      color: m.active ? C.text : C.textDim,
                    }}>
                    <span style={{
                      width: '14px',
                      fontSize: '9px',
                      color: m.active ? C.good : C.textDim,
                    }}>
                      {m.active ? '●' : '○'}
                    </span>
                    <span style={{
                      width: '46%',
                      overflow: 'hidden',
                      whiteSpace: 'nowrap',
                      textOverflow: 'ellipsis',
                    }}>
                      <Highlight text={m.name} q={q} />
                    </span>
                    <span style={{
                      flex: '1 1 auto',
                      overflow: 'hidden',
                      whiteSpace: 'nowrap',
                      textOverflow: 'ellipsis',
                      color: C.textDim,
                    }}>
                      <Highlight text={m.rank} q={q} />
                    </span>
                    <span style={{
                      fontSize: '9px',
                      letterSpacing: '0.08em',
                      color: m.active ? C.good : C.textDim,
                    }}>
                      {m.active ? 'ACTIVE' : 'INACTIVE'}
                    </span>
                  </div>
                ))}
              </Box>
            );
          })}
        </Box>
      </Box>
    );
  }

  return (
    <Window
      theme="scp_terminal"
      width={560}
      height={640}
      resizable
      buttons={showExit ? <ProgramExitButtons act={act} /> : undefined}>
      <Window.Content scrollable>
        <Box style={{
          background: C.bg,
          minHeight: '100%',
          fontFamily: C.mono,
          color: C.text,
        }}>
          {body}
        </Box>
      </Window.Content>
    </Window>
  );
};
