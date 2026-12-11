#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu
if [ "$#" -ne 3 ]; then
    printf 'Usage: sh build.sh <ZMK checkout> <Zephyr SDK> <ASCII build directory>\n' >&2
    exit 2
fi
source_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
zmk_checkout=$(CDPATH='' cd -- "$1" && pwd)
sdk_dir=$(CDPATH='' cd -- "$2" && pwd)
mkdir -p "$3"
build_dir=$(CDPATH='' cd -- "$3" && pwd)
case "$build_dir" in *' '*) printf 'Build directory must have no spaces.\n' >&2; exit 2;; esac
test "$(git -C "$zmk_checkout" rev-parse HEAD)" = edf5c0814fd3ea202e43aad2d68fd32e882a518c
rm -rf "$build_dir/module"
mkdir -p "$build_dir/module"
cp -R "$source_dir/boards" "$source_dir/zephyr" "$build_dir/module/"
export ZEPHYR_SDK_INSTALL_DIR="$sdk_dir"
export ZEPHYR_TOOLCHAIN_VARIANT=zephyr
cd "$zmk_checkout"
west build -p auto -s app -d "$build_dir/firmware" -b seeeduino_xiao_ble \
    -S studio-rpc-usb-uart -- \
    "-DZMK_EXTRA_MODULES=$build_dir/module" -DSHIELD=macpad_mini4
cp "$build_dir/firmware/zephyr/zmk.uf2" "$build_dir/MacPad-Mini4-ZMK-Studio.uf2"
printf 'Firmware: %s/MacPad-Mini4-ZMK-Studio.uf2\n' "$build_dir"
