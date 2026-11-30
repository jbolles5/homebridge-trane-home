# Prepare the next npm release

Package: `homebridge-trane-home`, Apache-2.0.
Source: https://github.com/jbolles5/homebridge-trane-home

Version **0.1.0 is already published to npm**. On November 30, its registry
integrity matched the prepared GitHub release tarball. It declares Node 24 only.
Do not attempt to republish version 0.1.0. The expanded Node range on this
branch requires a new version (the examples below use 0.1.1).

Use an npm account authorized to publish this name;
GitHub authentication does not authenticate npm. Complete npm's login and MFA
prompts directly; do not place tokens in the repository or chat.

## Verify and package

From the cloned repository root, with Docker running (the directory containing
`compose.yaml` and `package.json`):

```sh
RELEASE_VERSION=0.1.1
docker compose run --rm dev npm version "$RELEASE_VERSION" --no-git-tag-version
mkdir -p artifacts
docker compose run --rm dev npm ci
docker compose run --rm dev npm run lint
docker compose run --rm dev npm test
docker compose run --rm dev npm run build
docker compose run --rm dev npm pack --pack-destination artifacts
docker compose run --rm dev node test/package-smoke.mjs
docker compose run --rm dev npm publish "./artifacts/homebridge-trane-home-${RELEASE_VERSION}.tgz" --access public --dry-run
shasum -a 256 "artifacts/homebridge-trane-home-${RELEASE_VERSION}.tgz"
```

If using a downloaded release artifact, compare its checksum with that release's
SHA256SUMS. For a new source release, create a matching Git tag and GitHub release
with release notes, tarball and checksum. Do not compare a new build with the
old 0.1.0 checksum. The dry run does not publish or establish registry ownership.
The tarball contains compiled JavaScript, types, schema, documentation, and
license notices. It has no production npm dependencies.

## Authenticate and publish

These commands use a dedicated Docker volume to retain npm login state outside
the source tree. Run interactively and follow the login prompts:

```sh
docker run --rm -it -v trane-npm-publisher:/root node:24.20.0-bookworm-slim npm login --registry=https://registry.npmjs.org/
docker run --rm -it -v trane-npm-publisher:/root -v "$PWD/artifacts:/packages:ro" node:24.20.0-bookworm-slim npm publish "/packages/homebridge-trane-home-${RELEASE_VERSION}.tgz" --access public
```

Run the second command only when ready for public npm publication. An npm
name/version pair cannot be reused after publication. Confirm the version with
`npm view homebridge-trane-home version` in the same Docker runtime, then update
the README and installation guide with the new version and supported runtimes. Verify Homebridge UI
search/install after registry indexing. Homebridge verification is a separate
process; this release does not claim Verified status.

To remove retained login state when finished:

```sh
docker volume rm trane-npm-publisher
```
