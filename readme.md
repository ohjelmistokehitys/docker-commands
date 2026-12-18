# Docker commands

In this exercise, you will learn how images, containers, and their filesystems
relate to one another. You will practise finding help, using the Docker CLI,
running commands inside a container, transferring files, and building an image
with a Dockerfile.

You will not automate the whole workflow at once. First, you will practise
the basic Docker concepts and commands and try the document conversions
interactively. Once you understand the steps, you will make them repeatable
with Docker and automate verification and publishing with GitHub Actions.

The exercise follows several DevOps phases: **plan** the work and choose
tools, **code** and try the conversion, **build** a reusable image, **verify**
it in continuous integration (CI), and **release** its results. The phases
show how repeatability, feedback, and automation support a shared workflow;
the main learning focus is Docker.

> [!NOTE]
> A **host** is your computer or Codespace. A **container** has its own
> filesystem and runs processes using an image as its starting point. Pay
> attention to which terminal you use: Docker CLI commands normally run on
> the host, while commands at the container's shell prompt run inside it.

## Prerequisites

You need a working Docker installation, including the Docker daemon. A
[GitHub Codespace](https://github.com/features/codespaces) is one option.
Check that `docker info` succeeds on the host. You will also need basic
command-line and Git skills. The links below introduce the GitHub Actions
features used later.

Run host commands from the repository root unless told otherwise. Commit and
push your work as you progress. The **Actions** tab shows autograding results
after a push; some checks will fail until the corresponding work is complete.

You do not need to install any new software on your host system during this
exercise. Install tools either interactively inside a container or specify
their installation in a Dockerfile.

## The request

Imagine that you are part of a team responsible for publishing documentation.
Alice, who could be the team's product owner, Scrum Master, or another
stakeholder, has sent the team this request:

> From: Alice
>
> Subject: A consistent, automated documentation workflow
>
> Hi team,
>
> We publish our [DevOps documents](./docs/) in Markdown, HTML, and PDF so
> people can use the format that suits them. At the moment, everyone exports
> them with different tools and settings. Linus's Linux export looks
> consistent, while Steve's macOS PDF uses much wider margins. On Windows,
> Bill's export occasionally changes special characters and line breaks and
> puts the documents in a different order. His PDF tool also adds a "1-week
> trial" watermark; the trial has apparently been running for four years.
>
> Could you help us make this workflow consistent across environments? A
> reusable container with the conversion tools and fonts would give everyone
> the same starting point. Please combine the numbered source documents in
> order into one HTML document and one PDF.
>
> I'd also like us to automate the process as much as possible: a CI
> environment for documents could build and verify the container when we make
> changes, and a release workflow could make the finished files available to
> the team. That would give us fast feedback and a repeatable way to publish.
>
> Thanks!
>
> Alice

## Plan: understand the outcome

Alice's request is to make the team's Markdown documents produce consistent
HTML and PDF, regardless of which operating system a teammate uses. The
solution should use a reusable Docker image, verify generated documents in
continuous integration (CI), provide downloadable workflow artifacts for
review, and publish versioned documents only when a release tag is pushed.
You will practise DevOps phases using Docker as the main learning focus; you
are not expected to know the tools or commands in advance.

The numbered filenames in [`docs/`](./docs/) define the intended document
order. Preserve their content, headings, and special characters. The
high-level flow is:

```mermaid
flowchart LR
    sources["Numbered Markdown documents"] --> image["Reusable Docker image"]
    image --> combined["Combined HTML and PDF"]
    combined --> verify["CI verifies order and titles"]
    verify --> artifact["Workflow artifact on each successful run"]
    verify -->|When a version tag is pushed| release["GitHub Release with generated files"]
```

In **Code**, you will explore Docker and try the conversion in an interactive
container. In **Build**, you will describe the environment and conversion so
they can be recreated. **Verify** automates checks; **Release** provides
review downloads on routine runs and attaches official documents to versioned
releases. The exact output paths and filenames are introduced when you first
create and inspect those outputs.

## Code: explore Docker and prototype the conversion

Examples in this phase use placeholders such as `IMAGE_NAME`, `LOCAL_PATH`,
and `CONTAINER_NAME`. Replace them with values appropriate to your repository
and container; do not copy the placeholder text literally. Required names
such as `docs-builder` are called out where they are introduced.

### Explore images and commands

An image is a read-only template from which Docker creates containers. Rather
than assembling an operating-system environment yourself, you can pull a base
image containing Ubuntu userspace and basic utilities, then add the
document-conversion tools you need. Containers use the host kernel; an Ubuntu
image is not a full virtual machine.

Tasks:

- [ ] Choose and pull a base image.
- [ ] Write `1-list-images.sh` to list local images.

Start with the Docker documentation for
[`docker pull`](https://docs.docker.com/reference/cli/docker/image/pull/) and
[`docker image ls`](https://docs.docker.com/reference/cli/docker/image/ls/).
On the **host**, use the built-in help to explore their arguments:

```bash
docker pull --help
docker image ls --help
```

Choose and pull an image. The official Ubuntu image is recommended, and the
package-management guidance below assumes Ubuntu.

Write the command that lists local images in
[`1-list-images.sh`](./1-list-images.sh). The script should print the normal
listing, including its header, to standard output. Run it on the **host**
from the repository root with:

```bash
bash 1-list-images.sh
```

The starter scripts use Bash. You do not need to make them executable when
running them with `bash`. Commit the scripts themselves, not captured output.
Their output should reflect the current Docker environment rather than a saved
listing. The autograder runs the scripts in its own Docker environment,
checks their exit status and headers, and looks for its own test image and
running and stopped containers.

### Create an interactive container

Tasks:

- [ ] Create and start an interactive container named `docs-builder`.
- [ ] Keep its shell available for the next Code tasks.

Read the [`docker run` reference](https://docs.docker.com/reference/cli/docker/container/run/)
and, on the **host**, inspect:

```bash
docker run --help
```

Create and start an interactive container from your chosen image. Give it the
name `docs-builder` for the later tasks. The interactive and TTY options
connect your terminal to a shell inside the container.

Keep that shell open for now. Later in this phase, you will use its shell to
install tools, copy in source files, and try conversions. Changes belong to
this container's writable layer, not the original image; you will make a
reusable image in the **build** phase.

### List and stop containers

Tasks:

- [ ] Write `2-list-running-containers.sh` to list running containers.
- [ ] Stop `docs-builder`.
- [ ] Write `3-list-all-containers.sh` to list containers including stopped ones.

Open a second terminal on the **host** so you can manage Docker while the
container shell is open. Read about
[`docker container ls`](https://docs.docker.com/reference/cli/docker/container/ls/)
and [`docker container stop`](https://docs.docker.com/reference/cli/docker/container/stop/).
Their help is also available on the host:

```bash
docker container ls --help
docker container stop --help
```

Write the running-container listing command in
[`2-list-running-containers.sh`](./2-list-running-containers.sh) and run it
with Bash. Confirm that `docs-builder` appears.

Stop `docs-builder` from the host. Stopping the main process does not remove
the container or its writable layer.

Write the command for listing all containers, including stopped ones, in
[`3-list-all-containers.sh`](./3-list-all-containers.sh). Run that script
and confirm `docs-builder` appears.

Both scripts should print the normal listing, including its header, to
standard output, without starting or stopping containers themselves.

### Start and attach again

Tasks:

- [ ] Restart `docs-builder` and attach to its shell.

Start the same container again and attach to its shell; this lets you continue
working with its writable layer. Consult
[`docker container start`](https://docs.docker.com/reference/cli/docker/container/start/)
and inspect the host-side options:

```bash
docker container start --help
```

Look for the attach and interactive options. Once attached, commands at that
prompt run **inside the container**; use your other terminal for host commands.

### Choose and install a Markdown converter

Linus shares a suggestion based on his current setup:

> From: Linus
>
> Subject: A starting point for the documentation
>
> Hey team,
>
> Just sharing a few thoughts! I currently use
> [Pandoc](https://pandoc.org/) locally to convert our Markdown documents.
> Putting the tools in a Docker container could make it easier for everyone
> to use the same setup, whatever machine they're working on.
>
> For a nicer-looking HTML document, you could also explore
> [Pico CSS's classless version](https://picocss.com/docs/classless).
> It's optional, but it can style ordinary HTML without adding classes
> throughout the document.
>
> It would also be cool if the tools built the documents automatically on
> each commit, and maybe published a version when we bump the release.
>
> Happy documenting,
>
> Linus, keeper of the consistent exports

Tasks:

- [ ] Research a Markdown-to-HTML converter.
- [ ] Install it inside the container and confirm it runs.

First, investigate a tool **for use inside the container** that can convert
Markdown to HTML. Linus's suggestion, Pandoc, converts Markdown into several
formats. Read its
[installation guide](https://pandoc.org/installing.html) and
[Ubuntu's package-management tutorial](https://ubuntu.com/server/docs/package-management).
You can also [find a blog post about Pandoc on Ubuntu](https://dev.to/search?q=pandoc%20ubuntu)
and compare its guidance with the official documentation. Package names and
recommendations can change.

You may use an LLM tool of your choice to investigate package names and
installation commands. Check suggestions against documentation and read
each command before running it. You may choose another conversion tool
instead of Pandoc, as long as it can be installed and run inside the container
to produce the required combined HTML in source order.

If you try Pico CSS, consider how the generated HTML will access its
stylesheet when opened on the host. You can compare the result with and
without styling; CSS is optional and is not required for grading.

At the container shell prompt, update Ubuntu's package index and install
your chosen converter. The official Ubuntu image normally runs as `root`,
so package installation does not need `sudo`.

Use your chosen tool's version or help command to confirm it is installed.
If a package cannot be found, check the package index, package name, and Ubuntu
release before trying again. These interactive changes are useful for
experimentation, but they will not automatically appear in an image you
build later; keep track of the dependencies and settings you needed.

### Copy sources into the container

Tasks:

- [ ] Copy Markdown files from `docs/` into the container.
- [ ] Confirm the numbered source files are present there.

Your source files are on the **host**, whereas the converter runs inside the
container. Read the
[`docker cp` documentation](https://docs.docker.com/reference/cli/docker/container/cp/),
including its directory-copy examples, then inspect the help on the host:

```bash
docker cp --help
```

Create a working directory inside the **container**.

From the **host**, copy the repository's `docs/` directory into it. For
example, the general form for copying from host to container is:

```bash
docker cp LOCAL_PATH CONTAINER_NAME:CONTAINER_PATH
```

Replace the placeholders with the actual paths and name.

Confirm inside the container that all numbered Markdown files are present.
The host files remain in the repository: `docker cp` makes a separate copy.

### Convert Markdown to HTML

Tasks:

- [ ] Combine the Markdown sources in numeric filename order into one HTML file.
- [ ] Copy the HTML file to the host and inspect it.

Inside the **container**, create an output directory.

Use your selected tool to combine all Markdown sources in numeric filename
order into one standalone HTML file named `documents.html`. Preserve the
content, headings, and special characters.

With Pandoc, start by reading its
[getting-started guide](https://pandoc.org/getting-started.html) and
[user guide](https://pandoc.org/MANUAL.html), especially input files and
standalone output. The [Pandoc demos](https://pandoc.org/demos.html) also
show examples of different conversions. Inspect its help inside the container:

```bash
pandoc --help
```

Pandoc accepts multiple input files in the order supplied. For example, this
general form converts two sources into one output; replace the placeholders
and select the options required for HTML:

```bash
pandoc FIRST_INPUT SECOND_INPUT --output=OUTPUT_PATH
```

Alternatively, research shell filename expansion for selecting all Markdown
files and check the resulting order. Do not assume every tool or environment
sorts files identically. If conversion fails, read the error and check that
the converter is installed. It is normal to need a few attempts when trying
a new tool.

Copy `documents.html` to an `output/` directory in the repository on the
**host**, without an extra nested directory. Review the
[`docker cp` examples](https://docs.docker.com/reference/cli/docker/container/cp/#examples)
and, on the **host**, use `docker cp --help` again if needed. The direction is
reversed when copying from container to host:

```bash
docker cp CONTAINER_NAME:CONTAINER_PATH LOCAL_PATH
```

If copying a directory, consult the documentation about how an existing
destination and a source ending in `/.` affect the result.

Open the HTML file on the host and compare it with the sources. Check the
complete content, ordering, and special characters before moving on.

### Convert HTML to PDF

Tasks:

- [ ] Research and install an HTML-to-PDF tool and any fonts it needs.
- [ ] Convert the combined HTML to one PDF.
- [ ] Copy the PDF to the host and inspect it.

Now turn the combined HTML into a PDF. An HTML-to-PDF tool such as
[WeasyPrint](https://doc.courtbouillon.org/weasyprint/stable/) is one option.
Consult its [installation and command-line documentation](https://doc.courtbouillon.org/weasyprint/stable/first_steps.html)
and your chosen Ubuntu release's package documentation. Check the tool's
system dependencies and fonts; without suitable fonts, characters may be
missing or displayed incorrectly.

Install the PDF tool and any required dependencies inside the **container**.
Use its help or version command to confirm it is available.

Convert the `documents.html` you generated into a single `documents.pdf`
inside the container. You may instead use a tool such as Pandoc to generate
the PDF directly from the ordered Markdown sources; its
[PDF documentation](https://pandoc.org/MANUAL.html#creating-a-pdf) explains
the separate PDF engine it may require. Either approach must preserve the
source content and order.

Copy `documents.pdf` to the host's `output/` directory, alongside the HTML
file.

Open the PDF and inspect its complete contents, ordering, and special
characters against the sources.

Keep track of the tools, dependencies, fonts, and settings that worked for
both formats. Interactive changes will not automatically appear in the image
you build next.

### Ignore generated documents

Tasks:

- [ ] Add the generated HTML and PDF paths to `.gitignore`.
- [ ] Keep the generated files out of Git.

After confirming the local conversion works, add the generated output paths
to the repository's `.gitignore`. For example, you can ignore the two named
files:

```gitignore
/output/documents.html
/output/documents.pdf
```

You can instead ignore the whole `output/` directory.

Commit the `.gitignore` change, but do not add the generated documents to Git.

The PDF is a build output, much like a compiled application: the Markdown
sources and build instructions are shared, while the generated binary can be
rebuilt when needed. Keeping it out of the shared repository avoids binary
merge conflicts that are difficult to resolve. The CI and publishing
workflows will generate fresh copies for review and release.

## Build: make the container reusable

Tasks:

- [ ] Complete the Dockerfile and any conversion script.
- [ ] Build and run the image from the repository root.
- [ ] Confirm the container creates the combined HTML and PDF in `/output`.

The interactive work helped you discover the steps, but a teammate should not
have to repeat them manually. A Dockerfile records the environment and lets
Docker build a new image. Read the
[Dockerfile reference](https://docs.docker.com/reference/dockerfile/),
especially `FROM`, `RUN`, `COPY`, and `CMD`, and use the provided
[`Dockerfile`](./Dockerfile) as your starting point.

Create an image that:

* installs your chosen converter, PDF engine if needed, and fonts;
* includes the source documents from `docs/`;
* produces `documents.html` and `documents.pdf` in `/output` when the
  **container runs**, with all source documents in numeric filename order; and
* exits successfully when conversion succeeds and fails when it does not.

You may write a conversion script. Image-building steps should prepare the
environment; the container's startup command should perform the conversion.
Do not rely on the packages or files installed manually in `docs-builder`.
Sharing one built image gives the team a common environment, although mutable
image tags and package repositories can change; consider version pinning when
reproducible rebuilds matter.

Read [`docker build`](https://docs.docker.com/reference/cli/docker/image/build/)
and inspect `docker build --help` on the host. Build from the repository root
so the build context includes the files needed by your Dockerfile. For
example:

```bash
docker build --tag IMAGE_NAME BUILD_CONTEXT
```

Run the new image. Consult the
[`docker run`](https://docs.docker.com/reference/cli/docker/container/run/)
reference and its `--help` output.

Copy the results back and check them. Consult the
[`docker cp`](https://docs.docker.com/reference/cli/docker/container/cp/)
reference and its `--help` output. A container must still exist for
`docker cp` to read its files: automatic removal on exit prevents a later
copy. Use a fresh destination or remove stale generated files before
checking, so old outputs cannot hide a failed conversion.

Commit the Dockerfile and any script it needs.

## Verify: automate checks with GitHub Actions

Tasks:

- [ ] Implement the reusable composite action that builds and runs the image.
- [ ] Verify fresh outputs contain all source titles in numeric filename order.
- [ ] Confirm the action fails for a broken build and missing outputs.

CI runs the same checks in an automated environment for each change, providing
feedback without depending on someone's laptop. A composite action packages a
sequence of steps for reuse by workflows. Read GitHub's guide to
[creating a composite action](https://docs.github.com/en/actions/tutorials/create-actions/create-a-composite-action)
and the [workflow syntax](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax).

Complete the starter action at
[`.github/actions/verify-container/action.yml`](./.github/actions/verify-container/action.yml).
It must build the repository's image from the current working tree and run it.

Verify that the newly produced `/output/documents.html` and
`/output/documents.pdf` are nonempty and contain all source titles in numeric
filename order. Report a failure when the build, run, or verification fails.
Do not rely on committed `output/` files; clean up temporary containers and
files, leave the working tree unchanged, and make the action safe to call
repeatedly.

Confirm that the action fails with a broken Dockerfile and with an image that
produces no documents. The autograding workflow already invokes the action
for both cases after checkout. Inspect workflow logs in the repository's
**Actions** tab when troubleshooting.

Commit your implementation.

## Release: publish the documents

Alice follows up after the team has tried the container and its automated
checks:

> From: Alice
>
> Subject: Sharing the documents with the team
>
> Hi,
>
> Thank you for getting the document build into a reusable container and
> adding the verification checks. Linus, Steve, and Bill can now use the same
> setup, and we have a way to catch problems before sharing the results.
>
> Could you add one more phase so the team can actually get the documents?
> We'd like to download the HTML and PDF from every successful workflow run
> when reviewing changes. Those copies are for day-to-day review; they don't
> need to be announced as new versions.
>
> When we're ready to publish a version, we'll push a version tag. Please
> attach the documents built from that tag to a GitHub Release so everyone
> can find the official version later.
>
> Thanks again!
>
> Alice

For this project, use a workflow artifact for the team's routine review copies
and GitHub Release assets for the versioned documents. An artifact is
attached to a workflow run; a GitHub Release is associated with a Git tag.

### Upload a workflow artifact on every build

Tasks:

- [ ] Create a workflow that runs on pushes and can be started manually.
- [ ] Generate the documents from the checked-out revision after verification.
- [ ] Upload both generated files as a workflow artifact on every successful run.

Create a workflow that runs on every push to the repository and can also be
started manually.

After the reusable verification action succeeds, build and run the container
from the checked-out revision and collect its fresh `documents.html` and
`documents.pdf`.

Upload both as a workflow artifact on each successful run, including ordinary
branch pushes—not only when a
version is tagged. Do not use the committed `output/` files as the artifact
source.

This lets Alice's team review the documents produced by each change without
publishing a versioned release. Read GitHub's
[workflow trigger documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)
and guide to
[sharing workflow artifacts](https://docs.github.com/en/actions/tutorials/store-and-share-data).

### Attach assets to a release only for a new version

Tasks:

- [ ] Create a release workflow triggered only by version-tag pushes.
- [ ] Verify and build the tagged revision.
- [ ] Attach the generated HTML and PDF to that tag's GitHub Release.
- [ ] Confirm ordinary pushes do not create a GitHub Release.

Create a separate workflow at `.github/workflows/release.yml` that runs only
when a new version tag, such as `v1.0.0`, is pushed.

Check out that tag, invoke the reusable verification action, then build and
run the container from that same tagged revision.

Attach the newly generated
`documents.html` and `documents.pdf` to the GitHub Release for that tag, only
after verification and document generation succeed. A routine push or manual
artifact build must not create a GitHub Release.

Give the release workflow only the permissions it needs, including
`contents: write` for creating a release. Do not publish from untrusted
pull-request code. Read GitHub's guide to
[managing releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).

Commit and push both workflows.

Test the artifact workflow with an ordinary branch push and confirm the
artifact contains the two documents.

Test the release workflow by pushing a version tag in your exercise repository.
Confirm the matching GitHub Release has the same generated files attached.
The existing autograder checks the earlier work; inspect both publishing
workflows manually in the **Actions** tab.

## Submitting and cleanup

Tasks:

- [ ] Commit and push the three listing scripts, `.gitignore`, Dockerfile, any conversion script, reusable action, and publishing workflows.
- [ ] Leave generated HTML and PDF files uncommitted.
- [ ] Review the autograding and publishing workflow results.

When finished, you can stop and remove the exercise containers and images.
See the [`docker container`](https://docs.docker.com/reference/cli/docker/container/)
and [`docker image`](https://docs.docker.com/reference/cli/docker/image/)
references and their `--help` output.

## About the exercise

This exercise has been created by Teemu Havulinna and is licensed under the
[Creative Commons BY-NC-SA license](https://creativecommons.org/licenses/by-nc-sa/4.0/).
AI tools such as ChatGPT and GitHub Copilot have been used in the
implementation of the task description, source code, data files and tests.
