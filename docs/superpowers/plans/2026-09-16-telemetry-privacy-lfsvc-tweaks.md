# Windows Telemetry, Privacy & lfsvc Tweaks Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add `lfsvc` to `services.txt` and integrate 5 Windows privacy/telemetry registry tweaks to `registry_tweaks.txt`, along with updating offline manual docs (`panduan_manual.txt`) and `README.md`.

**Architecture:** Data-driven extension where `Tweak.bat` dynamically processes the new entries in `services.txt` and `registry_tweaks.txt`.

**Spec:** `docs/superpowers/specs/2026-09-16-telemetry-privacy-lfsvc-tweaks-design.md`

## Global Constraints
- Preserve existing formatting and parsing logic.
- Ensure all 5 registry tweaks use standard pipe-delimited format.
- Update documentation and README to reflect the 51 services and new privacy features.

---

### Task 1: Add `lfsvc` to `services.txt`

**Files:**
- Modify: `services.txt`

- [ ] **Step 1: Add `lfsvc` to `services.txt`**
- [ ] **Step 2: Verify `services.txt` line count (51 lines)**

---

### Task 2: Add 5 Privacy & Telemetry Tweaks to `registry_tweaks.txt`

**Files:**
- Modify: `registry_tweaks.txt`

- [ ] **Step 1: Append the 5 registry entries**
- [ ] **Step 2: Verify syntax and pipe delimiters**

---

### Task 3: Update `panduan_manual.txt` and `README.md`

**Files:**
- Modify: `panduan_manual.txt`
- Modify: `README.md`

- [ ] **Step 1: Add Privacy & Telemetry section in `panduan_manual.txt`**
- [ ] **Step 2: Update `README.md` table and features**

---

### Task 4: Verification & Git Commit

**Files:**
- Test execution and git commit
