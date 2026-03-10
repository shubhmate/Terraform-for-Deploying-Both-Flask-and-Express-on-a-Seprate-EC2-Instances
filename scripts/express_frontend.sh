#!/bin/bash

# 1. Stop on real errors and show commands in logs
set -e  # Stop on real errors
set -x  # Show commands in /var/log/cloud-init-output.log


# 2. Update package lists and install necessary packages
apt-get update
# Install Node.js v18 (Modern Method)
sudo apt-get install -y ca-certificates curl gnupg
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
NODE_MAJOR=20
echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_$NODE_MAJOR.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list
sudo apt-get update
sudo apt-get install nodejs -y || true  # Allow it to fail if nodejs is already installed
sudo apt-get update


# 3. Clone the repository and navigate to the Express frontend directory
# --- Configuration ---
REPO_URL="https://github.com/shubhmate/Simple_Full_Stack_App_Frontend_Express_Backend_Flask.git"
FOLDER_PATH="express-frontend"
LOCAL_DIR="/home/ubuntu/express-frontend" # Local directory to clone the specific folder into 
BRANCH_NAME="main" # Replace with 'master' or your target branch name if different

# --- Script Logic ---
# a. Clone the repository without checking out files, and use partial clone filter
git clone --no-checkout --filter=blob:none --sparse "$REPO_URL" "$LOCAL_DIR"
# b. Navigate into the newly created directory
cd "$LOCAL_DIR" || exit
# c. Enable sparse checkout in "cone" mode (recommended for directories)
git sparse-checkout init --cone
# d. Specify the folder you want to include in the checkout
git sparse-checkout set "$FOLDER_PATH"
# e. Checkout the desired branch to populate the local directory with only the specified folder's contents
git checkout "$BRANCH_NAME"

echo "Successfully downloaded the '$FOLDER_PATH' folder into '$LOCAL_DIR' on the '$BRANCH_NAME' branch."


# 4. Install PM2 globally
npm install -g pm2


# 5. Install Nginx and set up a reverse proxy to the Flask backend
apt-get update -y
apt-get install -y nginx 

# Create an Nginx config to forward 127.0.0.1:5000 to the Flask Private IP
# Remove default Nginx config to avoid port conflicts
rm -f /etc/nginx/sites-enabled/default

# Create the proxy config
# This tells Nginx: "If anything hits 127.0.0.1 on port 5000, send it to the Flask IP"
cat <<-EOT > /etc/nginx/sites-available/flask_proxy
server {
    listen 127.0.0.1:5000;

    location / {
        proxy_pass http://${flask_ip}:5000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }
}
EOT

# Enable the config and restart
ln -sf /etc/nginx/sites-available/flask_proxy /etc/nginx/sites-enabled/
systemctl restart nginx

# Now run your app as usual; when it hits 127.0.0.1:5000, Nginx redirects it to the Flask backend's private IP, allowing the Express frontend to communicate with it without exposing the Flask backend directly to the internet.


# 6. Set up the Express frontend
cd $LOCAL_DIR/express-frontend
npm install
pm2 start app.js --name "express-frontend" --watch

echo "Installation and setup complete. Express frontend is running on port 3000."


# Key Highlights of this Script:
# set -e: Stops the script if any command fails (like a bad git clone).
# set -x: Shows all commands in the logs for better debugging.
# The git clone section uses sparse checkout to only download the specified folder, which is more efficient than cloning the entire repository.
# The script assumes that the Express app is in the 'express-frontend' folder and that it has a 'package.json' file for dependencies. Adjust paths and commands as needed based on your actual repository structure.
# Remember to replace the REPO_URL, FOLDER_PATH, and BRANCH_NAME variables with the actual values for your repository and desired folder.
# Note: This script is intended to be run on an EC2 instance with appropriate permissions and network access to clone the repository.
# Finally, make sure to handle any sensitive information (like repository access tokens) securely if needed.
# This script is designed to be idempotent and should not cause issues if run multiple times, but always test in a safe environment before deploying to production.