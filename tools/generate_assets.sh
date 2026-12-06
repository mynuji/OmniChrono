#!/bin/zsh
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CACHE_DIR="${TMPDIR:-/tmp}/swift-cache-$(id -u)"
mkdir -p "$CACHE_DIR"
chmod 700 "$CACHE_DIR"
cd "$PROJECT_DIR"
CLANG_MODULE_CACHE_PATH="$CACHE_DIR" TMPDIR="$CACHE_DIR" swift -module-cache-path "$CACHE_DIR" tools/generate_assets.swift
