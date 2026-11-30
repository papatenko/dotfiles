#!/bin/bash
set +x
set -euo pipefail

credential="$HOME/.config/opencode/coolify-bws.cred"
if [[ -f "$credential" ]]; then
    BWS_ACCESS_TOKEN=$(sudo -n /usr/bin/systemd-creds decrypt --name=coolify-bws "$credential" -)
else
    set -a
    source "$HOME/.env.bitwarden"
    set +a
fi
export BWS_ACCESS_TOKEN

COOLIFY_ACCESS_TOKEN=$("$HOME/.local/bin/bws" secret get 5f9d7161-9a8a-423c-b75c-b5120100b71d -o json 2>/dev/null | /usr/bin/jq -er '.value | strings | select(length > 0)') || {
    printf '%s\n' 'Coolify MCP: could not read API token from Bitwarden.' >&2
    exit 1
}
unset BWS_ACCESS_TOKEN COOLIFY_ACCESS_TOKEN_FILE
export COOLIFY_ACCESS_TOKEN

# Fedora's fnm shell shim path is transient; use the stable default alias.
export PATH="$HOME/.local/share/fnm/aliases/default/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
exec npx -y @masonator/coolify-mcp@3.10.1
