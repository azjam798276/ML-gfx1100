#!/bin/bash
pushd $(dirname ${BASH_SOURCE[0]})
if [ "$LLAMA_IMAGE" == "" ]; then LLAMA_IMAGE=docker.io/azjam798276/llama.cpp-gfx1100; fi
if [ "$LLAMA_ROCM_VERSION" == "" ]; then LLAMA_ROCM_VERSION=6.4.4; fi
if [ "$LLAMA_GIT_REF" == "" ]; then LLAMA_GIT_REF="$(git_get_current_tag submodules/llama.cpp)"; fi
if [ "$LLAMA_GIT_REF" == "" ]; then LLAMA_GIT_REF="$(git_get_current_sha submodules/llama.cpp)"; fi
popd
