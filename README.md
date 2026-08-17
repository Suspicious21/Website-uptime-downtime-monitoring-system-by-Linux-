# Website Uptime Monitor — Micro Project

A Bash script that polls a website on a fixed interval, detects outages,
and escalates through simulated Email and SMS alerts before sending a
recovery alert once the site comes back.

## Files in this package

| File | What it is |
|---|---|
| `Uptime_Monitor_Report.docx` | Full micro project report — problem definition, design, implementation with terminal evidence, analysis, conclusion, and a rubric self-assessment appendix. |
| `Uptime_Monitor_Presentation.pptx` | 11-slide deck summarizing the same project for presentation. |
| `config.sh` | Configuration: target URL, server name, check interval, failure threshold, log file paths. |
| `monitor.sh` | The monitor itself: polls the URL with `curl`, classifies UP/DOWN, tracks failures, and fires the alert functions. |

## How to run it

1. Put `config.sh` and `monitor.sh` in the same folder, e.g. `~/uptime-monitor/`.
2. Edit `config.sh` to set the `URL` you want to monitor (and optionally
   `SERVER_NAME`, `CHECK_INTERVAL`, `FAILURE_THRESHOLD`).
3. Make sure the log directory exists (the log paths in `config.sh` point
   at `$HOME/uptime-monitor/...` by default — create that folder, or edit
   the paths to somewhere else).
4. Make both scripts executable and run the monitor:
   ```bash
   chmod +x monitor.sh config.sh
   ./monitor.sh
   ```
5. Stop it any time with `Ctrl+C`. It runs forever otherwise, polling on
   the interval set in `config.sh`.

## What it does, in short

- Every `CHECK_INTERVAL` seconds, it hits the URL with `curl` and reads
  the HTTP status code.
- **UP** (2xx/3xx) → logs it, resets the failure counter, and — if the
  server was previously marked down — fires a **RECOVERY** alert.
- **DOWN** (anything else, including a timeout) → increments the failure
  counter. On the **1st** failure it fires an **EMAIL** alert; once the
  counter reaches `FAILURE_THRESHOLD` it fires an **SMS** alert (once
  per outage, not repeatedly).
- Every check goes to `uptime.log`; every alert goes to `alerts.log`,
  both timestamped.

All three alert types are *simulated* — they print to the terminal and
log to `alerts.log` rather than sending a real email or text. The report's
Future Scope section covers how to wire in real dispatch (e.g. `msmtp`
for email, a Twilio-style API for SMS).

## Note on the evidence in the report/deck

The terminal screenshots in both documents are from a real run: the
script was pointed at a local test server that was deliberately stopped
and restarted to trigger the full EMAIL → SMS → RECOVERY sequence, so
what you see is genuine output and log data, not a mockup.
