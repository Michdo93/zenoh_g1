#!/bin/bash
export ROS_DISTRO=humble

trap "killall zenohd; exit" SIGINT SIGTERM

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
zenoh-bridge-ros2dds -c $SCRIPT_DIR/volumes/rosject_config.json5
