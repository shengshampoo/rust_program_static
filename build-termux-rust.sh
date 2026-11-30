
#! /bin/bash

set -e

WORKSPACE=/tmp/workspace
mkdir -p $WORKSPACE
mkdir -p /work/artifact

# rustup installation
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- --profile minimal --default-toolchain stable -y
source $HOME/.cargo/env && rustup target add aarch64-linux-android

# https://github.com/HomuHomu833/android-ndk-custom
curl -sL "https://github.com/HomuHomu833/android-ndk-custom/releases/download/r30/android-ndk-r30-$(uname -m)-linux-musl.tar.xz" | tar x --xz

mv /usr/bin/cc /usr/bin/cc.old
ln -sf /android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/clang /usr/bin/cc
export CC="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang"
export CXX="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang++"
export AR="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ar"
export AS=$CC
export LD="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/ld"
export RANLIB="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ranlib"
export STRIP="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip"
export PATH=/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/:$PATH
export ANDROID_NDK_HOME="/android-ndk-r30"
export ANDROID_NDK="/android-ndk-r30"
export ANDROID_NDK_ROOT="/android-ndk-r30"

# dufs
cd $WORKSPACE
git clone https://github.com/sigoden/dufs
cd dufs
RUSTFLAGS="-C target-feature=+crt-static -C linker=$CC_aarch64_linux_android -C strip=symbols -C opt-level=s" cargo build --target aarch64-linux-android --release
cd ./target/aarch64-linux-android/release/
tar vcJf ./dufs.tar.xz dufs
mv ./dufs.tar.xz /work/artifact/
