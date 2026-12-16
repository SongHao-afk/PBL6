# Env configuration and navy/teal UI implementation plan

> Execute inline with superpowers:executing-plans and test-driven-development.

**Goal:** Read URL/key from `.env`, remove device server overrides and editor, and refresh the Flutter UI in navy/teal (the user's chosen direction).

**Design:** Settings contains appearance, service status and local data controls. Preserve scan, result, history and theme behavior. Require an explicit full backend origin from dotenv, with no URL/key dart-define precedence. Allow an empty key for backends without authentication. Never display or log the key.

**Architecture:** Reuse Flutter Bloc, GetIt, Dio and preferences. DI ignores legacy `upig.server`. Settings persists only appearance. Service status can be refreshed without editing configuration. Retaining a server editor conflicts with env-only behavior; reuse components rather than add dependencies.

- [ ] Configuration: test env URL/port/key, absent key, ignored legacy IP and outgoing auth header; run red, update AppConfig/DI/settings, run green.
- [ ] UI: replace editable-server tests with read-only service/theme checks; update scanner, theme, service card, settings and navigation; verify mobile/desktop, light/dark and large text.
- [ ] Delivery: update env example, local key slot and README; run tests/analyzer/debug build, inspect screenshots and final diff. Leave changes uncommitted.

## Review focus

- A saved LAN address must never override env; port 1806 must remain intact.
- Configured keys reach scan requests; empty keys omit the header.
- Missing/malformed backend URL fails configuration instead of silently using a fallback.
- Small screens and larger text remain usable; service errors remain visible and keys stay hidden.
