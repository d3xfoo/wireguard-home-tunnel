# Enhanced DuckDNS Script - Production Ready
# This is an improved version with better security and error handling

#!/bin/bash

# Configuration - Use environment variables or separate config file for security
DOMAIN="${DUCKDNS_DOMAIN:-your-domain}"
TOKEN="${DUCKDNS_TOKEN:-YOUR_SECURE_TOKEN_HERE}"
LOG_FILE="${HOME}/duckdns/duck.log"
MAX_LOG_SIZE=1048576  # 1MB

# Create log directory if it doesn't exist
mkdir -p "${HOME}/duckdns"

# Function to log with timestamp
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" | tee -a "${LOG_FILE}"
}

# Rotate log if too large
if [[ -f "${LOG_FILE}" && $(stat -c%s "${LOG_FILE}" 2>/dev/null) -gt ${MAX_LOG_SIZE} ]]; then
    mv "${LOG_FILE}" "${LOG_FILE}.old"
    log_message "Log rotated due to size"
fi

# Validate configuration
if [[ "${DOMAIN}" == "your-domain" || "${TOKEN}" == "YOUR_SECURE_TOKEN_HERE" ]]; then
    log_message "ERROR: Please configure DOMAIN and TOKEN before running"
    exit 1
fi

# Get current public IP
CURRENT_IP=$(curl -s --max-time 10 ifconfig.me || curl -s --max-time 10 icanhazip.com)

if [[ -z "${CURRENT_IP}" ]]; then
    log_message "ERROR: Failed to determine current public IP"
    exit 1
fi

log_message "Updating DuckDNS - Domain: ${DOMAIN}, IP: ${CURRENT_IP}"

# Update DuckDNS
RESPONSE=$(curl -s --max-time 30 "https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=${CURRENT_IP}")

if [[ "${RESPONSE}" == "OK" ]]; then
    log_message "SUCCESS: DuckDNS updated successfully"
    exit 0
else
    log_message "ERROR: DuckDNS update failed - Response: ${RESPONSE}"
    exit 1
fi