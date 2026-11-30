# Node LTS verification plan

Goal: verify the plugin on Node 22, 24, and 26 before widening compatibility,
then compare its functionality with the published homebridge-trane-nexia release.

Use official Node Docker images, independent image dependency installs, and the
existing Homebridge 2.4.0 lockfile. Keep the default development image unchanged.
No credentials or live thermostat writes are needed.

1. Make the Dockerfile Node version configurable through a build argument.
2. Build separate Node 22, 24, and 26 images; run lint, 52 tests, compilation,
   npm pack, and the clean-install/actual-Homebridge-loader smoke check in each.
3. Widen package/lockfile Node engines only after successful runtime checks;
   add the same matrix and package smoke check to CI and repeat verification.
4. Record exact runtimes, package install results, and remaining limitations.
5. Pin and inspect the competing plugin's published source and documentation,
   distinguishing advertised, inferred, and physically tested XL1050 support.
6. Record feature differences and their relevance to Homebridge verification.
