# VARADHI Articles System Guide

This document explains the complete articles/news system for backend, admin, and frontend integration.

## 1. System Overview

VARADHI articles system supports:

- Home news feed
- Main news feed
- Local news feed
- Breaking news filtering
- Featured articles
- Article detail page
- Article recommendations
- Recommendation impression/click/dwell tracking
- Admin article creation and editing
- Thumbnail URL and thumbnail file upload
- Article publish/archive workflow
- Optional TTS generation

Public users can read news before login. JWT is only needed for admin/contributor write APIs and user-private features.

## 2. Response Envelope

Runtime APIs use this envelope:

```json
{
  "data": {},
  "meta": {},
  "errors": null
}
```

List APIs return:

```json
{
  "data": [],
  "meta": {},
  "errors": null
}
```

Paginated APIs return pagination info in `meta`:

```json
{
  "data": [],
  "meta": {
    "count": 20,
    "next": "http://127.0.0.1:8000/api/v1/articles/feed/?cursor=abc",
    "previous": null
  },
  "errors": null
}
```

## 3. Public Article APIs

These APIs are public. No JWT is required.

### 3.1 Home / Article Feed

```http
GET /api/v1/articles/feed/
```

Purpose: Main home feed and article list.

Basic request:

```http
GET /api/v1/articles/feed/?page_size=20
```

Local feed:

```http
GET /api/v1/articles/feed/?scope=local&state=Telangana&district=Suryapet&subdistrict=Suryapet%20Rural&village=Kesaram&page_size=20
```

Breaking news:

```http
GET /api/v1/articles/feed/?breaking=true&page_size=20
```

Category feed:

```http
GET /api/v1/articles/feed/?category=politics&page_size=20
```

Language feed:

```http
GET /api/v1/articles/feed/?lang=te&page_size=20
```

Query params:

| Param | Type | Required | Example | Use |
| --- | --- | --- | --- | --- |
| `lang` | string | No | `en`, `te` | Language |
| `category` | string | No | `politics` | Category slug |
| `breaking` | boolean | No | `true` | Breaking-only feed |
| `scope` | string | No | `main`, `local` | Broad or local feed |
| `state` | string | No | `Telangana` | Location ranking/filter |
| `district` | string | No | `Suryapet` | District news |
| `city` | string | No | `Suryapet` | City |
| `subdistrict` | string | No | `Suryapet Rural` | Mandal/subdistrict |
| `village` | string | No | `Kesaram` | Village |
| `latitude` | number | No | `17.3850` | Proximity ranking if available |
| `longitude` | number | No | `78.4867` | Proximity ranking if available |
| `cursor` | string | No | cursor token | Pagination |
| `page_size` | integer | No | `20` | Items per page |

Local filtering behavior:

- `scope=local` is the strict local-news mode.
- Send the most specific available location from the app profile/device: `village`, `subdistrict`, `city`, `district`, `state`.
- When `village` is sent, backend first filters village-level news, then narrows by district/state if provided.
- When `subdistrict` is sent without village, backend filters mandal/subdistrict-level news.
- If imported/provider articles do not have structured `village` or `subdistrict` metadata, backend also checks `location_tags` on PostgreSQL and article text fields (`title`, `summary`, `content`) as a fallback.
- `scope=main` is broad main-news mode. It may still use location for ranking, but it is not a strict district/village filter.

Response:

```json
{
  "data": [
    {
      "id": "5ec4043a-6e56-4087-a617-a14818151939",
      "title": "Hyderabad Metro services extended",
      "slug": "hyderabad-metro-services-extended",
      "summary": "Metro services will run longer for festival traffic.",
      "thumbnail_url": "https://cdn.varadhi.example.com/articles/metro.jpg",
      "category": {
        "id": "7c7b120a-6b79-4926-972e-e08ba616ec9e",
        "name": "General",
        "slug": "general",
        "display_name": "General",
        "icon_url": "",
        "color_hex": "#1A237E",
        "sort_order": 0
      },
      "author_name": "VARADHI News",
      "source_name": "VARADHI Desk",
      "language": "en",
      "is_featured": true,
      "is_breaking": true,
      "is_bookmarked": false,
      "share_url": null,
      "read_time_minutes": 1,
      "view_count": 0,
      "published_at": "2026-07-15T10:00:00+05:30",
      "state": "Telangana",
      "district": "Suryapet",
      "village": "Kesaram",
      "subdistrict": "Suryapet Rural",
      "is_regional": true,
      "priority_score": 100,
      "location_tags": ["Telangana", "Suryapet", "Kesaram"]
    }
  ],
  "meta": {
    "count": 20,
    "next": null,
    "previous": null
  },
  "errors": null
}
```

Important frontend notes:

- Feed does not include `content`.
- Use `slug` to open detail.
- `is_bookmarked` is `false` for guests.
- `share_url` is currently always `null`.
- Use `meta.next` for infinite scroll.

### 3.2 Featured Articles

```http
GET /api/v1/articles/featured/
```

Purpose: Top carousel/highlighted articles.

Request:

```http
GET /api/v1/articles/featured/?lang=te
```

Response fields are the same as feed article cards.

### 3.3 Article Detail

```http
GET /api/v1/articles/{slug}/
```

Example:

```http
GET /api/v1/articles/hyderabad-metro-services-extended/
```

Purpose: Full article detail screen.

Response:

```json
{
  "data": {
    "id": "5ec4043a-6e56-4087-a617-a14818151939",
    "title": "Hyderabad Metro services extended",
    "slug": "hyderabad-metro-services-extended",
    "summary": "Metro services will run longer for festival traffic.",
    "content": "Full article body content for the admin-created news story.",
    "thumbnail_url": "https://cdn.varadhi.example.com/articles/metro.jpg",
    "category": {
      "id": "7c7b120a-6b79-4926-972e-e08ba616ec9e",
      "name": "General",
      "slug": "general",
      "display_name": "General",
      "icon_url": "",
      "color_hex": "#1A237E",
      "sort_order": 0
    },
    "author_name": "VARADHI News",
    "source_url": "",
    "source_name": "VARADHI Desk",
    "source_logo_url": "",
    "language": "en",
    "is_featured": false,
    "is_breaking": true,
    "seo_title": "Hyderabad Metro services extended",
    "seo_description": "Metro services will run longer for festival traffic.",
    "seo_tags": ["hyderabad", "metro"],
    "read_time_minutes": 2,
    "view_count": 20,
    "published_at": "2026-07-15T10:00:00+05:30",
    "is_bookmarked": false,
    "share_url": null,
    "village": "Madhapur",
    "subdistrict": "Serilingampally",
    "tts_url": ""
  },
  "meta": {},
  "errors": null
}
```

Backend behavior:

- Detail endpoint increments article view count.
- Authenticated requests can record reading history for recommendations.
- Guest requests are cached for a short time.

### 3.4 Recommendations

```http
GET /api/v1/articles/recommendations/
```

Purpose: Recommended articles for detail screen or home recommendations.

Request:

```http
GET /api/v1/articles/recommendations/?limit=10&lang=te&state=Telangana&district=Suryapet
```

Query params:

| Param | Example |
| --- | --- |
| `limit` | `10` |
| `lang` | `te` |
| `state` | `Telangana` |
| `district` | `Suryapet` |
| `city` | `Suryapet` |
| `subdistrict` | `Suryapet Rural` |
| `village` | `Kesaram` |
| `category` | `politics` |

Response: same as feed article, plus:

```json
{
  "tts_url": ""
}
```

Authenticated users receive personalized recommendations. Guests receive public/local/trending fallback recommendations.

## 4. Recommendation Tracking APIs

These APIs are public.

For guest users, send a stable `session_id`.

### 4.1 Track Recommendation Impression

```http
POST /api/v1/articles/recommendation/impression/
```

Payload:

```json
{
  "article_id": "5ec4043a-6e56-4087-a617-a14818151939",
  "session_id": "device-session-123"
}
```

### 4.2 Track Recommendation Click

```http
POST /api/v1/articles/recommendation/click/
```

Payload:

```json
{
  "article_id": "5ec4043a-6e56-4087-a617-a14818151939",
  "session_id": "device-session-123"
}
```

### 4.3 Track Article Dwell Time

```http
POST /api/v1/articles/recommendation/dwell/
```

Payload:

```json
{
  "article_id": "5ec4043a-6e56-4087-a617-a14818151939",
  "seconds": 25,
  "session_id": "device-session-123"
}
```

Response:

```json
{
  "data": {
    "status": "ok"
  },
  "meta": {},
  "errors": null
}
```

Frontend usage:

- Send impression when recommendation card becomes visible.
- Send click when user taps recommendation.
- Send dwell time when user exits article detail.

## 5. TTS APIs

TTS is optional for frontend.

### 5.1 Generate TTS

```http
POST /api/v1/articles/tts/
```

Payload:

```json
{
  "content": "Article text to convert to speech",
  "language": "te",
  "object_type": "article",
  "object_id": "5ec4043a-6e56-4087-a617-a14818151939"
}
```

Cached response:

```json
{
  "data": {
    "id": "2b570db3-41ec-46ac-83d3-77f913d7a2e8",
    "content_hash": "03f53d4c6a7d",
    "language": "te",
    "file_url": "https://cdn.varadhi.example.com/tts/article.mp3",
    "status": "success"
  },
  "meta": {},
  "errors": null
}
```

Async response:

```json
{
  "data": {
    "task_id": "celery-task-id",
    "status_url": "https://api.example.com/api/v1/articles/tts/status/celery-task-id/",
    "queue": "high_priority"
  },
  "meta": {},
  "errors": null
}
```

### 5.2 TTS Status

```http
GET /api/v1/articles/tts/status/{task_id}/
```

Success:

```json
{
  "data": {
    "task_id": "celery-task-id",
    "state": "SUCCESS",
    "tts_id": "2b570db3-41ec-46ac-83d3-77f913d7a2e8",
    "file_url": "https://cdn.varadhi.example.com/tts/article.mp3"
  },
  "meta": {},
  "errors": null
}
```

## 6. Contributor Article Create API

This API requires contributor/admin JWT.

```http
POST /api/v1/articles/
Authorization: Bearer <access_token>
Content-Type: application/json
```

Payload:

```json
{
  "title": "Hyderabad Metro services extended",
  "summary": "Metro services will run longer for festival traffic.",
  "content": "Full article body content for the news story.",
  "thumbnail_url": "https://cdn.varadhi.example.com/articles/metro.jpg",
  "category": "2d35a2f8-0e71-45c0-a2d1-fec74ec1b7ff",
  "language": "en",
  "status": "published",
  "scheduled_at": null,
  "is_featured": false,
  "is_breaking": true,
  "state": "Telangana",
  "district": "Hyderabad",
  "city": "Hyderabad",
  "village": "Madhapur",
  "subdistrict": "Serilingampally",
  "priority_score": 10,
  "location_tags": ["Telangana", "Hyderabad", "Madhapur", "Serilingampally"],
  "seo_title": "Hyderabad Metro services extended",
  "seo_description": "Metro services will run longer for festival traffic.",
  "seo_tags": ["hyderabad", "metro"],
  "source_url": "",
  "source_name": "VARADHI Desk"
}
```

Multipart thumbnail upload is supported:

```text
thumbnail_upload=<image file>
```

Rules:

- Use either `thumbnail_url` or `thumbnail_upload`.
- If `thumbnail_upload` is sent, uploaded image is saved and used as `thumbnail_url`.
- Allowed image formats: JPG, JPEG, PNG, WEBP.
- `status="scheduled"` requires future `scheduled_at`.

## 7. Admin Article APIs

Admin article APIs are under:

```http
/admin/api/articles/
```

All admin APIs require admin JWT.

### 7.1 List Articles

```http
GET /admin/api/articles/
Authorization: Bearer <admin_access_token>
```

Filters:

| Param | Example |
| --- | --- |
| `status` | `draft`, `published`, `scheduled`, `archived` |
| `author` | user UUID |
| `created_at` | `2026-07-15` |
| `cursor` | cursor token |

Response:

```json
{
  "data": [
    {
      "id": "5ec4043a-6e56-4087-a617-a14818151939",
      "title": "Hyderabad Metro services extended",
      "slug": "hyderabad-metro-services-extended",
      "status": "published",
      "author_email": "admin@varadhi.com",
      "category_name": "General",
      "language": "en",
      "is_breaking": true,
      "is_featured": false,
      "created_at": "2026-07-15T10:00:00+05:30",
      "updated_at": "2026-07-15T10:00:00+05:30"
    }
  ],
  "meta": {
    "count": 20,
    "next": null,
    "previous": null
  },
  "errors": null
}
```

### 7.2 Create Article

```http
POST /admin/api/articles/
Authorization: Bearer <admin_access_token>
Content-Type: application/json
```

Payload:

```json
{
  "title": "Hyderabad Metro services extended",
  "summary": "Metro services will run longer for festival traffic.",
  "content": "Full article body content for the admin-created news story.",
  "thumbnail_url": "https://cdn.varadhi.example.com/articles/metro.jpg",
  "category": "2d35a2f8-0e71-45c0-a2d1-fec74ec1b7ff",
  "language": "en",
  "status": "published",
  "scheduled_at": null,
  "is_featured": false,
  "is_breaking": true,
  "state": "Telangana",
  "district": "Hyderabad",
  "city": "Hyderabad",
  "village": "Madhapur",
  "subdistrict": "Serilingampally",
  "priority_score": 10,
  "location_tags": ["Telangana", "Hyderabad", "Madhapur", "Serilingampally"],
  "seo_title": "Hyderabad Metro services extended",
  "seo_description": "Metro services will run longer for festival traffic.",
  "seo_tags": ["hyderabad", "metro"],
  "source_url": "",
  "source_name": "VARADHI Desk"
}
```

Multipart payload:

```text
title=Hyderabad Metro services extended
summary=Metro services will run longer for festival traffic.
content=Full article body content for the admin-created news story.
thumbnail_upload=<image file>
category=2d35a2f8-0e71-45c0-a2d1-fec74ec1b7ff
language=en
status=published
is_featured=false
is_breaking=true
state=Telangana
district=Hyderabad
city=Hyderabad
village=Madhapur
subdistrict=Serilingampally
priority_score=10
location_tags=["Telangana","Hyderabad","Madhapur","Serilingampally"]
source_name=VARADHI Desk
```

### 7.3 Get Article Detail For Admin

```http
GET /admin/api/articles/{article_id}/
Authorization: Bearer <admin_access_token>
```

Response:

```json
{
  "data": {
    "id": "5ec4043a-6e56-4087-a617-a14818151939",
    "title": "Hyderabad Metro services extended",
    "slug": "hyderabad-metro-services-extended",
    "summary": "Metro services will run longer for festival traffic.",
    "content": "Full article body content.",
    "thumbnail_url": "https://cdn.varadhi.example.com/articles/metro.jpg",
    "category": "2d35a2f8-0e71-45c0-a2d1-fec74ec1b7ff",
    "category_name": "General",
    "author_email": "admin@varadhi.com",
    "language": "en",
    "status": "published",
    "is_featured": false,
    "is_breaking": true,
    "scheduled_at": null,
    "published_at": "2026-07-15T10:00:00+05:30",
    "seo_title": "Hyderabad Metro services extended",
    "seo_description": "Metro services will run longer for festival traffic.",
    "seo_tags": ["hyderabad", "metro"],
    "source_url": "",
    "source_name": "VARADHI Desk",
    "state": "Telangana",
    "district": "Hyderabad",
    "city": "Hyderabad",
    "village": "Madhapur",
    "subdistrict": "Serilingampally",
    "priority_score": 10,
    "created_at": "2026-07-15T10:00:00+05:30",
    "updated_at": "2026-07-15T10:00:00+05:30"
  },
  "meta": {},
  "errors": null
}
```

### 7.4 Update Article

```http
PATCH /admin/api/articles/{article_id}/
Authorization: Bearer <admin_access_token>
Content-Type: application/json
```

Payload:

```json
{
  "title": "Updated article title",
  "summary": "Updated summary",
  "content": "Updated content",
  "thumbnail_url": "https://cdn.varadhi.example.com/articles/updated.jpg",
  "category": "2d35a2f8-0e71-45c0-a2d1-fec74ec1b7ff",
  "language": "te",
  "is_featured": true,
  "is_breaking": false,
  "state": "Telangana",
  "district": "Suryapet",
  "city": "Suryapet",
  "village": "Kesaram",
  "subdistrict": "Suryapet Rural",
  "priority_score": 20,
  "seo_title": "Updated SEO title",
  "seo_description": "Updated SEO description",
  "seo_tags": ["suryapet", "local"],
  "source_name": "VARADHI Desk"
}
```

Multipart update can use:

```text
thumbnail_upload=<new image file>
```

### 7.5 Article Workflow Actions

Approve:

```http
POST /admin/api/articles/{article_id}/approve/
Authorization: Bearer <admin_access_token>
```

Reject:

```http
POST /admin/api/articles/{article_id}/reject/
Authorization: Bearer <admin_access_token>
```

Publish:

```http
POST /admin/api/articles/{article_id}/publish/
Authorization: Bearer <admin_access_token>
```

Archive:

```http
POST /admin/api/articles/{article_id}/archive/
Authorization: Bearer <admin_access_token>
```

Payload:

```json
{
  "notes": "Approved by editor"
}
```

Important:

- There is no admin article DELETE API currently.
- Use archive action instead of delete.
- Publishing invalidates feed cache.

## 8. Thumbnail Upload URL API

```http
POST /admin/api/articles/thumbnail-upload-url/
Authorization: Bearer <admin_access_token>
Content-Type: application/json
```

Purpose: Get direct upload URL for article thumbnail.

Payload:

```json
{
  "filename": "metro.jpg",
  "content_type": "image/jpeg"
}
```

Response:

```json
{
  "data": {
    "upload_url": "https://s3-presigned-url",
    "fields": {},
    "file_url": "https://cdn.varadhi.example.com/articles/thumbnails/metro.jpg",
    "key": "articles/thumbnails/uuid.jpg",
    "expires_in": 3600,
    "max_size_bytes": 5242880
  },
  "meta": {},
  "errors": null
}
```

Allowed content types:

```text
image/jpeg
image/png
image/webp
```

Admin frontend flow:

1. Request upload URL.
2. Upload image directly to S3/presigned URL.
3. Use returned `file_url` as `thumbnail_url` in create/update article payload.

Alternative:

Use multipart `thumbnail_upload` directly in article create/update.

## 9. Frontend Workflow

### 9.1 Home Feed

1. Call:

```http
GET /api/v1/articles/feed/?page_size=20
```

2. Render article card:
   - `thumbnail_url`
   - `title`
   - `summary`
   - `category.display_name`
   - `published_at`
   - `is_breaking`
   - `is_bookmarked`

3. Use `slug` for detail navigation.
4. Use `meta.next` for infinite scroll.

### 9.2 Local News

Call:

```http
GET /api/v1/articles/feed/?scope=local&state=Telangana&district=Suryapet&subdistrict=Suryapet%20Rural&village=Kesaram&page_size=20
```

Frontend location priority:

1. If village is available, send `state`, `district`, `subdistrict`, and `village`.
2. If village is not available, send `state`, `district`, and `subdistrict`.
3. If subdistrict is not available, send `state`, `district`, and `city`.
4. If only district is available, send `state` and `district`.
5. If only state is available, send `state`.

Important:

- Use `scope=local` for Local News tab.
- Use `scope=main` for Main News tab.
- Do not use `scope=main` when the screen must show only village/district-specific news.

If response data is empty:

- show empty state, or
- fallback to main feed:

```http
GET /api/v1/articles/feed/?scope=main&page_size=20
```

### 9.3 Breaking News

```http
GET /api/v1/articles/feed/?breaking=true&page_size=20
```

### 9.4 Category News

```http
GET /api/v1/articles/feed/?category=sports&page_size=20
```

### 9.5 Article Detail

```http
GET /api/v1/articles/{slug}/
```

Use `content` from detail API only.

### 9.6 Recommendations

```http
GET /api/v1/articles/recommendations/?limit=10&state=Telangana&district=Suryapet
```

Show below article detail.

## 10. React Native / Flutter Logic

### 10.1 Fetch Feed

```js
async function getFeed({ cursor, location }) {
  const params = new URLSearchParams({
    page_size: "20",
    scope: "local",
  });

  if (cursor) params.append("cursor", cursor);
  if (location.state) params.append("state", location.state);
  if (location.district) params.append("district", location.district);
  if (location.city) params.append("city", location.city);
  if (location.subdistrict) params.append("subdistrict", location.subdistrict);
  if (location.village) params.append("village", location.village);

  const res = await fetch(`${API_BASE_URL}/api/v1/articles/feed/?${params.toString()}`);
  const json = await res.json();

  return {
    articles: json.data || [],
    next: json.meta?.next || null,
  };
}
```

### 10.2 Fetch Article Detail

```js
async function getArticleDetail(slug) {
  const res = await fetch(`${API_BASE_URL}/api/v1/articles/${slug}/`);
  const json = await res.json();
  return json.data;
}
```

### 10.3 Infinite Scroll

```js
async function loadNextPage(nextUrl) {
  if (!nextUrl) return { articles: [], next: null };
  const res = await fetch(nextUrl);
  const json = await res.json();
  return {
    articles: json.data || [],
    next: json.meta?.next || null,
  };
}
```

## 11. Admin Frontend Workflow

### 11.1 Create Article With URL Thumbnail

1. Admin fills article form.
2. Frontend sends JSON to:

```http
POST /admin/api/articles/
```

3. Use `thumbnail_url`.

### 11.2 Create Article With File Thumbnail

Option A: multipart direct create:

```http
POST /admin/api/articles/
Content-Type: multipart/form-data
```

Fields include `thumbnail_upload`.

Option B: presigned upload:

1. Call:

```http
POST /admin/api/articles/thumbnail-upload-url/
```

2. Upload file to returned `upload_url`.
3. Use returned `file_url` as `thumbnail_url`.
4. Create article with JSON.

### 11.3 Edit Article

```http
PATCH /admin/api/articles/{article_id}/
```

Send only changed fields.

### 11.4 Publish / Archive

Use workflow action endpoints:

```http
POST /admin/api/articles/{article_id}/publish/
POST /admin/api/articles/{article_id}/archive/
```

## 12. Error Examples

Validation error:

```json
{
  "data": null,
  "meta": {},
  "errors": {
    "code": 400,
    "message": "Validation error",
    "details": {
      "scheduled_at": "scheduled_at is required when status is \"scheduled\"."
    }
  }
}
```

Not found:

```json
{
  "data": null,
  "meta": {},
  "errors": {
    "code": 404,
    "message": "Article \"missing-slug\" not found.",
    "details": {
      "detail": "Article \"missing-slug\" not found."
    }
  }
}
```

Unauthorized admin:

```json
{
  "data": null,
  "meta": {},
  "errors": {
    "code": 401,
    "message": "Authentication credentials were not provided.",
    "details": {
      "detail": "Authentication credentials were not provided."
    }
  }
}
```

## 13. Important Notes

- Public feed/detail APIs do not require login.
- Admin/contributor create APIs require JWT.
- Feed API does not include `content`.
- Detail API includes `content`.
- `share_url` is currently `null`.
- `is_bookmarked` is `false` for guest users.
- Use `slug` for public detail.
- Use `id` for admin update/workflow.
- Use `thumbnail_upload` if admin has a local file.
- Use `thumbnail_url` if admin already has CDN/S3 URL.
- Use archive action instead of delete.
- Send full location fields for local news ranking.
- For strict local filtering, frontend must use `scope=local`.
- `scope=main` intentionally returns broader news and should not be treated as village/district-only.

## 14. API Mapping

| Screen | API |
| --- | --- |
| Home feed | `GET /api/v1/articles/feed/` |
| Local news | `GET /api/v1/articles/feed/?scope=local&state=&district=&subdistrict=&village=` |
| Breaking news | `GET /api/v1/articles/feed/?breaking=true` |
| Category news | `GET /api/v1/articles/feed/?category=<slug>` |
| Featured carousel | `GET /api/v1/articles/featured/` |
| Article detail | `GET /api/v1/articles/{slug}/` |
| Recommendations | `GET /api/v1/articles/recommendations/` |
| TTS generate | `POST /api/v1/articles/tts/` |
| Admin article list | `GET /admin/api/articles/` |
| Admin article create | `POST /admin/api/articles/` |
| Admin article update | `PATCH /admin/api/articles/{article_id}/` |
| Admin publish | `POST /admin/api/articles/{article_id}/publish/` |
| Admin archive | `POST /admin/api/articles/{article_id}/archive/` |
