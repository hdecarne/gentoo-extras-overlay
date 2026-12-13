# Copyright 2026 Holger de Carne
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit wrapper

S="${WORKDIR}"

DESCRIPTION="Fast, disk space efficient package manager (standalone binary)"
HOMEPAGE="https://pnpm.io"
SRC_URI="https://github.com/pnpm/pnpm/releases/download/v${PV}/pnpm-linux-x64.tar.gz -> ${P}.tar.gz"

LICENSE="MIT Apache-2.0 ISC BSD-2 BSD"
SLOT="0"
KEYWORDS="~amd64"

# Prebuilt binary, already stripped upstream; nothing left to strip.
RESTRICT="strip"

RDEPEND="!sys-apps/pnpm
	>=net-libs/nodejs-18:*"

# The payload is a prebuilt binary plus its JS dist/ tree — no compile step.
QA_PREBUILT="opt/pnpm/pnpm"

src_prepare() {
	eapply_user

	rm -r "${S}/dist/node_modules/get-pnpm" || die "prepare failed"
	rm "${S}/dist/node_modules/.bin/get-pnpm" || die "prepare failed"
}

src_install() {
	# The executable resolves its sibling dist/ directory relative to its own
	# path, so binary and dist/ have to stay together in one directory.
	exeinto /opt/pnpm
	doexe pnpm
	dodir /opt/pnpm
	cp -a dist "${ED}/opt/pnpm/" || die "install failed"

	# The executable resolves its own path; an alias cannot be a symlink.
	make_wrapper pnpm /opt/pnpm/pnpm
	make_wrapper pn /opt/pnpm/pnpm
	make_wrapper pnpx "/opt/pnpm/pnpm dlx"
	make_wrapper pnx "/opt/pnpm/pnpm dlx"
}
