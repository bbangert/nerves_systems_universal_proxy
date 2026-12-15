################################################################################
#
# hostapd-s1g
#
################################################################################

# Tag mm8108-2.3.1 = commit 51585eff7c95dde2302b17f07369102233861476
HOSTAPD_S1G_VERSION = mm8108-2.3.1
HOSTAPD_S1G_SITE = $(call github,MorseMicro,hostap,$(HOSTAPD_S1G_VERSION))
HOSTAPD_S1G_LICENSE = BSD-3-Clause
HOSTAPD_S1G_LICENSE_FILES = README
HOSTAPD_S1G_DEPENDENCIES = host-pkgconf libnl openssl

# Morse's hostapd/defconfig and wpa_supplicant/defconfig already enable
# IEEE80211AH, the Morse nl80211 extensions, SAE, OWE, DPP and
# CONFIG_TLS=openssl. This list only pins the options we depend on.
HOSTAPD_S1G_CONFIG_ENABLE = \
	CONFIG_DRIVER_NL80211 \
	CONFIG_DRIVER_NL80211_MORSE \
	CONFIG_LIBNL32 \
	CONFIG_IEEE80211AH \
	CONFIG_SAE \
	CONFIG_OWE

# hostapd builds its control interface unless CONFIG_NO_CTRL_IFACE is set;
# wpa_supplicant needs CONFIG_CTRL_IFACE (the UNIX socket one, no D-Bus).
HOSTAPD_S1G_WPAS_CONFIG_ENABLE = $(HOSTAPD_S1G_CONFIG_ENABLE) CONFIG_CTRL_IFACE

# $(1): subdir (hostapd or wpa_supplicant), $(2): options to enable
define HOSTAPD_S1G_CONFIGURE_SUBDIR
	cp $(@D)/$(1)/defconfig $(@D)/$(1)/.config
	sed -i $(patsubst %,-e 's/^#\(%=\)/\1/',$(2)) \
		-e 's/^#\(CONFIG_TLS=openssl\)/\1/' \
		-e 's/^\(CONFIG_NO_CTRL_IFACE=\)/#\1/' \
		$(@D)/$(1)/.config
	for s in $(2); do \
		grep -q "^$${s}=" $(@D)/$(1)/.config || \
			echo "$${s}=y" >> $(@D)/$(1)/.config; \
	done
	grep -q '^CONFIG_TLS=openssl' $(@D)/$(1)/.config
endef

define HOSTAPD_S1G_CONFIGURE_CMDS
	$(call HOSTAPD_S1G_CONFIGURE_SUBDIR,hostapd,$(HOSTAPD_S1G_CONFIG_ENABLE))
	$(call HOSTAPD_S1G_CONFIGURE_SUBDIR,wpa_supplicant,$(HOSTAPD_S1G_WPAS_CONFIG_ENABLE))
endef

# Morse's Makefiles add -Wextra -Werror through EXTRA_CFLAGS, and GCC 15
# with glibc's C23 const-preserving strchr() turns a few
# discarded-qualifiers warnings into errors. Setting EXTRA_CFLAGS on the
# command line replaces that list.
HOSTAPD_S1G_EXTRA_CFLAGS = -Wno-stringop-truncation -Wno-missing-attributes

# $(1): subdir, $(2): make targets
define HOSTAPD_S1G_BUILD_SUBDIR
	$(TARGET_MAKE_ENV) \
		CFLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include/libnl3" \
		LDFLAGS="$(TARGET_LDFLAGS)" \
		LIBS="`$(PKG_CONFIG_HOST_BINARY) --libs openssl`" \
		$(MAKE) CC="$(TARGET_CC)" PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
		EXTRA_CFLAGS="$(HOSTAPD_S1G_EXTRA_CFLAGS)" \
		-C $(@D)/$(1) $(2)
endef

define HOSTAPD_S1G_BUILD_CMDS
	$(call HOSTAPD_S1G_BUILD_SUBDIR,hostapd,hostapd_s1g hostapd_cli_s1g)
	$(call HOSTAPD_S1G_BUILD_SUBDIR,wpa_supplicant,wpa_supplicant_s1g wpa_cli_s1g)
endef

# Every file carries the _s1g suffix, so nothing overlaps the stock
# hostapd/wpa_supplicant packages.
define HOSTAPD_S1G_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/hostapd/hostapd_s1g \
		$(TARGET_DIR)/usr/sbin/hostapd_s1g
	$(INSTALL) -D -m 0755 $(@D)/hostapd/hostapd_cli_s1g \
		$(TARGET_DIR)/usr/sbin/hostapd_cli_s1g
	$(INSTALL) -D -m 0755 $(@D)/wpa_supplicant/wpa_supplicant_s1g \
		$(TARGET_DIR)/usr/sbin/wpa_supplicant_s1g
	$(INSTALL) -D -m 0755 $(@D)/wpa_supplicant/wpa_cli_s1g \
		$(TARGET_DIR)/usr/sbin/wpa_cli_s1g
endef

$(eval $(generic-package))
