#!/bin/bash
pushd $(dirname ${BASH_SOURCE[0]})
if [ "$TORCH_IMAGE" == "" ]; then TORCH_IMAGE=docker.io/azjam798276/pytorch-gfx1100; fi
if [ "$TORCH_VERSION" == "" ]; then TORCH_VERSION=2.7.1; fi
if [ "$TORCH_GIT_TAG" == "" ]; then TORCH_GIT_TAG=v2.7.1; fi
if [ "$TORCH_ROCM_VERSION" == "" ]; then TORCH_ROCM_VERSION=6.4.4; fi
popd
