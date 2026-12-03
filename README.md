#### **# Expo Admin – Smart Exhibition Management**



Expo Admin is a Flutter-based Android application developed for managing exhibition booths, BLE beacon configurations, proximity settings and visitor registrations.



The application serves as the administration module of the Expo indoor navigation system and integrates with Expo Visitor through Cloud Firestore. Changes made in the admin application are synchronized with the visitor application in real time.



**## Features**



\- Firebase email and password authentication

\- Persistent login sessions

\- Real-time booth management

\- Add, edit and delete exhibition booths

\- QR code-based BLE beacon registration

\- MAC address validation and normalization

\- Search by company name, booth number or beacon ID

\- Configurable RSSI proximity thresholds

\- Custom booth colours and icons

\- Registered visitor management

\- Real-time synchronization with Expo Visitor

\- Form validation and error handling



**## Application Modules**



**### Admin Authentication**



Handles administrator login and session management using Firebase Authentication.



Administrator accounts are created through the Firebase Console. Public account registration is not available within the application.



**### Booth Management**



Provides CRUD operations for managing exhibition booths stored in Cloud Firestore.



Each booth contains the following information:



\- Company name and description

\- Booth number and hall

\- BLE beacon MAC address

\- Exhibition wing

\- Booth colour and icon

\- Products and services

\- Website, email and phone number



Booths are displayed in ascending order of booth number and support real-time search and updates.



**### QR Code Scanner**



Integrates QR code scanning for registering BLE beacon MAC addresses directly from device labels.



The application validates and normalizes different MAC address formats before storing them in Firestore.



| Input Format | Normalized Format |

|---|---|

| E6CA3781DDC1 | E6:CA:37:81:DD:C1 |

| e6:ca:37:81:dd:c1 | E6:CA:37:81:DD:C1 |

| MAC:E6CA3781DDC1 | E6:CA:37:81:DD:C1 |



The normalized MAC address is used as the unique document ID for each booth.



**### Proximity Configuration**



Allows administrators to configure RSSI thresholds used by Expo Visitor for BLE-based booth detection.



| Parameter | Configuration |

|---|---|

| Enter RSSI | -68 dBm (Default) |

| Exit RSSI | -76 dBm (Default) |

| Configurable Range | -100 to -30 dBm |



The exit threshold must be lower than the entry threshold to maintain hysteresis and reduce frequent booth detection changes.



Updated proximity settings are synchronized with Expo Visitor through Cloud Firestore.



**### Booth Customization**



Supports visual configuration of exhibition booths displayed on the visitor application's floor map.



\- Left Wing and Right Wing placement

\- 10 predefined booth colours

\- 16 selectable industry icons

\- Company-specific product and service information



**### Visitor Management**



Displays a real-time list of visitors registered through Expo Visitor.



The registered visitor information includes:



\- Visitor name

\- Contact number



Visitor registration data is retrieved directly from the shared Firestore database.



**## System Architecture**



&#x20;   Expo Admin

&#x20;        |

&#x20;        ├── Firebase Authentication

&#x20;        |

&#x20;        ├── Booth Management

&#x20;        ├── QR Beacon Registration

&#x20;        ├── Proximity Configuration

&#x20;        └── Visitor Management

&#x20;                   |

&#x20;                   v

&#x20;            Cloud Firestore

&#x20;                   |

&#x20;                   v

&#x20;              Expo Visitor

&#x20;                   |

&#x20;        ├── BLE Beacon Tracking

&#x20;        ├── Booth Detection

&#x20;        ├── Indoor Navigation

&#x20;        └── Visitor Registration



**## Database Structure**



Both applications use a shared Cloud Firestore database.



&#x20;   Firestore/

&#x20;   ├── booths/

&#x20;   │   └── {beaconMAC}/

&#x20;   │       ├── Company name

&#x20;   │       ├── Booth number

&#x20;   │       ├── Hall

&#x20;   │       ├── Wing

&#x20;   │       ├── Description

&#x20;   │       ├── Colour

&#x20;   │       ├── Icon

&#x20;   │       ├── Website

&#x20;   │       ├── Email

&#x20;   │       ├── Phone

&#x20;   │       └── Products

&#x20;   │

&#x20;   ├── settings/

&#x20;   │   └── proximity/

&#x20;   │       ├── enterRssi

&#x20;   │       └── exitRssi

&#x20;   │

&#x20;   └── visitors/

&#x20;       └── Visitor document

&#x20;           ├── Name

&#x20;           ├── Phone number

&#x20;           └── Registration time



**## Real-Time Synchronization**



Expo Admin and Expo Visitor communicate through Cloud Firestore.



| Admin Operation | Visitor Application |

|---|---|

| Add booth | New booth appears on the floor map |

| Edit booth | Exhibitor information is updated |

| Delete booth | Booth is removed from the map |

| Update RSSI settings | Proximity detection thresholds are updated |

| View visitors | Displays registrations from Expo Visitor |



Firestore listeners allow both applications to receive database updates without requiring an application restart.



**## Tech Stack**



| Technology | Purpose |

|---|---|

| Flutter | Mobile application development |

| Dart | Programming language |

| Material 3 | User interface |

| Firebase Authentication | Administrator authentication |

| Cloud Firestore | Real-time database |

| mobile\_scanner | QR code scanning |

| Android | Target platform |



**## Project Structure**



&#x20;   lib/

&#x20;   ├── main.dart

&#x20;   ├── login\_screen.dart

&#x20;   ├── booth\_screens.dart

&#x20;   ├── booth\_model.dart

&#x20;   ├── theme.dart

&#x20;   └── firebase\_options.dart



&#x20;   android/

&#x20;   pubspec.yaml

&#x20;   README.md



**### Core Implementation**



| File | Description |

|---|---|

| main.dart | Firebase initialization and authentication state management |

| login\_screen.dart | Administrator login and authentication error handling |

| booth\_screens.dart | Booth CRUD operations, QR scanner, proximity settings and visitor management |

| booth\_model.dart | Booth data model, MAC address normalization, colours and icons |

| theme.dart | Application theme and UI styling |

| firebase\_options.dart | Firebase configuration |



**## Getting Started**



**### Prerequisites**



\- Flutter SDK

\- Android SDK

\- Firebase project

\- FlutterFire CLI

\- Android device

\- BLE beacons with MAC address labels



**### Firebase Configuration**



1\. Create a Firebase project or use the existing project configured for Expo Visitor.

2\. Enable Email/Password authentication.

3\. Create administrator accounts through Firebase Authentication.

4\. Create a Cloud Firestore database.

5\. Configure appropriate Firestore security rules.



Connect the application to Firebase:



&#x20;   flutterfire configure



**### Installation**



Install the required dependencies:



&#x20;   flutter pub get



Connect an Android device and run:



&#x20;   flutter run



Grant camera permission when using the QR scanner.



**### Build**



Generate a release APK:



&#x20;   flutter build apk --release



**## Related Repository**



**\*\*Expo Visitor\*\***



Companion application for BLE-based booth detection, interactive 2D and 3D floor maps, indoor navigation and visitor registration.



https://github.com/tanishkaa001/expo-visitor



**## Applications**



\- Smart exhibition management

\- Trade shows and expos

\- Conference management

\- BLE beacon deployment

\- Indoor navigation management

\- Visitor registration systems

\- IoT-based event management

