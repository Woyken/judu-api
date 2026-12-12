# Security policy

## Scope

This repository contains an unofficial TypeSpec/OpenAPI description and
documentation. It does not ship an application, server or credentials.

## Reporting

If you find a security issue in this repository, please open a private report
through GitHub's **Security → Report a vulnerability** flow on the repository
page, or contact the maintainer through GitHub.

Do not include live credentials, tokens, personal data or raw private API
responses in issues, pull requests or public discussions.

## Sensitive data

The repository must never contain:

- account credentials or JWTs
- raw authenticated responses
- APKs, `libapp.so` or disassembly dumps
- private account, ticket, parking or vehicle data

If such data is committed by mistake, treat it as compromised and rotate it.
