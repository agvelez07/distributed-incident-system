# Distributed Incident System

Incident management system for the Distributed Systems course (Assignment 3).
A Flutter client talks to a Flask REST API over HTTP/JSON. Data is kept in memory on the server.

## Structure

```text
server/   Flask REST API
  app/
    models/         Occurrence, Status, Category, Priority
    repositories/   In-memory storage (dictionary)
    services/       Validation, business rules and locking
    routes/         HTTP endpoints (Blueprint)
client/   Flutter app
```

The server is layered: routes -> service -> repository. The service holds a single `Lock`
that covers every read-validate-write sequence, so concurrent requests cannot break the rules
or create duplicate identifiers.

## Running the server

Requires Python 3.14+.

```text
python -m pip install flask flask-cors
cd server
python -m flask --app app run --debug
```

The API listens on `http://127.0.0.1:5000`.

## Running the client

Requires the Flutter SDK. With the server running:

```text
cd client
flutter pub get
flutter run -d web-server --web-port 5001
```

Then open `http://localhost:5001` in the browser.

## API

| Method | Endpoint | Description | Success | Errors |
|---|---|---|---|---|
| GET | `/occurrences` | List occurrences. Optional filters: `status`, `priority`, `category` | 200 | |
| GET | `/occurrences/summary` | Total and count per status | 200 | |
| GET | `/occurrences/<id>` | Get one occurrence | 200 | 404 |
| POST | `/occurrences` | Create (`title`, `description`, `category`, `priority`) | 201 | 400 |
| PUT | `/occurrences/<id>` | Edit title, description, category, priority | 200 | 400, 404 |
| PATCH | `/occurrences/<id>/status` | Change status (`{"status": "processing"}`) | 200 | 400, 404, 409 |
| PATCH | `/occurrences/<id>/responsible` | Assign responsible (`{"responsible": "Ana"}`) | 200 | 400, 404 |
| DELETE | `/occurrences/<id>` | Delete | 204 | 404 |

Errors are returned as `{"error": "message"}`.

## Business rules

- Categories: `hardware`, `software`, `network`, `accesses`, `others`.
- Priorities: `low`, `medium`, `high`.
- Status flow: `open` -> `processing` -> `completed`; a completed occurrence can be reopened (`completed` -> `open`).
- Any other transition is rejected with 409.
- An occurrence cannot be completed without a responsible (409).
- The server sets the identifier, the initial status (`open`) and the creation date.

## Client features

- List with total and per-status counts, loading indicator and error message with a retry button.
- Filters by status, priority and category (applied by the server).
- Create, edit and delete occurrences; delete asks for confirmation.
- Change status and assign a responsible from the detail screen.
- After every successful operation the list is reloaded from the server; the client keeps no local copy of the data.
- All requests have a 5-second timeout. Timeouts, an unreachable server, error responses and unexpected responses are shown as readable messages.

The server address is a single constant (`baseUrl` in `client/lib/occurrence_service.dart`).
It is `http://127.0.0.1:5000` for Flutter web and desktop. On the Android emulator it must be `http://10.0.2.2:5000`.
