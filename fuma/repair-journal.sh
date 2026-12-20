#!/bin/bash
set -euo pipefail
exec bash "$(dirname "$0")/исправить-журнал.sh" --english "$@"
