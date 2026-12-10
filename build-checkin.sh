#!/bin/bash
#
# Non-interactive build & OBS check-in for cranix-java.
# Based on build.sh, but:
#   * no prompts / no vi / no xterm
#   * refuses to build unless the repo is clean and pushed
#   * writes HEAD's uuid and its changes into cranix-java.changes
#
set -euo pipefail

REPO="$HOME/OSC/home:pvarkoly:CRANIX/cranix-java"
CHANGES="$REPO/cranix-java.changes"
TARBALL="$REPO/cranix-java.tar.bz2"
AUTHOR="Peter Varkoly <pvarkoly@cephalix.eu>"

export JAVA_HOME="/usr/lib64/jvm/java-21-openjdk-21/"
export PATH="$JAVA_HOME/bin:$PATH"

# --- must run from the cranix-java root -------------------------------------
if [ ! -f pom.xml ] || [ ! -d src/main/java/de/cranix ]; then
    echo "ERROR: run this from the cranix-java root." >&2
    exit 1
fi
if [ ! -d "$REPO/.osc" ]; then
    echo "ERROR: OBS working copy not found at $REPO." >&2
    exit 1
fi

# --- check: everything committed and pushed --------------------------------
if [ -n "$(git status --porcelain)" ]; then
    echo "ERROR: uncommitted changes; commit or discard them first." >&2
    git status --short >&2
    exit 1
fi
git fetch --quiet origin
UPSTREAM=$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}')
LOCAL=$(git rev-parse '@')
REMOTE=$(git rev-parse '@{u}')
if [ "$LOCAL" != "$REMOTE" ]; then
    echo "ERROR: HEAD is not in sync with $UPSTREAM ($LOCAL vs $REMOTE)." >&2
    exit 1
fi
echo "OK: clean tree, HEAD $(git rev-parse --short HEAD) pushed to $UPSTREAM."
HEAD_UUID="$LOCAL"

# --- build -------------------------------------------------------------------
mvn clean package install
VERSION=$(mvn -q -DforceStdout help:evaluate -Dexpression=project.version)
JAR="target/cranix-${VERSION}.jar"
if [ ! -f "$JAR" ]; then
    echo "ERROR: expected build artifact $JAR not found." >&2
    exit 1
fi
echo "Built $JAR"

# --- package -----------------------------------------------------------------
if [ -e cranix-java ]; then
    rm -r cranix-java
fi
mkdir -p cranix-java/lib
cp "$JAR" cranix-java/lib/cranix.jar
chmod 644 cranix-java/lib/*
rsync -a data/ cranix-java/data/
mkdir -p cranix-java/data/updates/
rsync -a bin/  cranix-java/bin/
rsync -a conf/ cranix-java/conf/

# regenerate the role / ACL inserts and the adapt-roles update script
HERE=$( pwd )
cd src/main/java/de/cranix/api/resources/
FR=$(mktemp)
./find-roles.pl "${HERE}/cranix-java/data/school-inserts.sql" "${HERE}/cranix-java/data/business-inserts.sql" > "${FR}"
cat "${FR}" >> "${HERE}/cranix-java/data/school-inserts.sql"
cat "${FR}" >> "${HERE}/cranix-java/data/business-inserts.sql"
rm -f "${FR}"
./adapt-roles.pl > "${HERE}/cranix-java/data/updates/adapt-roles.sh"
chmod 755 "${HERE}/cranix-java/data/updates/adapt-roles.sh"
cd "${HERE}"

tar cjf "$TARBALL" cranix-java
echo "Wrote $TARBALL"

# --- refresh OBS working copy ------------------------------------------------
( cd "$REPO" && osc up )

# --- changelog entry ---------------------------------------------------------
LAST_UUID=$(grep -m1 -oE '^- [0-9a-f]{40}' "$CHANGES" | awk '{print $2}' || true)
if [ -n "$LAST_UUID" ] && git cat-file -e "${LAST_UUID}^{commit}" 2>/dev/null; then
    RANGE="${LAST_UUID}..HEAD"
else
    RANGE="HEAD"
fi

ENTRY=$(mktemp)
{
    echo "-------------------------------------------------------------------"
    echo "$(LC_ALL=C date -u) - $AUTHOR"
    echo
    echo "- $HEAD_UUID"
    git log --reverse --format='%H' "$RANGE" | while read -r sha; do
        echo "  o $(git log -1 --format='%s' "$sha")"
        body=$(git log -1 --format='%b' "$sha")
        if [ -n "$body" ]; then
            echo
            printf '%s\n' "$body" | awk '{ if (length($0)>0) print "    "$0; else print "" }'
        fi
    done
} > "$ENTRY"

cat "$ENTRY" "$CHANGES" > "$CHANGES.new"
mv "$CHANGES.new" "$CHANGES"
rm -f "$ENTRY"
echo "Updated $CHANGES"

# --- check-in ----------------------------------------------------------------
( cd "$REPO" && osc ci -n )
echo "Checked in."
