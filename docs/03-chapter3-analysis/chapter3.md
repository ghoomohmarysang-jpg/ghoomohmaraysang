# Chapter 3: Analysis

> **Prepared by:** Samreen (Student 3) · **Reviewed by:** Mariyam (Student 4)
> **Project:** Ghoomo Hamary Sang: AI Tourism and Travel Planning System With AI Heritage Recognition
> **Platforms covered:** Web Application, Mobile Application (Android/iOS) and the web-only Admin console, on one shared backend
> **Approach:** object-oriented analysis with UML (TD-11)

---

## 3.0 Introduction

This chapter analyzes the functional requirements and describes **what** the system must do from the user's point of view, without yet deciding **how** it is built (that is Chapter 4). It uses the following UML models:

| Section | Model | Purpose |
|---|---|---|
| 3.1–3.2 | Use case diagrams | Who uses the system and for which goals |
| 3.3 | Use case descriptions | Step-by-step interaction for each goal, with alternative flows |
| 3.4 | Activity diagrams | Flow of work in the main processes, including web vs mobile differences |
| 3.5 | System sequence diagrams (SSD) | System events the actors send, with the system treated as a black box |
| 3.6 | Domain model | Real-world concepts and their relationships (conceptual class diagram) |
| 3.7 | State diagrams | Life cycle of the objects whose state matters |
| 3.8 | Traceability matrix | Every functional requirement (FR) mapped to at least one use case (UC) |

**Input.** Chapter 2 (SRS) had not been finalized when this chapter was written. The analysis is therefore based on the requirement baseline in `docs/shared/requirements-registry.md`: actors ACT-1 to ACT-6, modules MOD-01 to MOD-12, 48 functional requirements and 11 non-functional requirements. If Chapter 2 changes an FR, only the traceability matrix (§3.8) and the affected use case need to be updated. *Update 2026-12-21:* Chapter 2 is now final and changed no FR ID, priority or platform; the details it made precise, and the use cases they touch, are listed in Chapter 2 §2.6.4.

**Notation.** Mermaid does not have a native UML use case shape. In the diagrams, use cases are drawn as rounded ovals, actors as boxes marked «actor», external systems as boxes marked «system», and the system boundary as a large frame. Dotted arrows marked «include», «extend» and «generalization» have their usual UML meaning.

---

## 3.1 Use Case Model: Whole System

### 3.1.1 Actors

| Actor | Kind | Goals in the system | Platforms |
|---|---|---|---|
| ACT-1 Guest | Primary, human | Browse places, services, maps, safety and weather; try the AI Camera and chatbot; register | Web, Mobile |
| ACT-2 Registered User | Primary, human | Everything a Guest can do, plus trips, budgets, expenses, favorites, reviews, booking records, recommendations and history | Web, Mobile |
| ACT-3 Admin | Primary, human | Maintain verified tourism and heritage content, moderate reviews, manage users and AI data | Web (Admin console) |
| ACT-4 Map Service | Supporting, external system | Supplies map tiles and routes | – |
| ACT-5 Weather Service | Supporting, external system | Supplies weather data | – |
| ACT-6 AI Services | Supporting, internal subsystem | Landmark recognition, chatbot answers (RAG), recommendations | – |

The **Registered User is a specialization of the Guest**: a registered user can do everything a guest can, plus the personal features. Guest access follows TD-12 and TD-19: planning, budgets, favorites, writing reviews, booking records and any saved history need an account.

### 3.1.2 Use case list

| UC | Use case | Primary actor | Platform | FRs |
|---|---|---|---|---|
| UC-01 | Register account | Guest | B | FR-01-01 |
| UC-02 | Log in / log out | Registered User | B | FR-01-02 |
| UC-03 | Reset password | Registered User | B | FR-01-03 |
| UC-04 | Manage profile & preferences | Registered User | B | FR-01-04 |
| UC-05 | Browse as guest | Guest | B | FR-01-05 |
| UC-06 | Search & filter places | Guest | B | FR-02-01, FR-02-02 |
| UC-07 | View place details | Guest | B | FR-02-03 |
| UC-08 | Manage favorites | Registered User | B | FR-02-04 |
| UC-09 | Create trip & generate itinerary | Registered User | B | FR-03-01, FR-03-02 |
| UC-10 | Edit itinerary | Registered User | B | FR-03-03 |
| UC-11 | Manage My Trips | Registered User | B | FR-03-04 |
| UC-12 | Set budget & estimate cost | Registered User | B | FR-04-01, FR-04-02 |
| UC-13 | Record expense & track spending | Registered User | B | FR-04-03 |
| UC-14 | View budget-based packages | Registered User | B | FR-04-04, FR-05-04 |
| UC-15 | Browse restaurants, activities & rentals | Guest | B | FR-05-01, FR-05-02, FR-05-03 |
| UC-16 | View map & nearby places | Guest | B | FR-06-01, FR-06-02 |
| UC-17 | View route | Guest | B | FR-06-03 |
| UC-18 | Recognize landmark (AI Camera) | Guest | B | FR-07-01..05 |
| UC-19 | Ask chatbot | Guest | B | FR-08-01, FR-08-02, FR-08-03 |
| UC-20 | View chat history | Registered User | B | FR-08-04 |
| UC-21 | View recommendations | Registered User | B | FR-09-01, FR-09-02 |
| UC-22 | Watch guide video | Guest | B | FR-10-01 |
| UC-23 | Rate & review | Registered User | B | FR-10-02 |
| UC-24 | View reviews & ratings | Guest | B | FR-10-03 |
| UC-25 | Manage booking records | Registered User | B | FR-10-04 |
| UC-26 | View safety & emergency info | Guest | B | FR-11-01 |
| UC-27 | View weather | Guest | B | FR-11-02 |
| UC-28 | Switch language (EN/UR) | Guest | B | FR-11-03 |
| UC-29 | Admin log in | Admin | A | FR-12-01 |
| UC-30 | Manage places & heritage records | Admin | A | FR-12-02 |
| UC-31 | Manage services, packages & cost data | Admin | A | FR-12-03 |
| UC-32 | Manage guide videos & safety info | Admin | A | FR-12-04 |
| UC-33 | Moderate reviews & manage users | Admin | A | FR-12-05 |
| UC-34 | Manage landmark images & refresh knowledge index | Admin | A | FR-12-06 |

*Platform codes as in the registry: B = Both (Web + Mobile), A = Admin console (Web). Because the Registered User inherits from the Guest, every use case whose primary actor is "Guest" is also available to registered users.*

### 3.1.3 Whole-system use case diagram

To keep the overview readable, related use cases are grouped into five packages. The detailed diagrams in §3.2 show each use case separately with its «include» and «extend» relationships.

![Figure 3.1: Use case diagram of the whole system (Web + Mobile + Admin console)](../diagrams/rendered/ch3-uc-overview.png)

---

## 3.2 Use Case Diagrams per Module Group

### 3.2.1 Account, profile and language (MOD-01, MOD-11)

![Figure 3.2: Use case diagram: account, profile and language](../diagrams/rendered/ch3-uc-account.png)

UC-02 *includes* credential validation. UC-03 *extends* UC-02 at the point where the user chooses "Forgot password".

### 3.2.2 Explore: places, services, maps and information (MOD-02, MOD-05, MOD-06, MOD-10, MOD-11)

![Figure 3.3: Use case diagram: exploring places, services, maps and travel information](../diagrams/rendered/ch3-uc-explore.png)

Viewing place details (UC-07) extends a search (UC-06). From the place details the user can optionally watch a guide video (UC-22), read reviews (UC-24) or save the place as a favorite (UC-08, registered users only). Viewing a route (UC-17) extends the map (UC-16).

### 3.2.3 Plan and budget (MOD-03, MOD-04, MOD-05, MOD-09, MOD-10)

![Figure 3.4: Use case diagram: trip planning, budget, recommendations, reviews and booking records](../diagrams/rendered/ch3-uc-planning.png)

Generating an itinerary (UC-09) always *includes* the budget estimate (UC-12), because the plan must fit the budget (OBJ-1, OBJ-2). Budget packages (UC-14) extend UC-12 when the user wants a ready-made option.

### 3.2.4 AI assistance (MOD-07, MOD-08)

![Figure 3.5: Use case diagram: AI Camera and chatbot](../diagrams/rendered/ch3-uc-ai.png)

UC-18 includes capturing or uploading the photo. When the landmark is recognized, the user may continue to the place details (UC-07 extends UC-18). Guests can use the AI Camera and the chatbot, but only registered users get a saved chat history (UC-20) (TD-19).

### 3.2.5 Administration (MOD-12, web only)

![Figure 3.6: Use case diagram: Admin console](../diagrams/rendered/ch3-uc-admin.png)

Every admin use case includes the admin login (UC-29) with role-based access (NFR-02). The Admin console is not available in the mobile app (TD-04).

---

## 3.3 Use Case Descriptions

### 3.3.1 Fully dressed use case descriptions

The ten key goals listed in the Chapter 3 checklist are described in the fully dressed format (Cockburn style). Login is described together with registration because they share the same screens and validation.

#### UC-01 / UC-02: Register account and log in

| Field | Description |
|---|---|
| Use case | UC-01 Register account · UC-02 Log in / log out |
| Primary actor | Guest (registering) / Registered User (logging in) |
| Stakeholders & interests | Tourist: quick sign-up, one account on web and mobile. Team: secure credentials (NFR-02) |
| Platforms | Web and Mobile (B) |
| Preconditions | The app or website is open; the device is online |
| Success guarantee | A user account exists; the user holds a valid access token and refresh token and sees the home screen |
| Related requirements | FR-01-01, FR-01-02, FR-01-03 (extension); NFR-02, NFR-03, NFR-04 |
| Frequency | Registration once per user; login on each new device or after logout |

**Main success scenario (register, then log in)**
1. The Guest chooses **Register**.
2. The system shows the registration form: name, email, password, age, travel interests and preferred language.
3. The Guest fills in the form and submits it.
4. The system validates the input, checks that the email is not already registered, stores the password as a hash and creates the account and profile.
5. The system confirms the registration and shows the login screen with the email filled in.
6. The user enters email and password and chooses **Log in**.
7. The system validates the credentials and checks that the account is active.
8. The system issues an access token and a refresh token and opens the home screen.
9. Later, the user chooses **Log out**; the system ends the session and removes the tokens from the device.

**Extensions**
- **4a.** Invalid or missing fields: the system highlights them with messages in the chosen language; the Guest corrects them (back to step 3).
- **4b.** Email already registered: the system offers to log in or reset the password.
- **7a.** Wrong email or password: the system shows "invalid email or password" without saying which one was wrong (back to step 6).
- **7b.** The account is blocked by an Admin (UC-33): the system shows "account blocked, contact support".
- **7c.** The user chooses "Forgot password": UC-03 runs (an email link lets the user set a new password); then back to step 6.
- **8a.** Web: the tokens are stored in httpOnly secure cookies. Mobile: the tokens are stored in Expo SecureStore, and the user stays signed in after restarting the app (TD-05).
- **At any step:** The access token expires during use: the client silently requests a new one with the refresh token; if the refresh token has also expired, the user is asked to log in again.

**Special requirements:** passwords hashed; HTTPS only (NFR-02). Forms usable in Urdu with right-to-left layout (NFR-04).

#### UC-06: Search & filter places

| Field | Description |
|---|---|
| Primary actor | Guest (also Registered User) |
| Platforms | B. Web: search bar with a side filter panel and a grid of cards. Mobile: search screen with filter chips and a scrollable list |
| Preconditions | None (guest access, FR-01-05) |
| Success guarantee | The user sees a list of places that match the keyword and filters |
| Related requirements | FR-02-01, FR-02-02, FR-01-05; NFR-01, NFR-03, NFR-04 |
| Frequency | Very high: the most common entry point |

**Main success scenario**
1. The user opens **Explore** and types a keyword (for example a city, place name or interest).
2. The system returns matching verified places as cards (name, image, city, category, average rating).
3. The user applies filters: category/interest and city.
4. The system updates the list.
5. The user selects a place; UC-07 *View place details* starts.

**Extensions**
- **2a.** No match: the system shows "no places found" and suggests popular places or removing filters.
- **2b.** The interface language is Urdu: results show Urdu names and descriptions where available, otherwise English (NFR-04).
- **3a.** The user clears all filters: the system shows the unfiltered results again.

**Special requirements:** results within 3 seconds (NFR-01).

#### UC-09: Create trip & generate itinerary

| Field | Description |
|---|---|
| Primary actor | Registered User |
| Supporting actors | AI Services (ranking of places and activities) |
| Platforms | B. Web: multi-step wizard, itinerary shown beside the map. Mobile: step-by-step screens, itinerary in day tabs |
| Preconditions | The user is logged in (UC-02) |
| Success guarantee | A Trip with a day-by-day itinerary and a cost estimate is saved with status Planned and appears in My Trips |
| Related requirements | FR-03-01, FR-03-02, FR-04-01 (included UC-12), FR-09-01; NFR-01, NFR-03 |
| Frequency | Several times per user per trip |

**Main success scenario**
1. The user chooses **Plan a trip**.
2. The system asks for origin city, destination, start and end dates (or duration, 1–30 days), number of travellers, total budget and interests (pre-filled from the profile).
3. The user enters the details and confirms.
4. The system validates the input and saves the trip as a **Draft**.
5. The system estimates the cost by category (transport, accommodation, food, activities) (*include* UC-12).
6. AI Services rank places and activities at the destination by interests, budget and duration.
7. The system builds a day-by-day itinerary that respects the budget and the opening times of places.
8. The system shows the itinerary with the cost estimate per day and per category.
9. The user reviews the itinerary and chooses **Save**.
10. The system saves the trip as **Planned** and shows it in My Trips.

**Extensions**
- **4a.** End date before start date, or budget not positive: the system shows the error (back to step 3).
- **7a.** The budget is too low for the minimum plan: the system shows the shortfall and offers to raise the budget, shorten the trip, or view budget packages (UC-14).
- **7b.** Too few verified places at the destination: the system builds a shorter plan and tells the user.
- **8a.** The user wants changes: UC-10 *Edit itinerary* (add, remove or reorder stops); the system recalculates the cost and returns to step 8.
- **At any step:** The AI service is unavailable: the system builds the itinerary from the places ranked by rating and category only, and shows a notice (NFR-06).

**Special requirements:** itinerary generated within 10 seconds for a trip of up to 7 days (NFR-01); a first-time user can complete it without help (NFR-03).

#### UC-12 / UC-13: Set budget, record expenses and track spending

| Field | Description |
|---|---|
| Primary actor | Registered User |
| Platforms | B. Web: budget dashboard with budget-vs-spent charts. Mobile: quick "Add expense" button, compact progress bars, pop-up alert |
| Preconditions | The user is logged in and has at least one trip |
| Success guarantee | The trip budget is stored; every expense is saved; spent and remaining amounts are up to date; the user is alerted on overspending |
| Related requirements | FR-04-01, FR-04-02, FR-04-03; NFR-01, NFR-03 |
| Frequency | Budget once per trip; expenses several times a day during the trip (mostly on mobile) |

**Main success scenario**
1. The user opens the budget of a trip.
2. The system shows the estimated cost by category (FR-04-01).
3. The user sets the total budget and, optionally, a limit per category.
4. The system saves the budget and shows budget vs estimate.
5. During the trip the user chooses **Add expense** and enters the amount, category, date and an optional note.
6. The system saves the expense and recalculates spent and remaining amounts, in total and per category.
7. The system updates the charts (web) or progress bars (mobile).
8. Steps 5–7 repeat for each expense.

**Extensions**
- **3a.** The user accepts the estimate as the budget: the system copies the estimate into the budget.
- **5a.** Amount is zero or negative, or no category chosen: the system shows a validation error.
- **6a.** Spending reaches the alert threshold (default 90 % of the budget, adjustable 50–100 %) or exceeds the total budget or a category limit: the system shows an **overspend alert** (pop-up on mobile, banner on the web dashboard) with the amount concerned.
- **6b.** The user edits or deletes an expense: the system recalculates the totals.
- **At any step:** The device is offline (mobile): the expense cannot be saved and the user is asked to retry when online. *(Offline entry is not in the baseline; see Chapter 4 for any later decision.)*

#### UC-18: Recognize landmark (AI Camera)

| Field | Description |
|---|---|
| Primary actor | Guest or Registered User |
| Supporting actors | AI Services (landmark recognition model) |
| Platforms | B. **Mobile (main platform):** native camera or gallery, full-screen result card. **Web:** webcam capture or image upload, result panel |
| Preconditions | Camera permission granted (if the camera is used); device online |
| Success guarantee | The user sees either verified heritage information about a supported landmark with a confidence score, or a clear "not recognized / not supported" message |
| Related requirements | FR-07-01..05; NFR-01, NFR-05, NFR-10; TD-06 |
| Frequency | High at heritage sites |

**Main success scenario**
1. The user opens **AI Camera**.
2. The user captures a photo (mobile camera or webcam) or chooses an existing image.
3. The system checks the image type and size and sends it for recognition.
4. AI Services predict the landmark and a confidence score.
5. The confidence is at or above the threshold (TD-06) and the landmark is in the supported list.
6. The system retrieves the **verified** HeritageInfo record of that landmark.
7. The system shows the landmark name, confidence score, location, history, significance and key facts in the selected language.
8. The system logs the recognition result. The photo itself is not stored without the user's consent (NFR-10).
9. The user chooses **View place** or **Show on map**; UC-07 or UC-16 starts.

**Extensions**
- **2a.** Camera permission denied: the system explains why it is needed and offers to upload an image instead.
- **3a.** Unsupported format or file too large: the system asks for another image.
- **5a.** Confidence below the threshold, or the landmark is not supported: the system shows "not recognized / not supported" with tips (better light, the whole monument in frame) and the list of supported landmarks (FR-07-04).
- **6a.** No verified HeritageInfo exists for the predicted landmark: the system treats it as not supported (5a). **The AI never generates the history text itself** (NFR-05).
- **At any step:** The recognition service is down: the system shows "service temporarily unavailable, try again later" (NFR-06).

**Special requirements:** result within 10 seconds (NFR-01).

#### UC-19: Ask chatbot

| Field | Description |
|---|---|
| Primary actor | Guest or Registered User |
| Supporting actors | AI Services (RAG chatbot) |
| Platforms | B. Web: chat panel/page. Mobile: chat screen with quick-reply chips |
| Preconditions | Device online |
| Success guarantee | The user receives an answer grounded in the system's tourism data, in the language of the question; for a registered user the exchange is saved |
| Related requirements | FR-08-01, FR-08-02, FR-08-03, FR-08-04 (history); NFR-01, NFR-04, NFR-05 |
| Frequency | Medium to high |

**Main success scenario**
1. The user opens **Chat**.
2. The user types a travel question in English or Urdu.
3. The system sends the question to AI Services.
4. AI Services retrieve the most relevant records (places, services, costs, safety, heritage) from the knowledge index.
5. AI Services generate an answer based only on the retrieved records.
6. The system shows the answer, with links to the places mentioned.
7. For a registered user, the system saves the question and answer in the chat history.
8. The user asks a follow-up question (back to step 2) or leaves.

**Extensions**
- **2a.** The user asks for a trip plan ("2 days in Lahore under 20,000 rupees"): the chatbot uses budget, destination, duration and interests to suggest places and an approximate cost, and offers to open UC-09 with these values (FR-08-03).
- **4a.** No relevant record is found: the chatbot says the information is not available in the system and suggests related searches instead of inventing an answer (NFR-05).
- **5a.** The question is outside tourism (for example homework): the chatbot politely says it can only help with travel.
- **At any step:** The chatbot service is slow or down: after the time limit the system shows "the assistant is unavailable, please try again" (NFR-01, NFR-06).

#### UC-16: View map & nearby places

| Field | Description |
|---|---|
| Primary actor | Guest or Registered User |
| Supporting actors | Map Service (tiles and routes) |
| Platforms | B. **Mobile:** device GPS and live position. **Web:** browser geolocation, or a point the user chooses on the map |
| Preconditions | Device online |
| Success guarantee | The user sees a map with nearby places, restaurants and activities and their distances |
| Related requirements | FR-06-01, FR-06-02, FR-06-03 (route, UC-17); NFR-01, NFR-08 |
| Frequency | High during trips |

**Main success scenario**
1. The user opens **Map / Nearby**.
2. The system asks for the location (GPS on mobile, browser location on web).
3. The system finds verified places, restaurants and activities within the default radius (5 km; the user can choose 1–25 km).
4. The system shows them as markers and as a list sorted by distance.
5. The user filters by type (places, food, activities) or changes the radius.
6. The user selects a marker and sees a summary card.
7. The user chooses **Route**; UC-17 shows the route, distance and travel time from the Map Service.

**Extensions**
- **2a.** Location permission denied or unavailable: the user picks a point on the map or chooses a city.
- **3a.** Nothing within the radius: the system offers a larger radius.
- **7a.** The routing service is unavailable: the system shows the straight-line distance and an "open in maps" option (mobile).

#### UC-23: Rate & review

| Field | Description |
|---|---|
| Primary actor | Registered User |
| Platforms | B. Web: review form on the details page. Mobile: star-rating sheet |
| Preconditions | The user is logged in and has opened the details of a place or service |
| Success guarantee | The review is stored and the average rating of the place or service is updated |
| Related requirements | FR-10-02, FR-10-03, FR-12-05 (moderation) |
| Frequency | Medium, mostly after trips |

**Main success scenario**
1. On a place or service, the user chooses **Write a review**.
2. The system shows a 1–5 star rating and a comment box.
3. The user selects stars, writes an optional comment and submits.
4. The system validates the review, stores it and recalculates the average rating.
5. The review appears in the list of reviews (UC-24).

**Extensions**
- **1a.** The user is a guest: the system asks the user to log in or register first.
- **3a.** No rating selected: the system asks for a rating.
- **4a.** The user has already reviewed this item: the system offers to edit the existing review instead.
- **5a.** An Admin later hides the review as inappropriate (UC-33): it no longer counts in the average.

#### UC-25: Manage booking records

| Field | Description |
|---|---|
| Primary actor | Registered User |
| Platforms | B. Web: booking-record list. Mobile: "My Bookings" screen |
| Preconditions | The user is logged in |
| Success guarantee | A booking record (a note of a planned hotel, rental or package) is stored and listed; **no payment is made** |
| Related requirements | FR-10-04; proposal out-of-scope (no real payments) |
| Frequency | Low to medium |

**Main success scenario**
1. From a service, a tour package or a trip, the user chooses **Add booking record**.
2. The system shows a form: item (pre-filled), date, number of people, optional reference note and the linked trip.
3. The user submits the form.
4. The system stores the record with status **Planned** and shows it in My Bookings.
5. Later, the user adds a confirmation reference received from the provider; the system marks the record **Confirmed**.

**Extensions**
- **3a.** The date is in the past: the system asks for a valid date.
- **5a.** The user cancels the booking: the system marks it **Cancelled**.
- **5b.** The booking date passes: the system shows the record as **Completed** (see the state diagram in §3.7).

#### UC-30: Manage places & heritage records (Admin)

| Field | Description |
|---|---|
| Primary actor | Admin |
| Platforms | A (web Admin console only, TD-04) |
| Preconditions | The Admin is logged in with the Admin role (UC-29) |
| Success guarantee | The place and its heritage record are stored; only **verified** records are visible to users, AI Camera results and the chatbot |
| Related requirements | FR-12-01, FR-12-02, FR-12-06 (index refresh); NFR-02, NFR-05; TD-06, TD-20 |
| Frequency | Daily during data preparation, occasional afterwards |

**Main success scenario**
1. The Admin opens **Places & Heritage**.
2. The system lists places with their verification status.
3. The Admin chooses **New** (or edits an existing record).
4. The Admin enters the place data (name, city, category, location, timings, entry cost, images) and the heritage data (history, significance, key facts, sources) in English and Urdu.
5. The Admin submits the record; the system validates it, records the Admin as its submitter and sets the status to **Pending Verification**.
6. A **second Admin**, not the one who submitted the record, checks the facts against the stated source and chooses **Verify** (four-eyes check, TD-20).
7. The system marks the record **Verified** and publishes it.
8. The system reminds the Admin to refresh the chatbot knowledge index (UC-34).

**Extensions**
- **5a.** Required fields or the source are missing: the system lists the missing fields.
- **6a.** The facts cannot be confirmed: the second Admin rejects the record with a reason; it returns to **Draft**.
- **6b.** The Admin who submitted the record tries to verify it: the system refuses and explains that a different Admin must verify it (TD-20).
- **3a.** The Admin deletes a record: after confirmation, the system archives it and hides it from users (a deleted heritage record can be restored).
- **4a.** Editing a verified record: it returns to **Pending Verification** until a second Admin verifies it again, and the previous verified version stays visible meanwhile. The Admin who made the edit counts as the submitter (TD-20).

### 3.3.2 Brief use case descriptions

The remaining use cases are simple and are described in the brief format.

| UC | Brief description | Main alternative |
|---|---|---|
| UC-03 Reset password | The user enters the account email; the system emails a time-limited reset link; the user sets a new password | Unknown email: the same neutral message is shown, to avoid revealing which emails exist |
| UC-04 Manage profile & preferences | The user views and edits name, age, travel interests and preferred language; the system saves the changes. The user can also delete the account, which deletes their trips, expenses, favorites and chat history after confirmation | Invalid values are rejected |
| UC-05 Browse as guest | A visitor uses public features (search, place details, services, map, safety, weather, AI Camera, chatbot) without an account | Choosing a personal feature asks the visitor to log in or register |
| UC-07 View place details | The system shows the description, images, location, timings, entry cost, average rating, and links to heritage info, videos, reviews and the map | Place not found or unpublished: a "not available" message |
| UC-08 Manage favorites | The user adds a place to favorites or removes it, and views the favorites list | Guest: asked to log in |
| UC-10 Edit itinerary | The user adds, removes or reorders stops (web: drag-and-drop; mobile: long-press to reorder); the system recalculates the cost and checks opening times | A conflict (place closed, time overlap) is shown as a warning |
| UC-11 Manage My Trips | The user lists, opens and deletes trips | Delete asks for confirmation |
| UC-14 View budget-based packages | The system suggests tour packages and trip options that fit the budget and duration; the user views their details and estimated prices | No package fits: the closest options are shown with the price difference |
| UC-15 Browse restaurants, activities & rentals | The user lists restaurants and cafés, activities and vehicle rentals at a destination, with filters, estimated prices and contact details (mobile: call / open in maps) | No listings: a "no data yet" message |
| UC-17 View route | The system shows the route, distance and estimated time between the user and a place, or between itinerary stops | Routing unavailable: straight-line distance |
| UC-20 View chat history | A registered user lists past chat sessions, reopens one or deletes it | No history: empty state |
| UC-21 View recommendations | The system shows personalized places and activities on the home screen based on interests, budget, destination and duration (web: "Recommended for you"; mobile: "For you" carousel) | New user without data: popular verified places |
| UC-22 Watch guide video | The user plays a guide video for a destination or place in the embedded/in-app player | Video unavailable: a message |
| UC-24 View reviews & ratings | The system lists visible reviews and the average rating for a place or service | No reviews: "be the first to review" |
| UC-26 View safety & emergency info | The system shows helplines, hospitals and police stations for a destination (mobile: one-tap call) | No data for the city: national helplines |
| UC-27 View weather | The system shows the current weather and forecast for a destination from the Weather Service | Service down: "weather unavailable" (NFR-06) |
| UC-28 Switch language (EN/UR) | The user switches the interface and content language; the layout changes to right-to-left for Urdu (web: header toggle; mobile: settings) | Content without an Urdu version is shown in English |
| UC-29 Admin log in | The Admin logs in to the web console; the system checks the Admin role | A non-admin account is refused |
| UC-31 Manage services, packages & cost data | The Admin creates, updates and deletes restaurants, activities, rentals, tour packages and the cost data used for estimates | Validation errors are listed |
| UC-32 Manage guide videos & safety info | The Admin manages guide videos and safety/emergency records per destination | – |
| UC-33 Moderate reviews & manage users | The Admin hides or restores reviews and activates or blocks user accounts | A blocked user cannot log in (UC-02, 7b) |
| UC-34 Manage landmark images & refresh knowledge index | The Admin uploads reference images per supported landmark (used for model training and testing) and starts a refresh of the chatbot knowledge index from verified records | The refresh fails: the old index stays active and the error is shown |

---

## 3.4 Activity Diagrams

Activity diagrams show the flow of the main processes, including decisions and loops. Where the **web and mobile** clients behave differently, the diagram uses a "Platform?" decision or notes both behaviours in the same action. The business logic is the same on both platforms, because both clients call the same backend.

### 3.4.1 Register and log in (UC-01, UC-02, UC-03)

![Figure 3.7: Activity diagram: register and log in](../diagrams/rendered/ch3-act-register-login.png)

*Web vs mobile:* only token storage and the landing screen differ (cookies vs SecureStore; home page vs Home tab).

### 3.4.2 Create trip and generate itinerary (UC-09, UC-10, UC-12)

![Figure 3.8: Activity diagram: create a trip and generate a budget-aware itinerary](../diagrams/rendered/ch3-act-generate-itinerary.png)

*Web vs mobile:* the web shows the itinerary next to the map and supports drag-and-drop; the mobile app shows one tab per day and uses long-press to reorder stops.

### 3.4.3 AI Camera landmark recognition (UC-18)

![Figure 3.9: Activity diagram: AI Camera landmark recognition on mobile and web](../diagrams/rendered/ch3-act-ai-camera.png)

*Web vs mobile:* the capture step is different (native camera or gallery on mobile; webcam or file upload on web). Everything from validation onwards is shared. The mobile app is the main platform for this feature, because tourists take photos on site.

### 3.4.4 Record expense and overspend alert (UC-12, UC-13)

![Figure 3.10: Activity diagram: recording expenses and tracking spending against the budget](../diagrams/rendered/ch3-act-expense.png)

*Web vs mobile:* the mobile app is optimized for quick entry during the trip (a floating "Add expense" button and a pop-up alert); the web shows a dashboard with charts and a banner alert.

### 3.4.5 Chatbot question (UC-19, UC-20)

![Figure 3.11: Activity diagram: asking the tourism chatbot](../diagrams/rendered/ch3-act-chatbot.png)

The branch "Relevant records found? No" is what keeps answers grounded (FR-08-02, NFR-05): the chatbot says it does not know, instead of inventing an answer.

### 3.4.6 Admin creates and verifies a heritage record (UC-29, UC-30, UC-34)

![Figure 3.12: Activity diagram: creating and verifying a heritage record in the Admin console](../diagrams/rendered/ch3-act-admin-heritage.png)

*Platform:* web Admin console only (TD-04).

---

## 3.5 System Sequence Diagrams

A system sequence diagram (SSD) shows the **system events** that an actor sends to the system, and the system's responses, for one scenario of a use case. The system is shown as a single black box (`:System`). External systems (Map Service, AI Services) are shown only where the system visibly depends on them. The internal objects are designed in Chapter 4 (design sequence diagrams).

### 3.5.1 Log in, refresh and log out (UC-02)

![Figure 3.13: SSD: log in, token refresh and log out](../diagrams/rendered/ch3-ssd-login.png)

### 3.5.2 Create trip and generate itinerary (UC-09, UC-10)

![Figure 3.14: SSD: create trip, generate and edit itinerary, save](../diagrams/rendered/ch3-ssd-generate-itinerary.png)

### 3.5.3 Recognize landmark (UC-18)

![Figure 3.15: SSD: AI Camera landmark recognition](../diagrams/rendered/ch3-ssd-ai-camera.png)

### 3.5.4 Set budget and record expenses (UC-12, UC-13)

![Figure 3.16: SSD: set budget and record expenses](../diagrams/rendered/ch3-ssd-record-expense.png)

### 3.5.5 Ask chatbot (UC-19, UC-20)

![Figure 3.17: SSD: chatbot question and chat history](../diagrams/rendered/ch3-ssd-chatbot.png)

### 3.5.6 Nearby places and route (UC-16, UC-17)

![Figure 3.18: SSD: nearby places and route](../diagrams/rendered/ch3-ssd-nearby.png)

### 3.5.7 Admin creates and verifies a heritage record (UC-29, UC-30, UC-34)

![Figure 3.19: SSD: admin creates and verifies a heritage record](../diagrams/rendered/ch3-ssd-admin-heritage.png)

### 3.5.8 System operations identified

The SSDs identify the following system operations. Chapter 4 turns them into REST endpoints and design sequence diagrams.

| System operation | Use case | Actor | Notes |
|---|---|---|---|
| `register(name, email, password, age, interests, language)` | UC-01 | Guest | Email must be unique |
| `login(email, password)` / `logout()` / `refreshToken(token)` | UC-02 | Registered User | Returns access + refresh tokens (TD-05) |
| `requestPasswordReset(email)` / `resetPassword(token, newPassword)` | UC-03 | Registered User | Time-limited token sent by email |
| `searchPlaces(keyword, category, city)` | UC-06 | Guest | Verified places only |
| `getPlace(placeId)` | UC-07 | Guest | Includes rating, heritage link |
| `createTrip(destination, startDate, endDate, budget, interests)` | UC-09 | Registered User | Trip starts as Draft |
| `generateItinerary(tripId)` | UC-09 | Registered User | Uses AI ranking and cost estimate |
| `editItinerary(tripId, change)` / `saveTrip(tripId)` | UC-10, UC-09 | Registered User | Recalculates cost; Draft → Planned |
| `setBudget(tripId, total, categoryLimits)` | UC-12 | Registered User | |
| `addExpense(tripId, amount, category, date, note)` | UC-13 | Registered User | May raise an overspend alert |
| `getBudgetSummary(tripId)` | UC-13 | Registered User | Budget vs spent by category |
| `recognizeLandmark(image)` | UC-18 | Guest | Returns label, confidence and verified info, or "not recognized" |
| `sendMessage(sessionId, text, language)` / `getChatHistory()` | UC-19, UC-20 | Guest / Registered User | History only for registered users |
| `getNearby(lat, lon, radius, category)` / `getRoute(origin, placeId)` | UC-16, UC-17 | Guest | Uses the Map Service for routes |
| `adminLogin(email, password)` | UC-29 | Admin | Admin role required |
| `createHeritageRecord(...)` / `verifyHeritageRecord(recordId, decision, reason)` | UC-30 | Admin | Draft → Pending Verification → Verified; the verifier must differ from the submitter (TD-20) |
| `refreshKnowledgeIndex()` | UC-34 | Admin | Rebuilds the chatbot index from verified records |

---

## 3.6 Domain Model

The domain model is a **conceptual** class diagram. It shows the real-world concepts of the tourism domain, their main attributes and their associations with multiplicities. It has no methods, data types or database keys; Chapter 4 adds those in the detailed class diagram and the ERD. The class names are the candidate entities from the registry (§8), so all chapters use the same names.

![Figure 3.20: Domain model (conceptual class diagram)](../diagrams/rendered/ch3-domain-model.png)

### 3.6.1 Conceptual classes

| Class | Meaning | Key attributes | Found in |
|---|---|---|---|
| `User` | A person with an account (tourist or admin) | name, email, age, role (User/Admin), preferredLanguage, status (active/blocked) | UC-01..04, UC-29, UC-33 |
| `UserInterest` | A travel interest of a user (e.g. history, nature, food) | interest | UC-01, UC-04, UC-21 |
| `Category` | Classification of places (e.g. historical, park, museum) | name | UC-06 |
| `Place` | A tourist or historical place at a destination | name, city, description, location, openingHours, entryCost | UC-06, UC-07, UC-16 |
| `PlaceImage` | A picture of a place shown to users | imageUrl, caption | UC-07 |
| `HeritageInfo` | Verified historical and cultural facts about a landmark | history, significance, keyFacts, sources, language, verificationStatus | UC-18, UC-30 |
| `LandmarkReferenceImage` | A labelled image of a supported landmark for training and testing the recognition model | imageUrl, landmarkLabel | UC-34 |
| `Favorite` | A place saved by a user | savedOn | UC-08 |
| `Trip` | A planned journey | destination, startDate, endDate, interests, status | UC-09, UC-11 |
| `ItineraryItem` | One stop of a trip on a given day | dayNumber, order, startTime, estimatedCost | UC-09, UC-10 |
| `Budget` | The money plan of a trip | totalAmount, categoryLimits, estimatedCost | UC-12 |
| `Expense` | Money actually spent during a trip | amount, category, date, note | UC-13 |
| `Service` | A restaurant/café, activity or vehicle rental | type, name, city, location, priceRange, contact | UC-15, UC-16 |
| `TourPackage` | A ready-made tour offer | name, durationDays, estimatedPrice, details | UC-14 |
| `BookingRecord` | A user's note of a planned reservation (no payment) | bookingDate, referenceNote, status | UC-25 |
| `Review` | A user's rating and comment on a place or service | rating, comment, createdOn, moderationStatus | UC-23, UC-24, UC-33 |
| `GuideVideo` | A video guide for a place or destination | title, videoUrl, language | UC-22, UC-32 |
| `SafetyInfo` | Safety and emergency details for a city | helplines, hospitals, policeStations, advice | UC-26, UC-32 |
| `ChatSession` | One conversation with the chatbot | startedOn, language | UC-19, UC-20 |
| `ChatMessage` | One message in a chat session | sender (user/bot), text, sentOn | UC-19, UC-20 |
| `RecognitionLog` | The result of one AI Camera recognition (the photo itself is not kept, NFR-10) | predictedLabel, confidence, recognized, createdOn | UC-18 |

### 3.6.2 Main associations

- A `User` **plans** many `Trip`s. A `Trip` **contains** many `ItineraryItem`s and **has** at most one `Budget`, which **records** many `Expense`s. These are compositions: deleting a trip deletes its itinerary, budget and expenses.
- An `ItineraryItem` **visits** a `Place` or **uses** a `Service` (for example a restaurant stop).
- A `Place` belongs to one `Category`, **shows** many `PlaceImage`s and is **described by** at most one `HeritageInfo`. A place that is a supported landmark has `LandmarkReferenceImage`s.
- A `Review` is **about** either a `Place` or a `Service`. A `BookingRecord` is **for** a `Service` or a `TourPackage`, and may be **part of** a `Trip`.
- A `ChatSession` and a `RecognitionLog` may belong to a `User` (0..1), because guests can use the chatbot and the AI Camera (TD-19). Guest chat sessions are not kept after the conversation ends.

### 3.6.3 Analysis notes for Chapter 4

- **Destination** is modelled as the `city` attribute of `Place`, `Service` and `SafetyInfo`. If Chapter 4 needs destination-level data (description, cover image), it can become its own entity; the registry §8 would then be updated.
- `Budget.categoryLimits` and `Expense.category` use the four cost categories of FR-04-01: transport, accommodation, food, activities.
- `location` attributes become PostGIS geography points so that "nearby" queries (UC-16) can be answered by distance.
- `HeritageInfo` is kept per language (English and Urdu), because the verified text must not be machine-translated without review (NFR-04, NFR-05).

---

## 3.7 State Diagrams

State diagrams are drawn for the three objects whose state changes what the user or the system is allowed to do.

### 3.7.1 Trip

![Figure 3.21: State diagram: Trip](../diagrams/rendered/ch3-state-trip.png)

| State | Meaning | Allowed actions |
|---|---|---|
| Draft | Trip details entered, itinerary not saved yet | Edit details, generate itinerary, delete |
| Planned | Itinerary and budget saved | Edit itinerary and budget, add booking records, delete |
| Ongoing | Between the start and end dates | View itinerary, record expenses, use map and AI Camera |
| Completed | End date passed | View summary, review places, delete |
| Deleted | Removed by the user (final) | – |

The changes to *Ongoing* and *Completed* are time events: the system works them out from the trip dates.

### 3.7.2 BookingRecord

![Figure 3.22: State diagram: BookingRecord](../diagrams/rendered/ch3-state-booking.png)

A booking record is only a note kept by the user. All status changes are made by the user, except *Completed*, which follows from the date. No payment or provider integration exists (FR-10-04, proposal out-of-scope).

### 3.7.3 HeritageInfo verification

![Figure 3.23: State diagram: HeritageInfo verification](../diagrams/rendered/ch3-state-heritage.png)

| State | Visible to users / AI Camera / chatbot? |
|---|---|
| Draft | No |
| PendingVerification | No (if an earlier version was verified, that version stays visible) |
| Verified | **Yes** |
| Archived | No |

This life cycle enforces TD-06 and NFR-05: the AI Camera and the chatbot only ever use **Verified** heritage information. The move from PendingVerification to Verified must be made by a different admin from the one who submitted the record (four-eyes check, TD-20, which answers OQ-07).

---

## 3.8 Traceability Matrix

### 3.8.1 Functional requirements → use cases

Every one of the 48 functional requirements is realized by at least one use case. The "Also in" column lists use cases where the requirement appears as an extension or an included step.

| FR | Requirement (short) | Priority | Platform | Main UC | Also in |
|---|---|---|---|---|---|
| FR-01-01 | Register an account | M | B | UC-01 | – |
| FR-01-02 | Log in / log out (shared account) | M | B | UC-02 | UC-29 |
| FR-01-03 | Reset forgotten password | S | B | UC-03 | UC-02 |
| FR-01-04 | View/update profile, interests, language | M | B | UC-04 | UC-28 |
| FR-01-05 | Browse as guest | S | B | UC-05 | UC-06, UC-07 |
| FR-02-01 | Search by keyword | M | B | UC-06 | – |
| FR-02-02 | Filter by category and city | M | B | UC-06 | – |
| FR-02-03 | View place details | M | B | UC-07 | UC-18 |
| FR-02-04 | Save/remove favorites | M | B | UC-08 | – |
| FR-03-01 | Create a trip | M | B | UC-09 | – |
| FR-03-02 | Generate day-by-day itinerary | M | B | UC-09 | UC-19 |
| FR-03-03 | Edit itinerary | S | B | UC-10 | – |
| FR-03-04 | My Trips (view, save, delete) | M | B | UC-11 | – |
| FR-04-01 | Estimate cost by category | M | B | UC-12 | UC-09 |
| FR-04-02 | Set a budget | M | B | UC-12 | – |
| FR-04-03 | Record expenses, overspend alert | M | B | UC-13 | – |
| FR-04-04 | Budget-based packages/options | S | B | UC-14 | UC-09 |
| FR-05-01 | Browse restaurants, cafés, food | M | B | UC-15 | UC-16 |
| FR-05-02 | Browse activities | M | B | UC-15 | UC-16 |
| FR-05-03 | View vehicle rentals | S | B | UC-15 | – |
| FR-05-04 | View tour packages | S | B | UC-14 | UC-25 |
| FR-06-01 | Interactive map | M | B | UC-16 | – |
| FR-06-02 | Nearby by location | M | B | UC-16 | – |
| FR-06-03 | Route to a place / between stops | S | B | UC-17 | UC-10 |
| FR-07-01 | Capture or upload photo | M | B | UC-18 | – |
| FR-07-02 | Identify landmark + confidence | M | B | UC-18 | – |
| FR-07-03 | Show verified heritage info | M | B | UC-18 | UC-30 |
| FR-07-04 | Clear "not recognized" message | M | B | UC-18 | – |
| FR-07-05 | Open place details/map from result | S | B | UC-18 | UC-07, UC-16 |
| FR-08-01 | Ask chatbot (EN/UR) | M | B | UC-19 | – |
| FR-08-02 | Grounded answers (RAG) | M | B | UC-19 | UC-34 |
| FR-08-03 | Chatbot trip-planning help | S | B | UC-19 | UC-09 |
| FR-08-04 | Chat history | C | B | UC-20 | UC-19 |
| FR-09-01 | Personalized recommendations | M | B | UC-21 | UC-09 |
| FR-09-02 | Recommendations on home screen | S | B | UC-21 | – |
| FR-10-01 | Guide videos | S | B | UC-22 | – |
| FR-10-02 | Rate and review | S | B | UC-23 | – |
| FR-10-03 | View reviews, average ratings | M | B | UC-24 | UC-07 |
| FR-10-04 | Booking records (no payment) | S | B | UC-25 | – |
| FR-11-01 | Safety and emergency info | M | B | UC-26 | – |
| FR-11-02 | Weather info | S | B | UC-27 | – |
| FR-11-03 | Switch language EN/UR | M | B | UC-28 | – |
| FR-12-01 | Admin login with role-based access | M | A | UC-29 | UC-30..34 |
| FR-12-02 | Manage places and heritage records | M | A | UC-30 | – |
| FR-12-03 | Manage services, packages, cost data | M | A | UC-31 | – |
| FR-12-04 | Manage guide videos and safety info | S | A | UC-32 | – |
| FR-12-05 | Moderate reviews, manage users | S | A | UC-33 | UC-23 |
| FR-12-06 | Landmark images, knowledge-index refresh | S | A | UC-34 | UC-30 |

**Coverage:** 48 of 48 FRs mapped (100%); 34 use cases; every use case traces to at least one FR, so no use case is outside the agreed scope. `tools/check_consistency.py` checks this automatically (rule 6).

### 3.8.2 Use cases → actors and modules

| UC | ACT-1 | ACT-2 | ACT-3 | ACT-4 | ACT-5 | ACT-6 | Module |
|---|---|---|---|---|---|---|---|
| UC-01 | ● | | | | | | MOD-01 |
| UC-02, UC-03, UC-04 | | ● | | | | | MOD-01 |
| UC-05 | ● | | | | | | MOD-01 |
| UC-06, UC-07 | ● | ○ | | | | | MOD-02 |
| UC-08 | | ● | | | | | MOD-02 |
| UC-09 | | ● | | | | ● | MOD-03, MOD-04 |
| UC-10 | | ● | | ● | | | MOD-03 |
| UC-11 | | ● | | | | | MOD-03 |
| UC-12, UC-13 | | ● | | | | | MOD-04 |
| UC-14 | | ● | | | | | MOD-04, MOD-05 |
| UC-15 | ● | ○ | | | | | MOD-05 |
| UC-16, UC-17 | ● | ○ | | ● | | | MOD-06 |
| UC-18 | ● | ○ | | | | ● | MOD-07 |
| UC-19 | ● | ○ | | | | ● | MOD-08 |
| UC-20 | | ● | | | | | MOD-08 |
| UC-21 | | ● | | | | ● | MOD-09 |
| UC-22, UC-24 | ● | ○ | | | | | MOD-10 |
| UC-23, UC-25 | | ● | | | | | MOD-10 |
| UC-26, UC-28 | ● | ○ | | | | | MOD-11 |
| UC-27 | ● | ○ | | | ● | | MOD-11 |
| UC-29..UC-33 | | | ● | | | | MOD-12 |
| UC-34 | | | ● | | | ● | MOD-12 |

*● primary or supporting actor · ○ inherited (the Registered User specializes the Guest)*

### 3.8.3 Non-functional requirements reflected in the analysis

| NFR | Where it appears in this chapter |
|---|---|
| NFR-01 Performance | Special requirements of UC-06, UC-09, UC-18 (10 s) and UC-19 (8 s) |
| NFR-02 Security | Password hashing and tokens in UC-01/UC-02; role check in UC-29 |
| NFR-03 Usability | Wizard-style UC-09; quick expense entry on mobile (UC-13) |
| NFR-04 Localization | Language in every description; UC-28; per-language HeritageInfo |
| NFR-05 Reliability of information | Verified-only heritage (UC-18, UC-30, HeritageInfo state diagram); "not available" branch in UC-19 |
| NFR-06 Availability | "Service unavailable" extensions in UC-09, UC-18, UC-19, UC-27 |
| NFR-10 Privacy | RecognitionLog keeps the result, not the photo (UC-18) |
| NFR-07, NFR-08, NFR-09, NFR-11 | Design and implementation constraints, handled in Chapter 4 |

---

## 3.9 Summary

This chapter analyzed the 48 functional requirements of Ghoomo Hamary Sang with object-oriented UML models. It defined **34 use cases** for three human actors (Guest, Registered User and Admin) and three supporting systems, drew a whole-system use case diagram and five detailed diagrams, and described the ten key goals in the fully dressed format and the rest in the brief format. **Six activity diagrams** and **seven system sequence diagrams** describe the main flows, including where the web and mobile clients differ. The **domain model** identifies 21 conceptual classes, and **three state diagrams** define the life cycles of Trip, BookingRecord and HeritageInfo. The traceability matrix shows that every functional requirement is covered by at least one use case. The use cases, system operations, domain classes and state models are handed over to Chapter 4 (Design). Two team decisions shape the model: guests may use the AI features without saving anything (TD-19), and a second admin must verify every heritage record (TD-20, answering OQ-07).

---

## References

1. Larman, C. (2004). *Applying UML and Patterns: An Introduction to Object-Oriented Analysis and Design and Iterative Development* (3rd ed.). Prentice Hall.
2. Cockburn, A. (2000). *Writing Effective Use Cases*. Addison-Wesley.
3. Object Management Group (2017). *OMG Unified Modeling Language (UML), Version 2.5.1*.
4. Project requirement baseline: `docs/shared/requirements-registry.md`; platform matrix: `docs/shared/platform-matrix.md`; technical decisions: `docs/shared/technical-decisions.md`.
