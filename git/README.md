# Git

## Global .gitignore
```bash
mkdir -p ~/.config/git
ln -s ~/dev/env/git/ignore ~/.config/git/ignore
git config --global core.excludesFile ~/.config/git/ignore
```