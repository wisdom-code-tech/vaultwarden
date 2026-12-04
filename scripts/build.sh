#!/bin/bash
set -euo pipefail

readonly PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly PACKAGE_DIR="${PROJECT_ROOT}/packaging/vaultwarden"
readonly DIST_DIR="${PROJECT_ROOT}/dist"
readonly FNPACK="${PROJECT_ROOT}/.tools/fnpack-1.3.4"

if [ ! -x "${FNPACK}" ]; then
  echo "未找到 fnpack 1.3.4，请先执行 make tools。" >&2
  exit 1
fi

set --
if [ -n "${FNPACK_KEY:-}" ] || [ -n "${FNPACK_CERT:-}" ]; then
  set -- --key "${FNPACK_KEY:?必须指定签名私钥路径}" --cert "${FNPACK_CERT:?必须指定签名证书路径}"
fi

mkdir -p "${DIST_DIR}"
(
  cd "${PACKAGE_DIR}"
  "${FNPACK}" build "$@"
)

fpk_file="$(find "${PACKAGE_DIR}" -maxdepth 1 -type f -name '*.fpk' -print -quit)"
if [ -z "${fpk_file}" ]; then
  echo "fnpack 未生成 FPK 文件。" >&2
  exit 1
fi
mv "${fpk_file}" "${DIST_DIR}/vaultwarden.fpk"
echo "构建完成: ${DIST_DIR}/vaultwarden.fpk"
