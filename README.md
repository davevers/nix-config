# Nix config

My NixOS configuration, using flakes, den and NixOS 26.11 stable.

- `loki`: workstation with Niri and Noctalia.
- `noveria`: home server for media, photos, documents and RSS feeds.
- `virmire`: server running Pocket ID.

Host configs live in `modules/hosts/`, shared setups in `modules/profiles/`, and apps and services in the other `modules/` folders.

Run from this repo on NixOS with flakes enabled. Replace `loki` with the host you want:

```sh
# Build without applying
nix run .#loki -- switch --dry

# Apply to the local machine
nix run .#loki -- switch
```

`flake.nix` is generated. After changing input declarations in the modules, regenerate it with `nix run .#write-flake`.

## Pi on Loki

Run `pi` from a project under `~/workspace` or one of its subdirectories. For Git
projects, use a regular clone and commit from the host. The jail mounts the
project's top-level `.git` directory read-only. See the
[Pi dev shell example](examples/pi-devshell/flake.nix) for project-specific tools.

Use the jail for trusted projects. Pi and its tools share the host network and
can use the Mistral key. When provisioning a development host, add its
SSH-derived age recipient to the host rule in `.sops.yaml`. Run `sops updatekeys`
for an existing host secrets file, then use `sops edit` to set `mistral.api-key`.
