# Pi in jail.nix

**Status: experimental; do not rely on this jail yet.** The configuration and
builder have not passed runtime isolation tests. Review and test them on Loki
before using real credentials or sensitive workspaces.

The `pi` aspect is enabled on Loki. It uses the pinned nixpkgs Pi package and
jail.nix. The current directory is mounted read-write after canonicalization;
choose it deliberately. `pi --continue`, `pi --resume` and `pi --no-session`
are Pi's own session options. Configuration is deployed at `~/.config/pi` from
`dots/pi`. Run the repository's `hjem-impure` command after deploying to
redirect the Hjem link to the checkout; otherwise the store copy is read-only.
In impure mode edits under `/pi-config` in the jail persist to `dots/pi` for
Git review. Pi's agent directory and sessions are stored under
`~/.local/state/jailed-pi/agent`, outside the checkout. Back it up if wanted.

Before evaluating a Git-backed flake, add the new files to the Git index so Nix
can see them; review the changes first.

## Mistral secret

`secrets/pi.yaml` is a dedicated sops file with an **empty placeholder**,
encrypted only to the existing administrator recipient. Before deploying:

1. On Loki, obtain its public age recipient from its SSH host key, for example
   `ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub`. Add that public recipient
   to the `secrets/pi.yaml` rule in `.sops.yaml` (keep the administrator too).
2. With the administrator's existing age private key available to sops, run
   `sops updatekeys secrets/pi.yaml`, then `sops secrets/pi.yaml` and replace
   the empty `mistral.api-key` value with your real key. Never commit plaintext.
3. Review the encrypted diff, evaluate/build, and deploy using your normal
   NixOS workflow. The secret is owned by `dave`, mode `0400`. A missing or
   empty secret prevents launch. No generation is activated automatically.

The Mistral base URL is `https://api.eu.mistral.ai`: the pinned Pi Mistral
adapter appends `/v1/chat/completions`. Check provider availability and
account settings before use.

## Project toolchains

Copy [the example](examples/pi-devshell/flake.nix) to a project, adjust its
nix-config input and package list, then run `nix develop -c pi` in that project.
The project Pi gets the same policy, configuration and state, plus the listed
packages. This shares package definitions with the development shell, but does
not import setup hooks, compiler flags, library paths, shell hooks or the host
PATH. It does not expose the Nix daemon. The example uses Loki's secret path;
pass the appropriate runtime path when using the builder elsewhere.

## Boundaries

Networking is shared and unrestricted: Internet, localhost, LAN and tailnet
services may be reachable. Commands and extensions can transmit accessible
information, including the key and workspace files. Session history can be read
and reused as context; writable instructions and extensions can influence future
sessions. Local sessions do not provide provider-side privacy or deletion.
Mistral training opt-out and Zero Data Retention are separate provider settings.
The workspace check does not inspect files inside an approved directory. This is
not network isolation or complete data-loss prevention.

## Verification

The Loki toplevel and a copy of the project devShell example evaluated with
portable Nix; the evaluated system contains
one `pi` package, and Hjem resolves the configured source. The generated
launcher passes ShellCheck. With synthetic data, its preflight rejected missing
credentials, `/`, the home directory, `/nix`, `/etc`, `/run`, `/proc`, `/sys`,
`/dev`, `~/.aws`, a symlink to `/etc` and the target of a symlinked synthetic
credential directory. It accepted both the evaluated
store-backed configuration source and an impure `dots/pi` path, up to the
unbuilt jail closure. The dedicated sops rule encrypted a synthetic placeholder.
These checks did not execute Pi inside the jail.

## Verification still required

Test Pi startup and flags, native tools, persistence and resume, temporary
sessions, Hjem Impure writes, extension reload, and authentication with a real
key. Test read/write workspace access and denial of home, broad or sensitive
roots, symlink escapes, unrelated environment/credential files, the Nix daemon
and unrelated store paths with canaries. Test the example's `nix develop -c pi`,
package precedence and extra tools. The portable Nix build on the Cloud machine
failed because its build sandbox could not set the domain name; no runtime or
isolation result is claimed here.

On Loki, after adding the new files to the Git index, evaluate and build without
activating a generation:

```sh
nix eval --raw .#nixosConfigurations.loki.config.system.build.toplevel.drvPath
nix build --no-link .#nixosConfigurations.loki.config.system.build.toplevel
```

Once the secret is configured and the reviewed generation is deployed through
your normal workflow, use a disposable workspace for an initial smoke test:

```sh
mkdir -p ~/ai/pi-test
cd ~/ai/pi-test
pi --version
pi --list-models mistral
pi --no-session -p 'Create a file named canary.txt containing hello, then read it back.'
pi -p 'What is in canary.txt?'
pi --continue -p 'Repeat your previous answer.'
```

The inference commands contact Mistral and may incur charges. Then test the
security boundaries with non-sensitive canaries before using private files.
For the project shell, copy the example to a disposable project and check that
`nix develop -c pi --version` runs, that `command -v pi` in `nix develop` points
to the shell's package, and that Pi can execute the selected project tools.
