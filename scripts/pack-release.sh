#!/usr/bin/env bash
#
# Builds the documentation once and packs it for a release:
#
#   dist/bublik-docs.tar.gz         the site, in one `bublik-docs/` directory
#   dist/bublik-docs.tar.gz.sha256  its checksum, for `sha256sum -c`
#
# The site is not built for one deployment. Docusaurus writes the path a site
# is served at into its pages, so the build is made for a placeholder,
# `/__bublik_url_prefix__/docs/`, and whoever serves the site puts the URL
# prefix of the deployment (empty at the site root) in place of
# `/__bublik_url_prefix__`. Bublik does that as it serves the files. To host
# the site as plain files, replace it once after unpacking:
#
#   grep -rlZ __bublik_url_prefix__ bublik-docs \
#     | xargs -0 sed -i 's|/__bublik_url_prefix__|/my/prefix|g'
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="${1:?usage: pack-release.sh <version>}"
URL_PREFIX_PLACEHOLDER="/__bublik_url_prefix__"
OUT_DIR="dist"
NAME="bublik-docs"

rm -rf build "$OUT_DIR"
mkdir -p "$OUT_DIR/$NAME"

BASE_URL="$URL_PREFIX_PLACEHOLDER/docs/" URL="${URL:-http://localhost}" pnpm run build

# Raw copies of the blog images, made by docusaurus-markdown-source-plugin for
# the .md twin of each post. The pages use assets/, and the copies are close
# to half of the build.
rm -rf build/blog/img

cp -R build/. "$OUT_DIR/$NAME/"
echo "v${VERSION#v}" > "$OUT_DIR/$NAME/VERSION"

tar -C "$OUT_DIR" -czf "$OUT_DIR/$NAME.tar.gz" "$NAME"
rm -rf "${OUT_DIR:?}/$NAME"

(
	cd "$OUT_DIR"
	if command -v sha256sum >/dev/null; then
		sha256sum "$NAME.tar.gz" > "$NAME.tar.gz.sha256"
	else
		shasum -a 256 "$NAME.tar.gz" > "$NAME.tar.gz.sha256"
	fi
	ls -lh
)
