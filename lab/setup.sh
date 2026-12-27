#!/bin/bash
# One-time setup on a fresh Linux box. Everything lands in lab/work, which git ignores.
set -e; cd "$(dirname "$0")/.."; mkdir -p lab/work/vendor lab/work/classes lab/work/jdk; W=lab/work
get() { [ -s "$2" ] || curl -fsSL --retry 3 -o "$2" "$1"; echo "$3  $2" | sha256sum -c -; }
b=https://github.com/Anuken/Mindustry/releases/download/v160.9
get $b/server-release.jar $W/vendor/server-release.jar 426719062d280a3c5cef02a203ea37d708b829873ea8055877932e10a651839d
get $b/assets.jar $W/vendor/assets.jar b1776e6d20ba37cf096e84504553a94a953fbc5169f1603f7ece439c08abb99c
unzip -qo $W/vendor/assets.jar 'assets/bundles/*' -d $W/vendor
get https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.5.1%2B2/OpenJDK25U-jdk_x64_linux_hotspot_25.0.5.1_2.tar.gz $W/jdk.tgz 760f91b22c3efc9bd1b64ff950598231be82928cc807e30691a0e7a2995a62c0
[ -x $W/jdk/bin/java ] || tar -xzf $W/jdk.tgz -C $W/jdk --strip-components=1
$W/jdk/bin/javac -nowarn -cp $W/vendor/server-release.jar -d $W/classes dumper/Sim.java
rustup target add wasm32-unknown-unknown
npm ci --silent || npm install --silent
mkdir -p build; [ -e build/site ] || ln -s ../lab/site build/site
lab/build.sh; echo ready
