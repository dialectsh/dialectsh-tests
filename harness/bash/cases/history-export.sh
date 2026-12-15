# A failed export preserves the link. Creating its target later also preserves it.
unset HISTTIMEFORMAT
history -s 'echo ok'
ln -s backup/commands archive
history -w archive 2>/dev/null
echo "write=$?"
readlink archive
mkdir backup
history -w archive
readlink archive
cat backup/commands
history -w archive
readlink archive

# The waiting reader needs a writer, and the FIFO stays in place.
mkfifo queue
/usr/bin/cat <queue >received &
reader=$!
history -w queue && wait "$reader"
[[ -p queue ]] && cat received

# An import changes the tail selected by the count of new entries.
history -c
echo 'echo imported' >saved
history -s 'echo local'
history -r saved
history -a saved
cat saved
