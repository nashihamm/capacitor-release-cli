# Rollback Procedure

Langkah-langkah untuk rollback release jika ada masalah critical.

---

## When to Rollback

### Critical Issues (Immediate Rollback)
- ❌ App crashes on launch for majority of users
- ❌ Payment system broken
- ❌ Data loss or corruption
- ❌ Security vulnerability discovered
- ❌ Crash-free rate drops below 95%

### Major Issues (Consider Rollback)
- ⚠️ Core feature completely broken
- ⚠️ Crash-free rate 95-98%
- ⚠️ Multiple user complaints about same issue
- ⚠️ ANR rate significantly increased

### Minor Issues (Don't Rollback)
- ✅ UI glitches (non-blocking)
- ✅ Minor feature bugs
- ✅ Crash-free rate >98%
- ✅ Issues affecting <5% of users

---

## Rollback Steps

### 1. Immediate Action (5 minutes)

#### Play Console
1. Login to [Play Console](https://play.google.com/console)
2. Navigate to: Production → Releases
3. Find current release
4. Click "Halt rollout" (stops at current percentage)
5. Notify team immediately

#### Communication
```
Subject: URGENT - Production Rollback Initiated

Issue: [Brief description]
Affected: [X% of users]
Action: Halted rollout at X%
Next: Investigating & preparing rollback

Status updates every 30 minutes.
```

### 2. Assess Situation (10 minutes)

#### Gather Data
- [ ] Check Firebase Crashlytics for crash reports
- [ ] Check Play Console for ANR reports
- [ ] Read user reviews (last 24h)
- [ ] Check analytics for drop in key metrics
- [ ] Reproduce issue if possible

#### Decision Matrix
```
Crash-free rate <95% → ROLLBACK NOW
Payment broken → ROLLBACK NOW
Data loss → ROLLBACK NOW
Security issue → ROLLBACK NOW

Crash-free rate 95-98% → Assess impact
Core feature broken → Assess impact
UI bugs only → DON'T ROLLBACK, prepare hotfix
```

### 3. Execute Rollback (5 minutes)

#### Play Console
1. Production → Releases
2. Click "Rollback" button
3. Select previous stable version
4. Confirm rollback
5. Wait for rollback to complete (usually instant)

#### Verify
- [ ] Check Play Console shows previous version as active
- [ ] Verify rollout percentage
- [ ] Monitor crash reports (should decrease)

### 4. Communication (Ongoing)

#### Internal Team
```
Subject: Rollback Complete - vX.Y.Z

Status: ✅ Rolled back to vX.Y.Z-1
Reason: [Description]
Impact: [X% of users affected]
Next Steps:
1. Root cause analysis
2. Fix preparation
3. Testing
4. Hotfix release ETA: [Time]
```

#### Boss
```
Pak, update status rollback:

✅ Rollback selesai ke version sebelumnya
📊 Impact: X% users affected
🔍 Sedang investigate root cause
⏰ Hotfix ETA: [Time]

Akan update lagi dalam 1 jam.
```

#### Users (if needed)
```
Play Store Release Notes:

We've identified an issue in the latest update and 
have rolled back to the previous stable version. 
We're working on a fix and will release an update soon.

Thank you for your patience!
```

---

## Post-Rollback Actions

### Immediate (1 hour)

#### Root Cause Analysis
- [ ] Identify what caused the issue
- [ ] Why wasn't it caught in testing?
- [ ] What data/logs are available?
- [ ] Can we reproduce locally?

#### Document
```markdown
## Rollback Report - vX.Y.Z

**Date:** YYYY-MM-DD HH:MM
**Version Rolled Back:** vX.Y.Z
**Rolled Back To:** vX.Y.Z-1
**Duration:** X hours in production
**Users Affected:** ~X% (estimated Y users)

### Issue Description
[Detailed description of what went wrong]

### Root Cause
[What caused the issue]

### Why Not Caught in Testing
[Honest assessment]

### Impact
- Crashes: X
- User complaints: Y
- Revenue impact: $Z (if applicable)

### Actions Taken
1. Halted rollout at X%
2. Rolled back to previous version
3. Notified team & stakeholders
4. Began root cause analysis

### Prevention for Future
1. [Action item 1]
2. [Action item 2]
3. [Action item 3]
```

### Short Term (24 hours)

#### Prepare Hotfix
- [ ] Fix the bug locally
- [ ] Add test to prevent regression
- [ ] Test thoroughly on multiple devices
- [ ] Prepare hotfix release (vX.Y.Z+1)

#### Enhanced Testing
- [ ] Add test case for this scenario
- [ ] Test on more device configurations
- [ ] Longer soak test before release

### Long Term (1 week)

#### Process Improvement
- [ ] Update RELEASE-CHECKLIST.md with new checks
- [ ] Improve testing procedures
- [ ] Consider adding automated tests
- [ ] Review rollout strategy

#### Team Retrospective
- What went well?
- What went wrong?
- What can we improve?
- Action items with owners

---

## Rollback Checklist

### Pre-Rollback
- [ ] Confirmed issue is critical
- [ ] Gathered evidence (crashes, reports)
- [ ] Notified team
- [ ] Documented issue

### During Rollback
- [ ] Halted current rollout
- [ ] Executed rollback in Play Console
- [ ] Verified rollback successful
- [ ] Monitored metrics

### Post-Rollback
- [ ] Communicated to stakeholders
- [ ] Root cause analysis completed
- [ ] Rollback report written
- [ ] Hotfix prepared
- [ ] Process improvements identified

---

## Prevention Strategies

### Better Testing
1. Test on more devices (especially low-end)
2. Test on different Android versions
3. Test with poor network conditions
4. Test edge cases

### Staged Rollout (Already doing this!)
- Start at 10% to limit impact
- Monitor closely before increasing
- Have clear success criteria

### Monitoring
- Firebase Crashlytics alerts
- Play Console ANR monitoring
- User review monitoring
- Analytics anomaly detection

### Code Review
- Peer review all changes
- Focus on critical paths (payment, auth)
- Check for common pitfalls

---

## Emergency Contacts

### Team
- Developer: [Phone/Telegram]
- Boss: [Phone/Telegram]
- Support: [Email/Phone]

### External
- Firebase Support: [Link]
- Play Console Support: [Link]

---

## Quick Reference

### Play Console Rollback
```
1. play.google.com/console
2. Production → Releases
3. Halt rollout
4. Rollback button
5. Confirm
```

### Check Crash Rate
```
1. Firebase Console
2. Crashlytics
3. Check crash-free rate
4. Filter by version
```

### Communication Template
```
URGENT: Rollback vX.Y.Z

Issue: [1 sentence]
Action: Rolled back to vX.Y.Z-1
Impact: X% users
ETA Fix: [Time]
```

---

## Lessons Learned Template

After each rollback, document:

```markdown
## Rollback Lessons - vX.Y.Z

### What Happened
[Brief description]

### Root Cause
[Technical details]

### What We Learned
1. [Lesson 1]
2. [Lesson 2]

### What We'll Do Differently
1. [Action 1]
2. [Action 2]

### Updated Processes
- [ ] RELEASE-CHECKLIST.md updated
- [ ] Testing procedures improved
- [ ] Monitoring enhanced
```

---

Remember: Rollbacks are not failures, they're safety nets. 
Better to rollback quickly than let users suffer!
