# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit flag-o-matic toolchain-funcs

DESCRIPTION="zstd fast compression library"
HOMEPAGE="https://facebook.github.io/zstd/"
SRC_URI="https://github.com/meta/zstd/releases/download/v1.6.0/zstd-1.6.0.tar.gz -> zstd-1.6.0.tar.gz"
LICENSE="|| ( BSD GPL-2 )"
SLOT="0/1"
KEYWORDS="*"
IUSE="lz4 static-libs +threads"
RDEPEND="app-arch/xz-utils
	lz4? ( app-arch/lz4 )
	
"
DEPEND="${RDEPEND}
"
src_compile() {
	export CC="$(tc-getCC)"
	export CXX="$(tc-getCXX)"
	export AR="$(tc-getAR)"
	export PREFIX="/usr"
	export LIBDIR="/usr/$(get_libdir)"

	local libzstd_targets=( libzstd{,.a}$(usex threads '-mt' '') )

	emake -C lib "${libzstd_targets[@]}" libzstd.pc

	emake HAVE_LZ4="$(usex lz4 1 0)" zstd

	emake -C contrib/pzstd
}

src_install() {
	# src_install runs in its own shell, so re-export the install paths.
	export PREFIX="/usr"
	export LIBDIR="/usr/$(get_libdir)"

	emake -C lib DESTDIR="${D}" install

	emake -C programs DESTDIR="${D}" install

	emake -C contrib/pzstd DESTDIR="${D}" install

	einstalldocs

	# src_install_all is not a valid phase in this portage
	# (EAPI 7), so the tree's static-libs cleanup hook never ran.
	# Keep the intended behaviour where it actually executes.
	if ! use static-libs ; then
		find "${ED}" -name "*.a" -delete || die
	fi
}


# vim: filetype=ebuild
