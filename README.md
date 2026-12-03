# NewsApp

A small iOS news reader built on [NewsAPI](https://newsapi.org) as a test task.

## Features

| Requirement | Where |
|---|---|
| Three screens: Home, Categories, Favorites | `RootTabView` |
| Search bar on Home | `HomeView` + `NewsFeedViewModel` (debounced, cancellable) |
| Filtering by category | `CategoriesView` |
| Favorites stored in a database, add and remove | Core Data, `FavoritesRepository`, `FavoritesStore` |
| Pull to refresh on every screen | `.refreshable` on all three lists |
| Pagination on every screen | server pages on Home/Categories, `fetchOffset`/`fetchLimit` on Favorites |

Articles open in `SFSafariViewController`.

## Setup

The API key is not in the repository.

1. Get a free key at [newsapi.org](https://newsapi.org/register).
2. Copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig`.
3. Put your key in it: `NEWS_API_KEY = your_key`.
4. Open `NewsApp/NewsApp.xcodeproj` and run.

Without a key the app still launches and shows an error explaining what's missing.

## Architecture

MVVM with a service layer and a repository. Dependencies are passed through initializers and hidden behind protocols where tests need to replace them.

```
View ──► ViewModel ──► NewsService ──► NewsAPIClient ──► NewsAPI
              │
              └──► FavoritesStore ──► FavoritesRepository ──► Core Data
```

- **App/** — entry point and `AppDependencies`, the single place where concrete types are created.
- **Services/** — `NewsAPIClient` (HTTP, status codes, decoding), `NewsEndpoint` (all requests in one enum), `NewsService` (DTO → `Article`, API limits), `FavoritesStore` (shared favorites state for all tabs).
- **Persistence/** — Core Data stack and repository. `NSManagedObject` never leaves this folder; everything above works with the `Article` struct.
- **Models/** — `Article`, `NewsCategory`, and DTOs that mirror the API response.
- **ViewModels/, Views/** — `@Observable` view models and SwiftUI views.

## Decisions

- **SwiftUI, iOS 17.** Needed for `@Observable`, `ContentUnavailableView` and the current navigation APIs.
- **One view model for Home and Categories.** Both are paginated remote lists that differ only in the filter (search query or category), so `NewsFeedViewModel` serves both instead of duplicating the logic.
- **Concurrency.** async/await only. Refresh and new searches cancel requests still in flight, so an old response can never overwrite newer results. Cancellation is expected and never shown as an error.
- **Search.** Waits for an 800 ms pause and ignores queries shorter than 3 characters, because the free plan allows only 100 requests per day.
- **Two endpoints.** `/top-headlines` for the feed and categories, `/everything` for search, which covers the whole archive instead of the current headlines only.
- **Defensive mapping.** DTO fields are all optional. Articles without a valid http(s) URL, title or date, and NewsAPI's `[Removed]` placeholders, are dropped instead of failing the whole page.
- **Core Data.** Built in, no third-party dependencies. The `url` attribute has a unique constraint.
- **Article opens in Safari, no detail screen.** The API returns article content cut to 200 characters, so a detail screen would only repeat the row.

## Tests

Swift Testing, in `NewsAppTests/`. View models and `FavoritesStore` are tested with in-memory mocks of `NewsServiceProtocol` and `FavoritesRepositoryProtocol`, without network or Core Data:

- first page: loaded, empty and error states, failed refresh keeps the list;
- pagination: next page on scroll, stop at the end, no duplicate rows;
- search: request after typing, no request for short queries; category switching;
- favorites: toggle, failed save never shows as saved, paging from the database.

