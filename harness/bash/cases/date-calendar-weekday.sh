# SPDX-License-Identifier: MIT
# GNU date ignores weekday items when a calendar date was supplied, including
# next/last/this; calendar and elapsed-time relative items still apply.
export TZ=UTC LC_ALL=C
for base in '2026-03-27' '2026/03/27' 'Mar 27 2026' \
  '27 Mar 2026' '2026-03-27 12:34:56' '2026-03-27T12:34:56Z'; do
  for wd in 'next monday' monday 'last friday' 'next friday' 'this sunday'; do
    date -d "$base $wd" '+%F %T %A %Z'
  done
done
for d in '20260327 next monday' '20260327 last friday' \
  '2026-03-27 2 days next monday' '2026-03-27 monday 2 days' \
  '2026-03-27 last friday 2 hours' '2026-03-27 next monday 1 month' \
  '2026-03-27 23:30 UTC monday 2 hours'; do
  date -d "$d" '+%F %T %A %Z'
done
