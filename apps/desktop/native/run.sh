#!/bin/sh
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ -x "$here/.blood/bin/blood-browser" ]; then
    PATH="$here/.blood/bin:$PATH"
    export PATH
fi
if [ -d "$here/.blood/lib" ]; then
    LD_LIBRARY_PATH="$here/.blood/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export LD_LIBRARY_PATH
fi
exec "$here/blood-desktop" "$@"
