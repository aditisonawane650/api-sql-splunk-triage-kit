# Linux / SSH Incident Triage Commands

Quick, read-only diagnostic commands for verifying server health, logs, disk, and network connectivity during an active incident.

---

## Logs & Error Search
```bash
# Follow live application logs
tail -f /var/log/app/service.log

# Search for errors with timestamps (last 200 lines)
tail -n 200 /var/log/app/service.log | grep -iE "error|exception|timeout|502|503"

# Count occurrences of a specific error in a log file
grep -c "DBConnectionTimeout" /var/log/app/service.log
```

## CPU, Memory & Disk Health
```bash
# Live CPU & memory usage
top -o %CPU

# Human-readable memory check
free -h

# Check disk space (full disk silently breaks apps & logs)
df -h

# Check inode exhaustion
df -i
```

## Services, Processes & Ports
```bash
# Check service status
systemctl status app-service

# Check listening ports
ss -tulnp

# Inspect recent systemd journal errors
journalctl -u app-service --since "30 minutes ago" --no-pager
```

## Network, DNS & API Connectivity
```bash
# Verbose HTTP/TLS check against an API endpoint
curl -vI https://api.example.com/health

# DNS lookup check
dig api.example.com +short

# Check SSL certificate expiry date
echo | openssl s_client -servername api.example.com -connect api.example.com:443 2>/dev/null | openssl x509 -noout -dates
```
