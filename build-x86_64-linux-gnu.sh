#!/bin/sh
set -eu
exec cmake -DTARGET=x86_64-linux-gnu -P "$(dirname "$0")/cmake/build.cmake"
