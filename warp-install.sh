#!/usr/bin/env bash
Green=$'\033[0;32m'
Red=$'\033[0;31m'
Yellow=$'\033[0;33m'
end=$'\033[0m'

# 代理地址，用于防止纯ipv6无法下载文件的问题，不过githubusercontent.com已经支持ipv6下载文件了，如果非要，则最后一定要加个 / ，否则出错
GHPROXY_URL=""

DOWNLOAD_URL="https://file.ovob.de5.net/a1b2c3d4e5f6"

SLEEP_TIME="${1:-${SLEEP_TIME:-0}}"

log() {
	local LEVEL="$1"
	local MSG="$2"
	case "${LEVEL}" in
		info)
            printf '%s%s%s\n' "${Green}" "${MSG}" "${end}"
			;;
		warn)
            printf '%s%s%s\n' "${Yellow}" "${MSG}" "${end}"
			;;
		error)
            printf '%s%s%s\n' "${Red}" "${MSG}" "${end}"
			;;
	esac
}

check_system() {
    local arch system url
    arch=$(uname -m)
    system=$(. /etc/os-release; printf '%s\n' "${ID}")

    log info "╔═══════════════════════════╗"
    log info $'\t架构：'"${arch}"
    log info $'\t系统：'"${system}"
    log info "╚═══════════════════════════╝"

    case "$arch" in
        x86_64)
            url="/warp-amd64"
            ;;
        aarch64)
            url="/warp-arm64"
            ;;
        *)
            log warn "脚本不适配当前系统"
            exit 1
            ;;
    esac

    case "${system}" in
        debian|ubuntu|alpine)
            apt-get update >/dev/null 2>&1
            apt-get install -y wget >/dev/null 2>&1
            ;;
        alpine)
            apk add --no-cache wget >/dev/null 2>&1
            ;;
        *)
            log error "系统不支持"
            exit 1
            ;;
    esac

    if ! wget -qO "/root/warp" "${GHPROXY_URL}${DOWNLOAD_URL}${url}"; then
        log error "下载失败"
        rm -f /root/warp
        exit 1
    fi

    chmod +x /root/warp
    log info "运行warp脚本"
    /root/warp "${SLEEP_TIME}"
    rm -f /root/warp-install.sh
}

check_system