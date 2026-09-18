# PetrolPartner

## Product Requirements Document (PRD)

**Document Type:** Product Requirements Document
**Product:** PetrolPartner
**Document Status:** Approved for Product & Development Planning
**Version:** 1.0
**Product Category:** Ride Sharing & Fuel Cost Sharing
**Primary Platforms:** Mobile Application
**Admin Platform:** Web Application — Phase 2

---

# 1. Product Overview

PetrolPartner is a ride-sharing and fuel-cost-sharing platform that connects people travelling on similar routes.

The platform allows:

* Drivers to offer available seats on their journey.
* Passengers to find and request suitable rides.
* Drivers and passengers to share fuel expenses.
* Users to operate as both drivers and passengers using a single account.
* Users to view routes, distance and estimated travel information through Google Maps.
* Participants of an active ride to use live location tracking.
* Users to access safety features such as SOS, emergency contacts and ride sharing.
* Eligible verified users to participate in Women-Only rides.

PetrolPartner is designed around **one-way carpool and bikepool journeys**.

The product is intended to reduce individual travel costs, make unused vehicle capacity useful, and help people travelling on similar routes connect with one another.

---

# 2. Product Vision

To create a reliable and easy-to-use ride-sharing platform where people travelling on similar routes can share rides and fuel expenses safely, transparently and efficiently.

---

# 3. Problem Statement

Many people travel between similar locations using private cars or bikes while having unused seats.

At the same time, other people travelling on the same or similar routes may face:

* High individual fuel costs
* Difficulty finding convenient rides
* Limited transportation options
* Uncertainty about ride availability
* Safety concerns when sharing rides
* Lack of transparent fuel-cost calculation

PetrolPartner aims to connect these two groups through a single platform.

---

# 4. Target Users

## 4.1 Drivers

People who:

* Travel using a car or bike.
* Have available seats.
* Want to share their journey.
* Want to recover a portion of their fuel expense.

## 4.2 Passengers

People who:

* Need transportation along a particular route.
* Want to join an existing ride.
* Want to share fuel expenses.

## 4.3 Dual-Role Users

A PetrolPartner account can operate as both:

* Driver
* Passenger

A user can switch between Driver Mode and Passenger Mode.

Example:

A user can offer a ride to work in the morning and find a ride for another journey later the same day.

---

# 5. Product Scope

## 5.1 V1 Mobile Application

The initial product will include:

* Registration and login
* Phone OTP verification
* Email verification
* Identity verification
* User profiles
* Driver Mode
* Passenger Mode
* Vehicle management
* Carpool
* Bikepool
* Offer a Ride
* Find a Ride
* Multiple pickup points
* Multiple drop points
* One-way rides
* Ride search
* Filters
* Route matching
* Ride requests
* Driver acceptance/rejection
* Ride confirmation
* Seat management
* Fuel-cost estimation
* Google Maps integration
* Route visualization
* Distance and ETA
* Live ride tracking
* Online payments
* Cash payments
* In-app chat
* Push notifications
* Ride history
* Ratings and reviews
* Women-Only rides
* Emergency contacts
* SOS
* Share ride/live location
* Reporting and blocking
* Basic safety controls

## 5.2 Admin Panel

The Admin Panel will be a separate web application.

It will be developed in **Phase 2**.

However, the backend architecture must support the required admin functionality from the beginning.

---

# 6. User Account & Authentication

Users will create one PetrolPartner account.

The account can be used for both Driver and Passenger activities.

## Registration

Registration should include:

* Name
* Phone number
* Phone OTP
* Email address
* Email verification
* Required identity information
* Identity document submission
* Profile creation

Sensitive verification documents must not be visible to other users.

## Authentication

The system should support secure:

* Registration
* Login
* Logout
* OTP verification
* Password/account recovery where applicable
* Session/token management

---

# 7. User Profile

A user profile should contain appropriate non-sensitive information such as:

* Name
* Profile photo
* Verification badges
* Rating
* Completed rides
* Relevant vehicle information when acting as a driver

Verification badges may include:

* Phone Verified
* Email Verified
* Identity Verified
* Vehicle Verified

Sensitive documents must remain private.

---

# 8. Driver Mode

A user can switch to Driver Mode.

Driver Mode allows the user to:

* Manage vehicles
* Offer rides
* View ride requests
* Accept or reject requests
* Manage available seats
* View passengers
* Request payment
* Confirm cash payment
* Start rides
* Track active ride status
* Complete rides
* Rate passengers
* Report issues

---

# 9. Passenger Mode

A user can switch to Passenger Mode.

Passenger Mode allows the user to:

* Search for rides
* Select pickup point
* Select destination
* Select date and time
* Select vehicle type
* Apply filters
* View matched rides
* View driver information
* Request a ride
* Track request status
* Travel to pickup point
* Make payment
* Join ride
* View live location during active ride
* Complete ride
* Rate driver
* Report issues

---

# 10. Vehicle Management

V1 will support two vehicle types:

1. Car
2. Bike

Drivers must add their vehicle before offering a ride.

Vehicle information may include:

* Vehicle type
* Make/model
* Registration number
* Vehicle details
* Vehicle verification document

Vehicle verification should produce a Vehicle Verified status when successfully completed.

Vehicle documents are private and must not be displayed publicly.

Bike capacity must follow applicable safety and vehicle constraints.

---

# 11. Ride Model

PetrolPartner V1 supports **one-way rides only**.

A return journey must be created as a separate ride.

A ride contains:

* Driver
* Vehicle
* Vehicle type
* Starting point
* Destination
* Pickup points
* Drop points
* Date
* Time
* Available seats
* Route
* Estimated distance
* Estimated fuel cost
* Passenger requests
* Ride status
* Payment status

---

# 12. Offer a Ride

A driver can create a ride by entering:

* Starting location
* Destination
* Pickup points
* Drop points
* Date
* Time
* Vehicle
* Available seats

The system should calculate:

* Route
* Distance
* Estimated travel time
* Estimated fuel cost

The driver manually specifies the number of available seats.

The backend automatically manages remaining availability.

For example:

```text
Driver offers: 3 seats

Passenger A accepted
Remaining: 2

Passenger B accepted
Remaining: 1

Passenger A cancels
Remaining: 2
```

Seat changes must be handled safely and transactionally to prevent overbooking.

---

# 13. Find a Ride

Passengers can search using:

* Pickup location
* Destination
* Date
* Preferred time
* Vehicle type
* Number of seats

Optional filters may include:

* Women-Only
* Verified driver
* Rating
* Other relevant ride preferences

The system displays compatible rides based on route, time and availability.

---

# 14. Ride Matching

PetrolPartner V1 will initially use a deterministic matching system rather than AI/ML.

Matching will use hard filters first and then a compatibility score.

### Matching weights

| Factor              | Weight |
| ------------------- | -----: |
| Route compatibility |    40% |
| Pickup proximity    |    20% |
| Drop compatibility  |    15% |
| Time compatibility  |    15% |
| Seat availability   |    10% |

Default proximity target:

**Approximately 2 km**

Default time tolerance:

**Approximately ±30 minutes**

These values may be configurable based on future product testing.

The system should prioritize road-route compatibility rather than relying only on straight-line geographical distance.

A passenger may join only a suitable portion of the driver's route.

AI/ML-based matching is outside the initial scope and may be considered after sufficient real-world usage data becomes available.

---

# 15. Google Maps & Location

Google Maps Platform will be used as the primary mapping service.

The product should support:

* Location search
* Place selection
* Route calculation
* Route visualization
* Distance calculation
* ETA
* Multiple stops
* Location coordinates
* Live location

Locations should be stored using appropriate latitude/longitude information.

---

# 16. Live Location Tracking

Live tracking is available only during an active ride.

Tracking lifecycle:

```text
Ride Confirmed
      ↓
Passenger Arrives
      ↓
Payment Confirmed
      ↓
Ride Started
      ↓
Live Tracking ON
      ↓
Ride Completed
      ↓
Live Tracking OFF
```

Live location should not continuously track users before an active ride.

Only relevant ride participants should have access to the driver's active location.

Location updates should use an adaptive strategy to reduce:

* Battery usage
* Mobile data usage
* Unnecessary GPS activity

If GPS or network connectivity is temporarily unavailable, the application should display an appropriate location-unavailable state and resume tracking when connectivity returns.

---

# 17. Fuel Cost Sharing

PetrolPartner is designed for fuel-cost sharing rather than commercial taxi pricing.

The estimated fuel cost is based on:

```text
Fuel Cost =
Distance ÷ Vehicle Mileage × Fuel Price
```

The system should use:

* Route distance
* Driver's vehicle mileage
* Applicable fuel price

For passengers travelling only part of the driver's route, the contribution should be calculated using the applicable travel segment rather than automatically dividing the entire trip cost equally.

The passenger should be able to see:

* Their travel distance
* Estimated total/segment fuel cost
* Estimated contribution

The driver should not be able to arbitrarily change the system-calculated contribution.

---

# 18. Payment

PetrolPartner V1 supports:

* Online payment
* Cash payment

## Payment timing

Payment occurs at the pickup point before the driver starts the ride.

Flow:

```text
Passenger requests ride
        ↓
Driver accepts
        ↓
Ride confirmed
        ↓
Passenger arrives at pickup
        ↓
Driver requests payment
        ↓
Passenger chooses:
Online / Cash
        ↓
Payment confirmed
        ↓
Driver starts ride
        ↓
Live tracking begins
```

A ride should not normally start until payment has been confirmed.

## Cash payment

```text
Passenger gives cash
        ↓
Passenger selects "I've Paid Cash"
        ↓
Driver selects "Cash Received"
        ↓
Payment Completed
```

A dispute mechanism should exist for cases where payment is claimed by one party but disputed by the other.

## Online payment

A payment gateway will be integrated.

Payment credentials and sensitive payment information should be handled by the payment provider rather than stored unnecessarily by PetrolPartner.

Initial PetrolPartner commission:

**0%**

---

# 19. Ride Request & Confirmation

Passenger:

```text
Search Ride
    ↓
Select Ride
    ↓
Send Request
```

Driver:

```text
Receive Request
    ↓
Accept / Reject
```

If accepted:

```text
Ride Confirmed
    ↓
Passenger Travels to Pickup
    ↓
Payment
    ↓
Ride Starts
```

The passenger should receive appropriate notifications throughout the process.

---

# 20. Cancellation

Both driver and passenger can cancel before the ride starts.

V1 does not introduce a normal cancellation fee.

When an applicable online payment has already been made, the system should process a refund according to the cancellation/refund rules.

When a driver cancels:

* Passengers are notified.
* Available seats are released.
* Applicable online payments are refunded.

Once the ride has started, normal cancellation is disabled.

Exceptional ride termination may be available for:

* Safety issues
* Vehicle breakdown
* Emergency situations
* Other legitimate operational issues

---

# 21. No-Show

Initial waiting period:

**10 minutes**

## Driver no-show

Passenger can report the driver as a no-show.

Applicable online payment should be handled according to refund rules.

## Passenger no-show

Driver may wait for 10 minutes and then report the passenger as a no-show.

Being late is not automatically treated as a no-show.

The system may send late-arrival notifications before a no-show is reported.

---

# 22. Women-Only Rides

Women-Only is a **ride-level option**, not a separate user account mode.

A driver can mark a ride as:

**Women-Only**

Passengers can filter for Women-Only rides.

The entire ride is restricted to eligible verified users according to PetrolPartner's verification and privacy rules.

Identity verification is part of the general account verification process.

No separate unnecessary identity-document flow should be created specifically for Women-Only participation unless required by applicable legal/product requirements.

---

# 23. Identity & Vehicle Verification

The platform should support document-based verification.

## Identity verification

Users submit the required identity document during registration/verification.

The document should be:

* Stored securely
* Accessible only to authorized personnel/systems
* Hidden from other users
* Protected against unauthorized access

## Vehicle verification

Drivers provide vehicle information and the required vehicle documentation.

Verified vehicles receive:

**Vehicle Verified**

Verification statuses should be visible without exposing the underlying documents.

---

# 24. Safety Features

Safety functionality applies to every active ride.

Core safety features include:

* SOS
* Emergency contacts
* Share ride
* Share live location
* Driver/vehicle information
* Report user
* Block user
* Safety event logging

---

# 25. SOS

An SOS button should be accessible during an active ride.

A confirmation step should help prevent accidental activation.

When SOS is activated, the system should:

* Identify the active ride
* Capture current location
* Identify relevant participants
* Notify configured emergency contacts
* Display emergency information
* Log the safety event securely

Users should be able to maintain multiple emergency contacts.

Serious emergencies may direct users toward appropriate local emergency services.

---

# 26. Reporting & Blocking

Users should be able to report issues such as:

* Unsafe driving
* Harassment
* Fake profile
* Wrong vehicle
* Misconduct
* Unsafe behavior
* Other safety concerns

Users should also be able to block another user where appropriate.

Reports should enter an administrative safety/support workflow.

---

# 27. Ratings & Reviews

Ratings are two-way.

### Passenger → Driver

Passengers can rate drivers after completed rides.

Possible categories:

* Safe driving
* Punctuality
* Ride experience

### Driver → Passenger

Drivers can rate passengers after completed rides.

Possible categories:

* Punctuality
* Behavior
* Ride experience

Rating:

**1–5 stars**

Written reviews are optional.

A user receives only one rating per participant per completed ride.

Ratings should not normally be available for cancelled or incomplete rides.

Cancellation/no-show behavior should be tracked separately.

---

# 28. Chat

PetrolPartner will provide in-app ride-specific chat.

Chat becomes available after the ride request is accepted/confirmed.

Features:

* Text messages
* Timestamps
* Read/unread status
* Ride-specific conversation
* Report/block functionality

Phone numbers should not be exposed by default.

Chat access should be restricted to relevant ride participants.

---

# 29. Notifications

The application will support:

* Push notifications
* In-app notifications

## Passenger notifications

Examples:

* Ride request sent
* Ride accepted
* Ride rejected
* Payment requested
* Payment successful
* Payment failed
* Driver approaching
* Ride started
* Ride completed
* Ride cancelled
* New chat message
* Safety notification

## Driver notifications

Examples:

* New ride request
* Request accepted/rejected
* Passenger approaching
* Payment status
* New chat message
* Ride reminder
* Cancellation
* Safety notification

Critical safety notifications should not be treated like ordinary optional notifications.

---

# 30. Ride History

Users should be able to view previous rides.

Ride history may include:

* Date
* Driver/passenger role
* Route
* Vehicle
* Distance
* Contribution/payment
* Ride status
* Rating

Users should be able to access relevant ride details.

---

# 31. Search & Filters

Passengers should be able to search rides using:

* Pickup
* Destination
* Date
* Time
* Vehicle type
* Seat requirement

Filters may include:

* Car
* Bike
* Women-Only
* Verified driver
* Rating
* Other approved ride preferences

Results should be ordered according to compatibility and relevant product rules.

---

# 32. Performance Requirements

Performance is a major product requirement.

The application should aim for:

* Fast application startup
* Smooth navigation
* Responsive UI
* Fast API responses
* Efficient search and matching
* Efficient GPS usage
* Low battery consumption
* Low unnecessary data usage
* Reliable realtime communication
* Good performance on mid-range Android devices
* Scalable backend architecture

Technology decisions will be finalized in the TRD based primarily on:

* Runtime performance
* Reliability
* Scalability
* Development maintainability
* Mobile performance
* Realtime capabilities
* Location/GPS efficiency
* Ecosystem maturity

---

# 33. Privacy & Data Handling

PetrolPartner will follow data minimization principles.

Sensitive data includes:

* Identity documents
* Vehicle documents
* Phone numbers
* Email addresses
* Payment information
* Location data
* Emergency contacts

Requirements include:

* Secure document upload
* Encryption where appropriate
* Restricted access
* Authentication and authorization
* Audit logging
* Appropriate retention periods
* Secure deletion processes
* Privacy controls
* Account deletion capability

Users should not have access to another user's sensitive documents.

Location tracking should be limited to the functionality that requires it.

Live ride tracking should stop after the ride ends.

---

# 34. Admin Panel

The Admin Panel will be a separate web application developed during Phase 2.

The backend should be designed from Phase 1 to support administrative operations.

Planned functionality includes:

## User Management

* View users
* Account status
* Verification status
* Suspend users
* Ban users where appropriate

## Verification Management

* Identity verification
* Vehicle verification
* Verification status
* Restricted document access

## Ride Management

* View rides
* Ride status
* Investigate ride issues

## Safety Management

* Reports
* SOS events
* Safety incidents
* User actions

## Payment Management

* Payment records
* Refunds
* Payment disputes

## Review Management

* Review moderation
* Abuse reports

## Analytics

* Users
* Rides
* Ride completion
* Payments
* Platform activity

## Audit Logs

Administrative actions involving sensitive data or account changes should be auditable.

---

# 35. Admin Roles

The system should support role-based administrative access.

Potential roles include:

* Super Admin
* User Admin
* Verification Admin
* Support Admin
* Safety Admin
* Finance Admin

Access to sensitive identity documents and location information must be restricted to authorized roles.

---

# 36. Out of Scope for Initial Release

The following are not required for the initial release:

* AI/ML-based ride matching
* Predictive ride demand
* Advanced recommendation engine
* Commercial taxi functionality
* Multi-vehicle ride types beyond Car/Bike
* Complex subscription plans
* PetrolPartner commission model
* Advanced loyalty system
* Advanced corporate travel management
* Full admin web application in Phase 1

These may be considered in future product versions.

---

# 37. Product Principles

PetrolPartner development should follow these principles:

### Safety First

Safety functionality must be considered throughout the product.

### Transparency

Fuel contribution, ride details and payment status should be clear.

### Privacy

Sensitive information should be collected only when necessary and protected appropriately.

### Performance

The application should remain fast and responsive, particularly on mid-range devices.

### Simplicity

Users should be able to offer or find a ride with minimal unnecessary steps.

### Reliability

Ride, seat, payment and location states must remain consistent.

### Scalability

The architecture should allow PetrolPartner to grow without requiring a complete redesign.

---

# 38. V1 Core User Journey

## Passenger Journey

```text
Register
   ↓
Verify Account
   ↓
Complete Profile
   ↓
Passenger Mode
   ↓
Find a Ride
   ↓
Enter Pickup & Destination
   ↓
Select Date & Time
   ↓
Choose Car/Bike
   ↓
View Matched Rides
   ↓
Select Ride
   ↓
Send Request
   ↓
Driver Accepts
   ↓
Ride Confirmed
   ↓
Travel to Pickup
   ↓
Payment
   ↓
Payment Confirmed
   ↓
Ride Starts
   ↓
Live Tracking
   ↓
Ride Completed
   ↓
Rate Driver
```

## Driver Journey

```text
Register
   ↓
Verify Account
   ↓
Add Vehicle
   ↓
Vehicle Verification
   ↓
Driver Mode
   ↓
Offer a Ride
   ↓
Enter Route & Stops
   ↓
Date & Time
   ↓
Available Seats
   ↓
Publish Ride
   ↓
Receive Passenger Request
   ↓
Accept / Reject
   ↓
Passenger Arrives
   ↓
Request Payment
   ↓
Payment Confirmed
   ↓
Start Ride
   ↓
Live Tracking
   ↓
Ride Completed
   ↓
Rate Passenger
```

---

# 39. High-Level System Flow

```text
                 PetrolPartner
                       │
        ┌──────────────┼──────────────┐
        │              │              │
        ▼              ▼              ▼
   Mobile App       Backend       External Services
        │              │              │
        │              ├── Database   ├── Google Maps
        │              ├── Auth       ├── Payment Gateway
        │              ├── Matching   ├── Push Notifications
        │              ├── Payments   └── Storage
        │              ├── Chat
        │              ├── Tracking
        │              └── Safety
        │
        ▼
     Users
```

---

# 40. Product Success Criteria

The initial product should be considered functionally ready when users can successfully:

### Account

* Register
* Verify identity
* Login
* Manage profile

### Driver

* Add and verify vehicle
* Offer a ride
* Manage seats
* Accept/reject passenger requests
* Request payment
* Start and complete ride

### Passenger

* Search rides
* Receive compatible results
* Request a ride
* Pay at pickup
* Join ride
* Complete ride

### Platform

* Calculate compatible rides
* Calculate fuel contribution
* Manage seat availability
* Display routes
* Provide ETA/distance
* Track active rides
* Send notifications
* Provide chat
* Provide ratings
* Provide SOS and safety features

### Reliability

The system should correctly handle:

* Concurrent ride requests
* Seat availability
* Payment state
* Cancellation
* No-show
* Network interruption
* GPS interruption
* Ride completion

---

# 41. Product Development Phases

## Phase 1 — Foundation

* Finalize documentation
* Finalize technology
* Establish repository
* Set up development environment
* Set up backend
* Set up database
* Establish API architecture
* Establish mobile application architecture
* Establish development environment

## Phase 2 — Core Application

* Authentication
* Profile
* Vehicle management
* Driver Mode
* Passenger Mode
* Offer Ride
* Find Ride
* Matching
* Ride requests

## Phase 3 — Location & Payments

* Google Maps
* Route calculation
* Distance/ETA
* Fuel contribution
* Online payment
* Cash payment
* Payment confirmation

## Phase 4 — Realtime & Communication

* Live tracking
* Chat
* Push notifications
* Ride status updates

## Phase 5 — Safety & Trust

* Identity verification
* Vehicle verification
* Women-Only rides
* Ratings/reviews
* SOS
* Emergency contacts
* Reporting/blocking

## Phase 6 — Testing & Release

* Automated testing
* Integration testing
* Security testing
* Performance testing
* Real-device testing
* Staging
* Production deployment
* App store release

## Phase 7 — Admin Panel

* Admin web application
* User management
* Verification
* Ride management
* Safety management
* Payment management
* Review moderation
* Analytics
* Audit logs

---

# 42. Final V1 Product Definition

PetrolPartner V1 is a mobile ride-sharing and fuel-cost-sharing application supporting **Carpool and Bikepool** for **one-way journeys**.

A single account can function as both a **Driver and Passenger**.

Drivers can offer rides with multiple pickup/drop points and manually specify available seats.

Passengers can search for compatible rides based on route, location, time and availability.

The platform calculates estimated fuel contributions based on route distance, vehicle mileage and fuel price.

Google Maps provides route and location functionality, while live location tracking is activated only during active rides.

Passengers pay at the pickup point before the ride starts using either online payment or cash.

The platform includes identity and vehicle verification, Women-Only rides, ratings, chat, notifications, SOS, emergency contacts, reporting and other safety functionality.

The mobile application is the primary Phase 1 product.

The Admin Panel will be developed as a separate web application in Phase 2, while the backend will be designed from the beginning to support it.

The technology stack will be finalized through the TRD with **performance, reliability, scalability and maintainability as primary technical considerations**.

---

# 43. Document Authority

This PRD defines the approved product scope and expected product behavior.

Changes to major product requirements should be:

1. Discussed with the project team.
2. Recorded in the Product Decision Sheet.
3. Updated in the appropriate documentation.
4. Recorded in the Change Log.
5. Reflected in implementation where applicable.

The development team and AI development tools should use the approved documentation as the source of truth before implementing major features.

---

**End of PRD**
