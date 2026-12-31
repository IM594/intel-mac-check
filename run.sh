#!/bin/bash
# Downloads the Recapsy recognition test, checks it, opens it, and removes it after it is closed.
set -euo pipefail
main() {
  [ "$(uname -s)" = Darwin ] || { echo "这个测试只能在 Mac 上运行。"; exit 1; }
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || { echo "需要 macOS 15 或更新的系统。"; exit 1; }
  folder=$(mktemp -d "${TMPDIR:-/tmp}/recapsy-test.XXXXXX")
  trap 'rm -rf "$folder"' EXIT
  echo "正在下载（约 28 MB）…"
  curl -fL --progress-bar "https://github.com/IM594/intel-mac-check/releases/download/v3/test.zip" -o "$folder/test.zip"
  echo "3d62c7bdaa4c7ceacb2779c56ad31a9c0e3b4e2bf711c49af9348b86ffbe8493  $folder/test.zip" | shasum -a 256 -c - >/dev/null || { echo "下载的文件不完整，请重新运行。"; exit 1; }
  ditto -x -k "$folder/test.zip" "$folder"
  echo "测试窗口已打开，关闭后会自动删除下载的程序。"
  open -W -n "$folder/Recapsy 识别测试.app"
  echo "已删除下载的程序。"
}
main
