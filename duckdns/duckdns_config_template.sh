# DuckDNS Configuration Template
# Copy this to duckdns_config.sh and fill in your actual values
# Then run: source duckdns_config.sh before running the update script

# Your DuckDNS domain (without .duckdns.org)
export DUCKDNS_DOMAIN="your-domain"

# Your DuckDNS token (get this from duckdns.org after logging in)
export DUCKDNS_TOKEN="your-secure-token-here"

# Note: After creating this file, secure it with:
# chmod 600 duckdns_config.sh
#
# Then use it with:
# source duckdns_config.sh && ./duck_secure.sh