#!/usr/bin/env bash
#
# 处理 feeds 里的插件，并克隆需要覆盖/新增的第三方插件
# 必须在 openwrt 源码根目录执行（build.yml 已保证）
#
set -euo pipefail

clone() {
  local url="$1" dir="$2"
  shift 2
  echo "==> clone ${url} -> ${dir}"
  git clone --depth 1 "$@" "$url" "$dir"
}

echo "==> 删除 feeds 中要被覆盖的插件"
rm -rf feeds/packages/net/mosdns
rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocksr-libev,simple-obfs,tcping,v2ray-plugin,xray-plugin,geoview,shadow-tls,smartdns}
rm -rf feeds/luci/applications/{luci-app-mosdns,luci-app-passwall,luci-app-smartdns,luci-app-adguardhome}

echo "==> 克隆依赖插件"
# passwall 新版 xray-core (26.12.22+) go.mod 要求 Go >= 1.27；将官方多版本 golang 的默认版本切到 1.27（官方源已含 golang1.27）
if [ -f feeds/packages/lang/golang/golang-values.mk ]; then
  sed -i 's/^GO_DEFAULT_VERSION:=.*/GO_DEFAULT_VERSION:=1.27/' feeds/packages/lang/golang/golang-values.mk
  grep '^GO_DEFAULT_VERSION' feeds/packages/lang/golang/golang-values.mk
fi

# passwall 的依赖包（xray-core / sing-box / hysteria / geoview ...）
clone https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git package/pwpage
# passwall-packages 里的 shadowsocks-rust 未适配 immortalwrt vendor 离线构建，保留使用官方 feeds 版本
rm -rf package/pwpage/shadowsocks-rust
# cargo-vendor-github 的 vendor 预打包文件未同步到官方镜像，本地回退重打包时 zstd -T0 多线程压缩会导致外层 tar.zst 哈希不稳定；
# 将 shadowsocks-rust 的 vendor 外层 PKG_HASH 设为 skip（上游源码包 PKG_VENDOR_HASH 与 Cargo.lock 内各 crate 校验仍保留）
if [ -f feeds/packages/net/shadowsocks-rust/Makefile ]; then
  sed -i 's/^PKG_HASH:=.*/PKG_HASH:=skip/' feeds/packages/net/shadowsocks-rust/Makefile
fi

mkdir -p package/small
pushd package/small > /dev/null

# 主题
clone https://github.com/eamonxg/luci-theme-aurora.git luci-theme-aurora -b master
# 定时控制
# clone https://github.com/gaobin89/luci-app-timecontrol.git luci-app-timecontrol -b js

# homeproxy（immortalwrt 版本，规则文件由 scripts/homeproxy.sh 在后面补）
# clone https://github.com/immortalwrt/homeproxy.git homeproxy -b master

# lucky
clone https://github.com/gdy666/luci-app-lucky.git luci-app-lucky -b main

# smartdns
clone https://github.com/pymumu/luci-app-smartdns.git luci-app-smartdns -b master

# VIKINGYFY/packages（一堆 luci 依赖）
# clone https://github.com/VIKINGYFY/packages.git VIKINGYFY-packages -b main

# passwall / passwall2
clone https://github.com/Openwrt-Passwall/openwrt-passwall.git luci-app-passwall -b main
clone https://github.com/Openwrt-Passwall/openwrt-passwall2.git luci-app-passwall2 -b main

# ssrp
#clone https://github.com/fw876/helloworld.git luci-app-ssr-plus -b dev
# find ./ | grep Makefile | grep mosdns | xargs rm -f

# mosdns
clone https://github.com/sbwml/luci-app-mosdns.git luci-app-mosdns -b v5

# adguardhome
# git clone -b 2024.09.05 --depth 1 https://github.com/XiaoBinin/luci-app-adguardhome.git
clone https://github.com/kenzok78/luci-app-adguardhome.git luci-app-adguardhome -b main
# git clone -b master --depth 1 https://github.com/rufengsuixing/luci-app-adguardhome.git

# 网络测速
clone https://github.com/muink/luci-app-netspeedtest.git luci-app-netspeedtest -b master
# clone https://github.com/sirpdboy/netspeedtest.git luci-app-netspeedtest -b main

# openclash
# clone https://github.com/vernesong/OpenClash.git OpenClash -b master

# 透明代理系
# clone https://github.com/nikkinikki-org/OpenWrt-nikki.git luci-app-nikki -b main
# clone https://github.com/nikkinikki-org/OpenWrt-momo.git luci-app-momo -b main
# clone https://github.com/QiuSimons/luci-app-daed.git luci-app-daed -b master

# 流量监控（luci 前端 + bandix 核心包；核心是预编译二进制，按架构从 release 下载）
clone https://github.com/timsaya/luci-app-bandix.git luci-app-bandix -b main
clone https://github.com/timsaya/openwrt-bandix.git openwrt-bandix -b main

# 网盘（alist 的继任者，取代已失效的 aliyundrive-webdav）
clone https://github.com/sbwml/luci-app-openlist2.git luci-app-openlist2 -b main

#luci-app-wolplus
clone https://github.com/animegasan/luci-app-wolplus.git luci-app-wolplus -b main

# 温度显示（状态页）
# clone https://github.com/gSpotx2f/luci-app-temp-status.git luci-app-temp-status -b master

popd > /dev/null

echo "==> 清理悬空软链（feeds 目录已删除、又没有补回来的那些包）"
if [ -d package/feeds ]; then
  find package/feeds -xtype l -delete
fi
echo "悬空软链数量: $(find package/feeds -xtype l 2>/dev/null | wc -l)"

echo "✅ packages.sh 完成"