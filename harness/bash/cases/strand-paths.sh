# A link to stdout follows the worker's redirection.
ln -s /dev/stdout log
ln -s log alias
echo original >parent
exec 8>&1 >>parent
(exec >worker; echo child >alias)
exec >&8 8>&-
cat parent worker

mkdir build
echo original >result
echo pending >build/result
(cd build && echo done >/proc/self/cwd/result)
cat result build/result

# A descriptor path opens a new file description. The old offset stays at zero.
echo old >journal
exec 3<>journal
(echo new >>/dev/fd/3)
read -r first <&3
echo "$first"
cat journal
echo piped | (cat /dev/fd/0)

# A directory link, a closed descriptor and a glob in the worker's directory.
ln -s /proc/self/fd fds
(exec 3>&-; { echo wrong >fds/3; } 2>/dev/null || echo closed)
(exec 3>other; echo ok >>fds/3; echo again >>/proc/self/fd/3)
cat journal other
(cd build && touch localfile && echo /proc/self/cwd/local*)

# The worker reopens the same descriptor number on a different directory.
exec 3<.
echo keep >data
echo scratch >build/data
(cd build && exec 3<. && rm /dev/fd/3/data)
cat data
test ! -e build/data && echo removed

ln -s /dev/fd/3 build/output
(cd build && exec 3<. && cd output && test -e localfile && echo written >result)
cat result build/result

# Both the temporary name and the destination belong to the editing strand.
echo root-initial >config
echo build-initial >build/config
(cd build && sed -i s/initial/final/ /proc/self/cwd/config)
cat config build/config

# A link at the end of the path is the entry being moved or removed.
ln -s /proc/self/cwd/config build/link
(cd build && mv /proc/self/cwd/link renamed && test -L renamed && rm renamed)
cat build/config

# Canonical paths follow the worker's descriptor, including through a link.
echo previous >main.log
exec 3>>main.log
ln -s /proc/self build/self
{
  cd build
  exec 3>>job.log
  log=$(readlink -f /dev/fd/3)
  echo start >"$log"
  realpath /dev/fd/3 self/fd/3 /proc/self/cwd/config
  readlink self
  realpath -s /dev/fd/3
} | cat &
wait "$!"
cat main.log build/job.log

# Both hard-link parents belong to the worker. A final symlink stays a link.
exec 3<.
(cd build && exec 3<. &&
  ln /dev/fd/3/config active && echo changed >active &&
  ln /dev/fd/3/self /proc/self/cwd/copy)
cat config build/config
test build/active -ef build/config && echo linked
readlink build/copy

# Metadata, directory creation and every step of forced link replacement.
umask 077
exec 3>private
ln -s old build/latest
mkdir extra
{
  cd build
  exec 3>public
  chmod 644 /dev/fd/3
  touch -d @100000 /dev/fd/3
  mkdir /proc/self/cwd/out
  mkdir self/cwd/extra
  ln -sf public /proc/self/cwd/latest
  echo "ln=$?"
} | cat &
wait "$!"
stat -c '%n %a' private build/public
stat -c %Y build/public
[[ private -nt build/public ]] && echo older=public
test -d build/out && echo created
test -d build/extra && echo indirect
readlink build/latest
