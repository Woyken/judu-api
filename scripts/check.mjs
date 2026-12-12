import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";
import { parse } from "yaml";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const catalog = JSON.parse(await readFile(resolve(root, "evidence/endpoints.json"), "utf8"));
const document = parse(await readFile(resolve(root, "tsp-output/openapi/openapi.yaml"), "utf8"));

const methods = ["get", "post", "put", "patch", "delete", "head", "options"];

assert.equal(document.servers?.length, 1, "Exactly one HTTP server is expected");
assert.equal(document.servers[0].url, "https://core.judu.lt", "Unexpected API server");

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
  catalogued.set(entry.operationId, entry);
}

for (const id of catalogued.keys()) {
  assert.ok(discovered.has(id), `Catalog operation ${id} is missing from OpenAPI`);
}
for (const id of discovered.keys()) {
  assert.ok(catalogued.has(id), `OpenAPI operation ${id} is missing from the catalog`);
}

for (const [id, entry] of catalogued) {
  const actual = discovered.get(id);
  assert.equal(actual.method, entry.method, `${id}: method mismatch`);
  assert.equal(actual.path, entry.path, `${id}: path mismatch`);
  assert.equal(actual.operation.tags?.[0], entry.tag, `${id}: tag mismatch`);
  assert.ok(actual.operation["x-source"], `${id}: OpenAPI operation lacks x-source extension`);
}

for (const [name, schema] of Object.entries(document.components?.schemas ?? {})) {
  assert.deepEqual(schema.required ?? [], [], `${name}: component schema must not claim required properties`);
  assert.ok(
    schema.additionalProperties === undefined ||
      schema.additionalProperties === true ||
      (typeof schema.additionalProperties === "object" && Object.keys(schema.additionalProperties).length === 0),
    `${name}: component schema must remain open`,
  );
}

const channels = catalog.channels ?? [];
for (const channel of channels) {
  assert.ok(channel.name, "Channel is missing a name");
  assert.ok(channel.url, `Channel ${channel.name} is missing a URL`);
  assert.ok(channel.evidence, `Channel ${channel.name} is missing evidence`);
}

console.log(
  `OK: ${catalogued.size} HTTP operations, ${channels.length} realtime channels, ` +
    `${Object.keys(document.components?.schemas ?? {}).length} component schemas`,
);
