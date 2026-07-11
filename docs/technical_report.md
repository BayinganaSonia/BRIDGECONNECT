# BridgeConnect Technical Report

## 1. Introduction
BridgeConnect is a Flutter mobile application designed for ALU students and student-led startups. The platform helps students discover internships, volunteer roles, and early-stage startup opportunities while allowing founders to publish meaningful work opportunities inside the ALU ecosystem. The app was built with Firebase for authentication and real-time data storage, and Riverpod for state management.

## 2. Problem Addressed
Many ALU students struggle to secure internship experiences through conventional channels. At the same time, student founders and early-stage ventures need support across software development, design, business, and community work. BridgeConnect closes this gap by creating a direct, student-focused marketplace for opportunities.

## 3. System Architecture
The app follows a layered structure:
- Presentation layer: Flutter screens for authentication, onboarding, student discovery, startup management, and profile flows.
- State layer: Riverpod providers manage authentication state, profile data, opportunities, and applications.
- Service layer: Firestore service methods handle CRUD and querying operations.
- Backend layer: Firebase Authentication and Cloud Firestore provide secure user accounts and real-time data storage.

### Architecture Overview
The app uses a unidirectional flow in which screens consume Riverpod providers, while the providers call the Firestore service. This keeps the UI simple and ensures that state updates propagate to all relevant screens automatically.

## 4. Firebase Backend Structure
The backend uses the following collections:
- users: stores user role, profile details, skills, and onboarding status.
- opportunities: stores internship and startup opportunities posted by founders.
- applications: stores student applications and their status.

This structure supports real-time updates because Firestore streams are used for opportunities and applications, which means the UI updates automatically when records change.

## 5. State Management Approach
Riverpod is used for state management because it is lightweight, expressive, and well-suited to Flutter applications that need real-time synchronization with Firebase. The app uses providers for:
- authentication state
- the current user profile
- the list of opportunities
- the list of student applications

This keeps the state modular and prevents UI screens from directly managing backend concerns.

## 6. Key Application Workflows
### Authentication and onboarding
Users register as either students or startups. After account creation, they complete an onboarding flow that captures their profile information and skills.

### Student discovery flow
Students can browse opportunities, search by keyword, and apply with one tap. Applications are stored in Firestore and reflected in the student’s dashboard.

### Startup posting flow
Startups can create opportunity posts with titles, descriptions, skills, location, duration, and compensation details. These posts appear to students in the discovery feed.

## 7. UI / UX Decisions
The UI was designed to be simple, visually clear, and practical for students and founders. The app uses a bottom navigation system for students and a concise management dashboard for startups. The onboarding process is intentionally short so that users can get into the main workflow quickly.

## 8. Scalability and Maintainability
The project is structured to support future growth:
- business logic is centralized in the Firestore service layer
- data models are strongly typed
- providers decouple state from UI logic
- new screens can reuse the same backend and state patterns

Future scaling can include verification workflows, chat, notifications, recommendation systems, and analytics dashboards.

## 9. Testing Strategy
The app was verified using Flutter’s analyzer:
- flutter analyze

This verified that the project is free of analyzer issues and consistent with the current codebase.

## 10. Challenges and Lessons Learned
One of the main challenges was connecting real-time Firestore state with the UI without making the screens overly complex. This was addressed by using Riverpod providers and small, focused service methods. Another lesson was the importance of careful Firebase data modeling, especially for student applications and user profiles.

## 11. Limitations and Future Work
Current limitations include:
- no startup verification workflow yet
- no messaging or chat
- no notifications system
- no advanced recommendation engine

Future improvements can include admin verification, application tracking with statuses, bookmarks, chat, and startup analytics.

## 12. Conclusion
BridgeConnect demonstrates a practical and scalable Flutter + Firebase solution for connecting ALU students with student-led startup opportunities. The project combines a polished user experience, modular architecture, Firebase integration, and real-time state management to deliver a meaningful platform for the ALU ecosystem.
