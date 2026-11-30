# Release verification record

Target: Homebridge 2.4.0 / Node.js 24.20.0, matching the supplied Raspberry Pi.
All development dependencies and execution use Docker. No host runtime was installed.

Version 0.1.0 carries forward the tested beta 2 functionality. Release checks use
Node.js 24.20.0 and Homebridge 2.4.0. The suite contains **52 tests in 12 files**,
including switch naming and cached-name migration regression coverage. The
October 20 release checks passed: all 52 tests, lint, TypeScript compilation, a
clean tarball install, and the actual Homebridge plugin-loader smoke check. npm
audit reported zero vulnerabilities, and publication of the exact tarball passed
a dry run. The dry run did not publish to npm.

## Node LTS verification — November 30, 2026

On branch `chore/node-lts-compatibility`, independent Docker builds passed on:

- Node **22.23.5**, npm **10.9.9**.
- Node **24.20.0**, npm **11.19.0** (the owner's validated runtime).
- Node **26.13.1**, npm **11.20.0**.

Each runtime passed lint, source/test type checks, all **52 tests in 12 files**,
compilation, `npm pack`, a clean tarball install, and loading of that installed
plugin in actual **Homebridge 2.4.0**. Final runs used
`npm_config_engine_strict=true`; no engine warnings occurred. No credentials,
Trane cloud calls, or physical thermostat commands were used.

The source package/lockfile now declare `^22.13.0 || ^24.0.0 || ^26.0.0` and CI
runs the same three-image matrix. The specific lower bounds of every declared
range were not individually tested. Builds resolve moving Node 22/26 image tags;
the exact runtime versions above record this run. Node 24 remains pinned to
24.20.0 to retain coverage for the owner's environment.

Reproduce a runtime check from the repository root (replace `22` as desired):

```sh
docker build --build-arg NODE_VERSION=22 -t trane-node-check .
docker run --rm -e npm_config_engine_strict=true trane-node-check sh -c 'node --version && npm --version && npm run lint && npm test && npm run build && mkdir -p artifacts && npm pack --pack-destination artifacts && node test/package-smoke.mjs'
```

These compatibility changes are unreleased source changes. Existing v0.1.0
GitHub release assets have not been replaced. The local generated record is
`artifacts/node-lts-verification-2026-11-30.json`; it is excluded from Git.

## Owner-reported live validation

On October 19–20, 2026, the owner reported successful installation and operation
with two actual XL1050 thermostats on one Trane Home account, one zone each,
using Raspberry Pi / Homebridge OS, Homebridge 2.4.0, and Node.js 24.20.0.
Readings worked, the four generic switch labels were corrected and confirmed,
and the owner subsequently reported all their checks passed and continued
stability. This is the basis for the public release.

The report does not enumerate individual Siri sequences or every optional
hardware capability. RoomIQ, emergency heat, humidity equipment, and other
optional functions need validation on installations that use them. Automated
fixtures do not establish physical behavior for equipment absent from this pilot.

## Automated coverage

The test suite exercises:

- Trane sign-in payload/headers, shared login, private UUID persistence, invalid
  credentials, brand-origin restrictions, ETags, and multi-house ambiguity.
- Sanitized real-format XL1050 responses: two thermostats, NativeZone mapping,
  capabilities, grouped inventory, missing readings, null inactive setpoints,
  offline state, and status fallbacks.
- Fahrenheit/Celsius conversion, native rounding, heat/cool deadband, paired
  writes, separate device limits, no-op fan/humidity writes, and advertised PUT.
- Shared polling, cache freshness, 304 handling, offline isolation, serial
  mutations, read-only control blocking, delayed sparse response reconciliation,
  slow-response timing, response identity validation, and shutdown.
- Actual Homebridge HAP thermostat services, capability-gated equipment controls,
  custom diagnostics, optional RoomIQ jobs/readings/batteries, automation
  rejection/no-replay, and stable accessories across rename/reorder/restart.

Release verification commands:

```sh
docker build -t trane-homebridge-dev .
docker run --rm trane-homebridge-dev npm test
docker run --rm trane-homebridge-dev npm run lint
docker run --rm trane-homebridge-dev npm run build
docker compose run --rm dev npm audit
docker compose run --rm dev npm pack --pack-destination artifacts
docker compose run --rm dev node test/package-smoke.mjs
```

The package is also installed into an empty temporary npm prefix inside Docker
with dev dependencies and install scripts omitted. Its entry point is imported
without a local Homebridge runtime dependency; registration is verified. A
Homebridge CLI smoke run checks discovery of the packaged plugin without Trane
credentials or cloud calls. `test/package-smoke.mjs` implements this check.

## Review

An independent source review identified sparse-response command ordering, null
inactive setpoints, empty status fallback, automation failure envelopes, and
post-response settling timing. These were reproduced with failing tests and
fixed. No real Trane credentials were used for automated checks.

## Acceptance for new installations

Follow [installation and live testing](installation.md) to compare readings,
verify control of each thermostat independently, check hold and schedule behavior,
and confirm stable identities after restart. Test Siri and optional equipment
only where used. Cloud behavior may differ across accounts and firmware.
