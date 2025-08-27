# Bash Server Monitor

This project monitors server resources (CPU, memory, disk), critical processes, manages logs, and automates backups using Bash scripts. Alerts are sent via Slack.

## Features
- CPU, memory, and disk monitoring
- Critical process monitoring
- Slack notifications
- Log rotation
- Automated backups
- Cron integration

## Setup
1. Clone the repo:
```bash
git clone https://github.com/<yourusername>/bash-server-monitor.git
```
2. Edit `config/config.env` to set thresholds, backup paths, and Slack webhook.
3. Make scripts executable:
```bash
chmod +x scripts/*.sh
```
4. Create required directories:
```bash
mkdir -p logs backup data
```
5. Test the script manually:
```bash
./scripts/monitor_all.sh
```
6. Setup cron jobs:
```bash
crontab -e
# Add:
*/5 * * * * /path/to/bash-server-monitor/scripts/monitor_all.sh
```
