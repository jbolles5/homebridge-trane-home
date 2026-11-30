# Comparison with homebridge-trane-nexia

Reviewed November 30, 2026, for Homebridge verification preparation. This is an
offline source/package comparison, not a live hardware test of the other plugin.

## Conclusion

The owner's earlier concern is supported by an offline reproduction using the
older release: **1.1.2 misreads our XL1050 fixture**, while **1.1.4 correctly reads
its basic thermostat values**. Do not claim that the current plugin is inherently
incompatible with XL1050. Our strongest case is additional exposed functionality
and owner-reported live operation of two XL1050s; verification remains the
Homebridge team's decision.

## Version and evidence boundaries

- Our source baseline: `homebridge-trane-home` 0.1.0 at Git commit
  `0085603dad4b5cdbd59519b67f97c4070d600f95`, plus this branch's Node compatibility
  and CI metadata changes. No thermostat-control implementation was changed.
- Other plugin: [homebridge-trane-nexia](https://github.com/drewan50/homebridge-trane-nexia),
  latest npm version **1.1.4**, published November 25, 2026 at 7:48 PM ET
  (November 26, 00:48 UTC).
- Source/tag: [`v1.1.4`, commit 78436e4](https://github.com/drewan50/homebridge-trane-nexia/tree/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad).
- Published tarball SHA-1 checked against npm metadata:
  `7fe71a4c0ddbdddd88a51d475a3c2d4f36d120a3`.
- Historical npm **1.1.2**, published July 4, 2026, was the latest published
  release before this project began on October 19. Version 1.1.3 was published
  November 25 and introduced mode/setpoint parsing changes, followed by 1.1.4.
- Latest source was indexed in Verify/Tier 2 mode, generation
  `2026-11-30T15:10:55Z`; material source snippets, call traces and coverage were
  checked. There were no recorded gaps in the inspected production files.
  Source was also read directly where snippets were clipped. CLI/test paths
  excluded from indexing were inspected directly where relevant. The local
  project index failed; its cited implementations were read directly. Graph
  coverage is best-effort, and no exhaustive audit is claimed.

## XL1050 support: claim versus evidence

The current [README](https://github.com/drewan50/homebridge-trane-nexia/blob/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad/README.md)
lists **XL824 and XL850 as tested**, with XL950 and XL1050 **expected to work**.
Its package description and settings schema explicitly list XL1050. Those are
compatibility claims; the README does not list XL1050 as a physically tested unit.

An offline Docker probe used the **published JavaScript** of versions 1.1.2 and
1.1.4 with the same sanitized `test/fixtures/two-xl1050.json` used by this project.
The probe instantiated the thermostat accessory with the other project's HAP
stand-ins and read the registered characteristics. Docker networking was disabled,
fetch was blocked, and no credentials, activation, API requests, or writes were
used. This isolates the accessory's interpretation of the response, not the full
discovery/authentication/control pipeline.

Both fixture zones contain a 74°F room reading, 68°F/73°F heat/cool setpoints,
Auto mode in thermostat-level data, and 45% humidity:

- **1.1.2:** both zones reported **Off**, target **20°C**, room **23.3°C**, humidity
  **45%**. Off and target were wrong for the fixture.
- **1.1.4:** both zones reported **Auto**, target **21.4°C** (the 70.5°F midpoint),
  room **23.3°C**, humidity **45%**, matching the fixture.
- Neither release registered separate HomeKit heat/cool threshold controls in
  this probe. The latest release intentionally exposes one Auto midpoint target.

This supports the earlier incompatibility concern without assuming what the
owner actually installed. Passing the current probe is evidence of basic parsing,
not proof of real-account discovery, writes, Siri behavior or all XL1050 firmware.
The synthetic two-device adaptation is documented in [upstream.md](upstream.md).
Local results: `artifacts/trane-nexia-xl1050-probe-2026-11-30.json` (Git-ignored).

The [1.1.3 changelog](https://github.com/drewan50/homebridge-trane-nexia/blob/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad/CHANGELOG.md)
explains the newer mode fallbacks, nested setpoint parsing, advertised action
handling, and null-setpoint changes. This explains why an older evaluation can
differ from the current release.

## Functional differences

### Features exposed by our plugin beyond the inspected 1.1.4 implementation

The following are supported in our source and tests; optional hardware functions
remain capability-gated and are not all physically validated by the owner:

- **Fan Auto/On/Circulate selectors.** Optional variable blower speed when the
  thermostat advertises it. The other plugin does not expose a HomeKit fan control.
- **Explicit Permanent Hold / Resume Schedule.** Optional hold on temperature
  change. Our Heat/Cool/Off mode selections establish hold; Auto preserves hold.
  The other client's `runMode()` helper exists, but its inspected accessory does
  not expose a hold/schedule control or call it from temperature/mode handlers.
- **Separate Auto heat/cool thresholds.** We expose HeatingThresholdTemperature
  and CoolingThresholdTemperature. The other accessory adjusts a single midpoint
  and preserves its existing spread. Our single-target writes in Auto are rejected,
  so this is a different client interaction, not a universal usability advantage.
- **RoomIQ sensors and inclusion.** Optional temperature, humidity, battery and
  sensor-selection controls with bounded cloud-job polling. No equivalent was
  present in the inspected production services and configuration of 1.1.4.
- **Optional HVAC equipment.** Emergency heat, humidity targets, air-cleaner modes,
  presets, vendor automation activation and custom diagnostics. These are absent
  from the inspected 1.1.4 HomeKit service registration/configuration.
- **Read-only onboarding.** We block writes until readOnly is disabled. The other
  plugin's settings do not offer an equivalent discovery-only mode.

Implementation evidence in this repository: `src/accessories/controls.ts`,
`src/accessories/thermostat.ts`, `src/accessories/sensors.ts`,
`src/accessories/diagnostics.ts`, `src/roomiq.ts`, and `src/api/commands.ts`.
Other-plugin evidence:
[accessory](https://github.com/drewan50/homebridge-trane-nexia/blob/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad/src/thermostatAccessory.ts),
[client](https://github.com/drewan50/homebridge-trane-nexia/blob/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad/src/nexia/client.ts),
[platform](https://github.com/drewan50/homebridge-trane-nexia/blob/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad/src/platform.ts),
and [configuration](https://github.com/drewan50/homebridge-trane-nexia/blob/78436e459bf7e8b5ddf6e1bec4400c3fa75496ad/config.schema.json).
The production scope includes the outdoor-temperature accessory as well; neither
plugin's support claims establish hardware behavior beyond reported tests.

### Shared capabilities and meaningful tradeoffs

Both implementations are dynamic platforms, use the vendor cloud, support multiple
thermostats/zones, read room temperature/humidity, control HVAC mode/temperature,
and offer outdoor temperature. Both have zero production npm dependencies.

The other plugin supports **Homebridge >=1.8**, whereas ours declares **^2.4.0**.
It uses one-time activation and stored Mobile ID/API key, so it does not retain the
account password. Ours accepts account email/password and maintains private device
UUID state; it stores the account password in Homebridge configuration and keeps
API credentials in memory. Neither is inherently better for every user.

Their latest implementation acknowledges writes immediately and queues them per
accessory, merging consecutive target changes and rolling back on failure. Ours
waits for its command path to complete, serializes account operations, and waits
for propagation/fresh inventory after sparse replies. Their approach feels faster
but cannot report a later cloud failure through the already-answered HomeKit write;
ours can cause slow-write warnings or delays. Both policies have tradeoffs.

Their poll default is 30 seconds with configurable bounds/backoff. Ours defaults
to 120 seconds with conditional ETags and configurable staleness. We retain missing
accessories as unavailable; theirs removes persistently missing accessories after
three polls and at least five minutes. These are different lifecycle choices.

## Verification request recommendation

Reference the existing verified plugin openly. Explain the additional controls,
RoomIQ and equipment capability support, plus owner-reported two-XL1050 testing.
Include exact Node 22/24/26 Docker results from [testing.md](../testing.md).
Do not claim the current competitor lacks all XL1050 support, that every optional
feature has been physically tested, or that broader functionality guarantees
verification. Our npm 0.1.0 release is now available: the registry integrity
matches the prepared GitHub tarball. It still declares Node 24 only, so publish
a new version containing the widened engines declaration before submitting.

Homebridge's [current requirements](https://github.com/homebridge/plugins/wiki/Verified-Plugins)
require more than equivalent functionality relative to an existing verified plugin.
The Homebridge team makes that assessment during its review.
