# Copyright (c) 2026-2027 Holger de Carne
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit wrapper

DESCRIPTION="Fast, disk space efficient package manager (standalone binary)"
HOMEPAGE="https://pnpm.io"
SRC_URI="https://github.com/pnpm/pnpm/releases/download/v${PV}/pnpm-linux-x64.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}"

LICENSE="MIT Apache-2.0 ISC BSD-2 BSD"
SLOT="0"
KEYWORDS="~amd64"

# Prebuilt binary, already stripped upstream; nothing left to strip.
RESTRICT="strip"

# CROSS-OVERLAY atom: sys-apps/pnpm is not in this repo (the cargo source build
# was dropped here), but it is a real package elsewhere (e.g. the gentoo-zh-drafts
# tree). Both install /usr/bin/{pnpm,pn,pnpx,pnx}, so without this blocker a user
# with both overlays pulls a file-collision abort at merge time. pkgcheck reports
# this as NonexistentBlocker because it only sees one repo.
#
# Lifecycle scripts and node-gyp run on Node.js: the shell entry point in
# dist/node-gyp-bin calls `node` directly, so a Node.js-less pnpm could install
# a tree but not build its native modules. The slot operator is deliberate: pnpm
# runs any node past the floor, and a slot bump must not trigger a rebuild.
RDEPEND="
	!sys-apps/pnpm
	>=net-libs/nodejs-18:*
"

# The payload is a prebuilt binary plus its JS dist/ tree — no compile step.
QA_PREBUILT="opt/pnpm/pnpm"

src_prepare() {
	eapply_user

	# Reachable download path for a binary this package already ships: left in
	# place, an installed pnpm could fetch one from get.pnpm.io at runtime.
	# rm -rf, not rm: a future version may not carry both paths.
	rm -rf "${S}"/dist/node_modules/get-pnpm \
		"${S}"/dist/node_modules/.bin/get-pnpm
}

src_install() {
	# The executable resolves its sibling dist/ directory relative to its own
	# path, so binary and dist/ have to stay together in one directory.
	exeinto /opt/pnpm
	doexe pnpm
	# cp -a, not insinto/doins -r: doins installs 0644 and drops the 22 exec
	# bits in dist/ (node-gyp-bin, node_modules/.bin), which breaks native builds.
	cp -a dist "${ED}/opt/pnpm/" || die "install failed"

	# The executable resolves its own path; an alias cannot be a symlink.
	make_wrapper pnpm /opt/pnpm/pnpm
	make_wrapper pn /opt/pnpm/pnpm
	make_wrapper pnpx "/opt/pnpm/pnpm dlx"
	make_wrapper pnx "/opt/pnpm/pnpm dlx"
}
