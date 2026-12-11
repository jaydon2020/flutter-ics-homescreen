# Encrypted phone cache deployment

PBAP contacts and MAP message snapshots use AES-256-GCM with random nonces and
authenticated cache/phone identity. Encryption runs outside the UI isolate.
Directories remain mode 0700; files remain mode 0600 and are replaced atomically.
The existing `.json` names now contain an encrypted envelope, not readable JSON.

MAP snapshots keep the newest 100 inbox and 100 sent messages regardless of age.
Each sync gives body downloads a 30-second budget, in addition to connection,
listing, cancellation, and storage time. Refresh resumes missing bodies, reusing
those already cached. Existing 1 MiB per-message and 8 MiB combined text limits
still apply. Older messages outside this window remain on the phone.

## Required on the AGL target

Provide `secret-tool` (libsecret tools) and a Secret Service implementation on the
**homescreen user's session D-Bus**. Configure its collection to protect secrets
at rest, using a protected login secret or hardware-backed deployment mechanism.
An empty-password/unprotected keyring is not sufficient for production. This
repository does not provision or verify that system policy. Do not put the
cache encryption key in the app, environment, command arguments, or a file next
to the caches. The application sends a new random key through stdin to the key
service and verifies that it can retrieve it before writing encrypted data.

If the service is missing, locked, fails, or takes longer than 10 seconds per
operation, the app does not fall back to plaintext. Live contacts/messages can
still load from the phone; persistent saving reports an error. Failed key requests are retried after a
30-second cooldown to avoid repeated unlock prompts during synchronization. Cached ciphertext
is preserved if its key is unavailable. A missing key is not replaced when
existing encrypted snapshots are present. Unlock/restore the original keyring;
if the key is permanently lost, clear the encrypted caches and sync again.

## Upgrade and target validation

At store startup, legacy plaintext caches for every phone are migrated before
use; interrupted temporary snapshots are removed. **If secure migration fails,
legacy plaintext caches are deleted** and must be downloaded again. This does
not delete contacts or messages from the phone. Old filesystem blocks, backups,
and snapshots require the vehicle's encrypted storage and data-retention policy;
file deletion cannot securely erase flash media. Protect swap and diagnostic
captures as well. Transient OBEX transfer files are outside the persistent cache
format and also require protected runtime storage on the image.

Before release on the Pi:

1. Run as the actual homescreen user with the configured Secret Service. Sync
   both phones, restart the app, and confirm cached names/bodies reload without
   requiring a fresh transfer. Do not print keys or message contents in logs.
2. Inspect cache files offline: contact names, numbers, vCards, and message
   bodies must not be readable. Verify permissions and absence of `.tmp` files.
3. Start with the key service unavailable/locked. Confirm live phone functions
   remain usable, saving reports an error, and no plaintext cache appears.
4. Try ciphertext corruption, another phone's snapshot, and a wrong key: reject
   them, preserve existing ciphertext, and recover via a fresh sync.
5. Forget Phone A. Verify its contacts/messages disappear while Phone B's cache
   remains usable. Exercise upgrades from plaintext with the keyring available
   and unavailable, including unselected phones.

Automated coverage uses injected test keys and does not certify the target's
keyring policy, Bluetooth stack, filesystem encryption, or physical security.
