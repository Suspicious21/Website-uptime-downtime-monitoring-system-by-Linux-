#!/bin/bash

URL="http://127.0.0.1:8765"
SERVER_NAME="Internal Web Server"

CHECK_INTERVAL=2
FAILURE_THRESHOLD=3

LOG_FILE="$HOME/uptime-monitor/logs/uptime.log"
ALERT_FILE="$HOME/uptime-monitor/logs/alerts.log"
