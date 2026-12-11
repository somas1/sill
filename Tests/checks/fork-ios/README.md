# `fork-ios`

**Checks:** `Scripts/fork-ios.sh`, the fork's "Sill Extended" build, with stand-ins for `xcodebuild` and `xcrun` on its PATH (nothing is built, signed or installed): a bad argument or `--install` without a device stops before any build; a build that fails stops the script even when an app from an earlier build is still there; an app with another name is refused (the identifier's and the icon's refusals are the script's, not exercised here); nothing is installed unless `--install` was given and the built app passed; an install that fails is the script's failure

**Compiles:** nothing: `run.sh` (bash) runs the script against the stand-ins in `.build/checks/fork-ios`
