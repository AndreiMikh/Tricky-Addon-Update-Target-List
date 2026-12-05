MODID=`grep_prop id $TMPDIR/module.prop`

# Hot install
export MODULE_HOT_INSTALL_REQUEST="true"
export MODULE_HOT_RUN_SCRIPT="hotinstall.sh"

MIN_KERNELSU_VERSION=32234
MIN_APATCH_VERSION=11159

eol_setup() {
    old_modpath="/data/adb/modules/TrickyAddon"

    if [ -d "$old_modpath" ]; then
        # update link
        js="$(find "$old_modpath" -name "index*.js" -type f)"
        sed -i 's|main/.extra|keybox/.extra|g' "$js"
        # disable update
        sed -i 's|versionCode=.*|versionCode=9999|g' "$old_modpath/common/update/module.prop"
        rm -f "$old_modpath/module.prop"
    fi

    ui_print "$1"
    abort "- EOL Setup has been Configured, Valid Keybox Option Now should Work Correctly"
}

ui_print " "
if [ "$APATCH" ]; then
    [ "$APATCH_VER_CODE" -ge $MIN_APATCH_VERSION ] || eol_setup "! Unsupported APatch Version, Please Update APatch to $MIN_APATCH_VERSION or Higher"
    ui_print "- APatch:$APATCH_VER│$APATCH_VER_CODE"
elif [ "$KSU" ]; then
    [ "$KSU_VER_CODE" -ge $MIN_KERNELSU_VERSION ] || eol_setup "! Unsupported KernelSU Version, Please Update KernelSU to $MIN_KERNELSU_VERSION or Higher"
    if [ "$KSU_NEXT" ]; then
        ui_print "- KernelSU-Next:$KSU_KERNEL_VER_CODE│$KSU_VER_CODE"
    else
        ui_print "- KernelSU:$KSU_KERNEL_VER_CODE│$KSU_VER_CODE"
    fi
elif [ "$MAGISK_VER_CODE" ]; then
    ui_print "- Magisk:$MAGISK_VER│$MAGISK_VER_CODE"
    ACTION=true
else
    ui_print " "
    ui_print "! Recovery is Not Supported"
    abort " "
fi

[ -d "/data/adb/modules/tricky_store" ] || [ -d "/data/adb/modules/oh_my_keymint" ] || [ -d "/data/adb/modules/teesim" ] || ui_print "! Warning: TrickyStore Module Not Found"

ui_print "- Installing..."
# Magisk cleanup
rm -rf "/data/adb/modules/.TrickyAddon"

if [ -n "$ACTION"]; then
    mkdir -p "$MODPATH/common/update/common"
    cp "$MODPATH/common/.default" "$MODPATH/common/update/common/.default"
    cp "$MODPATH/uninstall.sh" "$MODPATH/common/update/uninstall.sh"
fi

cp "$MODPATH/module.prop" "$MODPATH/common/update/module.prop"

set_perm $MODPATH/common/get_extra.sh 0 2000 0755

ui_print "- Finalizing..."

if [ -f "/data/adb/boot_hash" ]; then
    hash_value=$(grep -v '^#' "/data/adb/boot_hash" | tr -d '[:space:]' | tr '[:upper:]' '[:lower:]')
    [ -z "$hash_value" ] && rm -f /data/adb/boot_hash || echo "$hash_value" > /data/adb/boot_hash
fi

ui_print " "
ui_print "! Module is Not a Part of the TrickyStore Module, Do Not Report any Issues to TrickyStore if Encountered"
ui_print " "

sleep 0.5

ui_print "- Installation Completed Successfully"
ui_print " "
