# TYRIOS Field Sales Lite

An offline-capable CRM app for field sales teams, built as a Flutter monorepo
with Melos and Dart pub workspaces.

## Setup

Needs Flutter 3.50 or newer (Dart 3.14). Run from this folder:

```sh
flutter pub get            # installs every package
dart run melos analyze     # analyze every package
dart run melos test        # run every package's tests
```

### Mock API

```sh
dart run melos mock-api    # http://127.0.0.1:8080
```

Accounts: `rep1@tyrios.test`, `rep2@tyrios.test` and `manager@tyrios.test`, all
with password `Pass@123`.

Access tokens last 60 seconds, and 10% of requests fail with a 500. The 30
leads are kept in memory, so restarting the server resets them; sign out and in
again afterwards to drop the old copies on the phone. Change the
defaults with environment variables, for example
`FAILURE_RATE=0 PORT=9000 dart run melos mock-api`.

| Endpoint | Does |
| --- | --- |
| `POST /auth/token` | signs in and returns an access and a refresh token |
| `POST /auth/refresh` | returns new tokens |
| `GET /leads?page=&q=` | one page of 20 leads, searched by name |
| `POST /leads` | creates a lead with the UUID made on the phone |
| `PATCH /leads/<id>` | edits a lead, or answers 409 if the version is old |

### App

```sh
cd apps/repalogic
flutter run --flavor dev
flutter run --flavor prod
```

| | dev | prod |
| --- | --- | --- |
| Name | TYRIOS Field Sales Dev | TYRIOS Field Sales Lite |
| Application ID | `com.ishaque.repalogic.dev` | `com.ishaque.repalogic` |
| API | the mock API on this computer | `https://api.tyrios.test` (placeholder) |

The Android emulator and the iOS simulator find the mock API on their own. For
a real phone, start the server with `HOST=0.0.0.0` and run the app with
`--dart-define=API_BASE_URL=http://<computer's IP>:8080`.

## Architecture

Clean architecture, split into packages. Each feature has its own package, and
shared code lives in the core packages.

```
                     apps/repalogic
          (main, dependency injection, routing)
                 |                  |
          feature_auth        feature_leads
                 |                  |
     core_network    core_storage    core_ui
                 \        /
                    core
        (entities, failures, contracts)
```

Dependencies only point down. Features never depend on each other: what they
share, such as the user role or clearing cached data on sign-out, goes through a
contract in `core`, and the app connects the two.

### Packages

| Package | Holds | Depends on |
| --- | --- | --- |
| `apps/repalogic` | `main.dart`, dependency injection, routing, flavour config | all packages (`mock_api` only in tests) |
| `apps/mock_api` | the mock server | none |
| `packages/core` | failures, use cases, session user and role, shared contracts (plain Dart) | none |
| `packages/core_network` | Dio client, token refresh, connectivity, error mapping | `core` |
| `packages/core_storage` | SQLite database, secure token storage | `core` |
| `packages/core_ui` | theme, strings, validators, shared widgets | none |
| `packages/feature_auth` | sign-in and session | `core` packages |
| `packages/feature_leads` | leads, offline cache and sync | `core` packages |

### Layers in a feature

```
lib/src/
  presentation/   pages, widgets, BLoCs and Cubits
  domain/         entities, repository contracts, use cases
  data/           models, data sources, repository implementations
```

| Layer | Job | Rule |
| --- | --- | --- |
| Presentation | shows state and sends user actions | no business logic in widgets |
| Domain | says what the feature can do | knows nothing about Dio, SQLite or JSON |
| Data | gets and saves the data | the only layer that touches the API or database |

- **Entities** are plain Dart classes. **Models** know JSON and database rows,
  and are turned into entities in the repository.
- **Repositories** return `Either<Failure, T>`, so a BLoC has to handle both
  results and no exception reaches the UI.
- **Dependency injection** uses `get_it`, all in
  [`di.dart`](apps/repalogic/lib/di/di.dart). Classes receive what they need
  through the constructor, which is what makes them testable.

The core packages have no layers inside: each is one part of what would be a
`core` folder in a single app.

### Example: saving a lead

```
LeadForm             validates the fields
  LeadFormCubit      holds the saving state
    SaveLeadUseCase
      LeadsRepoImpl       checks the role, builds the lead
        LeadsLocalDsImpl  saves the lead and a queue entry together
LeadSyncCubit        notices the change and starts a sync
  SyncLeadsUseCase
    LeadSyncRepoImpl      sends the queue to the API
```

### Main libraries

| Library | Used for |
| --- | --- |
| `flutter_bloc`, `bloc_concurrency` | state management |
| `dio`, `dio_smart_retry` | API calls and retries |
| `sqflite` | saved leads and the sync queue |
| `flutter_secure_storage` | tokens |
| `go_router` | navigation and the sign-in redirect |
| `get_it` | dependency injection |
| `fpdart` | `Either` results |
| `mocktail`, `bloc_test` | tests |

## Session

`AuthBloc` holds the session for the whole app, and the router follows its
state. At startup the user and role are read from the saved access token without
calling the server, so a rep with no signal still gets in.

| | Tokens | Cached leads | Unsent changes |
| --- | --- | --- | --- |
| Sign out | cleared | cleared | cleared |
| Session expired | cleared | cleared at the next sign-in | kept for the user who made them |

## Token refresh

[`AuthInterceptor`](packages/core_network/lib/src/auth_interceptor.dart) adds
the access token to each request. On a 401 it refreshes the tokens and sends the
request again, once.

- Requests that fail together wait for the same refresh, so one call goes out.
- A request that fails after the others have refreshed uses the new token
  without another call.
- The refresh uses its own Dio client, so it cannot trigger another refresh.

**Assumption:** the brief says to log the user out if the refresh fails. Here
that means the server refused the refresh token (400, 401 or 403). A lost
connection or a 5xx keeps the session, because logging out clears cached data
and would lose changes a rep made offline.

## Offline storage

Leads and the queue of unsent changes are in two SQLite tables, through
`sqflite`. The phone creates each lead's UUID, so sending a create twice cannot
make a duplicate.

**Different from the brief:** it asks for Hive. SQLite was chosen because search
by name and paging become queries instead of loading every lead into memory, and
because a lead and its queued change can be saved in one transaction, so neither
is ever stored without the other.

## Leads and sync

The list is always read from SQLite; the server only fills it. Saved leads show
at once, and online, offline and unsent leads all come from the same query.

A save writes the lead and a queue entry in one transaction, whether or not
there is a network. `LeadSyncCubit` sends the queue, oldest first:

- when the app starts or someone signs in,
- after each save,
- when the network returns,
- on pull-to-refresh.

Each lead has at most one queue entry. Editing an unsent lead again replaces its
entry, so the server gets the latest version once.

| The server's answer | What happens |
| --- | --- |
| Accepted | the entry is removed and the server's lead is saved |
| No connection, timeout or 5xx | the sync stops and the queue is kept |
| 409 | the server's lead replaces the local one, and the user is told |
| Refused (403, 404, 422) | the change is dropped, and the user is told |

**No duplicates:** if the answer to a create is lost, the same UUID is sent
again and the API returns the lead it already has. If the answer to an edit is
lost, the retry gets a 409 with exactly our values, which counts as sent.

### Conflicts: the server wins

An edit carries the version it was based on. If the lead has changed since, the
API answers 409 with its current lead. The app keeps that one, drops the local
edit and names the lead in a message, so the rep can make the edit again.

The other options were worse here:

- **Last write wins** would let a rep's hours-old offline edit undo a manager's
  Won or Lost.
- **Merging field by field** can produce a lead nobody entered, and needs the
  original values stored as well.
- **Asking the user to choose** is the kindest, but needs a compare screen.
  That would be the next step, since the cost of this choice is retyping.

## Roles

The role comes from the access token. `LeadsRepoImpl` checks it on every save:
only a manager can set Won or Lost, and a rep can only edit their own leads. The
form hides what is not allowed, but it uses the same rule and is not what
enforces it. The mock API checks again.

**Assumption:** the brief does not say who can reopen a closed lead. Here only a
manager can, because otherwise a rep could undo a manager's Won or Lost. A rep
can still correct the name, company or phone of a closed lead.

## Bloc or Cubit

- `AuthBloc` and `LeadsBloc` are Blocs: several sources send them events, and
  the order matters. A new search cancels the one before it.
- `LeadFormCubit` and `LeadSyncCubit` are Cubits: they have one or two plain
  actions, so event classes would add nothing.

## Tests

`dart run melos test` runs them all. The main ones:

- Token refresh: requests that fail together share one refresh.
- Sync queue: a real SQLite file and a fake server, covering restarts, lost
  answers, conflicts and edits made during a sync.
- Lead list BLoC, sync cubit, and lead form and list widgets.
- `apps/repalogic/test/offline_sync_test.dart`: the app's own dependencies
  against the mock API, from sign-in to an offline lead reaching the server.

### CI

[GitHub Actions](.github/workflows/ci.yml) analyzes every package and runs all
the tests on every push.

## Known limits

- Sync runs only while the app is open; there is no background job.
- "Offline" follows the phone's network. If the network is up but the server is
  down, the banner appears at the next refresh, and waiting changes are sent
  after the next save, refresh, network change or restart.
- A lead that the server stops returning, for example after it is reassigned,
  stays on the phone until the next sign-in.
- The production API address is a placeholder, and Android release builds use
  the debug key.

## Use of AI (declaration)

I used AI (Claude Code) responsibly, as a development tool.

- **Architecture and design decisions are mine.** This includes the package
  structure, the layers, the BLoC pattern, plain entity classes, and SQLite
  instead of Hive. They follow the conventions of my earlier apps.
- **App code, tests and this README** were written with AI assistance under my
  direction.
- **The mock server** in `apps/mock_api` was made fully using AI. It exists only
  for development and tests, and is not part of the app.

I take responsibility for everything submitted here.
