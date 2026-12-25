# API, SQL, Splunk & Linux Triage Kit

A concise, reusable troubleshooting toolkit for **Enterprise B2B SaaS Support, Integration Specialists, Production Support, and Technical Account Managers**.

## Contents

- [`sql/diagnostic-queries.sql`](sql/diagnostic-queries.sql) — Production-safe SQL queries for data integrity, duplicates, stuck sync jobs, and hourly volume spikes
- [`splunk/common-spl-queries.md`](splunk/common-spl-queries.md) — Everyday Splunk (SPL) queries for API errors, latency, blast radius, and webhook failures
- [`postman/rest-debug-checklist.md`](postman/rest-debug-checklist.md) — Systematic checklist for debugging HTTP `4xx`/`5xx`, auth, webhooks, and payload mismatches
- [`linux/incident-commands.md`](linux/incident-commands.md) — Essential SSH/Linux CLI commands for rapid incident triage

## Golden Troubleshooting Rule

> Always run diagnostic SQL against a **read replica** during an active incident to avoid adding load to a degraded primary database.

---
*Created by Aditi Sonawane — Technical Product & Operations Engineer. All table names, endpoints, and examples are fictional.*
