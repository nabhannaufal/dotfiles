#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This script is for macOS only." >&2
  exit 1
fi

mkdir -p "$HOME/.config/terminal"

osascript -l JavaScript -e '
ObjC.import("AppKit");
ObjC.import("Foundation");

function hexColor(hex) {
  const h = hex.replace("#", "");
  const r = parseInt(h.slice(0, 2), 16) / 255.0;
  const g = parseInt(h.slice(2, 4), 16) / 255.0;
  const b = parseInt(h.slice(4, 6), 16) / 255.0;
  const c = $.NSColor.colorWithSRGBRedGreenBlueAlpha(r, g, b, 1.0);
  return $.NSKeyedArchiver.archivedDataWithRootObjectRequiringSecureCodingError(c, false, null);
}

function archiveFont(name, size) {
  const f = $.NSFont.fontWithNameSize($(name), size);
  if (!f || f.isNil()) throw new Error("Font not found: " + name + " (install font-maple-mono-nf first)");
  return $.NSKeyedArchiver.archivedDataWithRootObjectRequiringSecureCodingError(f, false, null);
}

const defs = $.NSUserDefaults.alloc.initWithSuiteName($("com.apple.Terminal"));
const wsOrig = defs.dictionaryForKey($("Window Settings"));
const ws = wsOrig ? wsOrig.mutableCopy : $.NSMutableDictionary.dictionary;
const base = ws.objectForKey($("Clear Dark")) || ws.objectForKey($("Pro")) || ws.objectForKey($("Basic"));
const profile = base ? base.mutableCopy : $.NSMutableDictionary.dictionary;

const colors = {
  ANSIBlackColor: "#333333",
  ANSIRedColor: "#edabab",
  ANSIGreenColor: "#a4dfae",
  ANSIYellowColor: "#eecfa0",
  ANSIBlueColor: "#8fc7ff",
  ANSIMagentaColor: "#d2ccff",
  ANSICyanColor: "#a1e8e5",
  ANSIWhiteColor: "#f3f2f2",
  ANSIBrightBlackColor: "#666666",
  ANSIBrightRedColor: "#ffc4c4",
  ANSIBrightGreenColor: "#bdf8c7",
  ANSIBrightYellowColor: "#ffe8b9",
  ANSIBrightBlueColor: "#a8e0ff",
  ANSIBrightMagentaColor: "#ebe5ff",
  ANSIBrightCyanColor: "#bafffe",
  ANSIBrightWhiteColor: "#ffffff",
  BackgroundColor: "#1e1e1f",
  TextColor: "#cbd5e1",
  TextBoldColor: "#ffffff",
  CursorColor: "#cbd5e1",
  SelectionColor: "#3b495e"
};

for (const [k, hex] of Object.entries(colors)) {
  profile.setObjectForKey(hexColor(hex), $(k));
}

profile.setObjectForKey(archiveFont("MapleMono-NF-Regular", 14.0), $("Font"));
profile.setObjectForKey(true, $("FontAntialias"));
profile.setObjectForKey(0.0, $("BackgroundBlur"));
profile.setObjectForKey(0.0, $("BackgroundBlurInactive"));
profile.setObjectForKey(false, $("BackgroundSettingsForInactiveWindows"));
profile.setObjectForKey($("Maple Dark"), $("name"));
profile.setObjectForKey($("Window Settings"), $("type"));

const outPath = $(ObjC.unwrap($.NSHomeDirectory()) + "/.config/terminal/Maple Dark.terminal");
profile.writeToFileAtomically(outPath, true);

ws.setObjectForKey(profile, $("Maple Dark"));
defs.setObjectForKey(ws, $("Window Settings"));
defs.setObjectForKey($("Maple Dark"), $("Default Window Settings"));
defs.setObjectForKey($("Maple Dark"), $("Startup Window Settings"));
defs.synchronize;
'

echo "Registered Maple Dark as default Terminal.app profile (quit & reopen Terminal.app to apply)."
