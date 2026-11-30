#!/usr/bin/env bash
# submodule-check.sh — K3 of every submodule,
# before and after an init that may be refused.
# prints JSONL; never pushes; T (env) = optional
# token for private siblings; exit 0 unless jq
# itself fails.
set -euo pipefail
h="$(cd "$(dirname "$0")" && pwd)"
if [ -n "${T:-}" ]; then
        b="https://x-access-token:$T@github.com/"
        git config --global \
                "url.$b.insteadOf" \
                "https://github.com/"
fi
st() {
        git submodule status --recursive \
        | jq -Rsc -f "$h/submodule.NOT.jq" \
        | jq -c --arg at "$1" '. + {at: $at}'
}
st before
if git submodule update --init --recursive \
        >init.log 2>&1; then
        echo '{"init":"T"}'
else
        echo '{"init":"U","why":"refused"}'
        tail -3 init.log >&2
fi
st after
