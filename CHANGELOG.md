# Changelog

This changelog follows [Common Changelog](https://common-changelog.org) and this project adheres
to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.12.0] - 2026-12-31

_After pulling: stop the server and run `.\update_basalt.ps1 -commit c3500f696084` in PowerShell 7. It builds the engine of that Basalt commit._

### Changed
- Move Basalt to `c3500f696084` (0.12.0 and later fixes): no tier slows down clearly, though Muse Glimmer 1.5 may decode chat a few percent slower ([`b792f7e`](https://github.com/countzero/ai_basalt/commit/b792f7e))

## [2.11.0] - 2026-12-28

_After pulling: stop the server and run `.\update_basalt.ps1 -commit 38abae3a1297` in PowerShell 7. It builds the engine of that Basalt commit._

### Changed
- Move Basalt to `38abae3a1297` for upstream's fixes, among them Mistral 5 Nano's forced tool names and memory errors on the Qwen models: all five tiers hold their speed ([`52870db`](https://github.com/countzero/ai_basalt/commit/52870db))

## [2.10.0] - 2026-12-27

_After pulling: stop the server and run `.\update_basalt.ps1 -commit 8f80927691eb` in PowerShell 7. It builds the engine of that Basalt commit._

### Changed
- Move Basalt to `8f80927691eb`: Mistral 5 Nano reads 16K prompts 14 % faster (7059 tok/s) and starts replies in agent turns sooner (0.63 instead of 1.09 s), and upstream fixed several tool call errors. Muse Glimmer 1.5 decodes chat 12 to 16 % slower (110.3 tok/s) and Flash-Next 4 to 9 % slower (68.5 tok/s), while Qwen4-35B-A3B and DeepSeek-V4.1-Flash hold ([`2ee6982`](https://github.com/countzero/ai_basalt/commit/2ee6982))
- Choose the tier from a menu when `start.ps1` runs without `-tier` ([`a17bd57`](https://github.com/countzero/ai_basalt/commit/a17bd57))

### Added
- Add `docs/deepseek-tuning.md` with the settings tried on the DeepSeek-V4.1-Flash tier: `route-prior 0.1` decodes chat about 21 % faster at a small quality cost and stays off ([`a17bd57`](https://github.com/countzero/ai_basalt/commit/a17bd57))

## [2.9.0] - 2026-12-23

_After pulling: stop the server and run `.\update_basalt.ps1 -commit b9aacfdb5876` in PowerShell 7. It builds the engine of that Basalt commit. A machine on the DeepSeek-V4.1-Flash UD-IQ1_M tier moves to the STQ-2.250bpw tier, one on the Inkling 2 Mini tier to the Mistral 5 Nano tier; download their packs as README.md -> *Model pack* says._

### Changed
- Move Basalt to `b9aacfdb5876` (0.11.0): Mistral 5 Nano decodes chat 9 % faster (183.7 tok/s), while the other tiers hold or gain within one run each ([`2c4c92d`](https://github.com/countzero/ai_basalt/commit/2c4c92d))
- Keep the tier file read-only while the server runs, so no device on the network can change it in Basalt's new web config editor ([`2c4c92d`](https://github.com/countzero/ai_basalt/commit/2c4c92d))

### Removed
- Remove the DeepSeek-V4.1-Flash 1214 UD-IQ1_M tier: STQ-2.250bpw is more accurate by upstream's figures, and Mistral 5 Nano decodes more than four times as fast ([`2c4c92d`](https://github.com/countzero/ai_basalt/commit/2c4c92d))
- Remove the Inkling 2 Mini tier: Mistral 5 Nano is faster and scores higher on the Artificial Analysis Intelligence Index ([`2c4c92d`](https://github.com/countzero/ai_basalt/commit/2c4c92d))

## [2.8.1] - 2026-12-23

### Changed
- Keep 1 GiB instead of 7 GiB of VRAM free once a DeepSeek-V4.1-Flash tier has loaded, which `start.ps1` now sets: chat decodes at 40.0 instead of 33.8 tok/s (UD-IQ1_M) and 22.8 instead of 19.9 tok/s (STQ-2.250bpw), while UD-IQ1_M reads 16K prompts about 16 % slower ([`b5641a8`](https://github.com/countzero/ai_basalt/commit/b5641a8))
- Raise the context of both DeepSeek-V4.1-Flash tiers from 262,144 to 1,048,576 tokens ([`b5641a8`](https://github.com/countzero/ai_basalt/commit/b5641a8))

### Added
- Add the models' Artificial Analysis Intelligence Index scores to the README ([`b5641a8`](https://github.com/countzero/ai_basalt/commit/b5641a8))

## [2.8.0] - 2026-12-22

_After pulling: stop the server and run `.\update_basalt.ps1 -commit 1c24873e71de` in PowerShell 7. It builds the engine of that Basalt commit. For the new tiers, download their packs as README.md -> *Model pack* says._

### Changed
- Move Basalt to `1c24873e71de`: Muse Glimmer 1.5 reads 16K prompts 7 % faster (4842 tok/s), while Mistral 5 Nano, Qwen4-35B-A3B, Inkling 2 Mini and Flash-Next hold or gain within one run each ([`94406e2`](https://github.com/countzero/ai_basalt/commit/94406e2))

### Added
- Add the DeepSeek-V4.1-Flash 1214 UD-IQ1_M tier, the faster of the two: 33.8 tok/s chat decode, 2233 tok/s 16K prompt ([`94406e2`](https://github.com/countzero/ai_basalt/commit/94406e2))
- Add the DeepSeek-V4.1-Flash 1214 STQ-2.250bpw tier, the more accurate of the two by upstream's figures: 19.9 tok/s chat decode, 2093 tok/s 16K prompt ([`94406e2`](https://github.com/countzero/ai_basalt/commit/94406e2))
- Keep 7 GiB of VRAM free in both DeepSeek tiers (`vram-reserve-mib` 7168), without which they fail to load with a CUDA out-of-memory error ([`94406e2`](https://github.com/countzero/ai_basalt/commit/94406e2))

## [2.7.0] - 2026-12-22

_After pulling: stop the server and run `.\update_basalt.ps1 -commit 47f8ea32d23e` in PowerShell 7. It builds the engine of that Basalt commit._

### Changed
- Move Basalt to `47f8ea32d23e`: Mistral 5 Nano reads 16K prompts 9 % faster (6276 tok/s) and Muse Glimmer 1.5 decodes agent turns 18 % faster (135.6 tok/s), while Qwen4-35B-A3B, Inkling 2 Mini and Flash-Next hold within their spread ([`061e092`](https://github.com/countzero/ai_basalt/commit/061e092))

## [2.6.0] - 2026-12-21

_After pulling: stop the server and run `.\update_basalt.ps1 -commit 8cbd17c79b91` in PowerShell 7. It builds the engine of that Basalt commit. For the new tiers, download their packs as README.md -> *Model pack* says. A machine on the Qwen4-35B-A3B IQ4_XS tier moves to the NVFP4 tier._

### Changed
- Move Basalt to `8cbd17c79b91`: Flash-Next's chat decode rises from 69.4 to 77.2 tok/s and its agent decode from 87.4 to 138.6 tok/s, Qwen4-35B-A3B reads 16K prompts 10 % faster, Inkling 2 Mini holds ([`de9d252`](https://github.com/countzero/ai_basalt/commit/de9d252))

### Added
- Add the Mistral 5 Nano MXFP4 tier: 143.9 tok/s chat decode, 5764 tok/s 16K prompt ([`de9d252`](https://github.com/countzero/ai_basalt/commit/de9d252))
- Add the Muse Glimmer 1.5 NVFP4 tier, which runs on the card alone: 139.5 tok/s chat decode, 4515 tok/s 16K prompt ([`de9d252`](https://github.com/countzero/ai_basalt/commit/de9d252))

### Removed
- Remove the Qwen4-35B-A3B IQ4_XS tier: the NVFP4 tier decodes 41 % faster at nearly the same quality ([`de9d252`](https://github.com/countzero/ai_basalt/commit/de9d252))

## [2.5.0] - 2026-12-15

_After pulling: stop the server and run `.\update_basalt.ps1 -commit d5c37c57e965` in PowerShell 7. It builds the engine of that Basalt commit and makes its Python environment with uv, which it downloads when none is on the PATH._

### Changed
- Move Basalt to `d5c37c57e965`: Qwen4-35B-A3B decodes 19-23 % faster in chat and Inkling 2 Mini 16 %, while Flash-Next's chat decode falls from 76.1 to 69.4 tok/s and its agent decode from 114.8 to 87.4 tok/s ([`555a467`](https://github.com/countzero/ai_basalt/commit/555a467), [`f1f87f8`](https://github.com/countzero/ai_basalt/commit/f1f87f8))

### Fixed
- Let `update_basalt.ps1` build newer Basalt commits, whose build makes the Python environment with uv instead of `requirements.txt`, and find their passed `ci` runs ([`07d1ae7`](https://github.com/countzero/ai_basalt/commit/07d1ae7))

## [2.4.0] - 2026-12-07

_After pulling: move each pack to `D:\AI\LLM\basalt\<model>\`, where the tier files now name it, and download the official Qwen3.8-Flash-Next UD-IQ4_XS pack as README.md -> *Model pack* says._

### Changed
- Run the Qwen3.8-Flash-Next tier on the official UD-IQ4_XS pack, built from Unsloth's UD 3.1 GGUF: KLD 0.0812 instead of 0.1012 at the same speed ([`d14d7c1`](https://github.com/countzero/ai_basalt/commit/d14d7c1))
- Keep every pack under `D:\AI\LLM\basalt\<model>\` ([`8ca2887`](https://github.com/countzero/ai_basalt/commit/8ca2887))

### Fixed
- Leave Basalt's token counters out of `start.ps1`'s tier list, which now prints one tier per line ([`27efabb`](https://github.com/countzero/ai_basalt/commit/27efabb))

## [2.3.0] - 2026-12-06

_After pulling: stop the server and run `.\update_basalt.ps1 -commit af6ccdb28d23` in PowerShell 7. It builds the engine of that Basalt commit. The Inkling 2 Mini tier now names the official NVFP4-MX8 pack, and the Qwen4-35B-A3B tiers need their packs: download or convert them as README.md -> *Model pack* says._

### Changed
- Move Basalt to `af6ccdb28d23` (0.7.0), which adds Qwen4-35B-A3B; Inkling 2 Mini's agent decode falls from about 486 to 150 tok/s on it, its chat decode and prompts hold ([`82066dd`](https://github.com/countzero/ai_basalt/commit/82066dd), [`923448e`](https://github.com/countzero/ai_basalt/commit/923448e))
- Run the Inkling 2 Mini tier on the official NVFP4-MX8 pack, which scores the same as the NVFP4-q8 pack and reads 16K prompts about 5 % faster ([`923448e`](https://github.com/countzero/ai_basalt/commit/923448e))

### Added
- Add the 24 GB VRAM / 192 GB RAM tiers for Qwen4-35B-A3B: the official NVFP4 pack, and IQ4_XS converted from the llama.cpp GGUF ([`feb8540`](https://github.com/countzero/ai_basalt/commit/feb8540))
- Describe how to measure a pack's quality against BF16 in README.md -> *Measure quality*, with the measured cost of Inkling's `kv fp8` ([`feb8540`](https://github.com/countzero/ai_basalt/commit/feb8540), [`923448e`](https://github.com/countzero/ai_basalt/commit/923448e))

## [2.2.0] - 2026-12-02

_After pulling: stop the server and run `.\update_basalt.ps1 -commit 51fc0c1b4b53` in PowerShell 7. It builds the engine of that Basalt commit. The Inkling 2 Mini tier needs its pack, converted as README.md -> *Model pack* says._

### Changed
- Move Basalt to `51fc0c1b4b53`: Inkling 2 Mini reads 16K prompts about 50 % faster, and Qwen3.8-Flash-Next holds its numbers ([`c2968a5`](https://github.com/countzero/ai_basalt/commit/c2968a5), [`23d2047`](https://github.com/countzero/ai_basalt/commit/23d2047))

### Added
- Add the 24 GB VRAM / 192 GB RAM tier for Inkling 2 Mini NVFP4-q8, run with `kv fp8` ([`c2968a5`](https://github.com/countzero/ai_basalt/commit/c2968a5), [`79e49b7`](https://github.com/countzero/ai_basalt/commit/79e49b7))

### Fixed
- Keep Basalt's token counters, `presets\*.totals.json`, out of git ([`baa0e9b`](https://github.com/countzero/ai_basalt/commit/baa0e9b))

## [2.1.0] - 2026-11-09

_After pulling: stop the server and run `.\update_basalt.ps1 -commit f19f69e68cdb` in PowerShell 7. It builds the engine of that Basalt commit, which reads only version 2 packs and tier files. A pack converted before Basalt `6749fc77` stops the start with a tokenizer error: convert it again as README.md -> *Model pack* says, with `--force`. A later version 1 pack is migrated with `vendor\basalt\tools\migrations\basalt_v1_to_v2.py`._

### Changed
- Move Basalt to `f19f69e68cdb` ([`bbf3d21`](https://github.com/countzero/ai_basalt/commit/bbf3d21), [`df5b2f7`](https://github.com/countzero/ai_basalt/commit/df5b2f7), [`e2daa74`](https://github.com/countzero/ai_basalt/commit/e2daa74), [`b23a693`](https://github.com/countzero/ai_basalt/commit/b23a693), [`e2269b3`](https://github.com/countzero/ai_basalt/commit/e2269b3))
- Write the tier file in Basalt's version 2 config shape, with no value changed ([`b23a693`](https://github.com/countzero/ai_basalt/commit/b23a693))
- Lock the n-gram table in RAM and size the CPU pool on the P-cores, for faster agent decode and no slow first prompt ([`dab80c8`](https://github.com/countzero/ai_basalt/commit/dab80c8))
- Accept images from other devices only as base64 `data:` URLs, unless `image-url-host` or `image-dir` allow more ([`e2daa74`](https://github.com/countzero/ai_basalt/commit/e2daa74))
- Show the build's progress and time left, and log its warnings under `.tmp\build\` ([`a3d6acd`](https://github.com/countzero/ai_basalt/commit/a3d6acd))
- Measure the tier on `f19f69e68cdb`: chat decode may be 7-12 % slower than on `ca7d07418cdf` ([`406ac3b`](https://github.com/countzero/ai_basalt/commit/406ac3b))

### Added
- Add `experiment.ps1`, which measures the tier with changed engine settings, and `-out` to `benchmark.ps1` ([`dab80c8`](https://github.com/countzero/ai_basalt/commit/dab80c8))

### Fixed
- Name the tokenizer error of packs converted before Basalt `6749fc77`, and its cure, in README.md -> *Update Basalt* ([`e2269b3`](https://github.com/countzero/ai_basalt/commit/e2269b3))

## [2.0.0] - 2026-10-27

_After pulling: stop the server and run `.\update_basalt.ps1 -commit b6125f607ece` in PowerShell 7. It builds the engine of that Basalt commit. Basalt now listens on port 8084: point its clients from port 8083 to 8084._

### Changed
- **Breaking:** Move Basalt to port 8084, so it no longer shares port 8083 with ai_strata ([`ab93dc9`](https://github.com/countzero/ai_basalt/commit/ab93dc9))
- Move Basalt to `b6125f607ece` ([`af72b67`](https://github.com/countzero/ai_basalt/commit/af72b67))

## [1.0.0] - 2026-10-25

_Initial release._

### Added
- Pin Basalt `8d73a3947769` as the submodule `vendor/basalt`, and add `update_basalt.ps1`, which builds its engine ([`0947666`](https://github.com/countzero/ai_basalt/commit/0947666))
- Add the 24 GB VRAM / 192 GB RAM tier for Qwen3.8-Flash-Next UD-IQ4_XS, served from a pack converted from Unsloth's GGUF ([`0947666`](https://github.com/countzero/ai_basalt/commit/0947666))
- Add `start.ps1`, and `benchmark.ps1`, which runs Strata's benchmark suite against the running server ([`0947666`](https://github.com/countzero/ai_basalt/commit/0947666))
- Add the agent rules and the plan-review and release skills ([`0947666`](https://github.com/countzero/ai_basalt/commit/0947666))

[2.12.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.12.0
[2.11.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.11.0
[2.10.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.10.0
[2.9.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.9.0
[2.8.1]: https://github.com/countzero/ai_basalt/releases/tag/v2.8.1
[2.8.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.8.0
[2.7.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.7.0
[2.6.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.6.0
[2.5.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.5.0
[2.4.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.4.0
[2.3.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.3.0
[2.2.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.2.0
[2.1.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.1.0
[2.0.0]: https://github.com/countzero/ai_basalt/releases/tag/v2.0.0
[1.0.0]: https://github.com/countzero/ai_basalt/releases/tag/v1.0.0
