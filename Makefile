# Monorepo helpers for the custom Nerves systems.
#
# Shared kernel config fragments live in shared/*.config, and other shared
# inputs (e.g. the Buildroot users table, shared/users_table.txt; post-build
# helper scripts, shared/samba-prune.sh) live in shared/*.txt and shared/*.sh
# — all three are synced and checked identically. Each target subdir
# must be SELF-CONTAINED (its own copy), so the main project can pull a single
# target via a git `sparse:` dep and artifact checksums cover every build
# input. `make sync` materializes the shared fragment(s) into each target
# (referenced there via ${NERVES_DEFCONFIG_DIR}); edit shared/, run
# `make sync`, commit.
#
# Target-local Buildroot packages live in shared/package/<name>/ and are
# mirrored (rsync --delete, so removed files AND removed packages go too) into
# $(PKG_TARGETS) only. Each of those targets sources them from its own
# Config.in and pulls in the .mk files via its external.mk (which globs every
# package/*/*.mk). Because of that glob, <target>/package/ is wholly owned by
# `make sync`: it must hold only what shared/package holds, and `make check`
# fails on any extra or stale package directory. A package that only one
# target needs still goes in shared/package.
#
# Controller firmware is NOT vendored here — each system enables
# BR2_PACKAGE_RPI_DISTRO_BLUEZ_FIRMWARE, which installs the Pi BT .hcd set
# (and the board-specific symlinks btbcm wants) at build time.

# Every target fork. rpi/rpi2 (no onboard BT) and x86_64 are included for USB
# Bluetooth adapters + USB audio; the onboard-BT kernel symbols in the shared
# fragment are inert there but harmless.
TARGETS := rpi rpi0 rpi0_2 rpi2 rpi3 rpi4 rpi5 x86_64

CFG := $(wildcard shared/*.config) $(wildcard shared/*.txt) $(wildcard shared/*.sh)

# Targets that build the shared packages (Wi-Fi HaLow: rpi3, rpi4).
PKG_TARGETS := rpi3 rpi4
RSYNC ?= rsync

.PHONY: sync check

## Copy shared kernel fragment(s) into every target subdir.
sync:
	@set -e; \
	for t in $(TARGETS); do \
	  for f in $(CFG); do \
	    install -m 0644 "$$f" "$$t/$$(basename $$f)"; \
	    echo "synced $$f -> $$t/"; \
	  done; \
	done; \
	for t in $(PKG_TARGETS); do \
	  mkdir -p "$$t/package"; \
	  $(RSYNC) -a --delete shared/package/ "$$t/package/"; \
	  echo "synced shared/package/ -> $$t/package/"; \
	done

## Fail if any target's copy has drifted from shared/ (use in CI).
check:
	@status=0; \
	for t in $(TARGETS); do \
	  for f in $(CFG); do \
	    cmp -s "$$f" "$$t/$$(basename $$f)" || { echo "DRIFT: $$t/$$(basename $$f) (run 'make sync')"; status=1; }; \
	  done; \
	done; \
	for t in $(PKG_TARGETS); do \
	  diff -rq shared/package "$$t/package" || { echo "DRIFT: $$t/package (run 'make sync')"; status=1; }; \
	done; \
	[ $$status -eq 0 ] && echo "ok: all targets in sync"; \
	exit $$status
