# WireGuard VPN Troubleshooting Guide

This comprehensive guide covers common issues, debugging techniques, and solutions for WireGuard VPN problems.

## Quick Diagnostics

### Essential Commands
```bash
# Check WireGuard interface status
sudo wg show

# View interface configuration  
sudo wg show wg0

# Check if interface is up
ip addr show wg0

# View routing table
ip route show

# Check listening ports
sudo netstat -ulnp | grep 51820

# Service status
sudo systemctl status wg-quick@wg0
```

### Connection Test Sequence
1. **Ping VPN gateway**: `ping 10.10.0.1`
2. **Test DNS**: `nslookup google.com`
3. **Check external IP**: `curl ifconfig.me`
4. **Test internet**: `ping 8.8.8.8`

## Common Connection Issues

### 1. Can't Connect to Server

**Symptoms:**
- Client shows "connecting" but never connects
- No handshake in server logs
- Connection timeout

**Diagnosis:**
```bash
# On server - check if WireGuard is listening
sudo netstat -ulnp | grep 51820

# Check firewall
sudo ufw status

# Test port accessibility from client
telnet your-server.duckdns.org 51820
```

**Solutions:**

**Firewall Issues:**
```bash
# Open WireGuard port
sudo ufw allow 51820/udp

# For iptables
sudo iptables -A INPUT -p udp --dport 51820 -j ACCEPT
```

**Service Not Running:**
```bash
# Start WireGuard service
sudo systemctl start wg-quick@wg0
sudo systemctl enable wg-quick@wg0

# Check for errors
sudo journalctl -u wg-quick@wg0 -f
```

**Router/NAT Issues:**
- Configure port forwarding (UDP 51820)
- Check if server is behind multiple NAT layers
- Verify router firewall settings

### 2. Connects But No Internet

**Symptoms:**
- Can ping VPN gateway (10.10.0.1)
- Can't reach internet sites
- DNS resolution fails

**Diagnosis:**
```bash
# Check routing
ip route show

# Test DNS manually
nslookup google.com 8.8.8.8

# Check if traffic is routing through VPN
curl ifconfig.me
```

**Solutions:**

**IP Forwarding Not Enabled:**
```bash
# Enable IP forwarding
sudo sysctl net.ipv4.ip_forward=1

# Make permanent
echo 'net.ipv4.ip_forward=1' | sudo tee -a /etc/sysctl.conf
```

**Missing iptables Rules:**
```bash
# Add masquerading rule (replace eth0 with your interface)
sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
sudo iptables -A FORWARD -i wg0 -j ACCEPT
sudo iptables -A FORWARD -o wg0 -j ACCEPT

# Save rules
sudo iptables-save | sudo tee /etc/iptables/rules.v4
```

**DNS Issues:**
- Try different DNS servers in client config
- Check if DNS requests are blocked
- Verify DNS server accessibility

### 3. Slow Performance

**Symptoms:**
- Connection works but very slow
- High latency
- Timeouts on large downloads

**Diagnosis:**
```bash
# Speed test
curl -s https://raw.githubusercontent.com/sivel/speedtest-cli/master/speedtest.py | python3

# Check MTU
ping -M do -s 1472 8.8.8.8

# Monitor bandwidth
sudo iftop -i wg0
```

**Solutions:**

**MTU Optimization:**
```ini
# In client config
[Interface]
MTU = 1280

# Or on server
[Interface]
MTU = 1420
```

**Adjust PersistentKeepalive:**
```ini
# In client config - try different values
PersistentKeepalive = 15
# or
PersistentKeepalive = 30
```

### 4. Intermittent Disconnections

**Symptoms:**
- Connection drops randomly
- Works for a while then stops
- Mobile devices disconnect frequently

**Solutions:**

**Power Management (Mobile):**
- Disable battery optimization for WireGuard app
- Enable "Always-on VPN" if available

**Network Changes:**
```ini
# Increase keepalive frequency
PersistentKeepalive = 15
```

**Router Issues:**
- Update router firmware
- Check for connection tracking limits
- Disable SPI firewall if present

## Server-Side Issues

### 1. Service Won't Start

**Check Configuration:**
```bash
# Test configuration syntax
sudo wg-quick up wg0

# Check for syntax errors
sudo wg show wg0 2>&1
```

**Common Config Errors:**
```ini
# Wrong: Missing equals sign
PrivateKey cElOFVmHpa+3/+y6O64bKN7TwIVO1T7FmGR87Qvd5UI=

# Correct:
PrivateKey = cElOFVmHpa+3/+y6O64bKN7TwIVO1T7FmGR87Qvd5UI=
```

**Permission Issues:**
```bash
# Fix permissions
sudo chmod 600 /etc/wireguard/wg0.conf
sudo chown root:root /etc/wireguard/wg0.conf
```

### 2. Key Generation Problems

**Generate New Keys:**
```bash
# Generate server keys
cd /etc/wireguard/
sudo wg genkey | sudo tee server_private.key
sudo cat server_private.key | wg pubkey | sudo tee server_public.key

# Generate client keys
sudo wg genkey | sudo tee client_private.key  
sudo cat client_private.key | wg pubkey | sudo tee client_public.key
```

**Key Validation:**
```bash
# Verify key format (should be 44 characters)
wc -c < server_private.key  # Should output 45 (44 + newline)
```

### 3. Multi-Client Issues

**IP Conflicts:**
```ini
# Ensure unique IPs for each client
[Peer]  # Client 1
AllowedIPs = 10.10.0.2/32

[Peer]  # Client 2  
AllowedIPs = 10.10.0.3/32
```

**Reload Configuration:**
```bash
# Restart service after adding clients
sudo systemctl restart wg-quick@wg0

# Or reload without restart
sudo wg syncconf wg0 <(wg-quick strip wg0)
```

## 📱 Client-Side Issues

### 1. Android/iOS Specific

**Battery Optimization:**
- Disable battery optimization for WireGuard app
- Add WireGuard to "never sleeping apps" list

**VPN Kill Switch:**
- Enable "Block connections without VPN" on Android
- Use "On Demand" rules on iOS

**Network Detection:**
```ini
# For mobile networks with strict NAT
PersistentKeepalive = 20
```

### 2. Windows Specific

**Administrator Rights:**
- Run WireGuard as Administrator for initial setup
- Check Windows Firewall exceptions

**Service Issues:**
```cmd
# Restart WireGuard service
net stop wireguard
net start wireguard
```

**DNS Issues:**
- Disable "Smart Multi-Homed Name Resolution"
- Clear DNS cache: `ipconfig /flushdns`

### 3. Linux Client Issues

**NetworkManager Conflicts:**
```bash
# Disable NetworkManager for WireGuard interface
echo '[keyfile]
unmanaged-devices=interface-name:wg0' | sudo tee /etc/NetworkManager/conf.d/unmanaged.conf

sudo systemctl restart NetworkManager
```

**Systemd-resolved Issues:**
```bash
# Check if systemd-resolved is interfering
sudo systemctl status systemd-resolved

# Temporary workaround
sudo systemctl stop systemd-resolved
```

## Network-Specific Issues

### 1. Behind Multiple NATs

**Symptoms:**
- Works on some networks but not others
- Corporate/hotel networks fail

**Solutions:**
- Use different port (try 443, 53, or 80)
- Enable UPnP on router if available
- Consider TCP tunneling (OpenVPN over TCP)

### 2. DuckDNS Issues

**Domain Not Resolving:**
```bash
# Test domain resolution
nslookup your-domain.duckdns.org

# Check DuckDNS logs
cat ~/duckdns/duck.log

# Manual update test
curl "https://www.duckdns.org/update?domains=YOUR_DOMAIN&token=YOUR_TOKEN&verbose=true"
```

**IP Update Failures:**
```bash
# Check current IP
curl ifconfig.me

# Verify token and domain
# Check DuckDNS website for account status
```

### 3. IPv6 Issues

**Disable IPv6 if Problematic:**
```ini
# In client config, use only IPv4
AllowedIPs = 0.0.0.0/0

# Instead of both IPv4 and IPv6
# AllowedIPs = 0.0.0.0/0, ::/0
```

## Advanced Debugging

### 1. Packet Capture

**Server Side:**
```bash
# Capture WireGuard traffic
sudo tcpdump -i any port 51820 -v

# Capture decrypted traffic on WireGuard interface
sudo tcpdump -i wg0 -v
```

**Client Side:**
```bash
# Monitor WireGuard interface
sudo tcpdump -i wg0 icmp
```

### 2. Detailed Logging

**Enable WireGuard Debugging:**
```bash
# Increase log level
echo module wireguard +p | sudo tee /sys/kernel/debug/dynamic_debug/control

# View kernel logs
sudo dmesg | grep wireguard
```

**systemd Logging:**
```bash
# Increase log verbosity
sudo journalctl -u wg-quick@wg0 -f --no-pager

# View boot logs
sudo journalctl -b | grep wireguard
```

### 3. Performance Analysis

**Bandwidth Testing:**
```bash
# Server to client test
iperf3 -s  # On server

iperf3 -c 10.10.0.1  # On client
```

**Latency Analysis:**
```bash
# MTU discovery
ping -M do -s 1472 10.10.0.1

# Traceroute through VPN
traceroute 8.8.8.8
```

## Configuration Validation

### 1. Server Config Checklist

```bash
# Verify server configuration
sudo wg show wg0

# Check PostUp/PostDown scripts work
sudo wg-quick up wg0
sudo wg-quick down wg0
```

**Common Server Config Issues:**
- Wrong network interface in PostUp/PostDown
- Missing IP forwarding
- Incorrect subnet configuration
- Firewall blocking traffic

### 2. Client Config Checklist

**Validate Client Config:**
```ini
[Interface]
# Must match client's private key
PrivateKey = CLIENT_PRIVATE_KEY_HERE
# Must be in server's subnet, unique IP
Address = 10.10.0.2/24  
# Working DNS servers
DNS = 1.1.1.1

[Peer]
# Must match server's public key
PublicKey = SERVER_PUBLIC_KEY_HERE
# Must match server's domain/IP and port
Endpoint = your-domain.duckdns.org:51820
# Configure based on routing needs
AllowedIPs = 0.0.0.0/0
# Adjust based on network
PersistentKeepalive = 25
```

## Emergency Recovery

### 1. Server Recovery

**If Server Becomes Unreachable:**
```bash
# Via console/SSH from different network
sudo wg-quick down wg0
sudo systemctl stop wg-quick@wg0

# Check what went wrong
sudo journalctl -u wg-quick@wg0 --no-pager

# Restore from backup
sudo cp /etc/wireguard/wg0.conf.backup /etc/wireguard/wg0.conf
```

### 2. Client Recovery

**Reset Client Configuration:**
1. Remove tunnel from WireGuard client
2. Re-import working configuration
3. Check endpoint domain resolution
4. Verify server is accessible

### 3. Network Recovery

**If VPN Breaks Internet Access:**
```bash
# Emergency disconnect (Linux)
sudo wg-quick down wg0

# Windows: Disable tunnel in WireGuard GUI
# Mobile: Toggle VPN off in app
```

## Useful Resources

### Log Locations
- **Linux Server**: `/var/log/syslog`, `journalctl -u wg-quick@wg0`
- **Windows Client**: Windows Event Viewer
- **macOS Client**: Console app, filter for WireGuard
- **Mobile**: App-specific logs (if available)

### Testing Tools
```bash
# Network testing
ping, traceroute, mtr, iperf3

# DNS testing  
nslookup, dig, host

# Port testing
telnet, nc (netcat), nmap

# Speed testing
speedtest-cli, fast.com
```

### Recovery Commands Summary
```bash
# Quick server reset
sudo systemctl restart wg-quick@wg0

# Quick client reset (Linux)
sudo wg-quick down client && sudo wg-quick up client

# Emergency network restore
sudo systemctl restart networking
```

Remember: Always keep a backup method to access your server (like SSH from a different network) in case VPN configuration changes lock you out!
