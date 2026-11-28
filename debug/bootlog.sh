#!/system/bin/sh
# Debug builds: save the boot logs to /metadata/bootlog, which recovery can
# read even when /data never gets decrypted. Every 5 s for 10 minutes; the
# previous boot's logs move to bootlog/prev first.
D=/metadata/bootlog
mkdir -p $D
rm -rf $D/prev
mkdir -p $D/prev
mv $D/*.txt $D/prev/ 2>/dev/null
n=0
while [ $n -lt 120 ]; do
    dmesg > $D/dmesg.txt
    logcat -b all -d > $D/logcat.txt
    getprop > $D/props.txt
    n=$((n + 1))
    sleep 5
done
