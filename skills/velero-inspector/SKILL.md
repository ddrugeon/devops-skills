---
name: velero-inspector
description: |
  Inspect and troubleshoot Kubernetes Velero backups. Use this skill when the user needs to:
  - List all backups and their current status
  - Inspect detailed information about a specific backup
  - Diagnose why backups are failing, stuck, or not running (InProgress status, storage errors, RBAC issues, insufficient resources, volume snapshot failures)
  - Understand Velero backup schedules and their state

  Triggers: "check velero backups", "why is my backup stuck", "list backups", "inspect backup", "velero troubleshoot", "backup failed", "backup InProgress", "storage error velero", "velero diagnostics", "backup not completing"
version: 0.1.0
author: ddrugeon
tags: ["kubernetes", "velero", "backup", "troubleshooting", "readonly"]
---

# Velero Inspector

Read-only skill for inspecting Kubernetes Velero backups and diagnosing issues.

## Capabilities

This skill interacts with the `velero` CLI to:

1. **List backups** — retrieve all backups with status, completion time, and basic info
2. **Inspect backup** — fetch full details of a specific backup, including phase, errors, and resources backed up
3. **Troubleshoot failures** — diagnose why backups fail, stall, or encounter errors by querying:
   - Backup phase and error messages
   - Velero pod logs and resource usage
   - Backup storage location credentials and bucket access
   - Volume snapshot location configuration
   - RBAC permissions for Velero service account
   - Velero schedules and their execution history

## Scope & Constraints

**What this skill does:**

- Query `velero` CLI output (read-only)
- Read Kubernetes logs from `velero` namespace
- Report backup status and diagnostic information
- Suggest root causes based on CLI/log inspection

**What this skill does NOT do:**

- Create, delete, or modify backups
- Change schedules or retention policies
- Modify Velero configuration or credentials
- Escalate Kubernetes permissions
- Execute any write/destructive operations

This is a **read-only, diagnostic-only** skill.

## Workflow

### 1. List All Backups

```bash
velero backup get
```

Parse output and report:

- Backup name
- Status (Completed, Failed, InProgress, PartiallyFailed, etc.)
- Completion timestamp
- Expiration (TTL)
- Stored in (storage location)

If user asks about specific namespace backups:

```bash
velero backup get | grep <namespace>
```

### 2. Inspect a Specific Backup

```bash
velero backup describe <backup-name> --details
velero backup logs <backup-name>
```

Report:

- Full phase, status conditions, errors
- Start/completion times, duration
- Included namespaces, resources, labels
- Volume snapshots status (if any)
- Hooks executed
- Any validation errors or warnings

### 3. Troubleshoot Backup Issues

When a backup is stuck, failed, or not running, run diagnostics in this order:

#### 3.1 Check Backup Status & Logs

```bash
velero backup describe <backup-name>
velero backup logs <backup-name>
```

Look for:

- Error messages in status conditions
- Partial vs. full failures
- Specific failed resources/namespaces

#### 3.2 Check Velero Pod Health

```bash
kubectl get pods -n velero
kubectl logs -n velero deployment/velero --tail=100
kubectl top pod -n velero
```

Diagnose:

- Is pod running or in CrashLoopBackOff?
- OOMKilled or resource exhausted?
- Initialization errors?
- Recent panic/fatal logs?

#### 3.3 Check Storage Location (S3, GCS, Azure, etc.)

```bash
velero backup-location get
velero backup-location describe <location-name>
```

Look for:

- Credential status (Valid or Invalid)
- Phase (Available or Unavailable)
- If invalid, logs may contain auth errors (S3 access key, bucket policy, IAM, etc.)

#### 3.4 Check Volume Snapshot Location

```bash
velero snapshot-location get
velero snapshot-location describe <location-name>
```

Diagnose:

- Credential validity
- Provider availability
- Any configuration errors

#### 3.5 Check RBAC & Service Account

```bash
kubectl get clusterrolebinding | grep velero
kubectl get clusterrole | grep velero
kubectl describe sa -n velero velero
```

Look for:

- Necessary roles bound to Velero service account
- Permissions for `backups.velero.io`, `schedules.velero.io`, etc.
- Any missing API groups

#### 3.6 Check Velero Schedules

```bash
velero schedule get
velero schedule describe <schedule-name>
```

Report:

- Schedule status and last execution
- Any validation errors
- Next scheduled run time

### Common Issues & Diagnostics

| Symptom | Check | Root Cause Examples |
|---------|-------|-------------------|
| Backup stuck in **InProgress** | Pod logs, describe backup | Pod OOMKilled, provider rate limit, network partition |
| Backup **Failed** | Describe backup logs, storage location | Storage auth error, volume snapshot provider unavailable |
| **PartiallyFailed** | Describe backup, check failed resources | Individual namespace/resource failure (e.g., CRD missing) |
| No backups running (schedule exists) | Schedule describe, pod logs | Pod not healthy, schedule disabled, insufficient resources |
| Storage location **Unavailable** | Describe backup-location | Invalid credentials, bucket deleted, provider down |
| Snapshot location errors | Describe snapshot-location | Provider credentials invalid, snapshot quota exceeded |

## Output Format

Report findings as plain text with:

- **Current Status** — backup state, phase, errors
- **Diagnosis** — what went wrong (if applicable)
- **Evidence** — CLI output and logs supporting the diagnosis
- **Next Steps** — what to check or fix (e.g., "Verify AWS IAM key has S3 permissions") or "Contact storage provider"

Example:

```text
Backup: daily-2026-01-15
Status: InProgress for 3+ hours

DIAGNOSIS: Velero pod is memory-constrained
- Pod memory usage: 2.8Gi / 2Gi requested
- Events: OOMKilled 2 times in last hour

RECOMMENDATION: Increase memory limit for velero pod to 4Gi
```

## Prerequisites

- `velero` CLI installed and in PATH
- `kubectl` configured with access to cluster where Velero is deployed
- Velero must be installed in `velero` namespace (standard)
