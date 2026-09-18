# PetrolPartner

## UI/UX & Application Flow Specification

**Product:** PetrolPartner
**Version:** 1.0
**Status:** UI/UX Design Baseline

---

# 1. UI/UX Objective

The application should provide a simple, fast and trustworthy experience for finding and offering rides.

Primary UX principles:

* Simple
* Clear
* Fast
* Safe
* Consistent
* Accessible
* Mobile-first

---

# 2. Core Navigation

The application should provide access to major areas such as:

```text
Home
Find Ride
Offer Ride
My Rides
Messages
Profile
```

Exact navigation may be refined during UI/UX design.

---

# 3. Authentication Flow

```text
Splash
  ↓
Login / Register
  ↓
Phone OTP
  ↓
Email Verification
  ↓
Identity Verification
  ↓
Profile Setup
  ↓
Home
```

---

# 4. Mode Switching

The user can switch:

```text
Passenger Mode
       ↕
Driver Mode
```

The switch should be clearly visible without requiring separate accounts.

---

# 5. Find Ride Flow

```text
Find Ride
   ↓
Pickup
   ↓
Destination
   ↓
Date
   ↓
Time
   ↓
Vehicle Type
   ↓
Seats
   ↓
Filters
   ↓
Search
   ↓
Ride Results
   ↓
Ride Details
   ↓
Request Ride
```

---

# 6. Ride Results

A ride result should clearly communicate:

* Driver
* Profile image
* Rating
* Verification
* Vehicle
* Route
* Time
* Available seats
* Estimated contribution
* Women-Only status

---

# 7. Ride Details

The ride detail screen should provide:

* Route
* Map
* Pickup points
* Drop points
* Driver
* Vehicle
* Date/time
* Distance
* ETA
* Fuel contribution
* Available seats
* Safety/verification information
* Request button

---

# 8. Offer Ride Flow

```text
Offer Ride
   ↓
Origin
   ↓
Destination
   ↓
Pickup Points
   ↓
Drop Points
   ↓
Date & Time
   ↓
Vehicle
   ↓
Available Seats
   ↓
Women-Only
   ↓
Fuel Estimate
   ↓
Review
   ↓
Publish
```

---

# 9. Driver Request Flow

```text
New Request
   ↓
Passenger Details
   ↓
Ride Compatibility
   ↓
Accept / Reject
   ↓
Confirmation
```

---

# 10. Passenger Payment Flow

```text
Ride Confirmed
     ↓
Passenger Arrives
     ↓
Driver Requests Payment
     ↓
Online / Cash
     ↓
Payment Confirmation
     ↓
Ride Ready
```

---

# 11. Active Ride Screen

The active ride screen should provide easy access to:

* Live map
* Driver/passenger information
* Route
* ETA
* Ride status
* Chat
* Share ride
* Emergency contacts
* SOS
* Report issue

SOS should remain easy to access without making accidental activation likely.

---

# 12. Ride Completion

```text
Ride Completed
      ↓
Completion Confirmation
      ↓
Rating
      ↓
Review
      ↓
Ride History
```

---

# 13. Profile

Profile should contain:

* Personal information
* Profile image
* Verification
* Rating
* Completed rides
* Vehicles
* Emergency contacts
* Notification settings
* Privacy/settings
* Account management

---

# 14. Vehicle Management

```text
Vehicles
   ↓
Add Vehicle
   ↓
Car / Bike
   ↓
Vehicle Information
   ↓
Document Verification
   ↓
Vehicle Verified
```

---

# 15. Chat

Chat is associated with a specific ride.

Users should not receive unrestricted messaging access before ride confirmation.

---

# 16. Notifications

Notifications should provide clear context.

Examples:

```text
Ride Request Accepted
Payment Required
Ride Starting Soon
New Message
Ride Cancelled
Safety Alert
```

---

# 17. Women-Only UX

Drivers should have a clear Women-Only option during ride creation.

Passengers should have a Women-Only filter during ride search.

The interface should clearly indicate when a ride is Women-Only.

---

# 18. Safety UX

Safety should be easily discoverable during an active ride.

Safety screen:

```text
SOS
Share Ride
Share Live Location
Emergency Contacts
Ride Details
Driver Details
Report Issue
```

---

# 19. Error & Empty States

The UI should provide meaningful states for:

* No rides found
* Network unavailable
* GPS unavailable
* Payment failed
* Request rejected
* Ride cancelled
* No seats
* Location unavailable
* Verification pending
* Verification failed

---

# 20. Loading States

The application should avoid unexplained blank screens.

Use appropriate:

* Loading indicators
* Skeletons
* Progress states
* Retry actions

---

# 21. Design System

The UI/UX team should define:

* Colors
* Typography
* Spacing
* Buttons
* Cards
* Inputs
* Icons
* Navigation
* Alerts
* Modals
* Bottom sheets
* Map components
* Status indicators

---

# 22. Accessibility

The application should consider:

* Readable text
* Touch target sizes
* Color contrast
* Clear error messages
* Consistent navigation
* Screen reader compatibility where applicable

---

# 23. UI/UX Deliverables

The UI/UX team should produce:

* User flows
* Wireframes
* High-fidelity screens
* Design system
* Components
* Interactive prototypes
* Developer handoff specifications
* Required assets

---

**End of UI/UX & Application Flow Specification**
