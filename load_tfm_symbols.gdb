# --------------------------------------------------------------------
# GDB script to automatically load secure + non-secure TF-M symbols
# --------------------------------------------------------------------

# Path to Secure and Non-secure ELF files
set $TFM_S = "C:/tfm/tf-m-tests/tests_reg/spe/build_rpi_single/bin/tfm_s.axf"
set $TFM_NS = "C:/tfm/tf-m-tests/tests_reg/build_rpi_single/bin/tfm_ns.axf"
set $MAPFILE = "C:/tfm/tf-m-tests/tests_reg/build_rpi_single/bin/tfm_ns.map"

# Load secure symbols first
file $TFM_S

# --------------------------------------------------------------------
# Extract NS .text load address from map file
# (looks for '.text' line and grabs its starting address)
# --------------------------------------------------------------------
define load_ns_symbols
    set $addr = 0
    shell grep -m 1 "\.text" $MAPFILE > /tmp/tfm_addr.txt
    shell awk '{print $1}' /tmp/tfm_addr.txt > /tmp/tfm_addr_val.txt
    set logging off
    shell cat /tmp/tfm_addr_val.txt
    set logging on
    set $f = fopen("/tmp/tfm_addr_val.txt", "r")
    if $f
        set $line = ""
        while (fgets($line, 100, $f))
            set $addr = strtoul($line, 0, 16)
        end
        call fclose($f)
        printf "Loading NS symbols at 0x%x\n", $addr
        add-symbol-file $TFM_NS $addr
    else
        printf "Warning: couldn't read map file\n"
    end
end

# Automatically call this when you attach
load_ns_symbols
