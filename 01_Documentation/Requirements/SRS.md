# PetrolPartner

## Software Requirements Specification

**Document Type:** Software Requirements Specification
**Product:** PetrolPartner
**Version:** 1.0
**Status:** Development Baseline

---

# 1. Introduction

## 1.1 Purpose

This document defines the functional and non-functional software requirements for PetrolPartner.

It translates the approved product requirements into requirements that can be implemented and tested by the development team.

---

# 2. System Scope

PetrolPartner consists of:

* Mobile application
* Backend services
* Database
* External service integrations
* Realtime communication
* Location services
* Payment integration
* Notification infrastructure
* Future Admin Panel

---

# 3. User Roles

The system supports:

### Standard User

A registered PetrolPartner user.

### Driver

A user offering rides.

### Passenger

A user requesting rides.

A single account can perform both roles.

### Administrator

Authorized personnel managing the platform through the future Admin Panel.

---

# 4. Functional Requirements

## FR-001 Registration

The system shall allow a user to create an account.

Required information shall be validated before account creation.

---

## FR-002 Phone Verification

The system shall verify the user's phone number using OTP.

Invalid or expired OTPs shall be rejected.

OTP requests shall be rate-limited.

---

## FR-003 Email Verification

The system shall support email verification.

Unverified email accounts shall be clearly identified.

---

## FR-004 Identity Verification

The system shall support submission and verification of required identity documents.

Identity documents shall not be publicly accessible.

---

## FR-005 Login

The system shall allow registered users to authenticate securely.

---

## FR-006 Profile

Users shall be able to:

* View profile
* Update permitted information
* Add profile image
* View rating
* View completed rides
* View verification status

---

## FR-007 Mode Switching

Users shall be able to switch between:

* Driver Mode
* Passenger Mode

Mode switching shall not create a separate account.

---

## FR-008 Vehicle Management

Drivers shall be able to:

* Add vehicle
* Edit vehicle
* View vehicle
* Remove vehicle where permitted
* Submit vehicle verification

Only supported vehicle types shall be accepted:

* Car
* Bike

---

## FR-009 Offer Ride

Drivers shall be able to create a ride containing:

* Origin
* Destination
* Pickup points
* Drop points
* Date
* Time
* Vehicle
* Available seats
* Women-Only setting

---

## FR-010 Ride Validation

The system shall validate:

* Valid origin
* Valid destination
* Valid route
* Date/time
* Seat count
* Vehicle availability
* Vehicle capacity
* Driver eligibility

---

## FR-011 Find Ride

Passengers shall be able to search for rides using:

* Pickup
* Destination
* Date
* Time
* Vehicle type
* Required seats

---

## FR-012 Ride Matching

The system shall identify compatible rides using the approved matching rules.

Matching shall consider:

* Route compatibility
* Pickup proximity
* Drop compatibility
* Time compatibility
* Seat availability

---

## FR-013 Ride Results

The system shall display suitable rides with relevant information including:

* Driver
* Vehicle
* Route
* Date
* Time
* Available seats
* Distance
* ETA
* Estimated contribution
* Rating
* Verification status

---

## FR-014 Ride Request

Passengers shall be able to request an available ride.

The request shall have a defined status.

---

## FR-015 Request Processing

Drivers shall be able to:

* Accept request
* Reject request

Acceptance shall update seat availability.

---

## FR-016 Seat Management

The system shall automatically update available seats when:

* Passenger is accepted
* Passenger cancels
* Booking is otherwise released

Concurrent operations must not create overbooking.

---

## FR-017 Ride Confirmation

Accepted requests shall become confirmed according to the ride state rules.

---

## FR-018 Fuel Cost

The system shall calculate estimated fuel cost using:

```text
Distance ÷ Mileage × Fuel Price
```

---

## FR-019 Segment Contribution

If a passenger uses only part of the route, the system shall calculate the applicable contribution using the relevant route segment.

---

## FR-020 Maps

The application shall support:

* Location search
* Route display
* Distance
* ETA
* Multiple stops

---

## FR-021 Live Tracking

The system shall support live driver location during an active ride.

Tracking shall start after payment confirmation and ride start.

Tracking shall stop after ride completion.

---

## FR-022 Payment

The system shall support:

* Online payment
* Cash payment

Payment confirmation shall be required before normal ride start.

---

## FR-023 Cash Confirmation

Cash payment shall require confirmation by:

* Passenger
* Driver

---

## FR-024 Payment Status

The system shall maintain payment states such as:

* Pending
* Success
* Failed
* Refunded
* Settled

---

## FR-025 Cancellation

Driver and passenger shall be able to cancel before ride start according to cancellation rules.

---

## FR-026 No-Show

The system shall support no-show reporting after the configured waiting period.

---

## FR-027 Women-Only

Drivers shall be able to mark rides as Women-Only.

Passengers shall be able to filter Women-Only rides.

Eligibility shall depend on verified account status and applicable platform rules.

---

## FR-028 Chat

Confirmed ride participants shall be able to communicate through ride-specific chat.

---

## FR-029 Notifications

The system shall send relevant push and in-app notifications for important ride events.

---

## FR-030 Ratings

Completed rides shall allow:

* Passenger rating of driver
* Driver rating of passenger

---

## FR-031 Reviews

Users may submit optional written reviews after completed rides.

---

## FR-032 SOS

The system shall provide an SOS feature during an active ride.

SOS shall capture appropriate ride and location information.

---

## FR-033 Emergency Contacts

Users shall be able to manage emergency contacts.

---

## FR-034 Share Ride

Users shall be able to share relevant ride information and live location where supported.

---

## FR-035 Reporting

Users shall be able to report safety and conduct issues.

---

## FR-036 Blocking

Users shall be able to block another user where supported by the platform rules.

---

## FR-037 Ride History

Users shall be able to view previous rides.

---

## FR-038 Account Deletion

Users shall be able to request account deletion according to data retention requirements.

---

# 5. Non-Functional Requirements

## NFR-001 Performance

The application shall provide responsive interactions and efficient loading.

---

## NFR-002 Mobile Performance

The application should perform reliably on supported mid-range Android devices.

---

## NFR-003 Battery Efficiency

GPS and background processes shall minimize unnecessary battery consumption.

---

## NFR-004 Network Efficiency

The application should minimize unnecessary network requests and data usage.

---

## NFR-005 Scalability

Backend services shall support future growth in:

* Users
* Rides
* Requests
* Locations
* Messages

---

## NFR-006 Security

The system shall implement:

* Authentication
* Authorization
* Input validation
* Rate limiting
* Secure communication
* Secure storage
* Access control
* Audit logging where required

---

## NFR-007 Privacy

Sensitive information shall only be accessible to authorized components/users.

---

## NFR-008 Reliability

Ride, seat, payment and booking states must remain consistent.

---

## NFR-009 Availability

Production services should be designed for high availability.

---

## NFR-010 Maintainability

The codebase shall use a modular and maintainable architecture.

---

# 6. Data Requirements

The system will need entities including:

* User
* Identity Verification
* Vehicle
* Vehicle Verification
* Ride
* Ride Stop
* Ride Request
* Booking
* Payment
* Location
* Rating
* Review
* Chat
* Message
* Notification
* Emergency Contact
* Safety Event
* Report

The detailed database model will be defined in the Backend Schema & API document.

---

# 7. External Integrations

The system is expected to integrate with services for:

* Maps
* Location
* Payments
* Push notifications
* Email/SMS/OTP
* Secure file storage

Specific providers will be finalized in the TRD.

---

# 8. Ride State

A ride should have controlled lifecycle states such as:

```text
Draft
Published
Requesting
Confirmed
Payment Pending
Ready to Start
Active
Completed
Cancelled
Terminated
```

Exact state transitions will be defined in the technical design.

---

# 9. Payment State

Payment states should include:

```text
Pending
Processing
Success
Failed
Refund Pending
Refunded
Disputed
Settled
```

---

# 10. Security Requirements

The system shall protect against common application security threats including:

* Unauthorized access
* Credential abuse
* OTP abuse
* Injection
* Broken authorization
* Excessive API requests
* Sensitive data exposure
* Improper file uploads

---

# 11. Testing Requirements

Requirements shall be testable through:

* Unit tests
* Integration tests
* API tests
* UI tests
* Security tests
* Performance tests
* Real-device tests
* User acceptance testing

---

# 12. Requirement Traceability

Major requirements should be traceable through:

```text
PRD
 ↓
SRS
 ↓
TRD
 ↓
Architecture
 ↓
Implementation
 ↓
Testing
```

---

**End of SRS**
