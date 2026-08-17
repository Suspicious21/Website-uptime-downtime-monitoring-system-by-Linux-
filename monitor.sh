#!/bin/bash

source "$HOME/uptime-monitor/config.sh"

failure_count=0
server_down=0

echo "=========================================="
echo "      WEBSITE UPTIME MONITOR"
echo "=========================================="
echo "Monitoring: $SERVER_NAME"
echo "URL: $URL"
echo "Check interval: ${CHECK_INTERVAL} seconds"
echo "Failure threshold: $FAILURE_THRESHOLD"
echo "=========================================="

send_email_alert()
{
    echo "$(date '+%Y-%m-%d %H:%M:%S') - EMAIL ALERT: $SERVER_NAME is DOWN" >> "$ALERT_FILE"
    echo ""
    echo "------------------------------------------"
    echo "EMAIL ALERT"
    echo "Subject: Server Down Alert"
    echo "Message: $SERVER_NAME is not responding."
    echo "------------------------------------------"
}

send_sms_alert()
{
    echo "$(date '+%Y-%m-%d %H:%M:%S') - SMS ALERT: $SERVER_NAME is DOWN" >> "$ALERT_FILE"
    echo ""
    echo "------------------------------------------"
    echo "SMS ALERT"
    echo "Message: ALERT! $SERVER_NAME is DOWN."
    echo "------------------------------------------"
}

send_recovery_alert()
{
    echo "$(date '+%Y-%m-%d %H:%M:%S') - RECOVERY ALERT: $SERVER_NAME is UP again" >> "$ALERT_FILE"
    echo ""
    echo "------------------------------------------"
    echo "RECOVERY ALERT"
    echo "Message: $SERVER_NAME is UP again."
    echo "------------------------------------------"
}

while true
do
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    response=$(curl -o /dev/null -s -w "%{http_code} %{time_total}" --max-time 5 "$URL")

    http_code=$(echo "$response" | awk '{print $1}')
    response_time=$(echo "$response" | awk '{print $2}')

    if [[ "$http_code" =~ ^2|3[0-9][0-9]$ ]]
    then
        status="UP"
        echo "$timestamp | $SERVER_NAME | $status | HTTP: $http_code | Response: ${response_time}s" >> "$LOG_FILE"
        echo "[$timestamp] $SERVER_NAME: UP | HTTP $http_code | Response ${response_time}s"

        if [ "$server_down" -eq 1 ]
        then
            send_recovery_alert
            server_down=0
        fi
        failure_count=0
    else
        status="DOWN"
        failure_count=$((failure_count + 1))
        echo "$timestamp | $SERVER_NAME | $status | HTTP: $http_code | Failure: $failure_count" >> "$LOG_FILE"
        echo "[$timestamp] $SERVER_NAME: DOWN | Failure $failure_count"

        if [ "$failure_count" -eq 1 ] && [ "$server_down" -eq 0 ]
        then
            send_email_alert
        fi

        if [ "$failure_count" -ge "$FAILURE_THRESHOLD" ] && [ "$server_down" -eq 0 ]
        then
            send_sms_alert
            server_down=1
        fi
    fi

    sleep "$CHECK_INTERVAL"
done
