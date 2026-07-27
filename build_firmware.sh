#!/bin/bash
set -e

echo "🚀 Starting Isolated ZMK Firmware Build..."

# We use the official ZMK dev container and do everything in a completely isolated workspace
# to prevent any Zephyr module collisions.

docker run --rm -v $(pwd):/host-dir -w /workspace zmkfirmware/zmk-dev-arm:3.5 bash -c "
    echo '📦 Copying configuration to isolated workspace...' &&
    cp -r /host-dir user_repo &&
    
    echo '🔨 Initializing West inside isolated workspace...' &&
    mv user_repo/boards user_repo/config/boards &&
    west init -l user_repo/config &&
    cd user_repo &&
    (west update || west update || west update) &&
    west zephyr-export &&
    export ZEPHYR_BASE=/workspace/user_repo/zephyr &&
    
    echo '⚙️ Building Left Half (with ZMK Studio)...' &&
    west build -s zmk/app -d build/studio_left -p -b eyelash_sofle_left -- -DSHIELD=nice_view -DCONFIG_ZMK_STUDIO=y -DCONFIG_ZMK_STUDIO_LOCKING=n -DZMK_CONFIG=/workspace/user_repo/config &&
    
    echo '⚙️ Building Right Half...' &&
    west build -s zmk/app -d build/right -p -b eyelash_sofle_right -- -DSHIELD=nice_view_custom -DZMK_CONFIG=/workspace/user_repo/config &&
    
    echo '💾 Copying firmware to host...' &&
    mkdir -p /host-dir/build &&
    cp build/studio_left/zephyr/zmk.uf2 /host-dir/build/eyelash_sofle_studio_left.uf2 &&
    cp build/right/zephyr/zmk.uf2 /host-dir/build/nice_view_custom-eyelash_sofle_right-zmk.uf2
"

echo "✅ Build complete! The .uf2 files are ready in your build/ directory."
