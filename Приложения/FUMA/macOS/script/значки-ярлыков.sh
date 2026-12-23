#!/bin/bash
# Запуск без аргументов создаёт только образцы. Установка сохраняет исходные ярлыки.
set -euo pipefail
base="$HOME/Applications/FUMA"
dir=${FUMA_LAUNCHERS_DIR:-"$base/Launchers"}
src=${FUMA_VM_APP:-"$base/FUMA.app"}
sim=$(cd "$(dirname "$0")/../../iOS" && pwd -P)/запустить-симулятор.sh
apps=("$dir"/AppleVM/FUMA.macOS{,.test}.app "$dir"/FUMA.iOS{,.test}.app "$dir/FUMA.Linux.app" "$dir/FUMA.Android.app")
bundle_id() {
  local id="org.fum-lab.launch.${1/iOS/ios}"
  if [[ $1 == FUMA.macOS* ]]; then id+=.sheets; fi
  echo "$id"
}
refresh_tile() {
  # Старая закладка Dock следует за перемещённым редактором в резервную папку.
  osascript -l JavaScript -e 'ObjC.import("Foundation");function run(a) {
    const prefs=$.NSUserDefaults.alloc.initWithSuiteName("com.apple.dock");
    const key="persistent-apps", list=prefs.arrayForKey(key).mutableCopy;
    for(let i=0;i<list.count;i++){
      const tile=list.objectAtIndex(i), data=tile.objectForKey("tile-data");
      if(!data || !data.js) continue;
      const url=data.valueForKeyPath("file-data._CFURLString");
      if(![a[0],a[0].replace("/AppleVM/","/")].includes(ObjC.unwrap(url))) continue;
      const old=ObjC.unwrap(data.objectForKey("bundle-identifier"));
      if(old===a[1] && ObjC.unwrap(url)===a[0] && a[3]!=="install") return "same";
      if(old!==a[1] && old!==a[1].replace(/\.sheets$/,"")) throw Error("Чужая запись Dock");
      const replacement=$({"tile-type":"file-tile","tile-data":{"file-label":a[2],
        "bundle-identifier":a[1],"file-type":41,"file-data":{"_CFURLString":a[0],"_CFURLStringType":15}}});
      list.replaceObjectAtIndexWithObject(i,replacement);
      prefs.setObjectForKey(list,key);
      if(!prefs.synchronize) throw Error("Не удалось обновить Dock");
      return "changed";
    }
    return "absent";
  }' "$@"
}
desktop_macos() {
  [[ -z ${FUMA_LAUNCHERS_DIR:-} ]] || return 0
  local name app link old tmp
  for name in FUMA.macOS{,.test}.app; do
    app="$dir/AppleVM/$name"
    link="$HOME/Desktop/$name"
    old="$dir/$name"
    [[ -L $link && $(readlink "$link") == "$old" ]] || continue
    [[ -d $app && ! -L $app && -s $app/Contents/Resources/FUMOS.Image ]] || return 66
    codesign --verify --deep --strict "$app" || return 66
    [[ $(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist") == "$(bundle_id "${name%.app}")" ]] || return 66
    tmp=$(mktemp -d "$HOME/Desktop/.fum-link.XXXXXXXX")
    ln -s "$app" "$tmp/new"
    if [[ -L $link && $(readlink "$link") == "$old" ]]; then
      mv -fh "$tmp/new" "$link"
      [[ $(readlink "$link") == "$app" ]] || return 66
    else
      unlink "$tmp/new"
    fi
    rmdir "$tmp"
  done
}
dock_update() {
  [[ $dir == "$base/Launchers" && -z ${FUMA_LAUNCHERS_DIR:-} ]] || return 0
  local dock changed=0 app url name bid
  dock=$(defaults read com.apple.dock persistent-apps)
  for app in "${apps[@]}"; do
    codesign --verify --strict "$app"
    name=$(basename "$app" .app)
    bid=$(bundle_id "$name")
    [[ $(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist") == "$bid" ]]
    url=$(osascript -l JavaScript -e 'ObjC.import("Foundation");function run(a){return ObjC.unwrap($.NSURL.fileURLWithPathIsDirectory(a[0],true).absoluteString)}' "$app")
    if [[ $name == FUMA.macOS* ]]; then
      local result
      result=$(refresh_tile "$url" "$bid" "$name" "${1:-check}")
      if [[ $result == same ]]; then continue; fi
      if [[ $result == changed ]]; then changed=1; continue; fi
      [[ $result == absent ]]
    fi
    if [[ "$dock" == *"$url"* || "$dock" == *"\"$bid\""* ]]; then continue; fi
    defaults write com.apple.dock persistent-apps -array-add "<dict><key>tile-type</key><string>file-tile</string><key>tile-data</key><dict><key>file-label</key><string>$name</string><key>bundle-identifier</key><string>$bid</string><key>file-type</key><integer>41</integer><key>file-data</key><dict><key>_CFURLString</key><string>$url</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>"
    defaults read com.apple.dock persistent-apps | grep -F "$url" >/dev/null
    changed=1
  done
  if [[ $changed == 1 ]]; then killall -u "$(id -un)" Dock; fi
}
case ${1:-} in
  --desktop-macos) desktop_macos; exit 0 ;;
  --dock) dock_update; exit 0 ;;
  --android) apps=("$dir/FUMA.Android.app") ;;
  --macos)
    [[ $# == 1 || ( $# == 2 && $2 == /*/FUMOS.Image && -f $2 && -s $2 && ! -L $2 ) ]] || exit 64
    apps=("$dir"/AppleVM/FUMA.macOS{,.test}.app) ;;
  --установить) ;;
  '') ;;
  *) exit 64 ;;
esac
out=$(mktemp -d "${TMPDIR:-/tmp}/fum-icons.XXXXXXXX")
echo "$out"
for platform in macOS iOS Linux Android; do
  for variant in '' .test; do
    if [[ ( $platform == Linux || $platform == Android ) && -n $variant ]]; then continue; fi
    name="FUMA.$platform$variant"
    if [[ $platform == macOS ]]; then
      shift_y=0; light='#38C9FE'; dark='#1435B5'; device='
        <rect x="150" y="215" width="724" height="486" rx="63" fill="white"/>
        <rect x="190" y="255" width="644" height="406" rx="30" fill="#102044"/>
        <path d="M451 694 H573 L589 758 H658 V799 H366 V758 H435 Z" fill="white"/>'
    elif [[ $platform == Android ]]; then
      shift_y=211; light='#B6FF65'; dark='#087637'; device='
        <path d="M340 291 L277 175 M684 291 L747 175" stroke="#092D24" stroke-width="33" stroke-linecap="round"/>
        <path d="M172 472 A340 255 0 0 1 852 472 Z" fill="#092D24"/>
        <circle cx="364" cy="371" r="28" fill="white"/><circle cx="660" cy="371" r="28" fill="white"/>
        <rect x="172" y="492" width="680" height="371" rx="76" fill="#092D24"/>'
    elif [[ $platform == Linux ]]; then
      shift_y=0; light='#C296FF'; dark='#5421AC'; device='
        <rect x="125" y="185" width="774" height="654" rx="90" fill="white"/>
        <rect x="165" y="225" width="694" height="574" rx="60" fill="#14132D"/>
        <path d="M225 615 L295 675 L225 735 M330 735 H475" fill="none" stroke="#C296FF" stroke-width="42"/>'
    else
      shift_y=50; light='#49E7B3'; dark='#006767'; device='
        <rect x="285" y="118" width="454" height="788" rx="107" fill="white"/>
        <rect x="325" y="158" width="374" height="708" rx="73" fill="#102044"/>
        <rect x="440" y="188" width="144" height="36" rx="18" fill="white"/>
        <rect x="437" y="814" width="150" height="15" rx="7" fill="white"/>'
    fi
    badge=''
    if [[ -n $variant ]]; then
      light='#FFBD43'; dark='#DC3B15'
      badge='<circle cx="789" cy="767" r="180" fill="white"/>
        <circle cx="789" cy="767" r="153" fill="#391733"/>
        <path fill="#FFBD43" d="M692 676 H886 V733 H820 V861 H758 V733 H692 Z"/>'
    fi
    {
      echo '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024">'
      echo "$device"
      echo "<path transform=\"translate(0,$shift_y)\" fill=\"$light\" d=\"M395 321 H645 L620 391 H474 V440 H599 L575 507 H474 V602 H395 Z\"/>"
      echo "$badge</svg>"
    } > "$out/$name.svg"
    magick -size 1025x1024 "gradient:$light-$dark" \
      \( -size 1024x1024 xc:none -fill white -draw 'roundrectangle 54,54 970,970 213,213' \) \
      -alpha off -compose CopyOpacity -composite \
      \( -background none "$out/$name.svg" \) -compose Over -composite \
      -depth 8 "PNG32:$out/$name.png"
  done
done
magick montage "$out"/*.png -tile 4x1 -geometry 112x112+6+6 -background '#e7e8ee' "$out/preview.png"
[[ -n ${1:-} ]] || exit 0
[[ $dir == /* && ! -L "$dir" ]]
if [[ $1 != --android ]]; then
[[ -f "$src/Contents/Resources/FUMOS.Image" ]]
codesign --verify --strict "$src"
[[ $(plutil -extract CFBundleIdentifier raw "$src/Contents/Info.plist") == org.fum-lab.fuma.vz.video ]]
launcher=$(cd "$(dirname "$0")" && pwd -P)/запустить-linux.sh
arm=$(cd "$(dirname "$0")/../../Симуляторы/ARM64" && pwd -P)
lld=${FUMA_LLD:-"$HOME/Library/Android/sdk/build-tools/36.0.0/lld"}
command -v vfkit >/dev/null && command -v wish >/dev/null || exit 69
if [[ $1 == --macos && $# == 2 ]]; then
  # Образ уже проверен в видимом окне общей сборки.
  cp "$2" "$out/FUMOS.Image"
  cmp "$2" "$out/FUMOS.Image"
else
  FUMA_VZ_OUT="$out" bash "$arm/проверить-кадр-бустрофедона.sh" --fumos-live "$lld"
fi
fi
if [[ $1 == --установить ]]; then
[[ -f $sim ]]
id=$(xcrun simctl list devices available -j | jq -er '[.devices|to_entries[]|select(.key|contains(".iOS-"))|.value[]|select(.name=="FUMA iOS")|.udid]|select(length==1)|.[0]')
[[ $id =~ ^[0-9A-Fa-f-]{36}$ ]]
fi
mkdir -p "$dir"
if [[ $1 != --android ]]; then
  [[ ! -L "$dir/AppleVM" ]]
  mkdir -p "$dir/AppleVM"
fi
backup=$(mktemp -d "$dir/../До-значков.XXXXXXXX")
echo "$backup"
stage=$(mktemp -d "$dir/../Подготовка.XXXXXXXX")
for app in "${apps[@]}"; do
  name=$(basename "$app" .app)
  bid=$(bundle_id "$name")
  [[ ! -L "$app" ]]
  if [[ -e "$app" ]]; then
    previous=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")
    [[ $previous == "$bid" || $previous == "${bid%.sheets}" ]]
    codesign --verify --strict "$app"
    codesign -dv "$app" 2>&1 | grep -x "Signature=adhoc" >/dev/null
  fi
  setdir="$out/$name.iconset"
  mkdir "$setdir"
  for size in 16 32 128 256 512; do
    for scale in 1 2; do
      suffix=''
      if [[ $scale == 2 ]]; then suffix=@2x; fi
      magick "$out/$name.png" -resize "$((size*scale))x" "$setdir/icon_${size}x${size}$suffix.png"
    done
  done
  copy="$stage/$name.app"
  plist="$copy/Contents/Info.plist"
  if [[ $name == FUMA.macOS* ]]; then
    osacompile -o "$copy" -e 'use framework "AppKit"' -e 'use scripting additions' \
      -e 'try' -e "set flags to (current application's NSEvent's modifierFlags()) as integer" \
      -e 'if (flags div 524288) mod 2 is 1 then' \
      -e 'do shell script "/usr/bin/open " & quoted form of POSIX path of (path to resource "Editor.app")' \
      -e 'else' -e 'set kernel to POSIX path of (path to resource "FUMOS.Image")' \
      -e "do shell script \"/bin/bash \" & quoted form of \"$launcher\" & \" --fumos \" & quoted form of kernel" \
      -e 'end if' -e 'on error details' \
      -e "display alert \"$name\" message details as warning buttons {\"OK\"}" -e 'end try'
    plutil -remove CFBundleIconName "$plist"
    rm -f "$copy/Contents/Resources/Assets.car" "$copy/Contents/Resources/applet.icns"
    cp "$out/FUMOS.Image" "$copy/Contents/Resources/"
    editor="$copy/Contents/Resources/Editor.app"
    ditto "$src" "$editor"
    ep="$editor/Contents/Info.plist"
    plutil -replace CFBundleIdentifier -string "$bid.editor" "$ep"
    if [[ $name == *.test ]]; then
      plutil -insert LSEnvironment -json '{}' "$ep"
      plutil -insert LSEnvironment.CFFIXED_USER_HOME -string "$base/Test" "$ep"
    fi
    codesign --force --sign - --identifier "$bid.editor" --preserve-metadata=entitlements,flags,runtime "$editor"
    codesign --verify --strict "$editor"
  else
    if [[ $name == FUMA.Linux || $name == FUMA.Android ]]; then
      launcher=$(cd "$(dirname "$0")" && pwd -P)/запустить-$(echo "${name#FUMA.}" | tr '[:upper:]' '[:lower:]').sh
      test -f "$launcher"
      osacompile -o "$copy" -e 'try' \
        -e "do shell script \"/bin/bash \" & quoted form of \"$launcher\"" \
        -e 'on error details' \
        -e "display alert \"$name\" message details as warning buttons {\"OK\"}" -e 'end try'
    else
      variant=release
      if [[ $name == *.test ]]; then variant=test; fi
      osacompile -o "$copy" -e "do shell script \"/bin/bash \" & quoted form of \"$sim\" & \" $variant $id\""
    fi
    plutil -remove CFBundleIconName "$plist"
    rm -f "$copy/Contents/Resources/Assets.car" "$copy/Contents/Resources/applet.icns"
  fi
  for key in CFBundleIdentifier CFBundleName CFBundleIconFile; do
    plutil -remove "$key" "$plist" 2>/dev/null || true
  done
  plutil -insert CFBundleIdentifier -string "$bid" "$plist"
  plutil -insert CFBundleName -string "$name" "$plist"
  plutil -insert CFBundleIconFile -string FUMA.icns "$plist"
  iconutil -c icns "$setdir" -o "$copy/Contents/Resources/FUMA.icns"
  codesign --force --sign - --identifier "$bid" --preserve-metadata=entitlements,flags,runtime "$copy"
  codesign --verify --strict "$copy"
  if [[ $name == FUMA.macOS* ]]; then
    cmp "$out/FUMOS.Image" "$copy/Contents/Resources/FUMOS.Image"
  fi
done
for app in "${apps[@]}"; do
  name=$(basename "$app")
  if [[ -e "$app" ]]; then mv "$app" "$backup/$name"; fi
  if ! mv "$stage/$name" "$app"; then if [[ -e "$backup/$name" ]]; then mv "$backup/$name" "$app"; fi; exit 1; fi
  touch "$app"
  codesign --verify --strict "$app"
  osascript -l JavaScript -e 'ObjC.import("AppKit");function run(a){$.NSWorkspace.sharedWorkspace.noteFileSystemChanged(a[0])}' "$app"
done
rmdir "$stage"
if [[ $1 == --macos || $1 == --установить ]]; then desktop_macos; fi
dock_update install
