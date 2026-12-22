#!/bin/bash

# gui packages that needs to be installed with --cask
for package in "visual-studio-code" "flycut" "rectangle";do
	brew install --cask $package
done
