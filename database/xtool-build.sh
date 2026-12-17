# Builds an iPhone project inside WSL with xtool. LocalBuild in src/LocalBuild.cs runs it:
#   bash -s -- <project folder, as Windows writes it> <name of the app> < xtool-build.sh
# Exit codes: 3 = something is not set up, 1 = the build failed, 0 = <name>.ipa is in the project folder.
# In braces, so that bash has read all of it before a program it starts can read from the same input.
{
export PATH="$HOME/.local/bin:$PATH"
from=$(wslpath -a "$1") || exit 1
name=$2
command -v swift > /dev/null && swift --version > /dev/null 2>&1 || { echo "SETUP: Swift is not installed in WSL, or does not start."; exit 3; }
command -v xtool > /dev/null || { echo "SETUP: xtool is not installed in WSL."; exit 3; }
swift sdk list 2> /dev/null | grep -q darwin || { echo "SETUP: The iPhone parts of Xcode are not installed (xtool sdk install Xcode.xip)."; exit 3; }
command -v python3 > /dev/null || { echo "SETUP: python3 is not installed in WSL."; exit 3; }

# In a folder of Linux itself, which is much faster. What was compiled before stays there for the next build.
to="$HOME/apps/$name"
mkdir -p "$to" && cd "$to" || exit 1
rm -rf Sources xtool ./*.ipa
cp -r "$from/Sources" "$from/Package.swift" "$from/xtool.yml" "$from/xtool-Info.plist" . || exit 1
xtool dev build --configuration release < /dev/null || exit 1

# An .ipa is a zip with the app in a folder Payload. The program in it must stay marked as a program.
python3 - "$name" << 'PYTHON' || exit 1
import os, sys, zipfile
name = sys.argv[1]
app = 'xtool/' + name + '.app'
if not os.path.isfile(app + '/' + name): sys.exit('The app was not made: ' + app)
with zipfile.ZipFile(name + '.ipa', 'w', zipfile.ZIP_DEFLATED) as z:
    for folder, _, files in os.walk(app):
        for f in sorted(files):
            p = os.path.join(folder, f)
            z.write(p, 'Payload/' + os.path.relpath(p, 'xtool'))
PYTHON
cp "$name.ipa" "$from/$name.ipa" || { echo "The .ipa could not be copied to $from"; exit 1; }
exit 0
}
