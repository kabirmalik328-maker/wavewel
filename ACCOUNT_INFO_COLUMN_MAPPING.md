# Account Information Section - Column Mapping Specification

This document defines the precise database column names for each data field displayed in the account information section of the user profile screen.

---

## 1. PROFILES TABLE - Primary Account Data Source

The account information section pulls data from the `profiles` table in Supabase. Below is the complete column mapping:

### Core Identity Fields

| UI Display Label | Database Column Name | Data Type | Required | Description |
|------------------|---------------------|-----------|----------|-------------|
| **Afia ID** | `afia_id` | TEXT | Yes | Auto-generated unique identifier (format: AFIA-XXXXXXXX) |
| **Profile ID (Sahha)** | `sahha_profile_id` | TEXT | No | Sahha ecosystem profile identifier |
| **Full Name** | `full_name` | TEXT | No | User's display name |
| **Email** | `email` | TEXT | Yes | User's email address (from Auth) |
| **Avatar** | `avatar_url` | TEXT | No | URL to user's profile image |

### Contact Information

| UI Display Label | Database Column Name | Data Type | Required | Description |
|------------------|---------------------|-----------|----------|-------------|
| **Phone** | `phone` OR `phone_number` | TEXT | No | User's phone number (both columns exist for legacy support) |

### Personal Details

| UI Display Label | Database Column Name | Data Type | Required | Description |
|------------------|---------------------|-----------|----------|-------------|
| **Age** | `age` | TEXT | No | User's age |
| **Date of Birth** | `date_of_birth` | DATE | No | User's birth date (YYYY-MM-DD format) |
| **Gender** | `gender` | TEXT | No | User's gender identity |

### Health & Device Settings

| UI Display Label | Database Column Name | Data Type | Required | Description |
|------------------|---------------------|-----------|----------|-------------|
| **Biometric Enabled** | `biometric_enabled` | BOOLEAN | No | Whether biometric login is active |
| **Biometric Device ID** | `biometric_device_id` | TEXT | No | Linked device identifier |
| **Language Preference** | `language_preference` | TEXT | No | Selected app language (default: 'en') |

### Metadata Fields

| UI Display Label | Database Column Name | Data Type | Required | Description |
|------------------|---------------------|-----------|----------|-------------|
| **Member Since** | `created_at` | TIMESTAMP WITH TIME ZONE | Yes | Account creation timestamp |
| **Last Updated** | `updated_at` | TIMESTAMP WITH TIME ZONE | Yes | Last profile modification timestamp |

---

## 2. Account Information Card UI Components

### Primary Card (AccountInformationCard)

The main account information card displays these fields in order:

```
┌─────────────────────────────────────────────────────┐
│  ACCOUNT INFORMATION                                │
│                                                     │
│  ┌───────────────────────────────────────────────┐  │
│  │  AFIA ID                    [Logo Icon]      │  │
│  │  AFIA-XXXXXXXX                               │  │
│  └───────────────────────────────────────────────┘  │
│                                                     │
│  Profile ID:     [sahha_profile_id value]          │
│                                                     │
│  Name:           [full_name value]                  │
│                                                     │
│  Member Since:   [created_at formatted date]         │
└─────────────────────────────────────────────────────┘
```

**Column Mapping:**
- `AppStrings.afiaId` → `afia_id`
- `AppStrings.profileId` → `sahha_profile_id`
- `AppStrings.name` → `full_name`
- `AppStrings.memberSince` → `created_at`

---

## 3. Profile Progress Card - Completion Tracking

The profile progress card tracks completion status based on these fields:

### Required Fields for 100% Completion

| Check Key | Database Column | Validation |
|-----------|----------------|------------|
| `AppStrings.name` | `full_name` | Not null and not empty |
| `AppStrings.email` | `email` | Not null and not empty |
| `AppStrings.avatar` | `avatar_url` | Not null and not empty |
| `AppStrings.phone` | `phone` OR `phone_number` | Not null and not empty |
| `AppStrings.age` | `age` | Not null and not empty |
| `AppStrings.weight` | `weight` (from `health_records` table) | Not null |

### Secondary Fields (health_records table)

| UI Display Label | Database Table | Column Name | Data Type |
|------------------|----------------|-------------|-----------|
| Weight | health_records | `weight` | DECIMAL(5,2) |
| Height | health_records | `height` | DECIMAL(5,2) |
| Blood Pressure Systolic | health_records | `blood_pressure_systolic` | INTEGER |
| Blood Pressure Diastolic | health_records | `blood_pressure_diastolic` | INTEGER |
| Heart Rate | health_records | `heart_rate` | INTEGER |
| Steps Goal | health_records | `steps_goal` | INTEGER |
| Water Intake Goal | health_records | `water_intake_goal` | INTEGER |

---

## 4. SQL Column Reference

### PROFILES Table (Complete)

```sql
CREATE TABLE IF NOT EXISTS profiles (
  id                      UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  afia_id                 TEXT,           -- Column A: Unique Afia ID
  sahha_profile_id        TEXT,           -- Column B: Sahha Profile ID
  full_name               TEXT,           -- Column C: User's full name
  email                   TEXT NOT NULL,  -- Column D: User's email
  avatar_url              TEXT,           -- Column E: Profile image URL
  phone                   TEXT,           -- Column F: Phone number (primary)
  phone_number            TEXT,           -- Column G: Phone number (alternate)
  date_of_birth           DATE,           -- Column H: Birth date
  age                     TEXT,           -- Column I: Age (string)
  gender                  TEXT,           -- Column J: Gender
  biometric_enabled       BOOLEAN DEFAULT FALSE,
  biometric_device_id     TEXT,
  language_preference     TEXT DEFAULT 'en',
  created_at              TIMESTAMP WITH TIME ZONE DEFAULT now(),
  updated_at              TIMESTAMP WITH TIME ZONE DEFAULT now()
);
```

### Excel/CSV Import Format (Column Letters)

If importing user data from Excel/CSV, use this column mapping:

| Column Letter | Database Column | Sample Value |
|--------------|----------------|--------------|
| A | `id` | 550e8400-e29b-41d4-a716-446655440000 |
| B | `afia_id` | AFIA-A1B2C3D4 |
| C | `sahha_profile_id` | SampleProfile-abc123 |
| D | `full_name` | John Doe |
| E | `email` | john.doe@example.com |
| F | `avatar_url` | https://example.com/avatar.jpg |
| G | `phone` | +1234567890 |
| H | `phone_number` | +1234567890 |
| I | `date_of_birth` | 1990-01-15 |
| J | `age` | 35 |
| K | `gender` | Male |
| L | `biometric_enabled` | true |
| M | `biometric_device_id` | DEVICE-001 |
| N | `language_preference` | en |
| O | `created_at` | 2024-01-15 10:30:00+00 |
| P | `updated_at` | 2024-01-15 10:30:00+00 |

---

## 5. Data Integrity Rules

### Constraints

1. **Email**: Must be unique, NOT NULL (enforced by Auth)
2. **Afia ID**: Must be unique (enforced by unique index)
3. **Phone/Phone Number**: Either can be used, but prefer `phone`
4. **Date of Birth**: Must be valid date in past
5. **Age**: Should match date_of_birth calculation (if both provided)

### Validation Queries

```sql
-- Check for missing required fields
SELECT 
  id,
  CASE WHEN full_name IS NULL OR full_name = '' THEN 'missing_name' END,
  CASE WHEN email IS NULL OR email = '' THEN 'missing_email' END,
  CASE WHEN afia_id IS NULL OR afia_id = '' THEN 'missing_afia_id' END
FROM profiles
WHERE 
  full_name IS NULL OR full_name = ''
  OR email IS NULL OR email = ''
  OR afia_id IS NULL OR afia_id = '';
```

---

## 6. Frontend Data Access Pattern

### Reading Profile Data (SupabaseService.getProfile)

```dart
// Returns Map<String, dynamic> with these keys:
{
  'id': '550e8400-e29b-41d4-a716-446655440000',
  'afia_id': 'AFIA-A1B2C3D4',
  'sahha_profile_id': 'SampleProfile-abc123',
  'full_name': 'John Doe',
  'email': 'john.doe@example.com',
  'avatar_url': 'https://...',
  'phone': '+1234567890',
  'date_of_birth': '1990-01-15',
  'age': '35',
  'gender': 'Male',
  'biometric_enabled': true,
  'language_preference': 'en',
  'created_at': '2024-01-15T10:30:00.000Z',
  'updated_at': '2024-01-15T10:30:00.000Z'
}
```

---

## Summary Table

| # | Data Field | Database Column | Table | Data Type |
|---|------------|-----------------|-------|-----------|
| 1 | Afia ID | `afia_id` | profiles | TEXT |
| 2 | Profile ID (Sahha) | `sahha_profile_id` | profiles | TEXT |
| 3 | Name | `full_name` | profiles | TEXT |
| 4 | Email | `email` | profiles | TEXT |
| 5 | Avatar | `avatar_url` | profiles | TEXT |
| 6 | Phone | `phone` | profiles | TEXT |
| 7 | Age | `age` | profiles | TEXT |
| 8 | Date of Birth | `date_of_birth` | profiles | DATE |
| 9 | Gender | `gender` | profiles | TEXT |
| 10 | Member Since | `created_at` | profiles | TIMESTAMP WITH TIME ZONE |
| 11 | Last Updated | `updated_at` | profiles | TIMESTAMP WITH TIME ZONE |
| 12 | Weight | `weight` | health_records | DECIMAL(5,2) |
| 13 | Height | `height` | health_records | DECIMAL(5,2) |

---

*Document Version: 1.0*  
*Last Updated: 2026-03-12*  
*Project: Afia Wellness Dashboard*
