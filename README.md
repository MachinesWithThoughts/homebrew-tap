# Machines With Thoughts Homebrew Tap

Public Homebrew formulae for Machines With Thoughts command-line tools. Each tool has its own formula in `Formula/`; no separate tap repository is required.

## Available Tools

| Formula | Version | Description |
| --- | --- | --- |
| [mwt-jv](Formula/mwt-jv.rb) | v0.1.8 | Interactive JSON terminal viewer with tree and table views |
| [mwt-sessions](Formula/mwt-sessions.rb) | v00.00.14 | Browse and resume Codex, Claude Code, OpenCode, OMP, and Cline sessions |

## Install

Requires Homebrew on macOS or Linux. No private repository or application source checkout is needed.

```sh
brew tap MachinesWithThoughts/tap
brew install --build-from-source machineswiththoughts/tap/mwt-jv
```

If your Homebrew version requires explicit third-party formula trust, review [the formula](Formula/mwt-jv.rb) and run this before installation:

```sh
brew trust --formula machineswiththoughts/tap/mwt-jv
```

The formula builds the [public v0.1.8 source tag](https://github.com/MachinesWithThoughts/mwt-jv/tree/mwt-jv_v0.1.8), checks its archive SHA-256, and uses the checked-in Cargo lockfile. Homebrew supplies Rust as a build dependency. No prebuilt bottles are provided.

The repository is named `homebrew-tap`; Homebrew removes the `homebrew-` prefix when forming the tap name `MachinesWithThoughts/tap`.

## Test the Installation

```sh
brew test machineswiththoughts/tap/mwt-jv
"$(brew --prefix machineswiththoughts/tap/mwt-jv)/bin/mwt-jv" --version
```

For an interactive smoke test using packaged data without changing your normal configuration:

```sh
(
  prefix="$(brew --prefix machineswiththoughts/tap/mwt-jv)"
  smoke_dir="$(mktemp -d)" || exit
  trap 'rm -rf -- "$smoke_dir"' EXIT
  "$prefix/bin/mwt-jv" --config "$smoke_dir/configuration.json" --init-config &&
    "$prefix/bin/mwt-jv" --config "$smoke_dir/configuration.json" \
      "$prefix/share/mwt-jv/demo.json"
)
```

Open your own document with `mwt-jv path/to/file.json`. See the [application README](https://github.com/MachinesWithThoughts/mwt-jv) for controls and configuration.

Publishing the formula and passing metadata checks do not establish successful source installation or interactive behavior on every platform. Run the installation and tests on your target machine.

## mwt-sessions

Browse saved sessions across five coding tools and resume them in the
terminal or, on macOS, in their desktop apps. mwt-sessions is MIT licensed from
v00.00.10; earlier releases have no license.

```sh
brew install --build-from-source machineswiththoughts/tap/mwt-sessions
sessions                  # interactive TUI browser
sessions --list           # CLI plain-text listing
sessions --version
brew test machineswiththoughts/tap/mwt-sessions
```

The application supports Python 3.11 or newer. The formula uses Homebrew's
unversioned `python` dependency and `python3`, not a fixed minor release; an
installed current Homebrew Python, including 3.15, is reused. Homebrew still
manages its own dependency rather than accepting arbitrary external interpreters.
Checksum-pinned Python resources are installed into the formula's own virtual
environment. Neither uv nor a source checkout is required
at runtime, and dependencies are not downloaded on first launch. Both
`mwt-sessions` and the relative `sessions` symlink run the same application.
Homebrew must not force-overwrite an existing `sessions` command.

In the session table, Ctrl+F/Ctrl+B page down/up and `<`/`>` select the first/last
row. Existing arrow, hjkl, and PageUp/PageDown navigation remains available.
An Origin column shows CLI, Desktop, IDE, SDK, or Unknown when the provider
records an explicit client marker; missing metadata is never guessed. When a
session can open in both places, the resume dialog offers Desktop (`d`) or CLI (`c`),
starting with the session's origin. On macOS, Desktop is available for Claude Code,
Codex, and OpenCode; Cline opens its app without selecting the session.

Use `sessions .` to resume the newest matching session in the current directory,
just like `sessions --last`. Partial transcript reads no longer produce warnings;
the read limits and malformed-data diagnostics remain in place.

Version v00.00.14 recognizes Windows package-manager launchers and provides
PowerShell COPY/SAVE commands for source-checkout users. Missing optional OpenCode
tables no longer produce false schema warnings. Homebrew remains a macOS/Linux
installation method; native Windows execution still requires validation. This
release does not repair the separate Codex daemon installation/mount-point error.

The formula test checks both commands, imports Textual, and discovers a temporary
Cline session with explicitly isolated stores for all providers. It does not
read real session data. For controls and privacy cautions, see the
[application README](https://github.com/MachinesWithThoughts/mwt-sessions).

## Existing Users of the App-Specific Tap

The existing [homebrew-mwt-jv-tap](https://github.com/MachinesWithThoughts/homebrew-mwt-jv-tap) repository remains available and unchanged. Existing users do not need to uninstall or switch taps to keep their current installation working. Merely adding this new tap does not migrate an installed formula's origin.

For testing, prefer a machine without an existing Homebrew `mwt-jv` installation. If you already installed it, inspect its origin first:

```sh
brew info --json=v2 mwt-jv
```

Both taps provide a formula named `mwt-jv`; they are not side-by-side installations. Do not force-overwrite an existing executable or uninstall a working installation just to add this tap. A deliberate migration should preserve `~/.config/mwt-jv/configuration.json` and verify the new installation before removing the old tap. No automatic migration is configured.

Older configurations that select the removed `mwt` palette need an available theme such as `dracula` or `nord`; preserve the other configuration settings rather than deleting the file.

## Future Updates

For installations originating from this tap:

```sh
brew update
brew upgrade machineswiththoughts/tap/mwt-jv
```

## Maintainer Checks

Before publishing a formula update, run `brew style`, `brew audit --strict`, a source installation, and `brew test` against its fully qualified formula name. Keep source tags immutable and calculate checksums from the corresponding public archives. Keep the legacy tap operational during the transition. Do not commit credentials, machine references, or private development material.

## License

The tap is [MIT licensed](LICENSE). Each packaged tool retains its own license and attribution.
