# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual package for the pnpm package manager"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="|| (
	>=sys-apps/pnpm-12
	>=sys-apps/pnpm-bin-12
)"
