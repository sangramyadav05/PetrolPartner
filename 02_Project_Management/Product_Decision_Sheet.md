# PetrolPartner

## Product Decision Sheet

**Product:** PetrolPartner
**Purpose:** Record finalized product decisions and prevent conflicting implementation decisions.

---

# 1. Product Scope

PetrolPartner is a ride-sharing and fuel-cost-sharing platform connecting people travelling on similar routes.

### V1 includes

* User registration/login
* Driver and Passenger modes
* Profile management
* Vehicle management
* Offer a Ride
* Find a Ride
* Carpool
* Bikepool
* One-way rides
* Multiple pickup/drop points
* Ride matching
* Ride requests
* Seat management
* Fuel-cost sharing
* Google Maps
* Distance and ETA
* Live location tracking
* Payments
* Chat
* Notifications
* Ratings/reviews
* Women-Only rides
* Identity/vehicle verification
* SOS and safety features
* Ride history

### Admin Panel

The Admin Panel is a separate web application and will be developed in Phase 2.

The Phase 1 backend must be designed to support future administrative functionality.

---

# 2. User Model

### Decision

One PetrolPartner account can act as both:

* Driver
* Passenger

The user can switch between:

```text
Driver Mode
Passenger Mode
```

Women-Only is a ride-level setting, not a user mode.

### Example

A user can:

* Offer a ride in the morning.
* Find a ride later in the day.

---

# 3. Ride Type

### Vehicle Types

Only:

* Car
* Bike

### Journey Type

Only:

* One-way

A return journey requires a separate ride.

### Stops

A ride can contain:

* Multiple pickup points
* Multiple drop points

### Seats

The driver manually enters available seats.

The backend automatically manages availability when passengers:

* Are accepted
* Cancel
* Complete the ride

Seat updates must be transactional to prevent overbooking.

---

# 4. Ride Matching

PetrolPartner V1 will use deterministic matching.

AI/ML matching is not required initially.

### Matching process

Hard filters are applied first.

Compatible rides are then scored.

| Factor              | Weight |
| ------------------- | -----: |
| Route compatibility |    40% |
| Pickup proximity    |    20% |
| Drop compatibility  |    15% |
| Time compatibility  |    15% |
| Seat availability   |    10% |

### Default parameters

Pickup/drop proximity:

**Approximately 2 km**

Time tolerance:

**Approximately ±30 minutes**

Road-route compatibility should be preferred over simple straight-line distance.

AI/ML matching may be considered after sufficient real-world usage data becomes available.

---

# 5. Fuel Cost Sharing

Fuel contribution is based on estimated fuel usage.

Formula:

```text
Fuel Cost =
Distance ÷ Vehicle Mileage × Fuel Price
```

Distance should come from the selected route.

The driver's vehicle stores mileage information.

A passenger travelling only part of a route should contribute according to the applicable route segment.

Passengers should see:

* Travel distance
* Estimated fuel cost
* Estimated contribution

PetrolPartner does not initially charge commission.

---

# 6. Verification

### Account verification

Users provide:

* Phone number
* Phone OTP
* Email
* Email verification
* Required identity information
* Government identity document

### Vehicle verification

Drivers provide:

* Vehicle information
* Required vehicle registration/verification document

### Verification badges

* Phone Verified
* Email Verified
* Identity Verified
* Vehicle Verified

Documents are private and are not shown to other users.

---

# 7. Women-Only Rides

Women-Only is a ride-level option.

A driver can mark a ride as:

```text
Women-Only
```

Passengers can filter for Women-Only rides.

The entire ride is restricted to eligible verified users according to the platform's verification and privacy rules.

The general identity verification system is used rather than creating an unnecessary separate verification process specifically for Women-Only participation.

---

# 8. Maps & Live Location

Google Maps Platform is the primary map service.

Required capabilities:

* Place search
* Location selection
* Route calculation
* Route display
* Distance
* ETA
* Multiple stops
* Live location

Live tracking starts only after:

```text
Payment Confirmed
        ↓
Ride Started
```

and stops after:

```text
Ride Completed
```

Tracking is not continuously active before the ride.

GPS updates should be adaptive to reduce battery and data consumption.

---

# 9. Safety

Safety features apply to every active ride.

Required:

* SOS
* Emergency contacts
* Share ride
* Share live location
* Driver/vehicle information
* Report
* Block
* Safety event logging

SOS should capture:

* Current location
* Active ride
* User
* Time
* Safety event information

---

# 10. Ratings

Ratings are two-way.

### Passenger → Driver

Categories:

* Safe driving
* Punctuality
* Ride experience

### Driver → Passenger

Categories:

* Punctuality
* Behavior
* Ride experience

Rating:

```text
1–5 stars
```

Written review is optional.

Ratings are available after completed rides.

One participant can submit one rating for another participant per ride.

---

# 11. Payments

Payment methods:

* Online
* Cash

### Payment timing

Payment occurs at pickup before the ride starts.

Flow:

```text
Driver Accepts
      ↓
Passenger Arrives
      ↓
Driver Requests Payment
      ↓
Online / Cash
      ↓
Payment Confirmed
      ↓
Ride Starts
```

### Cash

```text
Passenger Pays Cash
        ↓
Passenger: I've Paid Cash
        ↓
Driver: Cash Received
        ↓
Payment Completed
```

### Initial commission

```text
0%
```

---

# 12. Cancellation

Both driver and passenger can cancel before the ride starts.

V1 has no normal cancellation fee.

Online payments are refunded where applicable according to cancellation rules.

After the ride starts:

```text
Normal Cancellation = Not Allowed
```

Exceptional ride termination remains possible for safety, breakdown or emergency situations.

---

# 13. No-Show

Initial waiting period:

```text
10 minutes
```

### Driver no-show

Passenger can report the driver.

### Passenger no-show

Driver can report the passenger after the waiting period.

Being late is not automatically a no-show.

---

# 14. Chat & Notifications

Chat is available after a ride request is accepted/confirmed.

Chat supports:

* Text
* Timestamp
* Read/unread
* Ride-specific conversations
* Report/block

Phone numbers remain private by default.

Notifications include:

* Ride requests
* Acceptance/rejection
* Payment
* Ride start
* Ride completion
* Cancellation
* Chat
* Safety events

Critical safety notifications remain important even when ordinary notifications are disabled.

---

# 15. Privacy

Sensitive information includes:

* Identity documents
* Vehicle documents
* Phone number
* Email
* Payment information
* Location
* Emergency contacts

Requirements:

* Data minimization
* Secure storage
* Encryption where appropriate
* Restricted access
* Audit logging
* Retention policies
* Secure deletion
* Account deletion
* Privacy controls

Live location should only be used when required.

---

# 16. Admin Panel

The Admin Panel is:

```text
Separate Web Application
Phase 2
```

Planned functionality:

* User management
* Identity verification
* Vehicle verification
* Ride management
* Reports
* Safety incidents
* Payments/refunds
* Review moderation
* Analytics
* Audit logs

Role-based administrative access is required.

---

# 17. Technology Decision

Technology is **not fully locked yet**.

The technology stack must be selected through the TRD.

Primary criteria:

1. Performance
2. Reliability
3. Scalability
4. Mobile performance
5. GPS efficiency
6. Realtime capability
7. API performance
8. Maintainability
9. Development productivity
10. Ecosystem maturity

Performance is a primary product requirement.

---

# 18. Product Principles

All implementation decisions should follow:

* Safety
* Privacy
* Transparency
* Performance
* Reliability
* Simplicity
* Scalability

---

# 19. Change Control

Major product changes must be:

1. Discussed with the team.
2. Added to this document.
3. Updated in the relevant documentation.
4. Recorded in `Change_Log.md`.
5. Reflected in implementation.

Code should not silently redefine approved product behavior.

---

**End of Product Decision Sheet**
