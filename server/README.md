# Shoply API

```sh
cd server
cp .env.example .env
npm install
npm start
```

The API listens on `PORT` (3000 by default). SQLite is initialized from `schema.sql`. Reports store hashes rather than raw report text or values.

## Optional external lookups

External lookup flags default off. Set a matching enabled flag and key only when using a provider:

- Google Safe Browsing: `GOOGLE_SAFE_BROWSING_ENABLED=true`, `GOOGLE_SAFE_BROWSING_API_KEY=...`
- RDAP/WHOIS: `RDAP_ENABLED=true`
- Number intelligence: `PHONE_INTELLIGENCE_ENABLED=true`, `PHONE_INTELLIGENCE_PROVIDER=...`, `PHONE_INTELLIGENCE_API_KEY=...`

Provider requests should use short (3-second) timeouts and a 24-hour cache. The app/API remain fully functional when keys are absent or a provider fails.

## Call screening limitation

Android call-screening/CallScreeningService integration is optional and requires an Android manifest role declaration plus Play policy approval for a release call screening app. iOS cannot use Android CallScreeningService and requires platform-supported call-directory/caller-identification extensions with separate Apple entitlements and review.
