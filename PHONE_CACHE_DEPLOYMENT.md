# Phone cache deployment and storage decision

## Application behavior

The homescreen no longer encrypts its own contact/message cache and no longer
requires `secret-tool`, Secret Service, an unlocked keyring, or session-D-Bus key
access. `cryptography` and the encryption/key-management implementation have
been removed. Cache saving depends on writable local storage and private Unix
permissions, not on a key service.

Contact and message snapshots are readable JSON under
`$XDG_DATA_HOME/flutter-ics-homescreen` or
`$HOME/.local/share/flutter-ics-homescreen`, with one file per Bluetooth address:
`contacts/aabbccddeeff.json` and `messages/aabbccddeeff.json`.
Directories are mode 0700 and files
mode 0600, including temporary files. Writes remain serialized and atomic, reads
remain size-limited, interrupted writes are cleaned up, and Forget Device removes
that phone's cached data. Phone switching remains isolated. The shared OBEX
state machines and numeric pairing policy are unchanged.

MAP keeps up to 100 newest inbox and 100 newest sent messages regardless of age.
Body downloads have a 30-second sync budget, in addition to connection, listing,
cancellation, and storage time. Refresh continues missing bodies and reuses the
cache. The 1 MiB per-message and 8 MiB combined text limits remain.

These files are **not encrypted by this application**. Permissions restrict
ordinary accounts but do not protect against root, a compromised homescreen user,
or offline reading of unencrypted removable storage. Bluetooth link protection
does not provide protection for these local files. Persistent contact/message
caching remains enabled; this change removes the app-level encryption feature.

## Old cache files

The old combined `contacts.json` format is no longer used. The app does not
import, rewrite, or delete that file or its old `.tmp` copy, including through
Forget Device. Reconnect each phone and sync to populate
`contacts/<normalized-address>.json`. Existing per-phone files remain usable.
Forget Device removes that phone's current per-phone contact and message files.

Remove obsolete combined files manually when no longer needed, particularly
before a vehicle changes users. Preserve a copy first if manual recovery is
required. Encrypted legacy contacts cannot be read without their original key;
the app does not decrypt them or access the old keyring entry.

Encrypted MAP files retain their per-phone names. The existing unsupported-format
check skips them until a successful sync replaces them atomically, or Forget
Device removes that phone's file. No contacts or messages are deleted from the
phone by these local cache operations.

## Context for the board

The specific app-level AES/keyring design was an implementation choice, not a
named requirement of the automotive sources reviewed. This does **not** establish
that plaintext storage meets every production vehicle's obligations.

- ISO/SAE 21434 describes automotive cybersecurity risk management and does not
  mandate a particular technology or implementation. See the
  [official ISO description](https://www.iso.org/standard/70918.html).
- UN R155 requires vehicle risk assessment and proportionate mitigations where
  applicable. Annex 5 M24 addresses confidentiality and integrity of stored
  personal data, including exposure after vehicle-user changes. It does not
  prescribe `secret-tool` or this application's storage architecture. See
  [UN R155](https://eur-lex.europa.eu/eli/reg/2025/5/oj/eng) and
  [paragraph 7.3.4 amendment](https://unece.org/sites/default/files/2025-04/R155am3e.pdf).
- NHTSA's 2022 vehicle cybersecurity guidance is voluntary and risk-based. See
  [the official guidance](https://www.nhtsa.gov/sites/nhtsa.gov/files/2022-09/cybersecurity-best-practices-safety-modern-vehicles-2022-tag.pdf).
- EDPB connected-vehicle guidance recommends privacy/security controls and a
  simple way to erase personal information when vehicles change users. Its
  relevance depends on the deployment and applicable data-protection law. See
  [the adopted guidance](https://www.edpb.europa.eu/documents/guideline/guidelines-012020-on-processing-personal-data-in-the-context-of-connected_en).

The OEM/integrator must establish applicable markets, approvals, contracts and
privacy requirements, assess the actual image/hardware, and assign an owner for
production storage protection. An AGL application patch alone is not vehicle
certification evidence.

## Options to decide

| Option | Benefit | Tradeoff / prerequisite |
| --- | --- | --- |
| Private JSON for development/demo | Simple deployment; no keyring service needed | Personal data remains readable from unencrypted storage; production use needs an explicit risk decision |
| Platform-protected persistent storage | Central ownership across applications and temporary files | Integrator must provide and validate encryption, protected keys/unlocking, backups, and erase policy; disk encryption alone does not stop a compromised running account |
| Application-level encryption | Can protect copied cache files separately from the filesystem | Requires a supported platform key service, lifecycle/recovery design, and failure handling; the removed implementation was not validated on the Pi |
| No persistent personal-data cache | Reduces retained data and offline exposure | Contacts/messages must be fetched again after restart; still needs protected temporary-file handling |

Suggested decision: remove the unvalidated application-keyring dependency from
the current development patch, retain permission/isolation/deletion safeguards,
and assign the production storage design to the OEM/platform security owner.
Do not interpret that decision as approval of unencrypted production storage.
Decide retention duration (a count cap is not age-based expiry), use of real data
in demos, whole-vehicle reset/user-change erase, and backup/diagnostic handling.

## Target checks

1. With no `secret-tool` or keyring service, sync, restart, and verify cached
   contacts/messages reload without the former secure-storage error.
2. Check directory/file permissions, recovery after interrupted writes, and
   removal of temporary files. Exercise full-disk and unwritable-directory errors.
3. Forget Phone A and confirm its readable contacts/messages are removed while
   Phone B's readable cache remains. Check that obsolete combined files are handled by the manual cleanup procedure.
4. Confirm the chosen platform protection covers the cache location, OBEX runtime
   files, swap, diagnostic exports and backups. Test the required user-change erase
   procedure and key lifecycle on the production image.
