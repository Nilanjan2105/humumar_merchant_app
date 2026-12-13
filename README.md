# Humumar Merchant App

Flutter companion app for Humumar store partners, built with the **Hyperlocal Pulse** design system to match the Humumar Customer App.

## Implemented Screens
1. **Create Merchant Account** (`/register`) — 3-step onboarding (`Personal Details`, `Shop Details`, `Address Details`) mapped to `merchant_user`, `shop`, and `address`.
2. **Merchant Login** (`/login`) — Email/mobile & password login, visibility toggle, Remember me, Forgot password modal, OTP login modal, and link to Create Account.
3. **Merchant Profile** (`/profile`) — Merchant profile header (`Rahul Sharma`), `Edit Profile`, `Store Information` card (`Fresh Mart`), interactive `Store Status` (`Open` / `Closed`), `Personal Details`, `Shop Details`, `Manage Address`, `Verification Status` (`Pending`), `Account Settings`, `Help & Support`, and `Logout`.

## Running in VS Code
1. Open the `humumar_merchant_app` folder in VS Code (**File -> Open Folder...**).
2. Ensure the **Flutter** and **Dart** VS Code extensions are installed.
3. Run `flutter pub get` in the VS Code terminal (if not already fetched).
4. Select a target device (Android Emulator, Chrome, etc.) in the bottom-right status bar and press **F5** (uses `.vscode/launch.json`), or run:
   ```bash
   flutter run
   ```
   > **Note (Windows Desktop target):** If targeting Windows desktop directly, enable Windows Developer Mode (`start ms-settings:developers`) for Flutter symlink plugin support. Chrome (`flutter run -d chrome`) and Android devices work without it.

## Database Mapping (`Hamumar.pdf`)
| App Flow | Database Table |
|---|---|
| Create Account (Step 1) / Login | `merchant_user` |
| Shop Details (Step 2) | `shop` (`SHOP_CATEGORY`: `GROCERRY`, `CLOTHING`) |
| Address Details (Step 3) | `address` (`point_geom`, `zone_id`, `digipin`) |
| Login Session | `user_login_session` |
