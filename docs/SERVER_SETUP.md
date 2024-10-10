# WireGuard Server Setup Guide

This guide covers the complete setup of a WireGuard VPN server on a Linux system.

## Server Requirements

- Ubuntu 20.04+ or Debian 10+ (recommended)
- Public IP address or port forwarding configured
- Root or sudo access
- At least 1GB RAM and 10GB storage

## 🔧 Installation

### 1. Update System
```bash
sudo apt update && sudo apt upgrade -y
```

### 2. Install WireGuard
```bash
# Ubuntu/Debian
sudo apt install wireguard wireguard-tools -y

# Enable IP forwarding
echo 'net.ipv4.ip_forward=1' | sudo tee -a /etc/sysctl.conf
sudo sysctl -p
```

### 3. Generate Server Keys
```bash
# Navigate to WireGuard directory
cd /etc/wireguard/

# Generate server private key
sudo wg genkey | sudo tee server_private.key

# Generate server public key from private key  
sudo cat server_private.key | wg pubkey | sudo tee server_public.key

# Set proper permissions
sudo chmod 600 server_private.key
sudo chmod 644 server_public.key
```

## Server Configuration

### Create Server Config File
Create `/etc/wireguard/wg0.conf`:

```ini
[Interface]
# Server's private key (replace with your generated key)
PrivateKey = SERVER_PRIVATE_KEY_HERE

# VPN subnet
Address = 10.10.0.1/24

# Listen port
ListenPort = 51820

# Post-up and Post-down scripts for iptables rules
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

# Client configuration
[Peer]
# Client's public key (replace with client's public key)
PublicKey = CLIENT_PUBLIC_KEY_HERE
# IP address assigned to this client
AllowedIPs = 10.10.0.2/32
```

### Example Configuration (Using Project Keys)
```ini
[Interface]
# Server private key from your project
PrivateKey = cElOFVmHpa+3/+y6O64bKN7TwIVO1T7FmGR87Qvd5UI=
Address = 10.10.0.1/24
ListenPort = 51820
PostUp = iptables -A FORWARD -i %i -j ACCEPT; iptables -A FORWARD -o %i -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -j ACCEPT; iptables -D FORWARD -o %i -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

[Peer]
# Client public key from your project
PublicKey = CLIENT_PUBLIC_KEY_HERE
AllowedIPs = 10.10.0.2/32
```

## Firewall Configuration

### UFW (Recommended)
```bash
# Allow SSH (important - don't lock yourself out!)
sudo ufw allow ssh

# Allow WireGuard port
sudo ufw allow 51820/udp

# Enable UFW
sudo ufw --force enable
```

### iptables (Alternative)
```bash
# Allow WireGuard port
sudo iptables -A INPUT -p udp --dport 51820 -j ACCEPT

# Save rules (Ubuntu/Debian)
sudo iptables-save | sudo tee /etc/iptables/rules.v4
```

## Start WireGuard Service

```bash
# Enable and start WireGuard
sudo systemctl enable wg-quick@wg0
sudo systemctl start wg-quick@wg0

# Check status
sudo systemctl status wg-quick@wg0

# Check interface
sudo wg show
```

## Network Configuration

### Router Port Forwarding
If your server is behind NAT, configure port forwarding:
- **External Port**: 51820 (UDP)
- **Internal Port**: 51820 (UDP)  
- **Internal IP**: Your server's local IP

### Dynamic DNS Setup
If you don't have a static IP, set up dynamic DNS (see [DuckDNS Setup Guide](DUCKDNS_SETUP.md)).

## Verification

### Check WireGuard Status
```bash
# Show interface status
sudo wg show

# Check if interface is up
ip addr show wg0

# Check routing
ip route show
```

### Test Connectivity
```bash
# Ping VPN subnet
ping 10.10.0.1

# Check listening ports
sudo netstat -ulnp | grep 51820
```

## Security Best Practices

1. **Regular Updates**: Keep system and WireGuard updated
2. **Key Management**: Rotate keys periodically
3. **Log Monitoring**: Monitor `/var/log/syslog` for WireGuard events
4. **Backup**: Backup configuration and keys securely
5. **Access Control**: Limit server access to necessary users only

## Monitoring

### View Logs
```bash
# System logs
sudo journalctl -u wg-quick@wg0 -f

# WireGuard status
sudo wg show wg0

# Connection statistics
sudo wg show wg0 transfer
```

## Troubleshooting

### Common Issues

**Service won't start:**
```bash
# Check configuration syntax
sudo wg-quick up wg0

# Check for conflicting services
sudo systemctl list-units --type=service --state=active | grep wg
```

**No internet access:**
- Verify IP forwarding is enabled
- Check iptables rules
- Verify network interface in PostUp/PostDown scripts

**Can't connect:**
- Verify port 51820 is open
- Check server public IP/domain
- Verify client configuration matches server

## Additional Resources

- [WireGuard Official Documentation](https://www.wireguard.com/)
- [Ubuntu WireGuard Guide](https://ubuntu.com/server/docs/wireguard-vpn)
- [DigitalOcean WireGuard Tutorial](https://www.digitalocean.com/community/tutorials/how-to-set-up-wireguard-on-ubuntu-20-04)
