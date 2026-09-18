# PetrolPartner

## Backend Schema & API Specification

**Product:** PetrolPartner
**Version:** 1.0
**Status:** Backend Design Baseline

---

# 1. Purpose

This document defines the backend data model and API requirements for PetrolPartner.

---

# 2. Core Entities

The initial system requires:

```text
User
IdentityVerification
Vehicle
VehicleVerification
Ride
RideStop
RideRequest
Booking
Payment
Location
Rating
Review
Chat
Message
Notification
EmergencyContact
SafetyEvent
Report
```

---

# 3. User

Core fields:

```text
id
name
email
phone
profile_image
account_status
rating
completed_rides
created_at
updated_at
```

Verification status should be represented appropriately.

---

# 4. Identity Verification

Core fields:

```text
id
user_id
document_type
document_reference
verification_status
submitted_at
verified_at
rejection_reason
```

Actual sensitive document storage should use secure private storage.

---

# 5. Vehicle

Core fields:

```text
id
user_id
vehicle_type
make
model
registration_number
mileage
verification_status
created_at
updated_at
```

Supported vehicle types:

```text
CAR
BIKE
```

---

# 6. Ride

Core fields:

```text
id
driver_id
vehicle_id
vehicle_type
origin
destination
date
time
available_seats
women_only
status
route_reference
distance
estimated_duration
estimated_fuel_cost
created_at
updated_at
```

---

# 7. Ride Stop

Each ride may contain multiple stops.

```text
id
ride_id
stop_type
sequence
latitude
longitude
address
created_at
```

Stop types:

```text
PICKUP
DROP
```

---

# 8. Ride Request

```text
id
ride_id
passenger_id
requested_seats
status
requested_at
responded_at
```

Possible states:

```text
PENDING
ACCEPTED
REJECTED
CANCELLED
EXPIRED
```

---

# 9. Booking

A booking represents a confirmed passenger participation.

```text
id
ride_id
passenger_id
ride_request_id
seats
pickup_stop
drop_stop
status
created_at
updated_at
```

---

# 10. Payment

```text
id
ride_id
booking_id
payer_id
amount
method
status
provider_reference
created_at
updated_at
```

Methods:

```text
ONLINE
CASH
```

---

# 11. Location

Live location should be stored/processed according to the privacy and retention requirements.

Potential fields:

```text
user_id
ride_id
latitude
longitude
timestamp
accuracy
```

---

# 12. Rating

```text
id
ride_id
from_user_id
to_user_id
rating
created_at
```

Rating:

```text
1–5
```

One rating per participant relationship per completed ride.

---

# 13. Review

```text
id
rating_id
content
moderation_status
created_at
```

---

# 14. Chat

```text
id
ride_id
created_at
```

Messages:

```text
id
chat_id
sender_id
message
read_at
created_at
```

---

# 15. Notification

```text
id
user_id
type
title
body
data
read_at
created_at
```

---

# 16. Emergency Contact

```text
id
user_id
name
phone
relationship
created_at
updated_at
```

---

# 17. Safety Event

```text
id
ride_id
user_id
event_type
latitude
longitude
status
created_at
resolved_at
```

---

# 18. Report

```text
id
reporter_id
reported_user_id
ride_id
category
description
status
created_at
resolved_at
```

---

# 19. API Structure

API endpoints should be logically grouped.

```text
/api/auth/
/api/users/
/api/vehicles/
/api/rides/
/api/ride-requests/
/api/bookings/
/api/payments/
/api/locations/
/api/ratings/
/api/reviews/
/api/chat/
/api/notifications/
/api/safety/
/api/reports/
```

---

# 20. Authentication APIs

Examples:

```text
POST /api/auth/register
POST /api/auth/verify-phone
POST /api/auth/verify-email
POST /api/auth/login
POST /api/auth/logout
POST /api/auth/refresh
```

---

# 21. User APIs

```text
GET    /api/users/me
PATCH  /api/users/me
GET    /api/users/{id}
```

---

# 22. Vehicle APIs

```text
GET    /api/vehicles
POST   /api/vehicles
GET    /api/vehicles/{id}
PATCH  /api/vehicles/{id}
DELETE /api/vehicles/{id}
```

---

# 23. Ride APIs

```text
POST /api/rides
GET  /api/rides
GET  /api/rides/{id}
PATCH /api/rides/{id}
POST /api/rides/{id}/cancel
POST /api/rides/{id}/start
POST /api/rides/{id}/complete
```

---

# 24. Ride Search

Example:

```text
GET /api/rides/search
```

Search parameters may include:

```text
pickup
destination
date
time
vehicle_type
seats
women_only
```

---

# 25. Ride Request APIs

```text
POST /api/rides/{ride_id}/requests
GET  /api/rides/{ride_id}/requests
POST /api/requests/{id}/accept
POST /api/requests/{id}/reject
POST /api/requests/{id}/cancel
```

---

# 26. Payment APIs

```text
POST /api/bookings/{id}/payment-request
POST /api/payments/create
POST /api/payments/verify
POST /api/payments/cash/confirm-passenger
POST /api/payments/cash/confirm-driver
POST /api/payments/{id}/refund
```

---

# 27. Rating APIs

```text
POST /api/rides/{id}/ratings
GET  /api/users/{id}/ratings
```

---

# 28. Chat APIs

```text
GET  /api/rides/{id}/chat
POST /api/rides/{id}/chat/messages
```

Realtime messaging should use the selected realtime technology defined in the TRD.

---

# 29. Safety APIs

```text
POST /api/rides/{id}/sos
GET  /api/rides/{id}/safety-events
POST /api/rides/{id}/share
```

---

# 30. API Security

Every protected endpoint must validate:

* Authentication
* Authorization
* Resource ownership
* Input
* Request state

Sensitive endpoints require additional authorization.

---

# 31. API Error Format

Errors should use a consistent structure.

Example:

```text
{
    "success": false,
    "error": {
        "code": "INVALID_REQUEST",
        "message": "Request could not be processed."
    }
}
```

Exact response schema will be finalized during implementation.

---

# 32. API Versioning

The API should support versioning to allow future changes without breaking existing clients.

Example:

```text
/api/v1/
```

Future versions may be introduced when required.

---

# 33. Database Integrity

Important operations must be transactional, especially:

* Seat updates
* Booking creation
* Payment state
* Cancellation
* Ride state transitions

---

**End of Backend Schema & API Specification**
