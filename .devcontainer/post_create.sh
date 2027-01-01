#!/bin/bash

set -euo pipefail

# Shims for non-interactive programs such as editors, full activation for interactive shells.
# Do not create ~/.bash_profile: bash would then skip ~/.profile, which loads ~/.bashrc.
echo 'eval "$(mise activate bash --shims)"' >>~/.profile
echo 'eval "$(mise activate bash)"' >>~/.bashrc

mise trust .

mise install

mise exec -- go mod download

mise exec -- go install -v golang.org/x/tools/gopls@latest
mise exec -- go install -v github.com/go-delve/delve/cmd/dlv@latest

# Do not block commits on branches without a hook config.
mise exec -- prek install --allow-missing-config

# Global, not in mise.toml: CI does not need gh. The extension updates
# .github/workflows/actions.lock.
mise use -g gh
mise exec -- gh extension install github/gh-actions-lock

if [[ -f ".devcontainer/post_create.local.sh" ]]; then
    source ".devcontainer/post_create.local.sh"
fi
