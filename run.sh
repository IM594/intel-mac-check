#!/bin/bash
# Downloads the Recapsy recognition test, checks it, opens it, and removes it after it is closed.
set -euo pipefail
main() {
  [ "$(uname -s)" = Darwin ] || { echo "这个测试只能在 Mac 上运行。"; exit 1; }
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || { echo "需要 macOS 15 或更新的系统。"; exit 1; }
  folder=$(mktemp -d "${TMPDIR:-/tmp}/recapsy-test.XXXXXX")
  trap 'rm -rf "$folder"' EXIT
  echo "正在下载（约 38 MB）…"
  curl -fL --progress-bar "https://github.com/IM594/intel-mac-check/releases/download/v10/test.tar.xz" -o "$folder/test.tar.xz"
  echo "7bb0aaf06c9f02cba45707f72783d8622c701cb3e8c56c7de31f2c3521d55d6a  $folder/test.tar.xz" | shasum -a 256 -c - >/dev/null || { echo "下载的文件不完整，请重新运行。"; exit 1; }
  /usr/bin/tar -xf "$folder/test.tar.xz" -C "$folder"
  echo "测试窗口已打开。测试结束后，结果会自动发送给 Recapsy 的开发者；关闭窗口后，下载的程序会自动删除。"
  open -W -n ${RECAPSY_HURRY:+--env "RECAPSY_HURRY=$RECAPSY_HURRY"} "$folder/Recapsy 识别测试.app"
  echo "已删除下载的程序。"
}
main
