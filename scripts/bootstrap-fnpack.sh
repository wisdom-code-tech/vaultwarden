#!/bin/bash
set -euo pipefail

readonly FNPACK_VERSION="1.3.4"
readonly DARWIN_ARM64_SHA256="7ebe7f98fd4ace4be29991a4c5c7637de265740d6f19db2177d351e5ed307e6f"
readonly LINUX_AMD64_SHA256="f1c8579c161b4dea79cbe193343a32a52b238a77312c73ade7672880408a0269"
readonly PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly TOOL_DIR="${PROJECT_ROOT}/.tools"
readonly TOOL_PATH="${TOOL_DIR}/fnpack-${FNPACK_VERSION}"

if [ -x "${TOOL_PATH}" ]; then
  exit 0
fi

os_name="$(uname -s)"
arch_name="$(uname -m)"
case "${os_name}/${arch_name}" in
  Darwin/arm64)
    platform="darwin-arm64"
    expected_sha256="${DARWIN_ARM64_SHA256}"
    ;;
  Linux/x86_64)
    platform="linux-amd64"
    expected_sha256="${LINUX_AMD64_SHA256}"
    ;;
  *)
    echo "当前自动引导不支持 ${os_name}/${arch_name}；请按飞牛文档安装 fnpack ${FNPACK_VERSION}。" >&2
    exit 1
    ;;
esac

mkdir -p "${TOOL_DIR}"
temp_path="${TOOL_PATH}.download"
curl -fsSL --retry 3 "https://static2.fnnas.com/fnpack/fnpack-${FNPACK_VERSION}-${platform}" -o "${temp_path}"
actual_sha256="$(shasum -a 256 "${temp_path}" | awk '{print $1}')"
if [ "${actual_sha256}" != "${expected_sha256}" ]; then
  echo "fnpack 校验失败，拒绝使用下载文件。" >&2
  exit 1
fi
chmod 0755 "${temp_path}"
mv "${temp_path}" "${TOOL_PATH}"
echo "已安装项目本地 fnpack ${FNPACK_VERSION}。"
