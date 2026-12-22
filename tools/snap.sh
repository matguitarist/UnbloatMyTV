#!/bin/zsh
# Pictures of the Mac app's pages, light and dark, with a made-up device.
# Usage: macos/build-app.sh && tools/snap.sh        APP_LANGUAGE=fr for French, APP_SNAPSHOT_PAGES=choose for one page
set -eu
app="${0:A:h:h}/macos/build/UnbloatMyTV.app/Contents/MacOS/UnbloatMyTV"
work=/tmp/UnbloatMyTV-test
shots=/tmp/UnbloatMyTV-shots
rm -rf $work $shots
mkdir -p $work
APP_STORE=$work/store.json APP_SNAPSHOT=$shots $app -AppleLanguages "(${APP_LANGUAGE:-en})" -ApplePersistenceIgnoreState YES
