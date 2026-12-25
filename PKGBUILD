# Maintainer: Koourl <469661756@qq.com>

pkgname=meatshell-autopac
pkgver=0.8.8
pkgrel=1
pkgdesc='Lightweight SSH/SFTP/terminal client (prebuilt binary)'
arch=('x86_64')
url='https://github.com/yituorou/meatshell'
license=('MIT' 'Apache-2.0')
provides=('meatshell')
conflicts=('meatshell' 'meatshell-bin')
depends=('fontconfig' 'freetype2' 'libxkbcommon' 'gtk3' 'hicolor-icon-theme')
# RDP sessions hand the account to FreeRDP's xfreerdp3, which is not linked
# into the binary and therefore cannot be a hard dependency.
optdepends=('freerdp: RDP remote desktop sessions')
# The released binary is already stripped.
options=('!strip' '!debug')
source_x86_64=("meatshell-${pkgver}-x86_64.tar.gz::https://github.com/yituorou/meatshell/releases/download/v${pkgver}/meatshell-v${pkgver}-linux-x86_64.tar.gz")
sha256sums_x86_64=('57b5cbee4805db5d067a424e4d5bb0606e5ab18e00c94737209a32d5cb8da4ba')

package() {
    local _dir="${srcdir}/meatshell-v${pkgver}-linux-x86_64"

    install -Dm755 "${_dir}/meatshell" "${pkgdir}/usr/bin/meatshell"
    # H.264 for the remote desktop's graphics pipeline, loaded at runtime from
    # /usr/lib/meatshell.
    install -Dm644 "${_dir}/libopenh264.so.8" "${pkgdir}/usr/lib/meatshell/libopenh264.so.8"
    install -Dm644 "${_dir}/meatshell.desktop" "${pkgdir}/usr/share/applications/meatshell.desktop"
    install -Dm644 "${_dir}/icon@512.png" "${pkgdir}/usr/share/icons/hicolor/512x512/apps/meatshell.png"
    install -Dm644 "${_dir}/README.md" "${pkgdir}/usr/share/doc/${pkgname}/README.md"
    install -Dm644 "${_dir}/THIRD_PARTY_NOTICES.md" "${pkgdir}/usr/share/doc/${pkgname}/THIRD_PARTY_NOTICES.md"
}
