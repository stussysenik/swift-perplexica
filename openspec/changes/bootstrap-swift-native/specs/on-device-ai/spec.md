# on-device-ai

## ADDED Requirements

### Requirement: Capability-gated on-device AI
The client SHALL use Apple Foundation Models only for lightweight, offline-capable
tasks (chat titles, query refinement, summarizing already-cached content), and
SHALL degrade gracefully to a server call or no-op when on-device models are
unavailable. The retrieval-augmented search answer SHALL always be server-side.

#### Scenario: On-device model available
- **WHEN** Apple Intelligence is available on the device
- **THEN** chat titles and query refinement are generated on-device without a
  network round-trip.

#### Scenario: On-device model unavailable
- **WHEN** Apple Intelligence is unavailable
- **THEN** the feature degrades to a server call or is hidden, with no error and
  no broken UI.

#### Scenario: Answer generation stays server-side
- **WHEN** the user runs a search
- **THEN** the RAG answer is produced by the Phoenix → NIM pipeline, never by the
  on-device model.
