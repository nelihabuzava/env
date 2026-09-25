## Supports
- Bash
- Tmux
- Nvim

## Install
### Bash
```bash
ln -s ~/dev/env/bash/.bashrc ~/.bashrc
```

### Nvim
```bash
ln -s ~/dev/env/nvim ~/.config/nvim
```

### Tmux
```bash
ln -s ~/dev/env/tmux/.tmux.conf ~/.tmux.conf
```

Reload config
```bash
tmux source-file ~/.tmux.conf
```

Install TPM (Tmux Plugin Manager):
```bash
~/dev/env/tmux/tmux-install.sh
```

After installing TPM, start tmux and press `prefix` + `I` (capital i, as in Install) to install plugins.

### Agents and Claude
```bash
ln -s ~/dev/env/agents ~/.agents
ln -s ~/dev/env/claude/settings.json ~/.claude/settings.json
ln -s ~/.agents/skills ~/.claude/skills
ln -s ~/.agents/AGENTS.md ~/.claude/CLAUDE.md
ln -s ~/dev/env/claude/statusline-command.sh ~/.claude/statusline-command.sh
```

### Opencode
```bash
ln -s ~/dev/env/opencode/opencode.jsonc ~/.config/opencode/opencode.jsonc
```
