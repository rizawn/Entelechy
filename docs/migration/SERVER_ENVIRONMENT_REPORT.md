# Server environment | 2026-12-25

Read with `scripts/server/check_environment.ps1` and Windows' own tools.

| | |
|---|---|
| Machine | Acer TravelMate P214, a laptop, on mains, battery full |
| Windows | 11 Home Single Language, 10.0.26100, 64 bit |
| Processor | Intel Core i7-1165G7, 4 cores, 8 threads, 2.8 GHz |
| Memory | 15.8 GB; 3.5 to 5.7 GB free while working |
| Graphics | Intel Iris Xe, integrated, driver 32.0.101.5768 of July 2024. Direct3D 12 and Vulkan 1.3. NVIDIA software is installed, no NVIDIA card is present |
| Screen | 1366 x 768 |
| Disk | C:, NTFS, 280 GB, about 21 GB free after this migration |
| Rights | The account is an administrator; the session runs without elevation. Nothing here needed elevation |
| Network | Wi-Fi 130 Mbit/s; the cable port is not connected |
| Long paths | off in Windows. The longest path in the repository has 84 characters, so there is room |

**Classification: HYBRID DEVELOPMENT SERVER.** Compiling, headless tests and the game in a window all work. The window needs Vulkan here, which the game now uses, see below. It is no measure for a gaming PC.

## Direct3D 12 does not work on this machine

Up to this migration the game asked for Direct3D 12 (`project.godot`). On this graphics chip the driver hangs in it: three runs out of three of the longer window checks lost the device (`DXGI_ERROR_DEVICE_REMOVED`, 0x887a0005), one of them ended in a crash of the process. Windows wrote `LKD_0x141_Tdr:6_IMAGE_igdkmdn64.sys_GEN12LP_DX12COMPUTE_BBHANG` each time. The short model check (19 s) passed.

With `--rendering-driver vulkan` the same check passed 76 of 76 without one error, and so did every later one. The Founder then decided for Vulkan on every PC, and `project.godot` was changed. It is defect D-021 in `docs/qa/DEFECT_LEDGER.md`. Not tried: a newer Intel driver, and Vulkan on the old PC with its RTX 5060.

## Staying on without the old laptop

| | Now | Wanted for a server |
|---|---|---|
| Sleep on mains | after 60 minutes without input | never |
| Hibernate on mains | after 12 hours | never |
| Closing the lid, on mains | **sleep** | do nothing, or leave it open |
| Remote access | Chrome Remote Desktop is installed, its service is stopped and starts by hand. Windows Home cannot be a Remote Desktop host | start the service with Windows, with a PIN |
| After a restart | nothing starts by itself | see `PRODUCTION_CONTINUITY.md` |

Nothing of this was changed: these are settings of the PC and wait for the Founder. Chrome Remote Desktop goes through Google's relay with a sign-in, so no port has to be opened to the internet. No tests in a window while the screen is locked or the remote session is closed: not tried.
