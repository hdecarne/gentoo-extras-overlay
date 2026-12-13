# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

if [[ ${PV} == *9999 ]]; then
	inherit go-module git-r3
else
	inherit go-module
fi

DESCRIPTION="adjudex MCP server - Virtual stock portfolio management for AI agents"
HOMEPAGE="https://github.com/tdrn-org/adjudex-mcp"

if [[ ${PV} == *9999 ]]; then
	EGIT_REPO_URI="https://github.com/tdrn-org/${PN}-mcp.git"
	EGIT_BRANCH="main"
else
	SRC_URI="https://github.com/tdrn-org/${PN}-mcp/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
fi

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

RESTRICT="strip network-sandbox"

DEPEND="acct-group/mcp
	acct-user/${PN}"
	RDEPEND="${DEPEND}"

BDEPEND=">=dev-lang/go-1.27.0
	net-libs/nodejs[npm]"

src_compile() {
	unset LDFLAGS
	unset npm_config_cache
	emake build
}

src_install() {
	newbin "build/bin/${PN}-mcp" "${PN}"
	keepdir "/etc/${PN}"
	keepdir "/var/lib/${PN}"
	newconfd "${FILESDIR}/${PN}.confd" ${PN}
	newinitd "${FILESDIR}/${PN}.initd" ${PN}
	fowners ${PN}:mcp "/etc/${PN}"
	fowners ${PN}:mcp "/var/lib/${PN}"
}
