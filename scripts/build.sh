#!/bin/sh
set -eu
blood build skillmatch.main -o skillmatch
./skillmatch --help >/dev/null
./skillmatch --help | grep -F "skillmatch"
