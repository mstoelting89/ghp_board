#!/bin/bash
# Baut die Webseite und kopiert sie auf den VPS (/var/www/html/dist).
# Der vorherige Stand bleibt als dist_old erhalten.
set -euo pipefail

FRONTEND_DIR="$(cd "$(dirname "$0")/../frontend" && pwd)"

echo "*****************************"
echo "***** Start Live Deploy *****"
echo "*****************************"

echo "***** build frontend *****"
cd "$FRONTEND_DIR" && npm ci && npm run build
ssh ionos-vps "cd /var/www/html && rm -rf dist_old && mv dist dist_old"
scp -r "$FRONTEND_DIR/dist" ionos-vps:/var/www/html/
echo "***** build frontend successful *****"
