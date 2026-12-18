# Docker commands

In this exercise, you will use an Ubuntu container to convert Markdown documents
into HTML and PDF with Pandoc. First, you will work interactively with a
container; then you will automate the environment with a Dockerfile and verify
it with GitHub Actions.

> [!NOTE]
> Pay attention to whether each command belongs on the host (your computer or
> Codespace) or inside the container. Consult the documentation before running
> commands you do not understand.

## Prerequisites

You need a working Docker installation, including the Docker daemon. A
[GitHub Codespace](https://github.com/features/codespaces) is one option.
Check that `docker info` succeeds on the host. You will also need basic Linux,
Git and GitHub Actions knowledge.

Commit and push your work as you progress. The **Actions** tab shows the
autograding results after a push. Some checks will fail until the corresponding
parts are complete.

## The request

> From: Alice
>
> Subject: Can we make our docs less surprising?
>
> Hi team,
>
> Our team shares a set of DevOps notes in Markdown. We publish each note as
> both a web page and a PDF, but the results depend on who made them. Lee's
> Linux export looks sensible; Morgan's macOS PDF has discovered a passion for
> enormous margins. On Windows, Will's editor has turned a few special
> characters into mysterious symbols, added unexpected line breaks, and
> stamped every page with a cheerful "1-week trial" watermark. Will has been
> using that trial version for four years.
>
> This is a DevOps problem as much as a document problem: the same inputs
> should produce predictable outputs, regardless of which teammate happens to
> run the build. Please create a reusable container with Pandoc, a PDF engine,
> and the needed fonts so the whole team can use the same tools and settings.
>
> I'd also like the process automated as much as possible. Ideally, a CI
> environment for documents can build the container and verify its outputs
> whenever we change the sources or build setup. That way, a broken document
> build is caught during review instead of after somebody notices a weird PDF.
> One HTML page and one PDF per Markdown file would be great.
>
> Thanks! Alice

The numbered files in [`docs/`](./docs/) are the source documents. Process
each file separately, keeping its base name. For example, `01_topic.md` should
produce `01_topic.html` and `01_topic.pdf`. Preserve the source content,
including headings and special characters. In the first half of the exercise
you will learn how to use a container interactively; in the second half you
will describe the same work in a Dockerfile and automate its verification in
GitHub Actions. You do not need to know Pandoc or Docker already: each part
introduces the next idea and points to reference material.

## Part 1: pull and inspect an image

Before starting a container, Docker needs an image: a packaged, read-only
starting point used to create containers. Rather than building an operating
system from scratch, you can pull an existing base image that already contains
the basic Ubuntu operating system and a few standard utilities. You will add
Pandoc and a PDF engine to that environment in a later part.

On the **host** (your computer or Codespace, not inside a container), pull the
official Ubuntu image from Docker Hub. Run the listing command from your
repository root so its output is saved in the right place:

```bash
docker pull ubuntu
docker image ls > 1-list-images.txt
```

The first command downloads the image layers; Docker can reuse them when you
create containers later. The second command shows images available locally,
including their repository, tag, image ID, and size. The `>` operator saves
the command's output to a file on the host; Docker's listing includes a header
by default. You can inspect the
[`docker pull`](https://docs.docker.com/reference/cli/docker/image/pull/) and
[`docker image ls`](https://docs.docker.com/reference/cli/docker/image/ls/)
documentation for more details.

## Part 2: create a container

An image is a template; a container is a running instance created from that
template. Start an interactive Ubuntu container on the **host** and give it
the required name `docs-builder`:

```bash
docker run --interactive --tty --name docs-builder ubuntu
```

`--interactive` keeps the input stream open, and `--tty` gives the container a
terminal, so you can type commands at its shell prompt. Keep this shell open:
in the next parts you will install the document tools inside this container,
copy in the Markdown files, and run conversions there. This is a convenient
way to explore, but changes made inside a container are not automatically
included in the original image; you will make a Dockerfile later so the
environment can be recreated.

The `docker run` command creates and starts the container in one step. Read
more about its [interactive](https://docs.docker.com/reference/cli/docker/container/run/#interactive)
and [TTY](https://docs.docker.com/reference/cli/docker/container/run/#tty)
options in the [`docker run` reference](https://docs.docker.com/reference/cli/docker/container/run/).

## Part 3: list and stop containers

Docker commands are normally run on the **host**, even while the container's
shell is open in another terminal. Open a second terminal and list running
containers:

```bash
docker container ls
```

This view helps you confirm that `docs-builder` is running and shows useful
details such as its ID, image, and status. Save the output (including the
header) to [`2-list-running-containers.txt`](./2-list-running-containers.txt)
by redirecting it on the **host**:

```bash
docker container ls > 2-list-running-containers.txt
```

The container must appear in this listing.

Now stop it from that second host terminal:

```bash
docker container stop docs-builder
```

Stopping a container stops its main process; it does not delete the container
or its writable layer. List containers again, including stopped ones, and
save that output to [`3-list-all-containers.txt`](./3-list-all-containers.txt):

```bash
docker container ls --all > 3-list-all-containers.txt
```

The stopped `docs-builder` should still appear. You may remove unrelated
containers from the saved listings. See the Docker references for
[`docker container ls`](https://docs.docker.com/reference/cli/docker/container/ls/)
and [`docker container stop`](https://docs.docker.com/reference/cli/docker/container/stop/).

## Part 4: start and attach

You stopped the container to observe its lifecycle; now restart it so you can
continue the hands-on work. In the **host** terminal, start it and attach to
its existing terminal:

```bash
docker container start --attach --interactive docs-builder
```

You should return to a shell prompt inside Ubuntu. Commands entered at this
prompt run **inside the container**, while Docker management commands in your
other terminal run on the **host**. Keeping the same container lets you
continue from where you left off. Learn more about
[`docker container start`](https://docs.docker.com/reference/cli/docker/container/start/)
and its attach and interactive options.

## Part 5: install the tools

Ubuntu images use the `apt` package manager. First refresh its package index,
then install Pandoc, a PDF engine, and fonts. Pandoc can make HTML directly;
creating PDFs requires a separate PDF engine. In this example, `xelatex` is
the engine and the Liberation font package provides commonly used fonts:

```bash
apt-get update
apt-get install -y pandoc texlive-xetex fonts-liberation
```

Run these commands **inside the container** at its shell prompt. The Ubuntu
image starts as the `root` user, so you do not need `sudo`. Package
installation can take a few minutes, especially for the TeX engine. When it
finishes, check that the tools are available:

```bash
pandoc --version
xelatex --version
```

If a package cannot be found, confirm that `apt-get update` succeeded and
check the package name for your Ubuntu release. These are exploratory
installations in this running container; in Part 8, you will describe the
required tools in the Dockerfile so a teammate or CI runner can recreate the
same environment without installing them by hand. See the
[Pandoc installation guide](https://pandoc.org/installing.html) and its
[PDF documentation](https://pandoc.org/MANUAL.html#creating-a-pdf).

## Part 6: copy the sources into the container

The source files are in your repository on the **host**; the tools you just
installed are inside the container. `docker cp` bridges those filesystems so
you can make the Markdown files available to Pandoc without installing
anything else on your host.

First, at the container prompt, create a location for the documents:

```bash
mkdir -p /workspace
```

Then, in the second terminal on the **host**, run this command from the
repository root:

```bash
docker cp ./docs docs-builder:/workspace/
```

This copies the `docs` directory into `/workspace` in the container. Return to
the container shell and confirm the files arrived:

```bash
ls -l /workspace/docs
```

You should see the numbered Markdown files. The source remains in your
repository; this command makes a copy inside the container. See the
[`docker cp` reference](https://docs.docker.com/reference/cli/docker/container/cp/)
for copying files and directories in either direction.

## Part 7: convert and retrieve the documents

Pandoc reads a source file and writes a document in the format you select.
For example, `--standalone` asks it to create a complete HTML page, and the
output filename's `.html` or `.pdf` extension selects the output format. For a
PDF, specify the installed engine with `--pdf-engine=xelatex`.

Inside the **container**, create a destination directory and convert one file
first. This small test helps you catch a missing engine or font before
converting every document:

```bash
mkdir -p /workspace/output
pandoc /workspace/docs/01_devops_foundations.md \
  --standalone \
  --output=/workspace/output/01_devops_foundations.html
pandoc /workspace/docs/01_devops_foundations.md \
  --pdf-engine=xelatex \
  --output=/workspace/output/01_devops_foundations.pdf
```

Inspect the files in `/workspace/output` and check that the title, headings,
and special characters look right. If PDF generation reports that an engine
or font is missing, read the error message, install the missing dependency in
this exploratory container, and try again. PDF engines are separate programs;
Pandoc uses one to lay out and render the PDF.

Once one file works, apply the same Pandoc options to every `*.md` source in
`/workspace/docs`. Keep each output's base name, for example
`02_containers_and_images.md` becomes
`02_containers_and_images.html` and `02_containers_and_images.pdf`. A shell
loop lets you reuse the same commands for each source:

```bash
for source in /workspace/docs/*.md; do
  name=$(basename "$source" .md)
  pandoc "$source" --standalone \
    --output="/workspace/output/$name.html"
  pandoc "$source" --pdf-engine=xelatex \
    --output="/workspace/output/$name.pdf"
done
```

The loop visits each Markdown file; `basename` removes its directory and
`.md` suffix so both outputs keep the same name. The quotes ensure paths are
handled as a single argument. See the [Pandoc user guide](https://pandoc.org/MANUAL.html)
and Bash documentation if you would like to learn more about loops, arguments,
output formats, and PDF engines.

To copy the finished files back, switch to the **host** terminal and run this
from the repository root:

```bash
mkdir -p ./output
docker cp docs-builder:/workspace/output/. ./output/
```

The trailing `/.` means "copy the contents of this directory," so the files
go directly into `output/` rather than into a nested `output/output/`
directory. Open the files in `output/` and compare them with the Markdown
sources. Commit the generated files. The grader expects one nonempty HTML and
one nonempty PDF with the matching base name for every `docs/*.md` file,
placed directly inside `output/`.

## Part 8: create a Dockerfile

The interactive installation helped you learn the steps, but it is easy to
forget a package or apply a different setting next time. A Dockerfile records
the environment as instructions so Docker can build the same kind of image
again. The build context is the set of repository files Docker can access
while building; here, build from the repository root so the Dockerfile can
include `docs/`.

Use the provided [`Dockerfile`](./Dockerfile) as a starting point. Read each
instruction as part of a sequence: choose a base image, install the tools,
copy in the source files and conversion program, and specify what happens when
someone starts a container. Create an image that:

* uses Ubuntu or another suitable base image and installs Pandoc, a working PDF
  engine, and the fonts needed by the source documents;
* includes the Markdown sources from `docs/`;
* converts every source file at **container run time**, producing the same
  filenames as above directly in `/output` inside the container; and
* exits successfully after conversion, or fails if conversion fails.

You may add a script to perform the conversion. Do not rely on files installed
manually in the interactive container: a newly built image must work on its
own. Image builds should install all required packages rather than assuming
that the interactive `docs-builder` container still exists. Keep setup
instructions separate from conversion: image-build steps prepare the
environment, while the container's startup command performs the document
build. Sharing an image helps keep environments consistent, although `latest`
tags and package repositories can change over time; consider how pinning
versions can make future rebuilds more predictable.

Build the image on the **host** from the repository root. Docker sends the
build context to the image builder, where your instructions are executed:

```bash
docker build --tag docs-builder-image .
```

The final `.` tells Docker to use the current directory as the build context.
Then run the image and copy its output back. This example deliberately keeps
the stopped container so you can retrieve its files:

```bash
docker run --name docs-output docs-builder-image
mkdir -p ./output
docker cp docs-output:/output/. ./output/
docker rm docs-output
```

The container's main command should finish the conversion and exit; its
filesystem remains available until you remove it. If you use `--rm`, Docker
deletes the container as soon as it exits, so there is no container left for
`docker cp`. Open the copied files to verify them. Commit the Dockerfile and
any script it needs. The grader builds a fresh image from the repository and
checks its outputs. Learn more in the
[Dockerfile reference](https://docs.docker.com/reference/dockerfile/),
especially [`COPY`](https://docs.docker.com/reference/dockerfile/#copy),
[`RUN`](https://docs.docker.com/reference/dockerfile/#run), and
[`CMD`](https://docs.docker.com/reference/dockerfile/#cmd).

## Part 9: reusable GitHub Action

The final goal is to make the document build part of continuous integration
(CI): an automated environment should run the same checks for every change,
without relying on a teammate's laptop or a manually prepared container.
GitHub Actions workflows describe jobs that run in response to repository
events, such as a push. A reusable action packages a sequence of steps so a
workflow can call it instead of repeating those steps.

Complete the starter composite action at
[`.github/actions/verify-container/action.yml`](./.github/actions/verify-container/action.yml).
It should build the Docker image, run a container, and verify that every source
Markdown file produced a nonempty HTML page and PDF with the expected name.
Make the action report failure if the build, container run, or output
verification fails. Check the files produced by the new container—not only
the committed files in `output/`—so a stale local copy cannot hide a broken
build. Also make sure it cleans up temporary containers and files and can be
run repeatedly.

The autograding workflow already calls this local action after checking out
the repository. Replace the failing placeholder with your own implementation.
As part of grading, the action is also called with a broken Dockerfile and
with an image that produces no documents; each case should be detected as a
failure. When the workflow runs on a push, it is acting as a small CI system
for documents: it rebuilds and checks the output automatically.

Start with GitHub's guide to
[creating a composite action](https://docs.github.com/en/actions/tutorials/create-actions/create-a-composite-action),
then read the [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
to understand how the workflow invokes it. You can inspect a workflow run in
the repository's **Actions** tab to see its logs and diagnose failures.

## Submitting and cleanup

Commit and push the three listings, the copied `output/` files, the Dockerfile,
any conversion scripts, and your action. Check the autograding results on
GitHub; you may push corrections until the deadline.

When finished, you can stop and remove the exercise container and image. See
the [`docker container`](https://docs.docker.com/reference/cli/docker/container/)
and [`docker image`](https://docs.docker.com/reference/cli/docker/image/)
references.

## About the exercise

This exercise has been created by Teemu Havulinna and is licensed under the
[Creative Commons BY-NC-SA license](https://creativecommons.org/licenses/by-nc-sa/4.0/).
AI tools such as ChatGPT and GitHub Copilot have been used in the
implementation of the task description, source code, data files and tests.
