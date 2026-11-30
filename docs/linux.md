# Linux/WSL: aplicação das configs

Não existe script automático de migração para Linux/WSL. A forma mais simples é usar symlinks para que as configs do repo sejam lidas diretamente.

Substitua `$REPO` pelo caminho local do clone:

```bash
REPO="$HOME/My-Configs-main"
```

## Symlinks comuns

```bash
ln -sfn "$REPO/shared/configs/Nvim" "$HOME/.config/nvim"
ln -sfn "$REPO/shared/configs/Kitty" "$HOME/.config/kitty"
ln -sfn "$REPO/shared/configs/starship/starship.toml" "$HOME/.config/starship.toml"
ln -sfn "$REPO/shared/configs/Git/.gitconfig" "$HOME/.gitconfig"
ln -sfn "$REPO/shared/configs/fastfetch" "$HOME/.config/fastfetch"
ln -sfn "$REPO/shared/configs/spicetify" "$HOME/.config/spicetify"
ln -sfn "$REPO/shared/configs/VScode" "$HOME/.config/Code/User"
ln -sfn "$REPO/shared/configs/Opencode" "$HOME/.config/opencode"

ln -sfn "$REPO/linux/configs/Fish" "$HOME/.config/fish"
ln -sfn "$REPO/linux/configs/Tmux/.tmux.conf" "$HOME/.tmux.conf"
mkdir -p "$HOME/.config/tmux"
ln -sfn "$REPO/linux/configs/Tmux/scripts" "$HOME/.config/tmux/scripts"
mkdir -p "$HOME/.config/neofetch" "$HOME/.config/zathura"
ln -sfn "$REPO/linux/configs/Neofetch/config.conf" "$HOME/.config/neofetch/config.conf"
ln -sfn "$REPO/linux/configs/zathura/zathurarc" "$HOME/.config/zathura/zathurarc"
```

Use `cp -r` no lugar de `ln` se preferir uma cópia independente.

## SSH

```bash
mkdir -p "$HOME/.ssh"
cp "$REPO/shared/configs/SSH/config" "$HOME/.ssh/config"
cp "$REPO/shared/configs/SSH/"*.pub "$HOME/.ssh/"
chmod 700 "$HOME/.ssh"
chmod 600 "$HOME/.ssh/config" "$HOME/.ssh/"*.pub
```

Não copie chaves privadas do repo. Gere ou importe chaves privadas diretamente na máquina.

## Plugins JetBrains

```bash
./linux/scripts/install-jetbrains-plugins.sh pycharm
./linux/scripts/install-jetbrains-plugins.sh idea
```

O script lê `shared/configs/PyCharm/plugins.txt` ou `shared/configs/IntelliJ/plugins.txt` e usa a build detectada em `~/.local/share/JetBrains/`. Para testar sem instalar:

```bash
DEST=/tmp/jb-preview ./linux/scripts/install-jetbrains-plugins.sh pycharm
```

## Tmux

Detalhes de atalhos, plugins e solução de problemas estão em `linux/configs/Tmux/README.md`.

## Ajustes locais

Alguns arquivos compartilhados contêm caminhos absolutos do Windows. Revise principalmente:

- `shared/configs/Nvim/init.lua`
- `shared/configs/VScode/settings.json`
- `shared/configs/PyCharm/options/`
- `shared/configs/IntelliJ/options/`
