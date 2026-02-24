#!/bin/bash

function convert() {
    START=$(pwd)
    UTIL=$(pwd)/acdutil
    DEST=$(pwd)/cars
    if [ ! -d "$DEST" ]; then
        echo "Dest repo doesn't exist"
        exit 1
    fi

    if ! cd "$START/Girellu/Releases/Mods/Arch Cars Public/ARCH_CARS/content/cars" ; then
        echo "Skipping conversion, directory missing"
        cd "$START"
        return
    fi

    # must clear existing cars first, since there was a rename at one point
    (cd "$DEST" && rm -rf * || true)

    for dir in */; do
        CAR=${dir%/}
        ACD=$dir/data.acd
        rm -r "$DEST/$CAR/data" || true
        mkdir -p "$DEST/$CAR/data"
        $UTIL --unpack "$CAR" "$CAR/data.acd" "$DEST/$CAR/data"
    done
    cd "$DEST"
    git add .

    if git diff --cached --quiet; then
        # some commits don't touch cars
        cd "$START"
        return
    fi

    if [ -z "$2" ]; then
        git commit -m "$1"
    else
        GIT_AUTHOR_DATE="$2" GIT_COMMITTER_DATE="$2" git commit -m "$1"
    fi
    cd "$START"
}