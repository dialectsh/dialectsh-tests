# the first block of an archive on a pipe that arrives in several reads is still read as one header (GNU tar)
printf 'hello\n' > f; tar -cf a.tar f
(head -c 100 a.tar; sleep .1; tail -c +101 a.tar) | tar -tf -; echo "rc=$?"
(head -c 1 a.tar; sleep .1; head -c 300 a.tar | tail -c +2; sleep .1; tail -c +301 a.tar) | tar -xOf -; echo "rc=$?"
# shorter than a block: still no archive
head -c 300 a.tar | tar -tf - 2>/dev/null; echo "rc=$?"
# with -z the split stream goes whole to the decompressor
if command -v gzip >/dev/null; then
  gzip -c a.tar > a.tgz
  (head -c 1 a.tgz; sleep .1; tail -c +2 a.tgz) | tar -tzf -; echo "rc=$?"
  tar -tf a.tgz; echo "rc=$?"
fi
rm -f a.tar a.tgz f
