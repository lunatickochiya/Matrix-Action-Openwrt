#!/bin/bash
#=================================================
# this script is from https://github.com/lunatickochiya/Lunatic-s805-rockchip-Action
# Written By lunatickochiya
# QQ group :286754582  https://jq.qq.com/?_wv=1027&k=5QgVYsC
#=================================================

function autosetver() {
    version=24.10

    # 在文件的 'exit 0' 之前插入 DISTRIB_DESCRIPTION 信息
    sed -i "/^exit 0$/i\
    \echo \"DISTRIB_DESCRIPTION='OpenWrt $version Compiled by 2U4U'\" >> /etc/openwrt_release
    " package/kochiya/autoset/files/def_uci/zzz-autoset*

    # 使用通配符匹配所有以 zzz-autoset- 开头的文件并执行 grep
    for file in package/kochiya/autoset/files/def_uci/zzz-autoset-*; do
        grep DISTRIB_DESCRIPTION "$file"
    done
}


function set_firewall_allow() {
sed -i '/^	commit$/i\
	set firewall.@zone[1].input="ACCEPT"
' package/kochiya/autoset/files/def_uci/zzz-autoset*
}

function remove_error_package() {

packages=(
    "luci-app-dockerman"
    "luci-app-smartdns"
    "luci-app-openlist"
    "rtl8821cu"
    "xray-core"
    "smartdns"
)

for package in "${packages[@]}"; do
        echo "卸载软件包 $package ..."
        ./scripts/feeds uninstall $package
        echo "软件包 $package 已卸载。"
done

directories=(
    "feeds/luci/applications/luci-app-dockerman"
    "feeds/luci/applications/luci-app-smartdns"
    "feeds/luci/applications/luci-app-openlist"
    "feeds/lunatic7/rtl8821cu"
    "feeds/packages/net/xray-core"
    "feeds/packages/net/smartdns"
)

for directory in "${directories[@]}"; do
    if [ -d "$directory" ]; then
        echo "目录 $directory 存在，进行删除操作..."
        rm -r "$directory"
        echo "目录 $directory 已删除。"
    else
        echo "目录 $directory 不存在。"
    fi
done
rm -rf tmp
./scripts/feeds update -i
./scripts/feeds install -a -d y
        }

function remove_error_package_not_install() {

packages=(
    "luci-app-dockerman"
    "luci-app-smartdns"
    "luci-app-openlist"
    "rtl8821cu"
    "xray-core"
    "smartdns"
    "luci-app-filebrowser"
    "luci-app-filemanager"
)

for package in "${packages[@]}"; do
        echo "卸载软件包 $package ..."
        ./scripts/feeds uninstall $package
        echo "软件包 $package 已卸载。"
done

directories=(
    "feeds/luci/applications/luci-app-dockerman"
    "feeds/luci/applications/luci-app-smartdns"
    "feeds/luci/applications/luci-app-filebrowser"
    "feeds/luci/applications/luci-app-filemanager"
    "feeds/luci/applications/luci-app-openlist"
    "feeds/lunatic7/rtl8821cu"
    "feeds/lunatic7/shortcut-fe"
    "feeds/lunatic7/fullconenat-nft"
    "feeds/lunatic7/luci-app-turboacc"
    "feeds/packages/net/xray-core"
    "feeds/packages/net/smartdns"
)

for directory in "${directories[@]}"; do
    if [ -d "$directory" ]; then
        echo "目录 $directory 存在，进行删除操作..."
        rm -r "$directory"
        echo "目录 $directory 已删除。"
    else
        echo "目录 $directory 不存在。"
    fi
done

echo "升级索引"
./scripts/feeds update -i

for package2 in "${packages[@]}"; do
        echo "安装软件包 $package2 ..."
        ./scripts/feeds install $package2
        echo "软件包 $package2 已经重新安装。"
done
        }

function patch_openwrt() {
        for i in $( ls mypatch ); do
            echo Applying mypatch $i
            patch -p1 --no-backup-if-mismatch --quiet < mypatch/$i
        done
        }

function patch_openwrt_2410() {
        for i in $( ls mypatch-2410 ); do
            echo Applying mypatch-2410 $i
            patch -p1 --no-backup-if-mismatch --quiet < mypatch-2410/$i
        done
        }

function patch_package() {
        for packagepatch in $( ls feeds/packages/feeds-package-patch-2410 ); do
            cd feeds/packages/
            echo Applying feeds-package-patch-2410 $packagepatch
            patch -p1 --no-backup-if-mismatch < feeds-package-patch-2410/$packagepatch
            cd ../..
        done
        }

function patch_luci() {
        for lucipatch in $( ls feeds/luci/luci-patch-2410 ); do
            cd feeds/luci/
            echo Applying luci-patch-2410 $lucipatch
            patch -p1 --no-backup-if-mismatch < luci-patch-2410/$lucipatch
            cd ../..
        done
        }
function patch_lunatic7() {
        for lunatic7patch in $( ls feeds/lunatic7/lunatic7-revert ); do
            cd feeds/lunatic7/
            echo Revert lunatic7 $lunatic7patch
            patch -p1 -R --no-backup-if-mismatch < lunatic7-revert/$lunatic7patch
            cd ../..
        done
        }

function patch_rockchip() {
        for rockpatch in $( ls tpm312/core-2410 ); do
            echo Applying tpm312 $rockpatch
            patch -p1 --no-backup-if-mismatch --quiet < tpm312/core-2410/$rockpatch
        done
        # 启用 RK3399 VPU 硬解码（hantro: H.264/VP8；rkvdec: H.264/VP9），
        # 供 ffmpeg 的 v4l2m2m 解码器做转码（降码率）时使用
        for cfgfile in target/linux/rockchip/config-* target/linux/rockchip/*/config-*; do
            [ -f "$cfgfile" ] || continue
            for cfg in \
                CONFIG_MEDIA_SUPPORT=y \
                CONFIG_MEDIA_SUPPORT_FILTER=y \
                CONFIG_MEDIA_PLATFORM_SUPPORT=y \
                CONFIG_MEDIA_CONTROLLER=y \
                CONFIG_VIDEO_DEV=y \
                CONFIG_V4L2_MEM2MEM_DEV=y \
                CONFIG_VIDEOBUF2_CORE=y \
                CONFIG_VIDEOBUF2_V4L2=y \
                CONFIG_VIDEOBUF2_MEMOPS=y \
                CONFIG_VIDEOBUF2_DMA_CONTIG=y \
                CONFIG_VIDEOBUF2_VMALLOC=y \
                CONFIG_VIDEO_HANTRO=y \
                CONFIG_VIDEO_HANTRO_ROCKCHIP=y \
                CONFIG_VIDEO_ROCKCHIP_VDEC=y ; do
                sym="${cfg%%=*}"
                if grep -q "^${sym}=" "$cfgfile"; then
                    sed -i "s|^${sym}=.*|${cfg}|" "$cfgfile"
                else
                    echo "${cfg}" >> "$cfgfile"
                fi
            done
        done
        # 启用 CIFS/SMB 客户端内核支持（kmod-fs-cifs / mount.cifs）。
        # 已存在的配置不降级：现有的 =y 保持不动，只补齐缺失项或 is not set。
        for cfgfile in target/linux/rockchip/config-* target/linux/rockchip/*/config-*; do
            [ -f "$cfgfile" ] || continue
            for cfg in \
                CONFIG_CIFS=m \
                CONFIG_CIFS_XATTR=y \
                CONFIG_CIFS_POSIX=y \
                CONFIG_CIFS_ALLOW_INSECURE_LEGACY=y \
                CONFIG_NLS_UTF8=m \
                CONFIG_NLS_UCS2_UTILS=m \
                CONFIG_DNS_RESOLVER=m \
                CONFIG_NETFS_SUPPORT=m \
                CONFIG_CRYPTO_CMAC=m \
                CONFIG_CRYPTO_ECB=m \
                CONFIG_CRYPTO_CCM=m \
                CONFIG_CRYPTO_AEAD=m \
                CONFIG_CRYPTO_DES=m ; do
                sym="${cfg%%=*}"
                if grep -q "^${sym}=" "$cfgfile"; then
                    continue
                elif grep -q "^# ${sym} is not set" "$cfgfile"; then
                    sed -i "s|^# ${sym} is not set|${cfg}|" "$cfgfile"
                else
                    echo "${cfg}" >> "$cfgfile"
                fi
            done
        done
        rm -rf tpm312
        }

function patch_op_tele() {
        for telepatch in $( ls feeds/telephony/tele ); do
        cd feeds/telephony/
        echo Applying telepatch $telepatch
            patch -p1 --no-backup-if-mismatch < tele/$telepatch
        cd ../..
        done
        }
function patch_tele() {
    for telepatch in $( ls feeds/telephony/feeds-telephony-patch ); do
    cd feeds/telephony/
    echo Applying feeds-telephony-patch $telepatch
        patch -p1 --no-backup-if-mismatch < feeds-telephony-patch/$telepatch
    cd ../..
    done
        }

function patch_routing() {
    for routingpatch in $( ls feeds/routing/feeds-routing-patch ); do
    cd feeds/routing/
    echo Applying feeds-routing-patch $routingpatch
        patch -p1 --no-backup-if-mismatch --quiet < feeds-routing-patch/$routingpatch
    cd ../..
    done
        }

function patch_kernel61() {

for rockpatch in $( ls tpm312/openwrt-23.05-k6.1/core ); do
    echo Applying openwrt-23.05-k6.1 $rockpatch
    patch -p1 --no-backup-if-mismatch --quiet < tpm312/openwrt-23.05-k6.1/core/$rockpatch
done

directories2=(
    "package/kernel/mac80211"
    "package/kernel/mt76"
)

for directory2 in "${directories2[@]}"; do
    if [ -d "$directory2" ]; then
        echo "目录 $directory2 存在，进行删除操作..."
        rm -r "$directory2"
        echo "目录 $directory2 已删除。"
    else
        echo "目录 $directory2 不存在。"
    fi
done

source_directory="tpm312/package/kernel/mac80211"
source_directory2="tpm312/package/kernel/mt76"
target_directory="package/kernel/mac80211"
target_directory2="package/kernel/mt76"

# 检查源目录1是否存在
if [ -d "$source_directory" ]; then
    echo "源目录 $source_directory 存在。"

    # 检查目标目录1是否存在
    if [ -d "$target_directory" ]; then
        echo "目标目录 $target_directory 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory 不存在，进行恢复操作..."
        mv -f "$source_directory" "$target_directory"
        echo "目录 $source_directory 已移动到目标目录 $target_directory。"
    fi
else
    echo "源目录 $source_directory 不存在。"
fi

# 检查源目录2是否存在
if [ -d "$source_directory2" ]; then
    echo "源目录 $source_directory2 存在。"

    # 检查目标目录2是否存在
    if [ -d "$target_directory2" ]; then
        echo "目标目录 $target_directory2 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory2 不存在，进行恢复操作..."
        mv -f "$source_directory2" "$target_directory2"
        echo "目录 $source_directory2 已移动到目标目录 $target_directory2。"
    fi
else
    echo "源目录 $source_directory2 不存在。"
fi

rm -rf tpm312
}

function package69() {
directories2=(
    "package/kernel/mac80211"
    "package/kernel/mt76"
)

for directory2 in "${directories2[@]}"; do
    if [ -d "$directory2" ]; then
        echo "目录 $directory2 存在，进行删除操作..."
        rm -r "$directory2"
        echo "目录 $directory2 已删除。"
    else
        echo "目录 $directory2 不存在。"
    fi
done

source_directory="tpm312/package-69/kernel/mac80211"
source_directory2="tpm312/package-69/kernel/mt76"
target_directory="package/kernel/mac80211"
target_directory2="package/kernel/mt76"

# 检查源目录1是否存在
if [ -d "$source_directory" ]; then
    echo "源目录 $source_directory 存在。"

    # 检查目标目录1是否存在
    if [ -d "$target_directory" ]; then
        echo "目标目录 $target_directory 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory 不存在，进行恢复操作..."
        mv -f "$source_directory" "$target_directory"
        echo "目录 $source_directory 已移动到目标目录 $target_directory。"
    fi
else
    echo "源目录 $source_directory 不存在。"
fi

# 检查源目录2是否存在
if [ -d "$source_directory2" ]; then
    echo "源目录 $source_directory2 存在。"

    # 检查目标目录2是否存在
    if [ -d "$target_directory2" ]; then
        echo "目标目录 $target_directory2 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory2 不存在，进行恢复操作..."
        mv -f "$source_directory2" "$target_directory2"
        echo "目录 $source_directory2 已移动到目标目录 $target_directory2。"
    fi
else
    echo "源目录 $source_directory2 不存在。"
fi
}

function package611() {
directories3=(
    "package/kernel/mac80211"
    "package/kernel/mt76"
    "package/kernel/ath10k-ct"
    "package/kernel/mwlwifi"
)

for directory3 in "${directories3[@]}"; do
    if [ -d "$directory3" ]; then
        echo "目录 $directory3 存在，进行删除操作..."
        rm -r "$directory3"
        echo "目录 $directory3 已删除。"
    else
        echo "目录 $directory3 不存在。"
    fi
done

# 定义源目录和目标目录
source_directory1="tpm312/package-611/kernel/mac80211"
source_directory2="tpm312/package-611/kernel/mt76"
source_directory3="tpm312/package-611/kernel/ath10k-ct"
source_directory4="tpm312/package-611/kernel/mwlwifi"

target_directory1="package/kernel/mac80211"
target_directory2="package/kernel/mt76"
target_directory3="package/kernel/ath10k-ct"
target_directory4="package/kernel/mwlwifi"

# 检查源目录1是否存在
if [ -d "$source_directory1" ]; then
    echo "源目录 $source_directory1 存在。"

    # 检查目标目录1是否存在
    if [ -d "$target_directory1" ]; then
        echo "目标目录 $target_directory1 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory1 不存在，进行恢复操作..."
        mv -f "$source_directory1" "$target_directory1"
        echo "目录 $source_directory1 已移动到目标目录 $target_directory1。"
    fi
else
    echo "源目录 $source_directory1 不存在。"
fi

# 检查源目录2是否存在
if [ -d "$source_directory2" ]; then
    echo "源目录 $source_directory2 存在。"

    # 检查目标目录2是否存在
    if [ -d "$target_directory2" ]; then
        echo "目标目录 $target_directory2 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory2 不存在，进行恢复操作..."
        mv -f "$source_directory2" "$target_directory2"
        echo "目录 $source_directory2 已移动到目标目录 $target_directory2。"
    fi
else
    echo "源目录 $source_directory2 不存在。"
fi

# 检查源目录3是否存在
if [ -d "$source_directory3" ]; then
    echo "源目录 $source_directory3 存在。"

    # 检查目标目录3是否存在
    if [ -d "$target_directory3" ]; then
        echo "目标目录 $target_directory3 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory3 不存在，进行恢复操作..."
        mv -f "$source_directory3" "$target_directory3"
        echo "目录 $source_directory3 已移动到目标目录 $target_directory3。"
    fi
else
    echo "源目录 $source_directory3 不存在。"
fi

# 检查源目录4是否存在
if [ -d "$source_directory4" ]; then
    echo "源目录 $source_directory4 存在。"

    # 检查目标目录4是否存在
    if [ -d "$target_directory4" ]; then
        echo "目标目录 $target_directory4 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory4 不存在，进行恢复操作..."
        mv -f "$source_directory4" "$target_directory4"
        echo "目录 $source_directory4 已移动到目标目录 $target_directory4。"
    fi
else
    echo "源目录 $source_directory4 不存在。"
fi

}

function patch_kernel66() {

for rockpatch in $( ls tpm312/openwrt-23.05-k6.6/core ); do
    echo Applying openwrt-23.05-k6.6 $rockpatch
    patch -p1 --no-backup-if-mismatch --quiet < tpm312/openwrt-23.05-k6.6/core/$rockpatch
done

package611

rm -rf tpm312
}

function patch_kernel515-66() {

for rockpatch in $( ls tpm312/openwrt-23.05-k6.6/core ); do
    echo Applying openwrt-23.05-k6.6 $rockpatch
    patch -p1 --no-backup-if-mismatch --quiet < tpm312/openwrt-23.05-k6.6/core/$rockpatch
done

directories2=(
    "package/kernel/mac80211"
    "package/kernel/mt76"
)

for directory2 in "${directories2[@]}"; do
    if [ -d "$directory2" ]; then
        echo "目录 $directory2 存在，进行删除操作..."
        rm -r "$directory2"
        echo "目录 $directory2 已删除。"
    else
        echo "目录 $directory2 不存在。"
    fi
done

source_directory="tpm312/package/kernel/mac80211"
source_directory2="tpm312/package/kernel/mt76"
target_directory="package/kernel/mac80211"
target_directory2="package/kernel/mt76"

# 检查源目录1是否存在
if [ -d "$source_directory" ]; then
    echo "源目录 $source_directory 存在。"

    # 检查目标目录1是否存在
    if [ -d "$target_directory" ]; then
        echo "目标目录 $target_directory 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory 不存在，进行恢复操作..."
        mv -f "$source_directory" "$target_directory"
        echo "目录 $source_directory 已移动到目标目录 $target_directory。"
    fi
else
    echo "源目录 $source_directory 不存在。"
fi

# 检查源目录2是否存在
if [ -d "$source_directory2" ]; then
    echo "源目录 $source_directory2 存在。"

    # 检查目标目录2是否存在
    if [ -d "$target_directory2" ]; then
        echo "目标目录 $target_directory2 已经存在，无需移动。"
    else
        echo "目标目录 $target_directory2 不存在，进行恢复操作..."
        mv -f "$source_directory2" "$target_directory2"
        echo "目录 $source_directory2 已移动到目标目录 $target_directory2。"
    fi
else
    echo "源目录 $source_directory2 不存在。"
fi

rm -rf tpm312
}

function remove_firewall() {

directories1=(
    "package/network/config/firewall"
    "package/network/config/firewall4"
)

for directory1 in "${directories1[@]}"; do
    if [ -d "$directory1" ]; then
        echo "目录 $directory1 存在，进行删除操作..."
        rm -r "$directory1"
        echo "目录 $directory1 已删除。"
    else
        echo "目录 $directory1 不存在。"
    fi
done
        }

function feeds_replace() {

source_directory="feeds-bump/packages/kernel/ovpn-dco"
target_directory="feeds/packages/kernel/ovpn-dco"
source_directory2="feeds-bump/packages/utils/cryptsetup"
target_directory2="feeds/packages/utils/cryptsetup"
source_directory3="feeds-bump/telephony/libs/dahdi-linux"
target_directory3="feeds/telephony/libs/dahdi-linux"


# 定义源目录数组和目标目录数组
source_directories=("$source_directory" "$source_directory2" "$source_directory3")
target_directories=("$target_directory" "$target_directory2" "$target_directory3")

# 遍历数组中的每个源目录和目标目录
for ((i=0; i<${#source_directories[@]}; i++)); do
    source_dir=${source_directories[i]}
    target_dir=${target_directories[i]}

    # 检查源目录是否存在
    if [ -d "$source_dir" ]; then
        echo "源目录 $source_dir 存在。"

        # 检查目标目录是否存在
        if [ -d "$target_dir" ]; then
            echo "目标目录 $target_dir 存在，先删除目标目录..."
            rm -rf "$target_dir"
            echo "目标目录 $target_dir 已删除。"
        fi

        # 移动源目录到目标目录
        mv -f "$source_dir" "$target_dir"
        echo "目录 $source_dir 已移动到目标目录 $target_dir。"
    else
        echo "源目录 $source_dir 不存在。"
    fi
done

}

# add luci
function add_meson_ipt_packages() {
echo "$(cat package-configs/meson-ipt-2410.config)" >> package-configs/.config
mv -f package-configs/.config .config
}

function add_meson_nft_packages() {
echo "$(cat package-configs/meson-nft-2410.config)" >> package-configs/.config
mv -f package-configs/.config .config
}


function add_rockchip_ipt_packages() {
echo "$(cat package-configs/rockchip-ipt-2410.config)" >> package-configs/.config
mv -f package-configs/.config .config
}

function add_rockchip_nft_packages() {
echo "$(cat package-configs/rockchip-nft-2410.config)" >> package-configs/.config
mv -f package-configs/.config .config
}

function add_test_kernel_config() {
sed -i '1i\
CONFIG_TESTING_KERNEL=y\nCONFIG_HAS_TESTING_KERNEL=y\nCONFIG_LINUX_6_1=y' machine-configs/single/*
}

if [ "$1" == "meson-ipt" ]; then
autosetver
remove_error_package_not_install
patch_package
patch_luci
patch_lunatic7
add_meson_ipt_packages
elif [ "$1" == "meson-nft" ]; then
autosetver
remove_error_package_not_install
patch_package
patch_luci
patch_lunatic7
add_meson_nft_packages
elif [ "$1" == "rockchip-ipt" ]; then
autosetver
remove_error_package_not_install
patch_package
patch_luci
patch_lunatic7
patch_tele
patch_routing
add_rockchip_ipt_packages
elif [ "$1" == "rockchip-nft" ]; then
autosetver
remove_error_package_not_install
patch_package
patch_luci
patch_lunatic7
patch_tele
patch_routing
add_rockchip_nft_packages
elif [ "$1" == "patch-openwrt" ]; then
patch_openwrt_2410
patch_openwrt
elif [ "$1" == "rockpatch" ]; then
patch_rockchip
elif [ "$1" == "firewallremove" ]; then
remove_firewall
elif [ "$1" == "kernel61" ]; then
patch_kernel61
elif [ "$1" == "kernel66" ]; then
patch_kernel66
elif [ "$1" == "patchtele" ]; then
patch_op_tele
elif [ "$1" == "feeds-replace" ]; then
feeds_replace
elif [ "$1" == "add-test-config" ]; then
add_test_kernel_config
else
echo "Invalid argument"
fi
