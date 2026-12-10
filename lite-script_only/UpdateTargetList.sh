#!/bin/sh

# tricky Addon Lite: Update Target List Script v2.8
# gitHub Repository: https://github.com/AndreiMikh/Tricky-Addon-Update-Target-List/tree/Liquid/lite-script_only
# telegram channel: https://t.me/kowchannel

# this script will put all non-system app into /data/adb/tricky_store/target.txt

###################################################
# configurable exclude and addition list
# don't remove default package names here
###################################################

EXCLUDE="
oneplus
coloros
miui
com.android.patch
me.bmax.apatch
me.garfieldhan.apatch.next"

ADDITION="
com.google.android.gms
com.google.android.gsf
com.android.vending
io.github.vvb2060.keyattestation
io.github.vvb2060.mahoshojo
icu.nullptr.nativetest"

###################################################
# Script
###################################################

echo " "
echo "- staring script..."
echo " "
echo "- adding apps to target.txt..."

EXCLUDE=$(echo "$EXCLUDE" | tr '\n' '|' | sed 's/^|//;s/|$//')
ADDITION=$(echo "$ADDITION" | tr '\n' ' ' | sed 's/^ //;s/ $//')

# add all non-system apps to the target file and remove exclusions
su -c pm list packages -3 </dev/null 2>&1 | cat | awk -F: '{print $2}' | grep -Ev "$EXCLUDE" > /data/adb/tricky_store/target.txt

# Add additional apps to the target file if they are not already present
for app in $ADDITION; do
    if ! grep -qx "$app" /data/adb/tricky_store/target.txt; then
        echo "$app" >> /data/adb/tricky_store/target.txt
    fi
done

echo " "
echo "- all done!"
