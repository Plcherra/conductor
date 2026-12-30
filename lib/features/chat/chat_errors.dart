import "../../l10n/strings.dart";

String chatErrorText(String error, String language) {
  final l10n = l10nFor(language);
  switch (error) {
    case "rate_limited":
      return l10n.chatRateLimited;
    case "message_too_long":
    case "too_long":
      return l10n.chatTooLong;
    case "chat_unavailable":
      return l10n.chatUnavailable;
    case "duplicate_message":
      return l10n.chatDuplicate;
    case "unauthorized":
      return l10n.chatUnauthorized;
    case "failed":
    case "chat_failed":
    case "empty_message":
    case "invalid_message":
    case "method_not_allowed":
      return l10n.errorRetry;
    default:
      return l10n.errorRetry;
  }
}
