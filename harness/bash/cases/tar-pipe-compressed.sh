# a compressed archive on a pipe without -z/-j/-J/--zstd: refused with the decompression option to use, status 2 (GNU tar)
printf 'hi\n' > f; tar -cf plain.tar f
# (only the compressors the host has: without one, tar reads an empty pipe, which is not what is compared here)
for z in "gzip -c" "bzip2 -c" "xz -c" "zstd -qc"; do command -v "${z%% *}" >/dev/null || continue; $z < plain.tar | tar -tf -; echo "rc=$?"; done
gzip -c < plain.tar | tar -tzf -; echo "rc=$?"
cat plain.tar | tar -tf -; echo "rc=$?"
rm -f plain.tar f
