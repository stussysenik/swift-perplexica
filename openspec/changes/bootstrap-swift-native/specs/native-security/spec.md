# native-security

## ADDED Requirements

### Requirement: Signed bearer-token authentication
The client SHALL authenticate to the Phoenix hub using a short-lived signed
bearer token (issued by Phoenix via `Phoenix.Token`, HMAC-SHA256), refreshed via
a rotating refresh token. The client SHALL NOT use cookies.

#### Scenario: Token issued on login
- **WHEN** a user completes Sign in with Apple or GitHub OAuth
- **THEN** Phoenix returns a signed access token with a TTL ≤ 15 minutes
- **AND** a rotating refresh token.

#### Scenario: Token refreshed before expiry
- **WHEN** the access token nears expiry
- **THEN** the client exchanges the refresh token for a new access token without
  user interaction.

### Requirement: Keychain-only credential storage
Tokens SHALL be stored only in the Keychain with accessibility
`kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`, never in `UserDefaults` or
the app bundle, and SHALL be cleared on sign-out.

#### Scenario: Sign-out clears credentials
- **WHEN** the user signs out
- **THEN** all tokens are removed from the Keychain.

### Requirement: Sign in with Apple identity verification
The backend SHALL verify the Apple identity token's signature against Apple's
JWKS and validate `iss`, `aud`, `exp`, and the request nonce before establishing
a session.

#### Scenario: Replayed token rejected
- **WHEN** an identity token is presented whose nonce does not match the hashed
  nonce from the auth request
- **THEN** authentication is rejected.

### Requirement: Enforced App Transport Security
The app SHALL enforce ATS with no `Info.plist` exceptions; all traffic is TLS.

#### Scenario: Cleartext blocked
- **WHEN** any request would use cleartext HTTP
- **THEN** the OS blocks it (no ATS exception exists to permit it).
