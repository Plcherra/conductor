class LocalKeys {
  const LocalKeys._();

  static const profile = "conductor.profile.v1";
  static const conversations = "conductor.conversations.v1";
  static const serviceSessions = "conductor.service_sessions.v1";
  static const linkedAccounts = "conductor.linked_accounts.v1";
  static const linkedAccountsPending = "conductor.linked_accounts.pending.v1";
  static const formPrep = "conductor.rmv.formprep.v1";
  static const language = "conductor.language.v1";
  static const pendingConfirmEmail = "conductor.pending_confirm_email.v1";
  static const pendingPasswordRecovery = "conductor.pending_password_recovery.v1";

  static const userScoped = [
    profile,
    conversations,
    serviceSessions,
    linkedAccounts,
    linkedAccountsPending,
    formPrep,
  ];
}
