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

# Blood 0.0.21's external-package FFI flags reject the UI backend's inline
# assembly. Build against the same pinned UI as workspace source instead.
git -c advice.detachedHead=false clone --quiet --depth 1 --branch v0.0.21 "$source_repo" "$temp/source"
commit=$(git -C "$temp/source" rev-parse HEAD)
if [ "$commit" != 37743b769c9addf5c6ed0357caede6d6e8979992 ]; then
    echo "Unexpected Blood source revision: $commit" >&2
    exit 1
fi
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
BLOOD_TOOLCHAIN=0.0.21 blood build desktop.main -o "$output"
