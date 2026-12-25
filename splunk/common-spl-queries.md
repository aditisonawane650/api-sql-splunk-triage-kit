# Splunk (SPL) Quick Reference for Incident Triage

Practical SPL patterns for isolating **when** an incident started, **what** endpoints failed, and **how many** tenants are impacted.

---

## 1. Error Spike Timeline (`5xx` Errors Over Time)
```spl
index=prod status>=500
| timechart span=5m count by status
```

## 2. Top Failing API Endpoints & Error Messages
```spl
index=prod status>=500
| stats count, dc(tenant_id) AS impacted_tenants by endpoint, error_message
| sort - count
```

## 3. Trace One Request End-to-End Using Correlation ID
```spl
index=prod correlation_id="REQ-98a76b54"
| sort _time
| table _time, service, endpoint, status, duration_ms, error_message
```

## 4. Slow Requests / Latency Degradation (p95 & Max)
```spl
index=prod service="order-sync-api"
| timechart span=5m p95(duration_ms) AS p95_ms, max(duration_ms) AS max_ms, avg(duration_ms) AS avg_ms
```

## 5. Authentication & Permission Spike (`401` / `403`)
```spl
index=prod (status=401 OR status=403)
| stats count by tenant_id, endpoint, user_agent
| sort - count
```

## 6. Upstream Timeouts & Webhook Failures
```spl
index=prod ("timeout" OR "ECONNRESET" OR "504")
| stats count, dc(tenant_id) AS tenants by upstream_host, endpoint
| sort - count
```

## 7. Quick Executive Impact Count (Last 60 Minutes)
```spl
index=prod earliest=-60m status>=500
| stats count AS failed_calls, dc(tenant_id) AS impacted_tenants, dc(user_id) AS impacted_users
```
