# Copyright 1999-2023 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit go-module

MY_PV=${PV/_beta/-beta}
MY_PV=${MY_PV/_p/+security-}

DESCRIPTION="The tool for beautiful monitoring and metric analytics & dashboards"
HOMEPAGE="https://grafana.com"
SRC_URI="https://github.com/grafana/grafana/archive/v${MY_PV}.tar.gz -> ${P}.tar.gz"

S=${WORKDIR}/${PN}-${MY_PV/+/-}

LICENSE="AGPL-3"
SLOT="0"
KEYWORDS="~amd64"

#IUSE=""

RESTRICT="strip network-sandbox"

DEPEND="acct-group/grafana
	acct-user/grafana
	media-libs/fontconfig"
RDEPEND="!www-apps/grafana-bin"
BDEPEND="virtual/pkgconfig
	>=dev-lang/go-1.27.5
	<net-libs/nodejs-27.0.0[icu]
	virtual/pnpm"

src_prepare() {
	eapply_user
	sed -i "s:;reporting_enabled = .*:reporting_enabled = false:" \
		conf/sample.ini || die "prepare failed"
	sed -i "s:;check_for_updates = .*:check_for_updates = false:" \
		conf/sample.ini || die "prepare failed"
}

src_compile() {
	export NX_DAEMON=false
	export NX_ISOLATE_PLUGINS=false
	emake -j 1 all
}

src_install() {
	insinto /etc/grafana
	newins conf/sample.ini grafana.ini
	newins conf/ldap.toml ldap.toml

	dobin `(find bin -name grafana)`

	insinto "/usr/share/${PN}"
	doins -r public conf

	newconfd "${FILESDIR}/grafana.confd3" "${PN}"
	newinitd "${FILESDIR}/grafana.initd3" "${PN}"

	keepdir /var/{lib,log}/grafana
	fowners grafana:grafana /var/{lib,log}/grafana
	fperms 0750 /var/{lib,log}/grafana

	keepdir /var/lib/grafana/{dashboards,plugins}
	fowners grafana:grafana /var/lib/grafana/{dashboards,plugins}
	fperms 0750 /var/lib/grafana/{dashboards,plugins}

	keepdir /etc/grafana
	fowners grafana:grafana /etc/grafana/{grafana.ini,ldap.toml}
	fperms 0640 /etc/grafana/{grafana.ini,ldap.toml}
}
