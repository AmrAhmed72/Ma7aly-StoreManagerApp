# Ma7aly-محلي   Store Manager

A complete Flutter application for managing a hardware and paint store with bilingual support (Arabic/English).

## Features

### 🏠 Dashboard
- Display total products, total sales, and low-stock alerts
- Quick access buttons for adding products and creating sales
- Recent sales overview

### 📦 Products Management
- Add, edit, and delete products
- Product fields: name, category, buy/sell price, quantity, unit, description, image
- Low stock warnings
- Search and filter by category
- Multi-language product display

### 💰 Sales & Invoicing
- Create sales with multiple products
- Automatic stock reduction
- Generate invoices with unique IDs
- Customer information (optional)
- Tax calculation
- Print and share invoices as PDF

### 🧾 Invoices History
- View all saved invoices
- Search by invoice number or customer name
- View detailed invoice information
- Reprint or reshare invoices

### 📊 Reports
- Daily, weekly, and monthly sales reports
- Total revenue and sales count
- Top-selling products
- Stock summary and value

### ⚙️ Settings
- Store information (name, address, phone, logo)
- Currency selection (EGP, USD, EUR, SAR, AED)
- Language toggle (Arabic/English)
- Tax percentage configuration
- Low stock threshold setting
- Data export/import

## Technical Stack

- **Flutter 3+**
- **State Management**: Riverpod
- **Local Database**: Hive
- **PDF Generation**: pdf package
- **Printing & Sharing**: printing package
- **Image Picker**: image_picker
- **Localization**: Custom implementation with Arabic and English support

## Architecture

The app follows Clean Architecture principles:
- **Data Layer**: Hive database, models, repositories
- **Domain Layer**: Business logic, use cases
- **Presentation Layer**: UI screens, widgets, state management


## Usage

1. **First Launch**: The app will initialize the database and create dummy data
2. **Dashboard**: View overview of your store's performance
3. **Add Products**: Navigate to Products tab and tap the + button
4. **Create Sale**: Tap the "New Sale" floating button from the dashboard
5. **View Invoices**: Check all invoices in the Invoices tab
6. **Generate Reports**: View sales analytics in the Reports tab
7. **Configure Settings**: Customize store info and app settings




