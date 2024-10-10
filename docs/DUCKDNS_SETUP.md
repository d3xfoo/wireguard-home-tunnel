# DuckDNS Dynamic DNS Integration Guide

This guide covers setting up DuckDNS for dynamic DNS updates, allowing your WireGuard VPN to work with changing public IP addresses.

## What is DuckDNS?

DuckDNS is a free dynamic DNS service that provides:
- **Free subdomains**: Get a `yourname.duckdns.org` domain
- **Automatic IP updates**: Keep your domain pointing to your current IP
- **Simple API**: Easy integration with scripts
- **IPv4 & IPv6 support**: Works with both IP versions

## DuckDNS Account Setup

### 1. Create Account
1. Visit [duckdns.org](https://www.duckdns.org/)
2. Sign in with Google, GitHub, Reddit, or Twitter
3. Choose a subdomain (e.g., `myhomevpn.duckdns.org`)
4. Note your **token** (keep this secure!)

### 2. Initial Domain Configuration
1. Add your subdomain in the DuckDNS dashboard
2. Set your current public IP (or leave blank for auto-detection)
3. Save the configuration

## Script Setup

### Basic Update Script
Create `/home/username/duckdns/duck.sh`:

```bash
#!/bin/bash

# DuckDNS Configuration
DOMAIN="your-domain"
TOKEN="your-token-here"
LOG_FILE="/home/username/duckdns/duck.log"

# Update DuckDNS with current IP
echo url="https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=" | curl -k -o "${LOG_FILE}" -K -

# Add timestamp to log
echo "$(date): DuckDNS update completed" >> "${LOG_FILE}"
```

### Enhanced Script with Error Handling
Create `/home/username/duckdns/duck_enhanced.sh`:

```bash
#!/bin/bash

# Configuration
DOMAIN="your-domain"
TOKEN="your-token-here"  
LOG_FILE="/home/username/duckdns/duck.log"
MAX_LOG_SIZE=10485760  # 10MB

# Function to log with timestamp
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" >> "${LOG_FILE}"
}

# Rotate log if too large
if [[ -f "${LOG_FILE}" && $(stat -f%z "${LOG_FILE}" 2>/dev/null || stat -c%s "${LOG_FILE}") -gt ${MAX_LOG_SIZE} ]]; then
    mv "${LOG_FILE}" "${LOG_FILE}.old"
    log_message "Log rotated"
fi

# Get current public IP
CURRENT_IP=$(curl -s ifconfig.me || curl -s icanhazip.com || curl -s ipinfo.io/ip)

if [[ -z "${CURRENT_IP}" ]]; then
    log_message "ERROR: Failed to get current IP address"
    exit 1
fi

log_message "Current IP: ${CURRENT_IP}"

# Update DuckDNS
RESPONSE=$(curl -s "https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=${CURRENT_IP}")

if [[ "${RESPONSE}" == "OK" ]]; then
    log_message "SUCCESS: DuckDNS updated successfully"
else
    log_message "ERROR: DuckDNS update failed - Response: ${RESPONSE}"
    exit 1
fi
```

## Secure Token Management

### Method 1: Environment Variables
```bash
# Add to ~/.bashrc or ~/.profile
export DUCKDNS_DOMAIN="your-domain"
export DUCKDNS_TOKEN="your-secure-token"

# Use in script
DOMAIN="${DUCKDNS_DOMAIN}"
TOKEN="${DUCKDNS_TOKEN}"
```

### Method 2: Separate Config File
Create `/home/username/duckdns/config`:
```bash
# DuckDNS Configuration - Keep secure!
DUCKDNS_DOMAIN="your-domain"
DUCKDNS_TOKEN="your-secure-token"
```

Set permissions:
```bash
chmod 600 /home/username/duckdns/config
```

Use in script:
```bash
#!/bin/bash
source /home/username/duckdns/config

DOMAIN="${DUCKDNS_DOMAIN}"
TOKEN="${DUCKDNS_TOKEN}"
```

### Method 3: Systemd Environment File
Create `/etc/systemd/system/duckdns.env`:
```
DUCKDNS_DOMAIN=your-domain
DUCKDNS_TOKEN=your-secure-token
```

## Automation Setup

### Method 1: Cron Job
```bash
# Edit crontab
crontab -e

# Add entry to update every 5 minutes
*/5 * * * * /home/username/duckdns/duck.sh >/dev/null 2>&1

# Or hourly (more reasonable for most setups)
0 * * * * /home/username/duckdns/duck.sh >/dev/null 2>&1
```

### Method 2: Systemd Timer (Recommended)
Create `/etc/systemd/system/duckdns.service`:
```ini
[Unit]
Description=DuckDNS IP Update
After=network.target

[Service]
Type=oneshot
User=username
ExecStart=/home/username/duckdns/duck.sh
EnvironmentFile=-/etc/systemd/system/duckdns.env
```

Create `/etc/systemd/system/duckdns.timer`:
```ini
[Unit]  
Description=Run DuckDNS update every 10 minutes
Requires=duckdns.service

[Timer]
OnCalendar=*:0/10
Persistent=true

[Install]
WantedBy=timers.target
```

Enable and start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable duckdns.timer
sudo systemctl start duckdns.timer
```

## Configuration Examples

### Your Project Configuration (Sanitized)
Original script structure from your project:
```bash
#!/bin/bash

# Note: Replace with your actual values
DOMAIN="your-vpn-domain"  # was: confvpnwg
TOKEN="YOUR_SECURE_TOKEN" # Replace with actual token

echo url="https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=" | curl -k -o ~/duckdns/duck.log -K -
```

### Router Integration
Some routers support DuckDNS directly:
```bash
# DD-WRT / OpenWrt example
curl "https://www.duckdns.org/update?domains=YOUR_DOMAIN&token=YOUR_TOKEN&ip="
```

## Monitoring and Verification

### Check Update Status
```bash
# View recent updates
tail -f /home/username/duckdns/duck.log

# Check if domain resolves correctly
nslookup your-domain.duckdns.org

# Verify IP matches
curl ifconfig.me
```

### Test Script Manually
```bash
# Make script executable
chmod +x /home/username/duckdns/duck.sh

# Run manually
/home/username/duckdns/duck.sh

# Check log output
cat /home/username/duckdns/duck.log
```

### Monitor with systemd
```bash
# Check timer status
sudo systemctl status duckdns.timer

# View logs
sudo journalctl -u duckdns.service -f
```

## Troubleshooting

### Common Issues

**"KO" Response:**
- Check domain name spelling
- Verify token is correct
- Ensure domain exists in DuckDNS account

**Script Not Running:**
- Check file permissions (`chmod +x script.sh`)
- Verify cron service is running
- Check script path in cron entry

**IP Not Updating:**
- Verify internet connectivity
- Check if behind multiple NAT layers
- Try manual IP specification

### Debug Commands
```bash
# Test DuckDNS API directly
curl "https://www.duckdns.org/update?domains=YOUR_DOMAIN&token=YOUR_TOKEN&verbose=true"

# Check current IP services
curl ifconfig.me
curl icanhazip.com  
curl ipinfo.io/ip

# DNS propagation test
dig your-domain.duckdns.org
```

## Security Best Practices

### 1. Token Protection
- **Never commit tokens to version control**
- **Use environment variables or config files**
- **Set restrictive file permissions (600)**
- **Rotate tokens periodically**

### 2. Script Security  
```bash
# Set proper permissions
chmod 700 /home/username/duckdns/
chmod 600 /home/username/duckdns/duck.sh
chmod 600 /home/username/duckdns/config

# Run as non-root user
# Avoid storing tokens in command history
```

### 3. Network Security
- **Use HTTPS for all API calls**
- **Consider firewall rules for outbound connections**
- **Monitor update frequency (don't spam DuckDNS)**

## Monitoring and Alerts

### Log Analysis
```bash
# Count successful updates
grep "SUCCESS" /home/username/duckdns/duck.log | wc -l

# Recent failures
grep "ERROR" /home/username/duckdns/duck.log | tail -5

# IP change history
grep "Current IP" /home/username/duckdns/duck.log | tail -10
```

### Email Notifications (Optional)
Add to script for failure alerts:
```bash
if [[ "${RESPONSE}" != "OK" ]]; then
    echo "DuckDNS update failed: ${RESPONSE}" | mail -s "DuckDNS Alert" admin@yourdomain.com
fi
```

## Backup and Recovery

### Backup Configuration
```bash
# Backup DuckDNS configuration
cp /home/username/duckdns/config /home/username/backup/duckdns_config_$(date +%Y%m%d)
```

### Recovery Steps
1. **Re-register domain** at duckdns.org if lost
2. **Update WireGuard configs** with new domain
3. **Restart WireGuard** service on server
4. **Update client configs** with new endpoint

## Integration with WireGuard

### Server Configuration Update
After setting up DuckDNS, ensure your WireGuard clients point to your domain:

```ini
[Peer]
# Use your DuckDNS domain
Endpoint = your-domain.duckdns.org:51820
```

### Restart Services After IP Change
Optional script to restart WireGuard after IP changes:
```bash
#!/bin/bash

OLD_IP=$(cat /tmp/last_ip 2>/dev/null || echo "")
NEW_IP=$(curl -s ifconfig.me)

if [[ "${OLD_IP}" != "${NEW_IP}" ]]; then
    echo "${NEW_IP}" > /tmp/last_ip
    
    # Update DuckDNS
    /home/username/duckdns/duck.sh
    
    # Optional: Restart WireGuard (usually not needed)
    # sudo systemctl restart wg-quick@wg0
fi
```

## Advanced Configuration

### IPv6 Support
```bash
# Update both IPv4 and IPv6
curl "https://www.duckdns.org/update?domains=YOUR_DOMAIN&token=YOUR_TOKEN&ipv6=auto"
```

### Multiple Domains
```bash
# Update multiple domains
DOMAINS="domain1,domain2,domain3"
curl "https://www.duckdns.org/update?domains=${DOMAINS}&token=${TOKEN}&ip="
```

### Custom IP Source
```bash
# Use specific IP instead of auto-detection  
CUSTOM_IP="123.456.789.012"
curl "https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=${CUSTOM_IP}"
```
