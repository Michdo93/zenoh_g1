# Zenoh G1 - ROS 2 DDS Bridge

This repository provides configuration and setup scripts for running Zenoh bridge for ROS 2 DDS communication, specifically configured for the G1 robot system. Zenoh enables efficient communication between ROS 2 nodes across different networks and domains.

## Overview

The Zenoh ROS 2 DDS bridge allows you to:
- Connect ROS 2 nodes across different networks (local, remote, cloud)
- Bridge between different DDS domains
- Route ROS 2 topics, services, and actions over Zenoh's efficient protocol
- Reduce bandwidth usage and improve latency for distributed robotics applications

## Prerequisites

- Linux system (Ubuntu recommended)
- Docker-CE and Docker Compose (for containerized deployment)
- ROS 2 installation (optional, for native deployment)
- Network connectivity between machines (if using distributed setup)

## Repository Structure

```
zenoh_g1/
├── docker/
│   ├── docker-compose.yaml     # Docker compose configuration
│   └── volumes/
│       ├── entrypoint_g1.sh       # Docker container entrypoint for G1
│       ├── entrypoint_local.sh    # Docker container entrypoint for local
│       ├── g1_config.json5        # G1 zenoh configuration
│       ├── local_config.json5   # Local zenoh configuration
```

## Deployment

1. Clone this repository:
```bash
git clone -b g1_training https://github.com/theconstructcore/zenoh_g1.git
```

### G1
2. Start the Zenoh bridge using Docker Compose for G1:
```bash
cd zenoh_g1/docker
docker-compose -f docker-compose-g1.yaml up -d
```

This will start the Zenoh bridge (router mode) in a container in the background with the G1 configuration.

### Local Machine (or any other robot)
3. Start the Zenoh bridge using Docker Compose for local PC:
```bash
cd zenoh_g1/docker
docker-compose -f docker-compose-local.yaml up -d
```

This will start the Zenoh bridge (client mode) in a container in the background with the local configuration.


## Configuration

The main configuration files are located at `docker/volumes/g1_config.json5` and `docker/volumes/local_config.json5`. Key configuration options include:

### Basic Settings

- **Node Name**: `zenoh_bridge_ros2dds_g1` - The ROS 2 node name for the bridge
- **DDS Domain**: `0` - The DDS domain ID to bridge
- **Mode**: `peer` - Zenoh operation mode (can be `router`, `peer`, or `client`). The G1 is the router, local is client.

### Network Configuration

The G1 bridge is configured to listen on:
- TCP port 7447 on local IPv4 interface: `tcp/192.168.1.77:7447` # Change IP for your G1's IP in your network
The local bridge is configured to connect to:
- `tcp/192.168.1.77:7447` # Cange IP for your G1's IP in your network

### Topic Filtering

You can control which ROS 2 interfaces are bridged by uncommenting and modifying the `allow` or `deny` sections in the configuration:

```json5
// Example: Allow only specific topics
allow: {
  publishers: [".*/laser_scan", "/tf", ".*/pose"],
  subscribers: [".*/cmd_vel"],
  service_servers: [".*/.*_parameters"],
  service_clients: [],
  action_servers: [".*/rotate_absolute"],
  action_clients: [],
}
```

## View logs

```bash
docker logs zenoh-g1-container -f
```
```bash
docker logs zenoh-local-container -f 
```

## Stop the bridge
```bash
docker-compose -f /path/to/docker-compose-g1/local.yaml down
```

## Performance Tuning

### Publication Frequency Limiting
To limit bandwidth usage, you can set maximum frequencies for topics:
```json5
pub_max_frequencies: [".*/laser_scan=5", "/tf=10"]
```

### Priority Configuration
Assign priorities to critical topics:
```json5
pub_priorities: ["/scan=1:express", "/pose=2", "/rosout=7"]
```

## Troubleshooting

1. **Bridge not discovering ROS nodes**:
   - Check that the DDS domain ID matches your ROS setup
   - Verify network connectivity and firewall settings
   - Ensure ROS 2 nodes are running

2. **Connection issues**:
   - Verify the listen/connect endpoints are correct
   - Check that port 7447 is not blocked by firewall
   - Use `netstat -tuln | grep 7447` to verify the port is listening

3. **Topics not being bridged**:
   - Check the allow/deny configuration
   - Verify topic names match the regex patterns
   - Use `ros2 topic list` to see available topics

### Custom Configurations

Create your own configuration by copying and modifying one of the existing configurations. Key parameters to adjust:
- `nodename` - Unique name for each bridge instance
- `domain` - DDS domain ID
- `listen/connect` endpoints - Network configuration
- `allow/deny` lists - Topic filtering

## References

- [Zenoh Documentation](https://zenoh.io/docs/)
- [Zenoh Plugin for ROS 2 DDS](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds)
- [ROS 2 Documentation](https://docs.ros.org/en/rolling/)
