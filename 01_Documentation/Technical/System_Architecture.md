# System Architecture — PetrolPartner

## 1. Overview

PetrolPartner is a ride-sharing and fuel-cost-sharing platform connecting people travelling on similar routes so they can share rides and fuel expenses.

The platform supports:

* Carpool
* Bikepool
* Driver and Passenger modes
* One-way rides
* Multiple pickup/drop points
* Ride matching
* Fuel-cost sharing
* Google Maps
* Live tracking
* Payments
* Chat
* Notifications
* Ratings
* Verification
* Women-Only rides
* Safety and SOS

The initial system will use a **modular monolith backend** with a cross-platform Flutter mobile application.

---

## 2. High-Level Architecture

```text
                         PETROLPARTNER
                              │
             ┌────────────────┴────────────────┐
             │                                 │
             ▼                                 ▼
       Flutter Mobile                    Admin Web App
          Phase 1                         Phase 2
             │
             │ REST + WebSocket
             ▼
      NestJS + Fastify Backend
             │
     ┌───────┼──────────────────────────────┐
     │       │                              │
     ▼       ▼                              ▼
PostgreSQL  Redis                     External Services
 + PostGIS                                  │
     │                           ┌──────────┼───────────┐
     │                           ▼          ▼           ▼
     │                       Google      Razorpay     FCM
     │                       Maps
     │
     ▼
Secure Object Storage
        S3
```

---

## 3. Architectural Style

### Modular Monolith

The backend will initially be one deployable application divided into logical modules.

```text
NestJS Application
│
├── Auth
├── Users
├── Vehicles
├── Rides
├── Matching
├── Locations
├── Payments
├── Notifications
├── Chat
├── Safety
├── Ratings
├── Verification
├── Admin
├── Realtime
└── Common
```

This provides modularity without the operational complexity of microservices.

---

## 4. Client Architecture

### Flutter Application

The mobile application is responsible for:

* UI
* Navigation
* Local state
* Form validation
* Device permissions
* GPS access
* Maps presentation
* Realtime connection
* Notifications
* Payment UI
* Local caching where appropriate

The mobile application must not contain sensitive backend secrets.

---

## 5. Backend Architecture

NestJS will provide:

* REST APIs
* WebSocket gateways
* Authentication
* Authorization
* Business logic
* Database access
* External service integration
* Background processing
* Validation
* Rate limiting
* Audit logging

Fastify will provide the HTTP platform.

---

## 6. Backend Module Boundaries

### Auth Module

Responsibilities:

* Registration
* Login
* OTP
* Email verification
* Token management
* Account security

### Users Module

Responsibilities:

* User profile
* Account information
* Verification status
* Preferences

### Vehicles Module

Responsibilities:

* Vehicle creation
* Vehicle updates
* Car/Bike information
* Mileage
* Vehicle verification

### Rides Module

Responsibilities:

* Offer Ride
* Find Ride
* Ride lifecycle
* Pickup/drop points
* Seat management
* Cancellation
* Completion

### Matching Module

Responsibilities:

* Hard filtering
* Geospatial filtering
* Route compatibility
* Matching score
* Candidate ranking

### Locations Module

Responsibilities:

* Current location
* Location updates
* Location state
* Tracking lifecycle

### Payments Module

Responsibilities:

* Payment creation
* Payment verification
* Cash confirmation
* Refunds
* Payment status
* Payment history

### Notifications Module

Responsibilities:

* Push notifications
* In-app notifications
* Notification preferences
* Critical notifications

### Chat Module

Responsibilities:

* Ride chat
* Message persistence
* Read status
* Reporting/blocking

### Safety Module

Responsibilities:

* SOS
* Emergency contacts
* Safety events
* Reports
* Safety history

### Ratings Module

Responsibilities:

* Driver ratings
* Passenger ratings
* Reviews
* Moderation

### Verification Module

Responsibilities:

* Identity verification
* Vehicle verification
* Document metadata
* Verification status

### Admin Module

Responsibilities:

* Admin APIs
* User administration
* Verification
* Safety
* Payments
* Reports
* Audit access

Admin web UI is a Phase 2 component.

---

## 7. Database Architecture

```text
                    PostgreSQL
                        │
          ┌─────────────┼─────────────┐
          ▼             ▼             ▼
        Users         Rides       Payments
          │             │             │
          ▼             ▼             ▼
      Vehicles      Requests      Refunds
          │             │
          ▼             ▼
   Verification    Participants
                        │
          ┌─────────────┼──────────────┐
          ▼             ▼              ▼
       Ratings       Messages      Safety Events
```

PostGIS supports geographic operations.

Important database entities include:

```text
users
profiles
vehicles
vehicle_verifications
identity_verifications
rides
ride_stops
ride_requests
ride_participants
payments
refunds
ratings
reviews
notifications
chat_messages
emergency_contacts
safety_events
audit_logs
```

---

## 8. Ride Lifecycle

```text
Draft
  ↓
Published
  ↓
Request Received
  ↓
Accepted
  ↓
Confirmed
  ↓
Passenger Arrives
  ↓
Payment Confirmed
  ↓
Started
  ↓
In Progress
  ↓
Completed
```

Cancellation and exceptional termination are handled through controlled state transitions.

---

## 9. Seat Management

Driver manually defines available seats.

Backend controls the authoritative seat count.

Example:

```text
Available Seats = 3

Passenger A accepted
        ↓
Available Seats = 2

Passenger B accepted
        ↓
Available Seats = 1

Passenger A cancels
        ↓
Available Seats = 2
```

Seat changes must be transactional to prevent race conditions.

---

## 10. Matching Architecture

```text
Passenger Search
       ↓
Hard Filters
       ↓
Database Query
       ↓
PostGIS Geographic Filtering
       ↓
Candidate Rides
       ↓
Google Route Calculation
       ↓
Matching Score
       ↓
Results
```

Scoring:

```text
Route compatibility       40%
Pickup proximity          20%
Drop compatibility        15%
Time compatibility        15%
Seat availability         10%
```

The system must avoid expensive route calculations for obviously incompatible rides.

---

## 11. Location Architecture

```text
                  Driver Phone
                       │
                       ▼
                  GPS Sensor
                       │
                       ▼
             Flutter Location Service
                       │
                       ▼
                    WebSocket
                       │
                       ▼
              NestJS Realtime Layer
                       │
                       ▼
                     Redis
                       │
          ┌────────────┴────────────┐
          ▼                         ▼
   Passenger App             Safety System
```

Location tracking:

```text
Before ride → OFF
Ride starts → ON
Ride active → Adaptive updates
Ride completed → OFF
```

---

## 12. Realtime Architecture

WebSocket connections are authenticated.

Users join only authorized ride channels.

Example:

```text
Ride PP12345

Driver
  └── authorized connection

Passenger A
  └── authorized connection

Passenger B
  └── authorized connection

Unaffiliated User
  └── denied
```

Realtime events are published only to authorized participants.

---

## 13. Reconnection

```text
Connect
  ↓
Authenticate
  ↓
Join Ride Channel
  ↓
Realtime Communication
  ↓
Connection Lost
  ↓
Reconnect
  ↓
Re-authenticate
  ↓
Rejoin
  ↓
Resume
```

The client must gracefully handle network changes.

---

## 14. SOS Architecture

SOS must use a reliable backend operation.

```text
User
 ↓
SOS Confirmation
 ↓
Authenticated API Request
 ↓
Safety Module
 ↓
Create Safety Event
 ↓
Capture Available Location
 ↓
Load Ride Information
 ↓
Load Emergency Contacts
 ↓
Persist Event
 ↓
Realtime Notifications
```

WebSocket delivery is supplementary and must not be the only mechanism for recording the SOS event.

---

## 15. Payment Architecture

```text
Flutter
   │
   ▼
NestJS
   │
   ▼
Razorpay Order
   │
   ▼
Payment Checkout
   │
   ▼
Payment Completed
   │
   ├──────────────► Razorpay Webhook
   │                       │
   ▼                       ▼
Flutter                NestJS
                           │
                           ▼
                    Verify Payment
                           │
                           ▼
                       PostgreSQL
                           │
                           ▼
                  PAYMENT_CONFIRMED
```

The backend remains authoritative.

---

## 16. File Storage Architecture

```text
Flutter
   │
   ▼
NestJS Authorization
   │
   ▼
Temporary Upload Permission
   │
   ▼
Private S3 Bucket
```

Sensitive documents remain private.

Example:

```text
S3
├── identity-documents/
├── vehicle-documents/
└── profile-images/
```

---

## 17. Authentication Architecture

```text
Flutter
   │
   ▼
NestJS Auth
   │
   ├── Phone OTP
   ├── Email Verification
   ├── Access Token
   └── Refresh Token
```

Protected requests require authentication.

Protected resources additionally require authorization.

---

## 18. Notification Architecture

```text
Backend
   │
   ├── Business Event
   │
   ▼
Notification Module
   │
   ▼
FCM
   │
   ├── Driver
   └── Passenger
```

Notifications may also be stored in the application database for in-app history.

---

## 19. External Services

### Google Maps Platform

Used for:

* Maps
* Places
* Routing
* Distance
* ETA
* Route visualization

### Razorpay

Used for:

* Online payments
* Payment verification
* Refund-related operations

### Firebase Cloud Messaging

Used for:

* Push notifications

### SMS Provider

Used for:

* Phone OTP

### Amazon S3

Used for:

* Private file/document storage

---

## 20. Security Architecture

```text
Internet
   ↓
HTTPS / TLS
   ↓
Authentication
   ↓
Authorization
   ↓
Validation
   ↓
Rate Limiting
   ↓
Business Rules
   ↓
Database Transaction
```

Additional controls:

* Secure headers
* CORS
* Secret management
* Audit logs
* Secure file access
* Dependency scanning
* Error handling
* Access control

---

## 21. Infrastructure Architecture

Initial production:

```text
                 Internet
                    │
                    ▼
             HTTPS / Domain
                    │
                    ▼
             NestJS + Fastify
                    │
       ┌────────────┼────────────┐
       ▼            ▼            ▼
 PostgreSQL       Redis          S3
   + PostGIS
       │
       └────────────┬────────────┘
                    │
             External APIs
       ┌────────────┼────────────┐
       ▼            ▼            ▼
 Google Maps     Razorpay       FCM
                    │
                 SMS Provider
```

AWS is the selected cloud platform.

---

## 22. Environment Architecture

```text
Development
     ↓
Staging
     ↓
Production
```

Each environment has separate:

* Configuration
* Secrets
* Database
* External service credentials
* Logs

Production data must remain isolated.

---

## 23. Scaling Architecture

Initial:

```text
Single Application
       │
       ├── PostgreSQL
       ├── Redis
       └── S3
```

Later:

```text
                Load Balancer
                     │
          ┌──────────┼──────────┐
          ▼          ▼          ▼
       App 1      App 2      App 3
          │          │          │
          └──────────┼──────────┘
                     ▼
                   Redis
                     │
                     ▼
              PostgreSQL
```

Further service separation should happen only when justified by real traffic, performance or operational requirements.

---

## 24. CI/CD Architecture

```text
Developer
   ↓
Feature Branch
   ↓
GitHub
   ↓
Pull Request
   ↓
GitHub Actions
   ├── Lint
   ├── Unit Tests
   ├── Integration Tests
   └── Build
          ↓
       Develop
          ↓
       Staging
          ↓
      Production
```

---

## 25. Observability

The system should monitor:

* API latency
* API errors
* Database performance
* Redis health
* WebSocket connections
* Background jobs
* Payment failures
* Notification failures
* Server resources
* Application crashes
* GPS/realtime issues

Logs must avoid sensitive data.

---

## 26. Performance Architecture

Performance optimizations include:

### Mobile

* Lazy loading
* Efficient widget trees
* Image optimization
* Limited unnecessary rebuilds
* Local caching
* Efficient GPS updates

### Backend

* Database indexes
* Efficient queries
* Connection pooling
* Caching
* Async/background processing
* Pagination

### Matching

```text
Cheap filters
   ↓
PostGIS filtering
   ↓
Small candidate set
   ↓
Route calculation
```

### Realtime

* Adaptive GPS frequency
* Authorized room/channel broadcasts
* Limited payload size
* Reconnection handling
* Temporary location state

---

## 27. Data Ownership

### PostgreSQL

Authoritative source for:

* Users
* Rides
* Payments
* Ratings
* Safety records
* Chat
* Verification metadata

### Redis

Temporary/high-speed state:

* OTP
* Cache
* Realtime location state
* Rate limits
* Locks
* Temporary queues

### S3

File/object storage:

* Identity documents
* Vehicle documents
* Profile images
* Other approved files

---

## 28. Architectural Principles

1. Keep the initial system simple.
2. Use a modular monolith before microservices.
3. Keep PostgreSQL as the source of truth.
4. Use Redis for temporary/high-speed state.
5. Use REST for business operations.
6. Use WebSockets for realtime operations.
7. Enable live tracking only during active rides.
8. Authorize every realtime subscription.
9. Never trust payment success reported only by the client.
10. Keep sensitive documents private.
11. Minimize external API calls.
12. Use PostGIS for efficient geographic filtering.
13. Use transactions for critical state changes such as seat availability and payments.
14. Design for failure and reconnection.
15. Build security into every layer.
16. Measure performance before scaling infrastructure.
17. Avoid premature complexity.
18. Keep product decisions controlled by the approved documentation.

---

## 29. V1.0 Architecture Summary

```text
                    PETROLPARTNER
                         │
                         ▼
                  Flutter Mobile
                         │
                 REST + WebSocket
                         │
                         ▼
                NestJS + Fastify
                         │
       ┌─────────────────┼─────────────────┐
       │                 │                 │
       ▼                 ▼                 ▼
 PostgreSQL            Redis               S3
 + PostGIS
       │
       │
       ├── Users
       ├── Vehicles
       ├── Rides
       ├── Matching
       ├── Payments
       ├── Ratings
       ├── Chat
       ├── Safety
       └── Verification

External Services:
 ├── Google Maps Platform
 ├── Google Routes API
 ├── Razorpay
 ├── Firebase FCM
 └── SMS Provider

Cloud:
 AWS

Development:
 Git + GitHub + Docker + GitHub Actions
```

---

## 30. Architecture Status

The PetrolPartner V1.0 architecture is ready for implementation.

The only implementation-level technical selection remaining is the backend ORM/database access layer, which will be finalized during backend project initialization.

