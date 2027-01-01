#!/bin/sh
set -eu
exec cmake -DTARGET=aarch64-macos -P "$(dirname "$0")/cmake/build.cmake"
