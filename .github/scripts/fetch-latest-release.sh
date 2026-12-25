#!/usr/bin/env bash

set -euo pipefail

REPO="${MEATSHELL_REPO:-yituorou/meatshell}"
LATEST_MANIFEST_URL="${LATEST_MANIFEST_URL:-https://github.com/${REPO}/releases/latest/download/latest.json}"
MIN_TARBALL_SIZE="${MIN_TARBALL_SIZE:-10485760}"
RETRY_DELAY_BASE="${RETRY_DELAY_BASE:-10}"

if [[ ! "$MIN_TARBALL_SIZE" =~ ^[0-9]+$ || ! "$RETRY_DELAY_BASE" =~ ^[0-9]+$ ]]; then
  echo "错误: MIN_TARBALL_SIZE 和 RETRY_DELAY_BASE 必须是非负整数" >&2
  exit 2
fi

manifest=$(mktemp)
trap 'rm -f "$manifest"' EXIT

downloaded=0
for attempt in 1 2 3; do
  echo "=== 获取上游最新发布清单 (第 ${attempt}/3 次尝试) ===" >&2
  if curl --retry 3 --retry-delay 5 --retry-all-errors \
       --connect-timeout 30 --max-time 120 -fsSL \
       "$LATEST_MANIFEST_URL" -o "$manifest"; then
    downloaded=1
    break
  fi
  echo "警告: 获取 latest.json 失败" >&2
  if (( attempt < 3 )); then
    sleep $((attempt * RETRY_DELAY_BASE))
  fi
done

if (( downloaded == 0 )); then
  echo "错误: 无法获取 ${LATEST_MANIFEST_URL}" >&2
  exit 1
fi

if ! jq -e '.draft == false and .prerelease == false' "$manifest" >/dev/null; then
  echo "错误: 最新上游发布不是稳定的正式版本" >&2
  exit 1
fi

tag=$(jq -r '.tag_name // empty' "$manifest")
if [[ ! "$tag" =~ ^v([0-9]+(\.[0-9]+)+)$ ]]; then
  echo "错误: 非法的上游 tag: ${tag}" >&2
  exit 1
fi
version="${BASH_REMATCH[1]}"

asset_name="meatshell-${tag}-linux-x86_64.tar.gz"
asset_json=$(jq -r --arg name "$asset_name" '
  .assets[]? | select(.name == $name) |
  [.browser_download_url, (.size | tostring), (.digest // "")] | @tsv
' "$manifest" | head -n 1)

if [[ -z "$asset_json" ]]; then
  echo "错误: 上游发布 ${tag} 缺少 ${asset_name}" >&2
  exit 1
fi

IFS=$'\t' read -r url size digest <<< "$asset_json"

expected_url="https://github.com/${REPO}/releases/download/${tag}/${asset_name}"
if [[ "$url" != "$expected_url" ]]; then
  echo "错误: 下载地址不符合预期: ${url}" >&2
  echo "期望: ${expected_url}" >&2
  exit 1
fi

if [[ ! "$size" =~ ^[0-9]+$ ]] || (( size < MIN_TARBALL_SIZE )); then
  echo "错误: 压缩包大小 ${size} 小于最低要求 ${MIN_TARBALL_SIZE}" >&2
  exit 1
fi

if [[ ! "$digest" =~ ^sha256:([0-9a-fA-F]{64})$ ]]; then
  echo "错误: 上游清单缺少有效的 sha256 digest: ${digest}" >&2
  exit 1
fi
sha256="${BASH_REMATCH[1]}"
sha256="${sha256,,}"

echo "确认最新版本: ${version} (tag ${tag}), x86_64=${size} bytes, sha256=${sha256}" >&2

lines=(
  "version=${version}"
  "tag=${tag}"
  "sha256=${sha256}"
  "url=${url}"
  "size=${size}"
)

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  printf '%s\n' "${lines[@]}" >> "$GITHUB_OUTPUT"
else
  printf '%s\n' "${lines[@]}"
fi
