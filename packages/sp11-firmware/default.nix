{
  stdenv,
  cabextract,
  fetchurl,
}:
# Check firmware latest version here: https://github.com/WOA-Project/Qualcomm-Reference-Drivers/tree/master/Surface/8380_DEN
stdenv.mkDerivation (finalAttrs: {
  pname = "sp11-firmware";
  version = "200.0.49.0";
  commit = "5209e0b55e9e7c5f06d8c4225d81b5b5feb1b90f";

  qcdx8380 = fetchurl {
    url = "https://raw.githubusercontent.com/WOA-Project/Qualcomm-Reference-Drivers/${finalAttrs.commit}/Surface/8380_DEN/${finalAttrs.version}/qcdx8380.cab";
    hash = "sha256-Vz2wrKDIV6yJZYsdY7JJHCwTadg/ezhdJ6s/9DwIzHE=";
  };

  adsp8380 = fetchurl {
    url = "https://raw.githubusercontent.com/WOA-Project/Qualcomm-Reference-Drivers/${finalAttrs.commit}/Surface/8380_DEN/${finalAttrs.version}/surfacepro_ext_adsp8380.cab";
    hash = "sha256-jj8MziLDNBMP5bs1um1vjgKUDxrFFV1xQqsb3Lsduyc=";
  };

  cdsp8380 = fetchurl {
    url = "https://raw.githubusercontent.com/WOA-Project/Qualcomm-Reference-Drivers/${finalAttrs.commit}/Surface/8380_DEN/${finalAttrs.version}/qcnspmcdm_ext_cdsp8380.cab";
    hash = "sha256-QGF2QX2tn6gCiBdWJdBNkf006v9xGToOJutrrsRQswg=";
  };

  nativeBuildInputs = [cabextract];

  buildCommand = ''
    mkdir -p $out/lib/firmware/qcom/x1e80100/microsoft/Denali

    cabextract -F adsp_dtbs.elf $adsp8380
    mv adsp_dtbs.elf $out/lib/firmware/qcom/x1e80100/microsoft/Denali/adsp_dtb.mbn

    cabextract -F cdsp_dtbs.elf $cdsp8380
    mv cdsp_dtbs.elf $out/lib/firmware/qcom/x1e80100/microsoft/Denali/cdsp_dtb.mbn

    cabextract -F qcadsp8380.mbn $adsp8380
    mv qcadsp8380.mbn $out/lib/firmware/qcom/x1e80100/microsoft/Denali/qcadsp8380.mbn

    cabextract -F qccdsp8380.mbn $cdsp8380
    mv qccdsp8380.mbn $out/lib/firmware/qcom/x1e80100/microsoft/Denali/qccdsp8380.mbn

    cabextract -F qcdxkmsuc8380.mbn $qcdx8380
    mv qcdxkmsuc8380.mbn $out/lib/firmware/qcom/x1e80100/microsoft/qcdxkmsuc8380.mbn

    cabextract -F qcvss8380.mbn $qcdx8380
    mv qcvss8380.mbn $out/lib/firmware/qcom/x1e80100/microsoft/Denali/qcvss8380.mbn

    find "$out" -exec touch --date=2000-01-01 {} +
  '';
})
