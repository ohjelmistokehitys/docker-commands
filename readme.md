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
> Subject: Our documentation has three personalities
>
> Hi team,
>
> Could we make the DevOps notes in `docs/` into matching HTML pages and PDFs?
> Every teammate currently exports them with a different tool. On Linux, Lee's
> pages look sensible; on macOS, Morgan's PDF has discovered a passion for
> enormous margins. On Windows, Will's editor has turned a few special
> characters into mysterious symbols, added some unexpected line breaks, and
> apparently promoted one heading to a lifestyle choice.
>
> None of them did anything wrong on purpose: our tools, fonts, encodings and
> settings simply don't match. Could we use the same containerized Pandoc
> environment for everyone, and automate a check so we notice when it breaks?
> One HTML and one PDF per Markdown file would be great.
>
> Thanks! Alice

The numbered files in [`docs/`](./docs/) are the source documents. Process
each file separately, keeping its base name. For example, `01_topic.md` should
produce `01_topic.html` and `01_topic.pdf`. Preserve the source content,
including headings and special characters.

## Part 1: pull and inspect an image

On the **host**, pull the official Ubuntu image and list your images. See
[`docker pull`](https://docs.docker.com/reference/cli/docker/image/pull/) and
[`docker image ls`](https://docs.docker.com/reference/cli/docker/image/ls/).
Save the listing, including its header, in
[`1-list-images.txt`](./1-list-images.txt).

## Part 2: create a container

On the **host**, start an interactive Ubuntu container named `docs-builder`.
See [`docker run`](https://docs.docker.com/reference/cli/docker/container/run/),
including its interactive and TTY options. The name is required for grading.
Keep the shell open while you work.

## Part 3: list and stop containers

Open another terminal on the **host**. List running containers and save the
output to [`2-list-running-containers.txt`](./2-list-running-containers.txt);
the `docs-builder` container must be present. Then stop that container, list
all containers (including stopped ones), and save the output to
[`3-list-all-containers.txt`](./3-list-all-containers.txt). You may remove
unrelated containers from the saved listings.

See [`docker container ls`](https://docs.docker.com/reference/cli/docker/container/ls/)
and [`docker container stop`](https://docs.docker.com/reference/cli/docker/container/stop/).

## Part 4: start and attach

On the **host**, start `docs-builder` again and attach to its shell. See
[`docker container start`](https://docs.docker.com/reference/cli/docker/container/start/)
and [`docker container attach`](https://docs.docker.com/reference/cli/docker/container/attach/).
Commands entered at that shell prompt run **inside the container**.

## Part 5: install the tools

Inside the **container**, update Ubuntu's package lists and install Pandoc and
a PDF engine supported by Pandoc. A TeX installation with suitable fonts is
one option. The default Ubuntu container runs as root, so it does not need
`sudo`. Consult the [Pandoc installation guide](https://pandoc.org/installing.html)
and [PDF documentation](https://pandoc.org/MANUAL.html#creating-a-pdf).

## Part 6: copy the sources into the container

Create a working directory inside the **container**. From a separate terminal
on the **host**, use
[`docker cp`](https://docs.docker.com/reference/cli/docker/container/cp/) to
copy the repository's `docs` directory into it. Confirm inside the container
that all numbered Markdown files are present.

## Part 7: convert and retrieve the documents

Inside the **container**, create an output directory and use Pandoc to convert
each Markdown file separately to standalone HTML and PDF. Use consistent
settings for all documents. Inspect the results, including the headings and
special characters; the [Pandoc user guide](https://pandoc.org/MANUAL.html)
describes input and output formats and PDF engines.

From the **host**, copy the output files back with `docker cp`. Place them
directly in the repository's `output/` directory, with no intermediate
directory, and commit them. The grader expects one nonempty HTML and one
nonempty PDF with the matching base name for every `docs/*.md` file.

## Part 8: create a Dockerfile

Use the provided [`Dockerfile`](./Dockerfile) as a starting point. Create an
image that:

* uses Ubuntu or another suitable base image and installs Pandoc, a working PDF
  engine, and the fonts needed by the source documents;
* includes the Markdown sources from `docs/`;
* converts every source file at **container run time**, producing the same
  filenames as above directly in `/output` inside the container; and
* exits successfully after conversion, or fails if conversion fails.

You may add a script to perform the conversion. Do not rely on files installed
manually in the interactive container: a newly built image must work on its
own. Sharing the same built image helps keep the environment consistent;
`latest` tags and package repositories can change over time, so reproducible
rebuilds also require attention to dependency versions. Read the
[Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
and the documentation for `COPY`, `RUN`, and `CMD`.

Build the image on the **host**, run a container from it, and copy `/output`
back to verify the result. A container removed automatically on exit cannot
be used for a later `docker cp`. Commit the Dockerfile and any script it needs.
The grader builds the image from the repository root and checks its outputs.

## Part 9: reusable GitHub Action

Complete the starter composite action at
[`.github/actions/verify-container/action.yml`](./.github/actions/verify-container/action.yml).
It must build the repository's Docker image, run it, and verify that each
source Markdown file produces a nonempty HTML and PDF with the expected name.
It must fail when the build, run, or verification fails. Do not depend on
outputs committed in `output/` when verifying the newly built image. Use the
current working tree as the build context, leave it unchanged, and clean up
temporary containers and files so that the action can be called repeatedly.

The autograding workflow already invokes this local action after checkout.
Replace the failing placeholder with your own implementation and commit it.
The grader also calls the action with a broken Dockerfile and with an image
that produces no documents; both calls must fail.
See GitHub's guide to
[creating a composite action](https://docs.github.com/en/actions/tutorials/create-actions/create-a-composite-action)
and the [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax).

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
