# CaféConnect Development Log

A Flutter café ordering app with local customer and administrator accounts.

**Course:** Mobile App Development  
**Instructor:** Hassan Sardar  
**Class:** 5C

---

## 10 December 2026: Project Setup
- Uploaded the initial Flutter project structure, folders and configuration files.
- Completed the initial GitHub repository setup.

**Status:** Base project available on GitHub.  
**Next:** Audit the project structure, dependencies and code analysis.

## 11 December 2026: Project Audit
- Reviewed the Flutter project structure.
- Verified the GitHub connection, main branch and remote URL.
- Verified Flutter dependencies.
- Ran Flutter static analysis: no issues found.

**Status:** Application runs on Android and analysis passes.  
**Next:** Review the data models, menu data, AppState and local storage.

## 13 December 2026: Splash Screen (Bahawal)
- Added the splash screen with the CaféConnect logo animation and loading indicator.
- After 3 seconds it opens the login or main screen, based on login status.

**Status:** Does not build on its own yet, as the login and main screens are not uploaded.  
**Next:** Add the login screen and main navigation.

## 14 December 2026: Product Widgets (Umer)
- Added reusable widgets: product image, rating row, product card and product grid card.
- Added helper functions for quick add and opening a product.

**Status:** Does not build yet; related screens are still pending.  
**Next:** Add the product detail screen.

## 14 December 2026: Product Detail Screen (Abdul Maab)
- Shows the item image, name, price, rating and description, with an add to cart option.

**Status:** Cart flow still pending.  
**Next:** Add the cart screen.

## 15 December 2026: Cart Screen (Abdul Maab)
- Lists selected items with quantity controls, item removal and the order total.

**Status:** Checkout still pending.  
**Next:** Add the shared common widgets.

## 15 December 2026: Common Widgets (Bahawal)
- Added shared UI elements such as buttons and input fields for a consistent design.

**Status:** Ready for use in other screens.  
**Next:** Add the home screen.

## 15 December 2026: Home Screen (Umer)
- Added a welcome section, categories and featured products for quick browsing.

**Status:** Several connected screens still pending.  
**Next:** Add the login screen.

## 16 December 2026: Login Screen (Bahawal)
- Added input fields, basic validation and navigation into the app after sign-in.

**Status:** Main navigation still pending.  
**Next:** Add the customize screen.

## 16 December 2026: Customize Screen (Abdul Maab)
- Lets users adjust drink options, such as size and extras, before adding to the cart.

**Status:** Order flow still incomplete.  
**Next:** Add the order success screen.

## 16 December 2026: Order Success Screen (Fakhar)
- Shows a confirmation after an order is placed, with a way to continue in the app.

**Status:** Checkout still pending.  
**Next:** Add the menu screen.

## 16 December 2026: Menu Screen (Umer)
- Displays café items by category so users can browse and open any product.

**Status:** Menu screen added.  
**Next:** Add the checkout screen.

## 17 December 2026: Checkout Screen (Abdul Maab)
- Lets users review items, check the total and place the order.

**Status:** Main order flow screens are in place.  
**Next:** Add the favorites screen.

## 17 December 2026: Favorites Screen (Umer)
- Shows saved products for quick access.

**Status:** Favorites screen added.  
**Next:** Add the orders screen.

## 17 December 2026: Orders Screen (Fakhar)
- Lists the user's orders with their main details.

**Status:** Main navigation still pending.  
**Next:** Add the main navigation.

## 17 December 2026: Main Navigation (Bahawal)
- Added a bottom navigation bar connecting Home, Menu, Favorites and Orders.
- The code file reached GitHub on 24 December.

**Status:** Main screens are connected in the app.  
**Next:** Add the profile screen.

## 18 December 2026: Profile Screen (Fakhar)
- Shows the user's name, email and role, with options to edit the name, view orders and log out.
- Gives customers access to favorites and rewards, and the administrator access to menu management.

**Status:** Profile screen added.  
**Next:** Add the admin menu screen.

## 19 December 2026: Admin Menu Screen (Bahawal)
- Lets the administrator add, edit and delete menu items, with changes saved on the device.
- The code file reached GitHub on 24 December.

**Status:** Admin menu screen added.  
**Next:** Run analysis, test the ordering flow on Android and fix bugs.

## 24 December 2026: Main Navigation, Admin Menu and Rewards Screens (Bahawal)
- Found that three screen files were missing from GitHub and uploaded them:
  - **Main Navigation Screen** : bottom navigation for Home, Menu, Favorites, Orders and Profile.
  - **Admin Menu Screen** : add, edit and delete menu items.
  - **Rewards Screen** : points, reward tiers, coffee stamp card, offers and coupon codes.

**Status:** All locally imported screen files are now on GitHub.  
**Next:** Test a fresh clone with `flutter analyze` and `flutter run`.
