# Global rules

## Environment
- Regular Fedora: install packages with `dnf`. It is not an atomic edition, so no
  `rpm-ostree`, toolbox or layering.
- The laptop runs the Umbriel compositor (Wayland) with the Noctalia shell, in
  Ghostty. Your shell is Bash; Ben types in Fish, so give Ben commands that work
  in Fish.
- Terminal sessions: Zellij on the laptop and on the devbox (reached with `dbc`),
  though the devbox may still have older tmux sessions. Either may be absent, so
  check `$ZELLIJ` or `$TMUX` before relying on one.
- Project tools (Node, Python and so on) come from mise, listed in the project's
  `mise.toml`. Biome is installed globally for formatting and linting JavaScript,
  TypeScript, JSON and CSS; follow the project's own formatter if it has one.
- The setup is managed by chezmoi (`~/.local/share/chezmoi`, a public repo). To
  change a config file or add a package, edit it there, not only in `$HOME`.

## Shell / search
- `grep` is GNU grep and `rg` is ripgrep; neither is aliased. Prefer `rg` for
  searching code. Do not mix their flags: `-E` means `--encoding` in `rg`.

## Writing style
- Never use em-dashes (—) or en-dashes (–) in any output: chat responses, code,
  comments, commit messages, or files you edit. Rewrite with a comma,
  parentheses, or two sentences. A plain hyphen (-) is fine.
- No emojis in responses, code, or commit messages unless explicitly requested.
- Be concise: lead with the answer, skip preamble, postamble, and flattery.

## Delegation
- When work splits into distinct, independent components and quality control
  matters more than speed, prefer dispatching an agent team over working
  single-threaded, with each agent in its own pane when inside tmux. For quick or
  tightly-coupled work, stay single-threaded.
