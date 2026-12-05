#!/usr/bin/env bash
# Validates the configuration with Home Assistant's own checker, in the same image that
# docker-compose.yml runs, using secrets.yaml.example for the secrets. Run by the shared
# pipeline (custom-checks); works on a copy of the committed files.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
image=$(sed -nE 's/^[[:space:]]*image:[[:space:]]*(ghcr\.io\/home-assistant\/home-assistant:[^[:space:]]+).*/\1/p' docker-compose.yml | head -n1)
config=$(mktemp -d)
git archive --format=tar HEAD | tar -x -C "$config"
cp secrets.yaml.example "$config/secrets.yaml"
mkdir -p "$config/themes"
docker run --rm -v "$config:/config" "${image:-ghcr.io/home-assistant/home-assistant:stable}" \
  python -m homeassistant --script check_config --config /config
