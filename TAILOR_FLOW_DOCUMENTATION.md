TAILOR FLOW - COMPREHENSIVE APP DOCUMENTATION

================================================================================
1. OVERVIEW
================================================================================

What is Tailor Flow?

Tailor Flow is a comprehensive mobile management system designed for tailor shops and bespoke clothing businesses. It streamlines the entire order lifecycle, from initial customer intake through final delivery. The app provides a centralized platform for shop owners, tailors, and cutting masters to collaborate efficiently and keep customers informed about their orders at every stage.

Why Was It Built?

Traditional tailor shops often struggle with:
- Manual order tracking and disorganization
- Difficulty coordinating work between cutters and tailors
- Poor communication with customers about order status
- Lack of inventory management
- No centralized record of customer measurements
- Difficulty scaling operations

Tailor Flow solves these problems by providing a structured, digital workflow that improves efficiency, reduces errors, and enhances the customer experience. It's built specifically for Indian garment types and cultural tailoring needs, with support for everything from daily wear to traditional ceremonial attire.


================================================================================
2. PROBLEMS SOLVED
================================================================================

For Shop Owners / Admins:
- Centralized control over all orders, customers, and staff
- Real-time dashboard with key metrics and pending approvals
- Inventory management with low stock alerts
- Ability to manage and assign multiple tailors and cutting masters
- Clear visibility into production bottlenecks

For Tailors:
- Simple, focused interface showing only assigned orders
- Clear measurement data for each garment type
- Easy status updates without confusion
- Dashboard showing active workload
- Reduced need for physical note-taking

For Cutting Masters:
- Dedicated workflow for cutting assignments
- Bulk assignment capabilities to distribute work efficiently
- Clear handoff to tailors with tailor assignment
- Focused dashboard with cutting-specific tasks
- Streamlined stitching team assignment

For Customers:
- Real-time order status tracking without contacting the shop
- Shop information and contact details readily available
- Visual confirmation with photos when orders are ready
- Optional shop code for multi-location tracking
- Mobile-friendly interface accessible anywhere


================================================================================
3. KEY FEATURES
================================================================================

Order Management
- Create orders with garment details and pricing
- Track orders through complete lifecycle: Order Placed → Cutting → In Stitching → Final Touches → Ready for Pickup
- Set due dates for each order
- Track advance payments and balance due amounts
- Upload photos when orders are ready for pickup
- Pending approval system for ready orders
- Bulk assign orders to multiple workers at once

Customer Management
- Maintain comprehensive customer database with contact information
- Store body measurements for different garment types
- Quick lookup when creating new orders
- Customer notes and history

Measurement System
- Support for 10+ Indian garment types with specific measurements
- Garment types: Pant, Shirt, Coat, Jacket, Kurta, Salwar, Sherwani, Lehenga, Saree, Other
- Unique measurement fields for each garment (e.g., blouse measurements for sarees and lehengas)
- Tailor notes on measurements
- Easy reference for tailors during production

Inventory Management
- Track fabric and material inventory
- Increment and decrement stock quantities
- Grid view for quick access
- Low stock visibility for admins

Worker Management
- Create and manage tailor accounts
- Create and manage cutting master accounts
- Assign orders to specific workers
- Track worker assignments and productivity

Dashboard Analytics
- Overview of total active orders by status
- Recent orders list
- Low stock alerts
- Quick statistics on shop performance

Order Photo Documentation
- Capture or upload photos when orders are ready
- Visual confirmation for customers
- Before/after comparison capabilities
- Cloud storage integration for photo persistence

Payment Tracking
- Record advance payment amounts
- Calculate and display balance due
- Track payment status at a glance

Public Customer Portal
- Phone number-based order lookup
- Optional shop code filtering
- No login required
- Real-time status updates
- Shop information display


================================================================================
4. USER ROLES & PERMISSIONS
================================================================================

Admin (Shop Owner)
Responsibilities: Complete shop management and oversight
Primary Activities:
- Dashboard monitoring and strategic oversight
- Customer database management (add, edit, view, delete)
- Order creation and lifecycle management
- Order assignment to tailors and cutting masters
- Approval of completed orders with photo verification
- Inventory stock management
- Staff management (add/remove tailors and cutting masters)
- Bulk order assignment for efficient distribution
- Financial tracking and payment management
Access to Screens:
- Dashboard (home page with metrics)
- Customers (list, create, edit, view detailed profiles)
- Orders (comprehensive list with filters, create, edit, detailed view)
- Inventory (grid view with increment/decrement controls)
- Tailors (list, add new, remove existing)
- Cutting Masters (list, add new, remove existing)
- Pending Approvals (review and approve ready orders)
- Bulk Assign (distribute multiple orders at once)

Tailor
Responsibilities: Execute stitching work and update progress
Primary Activities:
- View assigned orders with measurement specifications
- Review garment-specific measurements
- Update order status from Cutting to In Stitching through Final Touches
- View customer information
- Add notes on measurements if needed
- Monitor dashboard for workload
Access to Screens:
- Dashboard (active orders and workload summary)
- Assigned Orders (list of work items)
- Order Details (full measurement data, status update capability)
Notes: Read-only access to measurements. Cannot modify measurements, only view them during production.

Cutting Master
Responsibilities: Manage cutting phase and distribute work to tailors
Primary Activities:
- View orders in Cutting phase
- Update cutting status to indicate completion
- Assign completed cut pieces to specific tailors
- Bulk assign cut pieces to multiple tailors
- Monitor cutting workload on dashboard
- View tailor availability for assignment
Access to Screens:
- Dashboard (cutting work overview)
- Cutting Orders (list of items to cut)
- Order Details (view specifications, update cutting completion status)
- Tailor Assignment (assign individual or bulk orders to tailors)
- Bulk Assign Interface (batch process tailor assignments)

Customer (Public User)
Responsibilities: Self-service order tracking
Primary Activities:
- Search orders by phone number
- View real-time order status
- See shop information and contact details
- Verify order completion with photos
- Optional shop code entry for multi-location filtering
Access to Screens:
- Order Search (public landing page)
- Order Status View (real-time tracking with visual progress indicator)
Notes: No login required. Limited to viewing own orders. Cannot modify or create anything.


================================================================================
5. ORDER WORKFLOW
================================================================================

Complete Order Lifecycle

1. Order Placed
Entry Point: Admin creates order in system
What Happens:
- Order details recorded (customer, garment type, measurements, price, advance)
- Unique order number generated
- Status set to "Order Placed"
- Order appears in admin dashboard and system

2. Cutting Phase
Initiated By: Admin or Cutting Master assigns order to cutting master
Process:
- Cutting Master receives assignment notification
- Reviews order specifications and measurements
- Performs cutting work
- Updates status to "In Stitching" only after completing cuts
- Can bulk assign multiple cut pieces to tailors
Responsibility: Cutting Master

3. In Stitching Phase
Initiated By: Cutting Master or Tailor updates status after pieces passed
Process:
- Tailor receives assigned order
- Reviews measurements and notes
- Performs stitching work based on measurements
- Updates status to "Final Touches" when stitching complete
Responsibility: Tailor

4. Final Touches Phase
Initiated By: Tailor updates status
Process:
- Final adjustments and finishing work
- Hemming, button placement, quality checks
- Pressing and finishing
- Updates status to "Ready for Pickup" when complete
Responsibility: Tailor

5. Ready for Pickup
Initiated By: Tailor updates status
Final Steps:
- Admin receives order for final approval
- Admin uploads photo of completed garment
- Admin approves order completion
- Order becomes visible to customer in tracking system
- Customer receives notification if applicable
- Order remains visible in customer history

Status Visibility:
- Customers see "Ready for Pickup" and receive alerts
- Shop operations team sees complete workflow
- Each role has focused view of their assigned work

Key Workflow Rules:
- Orders can only progress forward in the workflow
- Admin approval required before customer can see "Ready for Pickup"
- Each status must be completed before advancing
- Measurements locked once order created (quality assurance)
- Photos required for final approval (documentation)


================================================================================
6. GARMENT TYPES & MEASUREMENTS SUPPORTED
================================================================================

Supported Garment Types

1. Pant
Common Use: Trousers, formal pants, casual pants
Unique Measurements:
- Length (overall garment length)
- Waist (waist circumference)
- Hip (hip circumference)
- Thigh (thigh width)
- Knee (knee width)
- Bottom (ankle or bottom width)
- Crotch (crotch to bottom length)

2. Shirt
Common Use: Formal shirts, casual shirts, dress shirts
Unique Measurements:
- Length (shoulder to hem)
- Shoulder (shoulder width)
- Chest (chest circumference)
- Waist (waist circumference)
- Sleeve Length (shoulder to wrist)
- Bicep (arm circumference at bicep)
- Collar (neck circumference)
- Cuff (wrist circumference)

3. Coat
Common Use: Blazers, coats, formal jackets
Unique Measurements:
- Length (shoulder to hem)
- Shoulder (shoulder width)
- Chest (chest circumference)
- Waist (waist circumference)
- Hip (hip circumference)
- Sleeve Length (shoulder to wrist)
- Armhole (armpit to armpit across back)
- Cross Back (shoulder blade to shoulder blade)

4. Jacket
Common Use: Casual jackets, sports coats
Unique Measurements:
- Length (shoulder to hem)
- Shoulder (shoulder width)
- Chest (chest circumference)
- Waist (waist circumference)
- Sleeve (shoulder to wrist)
- Neck (neck circumference)

5. Kurta
Common Use: Traditional Indian tunic, casual wear, ethnic fashion
Unique Measurements:
- Length (shoulder to hem)
- Shoulder (shoulder width)
- Chest (chest circumference)
- Waist (waist circumference)
- Hip (hip circumference)
- Sleeve Length (shoulder to wrist)
- Collar (neck circumference)
- Slits (side slit length)

6. Salwar
Common Use: Traditional loose trousers (bottom of salwar kameez)
Unique Measurements:
- Length (waist to ankle)
- Waist (waist circumference)
- Hip (hip circumference at widest point)
- Crotch (crotch to ankle)
- Bottom (ankle circumference)

7. Sherwani
Common Use: Traditional formal wear for men, weddings, ceremonial occasions
Unique Measurements:
- Length (shoulder to hem)
- Shoulder (shoulder width)
- Chest (chest circumference)
- Waist (waist circumference)
- Hip (hip circumference)
- Sleeve Length (shoulder to wrist)
- Armhole (armpit to armpit across back)
- Cross Back (shoulder blade to shoulder blade)

8. Lehenga
Common Use: Traditional Indian skirt with blouse (women's traditional wear)
Skirt Measurements:
- Skirt Length (waist to hem)
- Skirt Waist (waist circumference)
- Skirt Hip (hip circumference)
Blouse Measurements:
- Blouse Length (shoulder to waist)
- Blouse Chest (chest circumference)
- Blouse Underbust (underbust circumference)
- Blouse Shoulder (shoulder width)
- Blouse Sleeve (shoulder to wrist)

9. Saree (with Blouse & Petticoat)
Common Use: Traditional Indian six-yard garment
Blouse Measurements:
- Blouse Length (shoulder to waist)
- Blouse Chest (chest circumference)
- Blouse Underbust (underbust circumference)
- Blouse Shoulder (shoulder width)
- Blouse Sleeve (shoulder to wrist)
Petticoat Measurements:
- Petticoat Length (waist to ankle)
- Petticoat Waist (waist circumference)

10. Other
Use: Custom or unlisted garment types
Notes: No specific measurement template. Notes field can be used for custom specifications.

Measurement Recording:
- All measurements in centimeters (standard Indian tailoring)
- Optional notes field for special instructions
- Measurements attached to individual customers
- Reusable across multiple orders (with option to adjust per order)


================================================================================
7. SCREEN GUIDE BY ROLE
================================================================================

ADMIN SCREENS

Home / Role Selection Screen
Purpose: Entry point for the app
Features:
- Select user role (Admin, Tailor, Cutting Master, or Customer)
- Quick navigation to role-specific login/access

Admin Dashboard
Purpose: Central hub for shop overview
Displays:
- Key metrics (total active orders, orders by status)
- Recent orders overview
- Low stock inventory alerts
- Quick links to common tasks
- Pending approvals count

Admin Customer Management

Customers List Screen
Purpose: View all customers in database
Features:
- Searchable customer list
- View customer contact information
- Edit customer details
- Delete customer records
- Create new customer

Customer Detail Screen
Purpose: Deep dive into single customer profile
Shows:
- Complete contact information
- Phone number and notes
- All measurements on file (by garment type)
- Order history
- Edit and delete options

Customer Form Screen (Create/Edit)
Purpose: Add new customers or update existing ones
Fields:
- Name
- Phone number
- Personal notes
- Measurement data (added separately)

Admin Order Management

Orders List Screen
Purpose: Central order repository
Features:
- View all orders with status
- Filter orders by status (Order Placed, Cutting, In Stitching, Final Touches, Ready for Pickup)
- Search orders by order number or customer
- Quick status indicators
- Sort and organize workflow
- Create new order
- Edit existing order
- View detailed order information

Order Detail Screen
Purpose: Full order information and management
Shows:
- Order number and garment type
- Customer information (name, phone)
- Measurements for the specific garment
- Price, advance paid, balance due
- Due date
- Assigned cutting master and tailor
- Current status with date
- Action buttons for status updates
- Photo of ready garment (if applicable)

Order Form Screen
Purpose: Create or edit orders
Fields:
- Customer selection or creation
- Garment type selection
- Description/notes
- Price amount
- Advance payment amount
- Due date
- Tailor assignment
- Cutting master assignment

Bulk Assign Screen
Purpose: Assign multiple orders at once
Features:
- Select multiple orders
- Choose tailor to assign to
- Execute bulk assignment
- Efficient for large batches

Pending Approvals Screen
Purpose: Review and approve completed orders
Process:
- View orders awaiting approval
- Upload photo of completed garment
- Verify quality and correctness
- Approve for customer visibility
- Reject if needed for rework

Admin Inventory Management

Inventory Screen
Purpose: Manage fabric and material stock
Display:
- Grid view of all inventory items
- Item names and quantities
- Low stock visual indicators
- Quick increment/decrement buttons
- Update tracking

Admin Staff Management

Tailors List Screen
Purpose: View and manage all tailors
Features:
- List of all tailor accounts
- Tailor names and usernames
- Creation date
- Add new tailor
- Remove tailor
- Bulk operations

Tailor Form Screen
Purpose: Create or edit tailor accounts
Fields:
- Tailor name
- Username (login credential)
- Assign to shop

Cutting Masters List Screen
Purpose: View and manage all cutting masters
Features:
- List of all cutting master accounts
- Names and usernames
- Creation date
- Add new cutting master
- Remove cutting master

Cutting Master Form Screen
Purpose: Create or edit cutting master accounts
Fields:
- Cutting master name
- Username (login credential)
- Assign to shop


TAILOR SCREENS

Tailor Dashboard
Purpose: Tailor's personal work hub
Displays:
- Assigned orders waiting for tailor
- Orders currently being worked on
- Completed orders (last stitching phase)
- Quick stats on workload
- No access to create or delete orders

Tailor Order Detail Screen
Purpose: View specific order assignment
Shows:
- Order number and garment type
- Customer name and phone
- Complete measurements for the garment
- Tailor notes from measurements
- Current status
- Buttons to update status to next phase
- Read-only measurement view

Notes:
- Tailors cannot view other assigned work
- Cannot modify measurements
- Cannot create new orders
- Can only update status when work is complete


CUTTING MASTER SCREENS

Cutting Master Dashboard
Purpose: Cutting master's work overview
Displays:
- Orders assigned to cutting phase
- Cut pieces waiting to be assigned to tailors
- Completed assignments
- Workload summary

Cutting Master Order Detail Screen
Purpose: View order cutting specifications
Shows:
- Order number and garment type
- Customer information
- Full measurements for reference
- Current cutting status
- Button to mark cutting as complete and ready for assignment
- Cannot modify measurements

Cutting Master Tailor Assignment Screen
Purpose: Assign completed cut pieces to tailors
Features:
- View list of tailors available in shop
- Select individual order to assign
- Choose tailor to receive assignment
- Update status when assigning
- Confirmation of assignment

Cutting Master Bulk Assign Screen
Purpose: Assign multiple cut pieces at once
Features:
- Select multiple orders ready for assignment
- Choose tailor to receive batch
- Execute bulk assignment
- Efficient workflow for high volume


CUSTOMER (PUBLIC) SCREENS

Home / Order Search Screen
Purpose: Public entry point for customers
Features:
- Input phone number field
- Optional shop code entry
- Search button
- Previous session recovery (auto-fill if available)
- Clear session option

Order Tracking View Screen
Purpose: Display customer's orders
Shows:
- Shop name and contact information (if available)
- Customer name greeting
- List of all orders for that customer
- Order number and garment type
- Current status badge
- Visual progress indicator (Order Placed → Cutting → Stitching → Final Touches → Ready)
- Due date
- Photo of completed garment (for Ready for Pickup orders)
- "Ready for Pickup" notification banner if applicable
- No editing or modification capabilities


================================================================================
8. TECHNICAL STACK
================================================================================

Frontend Framework
- Flutter 3.0+ (cross-platform mobile development)
- Dart 3.0+ (programming language)

State Management
- Flutter Riverpod 2.5.1 (modern state management and dependency injection)

Navigation
- GoRouter 13.2.0 (declarative routing and deep linking)

HTTP & API Communication
- http 1.2.0 (REST API client)
- JWT bearer token authentication (secure API requests)

Data Persistence
- shared_preferences 2.2.2 (local storage for tokens and user preferences)

UI Components & Libraries
- Flutter Material Design (core UI framework)
- flutter_slidable 3.1.0 (swipe actions on list items)
- shimmer 3.0.0 (loading state animations)
- badges 3.1.2 (notification badges on items)
- image_picker 1.1.2 (camera and gallery access for photos)
- intl 0.19.0 (date and time formatting)
- cupertino_icons 1.0.2 (iOS-style icons)

Backend Integration
- Express.js REST API (backend server)
- MongoDB (database)
- JWT authentication
- Cloudinary (image hosting and management)

Platform Support
- Android minimum SDK: 21 (Android 5.0+)
- Responsive design for phones and tablets
- Dark mode support throughout app

Development Tools
- Flutter Lints 3.0.0 (code quality and style)
- flutter_launcher_icons 0.14.3 (app icon management)

Build & Deployment
- Gradle (Android build system)
- APK distribution for Android
- Version: 1.0.0+1


================================================================================
9. FREQUENTLY ASKED QUESTIONS
================================================================================

Q1: How do customers track their orders?
A: Customers visit the home screen, enter their 10-digit phone number, and optionally provide their shop code. They can see all their orders with real-time status updates. No login is required.

Q2: Can I use Tailor Flow for my small shop with just one tailor?
A: Absolutely. The app scales from single-person shops to larger operations with multiple tailors and cutting masters. You can assign all orders to your single tailor and manage everything from the admin dashboard.

Q3: What happens if I need to modify a customer's measurements?
A: You can edit measurements in the customer detail screen and save new versions. Previous measurement records are not visible in the interface, but you can always update them for future orders.

Q4: How do I assign orders to both a cutting master and a tailor?
A: When creating an order, select both the cutting master and tailor during order creation, or use the Bulk Assign feature to assign multiple orders efficiently. The workflow automatically progresses through the cutting phase before the tailor's work begins.

Q5: What if a customer wants to see a photo of the completed garment?
A: When an order is ready, the admin uploads a photo during the approval process. This photo appears in the customer's order tracking view under "Ready for Pickup" status.

Q6: Can tailors see other tailors' assigned orders?
A: No. Each tailor sees only the orders assigned to them personally. This keeps their interface focused and prevents confusion.

Q7: How do I handle urgent orders that need faster processing?
A: Set a nearby due date during order creation, and it will display in the admin dashboard. You can prioritize assignment and monitor progress closely through the dashboard.

Q8: What garment types can I record measurements for?
A: The app supports Pant, Shirt, Coat, Jacket, Kurta, Salwar, Sherwani, Lehenga, Saree, and Other. Each has garment-specific measurement fields tailored to traditional Indian tailoring.

Q9: Is the app available offline?
A: The app requires internet connection to sync data with the backend. However, previously loaded data may remain visible momentarily before requiring a refresh.

Q10: How do I create a backup of my customer and order data?
A: All data is stored on the backend server. Regular backups should be configured on the server side. Contact your backend administrator for data export options.

Q11: Can I edit an order after it's been created?
A: Yes, you can edit order details (due date, price, payment amounts) before work begins. Once a tailor or cutting master begins work, modifications should be coordinated carefully to avoid rework.

Q12: How does the payment tracking work?
A: You record the advance payment amount when creating the order. The app calculates the balance due (total price minus advance). This helps track which customers still owe payment upon pickup.


================================================================================
10. GETTING STARTED - SETUP & INSTALLATION
================================================================================

For Shop Owners & Admins

Initial App Installation:
1. Download the Tailor Flow APK from your provider (Android device required)
2. Tap the APK file to install
3. Grant requested permissions (camera for photos, storage for image operations)
4. Launch the app

First-Time Setup:
1. Open the app and select "Shop Owner" role
2. Create a new shop account with:
   - Shop name
   - Shop address
   - Shop phone number
   - Shop code (unique identifier for multi-location filtering)
   - Login credentials (admin username and password)
3. Log in with your admin account
4. Dashboard loads with empty state (no orders yet)

Initial Configuration:
1. Add Tailors:
   - Navigate to Tailors management
   - Click "Add Tailor"
   - Enter tailor name and create username
   - Save to create account
   - Provide username and temporary password to tailor

2. Add Cutting Masters (if applicable):
   - Navigate to Cutting Masters management
   - Click "Add Cutting Master"
   - Enter name and username
   - Save and share credentials

3. Set Up Inventory:
   - Navigate to Inventory
   - Add fabric types and materials your shop uses
   - Set initial stock quantities
   - Stock will show low stock alerts if quantities drop too low

4. Add Customers:
   - Navigate to Customers
   - Click "Add Customer"
   - Enter name and phone number
   - Save
   - Add measurements for regular customers (optional, can be done per order)

5. Create First Order:
   - Navigate to Orders
   - Click "Create Order"
   - Select customer
   - Choose garment type
   - Enter measurements (or use saved customer measurements)
   - Enter price and advance payment
   - Assign cutting master and/or tailor
   - Set due date
   - Save order

Server Connection:
- If running local server: No additional setup needed (uses default configured server)
- If using remote/custom server:
  - Contact your backend administrator
  - Obtain server URL
  - Rebuild app with: flutter build apk --dart-define=API_BASE_URL=http://your_server_ip:3000
  - Install new APK

For Tailors

Installation:
1. Request APK from shop owner
2. Install on Android device
3. Grant permissions

Login:
1. Open app and select "Tailor" role
2. Select your shop (or enter shop code)
3. Enter username provided by shop owner
4. Enter password (set during tailor account creation)
5. Dashboard loads with assigned orders

Daily Workflow:
1. Check dashboard for new assignments
2. Tap order to view measurements
3. Review measurement details and notes
4. Perform stitching work
5. Update order status when progressing to next phase
6. Repeat for all assigned orders

For Cutting Masters

Installation:
1. Request APK from shop owner
2. Install on Android device
3. Grant permissions

Login:
1. Open app and select "Cutting Master" role
2. Select your shop
3. Enter username provided by shop owner
4. Enter password
5. Dashboard loads with orders in Cutting phase

Daily Workflow:
1. Review orders awaiting cutting on dashboard
2. Tap order to view specifications
3. Review measurements and notes
4. Perform cutting work
5. Update order status to ready for stitching
6. Assign cut pieces to tailors (single or bulk)
7. Monitor workload on dashboard

For Customers

No Installation or Account Needed:
1. Visit shop or ask shop staff about order status
2. Open any web browser on phone or computer
3. Navigate to shop's Tailor Flow link (or use shop's setup)
4. Enter your 10-digit phone number
5. Optionally enter shop code if provided
6. Click Search Order
7. View all your orders and their current status

Backend Setup (for Technical Teams)

Prerequisites:
1. Node.js 14+ installed
2. MongoDB database set up and running
3. Cloudinary account (free tier works) for image storage
4. Git for cloning repositories

Setup Steps:
1. Clone backend repository
2. Navigate to project directory: cd ta/
3. Install dependencies: npm install
4. Create .env file in ta/ directory with:
   - DATABASE_URL=your_mongodb_connection_string
   - JWT_SECRET=your_random_secret_key
   - CLOUDINARY_NAME=your_cloudinary_name
   - CLOUDINARY_API_KEY=your_api_key
   - CLOUDINARY_API_SECRET=your_api_secret
   - PORT=3000
5. Start server: npm run dev (for development with auto-reload)
   Or: npm start (for production)
6. Server will listen on http://localhost:3000
7. Test with: curl http://localhost:3000/api/health

Flutter Development Setup (if building from source)

Requirements:
1. Flutter SDK 3.0+ installed and in PATH
2. Android Studio with Android SDK
3. Dart 3.0+

Setup:
1. Clone Flutter app repository
2. Run: flutter pub get (install dependencies)
3. Configure server URL in lib/core/constants/api_endpoints.dart
4. Connect Android device or start emulator
5. Run: flutter run
6. Or build APK: flutter build apk --dart-define=API_BASE_URL=http://your_server:3000

Environment Variables:
- API_BASE_URL: Backend server address (default: https://tailor-gj6o.onrender.com)
- Set during build with --dart-define flag


================================================================================
11. FUTURE ENHANCEMENTS
================================================================================

Planned Features & Improvements

Authentication & Security
- Two-factor authentication for admin accounts
- Role-based access control with granular permissions
- Activity logging and audit trails
- Session management improvements

Customer Communication
- SMS notifications for order status changes
- Email confirmations for orders
- Push notifications for app users
- Customer service chat integration

Advanced Reporting
- Revenue and financial reports
- Tailor productivity metrics
- Production cycle time analysis
- Customer satisfaction tracking
- Inventory forecasting

Multi-Shop Management
- Support for shop chains with multiple locations
- Centralized dashboard for multi-shop owners
- Inter-shop order transfer capabilities
- Consolidated reporting across locations

Enhanced Inventory
- Barcode scanning for inventory management
- Automatic reorder points and alerts
- Supplier integration and purchase tracking
- Material cost per garment calculations
- Inventory history and trends

Quality & Logistics
- Quality inspection checklist before delivery
- Delivery tracking and logistics integration
- Return and alteration management
- Damage reports and insurance tracking

Customization
- Custom garment type creation
- Custom measurement fields per shop
- Branded customer interface
- Shop-specific workflow customization

Analytics & Insights
- AI-powered demand forecasting
- Customer trend analysis
- Popular garment types by season
- Tailor specialization tracking
- Production bottleneck identification

Payment Integration
- Online payment gateway integration (Razorpay, Stripe, etc.)
- Automated payment reminders
- Digital receipts and invoices
- Installment tracking for large orders

Web Portal
- Admin dashboard web interface
- Customer web portal for desktop users
- Staff management through web
- Advanced reporting and analytics

Mobile Improvements
- Dark mode optimization improvements
- Offline mode with sync capability
- Voice-based measurement input
- AR measurement assistance
- Video tutorials and in-app help

Integration Capabilities
- Accounting software integration (Tally, QuickBooks)
- Supplier management system integration
- Customer CRM integration
- Calendar sync for due dates

Advanced Workflow
- Approval workflows at each stage
- Rework and alteration tracking
- Rush order handling
- Custom production timelines
- Seasonal workflow adjustments

Machine Learning
- Automated measurement predictions based on previous orders
- Fraud detection for payments
- Demand forecasting
- Defect prediction in production


================================================================================
APPENDIX: KEYBOARD SHORTCUTS & QUICK TIPS
================================================================================

Navigation Tips
- Use drawer menu for quick navigation between major sections
- Swipe left on orders list items for quick actions
- Pull-to-refresh on any list to update data
- Use search functionality to filter large lists

Mobile Best Practices
- Ensure stable internet connection before starting major operations
- Take clear photos when marking orders Ready for Pickup
- Back up phone regularly to prevent data loss if device fails
- Use a device holder for hands-free photo capture

Admin Best Practices
- Review pending approvals daily
- Set due dates realistically based on workload
- Monitor low stock alerts and reorder proactively
- Rotate tailor assignments to balance workload
- Keep customer notes updated for repeat customers

Tailor Best Practices
- Check dashboard each morning for new assignments
- Review all measurements before starting work
- Mark status immediately upon phase completion
- Take notes if customer has special requests
- Communicate with admin if running behind on due dates

Cutting Master Best Practices
- Organize cut pieces efficiently before assignment
- Bulk assign pieces at end of shift for efficiency
- Keep measurements clearly visible during cutting
- Document any cutting challenges in notes
- Prioritize by due date when possible

Customer Best Practices
- Provide accurate phone number for order lookup
- Ask for shop code if shop provides one
- Save search results or take screenshots of due dates
- Contact shop directly if urgent delivery needed
- Provide feedback on completed garments


================================================================================
GLOSSARY OF TERMS
================================================================================

Admin: Shop owner or manager with full system access and control
Advance Payment: Partial payment received from customer at order creation
Balance Due: Remaining payment owed by customer upon pickup
Bulk Assign: Process of assigning multiple orders to worker at once
Cutting Master: Staff member responsible for cutting fabric according to measurements
Crotch: Measurement from crotch seam point to bottom hemline (pants/salwar)
Dart: Tailoring technique for fabric shaping (mentioned in garment notes context)
Due Date: Target delivery date set for order completion
Garment Type: Category of clothing item (shirt, pant, kurta, etc.)
Measurements: Body dimension specifications needed for tailoring
Order Number: Unique identifier for each order in the system
Order Status: Current phase of order in production workflow
Pending Approval: Orders awaiting admin review and photo documentation
Ready for Pickup: Order completed and approved, awaiting customer collection
Shop Code: Optional unique identifier for multi-location shop filtering
Tailor: Staff member responsible for stitching work
Status Index: Numeric representation of order progress (0-4)


================================================================================
DOCUMENT INFORMATION
================================================================================

Version: 1.0
Last Updated: February 2025
Format: Markdown (compatible with Google Docs)
Target Audience: Shop Owners, Staff Members, Technical Teams
Total Sections: 11 main sections with appendix
License: Internal Use Only

How to Use This Document:
1. Copy all content
2. Open Google Docs
3. Create new document
4. Paste content into document
5. Google Docs will format markdown automatically
6. Adjust formatting as needed
7. Share with team members as needed

For Updates:
This document should be updated whenever:
- New features are added
- Workflow changes occur
- New garment types are supported
- Role permissions change
- Tech stack is updated

================================================================================
END OF DOCUMENTATION
================================================================================
