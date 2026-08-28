#!/usr/bin/bash

set -u

if (( EUID != 0 )); then
    echo "Wrapper test skipped: root is required"
    exit 0
fi

project_root=$(cd "$(dirname "$0")/.." && pwd)
readonly project_root
readonly build_root=/var/cache/cachyos-update-steamos
readonly test_dir=$build_root/wrapper-test
created_user=0

cleanup() {
    rm -rf "$test_dir"
    if (( created_user == 1 )); then
        userdel _cachyos-update
    fi
}
trap cleanup EXIT

if ! getent passwd _cachyos-update >/dev/null; then
    useradd --system --home-dir /var/lib/cachyos-update-steamos/build-home \
        --shell /usr/bin/nologin _cachyos-update
    created_user=1
fi

mkdir -p "$test_dir"
cat > "$test_dir/PKGBUILD" <<'EOF'
pkgname=cachyos-update-wrapper-test
pkgver=1
pkgrel=1
arch=('any')
license=('MIT')
package() {
    install -Dm666 /dev/null "$pkgdir/usr/share/cachyos-update-wrapper-test/marker"
}
EOF

if ! (
    cd "$test_dir" || exit
    bash "$project_root/paru-makepkg" --noconfirm
); then
    echo "Expected the package build to succeed" >&2
    exit 1
fi

if find "$test_dir" ! -user root -print -quit | grep -q .; then
    echo "Wrapper left files owned by the build user" >&2
    exit 1
fi
if find "$test_dir" -perm /022 -print -quit | grep -q .; then
    echo "Wrapper left files writable by group or other" >&2
    exit 1
fi

rm -rf "$test_dir"
mkdir -p "$test_dir"
cat > "$test_dir/PKGBUILD" <<'EOF'
pkgname=cachyos-update-wrapper-failure-test
pkgver=1
pkgrel=1
arch=('any')
license=('MIT')
build() { return 1; }
package() { :; }
EOF

if (cd "$test_dir" && bash "$project_root/paru-makepkg" --noconfirm); then
    echo "Expected the failing package build to fail" >&2
    exit 1
fi
if find "$test_dir" ! -user root -print -quit | grep -q .; then
    echo "Failed build left files owned by the build user" >&2
    exit 1
fi

echo "All wrapper tests passed"
