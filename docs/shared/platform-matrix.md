# Platform Matrix: Web Application vs Mobile Application

Both clients talk to the **same FastAPI backend (`/api/v1`)**. They use the same database, the same authentication (JWT) and the same AI services. The table shows how each module is delivered and what the user experiences on each platform.

| Module | Web Application (Next.js) | Mobile Application (React Native / Expo) |
|---|---|---|
| MOD-01 Account & Profile | Register/login forms; tokens kept in httpOnly cookies; profile page | Register/login screens; tokens in Expo SecureStore; stays logged in across app restarts |
| MOD-02 Destinations & Places | Large search bar with a side filter panel; grid of place cards; detail page with gallery | Search screen with filter chips; scrollable cards; detail screen with swipeable gallery |
| MOD-03 Trip Planner | Multi-step trip wizard; side-by-side itinerary and map view; drag-and-drop editing | Step-by-step wizard screens; day tabs; long-press to reorder stops |
| MOD-04 Budget & Expenses | Dashboard with budget-vs-spent charts and category breakdown | Quick "Add expense" button; compact progress bars; overspend alert pop-up |
| MOD-05 Restaurants/Activities/Rentals/Packages | Listing pages with filters and sorting | Listing screens with "call" / "open in maps" quick actions |
| MOD-06 Maps & Nearby | MapLibre GL JS map; browser geolocation or a point chosen on the map | MapLibre React Native map; **device GPS** for "nearby" and live position on the route |
| MOD-07 AI Camera | **Upload an image** or capture with the webcam; result panel | **Native camera capture** (Expo Camera) or pick from the gallery; full-screen result card. *Main platform for this feature* |
| MOD-08 AI Chatbot | Chat panel/page | Chat screen with a mobile keyboard; quick-reply chips |
| MOD-09 Recommendations | "Recommended for you" section on the home page | "For you" carousel on the home screen |
| MOD-10 Videos/Reviews/Bookings | Embedded video player; review forms; booking-record list | In-app video player; star-rating sheet; "My Bookings" screen |
| MOD-11 Safety/Weather/Language | Safety info page; weather widget; EN/UR toggle in the header (RTL layout for Urdu) | Safety screen with one-tap call to helplines; weather card; EN/UR toggle in settings (RTL) |
| MOD-12 Admin Content Management | **Admin console** (role = admin): CRUD tables, heritage verification, review moderation, users, knowledge-index refresh | *Not available.* Admin tasks are desktop-oriented (TD-04) |

## Shared across both platforms
- **Backend:** FastAPI (Python) REST API, versioned `/api/v1`, documented with OpenAPI.
- **Database:** PostgreSQL + PostGIS (one database for both apps).
- **Auth:** one user account works on web and mobile; JWT access token (short-lived) plus refresh token.
- **AI services:** landmark recognition (Hugging Face / PyTorch), chatbot (LangGraph-style agent + FAISS RAG), recommendations (scikit-learn).
- **Cache:** Redis.
- **Shared client code:** a TypeScript API client and type definitions shared by the Next.js and Expo projects (monorepo, TD-03).
