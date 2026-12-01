# Ballerina library repos

Layout varies by repo and age, so confirm against the repo under review.

## Usual layout

| Path | Holds |
| --- | --- |
| `ballerina/` | Package source, `Ballerina.toml`, and `tests/` (some repos use a top-level `ballerina-tests/`) |
| `native/` | Java interop code |
| `compiler-plugin/`, `compiler-plugin-tests/` | Compile-time validation and its tests |
| `docs/spec/`, `docs/proposals/` | Specification and older proposals |
| `ballerina/metadata/` | Low-code editor metadata, in some listener libraries and connectors |
| `changelog.md`, `examples/`, `codecov.yml` | As named |

Generated connectors keep `docs/spec/openapi.json` and `docs/spec/sanitations.md`, and generate the client with `bal openapi`. A fix to generated code belongs in the OpenAPI spec, recorded in `sanitations.md` with its reason, followed by regeneration. A hand edit to the generated client will be lost.

## Process checks

- The PR links an issue, and follows the repo's PR template checklist: changelog, tests, spec, native-image (GraalVM) compatibility.
- A behaviour or API change comes with a spec update; the spec is the contract. The README, API docs and examples match too.
- A new proposal belongs where the current process in `ballerina-library/docs` and `ballerina-spec` puts it. Check there, since the location has moved over time.
- Renamed spec headings can break links, including those from the examples in `ballerina-distribution`.
- Dependency and version changes: no leftover local dependencies; version bumps follow the repo's practice.

## Coding patterns

- Specific types over `var`, `any`, `anydata` or loose `json`, wherever the shape is known.
- Module-specific `distinct` error types under a module `Error`, with messages that tell the user what went wrong and keeping the cause.
- Configuration as typed, usually closed records, often taken as an included record parameter (`*Config`).
- Durations as `decimal` seconds.
- Enums or unions of constants for fixed sets of values.
- `isolated` and `readonly` where the surrounding code relies on them.
- Every public construct documented. Doc comments explain what the user needs, not the implementation.
- `check` in tests instead of type guards; deterministic tests; no log noise. Connector tests run against a mock server when live credentials are absent.
- In Java, exact types over casts and string comparisons; the compiler plugin uses the semantic API to check types.

## API design and low-code

Apply this section when the change touches a proposal, spec or public API. Ballerina is the language underneath the Ballerina low-code editor (the Integrator), so the API is also a UI.

1. **Few required fields.** Give a sensible default wherever one applies.
2. **Easy to use in low-code.** Keep the public surface simple to work with in the editor. Where `ballerina/metadata/` exists, check whether it needs the same change.
3. **Expose only what users need.** Handle internal details inside the library. Public is for users, not for tests.
4. **Clear choices.** An enum or union for a fixed set of values.
5. **Reuse and consistency.** Reuse existing types before adding new ones, and compare with libraries in the **same category** (below).
6. **Safe changes.** Prefer a design that keeps existing code working. Call out any breaking change.
7. **Explained behaviour.** Document defaults and anything users must switch on, especially features that call third-party services, which should stay optional.

Raise a design choice as a question; a rule plainly broken can be stated.

### Categories

| Category | Compare |
| --- | --- |
| Protocol libraries (listener and service, client) | Each other. **HTTP and GraphQL are the gold standard** |
| Clients and SaaS connectors | Other clients, especially for the same vendor |
| Messaging connectors (client, listener, service), such as Kafka, RabbitMQ, NATS | Each other: client, listener and service APIs should feel alike |
| Database connectors, such as MySQL, PostgreSQL, MSSQL, OracleDB | Each other and the shared `sql` package |

HTTP and GraphQL are also the reference for good API design generally, while each category keeps its own patterns. Before claiming something is inconsistent, read the peer library's current code and cite it. For a library that fits no row, ask me which peers to use.
