# native-security

## ADDED Requirements

### Requirement: Native authentication via Apple and GitHub
The client SHALL authenticate with the backend using Sign in with Apple and GitHub OAuth
through `ASWebAuthenticationSession` (PKCE), exchanging the verified identity for a
backend-issued bearer token. This depends on the backend exposing native token auth
(`add-native-client-auth` in the `Perplexica` repo).

#### Scenario: Sign in with Apple yields a backend bearer
- **WHEN** the user signs in with Apple
- **THEN** the client obtains the bearer from the backend native-token endpoint
- **AND** authenticated requests and the search socket use that bearer.

#### Scenario: GitHub OAuth yields a backend bearer
- **WHEN** the user signs in with GitHub via `ASWebAuthenticationSession` (PKCE)
- **THEN** the verified identity is exchanged for the backend bearer
- **AND** the client is authorized identically to the Apple path.

#### Scenario: Expired bearer triggers refresh or re-auth
- **WHEN** a request returns 401 / the bearer is near expiry
- **THEN** the client refreshes via the backend refresh endpoint where possible
- **AND** otherwise surfaces re-authentication without losing in-progress UI state.

### Requirement: Bearer stored only in the Keychain
The client SHALL store the bearer (and refresh token) in the Keychain with
`AfterFirstUnlockThisDeviceOnly` accessibility, never in `UserDefaults` or the app bundle,
and SHALL clear it on sign-out.

#### Scenario: Token persists securely across launches
- **WHEN** a token is issued
- **THEN** it is written to the Keychain with device-only, after-first-unlock accessibility
- **AND** it is never written to `UserDefaults`, a file, or the bundle.

#### Scenario: Sign-out clears credentials
- **WHEN** the user signs out
- **THEN** the bearer and refresh token are removed from the Keychain
- **AND** subsequent requests are unauthenticated until the user signs in again.
