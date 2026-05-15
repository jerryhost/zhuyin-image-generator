#!/bin/sh
set -eu

ROOT_DIR=$(cd "$(dirname "$0")/.." && pwd)
APP="$ROOT_DIR/source_to_zhuyin_image"
TMP_DIR=$(mktemp -d)

cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

expect_failure() {
    description=$1
    shift

    set +e
    output=$("$@" 2>&1)
    status=$?
    set -e

    if [ "$status" -eq 0 ]; then
        echo "$output" >&2
        fail "$description should fail"
    fi

    printf '%s\n' "$output"
}

cd "$ROOT_DIR"
make >/dev/null

usage_output=$(expect_failure "missing input argument" "$APP")
echo "$usage_output" | grep -F "Usage:" >/dev/null || fail "missing input argument should print usage"

extra_arg_output=$(expect_failure "extra output argument" "$APP" source.txt output.jpg)
echo "$extra_arg_output" | grep -F "Usage:" >/dev/null || fail "extra output argument should print usage"

missing_file_output=$(expect_failure "missing input file" "$APP" "$TMP_DIR/missing.txt")
echo "$missing_file_output" | grep -F "Input file does not exist" >/dev/null || fail "missing file should print a helpful error"

directory_output=$(expect_failure "directory input" "$APP" "$TMP_DIR")
echo "$directory_output" | grep -F "Input path must be a file" >/dev/null || fail "directory input should print a helpful error"

printf '每天閱讀 10 分鐘。\n完成後可以集一點。\n' > "$TMP_DIR/input.txt"
cd "$TMP_DIR"
success_output=$("$APP" "$TMP_DIR/input.txt")
echo "$success_output" | grep -E "^Generated output-[0-9]{8}-[a-z0-9]+\\.jpg$" >/dev/null || fail "success output should include generated filename"

generated_file=$(printf '%s\n' "$success_output" | sed 's/^Generated //')
[ -f "$generated_file" ] || fail "generated image file should exist"
[ -s "$generated_file" ] || fail "generated image file should not be empty"

echo "All tests passed."
