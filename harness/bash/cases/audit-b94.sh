# /dev/tcp/HOST/PORT and /dev/udp/HOST/PORT in redirections (no network: a refused local port, a service name
# that does not resolve; both of bash's messages), and the wait-for-it check scripts use
"$BASH" -c ': > /dev/tcp/127.0.0.1/1; echo "st=$?"
(echo > /dev/tcp/127.0.0.1/1) 2>/dev/null && echo open || echo closed
: < /dev/udp/127.0.0.1/no-such-service-b94; echo "st=$?"
exec 3<>/dev/tcp/127.0.0.1/no-such-service-b94 || echo "exec failed $?"
p=/dev/tcp/127.0.0.1/1; { : >"$p"; } 2>/dev/null; echo "var st=$?"' b94 2>&1
