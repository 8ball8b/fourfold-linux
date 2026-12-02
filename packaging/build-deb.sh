#!/bin/sh
set -eu

root_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
godot_bin=${GODOT:-godot}
build_dir=$(mktemp -d)
package_dir=$(mktemp -d)
trap 'rm -rf "$build_dir" "$package_dir"' EXIT

command -v "$godot_bin" >/dev/null 2>&1 || {
	echo "Godot 4.4.1 is required (or set GODOT to its executable)." >&2
	exit 1
}
command -v unzip >/dev/null 2>&1 || {
	echo "unzip is required to unpack the bundled Linux runtime." >&2
	exit 1
}
command -v dpkg-deb >/dev/null 2>&1 || {
	echo "dpkg-deb is required to build the Ubuntu package." >&2
	exit 1
}

"$godot_bin" --headless --path "$root_dir" --editor --quit
"$godot_bin" --headless --path "$root_dir" --export-pack "Linux/X11" "$build_dir/Fourfold.pck"

install -d "$package_dir/opt/fourfold" "$package_dir/usr/bin" \
	"$package_dir/usr/share/applications" \
	"$package_dir/usr/share/icons/hicolor/scalable/apps" \
	"$package_dir/usr/share/doc/fourfold" "$package_dir/DEBIAN"
unzip -p "$root_dir/dist/Fourfold-Debian-Linux.zip" Fourfold-Linux.x86_64 \
	> "$package_dir/opt/fourfold/Fourfold-Linux.x86_64"
install -m 0644 "$build_dir/Fourfold.pck" "$package_dir/opt/fourfold/Fourfold.pck"
chmod 0755 "$package_dir/opt/fourfold/Fourfold-Linux.x86_64"
install -m 0755 "$root_dir/packaging/debian/fourfold-launcher" "$package_dir/usr/bin/fourfold"
install -m 0644 "$root_dir/packaging/debian/fourfold.desktop" \
	"$package_dir/usr/share/applications/fourfold.desktop"
install -m 0644 "$root_dir/assets/icon.svg" \
	"$package_dir/usr/share/icons/hicolor/scalable/apps/fourfold.svg"
install -m 0644 "$root_dir/packaging/debian/README.Debian" \
	"$package_dir/usr/share/doc/fourfold/README.Debian"
unzip -p "$root_dir/dist/Fourfold-Debian-Linux.zip" Godot-LICENSE.txt \
	> "$package_dir/usr/share/doc/fourfold/Godot-LICENSE.txt"
unzip -p "$root_dir/dist/Fourfold-Debian-Linux.zip" Godot-COPYRIGHT.txt \
	> "$package_dir/usr/share/doc/fourfold/Godot-COPYRIGHT.txt"

cp "$root_dir/packaging/debian/control" "$package_dir/DEBIAN/control"
dpkg-deb --root-owner-group --build "$package_dir" \
	"$root_dir/dist/fourfold_1.1.2_amd64.deb"
echo "Created dist/fourfold_1.1.2_amd64.deb"
