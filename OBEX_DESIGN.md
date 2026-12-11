# OBEX design: one connection owner, one runner per transfer

MAP and PBAP follow the same transport rules. Their message/phonebook commands,
cache formats, and UI remain separate. There is no general workflow framework or
additional state-management dependency.

## Responsibilities

| Component | Owns | Does not own |
| --- | --- | --- |
| `ObexTransport` | The common session/event/transfer contract | Profile-specific commands |
| `NativeObexSession` | Native client/session lifetime and connection transitions | Cache or UI state |
| `NativeObexBackend`, `NativeMapObexBackend` | Thin PBAP/MAP adapters | Separate connection implementations |
| `ObexTransfer` | One operation's subscription, path, progress, deadlines, cancellation | Other sessions or a session-wide transfer registry |
| `PhoneDataNotifier`, `MessageNotifier` | Selected-phone requests, command ordering, caches, UI projection | Native connection acquisition or transfer polling |

`NativeObexSession` uses the **Template Method** pattern: the shared base owns
connection handling and cleanup, while each adapter supplies profile operations.
`ObexTransfer` is a **single-use state machine**, shared by both adapters' callers.
The existing Riverpod notifiers remain the application coordinators.

## Connection states

| Current state | Action/result | Next state |
| --- | --- | --- |
| Disconnected, failed, or connected | Open/reconnect requested | Connecting |
| Connecting | Client and profile session acquired for the current request | Connected |
| Connecting | Current acquisition fails or times out | Failed |
| Any | Close requested | Disconnecting |
| Disconnecting | Owned resources released for the current request | Disconnected |
| Connecting/disconnecting | Newer request supersedes this request | Newer request owns the visible state |

Each request gets an increasing identifier. This is cancellation identity, not a
second connection state. Native resource mutations run in one queue. An obsolete
attempt releases only its local resources and cannot close a newer connection.
Profile commands are available only in Connected. Close is idempotent. Acquisition
has a shared 15-second budget; cleanup calls are bounded separately. A native
resource arriving after timeout is discarded rather than published.

## Transfer states

| Current state | Event | Next state |
| --- | --- | --- |
| Idle | Run once | Starting |
| Starting | Native method returns the operation's transfer path | Active |
| Starting/active | Size violation, stream error, failed native call | Failed |
| Starting/active | Request replaced or remote cancellation | Cancelled |
| Starting/active | Start, inactivity, absolute, or caller budget expires | Timed out |
| Active | Matching completion evidence within limits | Completed |
| Any terminal state | Late progress/property update | No state change |

Completed, Failed, Cancelled, and Timed out are terminal. A runner cannot be
reused. Every exit stops the clock, detaches its subscription, and clears its
observations. An unfinished known transfer is cancelled only while its request
still owns the connection; otherwise the session owner closes it. A method reply
arriving after timeout is cancelled and invokes abandoned-file cleanup.

Subscribe **before** starting a native operation: completion can arrive before
the method reply, and obexd can remove the transfer before a poll returns. Before
the reply, observations are limited to the owned session. After the reply, only
the exact returned transfer path matters. Terminal status cannot regress, while
size/transferred byte counts always merge upwards. A completion event never
bypasses the byte limit.

PBAP and MAP both use a 30-second start limit, 30-second inactivity limit, and
bounded polling. PBAP allows five minutes overall for a progressing phonebook;
MAP allows 90 seconds for an individual operation. MAP body synchronization also
supplies its existing 30-second sync budget. Monotonic elapsed time controls
transfer deadlines so wall-clock adjustments cannot extend an active transfer.

## Runtime variables and ownership

| Owner | Variables | Purpose/lifetime |
| --- | --- | --- |
| Native session | `profile`, `_connect`, `connectionTimeout` | Immutable protocol and acquisition policy |
| Native session | `_phase` | Sole native connection state |
| Native session | `_requestId`, `_pending` | Invalidate stale attempts; serialize resource mutations |
| Native session | `_client`, `_session` | Published connected resources; detached before release |
| Open attempt | `ownedClient`, `ownedSession` | Unpublished resources released on any unsuccessful exit |
| Transfer | `backend`, `isCurrent` | Fixed connection and request-ownership check |
| Transfer | Limits, `deadline`, `onAbandoned` | Explicit profile/caller policy and late-file cleanup |
| Transfer | `_phase`, `_path` | Sole operation state and native identity |
| Transfer | `_observations` | Session-filtered evidence while starting, then exact-path evidence; cleared on exit |
| Transfer | `_elapsed`, `_maximum`, `_lastProgressAt`, `_transferred` | Monotonic absolute/inactivity tracking and increasing progress |
| Transfer | `_streamError` | Deferred stream failure consumed by the running operation |
| Notifier | `_backend`, `_transferDirectory`, `_events` | One selected phone's service resources |
| Notifier | `_requestGeneration`, `_requestedAddress`, `_disposed` | Reject late work after a phone switch, disconnect, or provider disposal |
| Notifier | `_connectionQueue`, `_operationQueue` | Order lifecycle work and commands independently |
| Notifier | `_nextTransferId` | Unique filenames; late cleanup cannot delete a newer operation's file |
| MAP notifier | `_refreshTimer`, `_refreshPending`, `_operationRunning` | Coalesce remote changes into a refresh after current work |
| MAP notifier | `_remotePaths` | Authorize commands only against handles listed in the current session |
| MAP notifier | `bodySyncBudget` | Bound missing-body synchronization, independent of send operations |
| PBAP notifier | `_cachedPhonebook` | Revision/listing/source used to avoid unnecessary downloads |

Protocol commands, UI loading flags, caches, and selected-phone ownership are
application concerns. They are not extra states inside the transport machine.
Keep connection/transfer state out of widgets; widgets consume the notifiers'
existing UI states. Both profiles use unique transfer targets, bounded reads,
private temporary directories, and finally/abandoned cleanup. Process-crash
protection still requires protected runtime storage on the target image.

## Regression checks

`scripts/check-phone-data.sh` analyzes the OBEX services/notifiers and runs the
whole test suite. Dedicated session/transfer tests cover both profile targets,
stale acquisition, close/reopen, late resources, terminal event ordering, foreign
transfers, byte limits, inactivity versus overall deadlines, and abandoned cleanup.
Existing integration tests retain phone switching, sync budgets, caching,
notification refreshes, send behavior, and temporary-file isolation.
