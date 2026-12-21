# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

APP_PN="${PN%%-*}"

DESCRIPTION="Installs init scripts to run Webtop via podman"
HOMEPAGE="https://github.com/linuxserver/docker-webtop"
#SRC_URI=""

S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="acct-group/${APP_PN}
	acct-user/${APP_PN}"

src_prepare() {
	default

	cp "${FILESDIR}/settings.env" "${T}/settings.env" || die "prepare failed"
	local uid=$(id -u ${APP_PN})
	local gid=$(id -g  ${APP_PN})
	sed -e "s|__uid__|${uid}|g" \
		-e "s|__gid__|${gid}|g" \
		-i "${T}/settings.env" || die "prepare failed"
}

src_install() {
	newconfd "${FILESDIR}/${APP_PN}.confd" "${APP_PN}"
	newinitd "${FILESDIR}/${APP_PN}.initd" "${APP_PN}"

	keepdir "/etc/${APP_PN}"
	keepdir "/var/lib/${APP_PN}/config"

	insinto "/etc/${APP_PN}"
	doins "${T}/settings.env"

	fowners -R ${APP_PN}:${APP_PN} "/etc/${APP_PN}"
}
