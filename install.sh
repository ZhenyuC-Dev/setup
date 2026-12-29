#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
git submodule update --init --recursive
if [ ! -d ../bujo-equals ]; then
  git clone git@github.com:ZhenyuC-Dev/bujo-equals.git ../bujo-equals
fi
test -e ../bujo-equals/.git
if ! git -C obsidian remote get-url internal >/dev/null 2>&1; then
  git -C obsidian remote add internal ssh://git@ddns.git.zhenyuc.dev:3022/zhenyuc/Obsidian.git
fi
git config --local alias.publish '!./publish.sh'
git -C obsidian config --local alias.publish '!../publish.sh'
git -C ../bujo-equals config --local alias.publish '!../setup/publish.sh'
git publish --check
