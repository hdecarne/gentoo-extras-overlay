# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PN="${PN%-bin}"

# python3_15 stays out on purpose: the bundled extensions are cpython-314 ABI
# (see QA_PREBUILT), so a 3.15 interpreter could not load them.
PYTHON_COMPAT=( python3_14 )

inherit python-single-r1 shell-completion wrapper

DESCRIPTION="Azure Command-Line Interface (prebuilt, self-contained tarball)"
HOMEPAGE="https://github.com/Azure/azure-cli"
SRC_URI="https://github.com/Azure/azure-cli/releases/download/azure-cli-${PV}/azure-cli-${PV}-linux-x86_64.tar.gz"

# The tarball unpacks flat: libexec/, completions/, README.md, LICENSE, ...
S="${WORKDIR}"

# MIT is the CLI's own license; the bundled Python packages add the rest
# (see NOTICE.txt / ThirdPartyNotices.txt and site-packages/*.dist-info/).
LICENSE="MIT BSD BSD-2 ISC Apache-2.0 MPL-2.0 PSF-2 LGPL-2.1"
SLOT="0"
KEYWORDS="~amd64"

# Prebuilt and already stripped upstream; strip(1) over 383 MB of bundled
# Python would change nothing but the checksums of the extensions.
RESTRICT="strip"

# The bundle carries CPython 3.14 extensions (cpython-314-*.so, *.abi3.so
# built against 3.14). AZ_PYTHON below must name that interpreter — no other
# slot can load them.
RDEPEND="${PYTHON_DEPS}"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

# The only ELF files in the tree: ten extensions, at most three directories
# deep under site-packages. Globs instead of a 10-path list so a version bump
# that pulls in another compiled dependency does not need a new allow-list.
QA_PREBUILT="
	opt/${MY_PN}/libexec/lib/python3.14/site-packages/*.so
	opt/${MY_PN}/libexec/lib/python3.14/site-packages/*/*.so
	opt/${MY_PN}/libexec/lib/python3.14/site-packages/*/*/*.so
	opt/${MY_PN}/libexec/lib/python3.14/site-packages/*/*/*/*.so
"

src_install() {
	# Upstream's launcher (libexec/bin/az) resolves its root as
	# $SCRIPT_DIR/../.. and then expects libexec/lib/python3.14/site-packages
	# below it. So the directory we install into must be that root, not the
	# launcher's own directory. (The tarball's bin/az is only a symlink to
	# libexec/bin/az — no need to install it a second time.)
	# cp -a, not insinto/doins -r: doins installs 0644 and would drop the
	# launcher's exec bit.
	insinto "/opt/${MY_PN}"
	cp -a libexec "${ED}/opt/${MY_PN}/" || die "install failed"

	# The launcher refuses to guess an interpreter: without AZ_PYTHON it dies.
	# make_wrapper cannot export a variable, hence `env` in the target.
	make_wrapper az "env AZ_PYTHON=${PYTHON} /opt/${MY_PN}/libexec/bin/az"

	# completions/ ships az (bash), az.fish and _az (zsh).
	dobashcomp completions/bash/az
	dofishcomp completions/fish/az.fish
	dozshcomp completions/zsh/_az

	dodoc README.md NOTICE.txt ThirdPartyNotices.txt LICENSE
}
