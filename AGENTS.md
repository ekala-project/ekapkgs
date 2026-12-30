# Agent Guide for ekapkgs

Ekapkgs is an overlay repository that extends [corepkgs](https://github.com/ekala-project/corepkgs). All packaging conventions, build system guides, validation requirements, and porting workflows from corepkgs apply here. See the [corepkgs AGENTS.md](https://github.com/ekala-project/corepkgs/blob/master/AGENTS.md) for the full guide.

## Commit Conventions

- **EkaOS modules:** `ekaos/<module>: init | <succinct message>`
- **One logical change per commit** — squash small linting fixes and trivial corrections into the commit they belong to rather than creating separate fixup commits
- **Prefer `finalAttrs` over `rec`** for package expressions — use the `finalAttrs` pattern (e.g., `stdenv.mkDerivation (finalAttrs: { ... })`) instead of `rec { ... }`
- **Run `nix fmt .` after every edit** — all `.nix` files must be formatted before committing

## Repository Structure

Ekapkgs aggregates corepkgs and satellite repositories (Python, Haskell, CUDA, R, Vim plugins) into a single unified package set via `pkgs-module.nix`.

```
pkgs/                  # Package expressions (auto-registered in pkgs.* scope)
top-level.nix          # Explicit overrides, aliases, and variant definitions
python-packages.nix    # Python package overrides (applied after upstream)
ekaos/                 # EkaOS (sole home; nothing here may reference corepkgs' ekaos/)
  eval-config.nix      # System evaluator; ekaos/default.nix is the public entry
  eval-home.nix        # Standalone home evaluator
  lib/                 # Image builders, test driver, ekaosTest framework
  modules/             # Core OS, service, program, home and language modules
  tests/               # VM tests (pkgs.ekaosTests)
services/              # Cross-service-manager library (systemd/launchd/runit/rc.d)
dev-shell/             # pkgs.mkDevShell
integration-tests/     # pkgs.integrationTests
build-support/         # Build helpers (desktop items, hooks)
pins.nix               # Pinned dependencies from flake.lock
ci/repos-packages.nix  # Unified derivation list for automated updates
```

## Package Defaults

- **`enableParallelBuilding`** defaults to `true` — do not set it explicitly unless disabling it (`= false`).
- **`cmakeFlags`** should not be used for `-D` cache entries. Use **`cmakeEntries`** instead (booleans auto-convert to `ON`/`OFF`). Reserve `cmakeFlags` only for non-`-D` flags (e.g., `--log-level=STATUS`, `-G Ninja`) or dynamic/conditional flag lists that can't be expressed as a static attrset.
- **`mesonFlags`** should not be used for `-D` options. Use **`mesonEntries`** (booleans auto-convert to `true`/`false`) for plain options and **`mesonFeatures`** (booleans auto-convert to `enabled`/`disabled`) for Meson `feature` type options. Reserve `mesonFlags` only for non-`-D` flags or dynamic/conditional lists.

## Writing Packages

| Task | Guide |
|------|-------|
| Go (buildGoModule, vendorHash, ldflags, CGO_ENABLED, tags, subPackages, version pinning) | [go](.agents/skills/go/SKILL.md) |
| EkaOS service module (services.*, cross-platform interface, systemd/launchd/runit) | [services](services/AGENTS.md) |

## Fixing Build Failures

| Symptom | Guide |
|---------|-------|
| Fix all broken builds across the repo (background build + iterative fix loop) | [fix-builds](.agents/skills/fix-builds/SKILL.md) |

## Reviewing Packages

Use the [best-practices](.agents/skills/best-practices/SKILL.md) skill to review package expressions for meta completeness, build-system idioms, dependency placement, and packaging conventions.

## Porting from nixpkgs

When porting packages from nixpkgs, apply the following substitutions in addition to the standard porting checklist (strip `meta.maintainers`, `meta.teams`, `updateScript`, add build-system hooks, etc.):

- **`gst_all_1`** has been renamed to **`gstreamer`**. Replace `gst_all_1` in function arguments and `with gst_all_1;` blocks with `gstreamer`. Individual plugins are accessed as `gstreamer.gst-plugins-base`, `gstreamer.gst-plugins-good`, etc.
- **`docbook_xml_dtd_*`** has been renamed. Use `docbook-xml-dtd` as the function argument and access specific versions as `docbook-xml-dtd.v4_5`, `docbook-xml-dtd.v4_3`, `docbook-xml-dtd.v4_2`, etc.
- **`nixosTests`** references should be commented out with a `# TODO(ekaos)` marker. NixOS tests will be replaced by EkaOS integration tests via the `integrationTests` passthru attribute in a future sweep. Example:
  ```nix
  passthru = {
    # TODO(ekaos): replace with integrationTests
    # tests = { inherit (nixosTests) foo; };
  };
  ```

## Key Differences from corepkgs

- **Packages go in `pkgs/`** — there is no `pkgs-many/` directory in this repo.
- **Python overrides** go in `python-packages.nix`, not in `pkgs/`.
- **`top-level.nix`** is an overlay (`final: prev:`) for aliases, variant wrappers, and overrides that can't be expressed as a simple `callPackage`.
- **Removing a package:** delete its directory and add an entry to `aliases/removed.nix` mapping the attribute name to the reason and removal date, e.g. `foo = "upstream removed the source repository (2026-12-30)";`. Accessing the attribute then throws that message instead of failing with "attribute missing". Keep entries sorted. A package removed from a nested scope (e.g. `python3Packages`) gets its entry in a `removed.nix` belonging to that scope, not the top-level one. If a package is superseded by another attribute rather than dropped (e.g. a duplicate of a `kdePackages` member), alias it in `top-level.nix` instead.
- **Validation** uses the same commands (`nix-instantiate -A`, `nix-build -A`, `nix fmt`) but run from this repo's root.
- **EkaOS lives only here** — the evaluator, all modules (`ekaos/modules/`), `ekaosTest`/`ekaosTests`, `mkDevShell`, `integrationTests` and the `services/` library. corepkgs keeps only a minimal boot-test subset for its own CI; never import EkaOS code from `pins.corepkgs`. New modules must be added to `ekaos/modules/module-list.nix` (or `home-module-list.nix`). See [services/AGENTS.md](services/AGENTS.md) for service module conventions. When porting NixOS modules, follow [ekaos/DIFFERENCES.md](ekaos/DIFFERENCES.md) (e.g. `tmpfiles.rules` instead of `systemd.tmpfiles`, `homeDirectory` instead of `home`, static ids in `ekaos/modules/misc/ids.nix`).
- **Before editing EkaOS modules**, read [ekaos/README.md](ekaos/README.md) (configuration model, `services.<name>` interface instead of a user-facing `systemd.*` namespace, boot process, activation and testing) as well as [ekaos/DIFFERENCES.md](ekaos/DIFFERENCES.md).
