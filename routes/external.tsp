using TypeSpec.Http;
using TypeSpec.OpenAPI;

namespace Judu;

@route("/api-xml/")
@get
@tag("External")
@summary("Look up Lithuanian company details by company code")
@extension("x-host", "https://rekvizitai.vz.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/data/api/algo_api.dart",
    symbol: "getCompanyData",
    addr: "0xb964a0",
    evidence: "Query map apiKey/clientId/method/code at 0xb964d8-0xb96528; Uri._makeHttpUri('https','rekvizitai.vz.lt','api-xml/') at 0xb96554; public Dio at 0xb9655c; XML parsed at 0xb965f0",
  }
)
@doc("""
  The client calls a third-party company registry, not a JUDU host, with the
  unauthenticated Dio instance. Query parameters observed in the client are
  apiKey (a hardcoded credential, deliberately not reproduced here), clientId=1,
  method=companyDetails and code (the company code entered on the registration
  page). The response is XML parsed by CompanyData.fromXml.
  """)
op GetCompanyData(
  @query apiKey?: string,
  @query clientId?: string,
  @query method?: string,
  @query code?: string,
): {
  @header contentType: "*/*";
  @body body: CompanyData;
};

@route("/styles/bright/style.json")
@get
@tag("External")
@summary("Fetch the vector map style document")
@extension("x-host", "https://maps.judu.lt")
@extension(
  "x-source",
  #{
    file: "package:judu/main.dart",
    symbol: "MapStyleProvider closure",
    addr: "0xbf472c",
    evidence: "StyleReader(url, headers: const {}) at 0xbf4744-0xbf4764; StyleReader.read 0xbf4e1c fetches via package:http (_Loader._fetch 0xbf6c04)",
  }
)
@doc("""
  The map widget loads this Mapbox GL style document over HTTPS GET with no
  Authorization header. The style then references further maps.judu.lt assets
  (vector source JSON, sprite, glyphs) whose URLs come from the document rather
  than from client literals.
  """)
op GetMapStyle(): MapStyleDocument;
