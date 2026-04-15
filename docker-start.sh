#!/bin/bash
set -e

PORT="${PORT:-8080}"

# Remove this line if it exists - it's causing the duplicate module error
# a2enmod mpm_prefork

# Just do this simple configuration
echo "Listen ${PORT}" > /etc/apache2/ports.conf

# Disable any duplicate module loading
a2dismod mpm_event mpm_worker 2>/dev/null || true

echo "Starting Apache on port ${PORT}..."
exec apache2-foreground