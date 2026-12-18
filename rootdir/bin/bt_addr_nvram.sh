#!/vendor/bin/sh
# Bluetooth address of the A3-A40, read from the MediaTek nvram partition.
# The binregion has a file table (path, then offset/size from 0x20000);
# the BT_Addr record starts with the 6-byte address.
NVRAM=/dev/block/platform/soc/11230000.mmc/by-name/nvram
OUT=/data/vendor/bluedroid/macbt

addr=$(dd if=$NVRAM bs=1 skip=$((0x20036)) count=6 2>/dev/null | od -An -tx1 | tr -s ' ' | sed 's/^ //; s/ $//; s/ /:/g')
case "$addr" in
    ""|00:00:00:00:00:00|ff:ff:ff:ff:ff:ff)
        log -t bt_addr_nvram "no valid Bluetooth address in nvram"
        exit 1 ;;
esac
mkdir -p /data/vendor/bluedroid
echo "$addr" > $OUT
chown bluetooth:bluetooth /data/vendor/bluedroid $OUT
chmod 0770 /data/vendor/bluedroid
chmod 0644 $OUT
log -t bt_addr_nvram "Bluetooth address set from nvram"
