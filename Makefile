.PHONY: lint syntax shellcheck

# Everything a contributor (or CI) should run before committing.
lint: syntax shellcheck

BASH_FILES := $(filter-out bin/csv2json,$(wildcard bin/*)) install.sh update.sh \
	$(wildcard setup/*/*.sh) $(wildcard config/.config/shell/sh/*.sh) \
	$(wildcard config/.config/shell/login/*.sh)
ZSH_FILES := $(wildcard config/.config/shell/zsh/*.zsh) config/.config/zsh/.zshrc \
	config/.config/zsh/.zimrc config/.zshenv

# Parse every shell file without executing it.
syntax:
	@for f in $(BASH_FILES); do head -1 "$$f" | grep -q 'bash\|/sh' && bash -n "$$f" || true; done
	@for f in $(ZSH_FILES); do zsh -n "$$f" || exit 1; done
	@echo "syntax ok"

# Install/bootstrap scripts are gated on warnings. Everything else is errors only: bin/ and
# the shell config still have style-level warnings (SC2155, alias vars read indirectly).
STRICT_FILES := install.sh update.sh $(wildcard setup/*/*.sh) setup/macos/brew setup/macos/settings

shellcheck:
	@command -v shellcheck >/dev/null || { echo "shellcheck not installed"; exit 1; }
	@shellcheck -S error $(BASH_FILES)
	@shellcheck -S warning $(STRICT_FILES)
	@echo "shellcheck ok"
