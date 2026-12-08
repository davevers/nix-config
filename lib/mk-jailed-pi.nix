{
  pkgs,
  jail-nix,
  secretPath,
}:
{
  extraPackages ? [ ],
}:
let
  jail = jail-nix.lib.init pkgs;
  inherit (pkgs) lib;
  basePackages = with pkgs; [
    bashInteractive
    coreutils
    git
    curl
    jq
    ripgrep
    findutils
    gnugrep
    gnused
    gawk
    diffutils
  ];
  secret = lib.escapeShellArg secretPath;
in
jail "pi" pkgs.pi-coding-agent (
  with jail.combinators;
  [
    network
    (add-pkg-deps (basePackages ++ extraPackages))
    (add-runtime ''
      export HOME="''${HOME:?pi: HOME must be set}"
      export LANG="''${LANG:-C.UTF-8}"
      export TERM="''${TERM:-dumb}"
      cd -P -- "$PWD"
      PI_WORKSPACE="$PWD"
      PI_HOME="$(realpath -e -- "$HOME")"
      PI_CONFIG="$(realpath -e -- "$HOME/.config/pi")" || { echo 'pi: managed configuration is missing' >&2; exit 1; }
      PI_SECRET="$(realpath -e -- ${secret})" || { echo 'pi: Mistral secret is missing' >&2; exit 1; }
      if [ ! -f "$PI_SECRET" ] || [ ! -r "$PI_SECRET" ] || [ ! -s "$PI_SECRET" ]; then
        echo 'pi: Mistral secret is missing, empty, or unreadable' >&2; exit 1
      fi
      [ -d "$PI_CONFIG" ] || { echo 'pi: configuration is not a directory' >&2; exit 1; }
      case "$PI_CONFIG" in
        /nix/store/*/pi|"$PI_HOME"/*/dots/pi) ;;
        *) echo 'pi: managed configuration must resolve to a dots/pi directory' >&2; exit 1 ;;
      esac
      umask 077
      mkdir -p -- "$HOME/.local/state/jailed-pi/agent"
      PI_STATE="$(realpath -e -- "$HOME/.local/state/jailed-pi")"
      [ "$PI_STATE" = "$PI_HOME/.local/state/jailed-pi" ] || { echo 'pi: state directory must not be a symlink' >&2; exit 1; }
      case "$PI_CONFIG" in
        /nix/store/*) ;;
        *) mkdir -p -- "$PI_CONFIG/extensions" "$PI_CONFIG/skills" "$PI_CONFIG/prompts" "$PI_CONFIG/themes" ;;
      esac
      # Reject both parents and descendants of protected paths, after resolving links.
      overlaps() {
        case "$1/" in "$2/"* ) return 0 ;; esac
        case "$2/" in "$1/"* ) return 0 ;; esac
        return 1
      }
      for protected in / /nix /etc /run /proc /sys /dev "$PI_HOME/.ssh" "$PI_HOME/.gnupg" "$PI_HOME/.aws" "$PI_HOME/.kube" "$PI_HOME/.config" "$PI_HOME/.local/share" "$PI_HOME/.local/state" "$PI_STATE" "$PI_SECRET" /pi-config /pi-secret; do
        protected="$(realpath -m -- "$protected")"
        # / is forbidden only as the workspace itself, not as every path's parent.
        if [ "$protected" = / ]; then
          [ "$PI_WORKSPACE" != / ] || { echo 'pi: refusing root workspace' >&2; exit 1; }
        elif overlaps "$PI_WORKSPACE" "$protected"; then
          echo "pi: workspace overlaps protected path: $protected" >&2; exit 1
        fi
      done
      if overlaps "$PI_WORKSPACE" "$PI_HOME" && [ "$PI_WORKSPACE" != "$PI_HOME" ] && [[ "$PI_HOME/" != "$PI_WORKSPACE/"* ]]; then
        : # ordinary directories below home are allowed
      elif overlaps "$PI_WORKSPACE" "$PI_HOME"; then
        echo 'pi: refusing home or its ancestor as workspace' >&2; exit 1
      fi
      # The source of a Hjem link can be a store path or the impure dots directory.
      case "$PI_CONFIG" in
        /nix/store/*) RUNTIME_ARGS+=(--ro-bind "$PI_CONFIG" /pi-config) ;;
        *) RUNTIME_ARGS+=(--bind "$PI_CONFIG" /pi-config) ;;
      esac
    '')
    mount-cwd
    (rw-bind (noescape ''"$PI_STATE/agent"'') (noescape ''"$HOME/.pi/agent"''))
    (ro-bind (noescape ''"$PI_SECRET"'') "/pi-secret")
    (set-env "PI_SKIP_VERSION_CHECK" "1")
    (set-env "PI_TELEMETRY" "0")
    (wrap-entry (entry: ''
      for name in settings.json models.json keybindings.json AGENTS.md AGENTS.override.md SYSTEM.md APPEND_SYSTEM.md extensions skills prompts themes; do
        ln -sfn -- "/pi-config/$name" "$HOME/.pi/agent/$name"
      done
      MISTRAL_API_KEY="$(cat /pi-secret)"
      if [ -z "$MISTRAL_API_KEY" ]; then echo 'pi: Mistral secret is empty' >&2; exit 1; fi
      export MISTRAL_API_KEY
      exec ${entry}
    ''))
  ]
)
