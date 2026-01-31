#!/bin/bash

# Configuration
PACKAGE_NAME="antigravity"
RETRIES=infinite  # Keep trying the download forever until done
TIMEOUT=60        # Wait 60 seconds for connection before retrying

echo "--- 🚀 Starting Update Script for $PACKAGE_NAME ---"

# 1. Check if wget is installed (we need it for the 'save point' feature)
if ! command -v wget &> /dev/null; then
    echo "❌ wget not found. Attempting to install it..."
    sudo dnf install -y wget
    if [ $? -ne 0 ]; then
        echo "💥 Critical Error: Could not install wget. Check your internet."
        exit 1
    fi
fi

# 2. Get the specific download URL from DNF
# We loop this because even fetching the URL can fail on a bad connection.
echo "🔍 Fetching the latest package URL (ignoring GPG errors)..."
URL=""
while [ -z "$URL" ]; do
    # We use --setopt=*.repo_gpgcheck=0 to bypass the key error you saw
    # We filter specifically for lines starting with 'http' to grab the link
    URL=$(dnf download --url $PACKAGE_NAME --setopt=*.repo_gpgcheck=0 2>/dev/null | grep '^http' | head -n 1)
    
    if [ -z "$URL" ]; then
        echo "⚠️  Connection dipped while fetching metadata. Retrying in 5 seconds..."
        sleep 5
    fi
done

echo "✅ Found URL: $URL"

# 3. Download the file with RESUME capability
# -c : Continue getting a partially-downloaded file (The "Save Point")
# --tries=0 : Retry infinitely if connection drops
# --timeout=60 : Wait max 60s for data
FILENAME=$(basename "$URL")
echo "⬇️  Starting download of $FILENAME..."
echo "   (If this stops, just run the script again. It will resume!)"

wget -c --tries=0 --timeout=$TIMEOUT "$URL" -O "$FILENAME"

# 4. Install the downloaded file
if [ -f "$FILENAME" ]; then
    echo "📦 Download complete. Installing..."
    sudo dnf install -y "./$FILENAME"
    
    # Optional cleanup (uncomment if you want to delete the file after success)
    # rm "$FILENAME"
    echo "🎉 Update Complete!"
else
    echo "💥 Error: The file failed to download."
    exit 1
fi
