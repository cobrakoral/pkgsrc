#!/bin/sh
# $NetBSD$
#
# Refresh the package pin from a CDE checkout with its upstream release tags.
# Example: sh files/pin-snapshot.sh /path/to/cde master
# Request the SourceForge snapshot and run "make distinfo" in the package.

set -eu

if [ "$#" -ne 2 ]; then
	echo "usage: $0 <local-cde-checkout> <branch, commit or tag>" >&2
	exit 1
fi

checkout=$1
revision=$(git -C "$checkout" rev-parse --verify --end-of-options "$2^{commit}")
if [ "$(git -C "$checkout" rev-parse --is-shallow-repository)" = true ]; then
	echo "A checkout with full history is needed to count commits since the CDE release." >&2
	exit 1
fi

# CDE's release tags start with a digit. The tree also has bundled ksh tags.
release=$(git -C "$checkout" describe --tags --abbrev=0 --match '[0-9]*' "$revision")
case "$release" in
*[!0-9A-Za-z.]*)
	echo "Cannot use CDE release tag '$release' as a pkgsrc version." >&2
	exit 1 ;;
esac
distance=$(git -C "$checkout" rev-list --count "$release..$revision")
version=$release
if [ "$distance" -gt 0 ]; then
	version=$release.$distance
fi

pkgdir=$(dirname "$0")/..
tmp=$(mktemp "$pkgdir/snapshot.mk.XXXXXX")
trap 'rm -f "$tmp"' 0
trap 'exit 1' HUP INT TERM
{
	printf '%s\n\n' '# $NetBSD$'
	printf 'CDE_REVISION=\t%s\n' "$revision"
	printf 'CDE_VERSION=\t%s\n' "$version"
} > "$tmp"
chmod 644 "$tmp"
mv -f "$tmp" "$pkgdir/snapshot.mk"
printf 'Pinned cde-devel-%s to %s\n' "$version" "$revision"
printf 'Request Download Snapshot at https://sourceforge.net/p/cdesktopenv/code/ci/%s/tree/\n' "$revision"
printf 'Once the ZIP is available, run make distinfo in %s\n' "$pkgdir"
