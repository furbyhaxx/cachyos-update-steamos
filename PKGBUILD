pkgname=cachyos-update-steamos
pkgver=0.1.2
pkgrel=1
pkgdesc="Integrate CachyOS repository and AUR updates with Steam's OS update UI"
arch=('any')
url="https://github.com/furbyhaxx/cachyos-update-steamos"
license=('MIT')
depends=('acl' 'bash' 'coreutils' 'gamescope-session-cachyos' 'pacman' 'pacman-contrib' 'shadow' 'util-linux')
optdepends=('paru: include installed AUR packages in checks and updates')
install=cachyos-update-steamos.install
source=(
    'holo-update'
    'paru-makepkg'
    'install-integration'
    'cachyos-update-steamos.hook'
    'cachyos-update-steamos.sysusers'
    'cachyos-update-steamos.tmpfiles'
    'LICENSE'
)
sha256sums=('3c4473704409eafceaa2879fdd8872746721b623d9f4ec1f8f4b1c6c3165ba54'
            '47bdacc1049a639293c251bbc1644e2493f5ff87dcc17b034ced85e4bf0a7565'
            'c353d28ca97391559d096f2516af6687505507f518b1938ff9dcca4b2192677e'
            '479d49629965de38b22c5e2ea7d1f1d5e05cda6fb19eef37e0d8f25bdfd29fa0'
            'f038c0704002543707bdbe41f267fa19c3613cb7cc3ae32d7281d03841c09830'
            '4453ba4cd35ae7b26d11bfa3121a5dec16ce127e5bfd74c01acb4b795c0f0df0'
            'c5ddf16eabe1c286632f6ff42834a3288eb0508079fdcb8c95ad9e95acd73669')

package() {
    install -Dm755 "$srcdir/holo-update" \
        "$pkgdir/usr/lib/cachyos-update-steamos/holo-update"
    install -Dm755 "$srcdir/paru-makepkg" \
        "$pkgdir/usr/lib/cachyos-update-steamos/paru-makepkg"
    install -Dm755 "$srcdir/install-integration" \
        "$pkgdir/usr/lib/cachyos-update-steamos/install-integration"
    install -Dm644 "$srcdir/cachyos-update-steamos.hook" \
        "$pkgdir/usr/share/libalpm/hooks/cachyos-update-steamos.hook"
    install -Dm644 "$srcdir/cachyos-update-steamos.sysusers" \
        "$pkgdir/usr/lib/sysusers.d/cachyos-update-steamos.conf"
    install -Dm644 "$srcdir/cachyos-update-steamos.tmpfiles" \
        "$pkgdir/usr/lib/tmpfiles.d/cachyos-update-steamos.conf"
    install -Dm644 "$srcdir/LICENSE" \
        "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
}
