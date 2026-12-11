{
  pkgs,
  jail-nix,
  secretPath,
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
  configDir = builtins.path {
    path = ../dots/pi;
    name = "pi-config";
  };
  secret = lib.escapeShellArg secretPath;
in
jail "pi" pkgs.pi-coding-agent (
  with jail.combinators;
  [
    network
    (add-pkg-deps (basePackages ++ extraPackages))
    (add-runtime ''
      HOME="$(realpath -e -- "''${HOME:?pi: HOME must be set}")"
      export HOME
      export LANG="''${LANG:-C.UTF-8}"
      export TERM="''${TERM:-dumb}"
      cd -P -- .
      workspace_root="$HOME/workspace"
      if [[ "$(realpath -e -- "$workspace_root" 2>/dev/null)" != "$workspace_root" || "$PWD" != "$workspace_root/"* ]]; then
        echo "pi: start inside a project under $workspace_root" >&2
        exit 1
      fi
      relative_dir="''${PWD#"$workspace_root"/}"
      workspace="$workspace_root/''${relative_dir%%/*}"
      jail_cwd="/workspace''${PWD#"$workspace"}"

      # Bubblewrap's directory bind includes child mounts.
      if ! ${lib.getExe' pkgs.util-linux "findmnt"} --kernel --list --json --output TARGET |
        ${lib.getExe pkgs.jq} -e --arg workspace "$workspace" \
          'all(.filesystems[].target; . != $workspace and (startswith($workspace + "/") | not))' >/dev/null; then
        echo 'pi: workspace must be free of mount points' >&2
        exit 1
      fi
      if [[ -L "$workspace/.git" || ( -e "$workspace/.git" && ! -d "$workspace/.git" ) ]]; then
        echo 'pi: use a regular clone for this workspace' >&2
        exit 1
      fi

      if [[ ! -f ${secret} ]] || ! mistral_key="$(cat -- ${secret})" || [[ ! "$mistral_key" =~ ^[^[:space:]]+$ ]]; then
        echo 'pi: provision a readable, nonempty Mistral key before launching' >&2
        exit 1
      fi

      state_id="$(printf '%s' "$workspace" | sha256sum)"
      session_dir="$HOME/.local/state/jailed-pi/workspaces/''${state_id%% *}"
      if [[ "$(realpath -m -- "$session_dir")" != "$session_dir" ]]; then
        echo 'pi: workspace session path must not use symlinks' >&2
        exit 1
      fi
      umask 077
      mkdir -p -- "$session_dir"
      if [[ "$(realpath -e -- "$session_dir")" != "$session_dir" ]]; then
        echo 'pi: workspace session path changed during setup' >&2
        exit 1
      fi

      # Use the argument FD so the key stays out of bubblewrap's command line.
      exec {mistral_args_fd}< <(printf '%s\0' --setenv MISTRAL_API_KEY "$mistral_key")
      RUNTIME_ARGS+=(--args "$mistral_args_fd" --bind "$workspace" /workspace --chdir "$jail_cwd")
      if [[ -d "$workspace/.git" ]]; then
        RUNTIME_ARGS+=(--ro-bind "$workspace/.git" /workspace/.git)
      fi
      RUNTIME_ARGS+=(--bind "$session_dir" /pi-sessions)
    '')
    (set-env "PI_CODING_AGENT_SESSION_DIR" "/pi-sessions")
    (wrap-entry (entry: ''
      mkdir -p -- "$HOME/.pi/agent"
      ln -s -- "${configDir}"/* "$HOME/.pi/agent/"
      exec ${entry}
    ''))
  ]
)
