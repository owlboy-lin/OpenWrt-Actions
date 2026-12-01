#!/bin/bash
set -e

# ===================== 国内加速 =====================
# 替换github为ghproxy加速
sed -i 's#https://github.com#https://mirror.ghproxy.com/https://github.com#g' feeds.conf.default
# dl源替换为清华镜像
sed -i 's#downloads.immortalwrt.org#mirrors.tuna.tsinghua.edu.cn/immortalwrt#g' dl/ || true

# ===================== 追加第三方apk插件源（passwall / passwall2 / mosdns / adguardhome） =====================
# rage-ac passwall2 apk feed（支持25.12 apk）
echo "src-git passwall2 https://github.com/rage-ac/openwrt-passwall2.git;25.12" >> feeds.conf.default-ac/openwrt-passwall2.git;25.12" >> feeds.conf.default
# passwall 一代适配apk分支
echo "src-git passwall https://github.com/rage-ac/openwrt-passwall.git;25.12" >> feeds.conf.default
# mosdns
echo "src-git mosdns https://github.com/sbwml/luci-app-mosdns.git;25.12" >> feeds.conf.default
# adguardhome
echo "src-git adguardhome https://github.com/sbwml/luci-app-adguardhome.git;25.12" >> feeds.conf.default

# 更新 feeds
./scripts/feeds update -a
./scripts/feeds install -a

# 可选：如果你需要打mt7988 wifi7补丁，放这里
# wget xxx.patch && patch -p1 < xxx.patch

echo "===== feeds 加载完成：passwall passwall2 mosdns adguardhome ====="
