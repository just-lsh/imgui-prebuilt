#!/bin/sh
set -eu
exec cmake -DTARGET=aarch64-linux-gnu -P "$(dirname "$0")/cmake/build.cmake"
