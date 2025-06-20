#! /bin/bash
# This script runs the Zenoh ROSject bridge.
unset CYCLONEDDS_URI
zenoh-bridge-ros2dds -c /home/user/git-repo/zenoh_g1/docker/volumes/rosject_config.json5