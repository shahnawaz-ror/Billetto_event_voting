# Billetto Event Voting

This application fetches events from Billetto, stores them in PostgreSQL, and allows authenticated users to vote on events. Voting is recorded through Rails Event Store and projected into a read model for fast listing.

## Tech Stack

- Ruby on Rails 8
- PostgreSQL
- Rails Event Store
- Clerk JWT verification support
- Minitest and RSpec

## Running Locally

1. Install dependencies:

```bash
bundle install
```

2. Set environment variables:

```bash
export BILLETTO_ACCESS_KEY_ID=your_access_key_id
export BILLETTO_ACCESS_KEY_SECRET=your_access_key_secret
export BILLETTO_API_ENDPOINT=https://billetto.co.uk/api/v3/events
export CLERK_JWKS_URL=your_clerk_jwks_url
export APP_LOGIN_ID=admin
export APP_LOGIN_PASSWORD=Pass@1234
```

3. Prepare the database:

```bash
bin/rails db:prepare
```

4. Start the app:

```bash
bin/rails server
```

Open `http://127.0.0.1:3000`.

## Authentication

- Login page is the first screen.
- Login is required for event listing, sync, and voting.
- Default local credentials:
  - Login ID: `admin`
  - Password: `Pass@1234`

## Billetto Sync

- Sync endpoint: `POST /events/sync`
- Sync button is available on the events page after login.
- Events are upserted by `external_id`.
- On sync failure, no flash message is shown; errors are logged.

## Voting

- `POST /events/:id/upvote`
- `POST /events/:id/downvote`
- Votes are published as:
  - `Voting::EventUpvoted`
  - `Voting::EventDownvoted`
- Vote totals are read from `VoteCount`.

## Tests

```bash
bin/rails test
bundle exec rspec
```
# Billetto_event_voting
