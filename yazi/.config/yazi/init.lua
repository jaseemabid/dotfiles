require("no-status"):setup()
require("git"):setup()
require("zoxide"):setup({ update_db = true })
require("duckdb"):setup({ mode = "standard" })

-- Pretty previewers
local bat = [[bat --plain --color=always --paging=never --terminal-width="$w" "$1"]]
local glow_md = [[CLICOLOR_FORCE=1 glow -w=$w -s=dark "$1"]]
local glow_text = [[CLICOLOR_FORCE=1 glow -w=$w -s=dark - < "$1"]]
local w3m = [[w3m -T text/html -dump "$1"]]
local git_diff = [[
if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  echo "Not in a Git worktree"
  exit
fi

if ! git --literal-pathspecs ls-files --error-unmatch -- "$1" >/dev/null 2>&1; then
  echo "Untracked file"
  exit
fi

{
  if git --no-pager --literal-pathspecs diff --exit-code \
    --no-ext-diff --no-textconv --color=always HEAD -- "$1"; then
    echo "No changes against HEAD"
  fi
} | COLUMNS="$w" diff-so-fancy
]]

require("preview-cycle"):setup({
    markdown = { glow_md, bat },
    html = { w3m, bat },
    text = { glow_text, bat },
    source = { bat, git_diff },
})
