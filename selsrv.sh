#!/bin/bash
exit
source "$(dirname "$0")/lib/common.sh"

SRV=$(dialog --menu "Choose a server software:\n(or cancel for no change)\nUse arrow keys and enter to select:" 12 40 3 1 "Paper 1.8.8 (recommended)" 2 "nPaper 1.7 (faster)" 3 "Cuberite (fastest)" --output-fd 1)

clear

case $SRV in
  1)
    switch_to_paper
    ;;

  2)
    switch_to_npaper
    ;;

  3)
    switch_to_cuberite
    ;;

  *)
    echo "Not changing server software..."
    exit
    ;;
esac

if [ -f "/tmp/server.jar" ]; then
  rm server/server.jar
  mv /tmp/server.jar server/server.jar
fi
