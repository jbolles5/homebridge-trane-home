# Changelog

## Unreleased

- Verify Node 22, 24, and 26 using isolated Docker builds and engine-enforced
  tarball installation; widen the package Node compatibility declaration.
- Run lint, tests, compilation, packaging, and actual Homebridge loading in CI
  across all three Node versions.
- Document current and historical XL1050 behavior of homebridge-trane-nexia
  and the functional differences relevant to Homebridge verification.

## 0.1.0 — 2026-10-20

First public release, following owner-reported stable operation on two Trane
XL1050 thermostats with Homebridge 2.4.0 and Node.js 24.20.0.

- Thermostat readings, modes, setpoints, humidity, hold, and fan selectors.
- Capability-gated optional equipment controls, RoomIQ, and vendor automations.
- Shared cloud session, bounded polling, stale-state handling, and read-only discovery.
- Explicit Permanent Hold, Fan Auto, Fan On, and Fan Circulate labels in Apple Home.
- Preserve accessory identities and user-customized names when upgrading from beta.
- Public installation, testing, attribution, and npm submission documentation.

No thermostat-control behavior changes from 0.1.0-beta.2.
