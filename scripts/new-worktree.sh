#!/usr/bin/env bash
# Make a feature worktree that can run `npx vercel dev` at once: branch + folder,
# a node_modules symlink, and a copy of the Vercel link. The dev env lives in
# .vercel/.env.development.local, so the .vercel copy carries it.
#
#   scripts/new-worktree.sh <name> [base-ref]   new branch + folder beside the main checkout
#     falling-bananas    -> feature/falling-bananas in ../web_bananaRodeo-falling-bananas
#     fix/auth-redirect  -> fix/auth-redirect      in ../web_bananaRodeo-auth-redirect
#     base-ref defaults to origin/main
#   scripts/new-worktree.sh --setup <dir>        only link and copy, into a worktree
#                                                something else made (e.g. a Paseo
#                                                worktree.setup hook: --setup "$PASEO_WORKTREE_PATH")
#
# The main checkout is found from git (the parent of the shared .git), so this
# works from any worktree, wherever it lives. Ported from Web Kit v2.2.
set -euo pipefail

COMMON="$(git rev-parse --path-format=absolute --git-common-dir)"
MAIN="$(dirname "$COMMON")"   # the primary checkout: source of node_modules and .vercel

if [ "${1:-}" = "--setup" ]; then
    DIR="${2:?usage: scripts/new-worktree.sh --setup <worktree-dir>}"
    DIR="$(cd "$DIR" && pwd)"
    BRANCH="$(git -C "$DIR" branch --show-current)"
else
    NAME="${1:?usage: scripts/new-worktree.sh <name> [base-ref] | --setup <dir>}"
    BASE="${2:-origin/main}"
    case "$NAME" in
        feature/*|fix/*|chore/*) BRANCH="$NAME" ;;
        */*) echo "error: unknown branch prefix '${NAME%%/*}' (use feature/, fix/ or chore/)" >&2; exit 1 ;;
        *) BRANCH="feature/$NAME" ;;
    esac
    DIR="$(dirname "$MAIN")/$(basename "$MAIN")-${BRANCH#*/}"
    [ -e "$DIR" ] && { echo "error: $DIR already exists" >&2; exit 1; }
    if git -C "$MAIN" remote get-url origin >/dev/null 2>&1; then git -C "$MAIN" fetch origin; fi
    git -C "$MAIN" worktree add -b "$BRANCH" "$DIR" "$BASE"
fi

[ "$DIR" = "$MAIN" ] && { echo "error: $DIR is the main checkout" >&2; exit 1; }

# node_modules: a symlink into the main checkout's install. .gitignore's
# `node_modules/` matches directories only, so keep the symlink out of git
# through the shared exclude file.
if [ -d "$MAIN/node_modules" ]; then
    [ -e "$DIR/node_modules" ] || ln -s "$MAIN/node_modules" "$DIR/node_modules"
    grep -qx "node_modules" "$COMMON/info/exclude" 2>/dev/null || echo "node_modules" >> "$COMMON/info/exclude"
else
    echo "warn: $MAIN/node_modules missing - run 'npm install' in the main checkout first" >&2
fi

# Vercel link + dev env (.vercel/.env.development.local): a copy, not a symlink.
# vercel writes build cache into .vercel/, and concurrent dev servers shouldn't share it.
if [ -d "$MAIN/.vercel" ]; then
    [ -e "$DIR/.vercel" ] || cp -R "$MAIN/.vercel" "$DIR/.vercel"
else
    echo "warn: $MAIN/.vercel missing - run 'npx vercel link' in the worktree before 'vercel dev'" >&2
fi

echo
echo "Worktree ready: $DIR  (branch ${BRANCH:-detached})"
echo "  cd $DIR && npm run dev:check    # second dev server at once: npx vercel dev --listen 3001"
