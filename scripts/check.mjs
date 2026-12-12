import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import { dirname, resolve } from "node:path";
import { parse } from "yaml";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const catalog = JSON.parse(await readFile(resolve(root, "evidence/endpoints.json"), "utf8"));
const gateway = JSON.parse(await readFile(resolve(root, "evidence/gateway-operations.json"), "utf8"));
const gatewayDoc = await readFile(resolve(root, "GATEWAY.md"), "utf8");
const realtimeDoc = await readFile(resolve(root, "REALTIME.md"), "utf8");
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

  // The catalog auth disposition must match the compiled security requirement:
  // bearer operations carry @useAuth, none/unknown operations carry none.
  const operationSecurity = actual.operation.security;
  const hasSecurity = Array.isArray(operationSecurity) && operationSecurity.length > 0;
  assert.equal(
    hasSecurity,
    entry.auth === "bearer",
    `${id}: auth disposition ${entry.auth} does not match the compiled security requirement`,
  );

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

// --- typed responses and request fields ------------------------------------
const schemas = document.components?.schemas ?? {};
const refName = (schema) => (schema?.$ref ? schema.$ref.split("/").pop() : undefined);

for (const [id, entry] of catalogued) {
  const actual = discovered.get(id);
  const response = entry.response;
  assert.ok(response, `${id}: catalog entry lacks a response block`);
  assert.ok(
    ["model", "array", "ignored"].includes(response.kind),
    `${id}: response.kind must be model, array or ignored`,
  );
  assert.ok(response.model, `${id}: response.model is required`);
  assert.ok(schemas[response.model], `${id}: response model ${response.model} is not in the compiled schemas`);
  assert.ok(response.evidence, `${id}: response evidence is required`);

  // Every declared response of the operation must carry a non-empty typed schema.
  const responses = Object.values(actual.operation.responses ?? {});
  assert.ok(responses.length > 0, `${id}: operation has no responses`);
  for (const item of responses) {
    for (const [mediaType, media] of Object.entries(item.content ?? {})) {
      const schema = media?.schema;
      assert.ok(schema && Object.keys(schema).length > 0, `${id}: ${mediaType} response has an empty schema`);
      const name = refName(schema);
      assert.notEqual(name, "UnresolvedResponse", `${id}: response still uses UnresolvedResponse`);
      assert.ok(name || schema.type, `${id}: ${mediaType} response schema has no type or $ref`);
    }
  }

  const compareFields = (modelName, fields, label) => {
    const schema = schemas[modelName];
    assert.ok(schema, `${id}: ${label} model ${modelName} is not in the compiled schemas`);
    const properties = Object.keys(schema.properties ?? {});
    const fromCatalog = Object.keys(fields ?? {});
    assert.deepEqual(
      fromCatalog.sort(),
      properties.sort(),
      `${id}: ${label} model ${modelName} fields differ from the catalog`,
    );
    for (const [fieldName, field] of Object.entries(fields ?? {})) {
      assert.ok(field.type, `${id}: ${label} ${modelName}.${fieldName} lacks a type`);
      assert.notEqual(field.type, "unknown", `${id}: ${label} ${modelName}.${fieldName} type is unknown`);
      assert.ok(field.evidence, `${id}: ${label} ${modelName}.${fieldName} lacks evidence`);
    }
  };

  if (response.kind !== "ignored") {
    compareFields(response.model, response.fields, "response");
    for (const nested of response.nested ?? []) {
      assert.ok(nested.model, `${id}: nested response entry lacks a model name`);
      compareFields(nested.model, nested.fields, "nested");
    }
  }

  // The declared response kind must match the compiled response schema.
  const compiled = responses.flatMap((item) => Object.values(item.content ?? {}).map((media) => media.schema));
  if (response.kind === "array") {
    const arraySchema = compiled.find((schema) => schema?.type === "array");
    assert.ok(arraySchema, `${id}: response.kind is array but the compiled schema is not an array`);
    assert.equal(refName(arraySchema.items), response.model, `${id}: array items do not reference ${response.model}`);
  } else {
    const match = compiled.find((schema) => refName(schema) === response.model);
    assert.ok(match, `${id}: compiled response does not reference ${response.model}`);
  }

  // Request body and query fields must be typed.
  for (const [fieldName, field] of Object.entries(entry.request?.body?.fields ?? {})) {
    assert.ok(field.type, `${id}: request body field ${fieldName} lacks a type`);
    assert.notEqual(field.type, "unknown", `${id}: request body field ${fieldName} type is unknown`);
  }
  for (const parameter of entry.request?.query ?? []) {
    assert.ok(parameter.name, `${id}: query parameter lacks a name`);
    assert.ok(parameter.type, `${id}: query parameter ${parameter.name} lacks a type`);
    assert.notEqual(parameter.type, "unknown", `${id}: query parameter ${parameter.name} type is unknown`);
  }

  const bodySchema = refName(actual.operation.requestBody?.content?.["application/json"]?.schema);
  if (bodySchema) {
    assert.deepEqual(
      Object.keys(schemas[bodySchema]?.properties ?? {}).sort(),
      Object.keys(entry.request?.body?.fields ?? {}).sort(),
      `${id}: request body fields differ between the catalog and ${bodySchema}`,
    );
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
const wireTypes = ["varint", "length-delimited", "fixed32", "fixed64"];
for (const channel of channels) {
  assert.ok(channel.name, "Channel is missing a name");
  assert.ok(channel.url, `Channel ${channel.name} is missing a URL`);
  assert.ok(channel.evidence, `Channel ${channel.name} is missing evidence`);
  assert.ok(!channelUrls.has(channel.url), `Duplicate channel URL ${channel.url}`);
  channelUrls.add(channel.url);
  assert.ok(realtimeDoc.includes(channel.url), `Channel ${channel.name}: URL is not documented in REALTIME.md`);

  const messages = channel.messages;
  assert.ok(messages, `Channel ${channel.name} is missing messages`);
  assert.equal(messages.kind, "protobuf", `Channel ${channel.name}: messages.kind must be protobuf`);
  assert.ok(messages.evidence, `Channel ${channel.name}: messages are missing evidence`);

  const framing = messages.framing ?? {};
  for (const direction of ["clientToServer", "serverToClient"]) {
    assert.ok(framing[direction]?.encoding, `Channel ${channel.name}: missing ${direction} encoding`);
    assert.ok(framing[direction]?.format, `Channel ${channel.name}: missing ${direction} format`);
    assert.ok(framing[direction]?.evidence, `Channel ${channel.name}: missing ${direction} evidence`);
  }

  const clientMessages = messages.clientMessages ?? [];
  assert.ok(clientMessages.length > 0, `Channel ${channel.name}: no client messages recorded`);
  for (const message of clientMessages) {
    assert.ok(message.name, `Channel ${channel.name}: client message without a name`);
    assert.ok(message.encoding, `Channel ${channel.name}/${message.name}: missing encoding`);
    assert.ok(message.evidence, `Channel ${channel.name}/${message.name}: missing evidence`);
    const fieldNames = Object.keys(message.fields ?? {});
    assert.ok(fieldNames.length > 0, `Channel ${channel.name}/${message.name}: no fields recorded`);
    for (const fieldName of fieldNames) {
      assert.ok(
        realtimeDoc.includes(`\`${fieldName}\``),
        `Channel ${channel.name}/${message.name}: field ${fieldName} is not documented in REALTIME.md`,
      );
    }
  }

  const serverMessages = messages.serverMessages ?? [];
  assert.ok(serverMessages.length > 0, `Channel ${channel.name}: no server messages recorded`);
  const messageNames = new Set();
  for (const message of serverMessages) {
    assert.ok(message.name, `Channel ${channel.name}: server message without a name`);
    assert.ok(!messageNames.has(message.name), `Duplicate server message ${message.name}`);
    messageNames.add(message.name);
    assert.ok(
      realtimeDoc.includes(`\`${message.name}\``),
      `Channel ${channel.name}: message ${message.name} is not documented in REALTIME.md`,
    );
    assert.ok(Array.isArray(message.fields) && message.fields.length > 0, `${message.name}: no fields recorded`);
    const numbers = new Set();
    const names = new Set();
    for (const field of message.fields) {
      assert.ok(Number.isInteger(field.number) && field.number > 0, `${message.name}: invalid field number`);
      assert.ok(!numbers.has(field.number), `${message.name}: duplicate field number ${field.number}`);
      numbers.add(field.number);
      assert.ok(typeof field.name === "string" && field.name.length > 0, `${message.name}: field without a name`);
      assert.ok(!names.has(field.name), `${message.name}: duplicate field name ${field.name}`);
      names.add(field.name);
      assert.ok(field.type, `${message.name}.${field.name}: missing type`);
      assert.ok(wireTypes.includes(field.wireType), `${message.name}.${field.name}: invalid wire type`);
      assert.ok(field.evidence, `${message.name}.${field.name}: missing evidence`);
      assert.ok(
        realtimeDoc.includes(`\`${field.name}\``),
        `${message.name}.${field.name}: field is not documented in REALTIME.md`,
      );
    }
  }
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

  assert.ok(
    target.body.fields && typeof target.body.fields === "object" && !Array.isArray(target.body.fields),
    `${target.id}: typed body fields must be an object map`,
  );
  for (const [fieldName, field] of Object.entries(target.body.fields)) {
    assert.ok(field.type, `${target.id}: body field ${fieldName} lacks a type`);
    assert.notEqual(field.type, "unknown", `${target.id}: body field ${fieldName} type is unknown`);
    assert.ok(field.evidence, `${target.id}: body field ${fieldName} lacks evidence`);
    for (const [itemName, item] of Object.entries(field.itemFields ?? {})) {
      assert.ok(item.type, `${target.id}: body field ${fieldName}[].${itemName} lacks a type`);
      assert.notEqual(item.type, "unknown", `${target.id}: body field ${fieldName}[].${itemName} type is unknown`);
      assert.ok(item.evidence, `${target.id}: body field ${fieldName}[].${itemName} lacks evidence`);
    }
  }

  assert.ok(gatewayDoc.includes(target.path), `${target.id}: ${target.path} is not documented in GATEWAY.md`);
  assert.ok(gatewayDoc.includes(target.id), `${target.id}: target id is not documented in GATEWAY.md`);

  // Target ids and operationIds share one namespace for readers of the catalog.
  assert.ok(
    !catalogued.has(target.id),
    `${target.id}: gateway target id collides with an OpenAPI operationId`,
  );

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

// --- gateway response shapes -----------------------------------------------
const responseKinds = ["map", "array", "model", "scalar", "void", "binary"];
const builtinResponses = new Set(["GatewayResponse", "String", "float64", "bytes", "void"]);
const responseModels = gateway.responseModels ?? {};
const responseDoc = gatewayDoc.slice(gatewayDoc.indexOf("## Response shapes"));
for (const target of targets) {
  assert.ok(target.response, `${target.id}: missing response shape`);
  assert.ok(responseKinds.includes(target.response.kind), `${target.id}: invalid response kind`);
  assert.ok(target.response.model, `${target.id}: missing response model`);
  assert.ok(target.response.evidence, `${target.id}: missing response evidence`);
  assert.ok(target.repositoryReturn, `${target.id}: missing repository return type`);
  if (!builtinResponses.has(target.response.model)) {
    assert.ok(responseModels[target.response.model], `${target.id}: response model ${target.response.model} is not declared`);
  }
  const row = `| ${target.id} | ${target.response.kind} \`${target.response.model}\` | \`${target.repositoryReturn}\` |`;
  assert.ok(responseDoc.includes(row), `${target.id}: missing or stale response row in GATEWAY.md`);
}
for (const [name, model] of Object.entries(responseModels)) {
  assert.ok(model.evidence, `gateway response model ${name}: missing evidence`);
  const fields = Object.entries(model.fields ?? {});
  if (!model.open) assert.ok(fields.length > 0, `gateway response model ${name}: no fields traced`);
  for (const [fieldName, field] of fields) {
    assert.ok(field.type, `gateway response model ${name}.${fieldName}: missing type`);
    assert.notEqual(field.type, "unknown", `gateway response model ${name}.${fieldName}: type is unknown`);
    assert.ok(field.evidence, `gateway response model ${name}.${fieldName}: missing evidence`);
  }
  assert.ok(responseDoc.includes(`### \`${name}\``), `gateway response model ${name}: missing section in GATEWAY.md`);
}

const messageCount = channels.reduce((total, channel) => total + (channel.messages?.serverMessages?.length ?? 0), 0);
console.log(
  `OK: ${catalogued.size} HTTP operations, ${targets.length} gateway targets, ` +
    `${channels.length} realtime channels (${messageCount} server message types), ` +
    `${Object.keys(document.components?.schemas ?? {}).length} component schemas`,
);
