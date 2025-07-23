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
- Docker and Docker Compose (for containerized deployment)
- ROS 2 installation (optional, for native deployment)
- Network connectivity between machines (if using distributed setup)

## Repository Structure

```
zenoh_g1/
├── docker/
│   ├── docker-compose.yaml     # Docker compose configuration
│   └── volumes/
│       ├── brooklyn_config.json5   # Brooklyn robot configuration
│       ├── entrypoint.sh          # Docker container entrypoint
│       ├── g1_config.json5        # G1 robot configuration
│       └── rosject_config.json5   # ROSject configuration
├── install_zenoh.sh           # Script to install Zenoh natively
└── run_zenoh_rosject.sh       # Script to run Zenoh for ROSject
```

## Installation

### Option 1: Docker Deployment (Recommended)

1. Clone this repository:
```bash
git clone https://github.com/yourusername/zenoh_g1.git
cd zenoh_g1
```

2. Start the Zenoh bridge using Docker Compose:
```bash
cd docker
docker-compose up -d
```

This will start the Zenoh bridge in a container with the G1 configuration.

### Option 2: Native Installation

1. Clone this repository:
```bash
git clone https://github.com/yourusername/zenoh_g1.git
cd zenoh_g1
```

2. Run the installation script:
```bash
./install_zenoh.sh
```

This will add the Eclipse Zenoh repository and install the `zenoh-bridge-ros2dds` package.

## Configuration

The main configuration file is located at `docker/volumes/g1_config.json5`. Key configuration options include:

### Basic Settings

- **Node Name**: `zenoh_bridge_ros2dds_g1` - The ROS 2 node name for the bridge
- **DDS Domain**: `0` - The DDS domain ID to bridge
- **Mode**: `peer` - Zenoh operation mode (can be `router`, `peer`, or `client`)

### Network Configuration

The bridge is configured to listen on:
- TCP port 7447 on all IPv4 interfaces: `tcp/0.0.0.0:7447`
- TCP port 7447 on IPv6: `tcp/[fc94:e4f9:1a77:26f:9736:80c3:640f:d220]:7447`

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

## Usage

### Using Docker

1. **Start the bridge**:
```bash
cd docker
docker-compose up -d
```

2. **View logs**:
```bash
docker logs zenoh-g1-container
```

3. **Stop the bridge**:
```bash
docker-compose down
```

### Using Native Installation

For ROSject environments:
```bash
./run_zenoh_rosject.sh
```

For custom configurations:
```bash
zenoh-bridge-ros2dds -c /path/to/your/config.json5
```

## Connecting Multiple Robots/Systems

To connect multiple systems:

1. **On the robot** (e.g., G1):
   - Use the provided G1 configuration
   - Ensure the listen endpoints are accessible

2. **On remote machines**:
   - Create a configuration that connects to the robot:
   ```json5
   connect: {
     endpoints: ["tcp/<robot-ip>:7447"]
   }
   ```

3. **For cloud deployment**:
   - Deploy a Zenoh router in the cloud
   - Configure both robot and remote machines to connect to the cloud router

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

## Advanced Configuration

### Multiple Robot Configurations

The repository includes configurations for different robots:
- `g1_config.json5` - G1 robot configuration
- `brooklyn_config.json5` - Brooklyn robot configuration
- `rosject_config.json5` - Configuration for ROSject environments

To use a different configuration, modify the `docker-compose.yaml` file to mount the appropriate config file.

### Custom Configurations

Create your own configuration by copying and modifying one of the existing configurations. Key parameters to adjust:
- `nodename` - Unique name for each bridge instance
- `domain` - DDS domain ID
- `listen/connect` endpoints - Network configuration
- `allow/deny` lists - Topic filtering

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bug reports and feature requests.

## License

[Add your license information here]

## References

- [Zenoh Documentation](https://zenoh.io/docs/)
- [Zenoh Plugin for ROS 2 DDS](https://github.com/eclipse-zenoh/zenoh-plugin-ros2dds)
- [ROS 2 Documentation](https://docs.ros.org/en/rolling/)
