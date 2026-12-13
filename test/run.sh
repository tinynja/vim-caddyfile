#!/bin/sh
# Run the test suite: test/run.sh [--update]
# --update rewrites the expected syntax dumps in test/expected/.
set -eu
cd "$(dirname "$0")/.."
VIM=${VIM:-vim}
PATH="$PWD/test/bin:$PATH"
export PATH
status=0

for fixture in test/fixtures/*.Caddyfile; do
	name=$(basename "$fixture" .Caddyfile)
	expected=test/expected/$name.syntax
	actual=$("$VIM" -Nu NONE -i NONE -Es -S test/dump.vim "$fixture")
	if [ "${1:-}" = --update ]; then
		printf '%s\n' "$actual" >"$expected"
		echo "updated $expected"
	elif printf '%s\n' "$actual" | diff -u "$expected" -; then
		echo "ok     syntax $name"
	else
		echo "FAIL   syntax $name"
		status=1
	fi
done

"$VIM" -Nu NONE -i NONE -Es -S test/test.vim || status=1
exit $status
