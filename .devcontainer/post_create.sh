#!/bin/bash

set -euo pipefail

# Shims for non-interactive programs such as editors, full activation for interactive shells.
echo 'eval "$(mise activate bash --shims)"' >>~/.profile
echo 'eval "$(mise activate bash)"' >>~/.bashrc

mise trust .

mise install

mise exec -- go mod download

mise exec -- go install -v golang.org/x/tools/gopls@latest
mise exec -- go install -v github.com/go-delve/delve/cmd/dlv@latest

mise exec -- prek install --allow-missing-config

# Global because CI does not need it.
mise use -g gh
mise exec -- gh extension install github/gh-actions-lock

if [[ -f ".devcontainer/post_create.local.sh" ]]; then
    source ".devcontainer/post_create.local.sh"
fi
