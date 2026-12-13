# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

DESCRIPTION="The malleable knowledge base for you and your team."
HOMEPAGE="https://silverbullet.md/"
SRC_URI="https://github.com/silverbulletmd/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
        Apache-2.0 BSD CC0-1.0 CDLA-Permissive-2.0 ISC MIT MPL-2.0
        Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"

IUSE="headless-chrome"

RESTRICT="network-sandbox"

RDEPEND=""
DEPEND="acct-group/${PN}
	acct-user/${PN}
	headless-chrome? ( www-client/chrome-headless-shell-bin )
	${RDEPEND}"
BDEPEND="virtual/pkgconfig
	net-libs/nodejs[npm]
	dev-lang/rust"


NPM_OPTS="--quiet --no-progress"

src_prepare() {
	eapply_user
	unset npm_config_cache
	npm install ${NPM_OPTS} || die "prepare failed"
}

src_compile() {
	npm run build ${NPM_OPTS} || die "compile failed"
	npm run build:plug-compile ${NPM_OPTS} || die "compile failed"
	cargo build --release -p silverbullet || die "compile failed"
	cargo build --release -p sb || die "compile failed"
}

src_install() {
	cargo install --root "${ED}/usr" --path bin/silverbullet || die "install failed"
	cargo install --root "${ED}/usr" --path bin/sb || die "install failed"
	newconfd "${FILESDIR}/${PN}.confd" "${PN}"
	newinitd "${FILESDIR}/${PN}.initd" "${PN}"
	keepdir "/var/lib/${PN}"
	keepdir "/var/log/${PN}"
	fowners ${PN}:${PN} "/var/lib/${PN}"
	fowners ${PN}:${PN} "/var/log/${PN}"
}
