#!/usr/bin/env bash
# macOS preferences, read from the old MacBook on 2026-11-20.
#   ./macos.sh          apply them, then restart Dock, Finder and SystemUIServer
#   ./macos.sh --check  only report settings that differ from this file
# Safe to re-run. Some settings need a logout to take full effect.
set -euo pipefail

check=0
[ "${1:-}" = "--check" ] && check=1
diffs=0

# put <domain> <key> <type> <value> [-currentHost]
put() {
  local domain=$1 key=$2 type=$3 value=$4 host=()
  [ "${5:-}" = "-currentHost" ] && host=(-currentHost)
  if [ "$check" = 1 ]; then
    local want=$value have
    have=$(defaults ${host[@]+"${host[@]}"} read "$domain" "$key" 2>/dev/null | tr -d '\n') || have="<unset>"
    [ "$type" = bool ] && case $want in true) want=1 ;; false) want=0 ;; esac
    if [ "$have" != "$want" ]; then
      printf 'differs: %s %s (have %s, want %s)\n' "$domain" "$key" "$have" "$want"
      diffs=$((diffs + 1))
    fi
  else
    defaults ${host[@]+"${host[@]}"} write "$domain" "$key" "-$type" "$value"
  fi
}

if [ "$check" = 0 ]; then
  # Keep System Settings from overwriting what we change.
  osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true
fi

###############################################################################
# Appearance and general UI
###############################################################################
put NSGlobalDomain AppleInterfaceStyle string Dark
put NSGlobalDomain AppleAccentColor int 4                       # blue
put NSGlobalDomain AppleHighlightColor string "0.537255 0.705882 0.980392 Other"
put NSGlobalDomain _HIHideMenuBar bool true                     # sketchybar replaces it
put NSGlobalDomain AppleMenuBarVisibleInFullscreen bool false
put NSGlobalDomain NSAutomaticWindowAnimationsEnabled bool false
put NSGlobalDomain NSWindowShouldDragOnGesture bool true        # ctrl+cmd drag moves windows
put NSGlobalDomain NSTableViewDefaultSizeMode int 2             # medium sidebar icons
put NSGlobalDomain AppleShowAllExtensions bool true
put NSGlobalDomain AppleFontSmoothing int 1
put com.apple.universalaccess reduceMotion bool false
put com.apple.menuextra.clock Show24Hour bool true
put com.apple.Siri StatusMenuVisible bool false

###############################################################################
# Keyboard and text input
###############################################################################
put NSGlobalDomain KeyRepeat int 2
put NSGlobalDomain InitialKeyRepeat int 15
put NSGlobalDomain AppleKeyboardUIMode int 3                    # Tab moves through all controls
put NSGlobalDomain NSAutomaticSpellingCorrectionEnabled bool false
put NSGlobalDomain NSAutomaticCapitalizationEnabled bool true
put NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled bool true
put com.apple.HIToolbox AppleFnUsageType int 0                  # Globe key does nothing

###############################################################################
# Trackpad
###############################################################################
put com.apple.AppleMultitouchTrackpad Clicking bool true        # tap to click
put com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking bool true
put NSGlobalDomain com.apple.mouse.tapBehavior int 1 -currentHost
put com.apple.AppleMultitouchTrackpad TrackpadRightClick bool true
put com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag bool false
put NSGlobalDomain com.apple.swipescrolldirection bool false    # "natural" scrolling off

###############################################################################
# Dock, Spaces and hot corners
###############################################################################
put com.apple.dock orientation string left
put com.apple.dock autohide bool true
put com.apple.dock tilesize int 47
put com.apple.dock magnification bool false
put com.apple.dock show-recents bool false
put com.apple.dock minimize-to-application bool true
put com.apple.dock mineffect string scale
put com.apple.dock mru-spaces bool false                        # don't reorder Spaces (AeroSpace)
put com.apple.dock expose-group-apps bool true                  # AeroSpace recommends this
put com.apple.spaces spans-displays bool true                   # AeroSpace recommends this
put com.apple.WindowManager GloballyEnabled bool false          # Stage Manager off
# Hot corners: 1 none, 2 Mission Control, 4 Desktop, 12 Notification Center
put com.apple.dock wvous-tl-corner int 2
put com.apple.dock wvous-tl-modifier int 0
put com.apple.dock wvous-tr-corner int 12
put com.apple.dock wvous-tr-modifier int 0
put com.apple.dock wvous-bl-corner int 4
put com.apple.dock wvous-bl-modifier int 0
put com.apple.dock wvous-br-corner int 1
put com.apple.dock wvous-br-modifier int 0

###############################################################################
# Finder
###############################################################################
put com.apple.finder AppleShowAllFiles bool true
put com.apple.finder ShowPathbar bool true
put com.apple.finder ShowStatusBar bool true
put com.apple.finder _FXShowPosixPathInTitle bool true
put com.apple.finder _FXSortFoldersFirst bool true
put com.apple.finder FXPreferredViewStyle string Nlsv           # list view
put com.apple.finder FXDefaultSearchScope string SCcf           # search current folder
put com.apple.finder FXEnableExtensionChangeWarning bool false
put com.apple.finder NewWindowTarget string PfDo                # new windows open Downloads
put com.apple.finder QuitMenuItem bool true
put com.apple.finder CreateDesktop string false                 # no desktop icons
put com.apple.finder ShowHardDrivesOnDesktop bool false
put com.apple.finder ShowExternalHardDrivesOnDesktop bool false
put com.apple.finder ShowRemovableMediaOnDesktop bool false
put com.apple.desktopservices DSDontWriteNetworkStores bool true
put com.apple.desktopservices DSDontWriteUSBStores bool true

###############################################################################
# Screenshots and apps
###############################################################################
put com.apple.screencapture location string "$HOME/Pictures/screenshots/"
put com.apple.screencapture type string png
put com.apple.screencapture disable-shadow bool true
put com.apple.LaunchServices LSQuarantine bool false            # no "downloaded from the internet" prompt
put com.apple.ActivityMonitor ShowCategory int 100              # all processes

###############################################################################
# Keyboard shortcuts: Mission Control "Move left/right a space" off, so
# ctrl(-shift)-left/right reach AeroSpace
###############################################################################
for hk in "79 123 8650752" "80 123 8781824" "81 124 8650752" "82 124 8781824"; do
  read -r id key mods <<<"$hk"
  if [ "$check" = 1 ]; then
    have=$(defaults export com.apple.symbolichotkeys - | plutil -extract "AppleSymbolicHotKeys.$id.enabled" raw - 2>/dev/null) || have="<unset>"
    if [ "$have" != "false" ]; then
      printf 'differs: symbolic hotkey %s enabled (have %s, want false)\n' "$id" "$have"
      diffs=$((diffs + 1))
    fi
  else
    defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add "$id" \
      "<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>65535</integer><integer>$key</integer><integer>$mods</integer></array><key>type</key><string>standard</string></dict></dict>"
  fi
done
if [ "$check" = 0 ]; then
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
fi

if [ "$check" = 1 ]; then
  echo "$diffs setting(s) differ."
  exit 0
fi

mkdir -p "$HOME/Pictures/screenshots"
killall Dock Finder SystemUIServer 2>/dev/null || true
echo "Done. Log out and back in for keyboard and trackpad changes to apply everywhere."
