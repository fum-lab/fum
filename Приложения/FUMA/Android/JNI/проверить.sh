#!/bin/bash
set -euo pipefail

[[ $# == 3 && -n ${JAVA_HOME:-} ]]
runner=$1
kotlinc=$2
output=$3
here=$(cd -- "$(dirname -- "$0")" && pwd -P)
mkdir -- "$output"
output=$(cd -- "$output" && pwd -P)

"$JAVA_HOME/bin/javac" --release 17 -h "$output" -d "$output" "$here/NativeBridge.java"
"$JAVA_HOME/bin/javap" -s -classpath "$output" org.fum.fuma.NativeBridge > "$output/java.txt"
cat > "$output/Проба.kt" <<'KT_EOF'
package org.fum.fuma

fun выполнить(вход: ByteArray): ByteArray = NativeBridge.execute(вход)
KT_EOF
"$kotlinc" -jvm-target 17 -classpath "$output" "$output/Проба.kt" -d "$output"
"$JAVA_HOME/bin/javap" -c -classpath "$output" org.fum.fuma.ПробаKt > "$output/kotlin.txt"

method=$(sed -nE 's/^  public static native byte\[\] ([[:alnum:]_]+)\(byte\[\]\);$/\1/p' "$output/java.txt")
descriptor=$(sed -nE 's/^ +descriptor: (.*)$/\1/p' "$output/java.txt")
test -n "$method"
test -n "$descriptor"
grep -Fq "Method org/fum/fuma/NativeBridge.$method:$descriptor" "$output/kotlin.txt"

jq -cn --arg method "$method" --arg descriptor "$descriptor" '
  {"класс":"org/fum/fuma/NativeBridge","метод":$method,
   "вид":"public static native","дескриптор":$descriptor} as $valid
  | [$valid, ($valid | ."дескриптор"="(Ljava/lang/String;)[B"),
     ($valid | ."дескриптор"="([B)I"), ($valid | ."дескриптор"="[B)[B"),
     ($valid | ."дескриптор"=3), ($valid | del(."дескриптор")),
     ($valid | ."вид"="public native"), ($valid | ."метод"="executeRaw"),
     ($valid | ."класс"="org/fum/NativeBridge")] | map(tojson)
' > "$output/вход.json"
"$runner" FUMA "$here/граница-JNI.json" "$output/вход.json" 1 > "$output/выход.json"
jq -e '
  [."результаты"[] | ."наблюдение"."результат"."значение" | fromjson]
  | .[0] == {"символ":"Java_org_fum_fuma_NativeBridge_execute","вход":"jbyteArray",
             "выход":"jbyteArray","получатель":"jclass"}
    and (.[1:] | map(."отказ")) == ["дескриптор","дескриптор","дескриптор","дескриптор","дескриптор",
                                       "вид","метод","класс"]
' "$output/выход.json" > /dev/null
grep -Fxq 'JNIEXPORT jbyteArray JNICALL Java_org_fum_fuma_NativeBridge_execute' \
  "$output/org_fum_fuma_NativeBridge.h"
grep -Fxq '  (JNIEnv *, jclass, jbyteArray);' "$output/org_fum_fuma_NativeBridge.h"
printf '%s\n' 'Java и Kotlin используют один JNI-дескриптор. FUMA приняла профиль и подтвердила 8 отказов.'
