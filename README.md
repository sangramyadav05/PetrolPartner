# PetrolPartner

PetrolPartner is a ride-sharing and fuel-cost-sharing platform that connects people travelling on similar routes so they can share rides and fuel expenses.

The platform supports **Carpool and Bikepool** and allows one account to operate as both a **Driver and Passenger**.

---

## Project Structure

```text
PetrolPartner_v1.0/
│
├── 01_Documentation/       # Product, requirements, technical & UX docs
├── 02_Project_Management/  # Decisions, roadmap, tasks & changes
├── 03_Mobile_App/          # Mobile application
├── 04_Backend/             # Backend services & APIs
├── 05_Admin_Panel/         # Admin web application
├── 06_Assets/              # Design & media assets
├── 07_Database/            # Database resources
├── 08_API/                 # API resources & Postman
├── 09_Testing/             # Testing & bug reports
├── 10_Deployment/          # Deployment resources
│
├── README.md
└── .gitignore
```

---

## Documentation

Project documentation is maintained in:

```text
01_Documentation/
```

Key documents:

* **PRD** — Product requirements
* **SRS** — Software requirements
* **TRD** — Technical requirements
* **System Architecture** — System design
* **Backend Schema & API** — Backend and API specification
* **UI/UX Flow** — User experience and application flows
* **Testing & Security** — Testing and security requirements

Product decisions are maintained in:

```text
02_Project_Management/Product_Decision_Sheet.md
```

---

## Development

The project follows:

```text
Documentation
    ↓
Design
    ↓
Development
    ↓
Testing
    ↓
Staging
    ↓
Production
```

The mobile application, backend and future Admin Panel are maintained as separate components within the same repository.

---

## Team Workflow

The project uses **Git and GitHub** for collaboration.

Developers should:

1. Create a feature branch.
2. Make and test changes.
3. Push the branch.
4. Create a Pull Request.
5. Review and merge the changes.

The main branch should contain stable code.

---

## AI Development

AI coding tools may be used for development.

Project documentation is the source of truth. AI tools should review the relevant documentation before implementing major changes and should not change approved product decisions without team approval.

---

## Security

Never commit:

* API keys
* Passwords
* Database credentials
* Payment credentials
* Private keys
* Production secrets
* Sensitive user documents

Use appropriate environment variables and secret-management practices.

---

## Project Goal

Build PetrolPartner as a reliable, secure, performant and scalable ride-sharing and fuel-cost-sharing platform.

**Ride Together. Share the Journey. Share the Fuel.**
