#!/usr/bin/env bash
# Pull the default branch (master/main) of every git submodule.
# Skips submodules with uncommitted changes. Does not commit the new pointers
# in this repo; review with `git status` and commit when happy.

set -u

SCRIPT=$(realpath "$0")
DIR=$(dirname "$SCRIPT")

. "$DIR/setup/utils/pretty_echo.sh" --source-only

# Make sure every submodule is checked out before trying to update it.
git -C "$DIR" submodule update --init --recursive || error "Failed to init submodules"

update_submodule() {
	local path="$1" name branch
	name=$(basename "$path")

	if [ -n "$(git -C "$path" status --porcelain)" ]; then
		warning "$name: uncommitted changes, skipping"
		return 0
	fi

	git -C "$path" fetch origin --prune || {
		warning "$name: fetch failed"
		return 1
	}

	# Resolve the remote's default branch (master for oh-my-tmux, main for nvim).
	git -C "$path" remote set-head origin --auto >/dev/null 2>&1
	branch=$(git -C "$path" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)
	branch=${branch#origin/}
	if [ -z "$branch" ]; then
		warning "$name: could not determine default branch"
		return 1
	fi

	info "$name: updating to origin/$branch"
	git -C "$path" checkout "$branch" 2>/dev/null ||
		git -C "$path" checkout -b "$branch" --track "origin/$branch" || {
		warning "$name: could not check out $branch"
		return 1
	}
	git -C "$path" merge --ff-only "origin/$branch" || {
		warning "$name: $branch cannot be fast-forwarded"
		return 1
	}
}

failed=0
while IFS= read -r path; do
	update_submodule "$DIR/$path" || failed=1
done < <(git -C "$DIR" config --file .gitmodules --get-regexp '\.path$' | awk '{print $2}')

git -C "$DIR" submodule status
[ "$failed" -eq 0 ] || error "Some submodules failed to update"
info "Done. Run 'git status' to see updated submodule pointers."
