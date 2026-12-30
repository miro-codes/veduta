<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/wordmark-dark.svg">
    <img src="assets/wordmark-light.svg" height="130" alt="Veduta">
  </picture>
</p>

**Type a sentence, get a place you can walk around in.** On your own computer, on the processor, without a graphics
card. Written in [Blood](https://blood-lang.org).

![Three views into the same painted alley: from the start, from the right, and a few steps further in](assets/alley.webp)

<sub>*a narrow alley in an old japanese town at night, lanterns, rain*: one painted picture, seen from three spots.</sub>

[Sanguine](https://github.com/miro-codes/sanguine) paints the picture. Veduta then works out how far away everything
in it is, paints what is hidden behind the things in front, and puts it all into a single HTML file. Open it in a
browser and walk in. It also works with a photo of your own.

## Install it

**Linux or Mac.** Open a terminal, paste this line and press Enter:

```bash
curl -fsSL https://raw.githubusercontent.com/miro-codes/veduta/main/install.sh | sh
```

**Windows 10 or 11.** Open PowerShell, paste this line and press Enter:

```powershell
irm https://raw.githubusercontent.com/miro-codes/veduta/main/install.ps1 | iex
```

You would rather not paste lines into a terminal? Take the file for your computer from the
[releases](https://github.com/miro-codes/veduta/releases/latest), unpack it and start `veduta`. macOS and Windows then
warn you, because they do not know the program yet. With the lines above, they do not.

**The first start takes a few minutes.** Veduta then fetches its three models from the pages of their authors (1.9 GB),
checks every file, and shrinks them to 0.6 GB. This happens once. If it gets interrupted, just start again, and it
carries on where it stopped. From then on it needs no internet, and nothing you type leaves your computer. If you have
[Sanguine](https://github.com/miro-codes/sanguine) already, only 129 MB are missing.

<details>
<summary><b>What does my computer need?</b></summary>

- 64-bit Linux (Intel, AMD or ARM), macOS 15 or newer (Apple or Intel), or Windows 10 or 11 (Intel or AMD)
- 2.5 GB of free disk space for the first start, 0.6 GB afterwards
- 1.5 GB of free memory, and a browser
- No graphics card

</details>

<details>
<summary><b>How do I get rid of it again?</b></summary>

Delete the program and the models. That is all there is.

| | Program | Models |
|---|---|---|
| Linux | `~/.local/bin/veduta` | `~/.cache/veduta` |
| macOS | `~/.local/bin/veduta` | `~/Library/Caches/veduta` |
| Windows | `%LOCALAPPDATA%\Programs\Veduta` | `%LOCALAPPDATA%\veduta` |

To keep the models in another folder, set `VEDUTA_HOME` or use `--models`.

</details>

## Use it

| You want | You type |
|---|---|
| a window to type sentences into | `veduta` |
| one place as a file | `veduta "a cottage in a snowy forest, oil painting"` |
| another place for the same sentence | `veduta "a cottage in a snowy forest, oil painting" --seed 8` |
| to walk into a photo | `veduta --picture holiday.jpg --out holiday.html` |
| only to fetch the models | `veduta --fetch` |
| everything else | `veduta --help` |

**W A S D** or the arrow keys walk, **Q** and **E** go down and up, and dragging looks around.

## How fast it is

Measured on a rented server with 4 cores of an AMD EPYC, without a graphics card and with other programs running:

| | In the window, after |
|---|--:|
| the picture is painted | about 5 s |
| you can walk around | about 13 s |
| everything hidden is painted, too | 22 to 30 s |

Without the window, a whole place took 15 to 21 s there. On the computers that GitHub lends out for tests, with Linux,
macOS and Windows, it took 9 to 11 s, and up to 18 s with the versions for older processors.

**The same sentence and seed give the same place everywhere**, down to the last bit. The
[tests](https://github.com/miro-codes/veduta/actions/workflows/ci.yml) make one on Linux, macOS and Windows, on Intel, AMD,
ARM and Apple processors, for every change of the program. A single different bit stops them.

## Picture models

Veduta paints with **SDXS-512-DreamShaper**. It is the only model that works today. It is small and needs a single
step, and that is why all of this runs on a processor.

The others are **not built in**. They show what else is out there with open weights, if you want to add one:

| Model | Picture | Steps | Download | Roughly how fast | License |
|---|---|--:|--:|---|---|
| **[SDXS-512-DreamShaper](https://huggingface.co/IDKiro/sdxs-512-dreamshaper)** (built in) | 512 px | 1 | 1.8 GB, shrunk to 0.45 GB | **about 4 to 6 s on 4 processor cores** | OpenRAIL++ |
| [Nitro-E 512 px, distilled](https://huggingface.co/amd/Nitro-E) | 512 px | 4 | about 5 GB | [0.1 s](https://rocm.blogs.amd.com/artificial-intelligence/nitro-e/README.html) on an AMD MI300X | MIT, text model: Llama 3.2 |
| [SANA-Sprint 0.6B](https://huggingface.co/Efficient-Large-Model/Sana_Sprint_0.6B_1024px_diffusers) | 1024 px | 1 to 4 | 7.7 GB | [0.3 s](https://nvlabs.github.io/Sana/Sprint/) on an RTX 4090 | Apache 2.0, text model: Gemma |
| [Iris-3B Turbo](https://huggingface.co/speridlabs/iris-3b) | 1024 px | 4 | 6 GB and a text model | [0.7 s](https://huggingface.co/speridlabs/iris-3b) on an H100 | Apache 2.0 |
| [FLUX.2 klein 4B](https://huggingface.co/black-forest-labs/FLUX.2-klein-4B) | 1024 px | 4 | 16 GB | [1.3 s](https://discuss.huggingface.co/t/192513) on an RTX 4090 | Apache 2.0 |
| [Z-Image-Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo) | 1024 px | 8 | 33 GB | [4.5 s](https://discuss.huggingface.co/t/192513) on an RTX 4090 | Apache 2.0 |

**Do not compare the times with each other.** Only the first one is ours, and only that one is without a graphics card.
The rest come from the makers of the models, or from one user's test (FLUX.2 klein and Z-Image-Turbo), each on the card
named. On a processor they would take much longer; we have not measured how much. Read a model's license yourself before
you rely on it: the page of SANA-Sprint, for example, says Apache 2.0 and also "research purposes only".

## What it cannot do

- **Turn around.** There is only what the picture shows, and a bit more to the left and right.
- **Stay sharp up close.** The picture has 512x512 pixels, and nothing is added when you walk up to it.
- **Get everything right at the edges.** What was never in the picture is made up, and sometimes it is nonsense.
- **Understand other languages.** Sentences have to be in English.

## Build it yourself

You need [Blood 0.0.26](https://github.com/anomalyco/blood/releases/tag/v0.0.26) and Clang 16 or newer, on Linux with LLD.

```bash
git clone https://github.com/miro-codes/veduta
cd veduta
blood build app.main --lto thin -o veduta
blood test --release
```

The page that shows a place is [page.html](page.html). After a change there, `sh page.sh` puts it into the program.

## Models and licenses

**Veduta** itself is free to use, change and pass on under the [MIT license](LICENSE).

**No model is part of this repository.** Veduta fetches each one from its authors, and each has a license of its own:

- **Painting:** [SDXS-512-DreamShaper](https://huggingface.co/IDKiro/sdxs-512-dreamshaper), OpenRAIL++. The license rules
  out some uses.
- **Distance:** [Depth Anything V2 Small](https://huggingface.co/depth-anything/Depth-Anything-V2-Small-hf), Apache 2.0.
- **Hidden parts:** [MI-GAN](https://github.com/Picsart-AI-Research/MI-GAN). Its code is MIT; the
  [page with the weights](https://huggingface.co/andraniksargsyan/migan) names no license.

**The name.** A *veduta* is a painted view of a place, so exact that you could be standing there. Canaletto painted
Venice that way. The logo is a gate with a path that leads into the picture. Its letters are
[Charter](https://en.wikipedia.org/wiki/Bitstream_Charter) by Matthew Carter, as in Sanguine.
