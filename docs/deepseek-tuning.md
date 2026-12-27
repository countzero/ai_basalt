# DeepSeek-V4.1-Flash tuning, 2026-12-23

What was measured and researched to make the DeepSeek tier
(`deepseek-v4.1-flash-1214.stq-2.250bpw.24GB_VRAM_192GB_RAM`) faster. The tier file is unchanged.

## Summary

- The tier's speed is normal for this hardware. The closest community laptop (RTX 5090 Laptop 24 GB,
  Windows) reads 19.4 tok/s, with another pack and another benchmark.
- **Available gain, not used: `route-prior 0.1`.** Chat decodes about 21 % faster (29.1 against 24.0
  tok/s) and agent turns about 15 % (28.2 against 24.6), for 0.0040 more KLD. It changes the model's
  output, so the tier leaves it off for now (decided 2026-12-23). To turn it on, add
  `"route-prior": 0.1` to the tier file's `engine` block and restart the server.
- `route-tail-skip 5` and both flags together are also faster, each at a small quality cost.
- Worker counts, a shorter draft window and a smaller VRAM reserve gave no clear gain. Without
  drafting (`spec 0`) decode is slower.
- A start with too little free RAM drops chat decode to about 9 tok/s. Check for it after every
  quick restart.
- Newer Basalt commits, other engines and faster RAM offer nothing for this tier now.

## Setup

- RTX PRO 5000 Blackwell Laptop 24 GB (110 W limit), 192 GB RAM (4x 48 GB, rated 5600 MT/s, running
  at 4000), Core Ultra 9 285HX (8 P-cores, 16 E-cores), Windows 11, driver 621.40.
- Basalt `b9aacfdb`, one fresh server per setting, `benchmark.ps1` with its default 3 runs.
- Each server loads with the tier's 7168 MiB reserve, answers one short request, then lowers the
  reserve to 1024 MiB, as `start.ps1` does. That gives 880 experts on the card, 22 of 384 per layer.
- Results are in `.tmp\bench\basalt-b9aacfdb5876-deepseek-tune\`, which is not in git.

## Speed

Medians in tok/s, one start per row:

| Setting                                  | Changes output | Chat decode | 16K prompt | Agent decode |
| ---------------------------------------- | -------------- | ----------- | ---------- | ------------ |
| Recorded in `README.md`                  | -              | 24.0        | 2140       | 25.6         |
| Tier as it is                            | -              | 23.7        | 2149       | 24.1         |
| `route-prior 0.1`                        | yes            | 29.1        | 2169       | 28.2         |
| `route-tail-skip 5`                      | yes            | 27.7        | 2164       | 28.4         |
| `route-prior 0.1`, `route-tail-skip 5`   | yes            | 28.6        | 2162       | 30.0         |
| `pool-workers 19`                        | no             | 23.5        | 2150       | 25.5         |
| `pool-workers 23`                        | no             | 23.7        | 2142       | 24.8         |
| Reserve once loaded 512 MiB              | no             | 24.0        | 2147       | 23.9         |
| `spec 4`                                 | no             | 22.7        | 2164       | 25.3         |
| `spec 0`                                 | no             | 21.9        | 2092       | 18.2         |
| Tier as it is, repeated                  | -              | 24.3        | 2147       | 25.1         |
| Tier as it is, repeated                  | -              | 24.1        | 2162       | 24.6         |

- **Noise:** the three runs of the unchanged tier lie within 0.6 tok/s in chat and 1.0 in agent
  decode. The gains of the routing flags, 3.6 to 5.4 tok/s, are well above that.
- **Routing flags:** one run each does not rank the three variants. `route-prior` adds a bonus to
  the score of experts already on the card; `route-tail-skip` drops low-ranked experts that are not.
- **`pool-workers`:** unset, Basalt measures 15 against 23 workers at each start and keeps one. The
  choice changes between starts, but the fixed counts were no faster.
- **`spec 0`:** without the drafter the card holds 1120 experts (28 per layer), which does not make
  up for the lost drafts.
- **Reserve 512 MiB:** the card holds 920 instead of 880 experts (23 per layer), without a clear
  gain. The lowest free VRAM seen fell from about 1.9 to 1.5 GiB. Upstream #1716 reports a large
  slowdown at 256 MiB, so 1024 stays.
- The suite sends temperature 0. Clients that use the server's default, temperature 1, may see
  other gains.

## A start with too little free RAM

Two runs, one of them with the unchanged tier, read about 9 tok/s chat decode and 11 agent decode:

| Run            | Free RAM at start | Experts on the SSD | Experts over PCIe | Chat decode |
| -------------- | ----------------- | ------------------ | ----------------- | ----------- |
| Normal         | 152 GiB or more   | none               | 22 to 31 %        | 23 to 29    |
| Tier as it is  | 147.7 GiB         | 26.1 GiB           | 0 %               | 9.0         |
| `spec 4`       | 138.7 GiB         | 34.9 GiB           | 0 %               | 9.4         |

The likely cause is a restart 12 seconds after the previous server was stopped, before Windows had
released its RAM. That is not proven: another program could have held the RAM.

- After stopping the server, wait until about 160 GiB of RAM is free before starting it again.
- `experts on SSD` in the server log means the start went wrong: stop the server, wait, start again.
- `start.ps1` does not check this, to stay simple.

The two runs do not count for the settings they tested. Both were repeated with enough free RAM and
read 24.1 (tier as it is) and 22.7 tok/s (`spec 4`).

## Quality of the routing flags

`basalt-bench --kld 100` on wikitext, `kv fp8`, about 30 minutes per run:

| Setting                                | KLD mean | Against the two "off" runs | Same top-1 | PPL   |
| -------------------------------------- | -------- | -------------------------- | ---------- | ----- |
| Off, first run                         | 0.2855   | -                          | 83.92 %    | 2.984 |
| Off, last run                          | 0.2847   | -                          | 83.89 %    | 2.982 |
| `route-prior 0.1`                      | 0.2891   | +0.0040                    | 83.71 %    | 2.994 |
| `route-tail-skip 5`                    | 0.2879   | +0.0029                    | 83.58 %    | 2.977 |
| `route-prior 0.1`, `route-tail-skip 5` | 0.2906   | +0.0055                    | 83.71 %    | 2.991 |

- Compared chunk by chunk, all three KLD rises are above the noise (95 % intervals exclude zero
  against both "off" runs). The two "off" runs differ by 0.0008.
- The loss of same top-1 is clear only for `route-tail-skip 5` (-0.3 points).
- `route-prior 0.1` cost about 0.0085 KLD on UD-IQ1_M here, so about half as much on this pack.
- The KLD values are high because the reference `dsv41-bf16-base.kld` is from the older 1017
  checkpoint. Only the differences count.
- `basalt-bench` kept the 7168 MiB reserve, so the card had less room for experts than in the running
  tier, which can change what the flags cost. Wikitext also says little about code and tool calls.

What is known from other packs:

| Source                                | Setting             | Decode                  | KLD              |
| ------------------------------------- | ------------------- | ----------------------- | ---------------- |
| This machine, UD-IQ1_M                | `route-prior 0.1`   | 43 against 34 to 40     | 0.410 from 0.401 |
| Upstream, 32 GB card, UD-IQ1_M        | `route-prior 0.1`   | 82 against 66           | 0.285 from 0.280 |
| Upstream, two cards, UD-IQ1_M         | `route-tail-skip 5` | 111 against 94          | within noise     |
| Upstream, two cards, UD-IQ1_M         | both                | 128 against 94          | within noise     |

Source: `vendor\basalt\docs\precision\deepseek41.md` and `README.md`.

## What limits the speed

- In the engine log, 49 % of expert lookups hit the card, 33 % go over PCIe and 18 % run on the CPU.
- The CPU processes this pack at about 14 GB/s, against 28 GB/s for UD-IQ1_M in the same log
  format. So decoding the compressed weights, not reading them, is the likely limit on the CPU's
  share. RAM speed matters more for the PCIe share.
- During the benchmark the GPU drew about 90 W on average and reached 70 °C; the CPU averaged 2.0 to
  2.8 GHz, well below its turbo clocks. Whether a power or heat limit causes that is not tested.
- 1 of 40 expert layers is not pinned: Basalt's limit here is 141.3 GiB and the experts need 143.0.

## Options that were researched

From web and source research, not measured here:

| Option                         | Finding                                                                               | Verdict               |
| ------------------------------ | ------------------------------------------------------------------------------------- | --------------------- |
| Update Basalt                  | No speed gain for this tier in the 27 newer commits, see below                        | Not needed now        |
| Upstream PR #4116              | Faster STQ kernels on the GPU, open, not bit-identical; most experts are elsewhere    | Watch                 |
| Upstream PR #3646              | Smaller pinning margin on Windows, open; could pin the last layer                     | Watch                 |
| Faster RAM                     | Lenovo limits four 48 GB modules to 4000 MT/s in this laptop, faster modules too      | Not possible          |
| Smaller `max-context`          | The full 1M context takes no expert slots while idle                                  | Leave                 |
| `draft-experts`                | 32 is already the smallest value that keeps the drafter light                         | Leave                 |
| `ple-io ram`                   | The n-gram table needs 150 GiB, which does not fit beside the experts                 | Not possible          |
| Web console                    | An open console cost 8.8 % decode on another machine (upstream #3234)                 | Close it when unused  |
| STQ-1.750bpw v2 pack           | 300 GB download, about twice the KLD (0.183 against 0.091), estimated 31 tok/s        | Only if speed matters |
| STQ-2.750bpw pack              | More accurate, but its experts do not fit in this RAM                                 | Not possible          |
| UD-IQ1_M pack                  | Read 39.9 tok/s here, dropped for its quality                                         | Stay dropped          |
| Delta engine                   | 43 to 45 tok/s on an RTX 3090, but older checkpoint, other pack and lossy routing     | Stay with Basalt      |
| llama.cpp, KTransformers, vLLM | None verified faster at this quality on comparable hardware                           | Stay with Basalt      |
| TCC or MCDM driver mode        | Support on this laptop GPU is unconfirmed                                             | Too risky             |

## Upstream check, 2026-12-23 afternoon

`main` is 27 commits ahead of `b9aacfdb`, up to `9fdf5aa9`; the newest release is still v0.11.0.

- DeepSeek: one change, `9ee78754`, which copies prompt checkpoints between serving slots. This tier
  runs one slot, so it gains nothing.
- Windows: `7c3c504c` fixes a hang of `--kv-disk`, which this tier does not use. Its `ci` run passed.
- All models: `0e9303f9` stops the watchdog from ending the engine during a long read of several
  pictures.
- The rest is for other models, tests and community benchmarks.
- PRs #4116, #4075, #3646 and #3319 are still open.

## Open questions

- Does the speedup of `route-prior 0.1` hold in repeat runs and at temperature 1?
- Does it affect code and tool calls in daily use?
- Would better cooling or another power setting raise the CPU's clocks under load?
