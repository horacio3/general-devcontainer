#!/bin/bash

# Ensure .aws directory exists for the mount
if [ ! -d "${HOME}/.aws" ]; then
    echo "Creating .aws directory for devcontainer mount..."
    mkdir -p "${HOME}/.aws"
fi

echo "✅ AWS directory ready"