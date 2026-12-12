import { readFile, writeFile, mkdir } from "node:fs/promises";
import { resolve } from "node:path";
import { parse } from "yaml";

const root = resolve(import.meta.dirname, "..");
const source = resolve(root, "tsp-output/openapi/openapi.yaml");
const outDir = resolve(root, "docs");

const doc = parse(await readFile(source, "utf8"));
const methods = ["get", "post", "put", "patch", "delete", "head", "options"];

const header = (name, value, description) => ({
  name,
  in: "header",
  required: false,
  description,
  schema: { type: "string", default: value },
});

for (const [path, item] of Object.entries(doc.paths ?? {})) {
  for (const method of methods) {
    const operation = item[method];
    if (!operation) continue;

    const host = operation["x-host"];
    if (host) {
      // The browser cannot call http:// from an HTTPS Pages origin. The servers
      // accept TLS on the same host, so use HTTPS for Try It Out and note the
      // client-observed scheme difference.
      const url = host.replace(/^http:\/\//, "https://");
      operation.servers = [
        {
          url,
          description:
            url === host
              ? "Observed client destination"
              : "HTTPS used for browser Try It Out; the client observed plain HTTP for this call.",
        },
      ];
    }

    operation.parameters = operation.parameters ?? [];
    const existing = new Set(operation.parameters.map((p) => `${p.in}:${p.name}`));
    const defaults = [
      header("X-App-Version", "1.10.0", "Client app version header observed in the JUDU 1.10.0 app."),
      header("X-App-Platform", "android", "Client platform header observed in the JUDU Android app."),
      header("Accept", "application/json", "Requested response media type."),
    ];
    for (const parameter of defaults) {
      if (!existing.has(`${parameter.in}:${parameter.name}`)) operation.parameters.push(parameter);
    }
  }
}

doc.info = doc.info ?? {};
doc.info.description = `${doc.info.description ?? ""}

## Try it out

This reference is hosted on GitHub Pages. The JUDU core host does not allow the
Pages origin through CORS, so the browser client routes test requests through
Scalar's public CORS proxy. Use a short-lived test token, not a production
credential. The MTIS host allows the Pages origin directly.

Select **Authorize** and paste a JWT from the app login flow. Requests are sent
to the operation's observed \`x-host\`, not to the global server list.`;

doc["x-tagGroups"] = [
  { name: "Account", tags: ["Authentication", "User"] },
  { name: "Mobility", tags: ["Mobility", "Notifications"] },
  { name: "Gateway", tags: ["Gateway"] },
  { name: "External", tags: ["External"] },
];

await mkdir(outDir, { recursive: true });
await writeFile(resolve(outDir, "openapi.json"), JSON.stringify(doc, null, 2) + "\n");
await writeFile(resolve(outDir, ".nojekyll"), "");
console.log(`Wrote ${resolve(outDir, "openapi.json")} (${Object.keys(doc.paths ?? {}).length} paths)`);
