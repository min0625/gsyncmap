#!/bin/bash

set -euo pipefail

[[ -n "${TRACE:-}" ]] && set -x

# Shims for non-interactive programs such as editors, full activation for interactive shells.
echo 'eval "$(mise activate bash --shims)"' >>~/.profile
echo 'eval "$(mise activate bash)"' >>~/.bashrc

mise trust .
mise install
mise exec -- go mod download

# For the VS Code Go extension.
mise exec -- go install golang.org/x/tools/gopls@latest
mise exec -- go install github.com/go-delve/delve/cmd/dlv@latest

# Do not block commits on branches without a hook config.
mise exec -- prek install --allow-missing-config

# Global, not in mise.toml: CI does not need gh. The extension updates
# .github/workflows/actions.lock.
mise use -g gh
mise exec -- gh extension install github/gh-actions-lock

# Optional per-user steps, not in version control. Keep them last, so that they can use and override
# everything above.
if [[ -f ".devcontainer/post_create.local.sh" ]]; then
    source ".devcontainer/post_create.local.sh"
fi

echo "Manual step left: run 'gh auth login' (needed for 'gh actions-lock')."
