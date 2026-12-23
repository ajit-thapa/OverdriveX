# Car and phone contract, version 1

Every Overdrive app talks to the car through this contract. `openapi.yaml` is
the definition and `examples/` holds the messages. The car app, the phone app
and the simulated car are all tested against the same example files.

Version 1 covers pairing and status, including the car's location. Live video,
clips, destinations and alerts are added in the build steps that implement
them, so that nothing here is untested.

## Connection

The car serves HTTPS with a certificate it creates itself. A phone trusts that
certificate only if its SHA-256 fingerprint matches the one in the pairing
link. There is no plain HTTP.

## Pairing

1. The car shows a pairing link, later as a QR code:

   ```
   overdrivex://pair?v=1&host=192.168.1.20&port=8443&code=7KQ2M9XA&fp=<64 hex digits>
   ```

2. The phone connects, checks the fingerprint, and sends the code to
   `POST /v1/pair`.
3. The car replies with a token. The phone sends it as
   `Authorization: Bearer <token>` on every later request.

A code works once. After five wrong codes the car refuses all codes until it
shows a new link.

## Rules

- A value the car cannot read is `null`, or `unknown` for `power`. It is never
  guessed or replaced with zero.
- Times are UTC in ISO 8601 form.
- A reader ignores fields it does not know and treats unknown `power` and
  `recording` values as `unknown` and `unavailable`.
- Version 1 has no command that controls the car.
