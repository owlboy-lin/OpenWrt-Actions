#!/usr/bin/env bash
set -euo pipefail

# 依赖环境变量：Firmware_Name、FILE_DATE
if [[ -z "${Firmware_Name:-}" || -z "${FILE_DATE:-}" ]]; then
  echo "ERROR: Firmware_Name or FILE_DATE env not set"
  exit 1
fi

cd openwrt

# 创建输出目录
mkdir -p ./artifact/firmware ./artifact/package ./artifact/buildinfo

# 复制 ipk
find ./bin/packages -type f -name "*.ipk" -exec cp {} ./artifact/package/ \;
# 复制 apk
find ./bin/packages -type f -name "*.apk" -exec cp {} ./artifact/package/ \;
# 删除 targets 下的 packages 目录
find ./bin/targets -type d -name "packages" -exec rm -rf {} +

# 复制 buildinfo / manifest
find ./bin/targets -type f \( -name "*.buildinfo" -o -name "*.manifest" \) -exec cp {} ./artifact/buildinfo/ \;
find ./bin/targets -type f \( -name "*.buildinfo" -o -name "*.manifest" \) -exec cp {} ./artifact/firmware/ \;

# 复制固件文件
find ./bin/targets -type f -exec cp {} ./artifact/firmware/ \;

# 复制配置
cp .config "./artifact/buildinfo/${Firmware_Name}.info"
cp .config "./artifact/firmware/${Firmware_Name}.info"
cp feeds.conf.default ./artifact/buildinfo/

cd ./artifact/firmware

# bash 原生替换文件名，不依赖 perl-rename
for f in *; do
  if [[ -f "$f" ]]; then
    new_name="${f//openwrt/${Firmware_Name}${FILE_DATE}}"
    if [[ "$f" != "$new_name" ]]; then
      mv -v "$f" "$new_name"
    fi
  fi
done

# 生成 sha256 校验文件
sha256sum * > sha256sums.txt

echo "FIRMWARE=$PWD" >> "$GITHUB_ENV"
echo "status=success" >> "$GITHUB_OUTPUT"
