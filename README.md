# asdf-ffmpeg [![Build](https://github.com/acj/asdf-ffmpeg/actions/workflows/build.yml/badge.svg)](https://github.com/acj/asdf-ffmpeg/actions/workflows/build.yml) [![Lint](https://github.com/acj/asdf-ffmpeg/actions/workflows/lint.yml/badge.svg)](https://github.com/acj/asdf-ffmpeg/actions/workflows/lint.yml)


[ffmpeg](https://ffmpeg.org) plugin for the [asdf version manager](https://asdf-vm.com).

# Contents

- [Dependencies](#dependencies)
- [Install](#install)
- [Contributing](#contributing)
- [License](#license)

# Dependencies

To build FFmpeg, you will need to install a few libraries. You can try the commands below. If they don't work for you, please have a look at the [FFmpeg documentation](https://trac.ffmpeg.org/wiki/CompilationGuide).

Depending on the install options you choose, FFmpeg may require more libraries to be installed. See the [Libraries and add-ons](#libraries-and-add-ons) section below.

## macOS with Homebrew

```sh
brew install aom automake fdk-aac fontconfig freetype frei0r git lame \
  libass libtool libvorbis libvpx nasm opus pkgconf rtmpdump sdl2 shtool \
  snappy texi2html theora wget x264 x265 xvid xz zimg
```

You might also need to set `CFLAGS` and `LDFLAGS` so that the compiler/linker toolchain can find headers and libraries from your Homebrew packages:

```sh
export CFLAGS="$CFLAGS -I$(brew --prefix)/include"
export LDFLAGS="$LDFLAGS -L$(brew --prefix)/lib"
```

## Ubuntu

```sh
sudo apt-get update -qq && sudo apt-get -y install \
  autoconf automake build-essential cmake frei0r-plugins-dev git-core \
  libaom-dev libass-dev libfontconfig-dev libfreetype6-dev libgnutls28-dev \
  liblzma-dev libmp3lame-dev libopus-dev librtmp-dev libsdl2-dev \
  libsnappy-dev libtheora-dev libtool libva-dev libvdpau-dev libvorbis-dev \
  libvpx-dev libx264-dev libx265-dev libxcb1-dev libxcb-shm0-dev \
  libxcb-xfixes0-dev meson nasm ninja-build pkg-config texinfo wget \
  zlib1g-dev
```

# Install

First, install this plugin:

```shell
asdf plugin add ffmpeg
# or
asdf plugin add ffmpeg https://github.com/acj/asdf-ffmpeg.git
```

Second, choose which options you want to enable. Here is a reasonable starting point with broad support for modern codecs:

```sh
# Tip: put this in your ~/.bashrc or ~/.zshrc so that it's available for future installs
export ASDF_FFMPEG_ENABLE="gpl frei0r libaom libass libfontconfig libfreetype libmp3lame libopus librtmp libsnappy libtheora libvorbis libvpx libx264 libx265 lzma sdl2"
```

The `gpl` option is required by `frei0r`, `libx264` and `libx265`. It means that the resulting build is covered by the GPL rather than the LGPL.

Then, select a version of ffmpeg and install it:

```shell
# Show all installable versions
asdf list all ffmpeg

# Install specific version
asdf install ffmpeg latest

# Install the current development version from ffmpeg's master branch
asdf install ffmpeg snapshot

# Set a version globally (on your ~/.tool-versions file)
# With asdf 0.15 and older, use `asdf global ffmpeg latest` instead
asdf set -u ffmpeg latest

# Now ffmpeg commands are available
ffmpeg -version
```

If there are errors during the build, you might need to install additional libraries.

## Libraries and add-ons

You can configure FFmpeg to support more features and media formats by enabling options. See the [FFmpeg documentation](https://ffmpeg.org/general.html) for a list of options that are supported by the version you're using.

### Toggling options

This plugin looks for an environment variable named `ASDF_FFMPEG_ENABLE` to determine which options to enable. The value of the variable should be a space-separated list of options. For example, to enable the `libx264` and `libvpx` options, you would set the environment variable like this:

```sh
export ASDF_FFMPEG_ENABLE="gpl libx264 libvpx"
```

It can also be done inline during the install:

```sh
ASDF_FFMPEG_ENABLE="libass libvpx" asdf install ffmpeg latest
```

If you want to pass arbitrary options to ffmpeg's `configure` script, you can use `ASDF_FFMPEG_OPTIONS_EXTRA`:

```sh
export ASDF_FFMPEG_OPTIONS_EXTRA="--extra-version=my-ffmpeg-build"
```

## Tools and utilities

FFmpeg includes a handful of often-overlooked tools that are useful for troubleshooting and other advanced work. These tools are not installed by default, but you can enable them by setting `ASDF_FFMPEG_ENABLE_TOOLS`. For example, to enable `ffescape` and `graph2dot`, use the following:

```sh
export ASDF_FFMPEG_ENABLE_TOOLS="ffescape graph2dot"
```

A full list of tools can be found in the [FFmpeg source tree](https://github.com/FFmpeg/FFmpeg/tree/master/tools).

# Contributing

Contributions are welcome! See the [contributing guide](contributing.md).

# License

MIT. See [LICENSE](LICENSE) for details.
