#!/usr/bin/env bash
set -euo pipefail
repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_dir"

# Resolve the locked dependencies with `flutter pub get` before running this gate.
flutter analyze --no-pub \
  lib/main.dart \
  lib/data/data_providers/bluetooth_notifier.dart \
  lib/data/data_providers/message_notifier.dart \
  lib/data/data_providers/phone_data_notifier.dart \
  lib/data/data_providers/storage_client.dart \
  lib/data/models/message_models.dart \
  lib/data/services/bmessage_codec.dart \
  lib/data/services/contact_store.dart \
  lib/data/services/encrypted_phone_cache.dart \
  lib/data/services/map_obex_backend.dart \
  lib/data/services/message_store.dart \
  lib/data/services/obex_backend.dart \
  lib/data/services/obex_session.dart \
  lib/data/services/obex_transfer.dart \
  lib/data/services/phone_data_limits.dart \
  lib/data/services/phone_parsers.dart \
  lib/presentation/common_widget/agl_text_keyboard.dart \
  lib/presentation/screens/calls/calls.dart \
  lib/presentation/screens/home/home.dart \
  lib/presentation/screens/messages/messages.dart \
  lib/presentation/screens/settings/settings_screens/bluetooth/widgets/bluetooth_pairing_request.dart \
  test
flutter test --no-pub
