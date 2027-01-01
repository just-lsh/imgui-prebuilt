#!/bin/sh
set -eu
exec cmake -DTARGET=x86_64-macos -P "$(dirname "$0")/cmake/build.cmake"
