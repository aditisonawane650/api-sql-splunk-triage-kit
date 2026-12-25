# REST API & Webhook Debugging Checklist (Postman / DevTools)

A systematic guide for isolating integration failures across **ERP, CRM, E-Commerce, and B2B SaaS** connectors.

---

## 1. Quick HTTP Status Code Triage

| Code | Meaning | First Checks |
| :--- | :--- | :--- |
| **`400`** | Bad Request | Required fields missing, invalid JSON/XML syntax, wrong data type/date format, schema mismatch |
| **`401`** | Unauthorized | Expired/missing API key or OAuth token, wrong environment (sandbox vs. prod), clock skew |
| **`403`** | Forbidden | RBAC role/scope missing, IP allowlist block, tenant disabled, expired license |
| **`404`** | Not Found | Wrong base URL/version path, deleted resource ID, wrong tenant/company code |
| **`409`** | Conflict | Duplicate idempotency key / reference ID, concurrent update race condition |
| **`429`** | Rate Limited | Retry-After header, burst limit exceeded, missing exponential backoff |
| **`500`** | Internal Server Error | Capture `correlation_id` + timestamp + exact payload → check app logs in Splunk |
| **`502 / 503`** | Bad Gateway / Unavailable | Upstream service crash, bad deployment, overloaded DB connection pool, maintenance window |
| **`504`** | Gateway Timeout | Slow SQL query, large unpaginated payload, third-party upstream timeout |

---

## 2. Step-by-Step Postman Reproduction Checklist
1. **Confirm environment:** Sandbox vs. Production URL and tenant ID.
2. **Strip to minimal reproduction:** Remove optional headers/fields until the smallest request still reproduces the error.
3. **Inspect raw headers:** Verify `Content-Type`, `Accept`, `Authorization`, and `X-Correlation-Id` / `Idempotency-Key`.
4. **Compare working vs. failing payload:** Diff JSON/XML field types (e.g., `"100.00"` string vs. `100.00` float, `null` vs. omitted).
5. **Save evidence for Engineering:** Attach sanitized cURL command, response body, HTTP status, UTC timestamp, and correlation ID.

## 3. Browser DevTools (Network / HAR) Tips
- Check **Preserve log** before reproducing redirects or SSO flows.
- Export **HAR (sanitized)** — always verify authorization headers/cookies are stripped before sharing externally.
- Check **Timing tab** to distinguish DNS/TLS handshake delays from slow server response (`TTFB`).
