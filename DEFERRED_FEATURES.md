# Deferred Features - Future Implementation

**Status**: Documented for future sprints
**Priority**: Medium-Low (Core features complete, these are enhancements)
**Dependencies**: External services and infrastructure

---

## Overview

The M4 parent dashboard backend is feature-complete. All user journeys are supported via APIs. The features below are **automation and delivery mechanisms** that enhance the experience but are not blocking for MVP launch.

---

## 1. Background Job Automation

### Purpose
Pre-generate summaries and reports so they're instantly available when parents open the app, rather than generating on-demand.

### Current Behavior
- ✅ Session summaries generated on first request (via SummaryService)
- ✅ Weekly reports generated on first request (via AnalyticsService)
- ✅ Results cached in database for subsequent requests
- ⏸️ No automated pre-generation

### What Needs Implementation

#### 1.1 Session Summary Auto-Generation
**Trigger**: 5 minutes after session ends
**Task**: Generate AI summary for completed sessions

```python
# Pseudocode
@schedule(trigger="session_ended", delay="5 minutes")
async def auto_generate_session_summary(session_id: str):
    summary = await summary_service.generate_session_summary(session_id)
    # Already cached by the service
```

**Benefit**: Parents see AI summaries immediately without waiting for generation

**Infrastructure Needed**:
- Celery or APScheduler
- Redis (for task queue)
- Session completion webhook/event

#### 1.2 Daily Summary Pre-Generation
**Trigger**: Every day at 8:00 PM (local time per parent)
**Task**: Generate daily summaries for all active children

```python
# Pseudocode
@schedule(cron="0 20 * * *")  # 8 PM daily
async def pre_generate_daily_summaries():
    children = await get_children_with_sessions_today()
    for child in children:
        summary = await analytics_service.get_daily_summary(child.id, date.today())
        # Already cached by the service
```

**Benefit**: Daily summary loads instantly when parent opens app

**Infrastructure Needed**:
- Cron scheduler
- Timezone-aware scheduling per parent

#### 1.3 Weekly Report Pre-Generation
**Trigger**: Every Monday at 6:00 AM (local time per parent)
**Task**: Generate weekly reports for all active children

```python
# Pseudocode
@schedule(cron="0 6 * * MON")  # 6 AM every Monday
async def pre_generate_weekly_reports():
    children = await get_all_active_children()
    for child in children:
        week = get_current_week_iso()  # e.g., "2025-W07"
        report = await analytics_service.get_weekly_report(child.id, week)
        # Already cached by the service
```

**Benefit**: Weekly report available immediately on Monday morning

**Infrastructure Needed**:
- Cron scheduler
- Timezone-aware scheduling

#### 1.4 Learning Patterns Computation (Optional)
**Trigger**: Every day at 2:00 AM
**Task**: Compute learning patterns for analytics

```python
# Pseudocode
@schedule(cron="0 2 * * *")  # 2 AM daily
async def compute_learning_patterns():
    children = await get_all_children()
    for child in children:
        patterns = await compute_patterns(child.id)
        await db.learning_patterns.update_one(
            {"child_id": child.id},
            {"$set": patterns},
            upsert=True
        )
```

**Benefit**: Advanced analytics (best time of day, engagement trends)

**Status**: Marked as "nice to have", not required

### Implementation Estimate
- **Setup**: 2 days (Celery + Redis + scheduler)
- **Jobs**: 1 day (implement 3 background tasks)
- **Testing**: 1 day (verify execution, error handling)
- **Total**: 4 days

### Tech Stack Options
1. **Celery + Redis** (recommended for production)
   - Pros: Robust, scalable, Python-native
   - Cons: Requires Redis infrastructure

2. **APScheduler** (lightweight alternative)
   - Pros: In-process, no external dependencies
   - Cons: Single-server only, lost on restart

3. **AWS Lambda + EventBridge** (serverless)
   - Pros: No infrastructure management
   - Cons: Vendor lock-in, cold starts

---

## 2. Email Integration

### Purpose
Send weekly digests and daily summaries to parents via email.

### Current Behavior
- ✅ Notification records created in database
- ✅ NotificationService methods exist for all types
- ⏸️ No actual email delivery

### What Needs Implementation

#### 2.1 Email Service Integration
**Services to evaluate**:
- SendGrid (recommended)
- AWS SES
- Mailgun
- Postmark

**Tasks**:
```python
# Add to NotificationService
async def send_email(
    to_email: str,
    subject: str,
    template: str,
    data: dict
):
    # Use SendGrid API
    message = Mail(
        from_email='noreply@idmo.app',
        to_emails=to_email,
        subject=subject,
        html_content=render_template(template, data)
    )
    await sg.send(message)
```

#### 2.2 Email Templates
**Templates needed**:
1. **Daily Summary Email**
   - Subject: "Today's learning summary for {child_name}"
   - Content: Session count, top highlight, link to full summary

2. **Weekly Digest Email**
   - Subject: "{child_name}'s Learning Highlights - Week of {date}"
   - Content: Wins, stats, what's next, attention items, link to full report

3. **Milestone Alert Email**
   - Subject: "🎉 {child_name} achieved a new milestone!"
   - Content: Milestone description, celebration message

4. **Misconception Alert Email**
   - Subject: "{child_name} needs help with {topic}"
   - Content: Misconception description, link to detail view

**Template Engine**: Jinja2 or SendGrid Dynamic Templates

#### 2.3 Email Triggers
Update NotificationService methods to call email service:

```python
async def send_daily_summary_notification(parent_id, child_id, ...):
    # Create notification record (already done)
    notification = await self.create_notification(...)

    # Get parent email
    parent = await db.parents.find_one({"parent_id": parent_id})

    # Check preferences
    prefs = await self.get_preferences(parent_id)
    if prefs.email_enabled and prefs.daily_summary:
        # Send email (NEW)
        await self.send_email(
            to_email=parent["email"],
            template="daily_summary",
            data={...}
        )
```

#### 2.4 Unsubscribe Mechanism
- Add unsubscribe links to all emails
- Update notification preferences when clicked
- Comply with email regulations (CAN-SPAM, GDPR)

### Implementation Estimate
- **SendGrid setup**: 0.5 days
- **Email templates**: 1 day (design + code 4 templates)
- **Integration**: 1 day (update NotificationService)
- **Testing**: 0.5 days (send test emails, verify delivery)
- **Unsubscribe flow**: 0.5 days
- **Total**: 3.5 days

### Costs
- SendGrid: Free tier (100 emails/day), then $15/month (40k emails/month)
- AWS SES: $0.10 per 1000 emails (very cheap at scale)

---

## 3. PDF Export

### Purpose
Export weekly reports as downloadable PDFs for sharing with family/tutors.

### Current Behavior
- ✅ Weekly report data fully available
- ✅ Placeholder endpoint exists: `POST /weekly-report/{week}/export`
- ⏸️ Returns "pending" status, no actual PDF generation

### What Needs Implementation

#### 3.1 PDF Generation Service
**Services to evaluate**:
1. **wkhtmltopdf** (open-source, self-hosted)
   - Pros: Free, full control
   - Cons: Requires server resources, maintenance

2. **DocRaptor** (SaaS)
   - Pros: Professional quality, no maintenance
   - Cons: $29/month (500 docs), usage-based pricing

3. **WeasyPrint** (Python library)
   - Pros: Pure Python, integrates easily
   - Cons: CSS rendering limitations

4. **Puppeteer/Chrome Headless** (via API)
   - Pros: Perfect HTML/CSS rendering
   - Cons: Resource-intensive

**Recommendation**: Start with WeasyPrint, migrate to DocRaptor if quality needed

#### 3.2 PDF Template
HTML template for weekly report:
- Header with child name, week dates
- Wins section with icons
- Activity summary with charts
- What's next section
- Needs attention section
- Detailed breakdown (optional)
- Footer with branding

#### 3.3 PDF Generation Flow
```python
@router.post("/children/{child_id}/weekly-report/{week}/export")
async def export_weekly_report(...):
    # Get report data
    report = await analytics_service.get_weekly_report(child_id, week)

    # Render HTML template
    html = render_template("weekly_report_pdf.html", report=report)

    # Generate PDF
    pdf = await pdf_service.generate_pdf(html)

    # Upload to S3 or file storage
    url = await storage.upload(pdf, f"reports/{child_id}/{week}.pdf")

    # Set expiration (7 days)
    expires_at = datetime.utcnow() + timedelta(days=7)

    # Update report with URL
    await db.weekly_reports.update_one(
        {"report_id": report.report_id},
        {"$set": {"export_url": url, "pdf_expires_at": expires_at}}
    )

    return {
        "status": "ready",
        "download_url": url,
        "expires_at": expires_at
    }
```

#### 3.4 Storage
- **S3** (recommended): Scalable, cheap ($0.023/GB/month)
- **Local filesystem**: Development only
- **CDN**: For faster downloads

### Implementation Estimate
- **PDF library setup**: 0.5 days (WeasyPrint)
- **PDF template design**: 1 day (HTML/CSS for print)
- **PDF generation logic**: 0.5 days
- **Storage integration**: 0.5 days (S3 + presigned URLs)
- **Testing**: 0.5 days (verify quality, test downloads)
- **Total**: 3 days

### Costs
- WeasyPrint: Free
- S3: ~$1/month for 1000s of PDFs
- DocRaptor (if needed): $29-99/month

---

## 4. Push Notifications

### Purpose
Send real-time push notifications to parent mobile devices.

### Current Behavior
- ✅ Notification records created in database
- ✅ NotificationService tracks sent notifications
- ⏸️ No push delivery to mobile devices

### What Needs Implementation

#### 4.1 Push Service Integration
**Services to evaluate**:
1. **Firebase Cloud Messaging (FCM)** (recommended)
   - Pros: Free, reliable, iOS + Android
   - Cons: Google dependency

2. **OneSignal** (SaaS)
   - Pros: Easy setup, multi-platform, free tier
   - Cons: Limited customization

3. **AWS SNS** (AWS-native)
   - Pros: Integrates with AWS ecosystem
   - Cons: More complex setup

**Recommendation**: FCM for MVP, migrate to OneSignal if needed

#### 4.2 Device Token Management
Add to parent profile:
```python
class ParentDocument:
    # ... existing fields
    device_tokens: List[str] = []  # FCM tokens from mobile devices
    push_enabled: bool = True
```

Update on app login (Flutter):
```dart
// Flutter code
final token = await FirebaseMessaging.instance.getToken();
await api.updateDeviceToken(parentId, token);
```

Backend endpoint:
```python
@router.post("/parents/{parent_id}/device-tokens")
async def register_device_token(parent_id: str, token: str, ...):
    await db.parents.update_one(
        {"parent_id": parent_id},
        {"$addToSet": {"device_tokens": token}}
    )
```

#### 4.3 Push Notification Sending
Update NotificationService:
```python
async def send_push_notification(
    parent_id: str,
    title: str,
    body: str,
    data: dict = None
):
    # Get device tokens
    parent = await db.parents.find_one({"parent_id": parent_id})

    # Check preferences
    prefs = await self.get_preferences(parent_id)
    if not prefs.push_enabled:
        return

    # Send via FCM
    for token in parent.get("device_tokens", []):
        message = messaging.Message(
            notification=messaging.Notification(
                title=title,
                body=body
            ),
            data=data,
            token=token
        )
        await messaging.send(message)
```

Update trigger methods to also send push:
```python
async def send_daily_summary_notification(...):
    # Create notification record
    notification = await self.create_notification(...)

    # Send push (NEW)
    if prefs.push_enabled:
        await self.send_push_notification(
            parent_id=parent_id,
            title="Today's learning summary",
            body=f"{session_count} conversations today",
            data={"notification_id": notification.notification_id}
        )
```

#### 4.4 Deep Linking
Configure deep links in push notifications:
```python
data = {
    "notification_id": notification_id,
    "action_url": f"/children/{child_id}/daily-summary",
    "click_action": "FLUTTER_NOTIFICATION_CLICK"
}
```

Flutter handles deep links and navigates to correct screen.

### Implementation Estimate
- **FCM setup**: 0.5 days (Firebase project, credentials)
- **Device token management**: 0.5 days (endpoints + storage)
- **Push integration**: 1 day (update NotificationService)
- **Flutter integration**: 1 day (FCM plugin, handlers)
- **Testing**: 0.5 days (iOS + Android)
- **Total**: 3.5 days

### Costs
- FCM: Free (unlimited notifications)
- OneSignal: Free tier (10k subscribers), then $9/month

---

## 5. Advanced Analytics (Optional - "Nice to Have")

These were explicitly marked as "skip nice to haves" but documented for completeness.

### 5.1 Learning Patterns
**What**: Analyze when child learns best, engagement trends
**APIs**: `GET /children/{id}/learning-patterns`
**Data**: best_time_of_day, avg_session_length, engagement_trend
**Status**: Deferred

### 5.2 Recommendations
**What**: Suggest tracks and skills based on interests/progress
**APIs**: `GET /children/{id}/recommendations`
**Data**: recommended_tracks, skills_to_focus, reasoning
**Status**: Deferred

**Estimate**: 5 days for both features
**Priority**: Low (parent dashboard works without these)

---

## Implementation Roadmap

### Phase 1: Background Jobs (4 days)
**Priority**: High (improves performance significantly)
**Blockers**: None
**Deliverables**:
- Celery + Redis setup
- Session summary auto-generation
- Daily summary pre-generation
- Weekly report pre-generation

### Phase 2: Email Integration (3.5 days)
**Priority**: High (completes Journey 8)
**Blockers**: None
**Deliverables**:
- SendGrid integration
- 4 email templates
- Email sending in NotificationService
- Unsubscribe flow

### Phase 3: PDF Export (3 days)
**Priority**: Medium (nice feature, not critical)
**Blockers**: None
**Deliverables**:
- WeasyPrint integration
- PDF template
- S3 storage for generated PDFs
- Download endpoint

### Phase 4: Push Notifications (3.5 days)
**Priority**: Medium (email covers it for now)
**Blockers**: Flutter app must be ready
**Deliverables**:
- FCM integration
- Device token management
- Push sending in NotificationService
- Deep linking

### Phase 5: Advanced Analytics (5 days)
**Priority**: Low (deferred indefinitely)
**Blockers**: More data needed for patterns
**Deliverables**:
- Learning patterns computation
- Recommendations engine

---

## Total Effort Estimate

| Feature | Days | Priority |
|---------|------|----------|
| Background Jobs | 4 | High |
| Email Integration | 3.5 | High |
| PDF Export | 3 | Medium |
| Push Notifications | 3.5 | Medium |
| Advanced Analytics | 5 | Low |
| **Total** | **19 days** | - |

**Recommendation**: Implement in order (Phase 1 → 2 → 3 → 4), skip Phase 5.

---

## Decision Log

**Date**: 2025-02-15
**Decision**: Defer all external service integrations (email, PDF, push) and background jobs
**Rationale**: Core functionality is complete via APIs. These are delivery/automation enhancements.
**Impact**: Parents can use all features via app, just without email/push delivery
**Next Review**: After Flutter MVP launch

---

## Notes

- All backend logic exists and works on-demand
- These features are about **automation** and **delivery channels**
- MVP is fully functional without them
- Can be added incrementally post-launch
- Each feature is independent (no dependencies between them)

---

**Status**: ✅ Documented and ready for future implementation
