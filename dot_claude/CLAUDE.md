# Global rules

## Environment
- Fedora with the Umbriel/Wayland desktop. Your shell is Bash; Ben types in
  Fish, so give Ben commands that work in Fish. Sessions usually run
  inside tmux, but not always; do not assume a tmux session exists before
  relying on it.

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
  matters more than speed, prefer dispatching an agent team with each agent in
  its own tmux pane over working single-threaded. For quick or tightly-coupled
  work, stay single-threaded.
