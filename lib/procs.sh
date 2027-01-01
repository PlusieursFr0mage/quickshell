#!/bin/sh
# Mesures brutes pour le moniteur, lues dans /proc comme le fait htop. Processes.qml calcule les pourcentages.
# Une section par ligne « @nom ». Un argument « fixe » ajoute ce qui ne change pas
[ "$1" = fixe ] && printf '@fixe\n%s %s %s\n' "$(getconf CLK_TCK)" "$(getconf PAGESIZE)" "$(id -un)"
printf '@soi\n%s\n@uptime\n' "$$"
cat /proc/uptime
printf '@load\n'
cat /proc/loadavg
printf '@cpu\n'
grep '^cpu' /proc/stat
printf '@mem\n'
grep -E '^(MemTotal|MemFree|Buffers|Cached|SReclaimable|Shmem|SwapTotal|SwapFree|SwapCached):' /proc/meminfo
printf '@ps\n'
ps -ww -eo pid=,ppid=,nlwp=,user:32=,comm:15=,args=
printf '@stat\n'
grep -sH '' /proc/[0-9]*/stat
printf '@statm\n'
grep -sH '' /proc/[0-9]*/statm
exit 0
