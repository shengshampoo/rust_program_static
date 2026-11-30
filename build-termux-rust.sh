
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


export CC_aarch64_linux_android="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang"
export CXX_aarch64_linux_android="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android24-clang++"
export AR_aarch64_linux_android="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ar"
export AS_aarch64_linux_android=$CC_aarch64_linux_android
export LD_aarch64_linux_android="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/ld"
export RANLIB_aarch64_linux_android="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ranlib"
export STRIP_aarch64_linux_android="/android-ndk-r30/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip"
export ANDROID_NDK_HOME="/android-ndk-r30"
export ANDROID_NDK="/android-ndk-r30"
export ANDROID_NDK_ROOT="/android-ndk-r30"

# dufs
cd $WORKSPACE
git clone https://github.com/sigoden/dufs
cd dufs
CARGO_TARGET_AARCH64_LINUX_ANDROID_RUSTFLAGS="-C linker=$CC_aarch64_linux_android -C strip=symbols -C opt-level=s" cargo build --target aarch64-linux-android --release
cd ./target/aarch64-linux-android/release/
tar vcJf ./dufs.tar.xz dufs
mv ./dufs.tar.xz /work/artifact/
