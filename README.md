# Antigravity Updater (Fedora/RHEL)

A robust Bash script designed to update the **Google Antigravity IDE** on Fedora systems, specifically optimized for users with **unstable or slow internet connections**.

If you've ever had `dnf upgrade` fail at 99% and force you to restart a massive download from zero, this script is for you.

## 🚀 Features

* **Auto-Resume ("Save Points"):** Uses `wget` to download the package first. If the connection drops, running the script again resumes the download exactly where it left off.
* **GPG Bypass:** Automatically handles the common "Signing key not found" error by temporarily bypassing strict GPG checks for the download URL retrieval.
* **Infinite Retries:** Configured to wait and retry indefinitely if the network completely drops out, rather than crashing.
* **Safe Install:** Only attempts installation after a verified successful download.

## 📋 Prerequisites

* Fedora, RHEL, or CentOS Stream.
* `wget` (The script will attempt to install this if missing).
* Root/Sudo privileges.

## 🛠️ Usage

1.  **Clone the repo (or just download the script):**
    ```bash
    git clone [https://github.com/yourusername/antigravity-updater.git](https://github.com/yourusername/antigravity-updater.git)
    cd antigravity-updater
    ```

2.  **Make it executable:**
    ```bash
    chmod +x update_antigravity.sh
    ```

3.  **Run it:**
    ```bash
    ./update_antigravity.sh
    ```

## ⚙️ How it Works

1.  **Fetch URL:** It asks `dnf` for the direct download link to the latest `antigravity` RPM, bypassing repo GPG checks if necessary.
2.  **Download:** It passes that URL to `wget` with the `-c` flag.
    * *Scenario:* You download 500MB of 1GB and your Wi-Fi dies.
    * *Result:* Rerun the script. `wget` sees the 500MB file and resumes from byte 500,000,001.
3.  **Install:** Once the file is 100% on your disk, it runs `sudo dnf install ./filename.rpm` to apply the update.

## 📝 Configuration

You can tweak the variables at the top of the script if you need to update a different package:

```bash
PACKAGE_NAME="antigravity"  # Change this to update other flaky packages
TIMEOUT=60                  # Seconds to wait before retrying connection
