#!/bin/bash
# Recompila quiosque/classes.dex a partir de quiosque/src (so precisa se mudar o Java).
# Precisa: JDK (javac) e o d8 do Android SDK build-tools.
#   bash quiosque/compilar.sh [PASTA_BUILD_TOOLS]
# Os "stubs" sao so moldes vazios das classes do Android e do Godot para o javac compilar:
# eles NAO entram no APK (no aparelho valem as classes de verdade do Android e do Godot).
set -e
Q=$(cd "$(dirname "$0")" && pwd)
BT=${1:-${ANDROID_BUILD_TOOLS:-$(ls -d ${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/nao}}/build-tools/*/ 2>/dev/null | sort -V | tail -1)}}
[ -x "$BT/d8" ] || { echo "informe a pasta build-tools do Android SDK (com o d8)"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/stubs" "$T/cls" "$T/dex"
javac -nowarn -source 8 -target 8 -d "$T/stubs" $(find "$Q/stubs" -name '*.java') 2>&1 | grep -v "bootstrap\|^1 warning\|^warning" || true
javac -nowarn -source 8 -target 8 -cp "$T/stubs" -d "$T/cls" $(find "$Q/src" -name '*.java') 2>&1 | grep -v "bootstrap\|^1 warning\|^warning" || true
"$BT/d8" --release --min-api 19 --output "$T/dex" $(find "$T/cls" -name '*.class')
cp "$T/dex/classes.dex" "$Q/classes.dex"
echo "ok $Q/classes.dex"
