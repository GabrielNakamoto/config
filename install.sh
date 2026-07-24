#!/bin/bash

git clone https://github.com/gabrielnakamoto/config/ /tmp/config/
mv /tmp/config/.vimrc ~/
mv /tmp/config/.tmux.confg ~/
git clone https://github.com/vundlevim/vundle.vim.git ~/.vim/bundle/vundle.vim
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
curl --proto '=https' --tlsv1.2 -fssl https://yamafaktory.github.io/whetuu/install.sh | sh
