#!/usr/bin/env bash
# Run on the SYSLOG VM (RHEL)
sudo firewall-cmd --permanent --add-port=5514/udp
sudo firewall-cmd --reload
sudo firewall-cmd --list-ports
