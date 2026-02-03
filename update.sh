#!/bin/bash
REPO=https://github.com/archibaldmilton/Girellu.git
START_DIR=$(pwd)
RENEWING="true"

source shared.sh
set -e

if [ -z "$RENEWING" ]; then
    NEW_HEAD=$(cd Girellu && git rev-parse HEAD)
else
    CURRENT_HEAD=$(cd Girellu && git rev-parse HEAD)
    (cd Girellu && git checkout master)
    NEW_HEAD=$(cd Girellu && git rev-parse HEAD)
    if [ "$CURRENT_HEAD" = "$NEW_HEAD" ]; then
        echo "Nothing to renew"
        exit 0
    fi
fi

cd Girellu
HOW_MANY=$(git log --oneline $CURRENT_HEAD..$NEW_HEAD -- "Releases/Mods/Arch Cars Public/ARCH_CARS/content/cars" | wc -l)
git log -$HOW_MANY --pretty=%H | tac | while read -r commit; do
    git checkout "$commit"
    message=$(git log -1 --pretty=%B)
    commit_date=$(git log -1 --pretty=%aI)
    cd "$START_DIR"
    convert "$message" "$commit_date"
    cd Girellu
done

echo "****** done $HOW_MANY commits between $NEW_HEAD and $CURRENT_HEAD"

git checkout master
cd "$START_DIR"
