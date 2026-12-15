# a pid beyond what an int holds is refused, never cut to its low bits (4294967296 is not 0)
kill -0 4294967296; echo "st=$?"
kill -0 -4294967296; echo "st=$?"
kill -0 99999999999999999999; echo "st=$?"
kill -0 $$; echo "st=$?"
echo hi >&4294967298; echo "st=$?"
