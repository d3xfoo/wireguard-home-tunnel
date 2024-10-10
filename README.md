# WireGuard Home VPN Server

A complete WireGuard VPN setup for secure remote access to your home network from anywhere in the world. This project includes server configuration, client setup, and dynamic DNS integration using DuckDNS.

## Features

- **Secure VPN Tunnel**: Modern WireGuard protocol for fast, secure connections
- **Dynamic DNS**: Automatic IP address updates via DuckDNS
- **Full Network Access**: Route all traffic through your home network or split-tunnel configuration
- **Cross-Platform**: Works on Linux, Windows, macOS, iOS, and Android
- **Simple Configuration**: Easy-to-manage configuration files

## Prerequisites

- Linux server (Ubuntu/Debian recommended) with public IP or behind NAT with port forwarding
- Domain from DuckDNS (free)
- Basic knowledge of networking and Linux commands

## Architecture

```
Internet → DuckDNS → Home Router → WireGuard Server → Home Network
                         ↓
              Client Device ←→ Encrypted Tunnel
```

## 📂 Project Structure

```
wireguard/
├── README.md                 # This documentation
├── client.conf              # Client configuration file
├── client1_private.key      # Client private key
├── client1_public.key       # Client public key
├── server_private.key       # Server private key
├── server_public.key        # Server public key
└── duckdns/
    ├── duck.sh              # DuckDNS update script
    └── duck.log             # DuckDNS update log
```

## Quick Start

### 1. Server Setup

See [Server Configuration Guide](docs/SERVER_SETUP.md)

### 2. Client Setup

See [Client Configuration Guide](docs/CLIENT_SETUP.md)

### 3. Dynamic DNS

See [DuckDNS Integration Guide](docs/DUCKDNS_SETUP.md)

## Security Considerations

- **WireGuard Keys**: Using strong cryptographic keys
- **DNS**: Secure DNS servers (Cloudflare 1.1.1.1)
- **Token Management**: Store DuckDNS tokens securely
- **Port Management**: Non-default port (51820) configuration

## Network Configuration

- **VPN Subnet**: 10.10.0.0/24
- **Server IP**: 10.10.0.1
- **Client IP**: 10.10.0.2
- **DNS**: 1.1.1.1 (Cloudflare)
- **Port**: 51820 (UDP)

## Troubleshooting

See [Troubleshooting Guide](docs/TROUBLESHOOTING.md) for common issues and solutions.

## Performance Tips

- **MTU Optimization**: Adjust MTU for better performance
- **Persistent Keepalive**: Configured for NAT traversal (25 seconds)
- **Allowed IPs**: Configure based on your routing needs

## Maintenance

- **Regular Updates**: Keep WireGuard and system packages updated
- **Key Rotation**: Periodically rotate keys for enhanced security
- **Log Monitoring**: Monitor connection logs and DuckDNS updates

## License

This project is for educational and personal use. Please ensure compliance with local regulations regarding VPN usage.

## Contributing

Feel free to submit issues, fork the repository, and create pull requests for improvements.

---

**Note**: This setup provides secure remote access to your home network. Always follow security best practices and keep your system updated.

