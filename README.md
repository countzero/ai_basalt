# ai_basalt

My [Basalt](https://github.com/jesdga95/basalt) setup, shared between machines: Basalt pinned as a
submodule, plus one run config per hardware tier. For Qwen3.8-Flash-Next it mirrors
[ai_strata](https://github.com/countzero/ai_strata), so both servers can be compared on one
machine; Inkling 2 Mini, Qwen4-35B-A3B, Mistral 5 Nano, Muse Glimmer 1.5 and DeepSeek-V4.1-Flash
run only here. Basalt runs only on NVIDIA Blackwell cards (sm_120). Model files live outside the
repository; each tier file names their paths.

## Usage

Start the server:

```
pwsh -NoExit -File <repo>\start.ps1
```

`<repo>` is where you cloned this repository. With several tier files, name one with
`-tier <tier>`. `start.ps1` checks that the engine is built, that the tier file's model exists and
that port 8084 is free; it never stops another server on it. ai_strata keeps port 8083, and each
tier file reports the model name of the matching ai_strata tier (`alias`), so a client switches
servers by its port alone. A tier without one reports `<model>-<quant>` from its file name, such as
`inkling-2-mini-nvfp4-mx8`. A tier file sets `"host": "0.0.0.0"`, so every device
on the network can use the server. A tier file sets no API key: clients need none, and the server
warns about it once at start. Images from other devices must come as base64 `data:` URLs; an image
URL or file path from them gets a 400 unless its host is listed in `image-url-host` or its folder
in `image-dir`, which the tier files leave unset.

## Tiers

Medians of Strata's `tools\strata_bench.py` (default suite, copied into `tools\strata`) against a
running server, 3 runs per row: Basalt through `.\benchmark.ps1`, Strata through ai_strata's, one
server at a time.

| Tier file                                                   | Hardware                                                  | Server            | Chat decode | 16K prompt  | Agent decode | Agent cache hit |
| ----------------------------------------------------------- | --------------------------------------------------------- | ----------------- | ----------- | ----------- | ------------ | --------------- |
| `mistral-5-nano.mxfp4.24GB_VRAM_192GB_RAM`                  | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 168.1 tok/s | 6232 tok/s  | 206.1 tok/s  | 69.2 %          |
| `muse-glimmer-1.5.nvfp4.24GB_VRAM_192GB_RAM`                | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 148.2 tok/s | 4842 tok/s  | 123.6 tok/s  | 72.1 %          |
| `qwen3.8-flash-next.unsloth-ud-iq4_xs.24GB_VRAM_192GB_RAM`  | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 76.7 tok/s  | 3729 tok/s  | 116.9 tok/s  | 71.2 %          |
| `qwen3.8-flash-next.unsloth-ud-iq4_xs.24GB_VRAM_192GB_RAM`  | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Strata v0.2.9     | 74.7 tok/s  | 2780 tok/s  | 84.4 tok/s   | 69.1 %          |
| `inkling-2-mini.nvfp4-mx8.24GB_VRAM_192GB_RAM`              | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 155.2 tok/s | 6695 tok/s  | 153.7 tok/s  | 69.2 %          |
| `qwen4-35b-a3b.nvfp4.24GB_VRAM_192GB_RAM`                   | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 262.6 tok/s | 12384 tok/s | 670.9 tok/s  | 70.7 %          |
| `deepseek-v4.1-flash-1214.ud-iq1_m.24GB_VRAM_192GB_RAM`     | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 40.0 tok/s  | 1913 tok/s  | 43.2 tok/s   | 71.2 %          |
| `deepseek-v4.1-flash-1214.stq-2.250bpw.24GB_VRAM_192GB_RAM` | RTX PRO 5000 Blackwell Laptop 24 GB, 192 GB RAM, 24 cores | Basalt `1c24873e` | 22.8 tok/s  | 2158 tok/s  | 26.5 tok/s   | 71.2 %          |

The Basalt rows ran on 2026-12-22, the DeepSeek ones on 2026-12-23, one fresh start per tier, on
mains with Windows' Balanced plan in "Best performance" mode. On `47f8ea32`, also on 2026-12-22,
they read 149.1, 6276, 167.9 and 69.2 % (Nano), 143.2, 4514, 135.6 and 72.1 % (Glimmer), 74.8,
3673, 122.1 and 71.2 % (Flash-Next), 151.4, 6803, 154.2 and 69.2 % (Inkling) and 274.0, 12369, 711.1 and 70.7 % (Qwen4 NVFP4). Three more
starts of Glimmer on `1c24873e` read 150.0-153.0 chat, 4805-4837 16K prompt and 124.4, 130.3 and
134.0 agent decode: its prompt gain holds, its lower agent decode is mostly spread. Nano's higher
decode comes from one run. On `8cbd17c7` they read 143.9, 5764, 169.5 and 69.2 % (Nano), 139.5,
4515, 114.5 and 72.1 % (Glimmer), 77.2, 3660, 138.6 and 71.2 % (Flash-Next), 152.7, 6720, 163.7
and 69.2 % (Inkling) and 251.4, 12591, 469.2 and 70.7 % (Qwen4 NVFP4). The evening before the
update, `experiment.ps1` (5 runs, first and last start) read `8cbd17c7` at 272.6 and 265.0 chat,
12500 and 12252 16K prompt and 661.8 and 663.9 agent decode (Qwen4), and 141.8 and 141.0, 5759 and
5740, 175.3 and 177.6 (Nano): Qwen4's gain over the old row is mostly run-to-run spread, while
Nano's 16K prompt gain (+9 %, its runs spanned 5714-5806) and Glimmer's agent decode (+18 %, the
upstream drafting work) hold. Flash-Next's agent decode (122.1, 96-163 within the run) is inside
its known spread. On `d5c37c57` they read 69.4, 3635, 87.4 and 71.2 % (Flash-Next),
153.5, 6786, 160.4 and 69.2 % (Inkling) and 241.0, 11398, 571.9 and 70.7 % (Qwen4 NVFP4); Qwen4's
agent turns range from 231 to 670 tok/s within one run, so its agent median moves more than the
other columns. On `af6ccdb2` they read 76.1, 3414, 114.8 and 71.0 % (Flash-Next), 132.7, 7549,
150.4 and 67.7 % (Inkling), 202.8, 11729, 539.6 and 70.7 % (Qwen4 NVFP4), and 144.1, 6778, 383.2
and 70.7 % (Qwen4 IQ4_XS). Flash-Next was slower on `d5c37c57` (a second start read 71.0 chat and
92.8 agent decode, against 76.6 and 115.5 on `31116312`); on `8cbd17c7` it is faster than both.

Mistral 5 Nano, Muse Glimmer 1.5 and Inkling 2 Mini write a short thinking block even when the
suite asks for none (Nano maps `none` to `low`). The server lets it use half of the suite's 100-
and 64-token caps (`answer-room auto`), so their chat and agent decode count thinking tokens, and
their agent sessions re-read 319, 312 and 309 tokens instead of Qwen's 5: the suite sends earlier
replies back without their thinking, so each turn re-reads the previous reply. Nano keeps 47.7 GiB
of experts in RAM and 183 of 512 per layer on the card; Glimmer, a dense model, sits on the card
whole (16.3 GiB). Upstream reads 11,620 tok/s at 16K for Nano and 10,268 for Glimmer on an RTX
5090 at 400 W; an RTX 5090 Laptop 24 GB read Glimmer at about 5,100 tok/s (upstream #3307). Nano's
short prompt reads are slower with experts in RAM (upstream #3316 and #3476; open PR #3453).

The Nano tier runs `kv fp8`, upstream's default. Against `int8` (`experiment.ps1`, 5 runs,
`8cbd17c7`) `int8` decoded chat at 131.8 against 143.3 and 139.5 tok/s (`fp8` first and last),
read 4K prompts at 3179 against 3639 and 3605 and 16K prompts at 5667 against 5752 and 5767, and
decoded agent turns at 180.7 against 168.4 and 171.2, within that metric's spread.

The DeepSeek tiers set `vram-reserve-mib` 7168. Without it the start pins experts until CUDA fails
for good: `host VMM rollback on CUDA0 at 112.76 GiB`, then `cudaDeviceSynchronize: out of memory`.
A pinning test without Basalt shows why the reserve helps: with 6.6 GiB of VRAM free or more, this
machine pinned 152 GiB of RAM, with 4.6 GiB or less only 130 GiB. Why the driver does that, and why
Basalt already fails at 113 GiB, is open. With the reserve every expert is in RAM and none on the
SSD: 123 GiB for UD-IQ1_M, all of it pinned, and 143 GiB for STQ, with 1 of 40 layers unpinned. The
card holds copies of 16 (UD-IQ1_M) and 9 (STQ) of 384 experts per layer. `resident-budget-gib` 110
also starts, but reads the rest from the SSD (chat decode, 16K prompt and agent decode in tok/s, on
`1c24873e`):

| Pack         | Setting                    | Chat decode | 16K prompt  | Agent decode |
| ------------ | -------------------------- | ----------- | ----------- | ------------ |
| UD-IQ1_M     | `vram-reserve-mib` 7168    | 33.8        | 2233        | 44.9         |
| UD-IQ1_M     | `resident-budget-gib` 110  | 22.0 / 23.6 | 1802 / 1801 | 37.6 / 28.6  |
| STQ-2.250bpw | `vram-reserve-mib` 7168    | 19.9        | 2093        | 19.6         |
| STQ-2.250bpw | `resident-budget-gib` 110  | 9.7         | 1873        | 11.5         |

Only loading needs that reserve. Once the model is loaded, `start.ps1` sends one short request and
lowers the reserve to 1024 MiB with `POST /v1/vram`, so the card holds more experts: 32 instead of
13 per layer (UD-IQ1_M) and 22 instead of 7 (STQ) at the full context. Basalt loads with the tier
file's reserve again after an unload, then applies the lower one by itself. `experiment.ps1` and a
direct `basalt serve` do not lower it. Medians per fresh start in tok/s, on `1c24873e`; the STQ rows
at 262144 are one server whose reserve was changed while it ran, 7168 first and last:

| Pack         | `max-context` | Reserve once loaded | Chat decode        | 16K prompt         | Agent decode       |
| ------------ | ------------- | ------------------- | ------------------ | ------------------ | ------------------ |
| UD-IQ1_M     | 1048576       | 7168                | 33.5 / 34.6        | 2246 / 2286        | 41.7 / 31.1        |
| UD-IQ1_M     | 1048576       | 5000                | 36.1 / 39.0        | 2194 / 2195        | 40.9 / 34.5        |
| UD-IQ1_M     | 1048576       | 1024 (the tier)     | 43.0 / 43.7 / 40.0 | 1894 / 1910 / 1913 | 44.8 / 60.9 / 43.2 |
| UD-IQ1_M     | 262144        | 7168                | 34.0 / 35.4        | 2279 / 2290        | 32.8 / 32.8        |
| STQ-2.250bpw | 262144        | 7168                | 19.4 / 18.2        | 2112 / 2128        | 19.4 / 18.3        |
| STQ-2.250bpw | 262144        | 1024                | 23.9               | 2156               | 26.3               |
| STQ-2.250bpw | 1048576       | 1024 (the tier)     | 22.9 / 22.8        | 2167 / 2158        | 22.8 / 26.5        |

UD-IQ1_M gains about a quarter in chat and reads a 16K prompt about 16 % slower; STQ gains about a
fifth in chat and reads no slower. UD-IQ1_M's agent decode moves too much between starts for a
figure. An agent turn's first token takes about 0.35 s longer than at 262144 with 7168 (2.4 against
2.1 s, UD-IQ1_M).

Both tiers run the model's full context of 1,048,576 tokens. Each found a code hidden in a prompt
of 971,063 tokens (UD-IQ1_M in 10.2 minutes, STQ in 10.9) and read an image, with at least 1.9 GiB
of VRAM free. Those prompts repeat 20 words, and the suite's 16K prompts repeat text too, so the
n-gram table's rows are in memory after the first one. New text reads slower: source code and docs
of 195,000 to 236,000 tokens read at 446-826 tok/s (STQ) and 567-1107 (UD-IQ1_M), and the first 16K
prompt after start at about 700. At those speeds a full context of new text takes about 15 to 40
minutes.

`route-prior 0.1`, which prefers experts already on the card, is left off. With 5000 MiB kept free it
decoded chat at 43.3 and 43.9 tok/s against 34.5, 37.8 and 40.1 without it, but on wikitext (100
chunks, UD-IQ1_M, `dsv41-bf16-base.kld` of `jesdga/basalt-kld-bases`, reserve 7168) it cost quality:

| `route-prior` | KLD mean        | Same top-1      | PPL           |
| ------------- | --------------- | --------------- | ------------- |
| off           | 0.4007 / 0.4020 | 80.25 / 80.25 % | 3.382 / 3.390 |
| 0.1           | 0.4099          | 79.75 %         | 3.424         |

Paired by chunk against the two runs without it, that is 0.0092 and 0.0079 KLD more (95 % intervals
0.0062-0.0122 and 0.0046-0.0113), about twice upstream's figure from a 32 GB card. The reference is
the older 1017 checkpoint, so only the differences count. `pool-workers` 15 and 19 and `spec` 3 and 4
gave no clear gain (one run each); `spec 0` decoded slower.

STQ is the more accurate pack. On wikitext upstream reads PPL 2.973 for STQ-2.250bpw and 3.375 for
UD-IQ1_M, where the unquantized model reads 2.800 (`vendor\basalt\docs\precision\deepseek41.md`; the
STQ figures are its author's). Their KLD figures use different references and do not compare.
STQ's quality was not measured here.

The Basalt rows ran on driver 621.40, the Strata row on 597.30. The Flash-Next Basalt row is the
official UD-IQ4_XS pack; the Strata row reads Unsloth's August GGUF, which the pack converted here
before read as well. On `51fc0c1b` that converted pack read 75.0 tok/s chat decode, 3514 tok/s
16K prompt and 120.5 tok/s agent decode, and Inkling (the NVFP4-q8 pack) 143.4, 7265 and 486.3.
Agent decode varies by turn and by run (96-120 tok/s as the median of earlier Flash-Next runs). The
first benchmark after start is the one recorded: later ones on the same server read Flash-Next's
chat decode anywhere in 54-70 tok/s. Without `"ple-io": "ram"` the first prompt after start reads
at about 2090 tok/s.

Flash-Next packs on this tier, Basalt `af6ccdb2`, one speed run each (two for the last three
rows); quality on wikitext (100 chunks, `flashnext-bf16-base.kld` of `jesdga/basalt-kld-bases`,
`kv int8`, `ple-io ram`; the BF16 base reads PPL 3.2733):

| Pack                                  | File     | Chat decode | 16K prompt  | Agent decode | KLD mean | Same top-1 | PPL   |
| ------------------------------------- | -------- | ----------- | ----------- | ------------ | -------- | ---------- | ----- |
| UD-IQ4_XS, official (the tier)        | 97.6 GB  | 76.1        | 3414        | 114.8        | 0.0812   | 90.56 %    | 3.229 |
| UD-IQ4_XS, converted from August GGUF | 97.7 GB  | 76.1 / 75.0 | 3503 / 3514 | 103.7 / 95.8 | 0.1012   | 89.75 %    | 3.452 |
| NVFP4-DQ8                             | 132.4 GB | 58.3 / 59.2 | 4461 / 4482 | 87.3 / 84.2  | 0.0567   | 92.09 %    | 3.300 |
| UD-Q4_K_XL                            | 115.3 GB | 45.5 / 45.0 | 3115 / 3105 | 71.4 / 64.1  | 0.0492   | 92.75 %    | 3.320 |

Unsloth replaced its UD-IQ4_XS GGUF on 2026-11-04 ("Better UD 3.1 quants", four files instead of
three); the official pack is built from that upload, the converted one from the August upload,
with the same imatrix and converter settings otherwise. The official figures match upstream's
(0.0818, 90.52 %), as do NVFP4-DQ8's (0.0561) and UD-Q4_K_XL's (0.0496). NVFP4-DQ8 is the most
accurate pack that decodes near the tier: 30 % less KLD for 23 % slower chat decode.

Inkling's agent decode fell from 486.3 to about 150 tok/s with Basalt 0.7.0, on either pack (two
runs each: 150.4 and 144.0 for NVFP4-MX8, 156.3 and 144.7 for NVFP4-q8), and an agent session
re-reads 861 tokens instead of 5 (309 on `8cbd17c7`). Since upstream `0162223f6` (#980, first in
0.7.0) Inkling writes a short thinking block at `reasoning_effort: "none"`; the server caps it at
half the 64-token turn and then wraps up, so each agent turn runs as three engine requests (32
thinking tokens, 1, then 29 answer tokens). `51fc0c1b` banned the thinking block instead, which
let prompt-lookup drafts carry the agent turns, which quote the files they were sent, to about
81 % acceptance and up to 533 tok/s; that ban was a bug, as the model then stopped without its
tool call. Chat decode and prompts held.

The Inkling tier takes the official NVFP4-MX8 pack. Against the NVFP4-q8 pack converted here (two
runs each, alternating) it read 16K prompts at 7549 and 7577 instead of 7212 and 7190 tok/s and
decoded within the noise; on wikitext (100 chunks, `inkling2-bf16-base.kld` of
`jesdga/basalt-kld-bases`, `kv fp8`) both score the same: KLD 0.00431 against 0.00434, same top-1
97.05 against 97.09 %.

Before `8cbd17c7` the Qwen4-35B-A3B row ran through `experiment.ps1` (baseline arm only, the first
benchmark after start). An IQ4_XS tier, converted from the GGUF that the llama.cpp setup runs, was dropped on
2026-12-21: on `d5c37c57` it read 177.3 tok/s chat decode, 7317 tok/s 16K prompt and 422.7 tok/s
agent decode. The official NVFP4 pack decodes 41 % faster than the IQ4_XS pack
and reads the 16K prompt 73 % faster: all but 2 of its 10,240 experts sit on the card, and the
prompt path runs NVFP4 experts as FP4 products. The IQ4_XS GGUF under llama.cpp b13016 (MTP depth 1,
ctx 131072) read 131.4 tok/s chat decode, 3118 tok/s 16K prompt, 167.4 tok/s agent decode and
70.7 % agent cache hit with the same suite. Chat decode depends on the question with DFlash 2: one
of the three reads about twice the other two in every run.

Quality against the BF16 model, Basalt's quality suite (`jesdga/basalt-quality-v2`, assistant
rows, 417 conversations, 205,459 rows, `--kv int8 --ple-io ram`, max context 34000), same build:

| Pack             | KLD mean        | Same top-1     | PPL ratio |
| ---------------- | --------------- | -------------- | --------- |
| NVFP4 (official) | 0.0716 ± 0.0036 | 93.70 ± 0.24 % | 1.0460    |
| IQ4_XS           | 0.0692 ± 0.0037 | 93.74 ± 0.25 % | 1.0458    |

Paired on the same rows, NVFP4 is 0.0024 ± 0.0007 KLD behind and level on top-1
(-0.04 ± 0.06 points). Upstream's figures for the official pack, from an RTX 5090, are 0.0721 and
93.71 %. Likely part of the gap is the n-gram table, Q8_0 in the IQ4_XS pack and IQ4_NL in the
official one (10.7 GiB in RAM against about 20 GiB): upstream measured IQ4_NL at 0.0013 KLD more. An IQ4_XS pack with an int8 output head from the BF16
checkpoint and Basalt's draft vocabulary decoded within the noise of the plain one (150.3 chat,
392.6 agent, 6658 tok/s 16K prompt) and scored 0.0001 KLD worse, so the tier leaves both out.

The Inkling tier runs `kv fp8`. Against `fp16` (`experiment.ps1`, 5 runs, same session, Basalt
`a388da24`) it read 16K prompts at 4703 instead of 3641 tok/s, decoded agent turns at 158.1
instead of 136.5 tok/s and answered a chat question in 0.18 instead of 0.49 s. With `fp16` the
engine plans for the full context and keeps 276 of the 3,072 experts in RAM, so every 4,096-token
prompt chunk copies them over the bus again; with `fp8` every expert sits on the card until a
conversation's caches need the room. `fp8` costs a little quality: on wikitext (100 chunks,
NVFP4-MX8, `af6ccdb2`) KLD 0.00431 against 0.00281 with `fp16`, same top-1 97.05 against 97.78 %;
the `fp16` figure matches upstream's 0.00305 and 97.76 %. Upstream finds needles at 131K and 400K
with `fp8`. A shorter context gained little more there: `max-context` 131072
and 65536, the latter without any expert in RAM, read 16K prompts at 4814 and 4850 tok/s, where
`51fc0c1b` reads 7265 at the full context (an RTX 5090 reads 12,310). `spec 4` and
`vram-reserve-mib`, which Inkling does not read, changed nothing. On `a388da24` Inkling re-read
325 tokens per agent session; on `51fc0c1b` it re-reads 5, as Qwen does.

## Intelligence

[Artificial Analysis](https://artificialanalysis.ai/leaderboards/models) Intelligence Index v5.1,
read on 2026-12-23, higher is better. The scores are for the original models at the
thinking level in the table, not from the packs here. A compressed pack may score lower, most of
all DeepSeek's UD-IQ1_M.

| Model                    | Thinking level | Intelligence Index |
| ------------------------ | -------------- | ------------------ |
| DeepSeek-V4.1-Flash 1214 | max            | 38                 |
| Mistral 5 Nano           | max            | 33                 |
| Muse Glimmer 1.5         | xhigh          | 31                 |
| Qwen4-35B-A3B            | xhigh          | 24                 |
| Inkling 2 Mini           | not stated     | 19                 |
| Qwen3.8-Flash-Next       | -              | none in v5.1       |

Qwen3.8-Flash-Next has only a score from the older v5.0.2, 28.2
([source](https://www.mykolaaleksandrov.dev/posts/2026/12/glimmer-nano-vs-qwen4-flash-next)), which
does not compare with v5.1: that version reads about 3 points lower on average.

## Try other engine settings

`.\experiment.ps1` measures the tier with changed engine settings, one arm at a time: the tier as
it is (first and last), `ple-io ram`, `pool-affinity p-cores`, `vram-reserve-mib 700`,
`kv-resident 32768`, and `custom` with the settings given as `-custom @{ "name" = value }`. It
starts each arm from a throwaway config under `.tmp\bench\experiment-<date>\` on `127.0.0.1` in a
hidden window, and stops it afterwards. It refuses to start while port 8084 is taken or another
program uses the GPU, and never stops a server it did not start. `-check` only writes and checks
the configs; `-arms baseline,pleram` runs a part. `summary.md` in the run folder holds the table.

`vram-reserve-mib 700` and `kv-resident` gave no clear gain, and both change which experts the GPU
rounds. `relaxed-drafting 0.5` (`basalt-bench`, sampled fixtures, two runs each) raised draft
acceptance by up to 4 points but decode speed only within the noise. It changes the sampled
output, so the tier leaves it off.

## Measure quality

`basalt-bench --quality` scores a pack against a stored BF16 reference: mean KLD, same top-1 and
PPL ratio over the assistant rows, with error bars from resampling whole conversations. The
references are in `jesdga/basalt-quality-v2`, one folder per model; it needs the GPU free. In
`<repo>`:

```
hf download jesdga/basalt-quality-v2 --repo-type dataset --include "qwen4-35b-a3b/ref_qwen4_35b_assistant.safetensors" --local-dir .tmp\quality
.\vendor\basalt\bin\basalt-bench.exe --model <pack> --quality .tmp\quality\qwen4-35b-a3b\ref_qwen4_35b_assistant.safetensors --quality-max-context 34000 --kv int8 --ple-io ram --logs .tmp\quality\<name>
```

`--smoke` scores 21 conversations in about a minute; the full set takes about 10 minutes on the
24 GB tier. Two packs compare tighter on the same rows: `vendor\basalt\tools\quality_suite\score.py
<ref> --basalt <A files> --basalt2 <B files>` takes one rows file per conversation, where
`basalt-bench` writes one `quality_rows.txt` for all of them. Conversation c holds its length minus
1 minus its first scored position rows, in reference order. The scorer needs `safetensors`, which
Basalt's venv lacks.

## New machine

Needs Visual Studio 2022 with *Desktop development with C++*, the CUDA Toolkit 13 or newer with
its `bin\x64` on the PATH, and PowerShell 7. Python is optional: the build makes
`vendor\basalt\.venv` with uv (the one on the PATH, else one it downloads), which installs a
Python 3.12 or newer when the machine has none.

1. `git clone --recurse-submodules <url of this repository> <repo>`
2. `.\update_basalt.ps1 -commit (git -C vendor\basalt rev-parse HEAD)`: it creates
   `vendor\basalt\.venv` and builds the engine into `vendor\basalt\bin\` (the first build takes
   a long time). The build records the checkout's path: after moving `<repo>`, run it again.
3. Build the model pack as *Model pack* says, and copy the nearest tier file to a new tier name.
4. Optional, needs administrator rights: grant your account *Lock pages in memory*
   (`secpol.msc` -> *Local Policies* -> *User Rights Assignment*), then sign out and in. No account
   holds it by default. It does not give this tier large pages: the experts it keeps in RAM are
   ordinary memory registered with the driver, which stays in 4 KiB pages. Strata uses the
   privilege.

## Model pack

Basalt reads one `.basalt` file per model and loads no GGUF: a tier's pack is converted here or
downloaded.

### Qwen3.8-Flash-Next

The tier downloads the official UD-IQ4_XS pack (97.6 GB), built from Unsloth's UD 3.1 GGUF of
2026-11-04, SHA-256 `e277c4326319f578b4095aecef2eb3c18efa58e01d7249af63570835ba8a9850`:

```
hf download jesdga/Qwen3.8-Flash-Next-Basalt Qwen3.8-FN-UD-IQ4_XS.basalt --local-dir <models>\basalt
```

The tier used to convert Unsloth's August GGUF, which ai_strata still reads, so its quality was
ai_strata's: KLD 0.1012 against the official pack's 0.0812 (*Tiers*). The steps below convert a
GGUF of this model, with the drafter and draft vocabulary of the official repository; they were
run on the August upload, whose first file is `-00001-of-00003`.

1. Download the converter inputs (about 6 GiB) next to the GGUF:

   ```
   hf download jesdga/Qwen3.8-Flash-Next-Basalt --include "convert/mtp/*" --local-dir <models>\basalt
   hf download jesdga/Qwen3.8-Flash-Next-Basalt convert/draft_vocab.bin --local-dir <models>\basalt
   ```

2. Convert (90.3 GiB, about 12 minutes). In `vendor\basalt`:

   ```
   .\.venv\Scripts\python.exe tools\convert\convert.py --gguf <models>\UD-IQ4_XS\Qwen3.8-Flash-Next-UD-IQ4_XS-00001-of-00003.gguf --mmproj <models>\mmproj-BF16.gguf --mtp-source <models>\basalt\convert\mtp --mtp-dense <models>\basalt\convert\mtp\rt\dense.bin --draft-vocab <models>\basalt\convert\draft_vocab.bin --compat-bf16 --name "Qwen3.8-Flash-Next UD-IQ4_XS" --out <models>\basalt\Qwen3.8-FN-UD-IQ4_XS.basalt
   ```

   `--compat-bf16` converts the hyper-connection matrices, which the GGUF stores as Q8_0, to the
   BF16 the engine reads, and the converter writes the pack's `hc8` section from them: the table the
   engine used to compute at every start. The converter still warns that a self-converted pack is
   slower than an official one, which it says of a pack without the official drafter; this one
   copies it. The expert profile is no longer a converter input: the engine ships it as
   `data\profiles\qwen4exp-48x512.prof`.

### Qwen4-35B-A3B

The tier downloads the official pack (34.4 GB: calibrated NVFP4 experts, int8 dense
projections and head, FP8 hyper-connections, IQ4_NL n-gram table, MTP and DFlash 2 drafters, draft
vocabulary), SHA-256 `bf3508be2b110236fe6142182821ef774a7dce3fa18f0c5dc94cd7c49d2531fb`:

```
hf download jesdga/Qwen4-35B-A3B-Basalt Qwen4-35B-A3B-NVFP4.basalt --local-dir <models>\basalt
```

`hf download` stalled twice here with no connection open and no bytes written. `curl` resumes
and shows its progress; check the hash before use:

```
curl.exe -L -C - -o <models>\basalt\Qwen4-35B-A3B-NVFP4.basalt https://huggingface.co/jesdga/Qwen4-35B-A3B-Basalt/resolve/main/Qwen4-35B-A3B-NVFP4.basalt
(Get-FileHash <models>\basalt\Qwen4-35B-A3B-NVFP4.basalt -Algorithm SHA256).Hash
```

### Inkling 2 Mini

Thinking Machines released Inkling 2 Mini only in NVFP4 and MXFP8, the precision it was trained
in; there are no BF16 weights. The tier downloads the official pack (19.6 GB), which keeps both
the NVFP4 experts of layers 0-19 and the MXFP8 experts of layers 20-23 bit for bit, SHA-256
`28ec70723feaa037942a02f55b9d5e898276f3e62a3b1fa083745f932a041b99`:

```
hf download jesdga/Inkling-2-Mini-Basalt Inkling-2-Mini-NVFP4-MX8.basalt --local-dir <models>\basalt
```

The converter here writes the older NVFP4-q8 form instead: it rounds the MXFP8 experts and the
attention projections to Q8_0 and takes the drafter, vision encoder, tokenizer and template from
the release. It scores the same and reads prompts about 5 % slower (*Tiers*). Needs Basalt 0.5.5
(`ff0b978d`) or later:

1. Download the release (20.2 GB, 14 files) at its first commit, which the official pack was built
   from, into a folder named `Inkling-2-Mini`, whose name the pack records:

   ```
   hf download thinkingmachines/Inkling-2-Mini --revision 1fb4134b9a74f9681054f4ef82e4bf1f458a2337 --local-dir <models>\Inkling-2-Mini
   ```

   Not with `git clone`: Git for Windows sets `core.autocrlf=true` and writes the release's text
   files, the chat template among them, with Windows line endings, which the converter copies into
   the pack. A clone needs `git -c core.autocrlf=false clone`.

2. Convert (18.4 GiB, about 2.5 minutes). The converter puts its temporary files in `%TEMP%`. In
   `vendor\basalt`:

   ```
   $env:TEMP = $env:TMP = (New-Item -ItemType Directory -Force <repo>\.tmp\convert).FullName
   .\.venv\Scripts\python.exe tools\convert\convert.py --checkpoint <models>\Inkling-2-Mini --name "Inkling 2 Mini" --out <models>\basalt\Inkling-2-Mini-NVFP4-q8.basalt
   ```

The pack is then byte for byte the earlier official NVFP4-q8 file (SHA-256
`f7b4e5f8e17681c4735a7dfc51ffd8e805c44184fad4e1778b13187d79dc3787`). The release's next commit,
`ed40e7da`, only adds `"dtype"` to `config.json`, which the converter does not read but records in
`meta`: from it the file hash differs.

### Mistral 5 Nano

Mistral released Mistral 5 Nano (95.2B parameters, 6.7B active) as a preview, under the Mistral 5
Ecosystem Open-Weight License: a modified MIT that requires a separate agreement for a
model-as-a-service business or an organization with more than $1B annual revenue. The tier
downloads the official pack (59.2 GB: the release's MXFP4 experts bit for bit, MXFP8 projections,
the MTP drafter and the vision encoder), SHA-256
`a4112e8130f4ac34979a4e3b41ef93327786e5cb85a8ccc64d8a25a653fcc200`. Needs Basalt 0.9.0
(`e013a79b`) or later:

```
curl.exe -L -C - -o <models>\basalt\Mistral-5-Nano\Mistral-5-Nano-Preview-MXFP4.basalt https://huggingface.co/jesdga/Mistral-5-Nano-Basalt/resolve/main/Mistral-5-Nano-Preview-MXFP4.basalt
```

The connection dropped once here: run the line again and `-C -` resumes. The experts sit in
page-locked RAM and the card holds copies of as many as fit beside the caches.

### Muse Glimmer 1.5

Meta's Muse Glimmer 1.5 is a dense 30B model (Apache 2.0). The tier downloads the official NVFP4
pack (19.3 GB: Meta's quantization-aware NVFP4 weights, the DFlash 2 drafter and the vision
encoder), SHA-256 `81e22de281e86879333edc91f5a0b1c9e0bbd98c58f9a6da013921260cab385e`. Needs
Basalt 0.10.0 (`a4cfc94f`) or later:

```
curl.exe -L -C - -o <models>\basalt\Muse-Glimmer-1.5\Muse-Glimmer-1.5-30B-NVFP4.basalt https://huggingface.co/jesdga/Muse-Glimmer-1.5-Basalt/resolve/main/Muse-Glimmer-1.5-30B-NVFP4.basalt
```

The whole model sits on the card; nothing goes to RAM but the vision encoder. `--gpu-plan` on
`8cbd17c7` puts the weights and drafter at 16.6 GiB and the largest `int8` context that starts at
575,488 tokens; vision takes about 356 MiB more than the plan counts (upstream issue #3766), so
the tier's 262,144 leaves room.

### DeepSeek-V4.1-Flash

Two tiers run the 1214 checkpoint (MIT). UD-IQ1_M is the faster one, STQ-2.250bpw the more
accurate one (*Tiers*). Either fills the RAM, so only one runs at a time.

The official UD-IQ1_M pack (260.0 GB: Unsloth's weights, the DSpark drafter and the vision
encoder), SHA-256 `2417c22e6485749cff27a308d6816ef6a02f1ca95412877e2110f5709846b4c3`:

```
curl.exe -L -C - -o <models>\basalt\DeepSeek-V4.1-Flash-1214\DeepSeek-V4.1-Flash-1214-UD-IQ1_M.basalt https://huggingface.co/jesdga/DeepSeek-V4.1-Flash-1214-Basalt/resolve/main/DeepSeek-V4.1-Flash-1214-UD-IQ1_M.basalt
```

The community STQ-2.250bpw pack (334.1 GB), SHA-256
`970aba8080fb9cc0414af9ea0dc1790bdf2a9537a33a903c547645d4f7e95fb0`:

```
curl.exe -L -C - -o <models>\basalt\DeepSeek-V4.1-Flash-1214\DeepSeek-V4.1-Flash-1214-STQ-2.250bpw.basalt https://huggingface.co/florian862-art/DeepSeek-V4.1-Flash-1214-STQ-Basalt/resolve/main/DeepSeek-V4.1-Flash-1214-STQ-2.250bpw.basalt
```

Both read their n-gram table from the SSD (`ple-io direct`).

## Update Basalt

1. Stop the server.
2. `.\update_basalt.ps1`, or `.\update_basalt.ps1 -commit <sha|main>`. Without `-commit` it takes
   the newest commit of upstream's `main` whose `ci` run passed. It checks out the commit in
   `vendor\basalt` and builds the engine and, with uv, its Python packages (the old `bin\` goes to
   `build\bin.previous\`). The build shows one progress line with the time left, predicted from
   the previous build's step times, and only errors; the full compiler output, warnings included,
   goes to `.tmp\build\basalt-<commit>.log`. Read the changes it links: upstream renames and
   removes settings, and an unknown key in a tier file stops the server.
3. Start, check that the model loads, and run `.\benchmark.ps1`. A start that refuses the pack's
   `.basalt` version names its migration in `vendor\basalt\tools\migrations\`: migrate the pack,
   do not re-convert it, and keep room for a second copy of the file; the weights are copied byte
   for byte. A start that refuses a tier file's config version names its migration there too: run
   it on every tier file and replace the tier file with its output, under the same name. A start
   that stops with `merge 0 names a token outside the vocabulary: 'Ġ Ġ\r'` means a pack converted
   before Basalt `6749fc77`, whose tokenizer has Windows line endings: convert it again as *Model
   pack* says, with `--force`. The benchmark writes to
   `.tmp\bench\basalt-<commit>\` and prints the numbers for *Tiers*; `-compare .tmp\bench\<older
   folder>` puts an earlier run beside it, also one of ai_strata. VRAM taken by other programs
   lowers the numbers: when they differ from the old row, run the old commit in the same session
   before calling it a regression. Put the numbers in *Tiers*.
4. `git add vendor/basalt presets README.md` and commit as "Update Basalt to <short sha>".

Rollback: `git checkout <last commit> -- presets`, then
`.\update_basalt.ps1 -commit (git ls-tree <last commit> vendor/basalt).Split()[2]`.
