#!/bin/bash
# Only install zenoh in rosject, since we can't run dockers in there
echo "deb [trusted=yes] https://download.eclipse.org/zenoh/debian-repo/ /" | sudo tee -a /etc/apt/sources.list > /dev/null 
sudo apt update 
sudo apt install zenoh-bridge-ros2dds=1.2.0