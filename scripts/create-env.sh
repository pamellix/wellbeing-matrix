#!/usr/bin/env sh
set -eu

if [ -e .env ]; then
  echo ".env already exists; refusing to overwrite it." >&2
  exit 1
fi

random_hex() {
  bytes="$1"
  od -An -N "$bytes" -tx1 /dev/urandom | tr -d ' \n'
}

admin_password="$(random_hex 16)"

cat >.env <<EOF
APP_PORT=3000
APP_BASE_URL=http://localhost:3000
APP_SECRET=$(random_hex 32)

POSTGRES_DB=wellbeing
POSTGRES_USER=wellbeing
POSTGRES_PASSWORD=$(random_hex 24)

BOOTSTRAP_ADMIN_EMAIL=admin@example.com
BOOTSTRAP_ADMIN_PASSWORD=${admin_password}
BOOTSTRAP_ADMIN_NAME=Platform Admin
BOOTSTRAP_ADMIN_ROLE=superadmin
EOF

chmod 600 .env
echo "Created .env with generated secrets."
echo "Initial admin password: ${admin_password}"
echo "Store it securely; this script does not retain another copy."
