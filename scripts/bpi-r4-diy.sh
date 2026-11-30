#!/bin/bash
# 替换feeds为国内镜像
sed -i 's#https://github.com#https://mirror.ghproxy.com/https://github.com#g' feeds.conf.default
# 替换dl源
sed -i 's#downloads.openwrt.org#mirrors.tuna.tsinghua.edu.cn/openwrt#g' dl/ || true

# 示例：替换feeds、打补丁
# sed -i 's#https://github.com/openwrt/packages#https://mirror#g' feeds.conf.default
# 你之前需要的mt7988 wifi7补丁、其他patch放这里
