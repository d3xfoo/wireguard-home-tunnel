# WireGuard Client Configuration Guide

This guide covers setting up WireGuard clients on various platforms to connect to your VPN server.

## Supported Platforms

- **Desktop**: Windows, macOS, Linux
- **Mobile**: iOS, Android
- **Command Line**: Linux, Unix-like systems

## Client Key Generation

### Generate Client Keys (Server Side)
```bash
# On the server, generate client keys
cd /etc/wireguard/

# Generate client private key
sudo wg genkey | sudo tee client1_private.key

# Generate client public key
sudo cat client1_private.key | wg pubkey | sudo tee client1_public.key

# Set permissions
sudo chmod 600 client1_private.key
sudo chmod 644 client1_public.key
```

## Client Configuration File

### Basic Configuration Template
Create a `client.conf` file:

```ini
[Interface]
# Client's private key
PrivateKey = CLIENT_PRIVATE_KEY_HERE
# Client's VPN IP address
Address = 10.10.0.2/24
# DNS servers to use
DNS = 1.1.1.1, 8.8.8.8

[Peer]
# Server's public key
PublicKey = SERVER_PUBLIC_KEY_HERE
# Server endpoint (domain or IP:port)
Endpoint = your-domain.duckdns.org:51820
# Traffic to route through VPN (0.0.0.0/0 = all traffic)
AllowedIPs = 0.0.0.0/0
# Keep connection alive through NAT
PersistentKeepalive = 25
```

### Example Configuration (From Your Project)
```ini
[Interface]
# Your client private key (example from old setup)
PrivateKey = cElOFVmHpa+3/+y6O64bKN7TwIVO1T7FmGR87Qvd5UI=
Address = 10.10.0.2/24
DNS = 1.1.1.1

[Peer]
# Your server public key (example from old setup)  
PublicKey = diadAAFGiq+7oLFea2F5uCEwUHpD+bYpsyOMFJaCZi0=
Endpoint = your-domain.duckdns.org:51820
AllowedIPs = 0.0.0.0/0
PersistentKeepalive = 25
```

## Desktop Client Setup

### Windows
1. **Download WireGuard**: Get from [wireguard.com](https://www.wireguard.com/install/)
2. **Install**: Run the installer as administrator
3. **Import Config**: 
   - Click "Add Tunnel" → "Add from file"
   - Select your `client.conf` file
   - Click "Activate"

### macOS
1. **Install**: Download from App Store or [wireguard.com](https://www.wireguard.com/install/)
2. **Import Config**:
   - Click "Import tunnel(s) from file"
   - Select `client.conf`
   - Toggle the connection on

### Linux (GUI)
```bash
# Install WireGuard
sudo apt install wireguard wireguard-tools

# Import configuration
sudo cp client.conf /etc/wireguard/

# Connect
sudo wg-quick up client
```

### Linux (NetworkManager)
```bash
# Install NetworkManager WireGuard plugin
sudo apt install network-manager-wireguard

# Import via GUI or command line
nmcli connection import type wireguard file client.conf
```

## Mobile Client Setup

### Android
1. **Install**: Download "WireGuard" from Google Play Store
2. **Add Tunnel**:
   - Tap "+" → "Create from file or archive"
   - Select your `client.conf` file
   - Toggle to connect

### iOS
1. **Install**: Download "WireGuard" from App Store  
2. **Add Tunnel**:
   - Tap "+" → "Create from file or archive"
   - Import `client.conf`
   - Tap the toggle to connect

## Configuration Options Explained

### AllowedIPs Options
```ini
# Route all traffic through VPN (full tunnel)
AllowedIPs = 0.0.0.0/0

# Only route home network traffic (split tunnel)
AllowedIPs = 192.168.1.0/24, 10.10.0.0/24

# Route specific subnets
AllowedIPs = 10.0.0.0/8, 172.16.0.0/12
```

### DNS Configuration
```ini
# Cloudflare DNS (fast, privacy-focused)
DNS = 1.1.1.1, 1.0.0.1

# Google DNS (reliable)
DNS = 8.8.8.8, 8.8.4.4

# Quad9 DNS (security-focused)
DNS = 9.9.9.9, 149.112.112.112

# Use home network DNS
DNS = 192.168.1.1
```

## Multi-Client Setup

### Add Additional Clients to Server
Edit `/etc/wireguard/wg0.conf` on server:

```ini
[Interface]
PrivateKey = SERVER_PRIVATE_KEY
Address = 10.10.0.1/24
ListenPort = 51820
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

# Client 1
[Peer]
PublicKey = CLIENT1_PUBLIC_KEY
AllowedIPs = 10.10.0.2/32

# Client 2  
[Peer]
PublicKey = CLIENT2_PUBLIC_KEY
AllowedIPs = 10.10.0.3/32

# Client 3
[Peer]  
PublicKey = CLIENT3_PUBLIC_KEY
AllowedIPs = 10.10.0.4/32
```

### Client IP Assignment
- **Server**: 10.10.0.1
- **Client 1**: 10.10.0.2
- **Client 2**: 10.10.0.3
- **Client 3**: 10.10.0.4
- **etc.**

## Connection Testing

### Verify Connection
```bash
# Check WireGuard status (Linux)
sudo wg show

# Test VPN connectivity
ping 10.10.0.1

# Check external IP (should show server IP)
curl ifconfig.me

# Test DNS resolution
nslookup google.com
```

### Performance Testing
```bash
# Speed test through VPN
curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3

# Ping latency test
ping -c 10 8.8.8.8

# MTU discovery
ping -M do -s 1472 8.8.8.8
```

## Troubleshooting Client Issues

### Connection Problems
1. **Verify server is running**: `sudo systemctl status wg-quick@wg0`
2. **Check endpoint**: Ensure domain/IP is correct and reachable
3. **Verify keys**: Double-check public/private key pairs
4. **Firewall**: Ensure client firewall allows WireGuard

### No Internet Access
1. **Check AllowedIPs**: Verify routing configuration
2. **DNS Issues**: Try different DNS servers
3. **MTU Problems**: Try reducing MTU in client config:
   ```ini
   [Interface]
   MTU = 1280
   ```

### Slow Performance
1. **Choose closer DNS**: Use geographically closer DNS servers
2. **Optimize MTU**: Find optimal MTU size
3. **PersistentKeepalive**: Adjust for your network (15-30 seconds)

## Configuration Management

### QR Code Generation (for mobile)
```bash
# Generate QR code for easy mobile setup
qrencode -t ansiutf8 < client.conf
```

### Configuration Templates
Create templates for different use cases:

**Full Tunnel (all traffic):**
```ini
AllowedIPs = 0.0.0.0/0
```

**Split Tunnel (home network only):**
```ini
AllowedIPs = 192.168.1.0/24, 10.10.0.0/24
```

**Work Access (specific subnets):**
```ini  
AllowedIPs = 10.0.0.0/8
```

## Platform-Specific Notes

### Windows Considerations
- Run as Administrator for initial setup
- Windows Defender may need WireGuard allowlist
- Use PowerShell for command-line operations

### macOS Considerations  
- May need to allow system extension in Security preferences
- Use Homebrew for command-line version: `brew install wireguard-tools`

### Linux Considerations
- Multiple connection methods available (wg-quick, NetworkManager)
- Easy automation with systemd
- Best performance on native Linux

### Mobile Considerations
- Battery optimization may affect connection
- Background app restrictions may disconnect VPN
- Some apps may bypass VPN (configure split-tunneling)

## Security Best Practices

1. **Unique Keys**: Each client should have unique key pairs
2. **Regular Rotation**: Rotate keys periodically
3. **Secure Storage**: Store private keys securely
4. **Access Review**: Regularly review active clients
5. **Monitoring**: Monitor connection logs for unusual activity
