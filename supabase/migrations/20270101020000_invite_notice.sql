-- Invite links (the game server): "your friend waits in the room of your
-- link" is one more kind of notification. The server adds it with the
-- service key; players cannot.
alter table public.notices drop constraint notices_kind_check;
alter table public.notices add constraint notices_kind_check check (kind in (
  'friend_asked', 'friend_accepted',
  'match_asked', 'match_accepted', 'match_cancelled', 'match_soon', 'match_now',
  'sponsor_waiting', 'sponsor_approved', 'sponsor_refused', 'invite_here'));
