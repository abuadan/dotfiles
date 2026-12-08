#!/bin/zsh -f
# Fast replacement for starship's built-in git_status module.
#
# Starship 1.27 is slow in very large repos (~200k files) because it doesn't benefit
# from git's fsmonitor daemon; the `git` CLI does (~40ms vs 300ms+). This runs a single
# `git status` and prints the same symbols/order as the old [git_status] config.
# Prints nothing outside a git repo or when the tree is clean (starship then hides it).
# Wired up as [custom.gitstat] in starship.toml.

export GIT_OPTIONAL_LOCKS=0
# zsh -f starts without a locale; \uXXXX escapes below need UTF-8.
export LC_ALL=en_US.UTF-8

gitdir=$(git rev-parse --absolute-git-dir 2>/dev/null) || exit 0

# In huge repos (index > 10MB, e.g. ~200k files) scanning for untracked files costs ~0.4s per
# prompt even with core.untrackedcache, so skip it there (-uno) and drop the untracked count.
zmodload -F zsh/stat b:zstat
local -a untracked_flag=()
local -i index_size=0
zstat -A index_size +size -- $gitdir/index 2>/dev/null
(( index_size > 10485760 )) && untracked_flag=(-uno)

out=$(git status --porcelain=2 --branch --show-stash $untracked_flag 2>/dev/null) || exit 0

local -i stash=0 deleted=0 renamed=0 modified=0 staged=0 untracked=0 conflicted=0 ahead=0 behind=0
local line xy x y

for line in "${(@f)out}"; do
  case $line in
    '# stash '*)     stash=${line#\# stash } ;;
    '# branch.ab '*) # "# branch.ab +A -B"
                     local ab=(${=line#\# branch.ab })
                     ahead=${ab[1]#+}; behind=${ab[2]#-} ;;
    '? '*)           (( untracked++ )) ;;
    'u '*)           (( conflicted++ )) ;;
    '1 '*|'2 '*)
      xy=${line[3,4]}; x=${xy[1]}; y=${xy[2]}
      [[ ${line[1]} == 2 ]] && (( renamed++ ))
      [[ $x == [AMTC] ]] && (( staged++ ))
      [[ $x == D || $y == D ]] && (( deleted++ ))
      [[ $y == [MT] ]] && (( modified++ ))
      ;;
  esac
done

# Same order as starship's git_status: conflicted, stashed, deleted, renamed, modified, staged, untracked.
local res=""
(( conflicted )) && res+="=$conflicted "
(( stash ))      && res+=$'◃◈'"$stash "
(( deleted ))    && res+=$'\uf014'" $deleted "
(( renamed ))    && res+=$'\uf45a'" $renamed "
(( modified ))   && res+=$'\uf071'" $modified "
(( staged ))     && res+=$'\uf067'" $staged "
(( untracked ))  && res+=$'\uf059'" $untracked "
if (( ahead && behind )); then
  res+=$'⇕⇡'"${ahead}"$'⇣'"${behind} "
elif (( ahead )); then
  res+=$''" $ahead "
elif (( behind )); then
  res+=$''" $behind "
fi

[[ -n $res ]] && print -rn -- "$res "
exit 0
