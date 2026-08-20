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

### Claude
```bash
ln -s ~/dev/env/claude/settings.json ~/.claude/settings.json
ln -s ~/dev/env/claude/hooks ~/.claude/hooks
ln -s ~/dev/env/claude/.i-have-adhd-always ~/.claude/.i-have-adhd-always
```

### Agents
```bash
ln -s ~/dev/env/agents ~/.agents
```

### Opencode
```bash
ln -s ~/dev/env/opencode/opencode.jsonc ~/.config/opencode/opencode.jsonc
```
