#!/bin/bash

echo "install mac ports ---------------------------------------------------"

sudo port install stow -cf
sudo port install wget -cf
sudo port install tree -cf
sudo port install fd -cf
sudo port install bat -cf
sudo port install coreutils tree
# sudo port install fzf -cf
# sudo port install go -cf
sudo port install ripgrep -cf
# sudo port install rust -cf
# sudo port install cargo -cf
# sudo port install alacritty -cf
# sudo port install lazygit -cf

echo "install oh-my-zsh ---------------------------------------------------"
# sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

echo "install Nerd Fonts --------------------------------------------------"
curl -fsSL https://raw.githubusercontent.com/getnf/getnf/main/install.sh | bash
"$HOME/.local/bin/getnf" && fc-cache -f

echo "save screenshots to a folder------------------------------------------"
mkdir "${HOME}/Screenshots"
defaults write com.apple.screencapture location -string "${HOME}/Screenshots"

echo "run stow ------------------------------------------------------------"

cd ~/.dotfiles-mac/ || return
mkdir -p ~/.config/_BKP

mv ~/.config/alacritty ~/.config/_BKP/
mv ~/.config/nvim ~/.config/_BKP/

mv ~/.zshrc ~/.zshrc-original

echo "\.DS_Store" >>~/.stow-global-ignore

#stow --adopt alacritty
stow --adopt nvim
#stow --adopt lazyvim
stow --adopt home
stow --adopt rift

echo "fix ssh permission -----------------------------------------------------"
cd ~ && ./.ssh/fix_ssh_permission.sh
ssh-add -K

#show hidden files
# defaults write com.apple.finder AppleShowAllFiles TRUE
# killall Finder
