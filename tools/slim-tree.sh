#!/bin/bash
# SPDX-FileCopyrightText: 2026 ElDavoo
# SPDX-License-Identifier: Apache-2.0
#
# Optional: leave out of the build what a recovery does not use. Soong then
# needs about 10 GB of RAM instead of more than 14. Run it from the top of the
# tree; it only creates empty .find-ignore files. Undo with:
#   find . -name .find-ignore -not -path './out/*' -delete
[ -f build/envsetup.sh ] || { echo "run it from the top of the tree"; exit 1; }
while read -r d; do
	[ -d "$d" ] && touch "$d/.find-ignore"
done < "$(dirname "$0")/slim-tree.txt"
