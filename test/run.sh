#!/bin/sh
# Run the test suite: test/run.sh [--update]
# --update rewrites the expected syntax dumps in test/expected/.
set -eu
cd "$(dirname "$0")/.."
VIM=${VIM:-vim}
status=0

# The fixtures must be valid Caddyfiles, formatted the way caddy fmt does.
if [ "${1:-}" = --update ]; then
	:
elif command -v caddy >/dev/null; then
	for fixture in test/fixtures/*.Caddyfile; do
		name=$(basename "$fixture" .Caddyfile)
		if ! env -i PATH="$PATH" caddy adapt --adapter caddyfile --config "$fixture" >/dev/null 2>&1; then
			echo "FAIL   caddy accepts $name"
			status=1
		elif ! caddy fmt - <"$fixture" | cmp -s "$fixture" -; then
			echo "FAIL   caddy fmt leaves $name unchanged"
			status=1
		else
			echo "ok     caddy accepts $name"
		fi
	done
else
	echo "skip   caddy not found: fixtures not checked with caddy"
fi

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
