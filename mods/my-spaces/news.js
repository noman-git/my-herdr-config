// What waits for you in each space. No Herdr imports, so node can test it.

const ASKS = ["blocked", "failed", "error"];

// What waits in space `w`: { asks, fresh }. An agent that asks or failed, and a run that needs you, count in `asks`.
// An agent that finished and you have not opened, and a pilot with a new answer, count in `fresh`.
// `agents`: agents(), `status`: each terminal's status by address, `runs`: Agent Flows' shared runs, `canvasOf`: a
// tab's shared Agent Flows canvas. A pilot and the agents of a run count through their canvas and run only.
export function newsOf(w, { agents, status, runs, canvasOf }) {
  let asks = 0, fresh = 0;
  const inFlow = new Set();
  for (const r of runs) {
    for (const a of r.agents ?? []) inFlow.add(a.terminal);
    if (r.spaceId === w.id && r.status === "needs") asks++;
  }
  for (const tab of w.tabs ?? []) {
    const canvas = canvasOf(tab.id);
    if (!canvas?.pilot) continue;
    inFlow.add(canvas.pilot);
    if (ASKS.includes(status.get(canvas.pilot))) asks++;
    else if (canvas.unread) fresh++;
  }
  for (const a of agents) {
    if (a.space !== w.id || inFlow.has(a.address)) continue;
    if (ASKS.includes(a.status)) asks++;
    else if (a.status === "done") fresh++;
  }
  return { asks, fresh };
}

export const sum = (list) => list.reduce((n, x) => ({ asks: n.asks + x.asks, fresh: n.fresh + x.fresh }), { asks: 0, fresh: 0 });

// The words of a badge's tooltip: "2 need you · 1 new".
export const words = ({ asks, fresh }) => [asks && `${asks} need${asks === 1 ? "s" : ""} you`, fresh && `${fresh} new`].filter(Boolean).join(" · ");
