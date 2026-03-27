#!/bin/bash
#
# Commit message format checker
# Expected format: "type: :shortcode: description"
#   e.g. "feat: :sparkles: add login feature"
#

COMMIT_MSG_FILE="$1"
COMMIT_MSG=$(head -1 "$COMMIT_MSG_FILE")

# Allow merge commits and other auto-generated messages
if printf '%s' "$COMMIT_MSG" | grep -qE '^(Merge |Revert )'; then
  exit 0
fi

ERRORS=()

# --- Check 1: Unicode emoji ---
MAPPINGS=(
  "✨|:sparkles:"
  "🐛|:bug:"
  "🔨|:hammer:"
  "💄|:lipstick:"
  "✅|:white_check_mark:"
  "⚰️|:coffin:"
  "📚|:books:"
  "🔍|:mag:"
  "⚡|:zap:"
  "💚|:green_heart:"
  "📦|:package:"
  "⏪|:rewind:"
  "🔀|:twisted_rightwards_arrows:"
  "🚧|:construction:"
  "🧑‍💻|:technologist:"
  "🚀|:rocket:"
  "🔧|:wrench:"
  "👷|:construction_worker:"
)

FOUND_EMOJI=()
for mapping in "${MAPPINGS[@]}"; do
  emoji="${mapping%%|*}"
  shortcode="${mapping##*|}"
  if printf '%s' "$COMMIT_MSG" | grep -qF "$emoji"; then
    FOUND_EMOJI+=("    $emoji -> $shortcode")
  fi
done

if [ ${#FOUND_EMOJI[@]} -gt 0 ]; then
  ERRORS+=("Unicode emoji found. Use shortcode format instead:")
  for suggestion in "${FOUND_EMOJI[@]}"; do
    ERRORS+=("$suggestion")
  done
fi

# --- Check 2: Format must be "type: :shortcode: description" ---
VALID_TYPES="feat|fix|refactor|style|test|remove|docs|seo|perf|format|package|revert|merge|wip|dev|release|chore|ci"

if ! printf '%s' "$COMMIT_MSG" | grep -qE "^(${VALID_TYPES})(\\(.+\\))?: :[a-z_]+: .+"; then
  ERRORS+=("")
  ERRORS+=("Format must be: type: :shortcode: description")
  ERRORS+=("  e.g. feat: :sparkles: add login feature")
  ERRORS+=("  e.g. fix(auth): :bug: resolve token issue")
  ERRORS+=("")
  ERRORS+=("Valid types: feat, fix, refactor, style, test, remove, docs, seo,")
  ERRORS+=("  perf, format, package, revert, merge, wip, dev, release, chore, ci")
fi

# --- Output ---
if [ ${#ERRORS[@]} -gt 0 ]; then
  echo "ERROR: Invalid commit message format."
  echo "  Got: $COMMIT_MSG"
  echo ""
  for err in "${ERRORS[@]}"; do
    echo "  $err"
  done
  echo ""
  echo "  See: https://github.com/ikatyang/emoji-cheat-sheet"
  exit 1
fi

exit 0
