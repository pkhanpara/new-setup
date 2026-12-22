#!/bin/bash

# gui packages that needs to be installed with --cask
for package in "visual-studio-code" "flycut" "rectangle" "ollama-app";do
	brew install --cask $package
done

# serve local models over the LAN with Ollama
"$(dirname "$0")/ollama/setup-ollama-service.sh" gemma4:26b-mlx
