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

- **Language** — Bash
- **Command-line tools** — `curl` fetches menus, `jq` extracts meal periods and food names, `grep` matches favorites, and `msmtp` sends email alerts.
- **Data source** — Purdue Dining’s menu API
- **Local storage** — `favorites.txt` stores one favorite food per line.
- **Cloud hosting** — Amazon Lightsail running Ubuntu 24.04 LTS
- **Scheduling** — `cron` runs the script daily at 6:00 a.m. Purdue time.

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

Example:

```text
Long Grain Rice
Brownie
Crinkle Cut Fries
```

From the project folder, run:

```bash
bash dining_alert.sh you@example.com
```

Replace `you@example.com` with the address that should receive the alert. The script sends one email listing the dining hall, meal, and food for each match. If there are no matches, it prints `No favorite foods found today.` and sends no email.

## Cloud Deployment

Purdue Dining Alert runs on an Ubuntu 24.04 LTS server on Amazon Lightsail.

1. Open the [Amazon Lightsail console](https://lightsail.aws.amazon.com/) and click **Create an instance**. Choose **Linux operating system**, then **Ubuntu 24.04 LTS**. Select a **General purpose, Dual stack** plan and name the instance `purdue-dining-alert`. [AWS setup guide](https://docs.aws.amazon.com/lightsail/latest/userguide/how-to-create-amazon-lightsail-instance-virtual-private-server-vps.html)

2. Once the instance is running, click **Connect using SSH**. In the browser terminal, install the dependencies and clone the repository.

   ```bash
   sudo apt update
   sudo apt install git curl jq msmtp
   git clone https://github.com/Dqnkzyy/Purdue-Dining-Alert.git
   cd Purdue-Dining-Alert
   ```

3. Follow the Gmail configuration steps in **Setup** to create `~/.msmtprc` on the server as the `ubuntu` user. Use your own sending Gmail address and Google app password. Keep this file outside the Git repository.

4. Open `favorites.txt` with `nano favorites.txt`. Add one full food name per line.

5. Run the script on the server. Replace `you@example.com` with the email address that should receive the alert.

   ```bash
   bash dining_alert.sh you@example.com
   ```

   When a favorite is on the menu, the script sends one email listing the dining hall, meal period, and food name.

### Daily Scheduling with Cron

Setup for the Lightsail server to check Purdue's menus every day at 6:00 a.m. Purdue time. It sends an email when it finds a favorite food.

1. Connect to the Lightsail instance using SSH. Install `cron` and set the server's time zone:

   ```bash
   sudo apt install cron
   sudo timedatectl set-timezone America/Indiana/Indianapolis
   date
   ```

2. As the `ubuntu` user, run `crontab -e`. If asked to choose an editor, select Nano. Add this entry on one line and replace `you@example.com` with the recipient address:

   ```cron
   0 6 * * * cd /home/ubuntu/Purdue-Dining-Alert && /bin/bash dining_alert.sh you@example.com >> /home/ubuntu/dining-alert.log
   ```

   In Nano, press **Control + O** and **Enter**, then **Control + X**. Run `crontab -l` to confirm the entry was saved.

## Example Input and Output

### Input

Add one full food name per line to `favorites.txt`:

```text
Long Grain Rice
Brownie
Crinkle Cut Fries
```

Run the script with the email address that should receive the alert:

```bash
bash dining_alert.sh you@example.com
```

### Example email

```text
Subject: Purdue Dining Alert

Earhart — Dinner — Brownie
Earhart — Dinner — Crinkle Cut Fries
Earhart — Dinner — Long Grain Rice
Ford — Dinner — Brownie
Hillenbrand — Dinner — Crinkle Cut Fries
Wiley — Dinner — Long Grain Rice
```

The results depend on the day's menus. If none of your favorites are served, the script prints `No favorite foods found today.` and sends no email.

## Demo

[Watch the Purdue Dining Alert walkthrough](https://drive.google.com/file/d/1Imp-G6TOlKgcWB1UpzzbF0Uyouw0ys8y/view?usp=sharing)

## Roadmap

- [x] Retrieve Purdue dining hall menu data using `curl`.
- [x] Parse the menu data using `jq`.
- [x] Compare menu items against foods in `favorites.txt`.
- [x] Send email notifications using `msmtp`.
- [x] Run the script on a cloud server so it works even when my computer is off.
- [x] Use `cron` to automatically run the script daily.

## Author

Ivan Ivanov
Github: https://github.com/Dqnkzyy