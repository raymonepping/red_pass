# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `make up`: the counterpart of `make down`. Starts the VMs, unseals the seal
  Vault, then runs `make lab`, with a step header per stage.
- `make engines` / `engines-check` (`ansible/engines.yml`, role
  `vault_engines`): every self-contained secrets engine — KV v2, Transit, PKI,
  SSH, TOTP, and with a licence that has the feature Transform, KMIP, Key
  Management, SPIFFE — in namespace `engines`. Idempotent, per-engine failure
  handling, licence gate, reasons for every skipped engine; a phase of
  `make lab` after `ux`.
- Console **Engines** page (under Fleet): one tile per engine Vault reports,
  read live through the front door with a dedicated orphan token (policy
  `red-pass-ui-engines`: read `engines/sys/mounts` only), with explicit
  unreachable / denied / not-configured / empty states.

### Fixed

- Docs: cold start is `make up` (`make unseal` requires all eight VMs running);
  "done for now" is `make down`, not `multipass stop --all`, which stopped other labs.
- `rhel_prepare` checks guest DNS on every converge, not only on first boot:
  when vmnet's resolver stops answering (seen with Cisco Umbrella on the Mac)
  it switches to `RHEL_DNS_SERVERS` (default `1.1.1.1,1.0.0.1`).
- `rhel_prepare` asks Red Hat's server on every converge whether the guest is
  still registered; a system deleted server-side (HTTP 410, after weeks
  stopped) is cleaned and re-registered with the activation key. An
  unreachable API never triggers re-registration.
- `seal-rotator.service` retries every 5 minutes after a failure: after a cold
  start its catch-up run met a sealed `red-vault-s` and `make validate` stayed
  red until the next 6-hour slot.
- Changing a rotator unit no longer restarts `vault-agent` (a restart drops
  its token; with an expired secret-id that ended in a 15-minute AppRole lockout).
- `ux`: an installed Node.js 22 no longer needs the RHEL repositories (module
  installs need AppStream metadata, which a lapsed subscription withholds).
- `make ui-check`, `ui`, `ui-build`, `ui-a11y` and `ui-signin-test.sh` install
  the console's packages and Playwright's Chromium first (`npm ci` again only
  when the lockfile changes); `ux/package-lock.json` re-synced for npm 11
  (adds `@emnapi/*`, no version changes).
- `make deps` installs every pinned collection into `.cache` even when a
  Homebrew ansible bundles it, so ansible-lint resolves them (from golden_ticket).
- `.ansible-lint`: the style rules red_pass predates are warnings, not failures.

## [1.0.0] - 2026-10-07

### Added

- Ansible-only lab (no Terraform): `make lab` provisions eight RHEL 9.8 ARM64
  Multipass VMs and converges, bootstraps, configures and validates them.
- Vault Enterprise 2.1 Raft cluster (3 voters) with transit auto-unseal through
  a seal chain: seal Vault (`red-vault-s`, Shamir 1/1) → seal agent
  (`red-agent-1`, AppRole + Vault Agent mTLS API proxy, secret-id rotation
  every 6 h) → nodes holding no seal credential.
- Vault platform layer through the HTTP API: namespaces, KV v2, Transit, PKI.
- People: OpenLDAP + Keycloak on `red-identity-1`; Vault `auth/oidc`,
  `auth/jwt`, `auth/ldap`, external groups and person policies; identity
  secrets generated into Vault KV.
- HAProxy front door on `red-proxy-1` (active-node Vault, reads, console,
  Keycloak, seal Vault, per-node paths, stats) with verified re-encryption.
- Control-plane console (Nuxt 4, Vault daylight glass) on `red-ux-1`
  (observe-only, Keycloak sign-in) and on the host (full Multipass control by
  role); four evidence-backed indicators per VM, seal chain, front door.
- Validation contract (`make validate`), check mode, identity checks, failover
  test, secret scan, axe-clean UI at desktop and phone sizes.
- `make trust` / `untrust` / `trust-status` for the lab CA in the macOS keychain.

### Security

- No secret in Git, `.build/`, inventory, `extra_vars`, logs or the browser;
  least-credential per component; verified TLS on every hop; firewalld
  source restrictions proven from outside.
