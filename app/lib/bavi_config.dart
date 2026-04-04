/// Compile-time constants for Bavi privacy-hardened mode.
///
/// Build with:
///   flutter build ipa \
///     --dart-define=BAVI_LOCAL_MODE=true \
///     --dart-define=WEBHOOK_SECRET=<secret> \
///     --dart-define=WEBHOOK_URL=https://omi-webhook.bavlio.com
const bool baviLocalMode = bool.fromEnvironment('BAVI_LOCAL_MODE', defaultValue: false);
const String baviWebhookSecret = String.fromEnvironment('WEBHOOK_SECRET', defaultValue: '');
const String baviWebhookUrl = String.fromEnvironment('WEBHOOK_URL', defaultValue: 'https://omi-webhook.bavlio.com');
