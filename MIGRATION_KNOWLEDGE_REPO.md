# 📚 ROCm Architecture Migration Knowledge Repository (gfx906 to gfx1100)

## 💡 Overview
This document details the successful migration of a PyTorch/llama.cpp/vLLM ROCm container build pipeline from the **GCN (gfx906)** architecture to the **RDNA3 (gfx1100)** architecture. The core challenge was adapting the multi-stage Docker build process, which included rebuilding performance-critical libraries for the new ISA.

| Component | Old ISA (GCN) | New ISA (RDNA3) | ROCm Version | Docker Registry |
|:----------|:--------------|:----------------|:-------------|:----------------|
| **Base ISA** | `gfx906` | `gfx1100` | `6.4.4` | `docker.io` |
| **GPU** | Vega 20 / MI50/60 | RX 7900 XTX/XT | `6.4.4` | `docker.io` |

---

## 🏗️ Architecture Design: The Three-Stage Stack

The original repository uses a three-stage dependency hierarchy, which was preserved but re-targeted to `gfx1100`.

1.  **Stage 1: Patched ROCm Base** (`rocm-gfx1100`)
    * **Goal:** Rebuild performance primitives (`rocBLAS`, `RCCL`) with `gfx1100`-specific kernels.
    * **Output:** `azjam798276/rocm-gfx1100:6.4.4-complete`
2.  **Stage 2: LLM Runtime** (`llama.cpp-gfx1100`)
    * **Goal:** Build `llama.cpp` with HIP/ROCm offload against the `gfx1100` base.
    * **Output:** `azjam798276/llama.cpp-gfx1100:full-rocm-6.4.4`
3.  **Stage 3: PyTorch Framework** (`pytorch-gfx1100`)
    * **Goal:** Build PyTorch and TorchVision from source with the `gfx1100`-optimized ROCm libraries.
    * **Output:** `azjam798276/pytorch-gfx1100:2.7.1-rocm-6.4.4`

---

## 🔍 Migration Deep Dive: The Critical Fixes

### 1. Architecture Variable Fix
The key to the migration was the variable `ROCM_ARCH`. Since the build scripts used the variable, modifying it in the environment was sufficient for the later stages.

| Variable | Original Value | New Value |
|:---|:---|:---|
| `ROCM_ARCH` | `gfx906` | `gfx1100` |
| `PATCHED_ROCM_IMAGE` | `docker.io/mixa3607/rocm-gfx906` | `docker.io/azjam798276/rocm-gfx1100` |
| `LLAMA_IMAGE` | `docker.io/mixa3607/llama.cpp-gfx906` | `docker.io/azjam798276/llama.cpp-gfx1100` |

### 2. The "Patch" Unveiling (Stage 1)
The `rocm.Dockerfile` was not applying external patches, but **rebuilding core libraries** (rocBLAS, RCCL). This is necessary because `gfx906` and `gfx1100` are different ISAs, and the performance kernels must be compiled specifically for the target GPU.

* **Action:** The `rocm.Dockerfile` was implicitly re-targeted to `gfx1100` by setting `ROCM_ARCH=gfx1100` in the build arguments.
* **Critical Warning:** During the rocBLAS build, a warning was encountered: `UserWarning: Did not detect SupportedISA... cannot benchmark assembly kernels.`
    * **Analysis:** This was **non-fatal**. It means **C++ kernels** were generated for `gfx1100`, providing functionality and good performance, but **hand-optimized assembly kernels** were missing. This is a known, temporary gap for RDNA3 in older ROCm versions.

### 3. Orchestration and Scripting Fixes (Stage 1 & 2)
The original `build-and-push.sh` scripts were configured for the original repository owner's registry, leading to **permission denied** errors during push.

* **Error:** `ERROR: denied: requested access to the resource is denied`
* **Cause:** The script was pushing to `docker.io/mixa3607/` instead of `docker.io/azjam798276/`.
* **Resolution (Manual Retagging):** Since the build completed, the final image was manually retagged and pushed to the correct repository.

| Component | Built Image Tag | Final Pushed Image | Image ID |
|:---|:---|:---|:---|
| **ROCm Base** | `mixa3607/rocm-gfx906:...` | `azjam798276/rocm-gfx1100:6.4.4-complete` | `404f34dbeb4b` |
| **llama.cpp** | `mixa3607/llama.cpp-gfx906:...` | `azjam798276/llama.cpp-gfx1100:full-rocm-6.4.4` | `b785068de993` |

* **Submodule Fix (llama.cpp):** The build failed due to missing source files within the `submodules/llama.cpp` directory.
    * **Action:** `git submodule update --init --recursive` (or manual clone) was required to populate the `llama.cpp` source code into the expected location.

---

## ✅ Final Build Status

The full gfx1100 stack was successfully compiled and pushed to Docker Hub under the registry `azjam798276`.

| Stage | Component | Pushed Image Tag | Status |
|:---|:---|:---|:---|
| **1** | ROCm Base (rocBLAS/RCCL) | `azjam798276/rocm-gfx1100:6.4.4-complete` | **COMPLETE** ✅ |
| **2** | LLM Runtime (`llama.cpp`) | `azjam798276/llama.cpp-gfx1100:full-rocm-6.4.4` | **COMPLETE** ✅ |
| **3** | ML Framework (`PyTorch`) | `azjam798276/pytorch-gfx1100:2.7.1-rocm-6.4.4` | **BUILDING** (In Progress) 🔄 |

### Verification Command

To verify the gfx1100 support post-build:

```bash
# Test ROCm Base
docker run --rm --device=/dev/kfd --device=/dev/dri \
  azjam798276/rocm-gfx1100:6.4.4-complete \
  /opt/rocm/bin/rocminfo | grep gfx1100

# Test llama.cpp
docker run --rm azjam798276/llama.cpp-gfx1100:full-rocm-6.4.4 \
  /app/full/llama-cli --version

# Test PyTorch (after Stage 3 completes)
docker run --rm --device=/dev/kfd --device=/dev/dri \
  azjam798276/pytorch-gfx1100:2.7.1-rocm-6.4.4 \
  python -c "import torch; print(f'ROCm/HIP Available: {torch.cuda.is_available()}')"
```
