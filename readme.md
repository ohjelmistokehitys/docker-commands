# Docker commands

In this exercise, you will learn how images, containers, and their filesystems
relate to one another. You will practise finding help, using the Docker CLI,
running commands inside a container, transferring files, and building an image
with a Dockerfile.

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

## The request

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
> Thanks! Alice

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
- [ ] Save the local image listing in `1-list-images.txt`.

Start with the Docker documentation for
[`docker pull`](https://docs.docker.com/reference/cli/docker/image/pull/) and
[`docker image ls`](https://docs.docker.com/reference/cli/docker/image/ls/).
On the **host**, use the built-in help to explore their arguments:

```bash
docker pull --help
docker image ls --help
```

Choose an image. The official Ubuntu image is recommended, and the
package-management guidance below assumes Ubuntu. Pull it, list your local
images, and save the listing, including its header, in
[`1-list-images.txt`](./1-list-images.txt). Run host commands from the
repository root. To save output to a file on the host, use shell redirection:

```bash
COMMAND > LOCAL_PATH
```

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
name `docs-builder`, which the grader uses. The interactive and TTY options
connect your terminal to a shell inside the container. Keep that shell open
for now. Later in this phase, you will use its shell to install tools, copy
in source files, and try conversions. Changes belong to this container's
writable layer, not the original image; you will make a reusable image in the
**build** phase.

### List and stop containers

Tasks:

- [ ] Save a listing of running containers in `2-list-running-containers.txt`.
- [ ] Stop `docs-builder`.
- [ ] Save a listing including stopped containers in `3-list-all-containers.txt`.

Open a second terminal on the **host** so you can manage Docker while the
container shell is open. Read about
[`docker container ls`](https://docs.docker.com/reference/cli/docker/container/ls/)
and [`docker container stop`](https://docs.docker.com/reference/cli/docker/container/stop/).
Their help is also available on the host:

```bash
docker container ls --help
docker container stop --help
```

List running containers and save the output, including the header, to
[`2-list-running-containers.txt`](./2-list-running-containers.txt).
Confirm that `docs-builder` appears. Then stop that container, list all
containers including stopped ones, and save the output to
[`3-list-all-containers.txt`](./3-list-all-containers.txt).
Stopping the main process does not remove the container or its writable
layer. You may remove unrelated containers from your saved listings.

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

### Choose and install the tools

Tasks:

- [ ] Research a converter, PDF engine if needed, and fonts.
- [ ] Install the required tools inside the container and confirm they run.

Now investigate and install the conversion tools **for use inside the
container**. [Pandoc](https://pandoc.org/) converts Markdown into several
formats. HTML output can be generated directly; PDF output normally needs a
separate PDF engine and appropriate fonts. Read Pandoc's
[installation guide](https://pandoc.org/installing.html) and
[PDF documentation](https://pandoc.org/MANUAL.html#creating-a-pdf), along with
[Ubuntu's package-management tutorial](https://ubuntu.com/server/docs/package-management).
You can also [find a blog post about Pandoc on Ubuntu](https://dev.to/search?q=pandoc%20ubuntu%20pdf)
and compare its guidance with the official documentation. Package names and
recommendations can change.

You may use an LLM tool of your choice to investigate package names and
installation commands. Check suggestions against documentation and read
each command before running it. You may choose another conversion tool
instead of Pandoc, as long as it can be installed and run inside the container
to produce the required combined HTML and PDF in source order.

At the container shell prompt, update Ubuntu's package index and install
your chosen conversion tool, a PDF engine if needed, and fonts. The official
Ubuntu image normally runs as `root`, so package installation does not need
`sudo`. Installing a TeX-based PDF engine may take several minutes.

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

Create a working directory inside the **container**. From the **host**, copy
the repository's `docs/` directory into it. For example, the general form
for copying from host to container is:

```bash
docker cp LOCAL_PATH CONTAINER_NAME:CONTAINER_PATH
```

Replace the placeholders with the actual paths and name. Confirm inside the
container that all numbered Markdown files are present. The host files remain
in the repository: `docker cp` makes a separate copy.

### Convert the documents

Tasks:

- [ ] Combine the Markdown sources in numeric filename order into one HTML and one PDF.
- [ ] Inspect both outputs for missing content, incorrect order, and special-character problems.

Inside the **container**, create an output directory and use your selected
tool to combine all Markdown sources in numeric filename order into one
standalone HTML file and one PDF. A single combined output per format avoids
needing to loop over the sources to produce separate PDFs. Preserve the
headings and special characters.

With Pandoc, start by reading its
[getting-started guide](https://pandoc.org/getting-started.html) and
[user guide](https://pandoc.org/MANUAL.html), especially input files,
standalone output, and PDF engines. Inspect its help inside the container:

```bash
pandoc --help
```

Pandoc accepts multiple input files in the order supplied. For example, this
general form converts two sources into one output; replace the placeholders
and select the options required for HTML or PDF:

```bash
pandoc FIRST_INPUT SECOND_INPUT --output=OUTPUT_PATH
```

Alternatively, research shell filename expansion for selecting all Markdown
files and check the resulting order. Do not assume every tool or environment
sorts files identically. If conversion fails, read the error and check that
the converter, PDF engine, and fonts are installed. Compare the output with
the source documents, paying attention to order and characters. It is normal
to need a few attempts when trying a new tool.

### Copy and inspect the results

Tasks:

- [ ] Copy the generated HTML and PDF from the container to the repository's `output/` directory.
- [ ] Open both files and inspect their complete contents and ordering.

Review the [`docker cp` examples](https://docs.docker.com/reference/cli/docker/container/cp/#examples)
and, on the **host**, use `docker cp --help` again if needed. The direction is
reversed when copying from container to host:

```bash
docker cp CONTAINER_NAME:CONTAINER_PATH LOCAL_PATH
```

Copy the combined results to an `output/` directory in the repository. Name
them `documents.html` and `documents.pdf`, without an extra nested directory.
Open both on the host and inspect their complete contents and ordering. If
copying a directory, consult the documentation about how an existing
destination and a source ending in `/.` affect the result.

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

You can instead ignore the whole `output/` directory. Commit the `.gitignore`
change, but do not add the generated documents to Git.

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

Run the new image and copy the results back to check them. Consult the
[`docker run`](https://docs.docker.com/reference/cli/docker/container/run/)
and [`docker cp`](https://docs.docker.com/reference/cli/docker/container/cp/)
references and their `--help` output. A container must still exist for
`docker cp` to read its files: automatic removal on exit prevents a later
copy. Use a fresh destination or remove stale generated files before
checking, so old outputs cannot hide a failed conversion. Commit the
Dockerfile and any script it needs.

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
It must build the repository's image from the current working tree, run it,
and verify that the newly produced `/output/documents.html` and
`/output/documents.pdf` are nonempty and contain all source titles in numeric
filename order. Report a failure when the build, run, or verification fails.
Do not rely on committed `output/` files; clean up temporary containers and
files, leave the working tree unchanged, and make the action safe to call
repeatedly.

The autograding workflow already invokes this local action after checkout.
Replace the failing placeholder and commit your implementation. The grader
also calls the action with a broken Dockerfile and with an image that produces
no documents; both calls must fail. Inspect workflow logs in the repository's
**Actions** tab when troubleshooting.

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
> Thanks again! Alice

For this project, use a workflow artifact for the team's routine review copies
and GitHub Release assets for the versioned documents. An artifact is
attached to a workflow run; a GitHub Release is associated with a Git tag.

### Upload a workflow artifact on every build

Tasks:

- [ ] Create a workflow that runs on pushes and can be started manually.
- [ ] Generate the documents from the checked-out revision after verification.
- [ ] Upload both generated files as a workflow artifact on every successful run.

Create a workflow that runs on every push to the repository and can also be
started manually. After the reusable verification action succeeds, build and
run the container from the checked-out revision and collect its fresh
`documents.html` and `documents.pdf`. Upload both as a workflow artifact on
each successful run, including ordinary branch pushes—not only when a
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
when a new version tag, such as `v1.0.0`, is pushed. It should check out that
tag, invoke the reusable verification action, then build and run the
container from that same tagged revision. Attach the newly generated
`documents.html` and `documents.pdf` to the GitHub Release for that tag, only
after verification and document generation succeed. A routine push or manual
artifact build must not create a GitHub Release.

Give the release workflow only the permissions it needs, including
`contents: write` for creating a release. Do not publish from untrusted
pull-request code. Read GitHub's guide to
[managing releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).

Commit and push both workflows. Test the artifact workflow with an ordinary
branch push and confirm the artifact contains the two documents. Then test the
release workflow by pushing a version tag in your exercise repository.
Confirm the matching GitHub Release has the same generated files attached.
The existing autograder checks the earlier work; inspect both publishing
workflows manually in the **Actions** tab.

## Submitting and cleanup

Tasks:

- [ ] Commit and push the three listings, `.gitignore`, Dockerfile, scripts, reusable action, and publishing workflows.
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
