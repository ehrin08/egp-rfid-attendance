<p align="center"><img src="docs/egp-logo.png" alt="EGP logo" width="160"></p>

# EGP: RFID attendance with instant SMS to parents

**Efficient Gateway for Paperless Attendance** is a desktop kiosk system for a senior high school. Students tap an RFID card at the gate. The system logs the time, shows the student's photo on screen, and texts the parent within seconds that the child has arrived or left. Teachers print monthly attendance reports per section without touching a paper logbook.

<p align="center"><img src="docs/tap-in.gif" alt="Student taps an RFID card and the kiosk shows their photo, section and time in" width="720"></p>

Built as a capstone project (S.Y. 2022–2023). I kept developing it afterwards: an updated version I built was **still running at the school in November 2025**, in a dedicated kiosk enclosure.

| | |
|---|---|
| **Role** | Sole developer: hardware integration, database, UI, reporting |
| **Stack** | VB.NET (WinForms, .NET 4.7.2), Guna UI, MySQL/MariaDB, Crystal Reports |
| **Hardware** | 2 RFID readers (USB keyboard-wedge + PC/SC), GSM modem (serial/AT commands) |

---

## The problem

The school tracked attendance with paper logbooks at the gate and in each classroom.

- Parents had no way to know whether their child actually arrived at or left school.
- Advisers re-typed logbook entries into spreadsheets every month to make reports.
- Logbooks were easy to fake (writing a friend's name) and slow at peak arrival time.

## The solution

```
 Student taps card
        │
        ▼
 ┌──────────────┐   tap-in: keyboard-wedge reader → textbox + Enter
 │  EGP kiosk   │   tap-out: PC/SC reader, polled every tick (APDU FF CA 00 00 00)
 │  (VB.NET)    │
 └──────┬───────┘
        │ lookup card UID → student
        ▼
 ┌──────────────┐        ┌──────────────────────────┐
 │ MySQL / XAMPP│◄──────►│ Admin panel: students,   │
 │  egp_rfid    │        │ branding, announcements, │
 └──────┬───────┘        │ Crystal Reports by       │
        │                │ section + month          │
        ▼                └──────────────────────────┘
 ┌──────────────┐
 │ GSM modem    │  AT+CMGF=1 / AT+CMGS → SMS to parent
 │ (COM port)   │  "Your child <name> arrived at school at 7:02 AM"
 └──────────────┘
```

## Deployed at the school (2025)

<table>
<tr>
<td width="50%"><img src="docs/kiosk-hardware.jpg" alt="EGP kiosk enclosure at the school entrance with Tap In and Tap Out labels"></td>
<td width="50%"><img src="docs/card-tap.jpg" alt="Student ID card being tapped on the RFID reader"></td>
</tr>
<tr>
<td>The gate kiosk: monitor in a branded enclosure, with separate Tap In and Tap Out readers.</td>
<td>A student ID card tapped on the reader. The parent's phone gets the SMS a few seconds later.</td>
</tr>
</table>

The 2025 version I built adds the enclosure and sends parent alerts through an SMS gateway. The code in this repository is the original 2023 capstone version.

## Features

- **Two-gate tap in / tap out.** One reader per direction, so a single tap is enough. No mode switching.
- **Instant parent SMS** through a GSM modem using raw AT commands over a serial port. No paid SMS API needed.
- **Live kiosk screen** with the student's photo, name, section, timestamp, school branding, and an announcement ticker.
- **Birthday greeting** shown on screen when a student taps in on their birthday.
- **Admin panel**
  - Register, edit, search and delete students, with ID photos stored in the database
  - Filter students by section
  - Change school name, subheading, logo and announcement without touching code
- **Monthly reports.** Crystal Reports filtered by section and month, ready to print or export.

## Screenshots

**Kiosk after a tap.** Photo, section and time in. The parent gets an SMS at the same moment.

<img src="docs/scan-screen.png" alt="Kiosk scan screen with student card, school branding and announcement" width="800">

**Admin panel: attendance log.** Every tap in and out, live from MySQL.

<img src="docs/admin-log.png" alt="Admin panel log tab listing card IDs, names, sections and times" width="640">

**Monthly report.** Crystal Report filtered by section and month, ready to print.

<img src="docs/report.png" alt="Crystal Reports attendance report for one section and month" width="640">

_Screens are from the 2023 demo, using the developer's own test card._

## Tech stack

| Layer | Choice | Why |
|---|---|---|
| UI | VB.NET WinForms + Guna UI | Fast to build a full-screen kiosk on the school's existing Windows PCs |
| Data | MySQL / MariaDB (XAMPP) | Free, runs locally, no internet needed at the gate |
| Card readers | Keyboard-wedge USB + PC/SC (`PCSC` NuGet) | Cheap readers; PC/SC allowed reading a second reader independently |
| SMS | GSM modem + `System.IO.Ports.SerialPort` | Prepaid SIM costs far less than an SMS gateway subscription |
| Reports | Crystal Reports for VS | Printable, formatted reports teachers already recognise |

## Project structure

```
egp-case-study/
├── src/
│   ├── EGP.sln
│   └── EGP/
│       ├── Scan.vb            # kiosk screen: tap-in / tap-out handling, PC/SC polling
│       ├── SQL.vb             # all database access + SMS sending
│       ├── Admin Panel.vb     # student management, branding, reports
│       ├── Add Student.vb / Edit Student.vb
│       ├── Home.vb            # admin login
│       ├── CrystalReport1.rpt # monthly attendance report
│       └── Resources/         # icons and images
├── database/
│   └── schema.sql             # tables + FAKE demo data
└── docs/
    └── egp-logo.png
```

## Running it locally

1. Install **XAMPP** and start MySQL. Import `database/schema.sql` (phpMyAdmin → Import, or `mysql -u root < database/schema.sql`).
2. Open `src/EGP.sln` in **Visual Studio 2019/2022** with the .NET desktop workload.
3. Install **Crystal Reports for Visual Studio** (SP 13.0.x runtime).
4. Restore references: `MySql.Data` (8.0.x) and `PCSC` from NuGet. Guna UI 1 (`Guna.UI.dll`) needs to be added manually; update its HintPath in `EGP.vbproj`.
5. Hardware (optional for a UI demo):
   - Tap-in reader: any USB RFID reader that types the UID and presses Enter.
   - Tap-out reader: any PC/SC-compatible reader (e.g. ACR122U).
   - GSM modem: install the USB-serial driver (PL2303 for most cheap modems), then set the COM port on the scan screen (default `COM8`, 115200 baud).
6. Log in with the demo admin account from `schema.sql`, then change the password.

> Images `EGP.png`, `EGP 2.png` and the splash GIF are placeholders in this repo. The originals were large screenshots and a 32 MB animation.

## What I'd improve today

I wrote this as a student. Reviewing it now, these are the changes I would make before putting it in front of a real school again:

**Security**
- **SQL injection.** Almost every query is built by string concatenation (including the login query). Switch all queries to parameterised `MySqlCommand` parameters, as the insert-student query already does.
- **Plaintext admin password.** Hash with bcrypt/PBKDF2 and force a password change on first login.
- **Student data protection.** Photos, LRNs and parent phone numbers are personal data. Restrict DB access, back up encrypted, and add a data-retention rule.

**Bugs found during review**
- The `UPDATE log` statement on tap-in/tap-out filters by student but **not by date**, so it rewrites that student's rows for every previous day too. Add `AND Date = @date`.
- The tap-out fallback `INSERT` writes into `Time_in` instead of `Time_out`.
- The tap-out birthday check reads the tap-in field (`BdayIn`) instead of `BdayOut`.
- Edit Student saves the **name** textbox into `Contact`, overwriting the parent's phone number, and reads the photo from the wrong picture box.
- The "search within section" query mixes `AND`/`OR` without parentheses, so the section filter is ignored for most matches.

**Architecture**
- One shared global connection and command object for the whole app. Use a short-lived connection per operation (`Using` blocks) and a small repository class.
- Tap-in and tap-out are two copies of the same code. Merge them into one method with a direction parameter.
- Dates and times are stored as `VARCHAR`. Use `DATE`/`TIME` columns with a unique key on `(student, date)`.
- Queue SMS sends on a background worker so a slow modem never freezes the gate screen, and retry on failure.

**If I rebuilt it**
- A small web dashboard (Python/FastAPI or ASP.NET) so advisers can see attendance from any device.
- An SMS gateway API as an alternative to the GSM modem, plus a daily absence summary to advisers.
- CSV/Excel export and a Google Sheets sync for schools that already live in spreadsheets.

## Privacy note

This repository has **no real student or school data**. All names, card IDs, LRNs and phone numbers in `schema.sql` are made up.
