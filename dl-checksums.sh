#!/usr/bin/env sh
set -e
APP=pandoc
GHUSER=jgm
MIRROR=https://github.com/${GHUSER}/${APP}/releases/download

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl() {
    ver=$1
    os=$2
    arch=$3
    archive_type=${4:-tar.gz}

    platform="${os}-${arch}"
    file="${APP}-${ver}-${platform}.${archive_type}"
    lfile="${DIR}/${file}"
    url="${MIRROR}/${ver}/${file}"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download ${url}" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "invalid sha256 for ${url}: '${sum}'" >&2
        exit 1
    fi
    rm -f "$lfile"
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    ver=$1

    printf "  '%s':\n" "$ver"

    dl "$ver" linux arm64
    dl "$ver" linux amd64
    dl "$ver" windows x86_64 zip
}

for v in "${@:-3.14}"; do
    dl_ver "$v"
done
