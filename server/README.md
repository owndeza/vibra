# Pulse server

Requires Node.js 22 or newer.

```sh
npm ci --omit=dev
npm start
```

The service listens on `0.0.0.0:3000`. The default local session token is
`pulse-local`; override it with the `PULSE_SESSION_TOKEN` environment variable.
