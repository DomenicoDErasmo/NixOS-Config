#!/usr/bin/env bash
# Rebuild the NixOS system and/or the Home Manager configuration from this flake.
#
# Usage: ./rebuild.sh [-u|--update] [-h|--help]
#   -u, --update   run `nix flake update` before rebuilding
#
# You'll be asked which nixosConfiguration and which homeConfiguration to
# switch to. Pick "skip" to leave either one alone.

set -euo pipefail

FLAKE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UPDATE=false

usage() {
  sed -n '2,8p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -u | --update) UPDATE=true ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

# List the attribute names of a flake output, e.g. nixosConfigurations.
list_configs() {
  nix eval --json "$FLAKE_DIR#$1" --apply builtins.attrNames | tr -d '[]"' | tr ',' ' '
}

# Prompt the user to pick one of the given options (or "skip").
# Prints the chosen option to stdout.
choose() {
  local prompt="$1"
  shift
  local PS3="$prompt: "
  local choice
  select choice in "$@" skip; do
    if [[ -n "$choice" ]]; then
      echo "$choice"
      return
    fi
    echo "Invalid selection, try again." >&2
  done
}

if $UPDATE; then
  echo ">>> Updating flake inputs"
  nix flake update --flake "$FLAKE_DIR"
fi

echo ">>> Reading configurations from $FLAKE_DIR"
read -ra nixos_configs <<<"$(list_configs nixosConfigurations)"
read -ra home_configs <<<"$(list_configs homeConfigurations)"

echo
echo "NixOS configurations:"
nixos_choice="$(choose "NixOS config" "${nixos_configs[@]}")"
echo
echo "Home Manager configurations:"
home_choice="$(choose "Home Manager config" "${home_configs[@]}")"
echo

if [[ "$nixos_choice" != skip ]]; then
  echo ">>> sudo nixos-rebuild switch --flake $FLAKE_DIR#$nixos_choice"
  sudo nixos-rebuild switch --flake "$FLAKE_DIR#$nixos_choice"
fi

if [[ "$home_choice" != skip ]]; then
  echo ">>> home-manager switch --flake $FLAKE_DIR#$home_choice"
  if command -v home-manager >/dev/null 2>&1; then
    home-manager switch --flake "$FLAKE_DIR#$home_choice"
  else
    # No home-manager CLI yet: build and run the activation script directly.
    nix run "$FLAKE_DIR#homeConfigurations.$home_choice.activationPackage"
  fi
fi

echo ">>> Done"
