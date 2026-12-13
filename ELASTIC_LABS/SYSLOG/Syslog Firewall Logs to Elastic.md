# Syslog Firewall Logs to Elastic

**Video walkthrough:** (https://www.youtube.com/watch?v=0kJLfCFX6x4)

## Goal
Collect firewall syslog with Elastic Agent on a RHEL VM, parse it into ECS fields, and alert on a port scan.

## Architecture
```
Windows PC (PowerShell, simulated firewall)
      | UDP 5514
      v
RHEL VM "SYSLOG" (Elastic Agent, Custom UDP Logs)
      |
      v
Elasticsearch ingest pipeline "lab-firewall" --> Kibana Discover and Security alerts
```

## Files
| File | Purpose |
|---|---|
| [configs/open-port.sh](configs/open-port.sh) | Opens UDP 5514 on the RHEL VM |
| [configs/lab-firewall-pipeline.json](configs/lab-firewall-pipeline.json) | Ingest pipeline that maps raw lines to ECS |
| [configs/detection-rule.md](configs/detection-rule.md) | Port scan threshold rule settings |
| [scripts/Send-TestFirewallLogs.ps1](scripts/Send-TestFirewallLogs.ps1) | Sends 30 test "block" events |

## Steps
1. Open UDP 5514 on the VM and check the agent with `sudo elastic-agent status`.
2. In Kibana Dev Tools, run `PUT _ingest/pipeline/lab-firewall` with the pipeline JSON as the body, then test it with `_simulate`.
3. Add the **Custom UDP Logs** integration to the VM's agent policy:

| Setting | Value |
|---|---|
| Listen address | `0.0.0.0` |
| Listen port | `5514` |
| Dataset name | `lab.firewall` |
| Ingest pipeline | `lab-firewall` |
| Syslog parsing | Off (the pipeline parses the whole line) |

4. Confirm the listener: `sudo ss -lunp | grep 5514`
5. Run the PowerShell script from the Windows PC.
6. Create the detection rule and run the script again.

## Validation
In Discover (`logs-*`), search `data_stream.dataset : "lab.firewall"`. Expect about 30 events from `203.0.113.50`, each with a different `destination.port`, then an alert under **Security > Alerts**.

<!-- Add your screenshots to the screenshots folder and link them here -->

## Troubleshooting
| Symptom | Check |
|---|---|
| Nothing in Discover | `sudo tcpdump -ni any -A udp port 5514`. No packets means a wrong IP or a network problem. |
| Packets arrive, no events | Listener shows `0.0.0.0:5514`, firewall port is open, agent is healthy |
| Events have `error.message` | The line does not match the grok pattern. Test it with `_simulate`. |

## Limitations and Hardening
- The firewall is simulated with a made-up log format. Real devices such as pfSense or Cisco have their own integrations.
- UDP syslog is unencrypted and can drop messages. Use TCP with TLS where the device supports it.
- Restrict port 5514 to known sender IPs.
