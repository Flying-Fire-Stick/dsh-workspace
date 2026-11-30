#!/usr/bin/env node
// Trae CN plugin MCP launcher for DeepSeek Harness.
//
// Trae installs its bundled plugins under:
//   %USERPROFILE%\.trae-cn\plugins\<registry>\<plugin>\<version>\
// and each plugin that exposes local tools declares them in
//   .trae-plugin/plugin.json  ->  "mcp": "./.mcp.json"
// or directly in .mcp.json.
//
// This script resolves the newest installed version, reads its MCP manifest,
// resolves ${connector.*} / ${ENV} placeholders from the current environment,
// and hands its stdio to the child MCP server so DSH can talk to it directly.
//
// Usage:
//   node launch.mjs <plugin-name> [--server <mcp-server-name>]
//   node launch.mjs --list

import { spawn } from 'node:child_process';
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import path from 'node:path';
import process from 'node:process';

const REGISTRY = process.env.TRAE_PLUGIN_REGISTRY || 'trae-remote-official';
const TRAE_DATA_HOME = process.env.TRAE_DATA_HOME || path.join(homedir(), '.trae-cn');
const PLUGIN_ROOT = path.join(TRAE_DATA_HOME, 'plugins', REGISTRY);

function log(message) {
  process.stderr.write(`[trae-tools] ${message}\n`);
}

function fail(message, code = 2) {
  log(message);
  process.exit(code);
}

function readJson(file) {
  return JSON.parse(readFileSync(file, 'utf8'));
}

function compareVersions(a, b) {
  const pa = a.split(/[.+-]/);
  const pb = b.split(/[.+-]/);
  for (let i = 0; i < Math.max(pa.length, pb.length); i += 1) {
    const na = Number(pa[i]);
    const nb = Number(pb[i]);
    if (Number.isFinite(na) && Number.isFinite(nb)) {
      if (na !== nb) return na - nb;
    } else {
      const sa = pa[i] ?? '';
      const sb = pb[i] ?? '';
      if (sa !== sb) return sa < sb ? -1 : 1;
    }
  }
  return 0;
}

function listVersions(pluginDir) {
  return readdirSync(pluginDir, { withFileTypes: true })
    .filter((entry) => entry.isDirectory() && /^\d+\.\d+\.\d+/.test(entry.name))
    .map((entry) => entry.name)
    .sort(compareVersions);
}

function loadPlugin(pluginName) {
  const pluginDir = path.join(PLUGIN_ROOT, pluginName);
  if (!existsSync(pluginDir)) {
    throw new Error(`plugin "${pluginName}" is not installed under ${pluginDir}`);
  }
  const versions = listVersions(pluginDir);
  if (versions.length === 0) {
    throw new Error(`no version directory found under ${pluginDir}`);
  }
  const version = versions[versions.length - 1];
  const installDir = path.join(pluginDir, version);

  const manifestPath = path.join(installDir, '.trae-plugin', 'plugin.json');
  let manifest = {};
  if (existsSync(manifestPath)) {
    try {
      manifest = readJson(manifestPath);
    } catch (error) {
      throw new Error(`cannot parse ${manifestPath}: ${error.message}`);
    }
  }

  const mcpRel = manifest.mcp || './.mcp.json';
  const mcpPath = path.resolve(installDir, mcpRel);
  if (!existsSync(mcpPath)) {
    throw new Error(`plugin "${pluginName}" has no MCP manifest (${mcpPath})`);
  }
  let mcp;
  try {
    mcp = readJson(mcpPath);
  } catch (error) {
    throw new Error(`cannot parse ${mcpPath}: ${error.message}`);
  }
  return { pluginName, version, installDir, manifest, servers: mcp.mcpServers || {} };
}

function resolvePlaceholders(value) {
  return String(value)
    .replace(/\$\{connector\.([A-Za-z0-9_.-]+)\.([A-Za-z0-9_]+)\}/g, (_, connector, field) => {
      const key = `TRAE_CONNECTOR_${connector.replace(/[^A-Za-z0-9]/g, '_').toUpperCase()}_${field}`;
      return process.env[key] ?? process.env[field] ?? '';
    })
    .replace(/\$\{([A-Za-z_][A-Za-z0-9_]*)\}/g, (_, name) => process.env[name] ?? '');
}

function resolveCommand(command) {
  if (/^node(\.exe)?$/i.test(command)) return process.execPath;
  if (/[\\/]/.test(command) && !path.isAbsolute(command)) {
    return path.resolve(PLUGIN_DIR_FOR_COMMAND, command);
  }
  return command;
}

function resolveArgs(args) {
  return (args || []).map((arg) => {
    const text = resolvePlaceholders(arg);
    if (/^\.\.?[\\/]/.test(text)) return path.resolve(PLUGIN_DIR_FOR_COMMAND, text);
    return text;
  });
}

function collectEnv(manifest, server) {
  const merged = { ...(manifest.env || {}), ...(server.env || {}) };
  const resolved = {};
  for (const [key, value] of Object.entries(merged)) {
    // A token supplied directly in the environment always wins, e.g.
    // MEITU_OAUTH_ACCESS_TOKEN=... before DSH starts.
    if (process.env[key]) {
      resolved[key] = process.env[key];
      continue;
    }
    resolved[key] = Array.isArray(value)
      ? value.map(resolvePlaceholders).find((item) => item.length > 0) || ''
      : resolvePlaceholders(value);
  }
  return resolved;
}

let PLUGIN_DIR_FOR_COMMAND = process.cwd();

function describe(serverName, server) {
  if (server.type && server.type !== 'stdio') {
    return `${serverName}: ${server.type} (remote, not bridged)`;
  }
  return `${serverName}: ${server.command || '?'} ${(server.args || []).join(' ')}`;
}

function printList() {
  const plugins = readdirSync(PLUGIN_ROOT, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();
  const rows = [];
  for (const pluginName of plugins) {
    try {
      const plugin = loadPlugin(pluginName);
      for (const [serverName, server] of Object.entries(plugin.servers)) {
        rows.push({
          plugin: pluginName,
          version: plugin.version,
          local: !server.type || server.type === 'stdio',
          server: serverName,
          detail: describe(serverName, server),
        });
      }
    } catch (error) {
      rows.push({ plugin: pluginName, error: error.message });
    }
  }
  process.stdout.write(`${JSON.stringify(rows, null, 2)}\n`);
}

function main() {
  const argv = process.argv.slice(2);
  if (argv.length === 0) {
    fail('usage: launch.mjs <plugin-name> [--server <name>] | --list');
  }
  if (argv[0] === '--list') {
    printList();
    return;
  }

  const pluginName = argv[0];
  const serverIndex = argv.indexOf('--server');
  const serverName = serverIndex >= 0 ? argv[serverIndex + 1] : undefined;

  let plugin;
  try {
    plugin = loadPlugin(pluginName);
  } catch (error) {
    fail(error.message);
  }
  const entries = Object.entries(plugin.servers);
  if (entries.length === 0) {
    fail(`plugin "${pluginName}" declares no MCP servers`);
  }
  const picked = serverName
    ? entries.find(([name]) => name === serverName)
    : entries[0];
  if (!picked) {
    fail(`server "${serverName}" not found in ${pluginName}; available: ${entries.map(([name]) => name).join(', ')}`);
  }
  const [pickedName, server] = picked;
  if (server.type && server.type !== 'stdio') {
    fail(`plugin "${pluginName}" server "${pickedName}" uses "${server.type}" transport; only local stdio servers are bridged`);
  }
  if (!server.command) {
    fail(`plugin "${pluginName}" server "${pickedName}" has no command`);
  }

  PLUGIN_DIR_FOR_COMMAND = plugin.installDir;
  const command = resolveCommand(server.command);
  const args = resolveArgs(server.args);
  const env = {
    ...process.env,
    ...collectEnv(plugin.manifest, server),
  };

  process.stderr.write(
    `[trae-tools] ${pluginName}@${plugin.version} -> ${pickedName}: ${command} ${args.join(' ')}\n`,
  );

  const child = spawn(command, args, {
    cwd: plugin.installDir,
    env,
    stdio: 'inherit',
    windowsHide: true,
  });

  child.on('error', (error) => fail(`failed to start ${command}: ${error.message}`, 4));
  child.on('exit', (code) => process.exit(code ?? 0));
  for (const signal of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
    process.on(signal, () => {
      if (!child.killed) child.kill(signal);
    });
  }
}

main();
