################################################################################
#
# morse-driver
#
################################################################################

# Tag mm8108-2.3.1 = commit 26851d9228a2746bb55f89b37214737c6e4797bb
MORSE_DRIVER_VERSION = mm8108-2.3.1
MORSE_DRIVER_SITE = https://github.com/MorseMicro/morse_driver.git
MORSE_DRIVER_SITE_METHOD = git
# mmrc-submodule (MorseMicro/mm_rate_control) holds the rate control core.
MORSE_DRIVER_GIT_SUBMODULES = YES
MORSE_DRIVER_LICENSE = GPL-2.0, GPL-2.0+ (mmrc)
MORSE_DRIVER_LICENSE_FILES = LICENSE mmrc-submodule/LICENSES/GPL-2.0-or-later.txt

# Upstream defaults DEBUG to y (-O -g plus debug logging); build the
# release flavour. CONFIG_MORSE_COUNTRY is left alone: the country is set
# per boot with the module's country= parameter.
MORSE_DRIVER_MODULE_MAKE_OPTS = \
	KERNEL_SRC=$(LINUX_DIR) \
	DEBUG=n \
	CONFIG_WLAN_VENDOR_MORSE=m \
	CONFIG_MORSE_USB=y \
	CONFIG_MORSE_USER_ACCESS=y \
	CONFIG_MORSE_VENDOR_COMMAND=y

$(eval $(kernel-module))
$(eval $(generic-package))
