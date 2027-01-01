import { readFile } from "node:fs/promises";
import { execFile } from "node:child_process";
import { promisify } from "node:util";

const exec = promisify(execFile);
export async function run(command, args) {
  const { stdout } = await exec(command, args, { timeout: 2500, maxBuffer: 1024 * 1024 });
  return stdout;
}

export async function ancestors(pid) {
  const result = new Set();
  while (pid > 1 && !result.has(pid)) {
    result.add(pid);
    const stat = await readFile(`/proc/${pid}/stat`, "utf8");
    // comm can contain spaces and parentheses.
    pid = Number(stat.slice(stat.lastIndexOf(")") + 2).split(" ")[1]);
  }
  return result;
}

async function zellijViewers(env, command, read) {
  const output = await command("zellij", ["action", "list-clients"]);
  const [header, ...rows] = output.trim().split("\n");
  if (!header.includes("ZELLIJ_PANE_ID")) return null;
  const panes = rows.map(row => row.trim().split(/\s+/)[1]);
  const target = `terminal_${env.ZELLIJ_PANE_ID}`;
  if (!panes.includes(target)) return [];
  // Zellij's client IDs aren't PIDs. If clients are looking at different
  // panes there's no safe way to associate the right one with a window.
  if (!env.ZELLIJ_SESSION_ID || panes.some(pane => pane !== target)) return null;

  // Follow the local session socket to the attached terminal processes.
  // Unlike argv, this stays correct when Ctrl+F changes the client's session.
  const sockets = await command("lsfd", [
    "--json", "--output", "UNIX.PATH,ENDPOINTS",
    "--filter", 'COMMAND == "zellij" and UNIX.PATH =~ "/zellij/"',
  ]);
  const pids = new Set();
  for (const socket of JSON.parse(sockets).lsfd) {
    if (!socket["unix.path"]?.endsWith(`/${env.ZELLIJ_SESSION_ID}`)) continue;
    for (const endpoint of socket.endpoints) {
      const [pid, name] = endpoint.split(",");
      if (name === "zellij") pids.add(Number(pid));
    }
  }
  // zellij-history subscribes to the socket but isn't a viewing client.
  for (const pid of pids) {
    const argv = await read(`/proc/${pid}/cmdline`, "utf8");
    if (argv.split("\0", 2)[1] === "events") pids.delete(pid);
  }
  return pids.size === panes.length ? [...pids] : null;
}

// null means focus could not be established. Never guess based on window title.
export async function piFocused({ env = process.env, pid = process.pid, command = run, parents = ancestors, read = readFile } = {}) {
  try {
    if (!env.HYPRLAND_INSTANCE_SIGNATURE) return null;
    const windows = JSON.parse(await command("hyprctl", ["-j", "clients"]));
    const active = JSON.parse(await command("hyprctl", ["-j", "activewindow"]));
    const roots = [];
    if (env.ZELLIJ && env.ZELLIJ_PANE_ID) {
      const viewers = await zellijViewers(env, command, read);
      if (viewers === null) return null;
      roots.push(...viewers);
    } else if (env.TMUX && env.TMUX_PANE) {
      // Use the actual attached clients, not the tmux server's ancestry.
      const clients = await command("tmux", ["list-clients", "-F", "#{client_pid}\t#{pane_id}"]);
      for (const line of clients.trim().split("\n")) {
        const [clientPid, pane] = line.split("\t");
        if (pane === env.TMUX_PANE) roots.push(Number(clientPid));
      }
    } else {
      roots.push(pid);
    }
    if (!roots.length) return false; // Detached or another window/pane selected.
    let ambiguous = false;
    for (const root of roots) {
      const lineage = await parents(root);
      const matches = windows.filter(w => lineage.has(w.pid));
      if (!matches.length) { ambiguous = true; continue; }
      if (matches.some(w => w.address === active.address)) {
        // Some terminal emulators share one PID across multiple windows.
        if (matches.length === 1) return true;
        ambiguous = true;
      }
    }
    return ambiguous ? null : false;
  } catch {
    return null;
  }
}
