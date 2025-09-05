# Zenoh Configuration Optimization Summary

## Overview
Optimized the Zenoh bridge configurations for a router-client topology where:
- **G1** acts as the **router** (central hub)
- **Brooklyn** acts as the **client** (connects to G1)

## G1 Router Configuration Optimizations

### Core Changes
- **Mode**: Changed from `"peer"` to `"router"`
- **Listening**: Now listens on `tcp/0.0.0.0:7447` (IPv4) and `tcp/[::]:7448` (IPv6)
- **Connection**: Removed outbound connections (router accepts connections)

### Performance Optimizations
- **Reliable Routes**: `reliable_routes_blocking: true` for guaranteed delivery
- **Thread Pool**: Increased to 4 worker threads and 100 blocking threads
- **Cache**: Increased `transient_local_cache_multiplier` to 20

### Traffic Management
- **Frequency Limits**: 
  - `/tf=30Hz`, `/tf_static=1Hz`, `/scan=10Hz`
  - `/image.*=5Hz`, `/pointcloud=5Hz`
  - `/joint_states=20Hz`, `/odom=20Hz`

- **Priorities**: 
  - Emergency/cmd_vel: Priority 1 (express)
  - Transform data: Priority 2 (express)
  - Joint states/odom: Priority 3
  - Sensor data: Priority 4
  - Logging: Priority 7

- **Traffic Filtering**: Denies `/rosout`, `/parameter_events`, bond messages

### Scouting Configuration
- **Multicast**: Enabled with autoconnect to routers and clients/peers
- **Gossip**: Enabled with multihop for better mesh connectivity
- **Listen**: Actively responds to scout messages

## Brooklyn Client Configuration Optimizations

### Core Changes
- **Mode**: Changed from `"peer"` to `"client"`
- **Connection**: Connects to G1 router on both IPv4:7447 and IPv6:7448
- **Listening**: Disabled (clients don't need to listen)

### Performance Optimizations
- **Reliable Routes**: `reliable_routes_blocking: false` to prevent blocking
- **Thread Pool**: Conservative 2 worker threads and 25 blocking threads
- **Cache**: Smaller `transient_local_cache_multiplier` of 5

### Traffic Management
- **Frequency Limits**: More conservative than router
  - `/tf=20Hz`, `/scan=8Hz`, `/image.*=3Hz`
  - `/pointcloud=3Hz`, `/joint_states=15Hz`, `/odom=15Hz`

- **Priorities**: Similar to router but without express policy on transforms
- **Traffic Filtering**: Also filters `/clock` (let router handle timing)

### Scouting Configuration
- **Multicast**: Enabled to discover routers
- **Gossip**: Enabled but single-hop only
- **Autoconnect**: Only connects to routers

## ROS Domain Configuration
- **G1**: Domain 1 (robot/hardware level)  
- **Brooklyn**: Domain 55 (separate client domain)

## Key Benefits

### 1. **Improved Scalability**
- Router can handle multiple clients efficiently
- Centralized traffic management reduces network overhead

### 2. **Better Performance**
- Traffic prioritization ensures critical data (cmd_vel, emergency) gets through first
- Frequency limiting prevents network congestion
- Optimized thread pools for each role

### 3. **Enhanced Reliability** 
- Router uses blocking behavior for guaranteed delivery
- Client uses dropping behavior to prevent deadlocks
- Redundant connection endpoints (IPv4/IPv6)

### 4. **Reduced Network Traffic**
- Filters out unnecessary messages (rosout, parameter events, bonds)
- Conservative frequency limits on high-bandwidth topics
- Efficient scouting configuration

## Testing Recommendations

1. **Connectivity Test**: Verify Brooklyn can connect to G1
2. **Performance Test**: Monitor CPU/memory usage under load
3. **Latency Test**: Check cmd_vel and emergency stop response times
4. **Reliability Test**: Test behavior during network congestion
5. **Scalability Test**: Add additional clients to verify router capacity

## Configuration Files
- **Router**: `g1_config.json5` (G1 - Domain 1)
- **Client**: `brooklyn_config.json5` (Brooklyn - Domain 55)

Both configurations are now optimized for production use in a robotics environment with appropriate traffic management and reliability guarantees.
