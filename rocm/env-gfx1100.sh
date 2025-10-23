#!/bin/bash
pushd $(dirname ${BASH_SOURCE[0]})
if [ "$ROCM_VERSION" == "" ]; then ROCM_VERSION=6.4.4; fi
if [ "$ROCM_IMAGE_VER" == "" ]; then ROCM_IMAGE_VER=6.4.4; fi
if [ "$ROCM_ARCH" == "" ]; then ROCM_ARCH=gfx1100; fi
if [ "$BASE_ROCM_IMAGE" == "" ]; then BASE_ROCM_IMAGE=docker.io/rocm/dev-ubuntu-24.04; fi
if [ "$PATCHED_ROCM_IMAGE" == "" ]; then PATCHED_ROCM_IMAGE=docker.io/azjam798276/rocm-gfx1100; fi
popd
