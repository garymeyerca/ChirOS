# ChirOS

**Practice management for chiropractors who care.**

ChirOS is a chiropractor-first practice management application built with privacy and compliance at its foundation. It handles scheduling, patient management, treatment notes, and billing while enforcing HIPAA/PIPEDA compliance at the code level.

## Features

### Scheduling
- **Service Types**: Define initial exam, adjustment, extended treatment, and consultation types with custom durations and rates
- **Availability Management**: Set recurring availability patterns with buffer times between appointments
- **Appointment Workflow**: State machine-driven appointments (scheduled → confirmed → in_progress → completed)
- **Privacy-First Calendar**: Patient identifiers (P-XXXX) shown instead of names for visual privacy

### Patient Management
- **Encrypted PHI**: All personally identifiable health information encrypted at rest using Rails ActiveRecord Encryption
- **Consent Tracking**: Digital consent forms with version tracking and expiration management
- **Soft Deletion**: 7-year retention policy for compliance with healthcare regulations

### Treatment Notes
- **Immutable Records**: Finalized notes cannot be modified - only amended
- **Amendment Trail**: Complete audit trail of all changes to clinical documentation
- **Content Integrity**: SHA-256 hashing ensures document integrity

### Billing
- **Stripe Integration**: Secure payment processing with webhook handling
- **Invoice Generation**: Create invoices from completed appointments
- **Idempotent Webhooks**: Duplicate event protection for reliable payment processing

### Security & Compliance
- **HIPAA/PIPEDA Compliant**: Built from the ground up for healthcare privacy requirements
- **Multi-Tenancy**: Row-level data isolation using acts_as_tenant
- **Audit Logging**: Immutable, append-only audit logs with PostgreSQL triggers preventing modification
- **Session Security**: 15-minute inactivity timeout, account lockout after failed attempts
- **PHI Filtering**: Comprehensive parameter filtering prevents PHI from appearing in logs

## Technology Stack

| Component | Technology |
|-----------|------------|
| Framework | Ruby on Rails 8.0 |
| Database | PostgreSQL |
| Frontend | Hotwire (Turbo + Stimulus) |
| CSS | Tailwind CSS |
| Multi-tenancy | acts_as_tenant |
| Authorization | Pundit |
| State Machines | AASM |
| Payments | Stripe |
| Background Jobs | Solid Queue |
| PHI Encryption | Rails ActiveRecord Encryption |

## Getting Started

### Prerequisites
- Ruby 3.2+
- PostgreSQL 14+
- Node.js 18+

### Installation

```bash
# Clone the repository
git clone https://github.com/garymeyerca/chiros.git
cd chiros

# Install dependencies
bundle install

# Setup database
bin/rails db:create db:migrate db:seed

# Start the server
bin/rails server
```

### Default Credentials (Development)
- **Email**: chiropractor@example.com
- **Password**: password123

## Architecture

### Multi-Tenancy
All models include `acts_as_tenant :account` ensuring queries are automatically scoped to the current practice. This prevents data leakage between practices at the database query level.

### Encryption Strategy
- **Deterministic Encryption**: Used for queryable fields (email)
- **Non-deterministic Encryption**: Used for all other PHI (names, addresses, clinical content)

### Audit Trail
Audit logs use PostgreSQL triggers to enforce immutability:
```sql
CREATE TRIGGER prevent_audit_log_modification
BEFORE UPDATE OR DELETE ON audit_logs
FOR EACH ROW EXECUTE FUNCTION prevent_audit_log_modification();
```

## Project Structure

```
app/
├── controllers/
│   ├── application_controller.rb    # Multi-tenancy, auth, audit
│   ├── appointments_controller.rb   # Scheduling workflow
│   ├── patients_controller.rb       # Patient CRUD with PHI handling
│   ├── clinical_notes_controller.rb # Immutable note management
│   └── invoices_controller.rb       # Billing operations
├── models/
│   ├── concerns/
│   │   ├── account_scoped.rb        # Multi-tenancy concern
│   │   └── soft_deletable.rb        # Retention-aware soft delete
│   ├── account.rb                   # Practice/tenant
│   ├── appointment.rb               # AASM state machine
│   ├── patient.rb                   # Encrypted PHI fields
│   ├── clinical_note.rb             # Immutability enforcement
│   └── audit_log.rb                 # Append-only logging
├── policies/                        # Pundit authorization
├── services/
│   └── stripe_webhook_handler.rb    # Idempotent webhook processing
└── views/
    ├── layouts/
    │   ├── application.html.erb     # App layout with sidebar
    │   └── marketing.html.erb       # Landing page layout
    └── pages/
        └── home.html.erb            # Marketing landing page
```

## Design

The application features an "Organic Calm with Editorial Sophistication" aesthetic:
- **Typography**: Fraunces (display) + Source Sans 3 (body)
- **Color Palette**: Sage greens, warm creams, terracotta accents
- **Philosophy**: Calming, professional design that resonates with healthcare professionals

## License

Copyright 2026. All rights reserved.

## Support

For questions or support, please open an issue on GitHub.
