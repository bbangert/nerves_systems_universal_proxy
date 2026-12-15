################################################################################
#
# morse-firmware
#
################################################################################

# Tag mm8108-2.3.1 = commit 3bb6b9fa41827895f4c6b4ce4f71c80f69d4258f
MORSE_FIRMWARE_VERSION = mm8108-2.3.1
MORSE_FIRMWARE_SITE = $(call github,MorseMicro,morse-firmware,$(MORSE_FIRMWARE_VERSION))
MORSE_FIRMWARE_LICENSE = Morse Micro Binary Distribution License
MORSE_FIRMWARE_LICENSE_FILES = \
	firmware/LICENSE \
	bcf/morsemicro/LICENSE \
	bcf/azurewave/LICENSE

# Thin-LMAC (-tlm) shrinks the on-chip station table so an AP can take
# many more clients.
MORSE_FIRMWARE_FILES = mm8108b2-rl.bin mm8108b2-tlm-rl.bin

# WHENCE.md lists the netprisma and quectel BCFs as "License: Unknown".
MORSE_FIRMWARE_BCF_VENDORS = morsemicro azurewave

# The driver requests morse/<firmware> and morse/bcf_boardtype_<otp>.bin.
# Upstream's boardtype names are relative symlinks within one vendor
# directory, so they still resolve once everything sits in one directory.
define MORSE_FIRMWARE_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware/morse
	$(foreach f,$(MORSE_FIRMWARE_FILES), \
		$(INSTALL) -m 0644 $(@D)/firmware/$(f) \
			$(TARGET_DIR)/lib/firmware/morse/$(f)$(sep))
	$(foreach v,$(MORSE_FIRMWARE_BCF_VENDORS), \
		cp -P $(@D)/bcf/$(v)/*.bin $(TARGET_DIR)/lib/firmware/morse/$(sep))
	chmod 0644 $(TARGET_DIR)/lib/firmware/morse/*.bin
	$(INSTALL) -m 0644 $(@D)/firmware/LICENSE \
		$(TARGET_DIR)/lib/firmware/morse/LICENSE
endef

$(eval $(generic-package))
