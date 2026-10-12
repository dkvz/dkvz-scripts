#!/bin/bash

# Plays the video file given as argument with mpv
# or vlc. Supports an option to mute the audio.

# CLI arguments are parsed with getopts.

usage() {
  echo "$(basename "$0") [-m] [-f] <VIDEO_FILE>"
  echo ""
  echo "Plays provided video file using mpv or vlc"
  echo "Providing the -m argument mutes the audio"
  echo ""
  echo "Providing the -f argument plays in the foreground"
  echo "instead of detaching the player"
}

MPLAYER=""
for player in mpv vlc; do
  if type "$player" &>/dev/null; then
    MPLAYER="$player"
    break
  fi
done
if [[ -z $MPLAYER ]]; then
  echo "Missing any supported media player"
  echo "Please install mpv or vlc"
  exit 1
fi

ARGS=""
FOREGROUND=""
while getopts "mf" opt; do
  case $opt in

  m)
    case $MPLAYER in

    vlc)
      ARGS="--no-audio"
      ;;

    mpv)
      ARGS="--mute=yes"
      ;;

    esac
    ;;

  f)
    FOREGROUND="yes"
    ;;

  *)
    usage
    exit 1
    ;;

  esac
done
shift $((OPTIND - 1))

# We still need a media file in arg:
if [[ -z $1 ]]; then
  usage
  exit 1
fi

if [[ -n $FOREGROUND ]]; then
  "$MPLAYER" $ARGS "$1"
else
  "$MPLAYER" $ARGS "$1" >/dev/null 2>&1 &
fi
