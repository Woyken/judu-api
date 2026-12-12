import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";
import { parse } from "yaml";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const catalog = JSON.parse(await readFile(resolve(root, "evidence/endpoints.json"), "utf8"));
const gateway = JSON.parse(await readFile(resolve(root, "evidence/gateway-operations.json"), "utf8"));
const gatewayDoc = await readFile(resolve(root, "GATEWAY.md"), "utf8");
const document = parse(await readFile(resolve(root, "tsp-output/openapi/openapi.yaml"), "utf8"));

const methods = ["get", "post", "put", "patch", "delete", "head", "options"];
const expectedServers = ["https://core.judu.lt", "https://mtis2.m-transportas.lt"];
const httpMethods = ["GET", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS"];

// --- servers ---------------------------------------------------------------
assert.equal(document.servers?.length, 2, "Exactly two HTTP servers are expected");
assert.deepEqual(
  document.servers.map((server) => server.url).sort(),
  [...expectedServers].sort(),
  "Unexpected API server list",
);

// --- compile the discovered operations -------------------------------------
const discovered = new Map();
for (const [path, item] of Object.entries(document.paths ?? {})) {
  for (const method of methods) {
    if (!item[method]) continue;
    const operationId = item[method].operationId;
    assert.ok(operationId, `${method.toUpperCase()} ${path} has no operationId`);
    assert.ok(!discovered.has(operationId), `Duplicate operationId ${operationId}`);
    discovered.set(operationId, { method, path, operation: item[method] });
  }
}

// --- validate the catalog --------------------------------------------------
const isAbsoluteHttpUrl = (value) => {
  try {
    const url = new URL(value);
    return url.protocol === "http:" || url.protocol === "https:";
  } catch {
    return false;
  }
};

const catalogued = new Map();
for (const entry of catalog.operations ?? []) {
  assert.ok(entry.operationId, "Catalog entry has no operationId");
  assert.ok(!catalogued.has(entry.operationId), `Duplicate catalog operationId ${entry.operationId}`);
  assert.ok(methods.includes(entry.method), `${entry.operationId}: invalid method ${entry.method}`);
  assert.ok(entry.path?.startsWith("/"), `${entry.operationId}: path must start with /`);
  assert.ok(entry.tag, `${entry.operationId}: missing tag`);
  assert.ok(entry.summary, `${entry.operationId}: missing summary`);
  assert.ok(entry.source?.file, `${entry.operationId}: missing source.file`);
  assert.ok(entry.source?.symbol || entry.source?.offset, `${entry.operationId}: missing source symbol/offset`);
  assert.ok(entry.evidence, `${entry.operationId}: missing evidence`);
  assert.ok(["none", "bearer", "unknown"].includes(entry.auth), `${entry.operationId}: invalid auth`);
  assert.ok(isAbsoluteHttpUrl(entry.host), `${entry.operationId}: host must be an absolute http(s) URL`);
  catalogued.set(entry.operationId, entry);
}

for (const id of catalogued.keys()) {
  assert.ok(discovered.has(id), `Catalog operation ${id} is missing from OpenAPI`);
}
for (const id of discovered.keys()) {
  assert.ok(catalogued.has(id), `OpenAPI operation ${id} is missing from the catalog`);
}

// --- catalog <-> compiled document ----------------------------------------
for (const [id, entry] of catalogued) {
  const actual = discovered.get(id);
  assert.equal(actual.method, entry.method, `${id}: method mismatch`);
  assert.equal(actual.path, entry.path, `${id}: path mismatch`);
  assert.equal(actual.operation.tags?.[0], entry.tag, `${id}: tag mismatch`);
  assert.ok(actual.operation["x-source"], `${id}: OpenAPI operation lacks x-source extension`);

  // x-host is authoritative because OpenAPI paths are host-relative and the
  // @server list cannot express scheme variants or hosts without a server entry.
  assert.ok(actual.operation["x-host"], `${id}: OpenAPI operation lacks x-host extension`);
  assert.equal(actual.operation["x-host"], entry.host, `${id}: x-host does not match catalog host`);

  const parameters = actual.operation.parameters ?? [];
  for (const parameter of parameters) {
    assert.ok(parameter.name, `${id}: parameter without a name`);
    assert.ok(parameter.in, `${id}: parameter ${parameter.name} without a location`);
    if (parameter.in === "path") {
      assert.equal(parameter.required, true, `${id}: path parameter ${parameter.name} must be required`);
    } else {
      assert.notEqual(
        parameter.required,
        true,
        `${id}: ${parameter.in} parameter ${parameter.name} must not claim requiredness`,
      );
    }
  }
}

// --- schema openness -------------------------------------------------------
for (const [name, schema] of Object.entries(document.components?.schemas ?? {})) {
  assert.deepEqual(schema.required ?? [], [], `${name}: component schema must not claim required properties`);
  assert.ok(
    schema.additionalProperties === undefined ||
      schema.additionalProperties === true ||
      (typeof schema.additionalProperties === "object" && Object.keys(schema.additionalProperties).length === 0),
    `${name}: component schema must remain open`,
  );
}

// --- realtime channels -----------------------------------------------------
const channels = catalog.channels ?? [];
const channelUrls = new Set();
for (const channel of channels) {
  assert.ok(channel.name, "Channel is missing a name");
  assert.ok(channel.url, `Channel ${channel.name} is missing a URL`);
  assert.ok(channel.evidence, `Channel ${channel.name} is missing evidence`);
  assert.ok(!channelUrls.has(channel.url), `Duplicate channel URL ${channel.url}`);
  channelUrls.add(channel.url);
}

// --- unresolved notes ------------------------------------------------------
const notes = catalog.notes ?? [];
assert.ok(Array.isArray(notes), "Catalog notes must be an array");
assert.equal(new Set(notes).size, notes.length, "Catalog notes must be unique");
for (const note of notes) {
  assert.ok(typeof note === "string" && note.trim().length > 0, "Catalog note must be a non-empty string");
}

// --- application gateway ---------------------------------------------------
assert.ok(gateway.gateway, "gateway-operations.json is missing the gateway block");
assert.ok(isAbsoluteHttpUrl(gateway.gateway.host), "Gateway host must be an absolute http(s) URL");
assert.ok(gateway.gateway.path?.startsWith("/"), "Gateway path must start with /");
assert.ok(
  httpMethods.includes(String(gateway.gateway.method).toUpperCase()),
  `Gateway method ${gateway.gateway.method} is invalid`,
);
assert.ok(gateway.gateway.requestFields?.length, "Gateway request fields must be listed");

const gatewayOperation = catalogued.get(gateway.gateway.operationId);
assert.ok(gatewayOperation, `Gateway operation ${gateway.gateway.operationId} is missing from the catalog`);
assert.equal(gatewayOperation.path, gateway.gateway.path, "Gateway path differs from its catalog operation");
assert.equal(gatewayOperation.method, String(gateway.gateway.method).toLowerCase(), "Gateway method differs from its catalog operation");
assert.equal(gatewayOperation.host, gateway.gateway.host, "Gateway host differs from its catalog operation");

const targets = gateway.targets ?? [];
assert.ok(targets.length > 0, "No gateway targets are recorded");
const targetIds = new Set();
const targetPaths = new Set();
for (const target of targets) {
  assert.ok(target.id?.trim(), "Gateway target is missing a non-empty id");
  assert.ok(!targetIds.has(target.id), `Duplicate gateway target id ${target.id}`);
  targetIds.add(target.id);

  assert.ok(typeof target.path === "string" && target.path.trim(), `${target.id}: missing target path`);
  assert.match(target.path, /^\/?api\/[A-Za-z0-9_./{}-]+$/, `${target.id}: unexpected target path ${target.path}`);
  const normalizedPath = target.path.replace(/^\/+/, "");
  assert.ok(!targetPaths.has(normalizedPath), `Duplicate gateway target path ${target.path}`);
  targetPaths.add(normalizedPath);

  assert.ok(
    httpMethods.includes(String(target.method).toUpperCase()),
    `${target.id}: invalid gateway method ${target.method}`,
  );
  assert.ok(target.caller?.file, `${target.id}: missing caller.file`);
  assert.ok(target.caller?.symbol, `${target.id}: missing caller.symbol`);
  assert.ok(target.caller?.addr, `${target.id}: missing caller.addr`);
  assert.ok(target.body?.kind, `${target.id}: missing body description`);
  assert.ok(target.evidence, `${target.id}: missing evidence`);

  assert.ok(gatewayDoc.includes(target.path), `${target.id}: ${target.path} is not documented in GATEWAY.md`);
  assert.ok(gatewayDoc.includes(target.id), `${target.id}: target id is not documented in GATEWAY.md`);

  // Gateway targets are proxied inside the gateway request and must never be
  // described as reachable OpenAPI paths on their own.
  for (const [id, entry] of catalogued) {
    assert.notEqual(
      entry.path.replace(/^\/+/, "").toLowerCase(),
      normalizedPath.toLowerCase(),
      `${target.id}: gateway target path collides with OpenAPI operation ${id}`,
    );
  }
}

console.log(
  `OK: ${catalogued.size} HTTP operations, ${targets.length} gateway targets, ` +
    `${channels.length} realtime channels, ${Object.keys(document.components?.schemas ?? {}).length} component schemas`,
);
