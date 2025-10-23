#!/bin/bash
set -e
cd $(dirname $0)

echo "Stage 1/3: ROCm Base"
cd rocm
source preset.rocm-6.4.4-gfx1100.sh
source env-gfx1100.sh
echo "Building: $PATCHED_ROCM_IMAGE:$ROCM_VERSION-complete"
./build-and-push.rocm.sh
cd ..

echo "Stage 2/3: llama.cpp"  
cd llama.cpp
source preset.rocm-6.4.4-gfx1100.sh
source env-gfx1100.sh
source ../env.sh  # Only here, for helper functions
echo "Building: $LLAMA_IMAGE"
./build-and-push.rocm.sh
cd ..

echo "Stage 3/3: PyTorch"
cd pytorch
source preset.torch-2.7.1-rocm-6.4.4-gfx1100.sh
source env-gfx1100.sh
source ../env.sh  # Only here, for helper functions
echo "Building: $TORCH_IMAGE"
./build-and-push.torch.sh
cd ..

echo "✅ Complete!"
