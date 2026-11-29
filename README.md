# Purdue Dining Alert

A Bash script that checks Purdue dining hall menus for your favorite foods and sends an email notification when a match is found.

## The Problem

A problem I have as a Purdue student is manually checking all the dining halls' menus on the Purdue Menus app and looking for meals I like. It's repetitive and time-consuming and can make it difficult to locate where my favorite foods are being served.

## How It Works

The Bash script retrieves Purdue dining hall menu data using curl.

It uses jq to parse the JSON data and extract food names and dining hall locations.

It reads a list of favorite foods from favorites.txt.

It compares the favorite foods against the dining hall menu items using grep.

If matching foods are found, it sends an email notification using msmtp. Otherwise, no email is sent.


![System diagram](docs/flowchart.png)

## Tech Stack

- **Language:** Bash / Java / etc.
- **Libraries:** jq for parsing JSON and grep for searching menu items.
- **External tools:** curl for retrieving dining menu data, msmtp for sending emails, and Purdue Dining's menu API as the data source.

## Setup

### 1. Clone the repo and install the tools

On macOS, open Terminal and run:

```bash
git clone https://github.com/Dqnkzyy/Purdue-Dining-Alert.git
cd Purdue-Dining-Alert
brew install curl jq msmtp
```

### 2. Configure `msmtp` for personal Gmail

Enable 2-Step Verification on the Gmail account you want to send from, then create a [Google app password](https://myaccount.google.com/apppasswords).

Create and open the config file in your home folder:

```bash
touch ~/.msmtprc
chmod 600 ~/.msmtprc
nano ~/.msmtprc
```

If the file is empty, paste this configuration. Replace both email placeholders with your sending Gmail address and enter the app password without spaces between its groups.

```text
defaults
port 587
tls on

account gmail
host smtp.gmail.com
from YOUR_ADDRESS@gmail.com
auth on
user YOUR_ADDRESS@gmail.com
password YOUR_APP_PASSWORD

account default : gmail
```

Press **Control + O, Return,** then **Control + X** to save and exit.

### 3. Add favorites and run the script

Edit `favorites.txt` and enter one full food name per line. Capitalization does not matter.

From the project folder, run:

```bash
bash dining_alert.sh you@example.com
```

Replace `you@example.com` with the address that should receive the alert. The script sends one email listing the dining hall, meal, and food for each match. If there are no matches, it prints `No favorite foods found today.` and sends no email.

## Usage

Edit `favorites.txt` to include the foods you want to monitor.

Example:

```text
Long Grain Rice
Brownie
Crinkle Cut Fries
```

## Roadmap

- [x] Retrieve Purdue dining hall menu data using `curl`.
- [x] Parse the menu data using `jq`.
- [x] Compare menu items against foods in `favorites.txt`.
- [x] Send email notifications using `msmtp`.
- [ ] Run the script on a cloud server so it works even when my computer is off.
- [ ] Use `cron` to automatically run the script daily.

## Author

Ivan Ivanov
Github: https://github.com/Dqnkzyy 
