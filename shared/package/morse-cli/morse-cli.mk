################################################################################
#
# morse-cli
#
################################################################################

# Tag mm8108-2.3.1 = commit 5267c3799a1bbc1df77b084214bce4c51010a47c
MORSE_CLI_VERSION = mm8108-2.3.1
MORSE_CLI_SITE = $(call github,MorseMicro,morse_cli,$(MORSE_CLI_VERSION))
MORSE_CLI_LICENSE = GPL-2.0+, BSD-3-Clause (argtable3)
MORSE_CLI_LICENSE_FILES = \
	LICENSING \
	LICENSES/GPL-2.0-or-later.txt \
	argtable3/argtable3.c
MORSE_CLI_DEPENDENCIES = host-pkgconf libnl libusb

# The Makefile only adds the libnl3 include path itself when CFLAGS is
# empty. It also builds with -Werror, which trips on GCC 15 at -O2
# (maybe-uninitialized in transport.c) and on _FORTIFY_SOURCE's
# warn_unused_result (fgets in stats.c). Those stay warnings.
MORSE_CLI_MAKE_OPTS = \
	CC="$(TARGET_CC)" \
	CFLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include/libnl3 -Wno-error=maybe-uninitialized -Wno-error=unused-result" \
	LDFLAGS="$(TARGET_LDFLAGS)" \
	PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
	CONFIG_MORSE_TRANS_NL80211=1

define MORSE_CLI_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(MORSE_CLI_MAKE_OPTS) morse_cli
endef

define MORSE_CLI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/morse_cli $(TARGET_DIR)/usr/sbin/morse_cli
endef

$(eval $(generic-package))
