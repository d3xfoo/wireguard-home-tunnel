#!/bin/bash

# DuckDNS Update Script - Secure Version
# Original domain: confvpnwg (note: this differs from endpoint domain in client config)
# 
# SECURITY: Replace with your actual values and protect this file!
# chmod 600 duck.sh to secure this file

DOMAIN="your-domain"  # Replace with your actual DuckDNS domain
TOKEN="YOUR_SECURE_TOKEN_HERE"  # Replace with your actual DuckDNS token
LOG_FILE="~/duckdns/duck.log"

# Update DuckDNS with current public IP
echo url="https://www.duckdns.org/update?domains=${DOMAIN}&token=${TOKEN}&ip=" | curl -k -o "${LOG_FILE}" -K -

# Add timestamp to log for better tracking
echo "$(date): DuckDNS update completed" >> "${LOG_FILE}"

# Note: Original script had domain mismatch:
# - DuckDNS script updates: confvpnwg.duckdns.org  
# - Client config points to: wgconfvpn.duckdns.org
# Make sure these match for proper functionality!


