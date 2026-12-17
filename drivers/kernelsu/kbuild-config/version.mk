# SPDX-License-Identifier: GPL-2.0-only
#
# Build identity, upstream kernel version/type and the hook mode banner.
# Included from kernel/Kbuild after MDIR is resolved.

REPO_OWNER  := shirkneko
REPO_NAME   := SukiSU
REPO_BRANCH := builtin

# Fixed identity for reproducible, offline in-tree builds.
KSU_VERSION      := 35192
KSU_VERSION_FULL := v3.0.0-r1-5803ed42@builtin
$(info -- $(REPO_NAME) version: $(KSU_VERSION) [$(KSU_VERSION_FULL)])

CFLAGS_core/init.o += -DKSU_VERSION=$(KSU_VERSION)
CFLAGS_core/init.o += -DKSU_VERSION_FULL=\"$(KSU_VERSION_FULL)\"

KERNEL_VERSION := $(VERSION).$(PATCHLEVEL)
KERNEL_TYPE := Non-GKI
# Check for GKI 2.0 (5.10+ or 6.x+)
ifneq ($(shell test \( $(VERSION) -ge 5 -a $(PATCHLEVEL) -ge 10 \) -o $(VERSION) -ge 6; echo $$?),0)
# Check for GKI 1.0 (5.4)
ifeq ($(shell test $(VERSION)-$(PATCHLEVEL) = 5-4; echo $$?),0)
KERNEL_TYPE := GKI 1.0
endif
else
KERNEL_TYPE := GKI 2.0
endif
$(info -- KERNEL_VERSION: $(KERNEL_VERSION))
$(info -- KERNEL_TYPE: $(KERNEL_TYPE))

ifeq ($(CONFIG_KSU_SUSFS), y)
$(info -- $(REPO_NAME): using SUSFS_INLINE_HOOK)
else ifeq ($(CONFIG_KSU_HACK_ARM64_BRANCH_LINK), y)
$(info -- $(REPO_NAME): using ARM64_BRANCH_LINK)
else ifeq ($(CONFIG_KSU_TAMPER_SYSCALL_TABLE), y)
$(info -- $(REPO_NAME): using TAMPER_SYSCALL_TABLE)
else ifeq ($(CONFIG_KSU_KPROBES_KSUD), y)
$(info -- $(REPO_NAME): using KPROBES_KSUD)
else
$(info -- $(REPO_NAME): using Unknown)
endif
