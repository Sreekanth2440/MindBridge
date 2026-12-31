# Software Requirements Specification (SRS)
## MindBridge: Student Mental Health & Emotional Wellness Companion

**Version:** 1.0  
**Date:** December 14, 2026  
**Project Type:** Final Year Project — Cross-Platform Mobile & Web Application (`mindbridge` v1.0.0+1)  

---

## Table of Contents
1. [Introduction](#1-introduction)
2. [System Study](#2-system-study)
   - [2.1 Study of the Existing System](#21-study-of-the-existing-system)
   - [2.2 Drawbacks of the Existing System](#22-drawbacks-of-the-existing-system)
   - [2.3 Proposed System (MindBridge)](#23-proposed-system-mindbridge)
   - [2.4 Advantages of the Proposed System](#24-advantages-of-the-proposed-system)
3. [Requirement Analysis](#3-requirement-analysis)
   - [3.1 Functional Requirements](#31-functional-requirements)
   - [3.2 Non-Functional Requirements](#32-non-functional-requirements)
   - [3.3 Feasibility Study](#33-feasibility-study)
4. [System Specification](#4-system-specification)
   - [4.1 Hardware Requirements](#41-hardware-requirements)
   - [4.2 Software Requirements](#42-software-requirements)
   - [4.3 Users and User Roles](#43-users-and-user-roles)
   - [4.4 System Modules](#44-system-modules)
   - [4.5 Major System Functions](#45-major-system-functions)
5. [System Architecture & Data Interface Overview](#5-system-architecture--data-interface-overview)
6. [Constraints, Assumptions, and Ethical Disclaimers](#6-constraints-assumptions-and-ethical-disclaimers)

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification (SRS) defines the system study, functional and non-functional requirements, feasibility analysis, hardware/software specifications, user roles, modules, and major system functions for **MindBridge** — a cross-platform emotional wellness and mental health support application tailored for students and young adults.

### 1.2 Scope
MindBridge provides a private, judgment-free digital space combining daily mood check-ins, reflective journaling, an empathetic AI emotional support companion, guided breathing exercises, weekly/monthly mood analytics, structured stress self-assessments, a region-specific mental health consultant directory (covering all 14 districts of Kerala), and instant 24/7 crisis helpline access.

The current prototype is implemented in **Flutter (Dart)** with modular feature packages and an in-memory mock service layer (`MockAuthService`, `MockProfileService`, `MockMoodService`, `MockCompanionService`, `MockAnalyticsService`, `MockAssessmentService`, and `MockConsultantService`), structured to integrate cleanly with a **Django REST Framework** backend, Python NLP services, and a relational database (PostgreSQL/MySQL).

---

## 2. System Study

### 2.1 Study of the Existing System
Currently, students and young adults manage academic stress, exam anxiety, sleep disruption, and emotional distress through one or more of the following existing mechanisms:

1. **Manual / Institutional Counseling Workflows:**
   - Campus counseling cells rely on physical appointment registers, fixed office hours, paper-based intake questionnaires, and in-person visits.
   - Students seeking external clinical care must manually search generic clinic listings, ask peers, or call unverified directories without filtering by specialization, language (e.g., Malayalam, English, Hindi, Tamil, Kannada), or district.
2. **Unstructured Personal Coping Methods:**
   - Maintaining physical diaries or generic note-taking apps for emotional reflection without sentiment insight, mood intensity tracking, or longitudinal trend visualization.
3. **Disconnected Generic Wellness & Chat Applications:**
   - Separate standalone apps for meditation timers, habit trackers, mood logs, and unspecialized AI chatbots that lack student context (such as exam deadlines or thesis pressure), crisis keyword screening, and local helpline/professional escalation paths.

### 2.2 Drawbacks of the Existing System
| Category | Identified Drawbacks |
| :--- | :--- |
| **Accessibility & Availability** | Campus counselors are only available during working hours; emotional distress and exam anxiety frequently peak late at night or during weekends. |
| **Stigma & Hesitation** | Face-to-face sign-up sheets and public waiting rooms deter students from seeking early support due to fear of peer judgment or lack of privacy. |
| **Fragmented Tooling** | Users must juggle multiple disconnected apps (a notes app for journaling, a timer for breathing, a browser for finding doctors), reducing daily adherence. |
| **No Longitudinal Insight** | Paper journals and generic notes do not quantify mood intensity (1–10), contextual triggers (sleep, deep work, walks), or weekly/monthly emotional trends. |
| **Lack of Localized Care Discovery** | Existing wellness apps rarely offer localized directories (such as Kerala district-level filtering across all 14 districts and regional languages) with clear credential verification status. |
| **Delayed Crisis Escalation** | Static journals or unscreened chat tools cannot detect high-risk phrases (e.g., self-harm or hopelessness) or immediately surface verified national/emergency helplines (Tele-MANAS `14416`, Kiran `1800-599-0019`, Emergency `112`). |
| **Absence of Personalization** | One-size-fits-all guidance ignores whether a user prefers *Gentle & Encouraging*, *Practical Tips*, or *Reflective Questions*, or their current academic stage. |

### 2.3 Proposed System (MindBridge)
**MindBridge** is a unified, mobile-first cross-platform emotional wellness ecosystem built with **Flutter** and designed for integration with a **Django REST Framework + Python NLP** backend. It consolidates self-reflection, personalized AI support, relaxation tools, self-assessment, and verified local care discovery into a single calming interface:

- **Guided Onboarding & Personalization:** Captures the user's age group, current academic/work focus, wellness goals, preferred check-in time, and preferred AI support tone.
- **Integrated Mood & Journal Studio:** Pairs expressive 5-state mood selection (*Serene*, *Hopeful*, *Reflective*, *Heavy*, *Restless*), a 1–10 intensity slider, context tags, and distraction-free journaling with automated sentiment tagging and risk screening.
- **Style-Adaptive AI Companion:** Delivers tailored, non-clinical emotional support aligned with the user's chosen support style and recent mood, with automated crisis keyword detection that surfaces immediate helpline cards.
- **Guided Breathing & Grounding:** Provides visual animated breathing cadences (*Box Calm* 4-4-4-4, *4-7-8 Relax*, *Gentle Balance* 4-6) with configurable 1, 3, or 5-minute countdowns.
- **Emotional Insights & Calendar Analytics:** Converts logged entries into weekly/monthly trend charts, mood distribution metrics, streak counters, and an interactive monthly mood calendar.
- **Structured Stress Check-In:** Offers a 6-question wellness assessment scored across 4 severity tiers with deep-linked action recommendations.
- **Kerala Consultant Directory & Crisis Support:** Enables search, filtering (by category, all 14 Kerala districts, and 5 languages), bookmarking of professionals, and one-tap clipboard copying of 24/7 helpline numbers.

### 2.4 Advantages of the Proposed System
1. **24/7 Confidential Access:** Always-on emotional check-in, breathing tools, and AI companion support directly on the student's personal device, reducing stigma.
2. **All-in-One Wellness Workflow:** Eliminates app fragmentation by connecting Home Dashboard, Mood Logging, Journaling, AI Chat, Breathing, Assessments, Analytics, Consultant Discovery, and Helplines in one cohesive 5-tab navigation shell.
3. **Personalized & Context-Aware Support:** Adapts greetings, daily activity schedules, featured insights, and AI conversational tone to each user's profile and current focus (e.g., *Final-Year Project / Thesis*, *Preparing for Exams*).
4. **Proactive Safety Net:** Automated crisis keyword detection in both journal entries and AI Companion chats immediately highlights verified 24/7 helplines (`14416`, `1800-599-0019`, `112`, `988`) and grounding exercises.
5. **Data-Driven Self-Awareness:** Visualizes emotional patterns over time (weekly/monthly charts and calendar grids) so students recognize early burnout triggers before exams or deadlines escalate.
6. **Localized Professional Bridge:** Connects users to categorized mental health professionals across Kerala with explicit verification badges managed via Django Admin (`Verified Professional`, `Verification Pending`, `Demo Sample`).
7. **Clean Backend Migration Path:** Repository and service abstractions (`ConsultantRepository`, REST-aligned models) allow seamless transition from local prototype services to production Django REST + PostgreSQL/MySQL APIs without rewriting the UI.

---

## 3. Requirement Analysis

### 3.1 Functional Requirements

#### FR-1: User Registration, Authentication & Session Management
- **FR-1.1:** The system shall display a Welcome screen introducing MindBridge, providing *Get Started* (Registration) and *Log In* navigation, and presenting a clear non-clinical wellness disclaimer.
- **FR-1.2:** Users shall be able to register using Full Name (minimum 2 characters), valid Email address, Password (minimum 8 characters), Password confirmation, and explicit acceptance of the wellness notice checkbox.
- **FR-1.3:** Registered users shall authenticate using Email and Password (minimum 6 characters validated client-side) and log out securely from the Profile screen.
- **FR-1.4:** In prototype/evaluation mode, the system shall provide a pre-seeded demo account (`demo@mindbridge.app`) for immediate walkthrough of all features.

#### FR-2: Guided Onboarding & Profile Management
- **FR-2.1:** Newly registered users (with `onboardingCompleted == false`) shall complete a 3-step onboarding flow capturing:
  - Age Group (*16–18*, *18–22*, *23–26*, *27+*)
  - Current Focus (*University / College*, *Final-Year Project / Thesis*, *Preparing for Exams*, *Working Professional*)
  - Wellness Goals (multi-select: *Manage Stress*, *Track Daily Moods*, *Reduce Anxiety*, *Improve Sleep*, *Build Mindfulness*, *Journal Consistently*)
  - Preferred Check-in Time (*Morning*, *Afternoon*, *Evening*, *Night*)
  - Preferred Support Style (*Gentle & Encouraging*, *Practical Tips*, *Reflective Questions*)
- **FR-2.2:** Users shall be able to view and update their profile details, wellness focus, preferences, and daily reminder toggle, and revisit onboarding from the Profile screen.

#### FR-3: Home Dashboard & Navigation Shell
- **FR-3.1:** Authenticated users shall access a persistent 5-tab navigation shell (*Home*, *Mood*, *AI Companion*, *Insights*, *Profile*) that preserves tab state via `IndexedStack`.
- **FR-3.2:** The Home Dashboard shall display a time-aware greeting (*Good Morning / Afternoon / Evening*), user initials avatar, quick daily mood pulse selector synced with the Mood tab, a featured wellness insight banner, a 2×2 Quick Access grid (*Log Mood*, *AI Support*, *Breathe*, *Insights*), an interactive Daily Wellness Activity (*3-Minute Grounding Pause*), and entry points to the Stress Check-in, Consultant Directory, and Support & Helplines.

#### FR-4: Mood Tracking & Daily Journaling
- **FR-4.1:** Users shall log mood check-ins by selecting one of five expressive presets (*Serene*, *Hopeful*, *Reflective*, *Heavy*, *Restless*), adjusting intensity on a 1–10 scale, and toggling contextual factor tags (*Morning walk*, *Good sleep*, *Deep work*, *Quiet tea*).
- **FR-4.2:** Users shall write optional reflections either inline or via a dedicated distraction-free Mood Journal screen featuring cycling reflection prompts and a live word counter.
- **FR-4.3:** Upon submission, the system shall store the entry (ordered newest first), classify sentiment (*Positive Tone*, *Elevated Stress*, *Reflective*, or *High Support Needed*), and display support guidance links if high-risk keywords are detected.

#### FR-5: AI Emotional Support Companion
- **FR-5.1:** The AI Companion shall greet the user by first name and reference their latest checked-in mood when available.
- **FR-5.2:** Users shall send free-text messages or select curated starter prompts (e.g., *"I’m feeling overwhelmed with exams & deadlines"*), observing a typing indicator while the response is generated.
- **FR-5.3:** Generated responses shall adapt to the user's configured `supportStyle` (*Gentle & Encouraging*, *Practical Tips*, *Reflective Questions*).
- **FR-5.4:** If a user message contains crisis or self-harm indicators, the AI Companion shall immediately provide an empathetic safety response with direct access to crisis support resources.

#### FR-6: Guided Breathing & Grounding
- **FR-6.1:** Users shall select from three breathing cadences (*Box Calm* 4-4-4-4, *4-7-8 Relax*, *Gentle Balance* 4-6) and three durations (1, 3, or 5 minutes).
- **FR-6.2:** The session screen shall animate a breathing circle synchronized with real-time phase labels (*Ready*, *Inhale*, *Hold*, *Exhale*, *Rest*) and a countdown timer, supporting play, pause, reset, and completion actions that mark the daily Home activity complete.

#### FR-7: Emotional Insights & Analytics
- **FR-7.1:** The Insights module shall compute and display the user's check-in streak, average mood score (1.0–5.0), top mood, mood distribution breakdown, and behavioral pattern summary.
- **FR-7.2:** Users shall toggle between *Weekly* (Mon–Sun) and *Monthly* (Wk 1–Wk 4) trend charts and inspect individual days in an interactive monthly Mood Calendar grid.

#### FR-8: Stress & Wellness Self-Assessment
- **FR-8.1:** Users shall complete a 6-question check-in covering *Academic Load*, *Mental Rest*, *Sleep Quality*, *Daily Energy*, *Tension*, and *Connection* on a 4-point frequency scale (0–3; maximum score 18).
- **FR-8.2:** The system shall classify the total score into four wellness tiers (*Steady & Balanced* 0–4, *Mild Everyday Stress* 5–9, *Elevated Stress Load* 10–13, *High Distress — Extra Care Recommended* 14–18) and generate deep-linked action recommendations (Breathing, AI Companion, Mood Journal, Helplines, Consultant Directory).

#### FR-9: Mental Health Consultant Directory
- **FR-9.1:** Users shall browse and search mental health professionals by name, specialization, or institution.
- **FR-9.2:** Users shall filter professionals by category (*Clinical Psychologists*, *Psychiatrists*, *Psychiatric Social Workers*, *Mental Health Nurses*, *Qualified Counsellors*), Kerala district (all 14 districts), language (*Malayalam*, *English*, *Hindi*, *Tamil*, *Kannada*), and saved bookmarks.
- **FR-9.3:** Users shall view full consultant profiles (qualifications, experience, bio, focus areas, verification badge) and bookmark/unbookmark consultants, accessible later from the Profile screen's *Saved Consultants* shortcut.

#### FR-10: Crisis Helplines & Emergency Support
- **FR-10.1:** Users shall access the Support & Helplines screen from the Home Dashboard, Profile screen, Assessment results, or safety banners in Mood/AI Companion modules.
- **FR-10.2:** The screen shall display 24/7 helpline details (*Tele-MANAS* `14416`, *Kiran* `1800-599-0019`, *Emergency Services* `112`, *988 Lifeline* `988`) with one-tap clipboard copy and a *Quick 5-4-3-2-1 Grounding* guide with direct launch to Guided Breathing.

---

### 3.2 Non-Functional Requirements

| Category | Requirement Specification |
| :--- | :--- |
| **Usability & Accessibility** | Clean, low-cognitive-load UI using a calming Warm Cream, Soft Lavender, Teal Mist, and Deep Navy palette; responsive layout constrained cleanly (`maxWidth: 480`) for phones, tablets, and desktop/web viewports; accessible tooltips and clear readable typography. |
| **Performance** | Screen transitions, tab switching (`IndexedStack`), breathing animations, and local filtering shall render smoothly at 60 fps. API response targets for production backend calls: `< 500 ms` for CRUD/analytics endpoints and `< 2.0 s` for AI companion replies. |
| **Security & Privacy** | Passwords must be at least 8 characters on registration; production deployment requires HTTPS/TLS encryption in transit, token-based authentication (e.g., JWT/DRF Token Auth), hashed password storage, and strict per-user data isolation for mood journals and chats. |
| **Safety & Ethics** | Prominent non-clinical disclaimers across Welcome, Home, and Support screens; deterministic crisis-keyword screening layer independent of generative AI variability to guarantee immediate helpline surfacing. |
| **Maintainability & Modularity** | Feature-first Flutter folder architecture (`lib/features/<module>/{models,screens,services,widgets}`) with repository interfaces (`ConsultantRepository`) decoupling UI from mock or REST data sources; enforced static analysis via `flutter_lints`. |
| **Portability** | Single Flutter codebase supporting Android, iOS, Web, and Windows/macOS/Linux targets. |
| **Reliability & Error Handling** | Graceful loading indicators, try/catch error states on directory/auth operations, and mounted-state checks across async UI updates. |

---

### 3.3 Feasibility Study

#### 3.3.1 Technical Feasibility
- **Assessment:** **Highly Feasible.**
- **Justification:**
  - The frontend is built using **Flutter** and **Dart (`^3.14.2`)** with `material_ui`, requiring minimal third-party dependencies (`cupertino_icons`, `flutter_lints`), which reduces build conflicts and eases cross-platform deployment.
  - All 10 core feature modules are already architected with clean model/service separation (`AuthUser`, `UserProfile`, `MoodEntry`, `ChatMessage`, `AnalyticsSnapshot`, `AssessmentResult`, `Consultant`), and `ConsultantRepository` demonstrates clean interface-driven API readiness.
  - The planned backend stack — **Django REST Framework**, **Python NLP** (for sentiment analysis and conversational support), **Django Admin** (for consultant credential verification), and **PostgreSQL/MySQL** — uses mature, well-documented open-source technologies.

#### 3.3.2 Economic Feasibility
- **Assessment:** **Economically Viable (Low Cost).**
- **Justification:**
  - **Development Cost:** Zero software licensing fees — Flutter, Dart, VS Code / Android Studio, Python, Django, Django REST Framework, and PostgreSQL/MySQL are open-source.
  - **Infrastructure Cost:** Prototype evaluation runs locally at zero hosting cost; academic/initial production deployment can utilize low-cost cloud tiers (single container/VPS for Django + managed database) and lightweight rule/NLP pipelines without mandatory high-cost proprietary SaaS dependencies.
  - **Social/Institutional ROI:** Early stress detection and accessible self-help reduce pressure on limited campus counseling staff while expanding support reach across student populations.

#### 3.3.3 Operational & Behavioral Feasibility
- **Assessment:** **Operationally & Behaviorally Feasible.**
- **Justification:**
  - **Low Friction for Students:** Target users (ages 16–27+) are smartphone-native and accustomed to chat interfaces, quick mood sliders, and 1–3 minute guided exercises. The 3-step onboarding and pre-populated starter prompts eliminate "blank-page" hesitation.
  - **Minimal Administrative Overhead:** Once connected to Django Admin, clinical administrators can verify and publish Kerala consultant profiles via standard form workflows (`verified` / `pending_review`) without developer intervention.
  - **Cultural & Regional Fit:** Support for Kerala's 14 districts, regional languages (Malayalam, Tamil, Hindi, Kannada, English), and Indian national helplines (Tele-MANAS `14416`, Kiran `1800-599-0019`) ensures practical adoption in the target community.

---

## 4. System Specification

### 4.1 Hardware Requirements

#### A. End-User Client Device (Minimum / Recommended)
| Component | Mobile (Android / iOS) | Desktop / Web Browser |
| :--- | :--- | :--- |
| **Processor** | Quad-core ARM64 / 64-bit SoC (1.5 GHz+) | Dual-core x64 / ARM64 CPU (2.0 GHz+) |
| **RAM** | 2 GB minimum (4 GB recommended) | 4 GB minimum (8 GB recommended) |
| **Storage** | 150 MB free internal storage | 100 MB browser cache / local storage |
| **Display** | 5.0" touchscreen, 720×1280+ resolution | 1024×768+ resolution |
| **Network** | Wi-Fi / 4G LTE (for backend API & sync) | Broadband / stable internet (for backend API) |

#### B. Development & Server Environment
| Component | Developer Workstation | Production Backend Server (Planned) |
| :--- | :--- | :--- |
| **Processor** | Intel Core i5 / AMD Ryzen 5 or Apple Silicon (8+ threads recommended) | 2–4 vCPU cloud instance |
| **RAM** | 8 GB minimum (16 GB recommended for Android Emulator + IDE) | 4 GB – 8 GB RAM |
| **Storage** | 20 GB+ free SSD space (Flutter SDK, Android SDK, Gradle cache) | 20 GB – 50 GB SSD |
| **OS** | Windows 10/11 (64-bit), macOS, or Linux | Ubuntu Linux LTS (22.04 / 24.04) |

---

### 4.2 Software Requirements

| Layer | Specification |
| :--- | :--- |
| **Frontend Framework** | Flutter SDK (stable channel) with Dart SDK `^3.14.2` |
| **UI & Linting Packages** | `material_ui: ^1.1.0`, `cupertino_icons: ^1.0.8`, `flutter_lints: ^6.0.0` |
| **Mobile Build Toolchain** | Android SDK, Gradle, Java JDK 17 (`JavaVersion.VERSION_17`), Kotlin JVM 17 target; Xcode (for iOS/macOS builds) |
| **Target Client OS** | Android (API level per Flutter `minSdkVersion`/`targetSdkVersion`), iOS, Modern Web Browsers (Chrome, Edge, Safari, Firefox), Windows/macOS/Linux |
| **Backend Framework (Planned)** | Python 3.10+, Django, Django REST Framework (DRF) |
| **Database (Planned)** | PostgreSQL or MySQL (relational persistence for users, mood entries, assessments, chat history, and consultant directory) |
| **NLP / AI Engine (Planned)** | Python NLP pipeline (sentiment classification, crisis keyword/intent screening, style-conditioned conversational responses) |
| **IDE & Testing Tools** | VS Code / Android Studio, `flutter test` (`flutter_test` SDK), Git |

---

### 4.3 Users and User Roles

| User / Role | Description & Access Scope |
| :--- | :--- |
| **Unauthenticated Visitor (Guest)** | Can view the Welcome screen, read non-clinical wellness disclaimers, access Registration (`RegisterScreen`), or sign in via `LoginScreen` (including demo mode). Cannot access personal wellness tabs without authentication. |
| **Primary End User (Student / Young Adult)** | Authenticated user who completes onboarding, logs daily moods and journals, chats with the AI Companion, performs breathing sessions, views personal weekly/monthly analytics, completes stress assessments, searches/bookmarks consultants, copies crisis helpline numbers, and edits personal profile/privacy preferences. |
| **Demo / Evaluator User** | Pre-seeded account (`demo@mindbridge.app`) with sample mood history, profile preferences, and calendar backfill used for academic evaluation and UX testing. |
| **Platform Administrator (Django Admin — Planned)** | Authorized backend operator who manages user accounts, reviews mental health professional credentials, updates consultant `verification_status` (`verified`, `pending_review`), and maintains verified helpline resources. |
| **Mental Health Professional (Directory Entity)** | Listed specialist (*Clinical Psychologist*, *Psychiatrist*, *Psychiatric Social Worker*, *Mental Health Nurse*, or *Qualified Counsellor*) represented in the directory with credentials, district, languages, focus areas, and verification status. |

---

### 4.4 System Modules

1. **Welcome & Authentication Module (`welcome`, `auth`)**
   - Branded landing experience, form validation (`FormValidators`), account registration, login, and demo-user entry.
2. **Onboarding & Profile Management Module (`profile`)**
   - 3-step personalization wizard, preference editing, wellness goal tags, daily reminder toggle, privacy disclosure dialog, and logout.
3. **Navigation Shell & Home Dashboard Module (`navigation`, `home`)**
   - 5-tab `MainShellScreen` coordinator (`Home`, `Mood`, `AI Companion`, `Insights`, `Profile`), time-based greetings, quick mood pulse sync, featured insight banner, quick-access grid, and daily grounding checklist.
4. **Mood Tracking & Journal Module (`mood`)**
   - Expressive 5-mood selector (`MoodFaceOrb`), 1–10 intensity slider, context tags, inline and full-screen journaling with cycling prompts, recent history feed, and sentiment/risk tagging.
5. **AI Emotional Support Companion Module (`companion`)**
   - Personalized chat interface, starter prompts, typing indicator animation, style-adaptive empathetic responses, and automated crisis escalation cards.
6. **Guided Breathing & Relaxation Module (`breathing`)**
   - Animated `BreathingCircle`, 3 evidence-inspired breathing cadences, selectable timer durations (1/3/5 min), and phase-by-phase countdown engine.
7. **Wellness Insights & Analytics Module (`insights`)**
   - Weekly/Monthly range selector, streak & average score KPIs, `MoodTrendChart`, mood distribution breakdown, interactive `MoodCalendarGrid`, and behavioral pattern takeaways.
8. **Stress & Wellness Assessment Module (`assessment`)**
   - 6-item frequency questionnaire, automated 4-level scoring engine, and personalized deep-linked recommendation cards.
9. **Consultant Directory Module (`consultants`)**
   - Searchable and filterable directory (category, 14 Kerala districts, 5 languages, saved-only), detail profile view, verification badges, and user bookmarking via `ConsultantRepository`.
10. **Support & Helplines Module (`support`)**
    - Verified 24/7 crisis helplines (`Tele-MANAS`, `Kiran`, `112`, `988`), one-tap clipboard copy feedback, and *5-4-3-2-1* grounding exercise.

---

### 4.5 Major System Functions

| Function ID | Major System Function | Inputs | Processing / Behavior | Outputs |
| :--- | :--- | :--- | :--- | :--- |
| **F-01** | **Account Registration & Login** | Full name, email, password, disclaimer consent | Validates inputs via `FormValidators`; authenticates credentials or creates user account; checks `onboardingCompleted` flag. | Authenticated `AuthUser` session routed to `OnboardingScreen` or `MainShellScreen`. |
| **F-02** | **3-Step Wellness Onboarding** | Age group, focus, goals, check-in time, support style | Collects multi-step user preferences and persists `UserProfile` with `onboardingCompleted = true`. | Personalized Home greeting, activity schedule, and AI response tone. |
| **F-03** | **Mood Check-in & Sentiment Screening** | Mood preset, intensity (1–10), context tags, journal text | Stores `MoodEntry`; scans text for crisis/stress/positive indicators; updates Home mood pulse and Insights refresh token. | Saved entry in history, sentiment badge, and conditional support alert. |
| **F-04** | **Style-Adaptive AI Dialogue** | User message text + `UserProfile` (`supportStyle`) | Checks for crisis keywords first; otherwise maps topic (exams/stress, anxiety, sleep, general) and `supportStyle` to supportive reply. | `ChatMessage` bubble with optional `showSafetyResources` helpline shortcut. |
| **F-05** | **Guided Breathing Timer** | Selected `BreathingPattern` + duration (1, 3, 5 min) | Runs 1-second timer computing `BreathingPhaseState` (`inhale`, `hold`, `exhale`, `rest`) and circle scale. | Real-time animated guide; returns completion flag to update Home daily activity. |
| **F-06** | **Analytics Aggregation** | User ID + `AnalyticsRange` (`weekly` / `monthly`) | Aggregates `MoodEntry` records into trend points (1.0–5.0), mood distribution fractions, streak count, and calendar day cells. | Rendered `AnalyticsSnapshot` across KPIs, trend chart, and calendar grid. |
| **F-07** | **Wellness Check-In Evaluation** | 6 frequency scores (0–3 each) | Sums score (`0–18`), classifies into 4 severity levels, and builds tailored `WellnessRecommendation` list. | `AssessmentResult` summary with one-tap navigation to relevant modules. |
| **F-08** | **Consultant Search & Bookmarking** | Search text, category, Kerala district, language, saved flag | Queries `ConsultantRepository`, applies multi-criteria predicates, and toggles saved IDs per user. | Filtered `List<Consultant>` and persisted bookmark state. |
| **F-09** | **Crisis Helpline Access** | Selected `HelplineResource` | Copies phone number to system clipboard via `Clipboard.setData` and renders grounding instructions. | Confirmation snackbar (`Copied <number>`) and quick link to Breathing Session. |

---

## 5. System Architecture & Data Interface Overview

MindBridge follows a **layered, modular client-server architecture**:

1. **Presentation Layer (Flutter Widgets & Screens):** Organized by domain under `lib/features/`, styled via centralized tokens (`AppColors`, `AppTheme`) and reusable core widgets (`MindBridgeButton`, `MindBridgeTextField`, `SelectableOptionChip`).
2. **State & Service Layer (Mock Prototype -> REST Client):** Currently implemented as singleton mock services (`MockAuthService`, `MockProfileService`, `MockMoodService`, `MockCompanionService`, `MockAnalyticsService`, `MockAssessmentService`) and repository abstraction (`ConsultantRepository`), mapped to planned Django REST endpoints:
   - `POST /api/auth/register/` & `POST /api/auth/login/`
   - `GET /api/profile/`, `PUT /api/profile/`, & `POST /api/onboarding/`
   - `GET /api/moods/` & `POST /api/moods/`
   - `POST /api/companion/chat/`
   - `GET /api/analytics/`
   - `POST /api/assessments/`
   - Consultant Directory endpoints consumed via `Consultant.fromJson(...)`
3. **Backend & Data Layer (Planned Production):** Django REST Framework API server, Python NLP module for sentiment/risk analysis and conversational support, Django Admin for consultant verification, and PostgreSQL/MySQL relational storage.

---

## 6. Constraints, Assumptions, and Ethical Disclaimers

- **Non-Clinical Boundary:** MindBridge is an everyday emotional wellness and self-help companion. It does **not** provide medical diagnoses, clinical therapy, prescriptions, or emergency medical dispatch.
- **Prototype Data Persistence:** In the current Flutter prototype build, user accounts, mood logs, assessment results, and consultant bookmarks are stored in session memory and reset upon full app restart until integrated with the Django REST backend.
- **Sample Directory Data:** Current consultant entries in `MockConsultantService` are explicitly labeled as unverified demonstration samples (`VerificationStatus.demonstrationSample`) pending live verification through Django Admin.
