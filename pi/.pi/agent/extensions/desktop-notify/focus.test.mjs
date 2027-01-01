import { test } from "node:test";
import assert from "node:assert/strict";
import { piFocused } from "./focus.mjs";

const terminal = { pid: 10, address: "terminal" };
const browser = { pid: 20, address: "browser" };
function fixture({ active = terminal, clients = "30\t%43", windows = [terminal, browser], tmux = true, fail = false } = {}) {
  return {
    env: { HYPRLAND_INSTANCE_SIGNATURE: "test", ...(tmux ? { TMUX: "test", TMUX_PANE: "%43" } : {}) },
    pid: 30,
    parents: async () => new Set([30, 10]),
    command: async (name, args) => {
      if (fail) throw new Error("Unavailable");
      if (name === "tmux") return clients;
      return JSON.stringify(args[1] === "clients" ? windows : active);
    },
  };
}
test("focused terminal and Pi pane", async () => assert.equal(await piFocused(fixture()), true));
test("another application focused", async () => assert.equal(await piFocused(fixture({ active: browser })), false));
test("another tmux pane selected", async () => assert.equal(await piFocused(fixture({ clients: "30\t%44" })), false));
test("detached tmux", async () => assert.equal(await piFocused(fixture({ clients: "" })), false));
test("direct terminal without tmux", async () => assert.equal(await piFocused(fixture({ tmux: false })), true));
test("unavailable compositor is unknown", async () => assert.equal(await piFocused(fixture({ fail: true })), null));
test("shared terminal PID is ambiguous", async () => assert.equal(await piFocused(fixture({ windows: [terminal, { pid: 10, address: "other" }] })), null));
test("another attached client displays Pi", async () => assert.equal(await piFocused(fixture({ clients: "99\t%44\n30\t%43" })), true));

function zellijFixture({ active, panes = ["terminal_0"], endpoints = ["30,zellij,5rw", "30,zellij,6rw"] } = {}) {
  const base = fixture({ active, tmux: false });
  return {
    ...base,
    env: { ...base.env, ZELLIJ: "0", ZELLIJ_PANE_ID: "0", ZELLIJ_SESSION_ID: "abc123" },
    read: async path => path === "/proc/31/cmdline" ? "zellij\0events\0--type\0tab_focused\0" : "zellij\0attach\0root\0",
    pid: 99, // Pi is a descendant of the server, not the viewing client.
    parents: async pid => new Set([pid, pid === 30 ? terminal.pid : browser.pid]),
    command: async (name, args) => {
      if (name === "zellij") return [
        "CLIENT_ID  ZELLIJ_PANE_ID RUNNING_COMMAND",
        ...panes.map((pane, i) => `${i + 1}          ${pane}     pi`),
      ].join("\n");
      if (name === "lsfd") return JSON.stringify({ lsfd: [
        { "unix.path": "/run/user/1000/zellij/contract_version_1/other", endpoints: ["42,zellij,9rw"] },
        { "unix.path": "/run/user/1000/zellij/contract_version_1/abc123", endpoints },
      ] });
      return base.command(name, args);
    },
  };
}

test("Zellij uses the viewing client, not the server", async () => assert.equal(await piFocused(zellijFixture()), true));
test("Zellij terminal in background", async () => assert.equal(await piFocused(zellijFixture({ active: browser })), false));
test("another Zellij pane selected", async () => assert.equal(await piFocused(zellijFixture({ panes: ["terminal_1"] })), false));
test("detached Zellij", async () => assert.equal(await piFocused(zellijFixture({ panes: [] })), false));
test("unidentified Zellij client is unknown", async () => assert.equal(await piFocused(zellijFixture({ endpoints: [] })), null));
test("Zellij clients on different panes are ambiguous", async () => {
  assert.equal(await piFocused(zellijFixture({ panes: ["terminal_0", "terminal_1"] })), null);
});

test("Zellij history listener is not a second viewer", async () => {
  const endpoints = ["30,zellij,5rw", "31,zellij,6rw"];
  assert.equal(await piFocused(zellijFixture({ endpoints })), true);
  assert.equal(await piFocused(zellijFixture({ endpoints, active: browser })), false);
});
test("unexplained extra Zellij clients remain ambiguous", async () => {
  assert.equal(await piFocused(zellijFixture({ endpoints: ["30,zellij,5rw", "32,zellij,6rw"] })), null);
});
