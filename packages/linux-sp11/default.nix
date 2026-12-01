{
  fetchFromGitHub,
  buildLinux,
  _kernelPatches ? [],
  ...
} @ args: let
  version = "7.3.4";
  localVersion = "1-sp11";
in
  buildLinux (args
    // {
      pname = "linux-sp11";
      inherit version;
      modDirVersion = "${version}-arch1-${localVersion}";

      src = fetchFromGitHub {
        owner = "dwhinham";
        repo = "linux-sp11";
        rev = "46bb6beace94874a3ec602bfb83e6f87995bc5d0";
        hash = "sha256-xyBw6+s3mvPvRrWqWpO+47q2/lBDvR1yoCzRWEqbLRg=";
      };

      kernelPatches = _kernelPatches;

      extraConfig = ''
        LOCALVERSION -${localVersion}
        LOCALVERSION_AUTO n

        BATTERY_SURFACE m
        CHARGER_SURFACE m
        SENSORS_SURFACE_FAN m
        SENSORS_SURFACE_TEMP m
        SURFACE_PLATFORMS y
        SURFACE_AGGREGATOR m
        SURFACE_AGGREGATOR_CDEV m
        SURFACE_AGGREGATOR_HUB m
        SURFACE_AGGREGATOR_REGISTRY m
        SURFACE_AGGREGATOR_TABLET_SWITCH m
        SURFACE_PLATFORM_PROFILE m
        SURFACE_HID m
        SURFACE_KBD m

        PCIE_QCOM y
        I2C_QCOM_GENI m
        SPI_QCOM_GENI m
        QCOM_TSENS y
        ARM_SBSA_WATCHDOG y
        MFD_QCOM_PM8008 m
        REGULATOR_QCOM_PM8008 m
        VIDEO_OV5675 m
        CLK_X1E80100_CAMCC y
        CLK_X1E80100_TCSRCC m
        SM_VIDEOCC_8350 m
        QCOM_CPUCP_MBOX m
        RPMSG_CHAR m
        RPMSG_QCOM_GLINK_SMEM m
        QCOM_LLCC m
        PHY_NXP_PTN3222 m
        PHY_QCOM_QMP m
        PHY_QCOM_USB_SNPS_FEMTO_V2 m

        SPI_HID m
        SPI_HID_OF m

        NUMA_BALANCING y
        NUMA y
        RANDOMIZE_BASE y
        WQ_POWER_EFFICIENT_DEFAULT y
        CPU_FREQ_GOV_POWERSAVE m
        CPU_FREQ_GOV_CONSERVATIVE m
        TRANSPARENT_HUGEPAGE y
        FW_LOADER_USER_HELPER y
        FW_LOADER_COMPRESS_ZSTD y
        EFI_CAPSULE_LOADER y
        MHI_NET m
        USB_NET_DRIVERS m
        KEYBOARD_GPIO y
        LEGACY_PTY_COUNT 16
        BACKLIGHT_PWM m
        SOUND m
        SND m
        SND_SOC m
        SND_SOC_WSA884X m
        I2C_HID_OF_ELAN m
        TYPEC m
        TYPEC_TCPM m
        TYPEC_TCPCI m
        SCSI_UFS_QCOM m
        LEDS_CLASS m
        LEDS_GPIO m
        RTC_DRV_PM8XXX m
        UDMABUF y
        MUX_GPIO m
        NLS_ISO8859_1 y
        CMA_SIZE_MBYTES 128
      '';
    }
    // (args.argsOverride or {}))
