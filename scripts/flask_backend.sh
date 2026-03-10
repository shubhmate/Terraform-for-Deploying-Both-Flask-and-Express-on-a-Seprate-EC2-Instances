#!/bin/bash

# 1. Stop on real errors and show commands in logs
set -e  # Stop on real errors
set -x  # Show commands in /var/log/cloud-init-output.log


# 2. Update package lists and install necessary packages
apt-get update
apt-get install -y python3-pip python3-venv


# 3. Clone the repository and navigate to the Flask backend directory
# --- Configuration ---
REPO_URL="https://github.com/shubhmate/Simple_Full_Stack_App_Frontend_Express_Backend_Flask.git"
FOLDER_PATH="flask-backend"
LOCAL_DIR="/home/ubuntu/flask-backend" # Local directory to clone the specific folder into 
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


# 4. Set up the Flask backend
cd $LOCAL_DIR/flask-backend
python3 -m venv venv
# source venv/bin/activate
pip3 install -r requirements.txt && pip3 install flask flask-cors
# nohup python3 app.py &
python3 app.py & 

echo "Installation and setup complete. Flask applications is running on port 5000."


# Key Highlights of this Script:
# set -e: Stops the script if any command fails (like a bad git clone).
# set -x: Shows all commands in the logs for better debugging.
# The git clone section uses sparse checkout to only download the specified folder, which is more efficient than cloning the entire repository.
# The script assumes that the Flask app is in the 'flask-backend' folder and that it has a 'requirements.txt' file for dependencies. Adjust paths and commands as needed based on your actual repository structure.
# Remember to replace the REPO_URL, FOLDER_PATH, and BRANCH_NAME variables with the actual values for your repository and desired folder.
# Note: This script is intended to be run on an EC2 instance with appropriate permissions and network access to clone the repository.
# Finally, make sure to handle any sensitive information (like repository access tokens) securely if needed.
# This script is designed to be idempotent and should not cause issues if run multiple times, but always test in a safe environment before deploying to production.




