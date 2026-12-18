#!/usr/bin/env bash
set -euo pipefail

sudo DEBIAN_FRONTEND=noninteractive apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y postgresql postgresql-contrib
sudo service postgresql start

if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='ubuntu'" | grep -q 1; then
  sudo -u postgres createuser -s ubuntu
fi
if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='lifeplan'" | grep -q 1; then
  sudo -u postgres createdb -O ubuntu lifeplan
fi

hba="$(ls /etc/postgresql/*/main/pg_hba.conf | head -1)"
if ! sudo grep -Eq 'lifeplan[[:space:]]+ubuntu[[:space:]]+127\.0\.0\.1/32[[:space:]]+trust' "$hba"; then
  sudo sed -i '/^host[[:space:]]\+all[[:space:]]\+all[[:space:]]\+127\.0\.0\.1\/32/i host    lifeplan        ubuntu          127.0.0.1/32            trust' "$hba"
  sudo service postgresql reload
fi

export DATABASE_URL="postgresql://ubuntu@127.0.0.1:5432/lifeplan"
export DATABASE_DIRECT_URL="$DATABASE_URL"

cd lifeplan
npm ci
npx prisma db push --accept-data-loss
node prisma/seed.js
