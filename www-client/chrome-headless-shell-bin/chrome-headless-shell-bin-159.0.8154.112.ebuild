# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

MY_PN="${PN%-bin}"

DESCRIPTION="Chrome for Testing"
HOMEPAGE="https://googlechromelabs.github.io/chrome-for-testing/"
SRC_URI="amd64? ( https://storage.googleapis.com/chrome-for-testing-public/${PV}/linux64/chrome-headless-shell-linux64.zip )"

S="${WORKDIR}/chrome-headless-shell-linux64"

LICENSE=""Apache-2.0""
SLOT="0"
KEYWORDS="~amd64"

RESTRICT="strip"

DEPEND="app-accessibility/at-spi2-core
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa
	x11-libs/libxkbcommon
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr"
BDEPEND="virtual/pkgconfig
	app-arch/unzip"

src_install() {
	insinto "/opt/${MY_PN}"
	dodir "/opt/${MY_PN}"
	doins -r "."
	fperms 0755 "/opt/${MY_PN}/chrome-headless-shell"
	dosym ../../opt/${MY_PN}/chrome-headless-shell /usr/bin/chrome-headless-shell
}
