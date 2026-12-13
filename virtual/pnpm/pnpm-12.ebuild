# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual package for the pnpm package manager"
SLOT="0"
KEYWORDS="~amd64"

# CROSS-OVERLAY atom: only sys-apps/pnpm-bin lives in this repo, but
# sys-apps/pnpm (the cargo source build) exists in other overlays and is a
# legitimate provider. Keeping a real || (...) instead of the single atom means
# consumers depend on "a pnpm", not on this overlay's implementation: a user who
# already has the source build satisfies this virtual and never pulls pnpm-bin.
# pkgcheck reports the foreign atom as NonexistentDeps because it only sees one
# repo.
RDEPEND="|| (
	>=sys-apps/pnpm-12
	>=sys-apps/pnpm-bin-12
)"
