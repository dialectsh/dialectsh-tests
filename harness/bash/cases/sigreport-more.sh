# reports of killed commands: in a ( ) at the line it ends on; a pipeline's at the frame line; a job killed while
# wait waits for it (not TERM/INT, not one that ended before), with pids made N
{
{ (/bin/sh -c 'kill -USR1 $$'; :)
  (:
   /bin/sh -c 'kill -USR1 $$'; :)
  ( /bin/sh -c 'kill -USR1 $$' )
  f() { /bin/sh -c 'kill -USR1 $$'; :; }
  (f)
  /bin/sh -c 'kill -USR1 $$' | cat
  : | /bin/sh -c 'kill -USR1 $$'
}
(
  /bin/sh -c 'kill -USR1 $$'
  :
)
sleep 5 & kill -USR1 $!; wait
sleep 5 & kill -TERM $!; wait
sleep 5 & kill -USR1 $!; wait $!
sleep 5 & kill -USR1 $!; sleep 0.3; wait
(sleep 5; :) & kill -USR1 $!; wait
sleep 5 & kill -SEGV $!; wait -n
} 2> errs
sed 's/\(line [0-9]*: \)[0-9]\{5,\}/\1N/; s/^\( *\)[0-9]\{5,\}/\1N/' errs; rm errs
