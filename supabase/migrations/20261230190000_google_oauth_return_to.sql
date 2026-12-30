-- Store the app return URL chosen when Google Calendar OAuth starts.
-- Web keeps https://helloelpis.com/app/. Native apps use the custom scheme.

alter table public.google_oauth_states
  add column if not exists return_to text;
