# Video on the AV jack

The AV jack has sound. It has no video in this image.
This note is for a developer who wants to add composite video (CVBS).

## Status

- The Hi3798MV300 data sheet lists one CVBS output and one video DAC.
- The stock kernel has code for the CVBS output.
- The board connection from the DAC to the jack is not verified.
- The display driver has no code for the SD encoder or the DAC.

The picture is 720x576 (PAL) or 720x480 (NTSC), interlaced.

## Test equipment

- A TV or a capture stick with a yellow AV input.
- A cable from a 3.5 mm plug with 4 contacts to 3 RCA plugs.
  The contact order is different between cables. Try all three RCA plugs.

## Registers

The display block starts at `0xf8cc0000`. The clock block starts at `0xf8a22000`.
The offsets come from the vendor SDK for the Hi3798MV310.
The video plane of this board uses the same layout.
The offsets below are not tested on this board.

| Block | Offset | Register | Use |
| --- | --- | --- | --- |
| Clock | `0x0d8` | `PERI_CRG54` | Bit 2: SD channel. Bit 6: DAC channel 0 |
| Clock | `0x11c` | `PERI_CRG71` | Bit 0: DAC chopper clock. Bit 16: DAC clock phase |
| Display | `0x104` | `VO_MUX_DAC` | Bits 3-0: source of DAC 0. Value 0 is CVBS |
| Display | `0x120` | `VO_DAC_CTRL0` | DAC power: `enctr`, `enextref`, `envbg`, `pdchopper` |
| Display | `0x134` | `VO_DAC_R_CTRL` | DAC 0: enable and gain |
| Display | `0x150` | `VO_DAC_CTRL1` | Drive mode. The SDK sets the `dac_otp_reg` field to `0x4080` |
| Display | `0xca00` | `INTF_DATE_CTRL` | Input of the SD encoder |
| Display | `0xce00` | `DATE_COEFF0` | TV standard. PAL: `0x6a8452dc`. NTSC: `0x048450dc` |
| Display | `0xce54` | `DATE_COEFF21` | Encoder outputs. `dac0_in_sel` = 1 |
| Display | `0xce58` | `DATE_COEFF22` | Colour carrier phase. The SDK uses `0xba` |

The SDK changes two fields of `DATE_COEFF0` before it writes the value.
It sets `luma_dl` and `pbpr_lpf_en` to 0.

## Steps

1. Add the clocks `HI3798MV200_VO_SD` and `HI3798MV200_VDAC_CH0_CLK` to the display node.
   The clock driver has both clocks. Add the DAC chopper clock.
2. Find the source of the SD picture. This is the open question.
   The SDK header has registers for one display channel only (`DHD0`).
   The SDK has a second display that uses write-back (`WBC`, offset `0x6000`).
   Read the registers in the stock system with the AV output on.
3. Set the timing to 720x576 at 50 Hz, interlaced.
4. Set up the encoder. See `VDP_SDATE_ResetFmt()`.
5. Set the gain, then switch on the DAC.
   See `VDP_Set_VDAC_GAIN()`, `VDP_VDAC_Ctrl()` and `VDP_VDAC_SetEnable()`.
6. Add a DRM encoder and a `Composite` connector with the PAL and NTSC modes.
7. Test AV alone first. Then test AV and HDMI together.

Use the Linux driver `drivers/gpu/drm/sun4i/sun4i_tv.c` as an example of step 6.

## Vendor sources

The files are in the SDK `HiSTBLinuxV100R005C00SPC060`,
folder `source/msp/drv/vo/vdp_v4_0/hal/98mv310/hal_specific`.

| File | Content |
| --- | --- |
| `sd_date_driver.c` | SD encoder, DAC source |
| `vdp_software_selfdefine.c` | DAC power and clocks |
| `hal_specific_rwzb.c` | DAC gain and encoder coefficients |
| `hal_specific_config.c` | Clocks, displays and write-back |

These functions of the stock kernel do the same work:
`pf_acquire_vdac`, `vdp_vdac_set_clk`, `disp_hal_set_vdacctrl`,
`vdp_vdac_set_link`, `vdp_set_vdac_gain`, `pf_set_vdacenable`.
