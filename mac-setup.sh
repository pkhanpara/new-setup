#!/bin/bash
here=$(cd "$(dirname "$0")" && pwd)

# command-line packages
for package in "pipx";do
	brew install $package
done

# gui packages that needs to be installed with --cask
for package in "visual-studio-code" "flycut" "rectangle" "ollama-app";do
	brew install --cask $package
done

# serve local models over the LAN with Ollama
"$here/ollama/setup-ollama-service.sh" gemma4:26b-mlx

# let the GPU use 42 GB of the 48 GB unified memory, now and at every boot (asks for sudo)
"$here/mlx/setup-gpu-limit.sh" 42000

# serve Qwen4-35B-A3B 4-bit as "mb-default" with mlx-vlm on :8080 (~32 GB download)
"$here/mlx/setup-mlx-service.sh" mlx-community/Qwen4-35B-A3B-4bit
