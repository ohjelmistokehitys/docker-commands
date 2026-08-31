# Docker commands

In this exercise, you will create a Docker container and practise running basic commands both inside the container and on the host system.

In the first phase, you will create a container and install dependencies in it using basic commands. In the second phase, you will create a Dockerfile to automate the process of creating a container with the necessary dependencies already installed. You will also learn how to run commands inside the container and how to use the Docker CLI to manage containers.

In production environments, you won't typically run commands interactively, as setting up and maintaining containers is typically automated using Dockerfiles and container orchestration tools. However, to learn how to achieve the automation and to investigate issues with your containers, it is important to understand some basics.

> [!NOTE]
> This exercise requires some understanding of command line interfaces and Linux commands. Incorrect use of commands will lead to unexpected results, so please make sure you understand what each command does before running it.
>
> Also, make sure that you are always running commands in the correct context: either inside the Docker container or on the host system. Running commands in the wrong context leads to confusion and errors.
>
> If you are unsure about a command, please consult the documentation and discuss it with your peers or instructors before proceeding. As a general rule, official images from Docker Hub are widely used and well documented and their security is well established. However, you should always be cautious when using third-party images or running commands that you are not familiar with.
>
> *"The Docker Official Images team ultimately acts as a gatekeeper for all changes, which helps ensures consistency, quality, and security."* [(Docker Official Images, docker.com)](https://docs.docker.com/docker-hub/repos/manage/trusted-content/official-images/)


## Prerequisites

Before starting this exercise, you should have Docker either installed on your system or be using a cloud service that provides a Docker runtime environment. The default [GitHub Codespace](https://github.com/features/codespaces) environment comes with Docker pre-installed, which can be a very convenient solution. Verify that you can run the `docker` command in your terminal. You can check this by running the following command:

```bash
docker --help
```

If you see a list of Docker commands and options, you are ready to proceed. If not, please refer to the [Docker installation guide](https://docs.docker.com/get-docker/) for instructions on how to install Docker on your system or use a cloud service.

> [!NOTE]
> We recommend using a [GitHub Codespace](https://github.com/features/codespaces) or a [local development container](https://code.visualstudio.com/docs/devcontainers/containers) to complete this exercise. Local development containers may require additional configuration and setup, as they technically run Docker commands inside a Docker container. A GitHub Codespace will provide a ready-to-use environment with Docker pre-installed, which can save you time and effort.


## How to complete this exercise

Complete the exercises while reading the course materials and the [Docker documentation](https://docs.docker.com/). You will also need to read the documentation for specific containers and commands used in the exercises.

Copy the outputs or the commands you use based on the instructions in individual steps. Commit and push your solutions to your repository to invoke the automated grading. You can and should commit your solutions after each step to keep track of your progress and to make it easier to debug any issues that may arise. The automated grading will check your solutions and provide feedback on your progress.

Automated grading is implemented using GitHub actions. After each commit, you can see the autograding results as well as each test and their outputs in the *actions* tab under the autograding workflow. You can push new changes as many times as necessary until the deadline of the exercise.


## Task: using basic Linux commands inside a Docker container

In this exercise, you will use a Docker container to run basic Linux commands. The goal is to familiarize yourself with running commands inside a container, installing dependencies, and filtering text files. You will also learn how to use the Docker CLI to manage containers.

Your task starts with the following email from a colleague:

> From: Alice<br />
> Subject: Help with syslog errors
>
> Hey, could you take a quick look at the latest system logs from our office server?
>
> I've been seeing some weird behavior from docker, sshd and our office IoT devices recently. I suspect there might be some errors or critical messages from those services, but I don't have the tools or knowhow to access or filter the logs.
>
> Can you help me out and filter all CRITICAL messages from the logs that and sort them by the time they were logged? I hope this would help us identify any issues with our system.
>
> No need to overprocess - I'm mainly trying to get a sense of what's going on.
>
> Thanks! 🙏

The log file you need to analyze can be found at https://ohjelmistokehitys.github.io/docker-commands/syslog.txt. As Linux has many powerful tools for processing text files, you choose to use a Docker container to run the commands you need. This way, you can easily install the necessary tools and run the commands and you will be able to share the complete solution with your colleague to also reduce the amount of similar requests in the future.

The commands for downloading, filtering and sorting the logs are provided below in each step. The focus of the exercise is on operating a Docker container and running commands inside it, rather than on the specific commands used inspecting the logs.


## Part 1: pulling images from Docker Hub

To complete this part of the exercise, you will create a Docker container with basic Linux capabilities. We recommend using the latest official `ubuntu` image (https://hub.docker.com/_/ubuntu), but you are free to choose any other image that suits your needs. Example commands and instructions are provided for the `ubuntu` image.

New images can be downloaded from the [Docker Hub](https://hub.docker.com/) using the `docker pull` command. The following command will download the latest `ubuntu` image to your system:

```bash
docker pull ubuntu:latest

# alternatively, omit the `:latest` tag, as it is the default tag for images:
docker pull ubuntu
```

From the first pull, we can observe a few interesting things about Docker images. The image consists of several layers, which are downloaded and cached separately. This allows Docker to reuse layers that have already been downloaded, which saves bandwidth and speeds up the download process. The layers are also shared between images, which means that if you have multiple images that share the same base image, Docker will only download the base image once. In this case, the `ubuntu` image is relatively small, as it is a minimal installation of the Ubuntu operating system. The image does not include any additional software or packages, which makes it lightweight and fast to download.

You can list images that are pulled to your system using the `docker image ls` command. Try listing the pulled ubuntu (or any other) image with the following command:

```bash
docker image ls ubuntu
```

Save the output to the file [`1-list-images.txt`](./1-list-images.txt) in your repository. Make sure to include all lines of the output, including the header, and commit the changes.


## Part 2: creating a new container

New containers can be created in several ways. One way would be to use [the `docker create` command](https://docs.docker.com/reference/cli/docker/container/create/), which creates a new container but does not start it.

However, a more common way to create a new container is to use [the `docker run` command](https://docs.docker.com/reference/cli/docker/container/run/), which will create a new container and start it in one step. It will also pull the image from Docker Hub if it is not already available on your system. The `run` command has many options, but for this exercise, we will use the `--interactive` and `--tty` options to run the container in interactive mode with a terminal attached.

First, create a new Docker container by running the following command in your terminal. If you chose a different image than `ubuntu`, make sure to replace it in the command below:

```bash
# Create a new Docker container with the latest Ubuntu image:
docker container run   --interactive   --tty   --name syslogs   ubuntu

# There are several ways to shorten the commands, for example
# the following command is equivalent to the one above:
docker run   -it   --name syslogs   ubuntu
```

> The `run` command is documented in the [Docker CLI documentation](https://docs.docker.com/reference/cli/docker/container/run/).
>
> The `--interactive` or `-i` option lets you [send input to the container through standard input](https://docs.docker.com/reference/cli/docker/container/run/#interactive).
>
> The `--tty` or `-t` option [connects your terminal to the I/O streams of the container](https://docs.docker.com/reference/cli/docker/container/run/#tty).
>
> The --name flag [lets you specify a custom identifier for a container](https://docs.docker.com/reference/cli/docker/container/run/#name).

In this exercise, we will name the container `syslogs`, as it is a descriptive name for the task at hand. In your own projects, you can choose any name you like, but make sure to use `syslogs` in this exercise.

You will see a command prompt inside the container, which indicates that you are now working inside the container:

```
# this command starts a new container and attaches to it, so you will see the command prompt inside the container:
> docker run   -it   --name syslogs   ubuntu

# the following commands will be executed inside the container, so you will see the command prompt inside the container:
root@19fdcbb2a4f6:/#
```

You can now interact with the container as if it were a regular Linux system. The command prompt above indicates that you are logged in as the `root` user inside the container, which is the default user for many Docker images. Using the `root` user inside a container is common, as it allows you to install packages and run commands without restrictions and without the `sudo` command. However, be cautious when running commands as `root`.

> [!NOTE]
> This exercise will be graded automatically, and because of the automated grading, you must use the container name `syslogs`, which is also used in the instructions.


## Part 3: list, stop and start containers

Now that you have created and started a new container, you can manage it using the Docker CLI. To use the Docker CLI, you need to open a new terminal window or tab on your host system or codespace (not inside the container itself).

**Listing containers**

In this new terminal, you can run commands to manage your containers. First, start by listing all **running** containers:

```bash
docker container ls

# or the short version
docker ps
```

Save the output of the command to the file [`2-list-running-containers.txt`](./2-list-running-containers.txt) in your repository and **commit** the changes. Make sure the `syslogs` container is listed in the output. You can also direct the output to the file directly by using the `>` operator:

```bash
# you can apply this approach to the following commands as well
docker ps > 2-list-running-containers.txt
```

If you are running containers that you do not wish to include in your exercise submission, feel free to remove them from the file before committing the changes. The automated grading will only check for the `syslogs` container, so you can safely remove any other containers from the output.

**Stopping containers**

Next, **stop** the `syslogs` container by running the following command in the terminal on your host system:

```bash
docker container stop syslogs

# or the short version
docker stop syslogs
```

Now, if you run the `docker ps` command again, you will not see the `syslogs` container, as it is stopped. To see all containers, including the stopped ones, use the `--all` or `-a` option:

```bash
docker container ls --all

# or the short version
docker ps -a
```

You should now see the `syslogs` container with an `Exited` status.

Again, save the output of the command to the file [`3-list-all-containers.txt`](./3-list-all-containers.txt) in your repository and commit the changes. Feel free to omit any containers that you might have that are not relevant to this exercise.


## Part 4: starting and attaching to containers

Now that the `syslogs` container is stopped, you can start it again by running the following command in the terminal on your host system:

```bash
docker container start syslogs

# or the short version
docker start syslogs
```

The container will start, but you will not see the command prompt inside the container, as you are still in the terminal on your host system. To attach to the running container and see the command prompt inside it, you need to **attach** to the container:

```bash
docker container attach syslogs

# or the short version
docker attach syslogs
```

Now you are back in business! Next, you can start investigating the logs, but first you need to install a tool for downloading the logs from the internet.


## Part 5: install dependencies (curl)

Installing apps and running commands inside the container is very similar to running commands on any Linux system. In this case, when we need to download a file from the internet, we can use the `curl` command. The `curl` command is [a tool to transfer data from a server](https://curl.se/). Although `curl` is among the most commonly used tools in Linux, it is not installed by default in the `ubuntu` Docker image. Therefore, you need to install it first.

To install dependencies, you can use the package manager of the Linux distribution you are using in the container. In the case of Ubuntu, you can use `apt` to install packages. As with any Ubuntu instance, you need to update the package list before installing new packages. Run the following commands inside the container:

```bash
# update the package list
apt update

# install curl
apt install curl

# or, if you want to install curl without any prompts:
apt install -y curl
```

> [!NOTE]
> Unlike traditional Ubuntu installations, the default Ubuntu image uses `root` as the default user. Therefore, there is no `sudo` command.

Now that you have `curl` installed, you can use it to fetch the log file from the internet. Run the following command inside the container:

```
curl https://ohjelmistokehitys.github.io/docker-commands/syslog.txt
```

You should see a long output of log messages and timestamps in the terminal. This is the content of the log file you need to analyze to figure out why the server is behaving strangely. The log file contains messages from various services and going through it manually would be tedious. Instead, use existing tools to filter and sort the messages.


## Part 6: run commands in the container

In the email from your colleague, you were asked to filter out all *CRITICAL* messages from the logs and sort them by the time they were logged. You can use the [`grep` command](https://manpages.ubuntu.com/manpages/latest/man1/grep.1.html) to filter the messages and the [`sort` command](https://manpages.ubuntu.com/manpages/latest/man1/sort.1.html) to sort them.

You can use the `grep` and `sort` commands to pipe the output of the `curl` command directly, without saving it to a file first. [`grep` is a command-line utility for searching plain-text data for lines that match a regular expression](https://en.wikipedia.org/wiki/Grep), and [`sort` is a command-line utility for sorting lines of text files](https://en.wikipedia.org/wiki/Sort_(Unix)).

Run the following command inside the container:

```bash
curl https://ohjelmistokehitys.github.io/docker-commands/syslog.txt | grep "CRITICAL" | sort
```

Now you should see just a few lines of output, which contain enough information for you to identify the most critical ongoing issues with the server. You will just need to save the output to a file so that you can share it with your colleague. Run the command again, but this time redirect the output to any temporary file, for example `/tmp/filtered-sorted-logs.txt`:

```bash
# direct the output to a file:
curl https://ohjelmistokehitys.github.io/docker-commands/syslog.txt | grep "CRITICAL" | sort > /tmp/filtered-sorted-logs.txt

# verify that the file was successfully created:
cat /tmp/filtered-sorted-logs.txt
```

## Part 7: copy files between host and container

Now the file is created inside the container and you have no way to access it from the host system. To copy files between the host system and the container, you can use the [`docker cp` command](https://docs.docker.com/reference/cli/docker/container/cp/). This command allows you to copy files or directories between a container and the local filesystem.

In the `docker cp` documentation, there is [an example of copying a file from a container to the host system](https://docs.docker.com/reference/cli/docker/container/cp/#examples):

```bash
docker cp CONTAINER:/var/logs/ /tmp/app_logs
```

In our case, the container is named `syslogs` and the file is located at `/tmp/filtered-sorted-logs.txt`. Next we want to copy it to the current directory on the host system with the same name.

> To copy files from the container to the host system, make sure you are in the terminal on your host system or the codespace (not inside the container).
>
> Make sure that you are in the root of this repository, where the `4-syslog-critical.txt` file will be created:
>
> ```bash
> pwd   # chech that you are in the root of the repository
> ```
>
> Copy the temporary file from the container to the current directory on the host system. Change the temporary file path and name if you used a different one.
>
> ```bash
> docker cp syslogs:/tmp/filtered-sorted-logs.txt ./4-syslog-critical.txt
> ```

You can now verify that the file was successfully copied by opening the [`4-syslog-critical.txt`](./4-syslog-critical.txt) file in your text editor. You should see the filtered and sorted log messages that you created inside the container, which you could then share with your colleague. Perhaps even discuss with them whether powering coffee warmers from the server's USB ports is a good idea or not.

Make sure to commit the changes in `4-syslog-critical.txt` file to your repository.


## Part 8: create a Dockerfile

Finally, as you have successfully created a container and installed the necessary dependencies, you can automate the process of creating a container with the required tools already installed, which allows you to share the solution in either source code or as a pre-built Docker image. This way, you can easily share the solution with your colleague or use it in other projects without having to manually install the dependencies every time.

The creation of Docker images can be automated using a [*Dockerfile*, which is a text file that contains instructions for building a Docker image](https://docs.docker.com/reference/dockerfile/). We have already provided an empty [Dockerfile in this repository](./Dockerfile), which should be used as a starting point for this part of the exercise. You will need to add the necessary instructions to the Dockerfile to create a new image that meets the requirements specified below.

Make use of the [Dockerfile documentation](https://docs.docker.com/reference/dockerfile/) as well as the course materials to create a Dockerfile that meets the following requirements:

* The Dockerfile should preferably use the latest official `ubuntu` image as the base image. Use other images if you know what you are doing.
* The Dockerfile should update the package list and install the `curl` package using the `apt` package manager or another package manager of your choice.
* The Dockerfile should copy the existing [`process-logs.sh`](./process-logs.sh) script to the `/usr/local/bin/` directory in the container. This script contains the previous `curl`, `grep` and `sort` commands, so you don't need to write them again.
* Make sure that the `process-logs.sh` script is executable by running `chmod +x /usr/local/bin/process-logs.sh` in the Dockerfile.

Use the `COPY` and `RUN` commands in the Dockerfile to achieve the previous requirements. These commands are execured during the build process of the Docker image. During the build, you only want to prepare the environment, not run the actual script. Running the script in the build phase would not be useful, as the output would be lost after the build process is completed. Instead, you want to run the script when a container is started.

Use the `CMD` command to specify which command should be run when a container is started from the image. In this case, you want to execute the previously copied `process-logs.sh`. If you copied it to `/usr/local/bin/`, you don't need to specify the full path, as `/usr/local/bin/` is already included in the `PATH` environment variable. The `CMD` command should be the last instruction in the Dockerfile.

When you have created the `Dockerfile`, you can build the Docker image by running the following command in the terminal on your host system (or codespace). Make sure that you are in the root of this repository, where the `Dockerfile` is located:

```bash
# build the Docker image using the Dockerfile in the current directory
docker build --tag syslogs-image .

# run the image and use `--rm` to remove the container after it exits
docker run --rm syslogs-image
```

Above, the `docker run --rm syslogs-image` will create and start a new container with the previously built image. When started, the container will automatically download the log file, filter the CRITICAL messages, and sort them. The output will be printed to the terminal and the container will exit after the script has finished. The container will exit automatically, as the `process-logs.sh` script is the only command that is run in the container.

We could also specify a name for this container, but it is not necessary, as we only want to run the process once. The `--rm` option will automatically remove the container after it exits, which is useful for one-off tasks like this, and prevents the accumulation of stopped containers in your system. If you want to keep the container after it exits, you can omit the `--rm` option and specify a name to identify the container later.

If you want to access the terminal of the container for debugging or other purposes, you can run the container with an interactive shell with the `-it` options. Specify to run the `bash` shell instead of the script that was specified in the `CMD` instruction of the Dockerfile by adding `bash` at the end of the command:

```bash
docker run --rm -it syslogs-image bash
```

Finally, add and commit your changes to the `Dockerfile` to your repository. You could also push the image to a Docker registry, such as [Docker Hub](https://hub.docker.com/) or [GitHub Container Registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry), if you wanted to share it with others or use it in other projects. In this exercise, we will not cover the process of pushing images to a registry, but you can find more information in the [Docker documentation](https://docs.docker.com/docker-hub/repos/).


## Submitting your solution

By now, you hopefully have made individual commits and saved your changes. If not, be sure to save the correct outputs of the commands in the corresponding text files in your repository. Add, commit and push your changes to your repository to invoke the automated grading. You can push new changes as many times as necessary until the deadline of the exercise.


## Optional: remove the container(s) and image(s)

If you wish, you can remove the containers and images created during this exercise. Use the commands `docker container ls --all` and `docker image ls` to list all containers and images. You will need to stop and remove containers before you can remove the images. To remove a container, use the `docker container rm` command, and to remove an image, use the `docker image rm` command.

* [`docker container` documentation](https://docs.docker.com/reference/cli/docker/container/)
* [`docker image` documentation](https://docs.docker.com/reference/cli/docker/image/)


## About the exercise

This exercise has been created by Teemu Havulinna and is licensed under the [Creative Commons BY-NC-SA license](https://creativecommons.org/licenses/by-nc-sa/4.0/).

AI tools such as ChatGPT and GitHub Copilot have been used in the implementation of the task description, source code, data files and tests.
