set -eu
cd "$(dirname "$0")"
runtime="$HOME/Library/Application Support/QLab Show Logger"
app="$runtime/Show Logger Launcher.app"
install -m 600 project.py "$runtime/project.py"
osacompile -o "$app" ../Native/OpenProject.applescript
plist="$app/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string com.antoniondc.showlogger.launcher "$plist"
plutil -replace CFBundleURLTypes -json '[{"CFBundleURLName":"Show Logger","CFBundleURLSchemes":["qlabshowlogger"]}]' "$plist"
codesign --force --sign - "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
