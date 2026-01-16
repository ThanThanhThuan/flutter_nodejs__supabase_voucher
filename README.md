# Contact & Voucher Management System

**1. Project Overview**

This is a full-stack mobile application that allows users to manage Contacts (Personal CRM) and issue Vouchers (Credit distribution).

    Contacts: Create, Read, Update, Delete (CRUD) contacts with profile images, dates of birth, and current credit balance.

    Vouchers: Create vouchers that are assigned to multiple contacts simultaneously, adding specific credit amounts to them.

**2. Technology Stack**
   
Layer	Technology	Purpose
Frontend	Flutter	Mobile UI framework.
State Mgmt	Riverpod	Manages application state (StateNotifierProvider) and dependency injection.
UI UX	Slivers	Advanced scrolling effects (SliverAppBar, SliverList) for a modern look.
Backend	Node.js + Express	REST API Proxy. Handles file uploads (multer) and business logic.
Database	Supabase (PostgreSQL)	Relational database. Handles complex joins and data persistence.
Storage	Supabase Storage	S3-compatible object storage for hosting Contact profile images.
<img width="457" height="892" alt="image" src="https://github.com/user-attachments/assets/0daf681f-2d2a-4790-8b8e-be216e51d0b3" />


**4. Database Schema (Supabase)**

We have three tables establishing a One-to-Many relationship between Vouchers and Contacts.

    contacts

        id (PK), name, phone, image_url (Text)

        date_of_birth (Date), credit (Numeric)

    vouchers

        id (PK), voucher_code, description, date_of_issue

    voucher_details (Linking Table)

        id (PK)

        voucher_id (FK -> vouchers)

        contact_id (FK -> contacts)

        credit_to_add (Numeric)

4. Backend API (Node.js)

The server runs on port 3000 and exposes the following RESTful endpoints:
Contacts

    GET /contacts: Fetches all contacts.

    POST /contacts: Creates a contact. Handles multipart/form-data to upload the image to Supabase Bucket, gets the public URL, and saves text data to DB.

    PUT /contacts/:id: Updates a contact. If a new image is sent, it replaces the old URL.

    DELETE /contacts/:id: Removes the contact.

Vouchers

    GET /vouchers: Fetches vouchers including nested voucher_details and the associated contact info (Deep Select).

    POST /vouchers: Transactional Insert.

        Inserts the Voucher header.

        Iterates through the provided list of contacts and inserts rows into voucher_details.

    DELETE /vouchers/:id: Deletes voucher (Cascade delete removes details automatically).

**5. Frontend Architecture (Flutter)**

The app is divided into two main screens via a Bottom Navigation Bar.
A. State Management (Riverpod)

    contactProvider: Manages List<Contact>. Handles API calls for adding/editing contacts and uploading images.

    voucherProvider: Manages List<Voucher>. Handles fetching deep nested data and formatting the complex JSON body for voucher creation.

B. Screens & UI Components

    Contact Screen (HomePage):

        Uses CustomScrollView with a SliverAppBar (collapsing header image).

        Displays contacts in a SliverList.

        Interactive: Swipe-to-delete, Tap-to-edit.

        Forms: Reusable ContactForm modal for both creating and editing users, including DatePicker and ImagePicker.

    Voucher Screen:

        Lists vouchers using ExpansionTile to show/hide the list of contacts associated with that voucher.

        Voucher Creation Form: A complex form that allows the user to:

            Input Voucher Code/Date.

            Select a Contact from a Dropdown.

            Input Credit Amount.

            "Add to List": Temporarily adds the selection to a UI list before submitting the whole bundle to the backend.

**6. File Structure**
code Text

root/
├── backend/
│   ├── .env                 # Supabase Keys
│   ├── .gitignore           # Ignores node_modules
│   ├── package.json         # Dependencies (express, multer, supabase-js)
│   └── server.js            # Main API logic
│
├── lib/
│   ├── models/
│   │   ├── contact.dart     # JSON serialization for Contact
│   │   └── voucher.dart     # JSON serialization for Voucher & VoucherDetails
│   ├── providers/
│   │   ├── contact_provider.dart # API calls for Contacts
│   │   └── voucher_provider.dart # API calls for Vouchers
│   ├── main.dart            # App Entry, MainScreen (BottomNav), HomePage (Slivers)
│   ├── voucher_page.dart    # Voucher List UI
│   └── voucher_form.dart    # Complex form to add multiple contacts to a voucher
└── pubspec.yaml             # Flutter Dependencies

**7. How to Run**

    Supabase: Ensure tables are created and Storage bucket contact-images is Public.

    Backend:
    code Bash

    cd backend
    npm install
    node server.js

    Frontend:

        Ensure baseUrl in providers matches your machine (e.g., localhost for iOS Simulator, 10.0.2.2 for Android Emulator).
    code Bash

    flutter pub get
    flutter run
