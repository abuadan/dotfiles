#!/usr/bin/env bash

set +ex

SCRIPT=$(realpath "$0")
DIR=$(dirname "$SCRIPT")

. "$DIR/../../setup/utils/pretty_echo.sh" --source-only
. "$DIR/../../setup/utils/dotfiles_home.sh" --source-only

# download_gcloud() {

# }

if [[ "$(uname)" == "Darwin" ]]; then
	info "Downloading and install gcloud cli."
	mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}"/gcloud_installation
	curl -fsSL https://sdk.cloud.google.com >"${XDG_DATA_HOME:-$HOME/.local/share}"/gcloud_installation/install.sh ||
		error "Downloading the gcloud installer failed"
	bash "${XDG_DATA_HOME:-$HOME/.local/share}"/gcloud_installation/install.sh --disable-prompts --install-dir="${XDG_DATA_HOME:-$HOME/.local/share}"
fi

echo -e
success "Done."
