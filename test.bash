#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 YUCHEN LIU <liuyuchen843@gmail.com>
# SPDX-License-Identifier: MIT
set -e

result=$(echo "3 9.8 0" | ./ball-landing)

if [[ "$result" != "6.0" ]]; then
    echo "FAIL: expected 6.0, got '$result'" >&2
    exit 1
fi

echo "PASS: launch from ground level"
temp_dir=$(mktemp -d)
trap 'rm -rf "$temp_dir"' EXIT

status=0
./ball-landing <<< "3 10 -1" > "$temp_dir/out" 2> "$temp_dir/err" || status=$?

if [[ $status -ne 1 ]]; then
    echo "FAIL: expected exit status 1, got $status" >&2
    exit 1
fi

if [[ -s "$temp_dir/out" ]]; then
    echo "FAIL: negative height produced output on stdout" >&2
    exit 1
fi

if [[ $(cat "$temp_dir/err") != "Height must be 0 or greater." ]]; then
    echo "FAIL: unexpected error message" >&2
    cat "$temp_dir/err" >&2
    exit 1
fi

echo "PASS: negative height rejected"

result=$(echo "3 0 4.9" | ./ball-landing)

if [[ "$result" != "3.0" ]]; then
    echo "FAIL: expected 3.0, got '$result'" >&2
    exit 1
fi

echo "PASS: horizontal launch from positive height"

status=0
./ball-landing <<< "3 0 4.9m" > "$temp_dir/out" 2> "$temp_dir/err" || status=$?

if [[ $status -ne 1 ]]; then
    echo "FAIL: expected exit status 1, got $status" >&2
    exit 1
fi

if [[ -s "$temp_dir/out" ]]; then
    echo "FAIL: invalid height produced output on stdout" >&2
    exit 1
fi

if [[ $(cat "$temp_dir/err") != "Expected three numbers: vx vy height." ]]; then
    echo "FAIL: unexpected error message" >&2
    cat "$temp_dir/err" >&2
    exit 1
fi

echo "PASS: height with unit rejected"
