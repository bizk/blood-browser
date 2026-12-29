#!/bin/sh
set -eu

here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
output=${1:-"$here/blood-desktop"}
case "$output" in /*) ;; *) output="$(pwd)/$output" ;; esac
if [ -z "${BLOOD_CC:-}" ]; then
    for compiler in clang-21 clang-20 clang-19 clang; do
        if command -v "$compiler" >/dev/null 2>&1; then
            BLOOD_CC=$(command -v "$compiler")
            break
        fi
    done
fi
if [ -z "${BLOOD_CC:-}" ] || ! command -v "$BLOOD_CC" >/dev/null 2>&1; then
    echo "Blood desktop requires Clang. Install Clang 19 or newer, or set BLOOD_CC to the compiler's executable path." >&2
    exit 1
fi
BLOOD_CC=$(command -v "$BLOOD_CC")
case "$BLOOD_CC" in /*) ;; *) BLOOD_CC="$(pwd)/$BLOOD_CC" ;; esac
export BLOOD_CC

source_repo=${BLOOD_SOURCE_REPO:-https://github.com/anomalyco/blood.git}
temp=$(mktemp -d "${TMPDIR:-/tmp}/blood-desktop-build.XXXXXXXX")
trap 'rm -rf "$temp"' EXIT HUP INT TERM

# Build the pinned UI as workspace source with the Wayland window controls.
git -c advice.detachedHead=false clone --quiet --depth 1 --branch v0.0.25 "$source_repo" "$temp/source"
commit=$(git -C "$temp/source" rev-parse HEAD)
if [ "$commit" != 427981f4d5a53da52eaa1f70b75170bd23c2de46 ]; then
    echo "Unexpected Blood source revision: $commit" >&2
    exit 1
fi
git -C "$temp/source" apply "$here/window-controls.patch" "$here/viewport.patch"
mkdir "$temp/source/pkg/desktop"
cp "$here/main.blood" "$here/profile.blood" "$here/view.blood" "$here/input.blood" "$here/transport.blood" "$here/transport_tests.blood" "$temp/source/pkg/desktop/"
cat > "$temp/source/pkg/desktop/package.blood" <<'EOF'
Package {
    name: "desktop"
    entry: "desktop.main"
    deps: [Dep { name: "ui", allow_ffi: true }, Dep { name: "image" }]
}
EOF
cd "$temp/source"
BLOOD_TOOLCHAIN=0.0.25 blood build desktop.main -o "$output"
