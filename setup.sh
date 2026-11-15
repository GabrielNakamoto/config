#!/bin/bash

curl --proto '=https' --tlsv1.2 -fsSL https://yamafaktory.github.io/whetuu/install.sh | sh
cp ./.vimrc ~/
git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
vim +PluginInstall +qall

if [ -n "${ZSH_VERSION+x}" ]; then
    source ~/.zshrc
elif [ -n "${BASH_VERSION+x}" ]; then
    source ~/.bashrc
