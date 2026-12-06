#!/bin/zsh
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"
CLANG_MODULE_CACHE_PATH=/tmp/swift-cache TMPDIR=/tmp swift -module-cache-path /tmp/swift-cache tools/generate_assets.swift
