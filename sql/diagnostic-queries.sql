-- =============================================================================
-- Enterprise B2B SaaS Diagnostic SQL Queries (Run on Read Replica)
-- Note: Generic table/column names for reference & troubleshooting patterns.
-- =============================================================================

-- 1. Check failed sync transactions in the last 24 hours by error code
SELECT
    error_code,
    COUNT(*) AS failure_count,
    COUNT(DISTINCT tenant_id) AS impacted_tenants,
    MIN(created_at) AS first_seen,
    MAX(created_at) AS last_seen
FROM api_sync_events
WHERE status = 'FAILED'
  AND created_at >= CURRENT_TIMESTAMP - INTERVAL '24 hours'
GROUP BY error_code
ORDER BY failure_count DESC;

-- 2. Detect duplicate transaction / order records (idempotency failures)
SELECT
    tenant_id,
    external_reference_id,
    COUNT(*) AS duplicate_count
FROM order_transactions
WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '7 days'
GROUP BY tenant_id, external_reference_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- 3. Identify stuck or long-running jobs in PENDING/PROCESSING state
SELECT
    job_id,
    tenant_id,
    job_type,
    status,
    started_at,
    EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - started_at)) / 60 AS minutes_running
FROM integration_jobs
WHERE status IN ('PENDING', 'PROCESSING')
  AND started_at < CURRENT_TIMESTAMP - INTERVAL '30 minutes'
ORDER BY minutes_running DESC;

-- 4. Compare hourly volume & failure rate to pinpoint outage start time
SELECT
    DATE_TRUNC('hour', created_at) AS hour_bucket,
    COUNT(*) AS total_requests,
    SUM(CASE WHEN status = 'FAILED' THEN 1 ELSE 0 END) AS failed_requests,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'FAILED' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0),
        2
    ) AS failure_rate_pct
FROM api_sync_events
WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '48 hours'
GROUP BY hour_bucket
ORDER BY hour_bucket DESC;

-- 5. Find orphaned child records missing parent header records
SELECT
    li.line_item_id,
    li.order_id,
    li.created_at
FROM order_line_items li
LEFT JOIN order_transactions ot
  ON li.order_id = ot.order_id
WHERE ot.order_id IS NULL
LIMIT 100;

-- 6. Audit user RBAC / role permission changes for an affected account
SELECT
    audit_id,
    tenant_id,
    user_email,
    old_role,
    new_role,
    changed_by,
    changed_at
FROM user_permission_audit
WHERE tenant_id = 'TENANT_ID_HERE'
ORDER BY changed_at DESC
LIMIT 50;

-- 7. Check connector webhook delivery lag (created vs. delivered)
SELECT
    tenant_id,
    endpoint_url,
    COUNT(*) AS deliveries,
    ROUND(AVG(EXTRACT(EPOCH FROM (delivered_at - created_at))), 2) AS avg_lag_seconds,
    MAX(EXTRACT(EPOCH FROM (delivered_at - created_at))) AS max_lag_seconds
FROM webhook_deliveries
WHERE created_at >= CURRENT_TIMESTAMP - INTERVAL '6 hours'
  AND delivered_at IS NOT NULL
GROUP BY tenant_id, endpoint_url
ORDER BY max_lag_seconds DESC;
