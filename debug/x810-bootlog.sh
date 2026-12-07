#!/system/bin/sh
# DEBUG TEMPORAL: registro de arranque persistente para bring-up del X810.
# Guarda logcat, kmsg y fotos de estado en /cache/x810-bootlog/boot-N (ext4 sin
# cifrar, legible desde OrangeFox). Si el arranque no termina en $LIMIT s, se
# reinicia a recovery para poder recoger los logs sin intervención.
# Desactivar el reinicio: crear /cache/x810-bootlog/noreboot
LIMIT=300
B=/cache/x810-bootlog
mkdir -p $B || exit 1
n=$(cat $B/counter 2>/dev/null); n=$(( ${n:-0} + 1 )); echo $n > $B/counter
D=$B/boot-$n; mkdir -p $D
# conservar solo los 6 últimos
for old in $(ls -d $B/boot-* 2>/dev/null | sed 's/.*boot-//'); do [ $((n - old)) -ge 6 ] && rm -rf $B/boot-$old; done
log() { echo "$(cat /proc/uptime | cut -d' ' -f1) $*" >> $D/events.txt; }
log "inicio bootlog n=$n"
cat /proc/cmdline > $D/cmdline.txt; cat /proc/bootconfig > $D/bootconfig.txt 2>/dev/null
getenforce > $D/selinux.txt 2>&1
dmesg -w > $D/kmsg.txt 2>&1 &
( until logcat -b all -d >/dev/null 2>&1; do sleep 1; done
  log "logd listo"
  logcat -b all -v threadtime > $D/logcat.txt 2>&1 ) &
t=0
while true; do
  bc=$(getprop sys.boot_completed)
  {
    echo "==== t=$t up=$(cut -d' ' -f1 /proc/uptime) boot_completed=$bc"
    getprop | grep -E "init.svc\.|sys.usb|vold.|ro.crypto|bootanim|sys.boot"
    ps -A -o PID,PPID,STAT,TIME,NAME | grep -vE " \[|kworker"
  } >> $D/status.txt 2>&1
  if [ "$bc" = 1 ] && [ ! -e $D/.done ]; then
    log "boot_completed"; getprop > $D/props-completed.txt; touch $D/.done
  fi
  # el servicio no debe salir: init mataría logcat y dmesg (mismo grupo de procesos)
  if [ $t -ge 1800 ]; then log "30 min: paro las fotos de estado, sigo registrando"; sync; while true; do sleep 600; sync; done; fi
  if [ ! -e $D/.done ] && [ $t -ge $LIMIT ]; then
    log "limite ${LIMIT}s sin boot_completed"
    getprop > $D/props-final.txt
    ps -AT -o PID,TID,STAT,WCHAN,NAME > $D/threads-final.txt 2>&1
    for p in $(pidof system_server surfaceflinger servicemanager hwservicemanager vold keystore2 zygote64 hermesd 2>/dev/null); do
      echo "== $p $(cat /proc/$p/cmdline | tr '\0' ' ')"; cat /proc/$p/wchan; echo; cat /proc/$p/stack 2>/dev/null
    done > $D/stacks-final.txt 2>&1
    dmesg > $D/dmesg-final.txt 2>&1
    sleep 3; sync
    if [ -e $B/noreboot ]; then
      log "noreboot presente, no reinicio"; touch $D/.done
    else
      log "reboot recovery"; sync
      setprop sys.powerctl reboot,recovery
      sleep 60
    fi
  fi
  sz=$(stat -c %s $D/logcat.txt 2>/dev/null); if [ "${sz:-0}" -gt 157286400 ] && [ ! -e $D/.logfull ]; then
    touch $D/.logfull; log "logcat.txt > 150 MB, paro logcat"; pkill -f "logcat -b all"
  fi
  sync; sleep 15; t=$((t+15))
done
