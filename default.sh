#!/bin/bash

echo "=== LUCKY's Wan2.2 I2V-Remix + SageAttention (Fixed Version) ==="

# 1. Install required custom nodes
NODES=(
    "https://github.com/kijai/ComfyUI-WanVideoWrapper"
    "https://github.com/kosinkadink/ComfyUI-VideoHelperSuite"
    "https://github.com/Fannovel16/ComfyUI-Frame-Interpolation"
    "https://github.com/ltdrdata/ComfyUI-Manager"
    "https://github.com/kjnodes/ComfyUI-KJNodes"
    "https://github.com/pythongosssss/ComfyUI-Custom-Scripts"
    "https://github.com/yolanother/ComfyUI-Easy-Use"
)

# 2. Models (your exact ones)
TEXT_ENCODER="https://huggingface.co/NSFW-API/NSFW-Wan-UMT5-XXL/resolve/main/nsfw_wan_umt5-xxl_fp8_scaled.safetensors"
VAE="https://huggingface.co/Kijai/WanVideo_comfy/resolve/main/vae/wan_2.1_vae.safetensors"
MODEL_HIGH="https://huggingface.co/FX-FeiHou/wan2.2-Remix/resolve/main/NSFW/Wan2.2_Remix_NSFW_i2v_14b_high_lighting_v2.0.safetensors"
MODEL_LOW="https://huggingface.co/FX-FeiHou/wan2.2-Remix/resolve/main/NSFW/Wan2.2_Remix_NSFW_i2v_14b_low_lighting_v2.0.safetensors"
RIFE="https://huggingface.co/Fannovel16/4x_foolhardy_Remacri/resolve/main/rife47.pth"

provisioning_start() {
    source /opt/ai-dock/etc/environment.sh
    source /opt/ai-dock/bin/venv-set.sh comfyui

    echo "📥 Installing custom nodes..."
    for repo in "${NODES[@]}"; do
        dir="/workspace/ComfyUI/custom_nodes/${repo##*/}"
        if [[ -d "$dir" ]]; then
            echo "Updating ${repo##*/}"
            (cd "$dir" && git pull)
        else
            echo "Cloning ${repo##*/}"
            git clone "$repo" "$dir" --recursive
        fi
    done

    # 🔥 SageAttention (most important for your workflow)
    echo "🔥 Installing SageAttention + Triton..."
    pip install --no-cache-dir triton
    pip install --no-cache-dir sageattention --no-build-isolation

    # Install WanVideoWrapper requirements WITHOUT reinstalling Torch
    echo "📦 Installing WanVideoWrapper dependencies (safe mode)..."
    pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-WanVideoWrapper/requirements.txt --no-deps

    # Download models
    echo "📥 Downloading models..."
    mkdir -p /workspace/ComfyUI/models/{text_encoders,vae,checkpoints,rife}

    wget -q --show-progress -O "/workspace/ComfyUI/models/text_encoders/$(basename "$TEXT_ENCODER")" "$TEXT_ENCODER"
    wget -q --show-progress -O "/workspace/ComfyUI/models/vae/$(basename "$VAE")" "$VAE"
    wget -q --show-progress -O "/workspace/ComfyUI/models/checkpoints/$(basename "$MODEL_HIGH")" "$MODEL_HIGH"
    wget -q --show-progress -O "/workspace/ComfyUI/models/checkpoints/$(basename "$MODEL_LOW")" "$MODEL_LOW"
    wget -q --show-progress -O "/workspace/ComfyUI/models/rife/$(basename "$RIFE")" "$RIFE"

    echo "✅ FIXED PROVISIONING COMPLETED!"
    echo "   • SageAttention is installed"
    echo "   • All models downloaded"
    echo "   • Nodes installed safely"
}

provisioning_start
