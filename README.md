# CaféConnect — Local Role-Based Café Ordering App

A Flutter café ordering app with local customer accounts, a built-in administrator, menu management, product photography, cart, favorites, checkout, rewards and order tracking. It uses SharedPreferences on the device; there is no Firebase, server, cloud database or real payment processing.

## Run the app

1. Extract this project ZIP.
2. Open the `cafeconnect` folder in VS Code.
3. Open Terminal → New Terminal. This source archive does not include generated Android platform folders, so create them once with `flutter create .` (run this inside the `cafeconnect` folder).
4. Then run:

   ```powershell
   flutter doctor
   flutter pub get
   flutter run
   ```

5. Select your connected Android phone/emulator or Chrome when Flutter asks.

If `flutter` is not recognized, add your Flutter SDK `bin` folder to Windows PATH and reopen VS Code. If Android builds report that Java or `JAVA_HOME` is missing, install Android Studio (which includes a compatible JDK), then configure `JAVA_HOME` to that JDK and restart the terminal. You can use Android Studio's bundled JDK path shown under **Settings → Build, Execution, Deployment → Build Tools → Gradle → Gradle JDK**.

## Administrator login

- Email: `admin@cafe.com`
- Password: `admin123`

This built-in account is reserved. New sign-ups create customer accounts only; customers cannot register themselves as administrators.

## Customer workflow

1. On the login screen choose **Sign up**.
2. Enter a name, email and password (at least 6 characters).
3. Browse Home or Menu, open a product, customize it if needed, and add it to the cart.
4. Complete checkout and select pickup or delivery and a demo payment method.
5. Track the order from **Orders**. Customers can view their own orders but cannot change order status.

## Administrator workflow

1. Log out of any customer account.
2. Log in with the administrator credentials above.
3. Open **Menu** and tap the shield/admin button, or open **Profile → Manage menu**.
4. Tap **Add item** to add a product. Enter its name, description, price, category and ingredients, then select one of the included café product photos.
5. Use the pencil button to edit an item or the trash button to delete it.
6. Open **Orders** to view all local orders and move each order through Confirmed → Preparing → Ready → Completed.

Menu edits, accounts, cart, favorites and orders are saved locally on the device and remain after app restart. The included image assets are in `assets/images/`.

## Important local-demo security note

This is a semester-project/demo authentication system. The administrator credentials are intentionally fixed in the app, and locally stored accounts/passwords are not suitable for production. Anyone with access to the app installation or device storage may inspect or alter local data. A real deployed café system needs a secure backend, hashed passwords, server-side role checks and proper user isolation.
