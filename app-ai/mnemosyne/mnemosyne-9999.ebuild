# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

if [[ ${PV} == *9999 ]]; then
	inherit go-module git-r3
else
	inherit go-module
fi

DESCRIPTION="Mnemosyne MCP server - a peripheral memory system for AI agents"
HOMEPAGE="https://github.com/tdrn-org/mnemosyne"

if [[ ${PV} == *9999 ]]; then
	EGIT_REPO_URI="https://github.com/tdrn-org/${PN}.git"
	EGIT_BRANCH="main"
else
	SRC_URI="https://github.com/tdrn-org/${PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
fi

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RESTRICT="strip network-sandbox"

DEPEND="acct-group/mcp
	acct-user/${PN}"
	RDEPEND="${DEPEND}"

BDEPEND=">=dev-lang/go-1.27.0"

src_compile() {
	unset LDFLAGS
	emake build
}

src_install() {
	dobin "build/bin/${PN}"
	keepdir "/etc/${PN}"
	newconfd "${FILESDIR}/${PN}.confd" ${PN}
	newinitd "${FILESDIR}/${PN}.initd" ${PN}
	fowners ${PN}:mcp "/etc/${PN}"
}
