#!/bin/sh
# Apply the preferred font to the default GNOME Terminal profile.
set -eu

profile=$(gsettings get org.gnome.Terminal.ProfilesList default)
profile=$(printf '%s' "$profile" | tr -d "'")
schema="org.gnome.Terminal.Legacy.Profile:/org/gnome/terminal/legacy/profiles:/:${profile}/"

gsettings set "$schema" font 'Google Sans Code 13'
gsettings set "$schema" use-system-font false
