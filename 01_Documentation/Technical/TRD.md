# Technical Requirements Document — PetrolPartner

## 1. Purpose

This document defines the technical requirements, technology stack, engineering standards, infrastructure and implementation principles for PetrolPartner V1.0.

The technical architecture is designed around:

* Performance
* Reliability
* Security
* Scalability
* Maintainability
* Efficient GPS and realtime communication
* Cost-conscious infrastructure
* Cross-platform mobile development

---

## 2. Technology Stack

### 2.1 Mobile Application

**Framework:** Flutter
**Language:** Dart

The mobile application will support:

* Android
* iOS

Flutter will be used as the primary cross-platform framework.

The application must be optimized for:

* Fast startup
* Smooth UI rendering
* Efficient memory usage
* Efficient GPS usage
* Low battery consumption
* Low unnecessary network usage
* Good performance on mid-range Android devices

---

### 2.2 Backend

**Framework:** NestJS
**Language:** TypeScript
**HTTP Platform:** Fastify

The backend will initially use a **modular monolith architecture**.

The backend will contain separate logical modules while remaining deployable as a unified application.

Core modules include:

* Authentication
* Users
* Profiles
* Vehicles
* Rides
* Ride Requests
* Matching
* Locations
* Payments
* Notifications
* Chat
* Safety
* Ratings
* Verification
* Admin
* Realtime
* Common infrastructure

---

## 3. API Architecture

The application will use two primary communication mechanisms.

### REST API

REST will handle standard business operations such as:

* Registration
* Login
* Profile management
* Vehicle management
* Ride creation
* Ride search
* Ride requests
* Ride acceptance/rejection
* Payments
* Ratings
* Verification
* Ride history

API version:

```text
/api/v1/
```

Examples:

```text
/api/v1/auth
/api/v1/users
/api/v1/vehicles
/api/v1/rides
/api/v1/payments
/api/v1/ratings
```

### WebSocket

WebSockets will handle realtime functionality such as:

* Live location
* Ride status changes
* Chat
* Safety events
* Realtime ride events
* Relevant realtime notifications

---

## 4. Database

### Primary Database

**PostgreSQL**

PostgreSQL will be the source of truth for persistent application data.

It will store:

* Users
* Profiles
* Vehicles
* Rides
* Ride Requests
* Payments
* Ratings
* Reviews
* Notifications
* Chat messages
* Verification metadata
* Safety events
* Audit records

### Geospatial Database

**PostGIS**

PostGIS will be used with PostgreSQL for location-aware operations such as:

* Nearby ride discovery
* Pickup proximity
* Geographic filtering
* Location-based queries

Straight-line distance alone must not be used as the final route-compatibility calculation.

---

## 5. ORM / Database Access

The backend will use a production-grade TypeScript ORM/database access layer with:

* Schema management
* Migrations
* Type-safe queries
* Transactions
* PostgreSQL/PostGIS compatibility

The final ORM selection will be made during backend scaffolding after evaluating Prisma, TypeORM and Drizzle against the PetrolPartner requirements.

Regardless of ORM choice:

> Database migrations are mandatory.

Production database structures must not be modified manually without an approved migration.

---

## 6. Redis

**Redis** will be used for temporary and high-speed application state.

Potential uses:

* OTP state
* Rate limiting
* Caching
* Temporary ride/search state
* Realtime connection state
* Presence
* Distributed locks
* Background job queues where applicable

Redis must not be treated as the permanent source of truth for critical business data.

PostgreSQL remains the authoritative persistent datastore.

---

## 7. Realtime Architecture

The realtime system will use WebSockets through the NestJS realtime layer.

### Realtime events may include:

```text
RIDE_REQUESTED
RIDE_ACCEPTED
RIDE_REJECTED
RIDE_CANCELLED
PASSENGER_ARRIVED
PAYMENT_CONFIRMED
RIDE_STARTED
LOCATION_UPDATED
RIDE_COMPLETED
SOS_TRIGGERED
CHAT_MESSAGE
```

All realtime connections must be authenticated and authorized.

A user may only subscribe to realtime information they are permitted to access.

---

## 8. Live Location

Live location tracking will be enabled only during an active ride.

Lifecycle:

```text
Confirmed
    ↓
Passenger Arrives
    ↓
Payment Confirmed
    ↓
Ride Starts
    ↓
Tracking ON
    ↓
Ride Completed
    ↓
Tracking OFF
```

Location tracking must use an adaptive strategy rather than continuously transmitting GPS at a fixed high frequency.

The system should adapt location update frequency according to:

* Movement
* Speed
* Distance traveled
* Network conditions
* Ride state
* Battery considerations

The system must handle:

* GPS unavailable
* Network unavailable
* WebSocket disconnect
* Reconnection
* Stale location
* Location permission changes

The passenger should see the last known location with an appropriate unavailable/stale state when current location cannot be received.

---

## 9. Location Data Strategy

Current live location should primarily be treated as temporary realtime state.

The system must avoid unnecessarily writing every GPS update directly to PostgreSQL.

Architecture:

```text
Driver GPS
    ↓
Flutter Location Service
    ↓
WebSocket
    ↓
NestJS Realtime Layer
    ↓
Redis / Realtime State
    ↓
Authorized Ride Participants
```

Permanent location history should only be stored when required for:

* Safety
* Audit
* Ride records
* Legal/compliance requirements
* Approved product functionality

---

## 10. Ride Matching

V1 matching will be deterministic.

No AI/ML matching will be used initially.

Matching process:

```text
Hard Filters
    ↓
Candidate Rides
    ↓
Geospatial Filtering
    ↓
Route Compatibility
    ↓
Final Score
```

Approved score:

| Factor              | Weight |
| ------------------- | -----: |
| Route compatibility |    40% |
| Pickup proximity    |    20% |
| Drop compatibility  |    15% |
| Time compatibility  |    15% |
| Seat availability   |    10% |

Default matching parameters:

* Pickup proximity: approximately 2 km
* Time tolerance: approximately ±30 minutes

Exact parameters may be configurable through backend configuration.

Google route calculations should only be performed for appropriate candidate rides after cheaper filtering.

---

## 11. Maps and Routing

**Primary provider:** Google Maps Platform

Required capabilities:

* Maps display
* Places/location search
* Route calculation
* Distance
* ETA
* Multiple stops
* Route visualization
* Geographic coordinates

The Google Routes API will be used for road-based route calculations.

The application should minimize unnecessary external Maps API calls through:

* Candidate filtering
* Caching where appropriate
* Reusing route results when valid
* Request optimization
* Appropriate response field selection

---

## 12. Fuel Cost Calculation

Fuel contribution will use:

```text
Fuel Cost =
Distance ÷ Vehicle Mileage × Fuel Price
```

The system must distinguish:

* Total ride distance
* Passenger route segment
* Estimated total fuel cost
* Passenger contribution

For passengers joining only part of the route, the contribution must be based on their applicable route segment.

The contribution represents estimated fuel sharing and is not a taxi fare.

PetrolPartner commission is initially:

```text
0%
```

---

## 13. Payment System

**Initial payment gateway:** Razorpay

Supported payment methods:

* Online payment
* Cash

Payment flow:

```text
Driver Accepts
    ↓
Passenger Arrives
    ↓
Payment Requested
    ↓
Online / Cash
    ↓
Payment Confirmed
    ↓
Ride Starts
```

Payment states include:

```text
PENDING
SUCCESS
SETTLED
FAILED
REFUNDED
```

The backend must validate payment status.

The mobile application must never be treated as the authoritative source for successful payment.

Payment gateway webhook events must be processed by the backend.

Sensitive payment information must remain with the payment provider wherever possible.

---

## 14. Authentication

Authentication will be controlled by the PetrolPartner backend.

Supported mechanisms:

* Phone OTP
* Email verification
* Access token
* Refresh token

The system must implement:

* Secure token handling
* Token expiration
* Refresh token rotation/revocation strategy
* Authentication middleware
* Authorization checks
* Account status checks

---

## 15. OTP

OTP will be temporary authentication state.

Redis may be used for OTP state.

Security requirements:

* Short expiration
* Single-use OTP
* Attempt limits
* Resend cooldown
* Rate limiting
* Secure random generation
* No OTP values in logs
* Invalidation after successful verification

OTP abuse protection must be implemented at appropriate levels including:

* User/account
* Phone number
* IP
* Device/session where appropriate

---

## 16. Authorization

The backend will use role-based access control.

Potential administrative roles:

* Super Admin
* User Admin
* Verification Admin
* Support Admin
* Safety Admin
* Finance Admin

Authorization must be checked for every protected operation.

Users must only be able to access or modify resources they are authorized to access.

---

## 17. Verification

Verification types:

```text
Phone Verified
Email Verified
Identity Verified
Vehicle Verified
```

Identity documents and vehicle documents must remain private.

Verification metadata will be stored in PostgreSQL.

Documents will be stored separately in secure object storage.

---

## 18. File Storage

**Storage:** Amazon S3

Sensitive files will be stored in private buckets.

Examples:

```text
profile-images/
identity-documents/
vehicle-documents/
```

The application must not expose permanent public URLs for sensitive documents.

Access should use:

* Backend authorization
* Temporary signed URLs where required
* Restricted IAM permissions
* Encryption at rest
* Audit logging

Application code must never expose long-term AWS credentials to the mobile application.

---

## 19. Notifications

**Push notification service:** Firebase Cloud Messaging (FCM)

Notifications will be divided into:

### Critical

* Safety/SOS
* Important ride changes
* Payment-related ride events

### Normal

* Ride requests
* Ride acceptance/rejection
* Chat
* Reminders
* Ride status

Users may control non-critical notification preferences.

Critical safety notifications must not be disabled through ordinary notification preferences where product/legal requirements require delivery.

---

## 20. Chat

Chat will be ride-specific.

Capabilities:

* Text messages
* Timestamp
* Read/unread status
* Realtime delivery
* Report
* Block where applicable

Chat becomes available after an accepted/confirmed ride request according to the approved product flow.

Chat messages will be persisted in PostgreSQL.

---

## 21. Safety and SOS

Safety functionality will be available during active rides.

SOS flow:

```text
SOS
 ↓
Confirmation
 ↓
Backend Safety Event
 ↓
Current Location
 ↓
Ride Information
 ↓
Emergency Contacts
 ↓
Safety Notifications
 ↓
Safety Event Log
```

SOS must not depend exclusively on WebSocket delivery.

The backend must persist the safety event through an authenticated API operation.

Safety data must have restricted administrative access and appropriate audit logging.

---

## 22. Security

Mandatory security controls include:

* HTTPS/TLS
* Secure authentication
* Authorization
* Input validation
* Rate limiting
* Secure headers
* CORS configuration
* Database access controls
* Secret management
* Secure file storage
* Audit logging
* Dependency vulnerability management
* Secure error handling
* Protection against common web/API attacks

Sensitive values must never be committed to Git.

Examples:

```text
API keys
JWT secrets
Database passwords
AWS credentials
Payment secrets
SMS credentials
Private keys
```

---

## 23. Development Environment

Development tools:

* VS Code
* Git
* GitHub
* Docker
* Postman

Local infrastructure may run through Docker:

```text
PostgreSQL
Redis
```

The application itself may run directly during development.

---

## 24. Code Quality

### Backend

* ESLint
* Prettier
* TypeScript strictness where practical
* Unit tests
* Integration tests
* E2E tests

### Flutter

* Dart Analyzer
* Flutter Lints
* `dart format`
* Unit tests
* Widget tests
* Integration tests

---

## 25. API Documentation

API documentation will use:

**OpenAPI / Swagger**

Development/staging documentation may be exposed through a controlled API documentation endpoint.

The API specification must remain synchronized with implementation.

---

## 26. API Testing

Postman collections will be maintained under:

```text
08_API/Postman/
```

The collection should cover:

* Authentication
* Users
* Vehicles
* Rides
* Matching
* Payments
* Ratings
* Safety
* Notifications
* Admin APIs

---

## 27. Testing Strategy

Testing levels:

```text
Unit
 ↓
Integration
 ↓
API
 ↓
Widget/UI
 ↓
End-to-End
 ↓
Security
 ↓
Performance
 ↓
Real Device
 ↓
UAT
```

Real-device testing is mandatory for:

* GPS
* Maps
* Live tracking
* Notifications
* Battery usage
* Network changes
* Background behavior
* Device permissions

---

## 28. Infrastructure

Initial production infrastructure will use AWS.

The initial architecture should remain simple and scalable.

Initial deployment may use:

* Application server
* Managed PostgreSQL when appropriate
* Redis
* Amazon S3
* HTTPS
* Domain
* Automated backups
* Monitoring

The system should not begin with unnecessary microservices or infrastructure complexity.

---

## 29. Environments

Three environments will be maintained:

```text
Development
Staging
Production
```

Production data must never be casually used in development.

Environment-specific secrets and configuration must be isolated.

---

## 30. CI/CD

**GitHub Actions** will be used for automation.

Pull requests should trigger appropriate:

* Linting
* Tests
* Build checks
* Security/dependency checks

Deployment flow:

```text
Feature Branch
    ↓
Pull Request
    ↓
Automated Checks
    ↓
Develop
    ↓
Staging
    ↓
Production
```

Production deployment must require appropriate approval/release controls.

---

## 31. Git Workflow

Recommended branches:

```text
main
develop
feature/*
fix/*
```

Examples:

```text
feature/authentication
feature/ride-matching
feature/live-location
feature/payments
```

No direct feature development on `main`.

Pull Requests are required for merging feature work.

---

## 32. Commit Convention

Use Conventional Commits.

Examples:

```text
feat: add ride creation API
fix: correct seat availability update
test: add matching service tests
refactor: improve location service
docs: update API documentation
chore: update dependencies
```

---

## 33. Logging and Monitoring

Backend logs should be structured and should support:

* Request ID
* Timestamp
* User ID where appropriate
* Ride ID where appropriate
* Event
* Status
* Error code

Sensitive information must not be logged.

Monitoring should eventually cover:

* API latency
* Error rate
* Server resources
* Database performance
* Redis health
* WebSocket connections
* Mobile crashes
* Payment failures
* Notification failures

---

## 34. Performance Requirements

Performance is a primary technical requirement.

The system should optimize for:

### Mobile

* Fast startup
* Smooth scrolling
* Efficient rendering
* Low memory usage
* Efficient location tracking
* Low battery consumption

### Backend

* Fast API response
* Efficient database queries
* Proper indexes
* Connection pooling
* Caching where appropriate
* Efficient WebSocket handling

### Matching

* Cheap filtering before route calculations
* Efficient geospatial queries
* Limited external API calls
* Cached valid route results

### Realtime

* Efficient location updates
* Reconnection handling
* Minimal unnecessary broadcasts
* Ride-level authorization

---

## 35. Scalability Strategy

PetrolPartner will initially use a modular monolith.

Scaling path:

```text
Single Application
       ↓
Vertical Scaling
       ↓
Multiple Application Instances
       ↓
Load Balancer
       ↓
Dedicated Supporting Services
       ↓
Selective Service Separation
```

Microservices will only be introduced when actual scale or operational requirements justify them.

---

## 36. Deployment Architecture

High-level production architecture:

```text
                     Internet
                         │
                         ▼
                petrolpartner.in
                         │
                         ▼
                 HTTPS / TLS
                         │
                         ▼
               NestJS + Fastify
                         │
          ┌──────────────┼──────────────┐
          ▼              ▼              ▼
     PostgreSQL        Redis            S3
      + PostGIS
          │
          └──────────────┬──────────────┘
                         │
                  External Services
                  ├── Google Maps
                  ├── Razorpay
                  ├── SMS Provider
                  └── Firebase FCM
```

---

## 37. Technical Principles

1. Product requirements are defined by the PRD and SRS.
2. Approved product decisions must not be changed silently.
3. PostgreSQL is the persistent source of truth.
4. Redis is for temporary/high-speed state and caching.
5. REST handles standard business operations.
6. WebSockets handle appropriate realtime functionality.
7. Live location is enabled only during active rides.
8. Sensitive documents remain private.
9. Payment confirmation is backend-validated.
10. Security is implemented from the beginning.
11. Performance must be considered during feature implementation, not only after development.
12. Avoid premature microservices.
13. External API calls must be minimized and optimized.
14. All production database changes require migrations.
15. Secrets must never be committed to source control.
16. Automated testing and code review are required.
17. Actual production scaling should be based on measured usage and performance data.

---

## 38. Final V1.0 Technical Stack

```text
Mobile:
Flutter + Dart

Backend:
NestJS + TypeScript + Fastify

Architecture:
Modular Monolith

Database:
PostgreSQL + PostGIS

Cache / Temporary State:
Redis

Realtime:
WebSockets

Maps:
Google Maps Platform

Routing:
Google Routes API

Notifications:
Firebase Cloud Messaging

Payments:
Razorpay

File Storage:
Amazon S3

Authentication:
Backend-controlled authentication + OTP

Authorization:
RBAC

API:
REST + WebSocket

API Documentation:
OpenAPI / Swagger

API Testing:
Postman

Development:
VS Code + Git + GitHub + Docker

CI/CD:
GitHub Actions

Environments:
Development + Staging + Production

Cloud:
AWS
```

---

## 39. Technology Status

The core PetrolPartner V1.0 technology stack is now approved for implementation.

The following remains an implementation-level decision:

**Backend ORM/database access layer:** Prisma vs TypeORM vs Drizzle.

This will be selected during backend scaffolding based on:

* PostgreSQL/PostGIS support
* Migration quality
* Type safety
* Query flexibility
* Transaction support
* Performance
* Team maintainability
